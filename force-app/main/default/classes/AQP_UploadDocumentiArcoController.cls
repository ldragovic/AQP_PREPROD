/**
 * Created by fabriziocitro on 12/02/25.
 */

public with sharing class AQP_UploadDocumentiArcoController {


    public class WrapperChecklistItem {
        @AuraEnabled public AQP_Checklist_Item__c item;
        @AuraEnabled public List<WrapperFile> files;
        public WrapperChecklistItem(AQP_Checklist_Item__c i, List<WrapperFile> f) {
            this.item = i;
            this.files = f != null ? f : new List<WrapperFile>();
        }
    }

    public class WrapperFile {
        /*@AuraEnabled public Id allegatoId;*/
        @AuraEnabled public Id contentVersionId;
        @AuraEnabled public String title;
        /*@AuraEnabled public String fileExtension;*/
        public WrapperFile(Id cId, String t) {
            /*this.allegatoId = aId;*/
            this.contentVersionId = cId;
            this.title = t;
            /*this.fileExtension = fExt;*/
        }
    }

    @AuraEnabled
    public static List<WrapperChecklistItem> getChecklistItems(Id caseId) {
        List<WrapperChecklistItem> results = new List<WrapperChecklistItem>();

        // Recupero i checklist item associati al Case
        List<AQP_Checklist_Item__c> checklistItems = [
                SELECT Id, Name, AQP_IdTitolo__c, AQP_IdClasse__c, AQP_Acquisito__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Case__c, AQP_Nome_Documento__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_Case__c = :caseId
        ];

        // Mappa per raccogliere i file per ciascuna coppia IdTitolo + IdClasse
        Map<String, List<WrapperFile>> filesMap = new Map<String, List<WrapperFile>>();

        // Recupero gli allegati associati agli item
        List<AQP_Allegato_Arco__c> allegati = [
                SELECT Id, Name, AQP_ContentVersion__c, AQP_IdTitolo__c, AQP_IdClasse__c
                FROM AQP_Allegato_Arco__c
                WHERE AQP_Case__c = :caseId
        ];

        // Recupero i ContentVersion associati
        Set<Id> contentVersionIds = new Set<Id>();
        for (AQP_Allegato_Arco__c allegato : allegati) {
            if (allegato.AQP_ContentVersion__c != null) {
                contentVersionIds.add(allegato.AQP_ContentVersion__c);
            }
        }

        Map<Id, ContentVersion> contentVersions = new Map<Id, ContentVersion>();
        if (!contentVersionIds.isEmpty()) {
            for (ContentVersion cv : [
                    SELECT Id, Title, FileExtension
                    FROM ContentVersion
                    WHERE Id IN :contentVersionIds
            ]) {
                contentVersions.put(cv.Id, cv);
            }
        }

        // Popoliamo la mappa filesMap
        for (AQP_Allegato_Arco__c allegato : allegati) {
            String key = allegato.AQP_IdTitolo__c + '-' + allegato.AQP_IdClasse__c;
            if (!filesMap.containsKey(key)) {
                filesMap.put(key, new List<WrapperFile>());
            }
            if (contentVersions.containsKey(allegato.AQP_ContentVersion__c)) {
                ContentVersion cv = contentVersions.get(allegato.AQP_ContentVersion__c);
                /*filesMap.get(key).add(new WrapperFile(allegato.Id, cv.Id, cv.Title, cv.FileExtension));*/
                filesMap.get(key).add(new WrapperFile(cv.Id, cv.Title));
            }
        }

        // Creiamo i wrapper per la UI
        for (AQP_Checklist_Item__c item : checklistItems) {
            String key = item.AQP_IdTitolo__c + '-' + item.AQP_IdClasse__c;
            results.add(new WrapperChecklistItem(item, filesMap.get(key)));
        }

        return results;
    }

    @AuraEnabled
    public static void handleFileUpload(Id caseId, Id contentDocumentId, String idTitolo, String idClasse,String nomeDocumento) {
        if(String.isNotEmpty(contentDocumentId)){
            List<ContentVersion> contentVersionList = [SELECT Id,Title From ContentVersion WHERE ContentDocumentId =: contentDocumentId];
            // Creo il record di AQP_Allegato_ARCO__c
            AQP_Allegato_Arco__c newAllegato = new AQP_Allegato_Arco__c(
                    AQP_Case__c = caseId,
                    AQP_IdTitolo__c = idTitolo,
                    AQP_IdClasse__c = idClasse,
                    AQP_NumeroTentativiInvio_ARCO__c = 0,
                    AQP_Nome_Documento__c = nomeDocumento
            );
            if(!contentVersionList.isEmpty()){
                newAllegato.AQP_ContentVersion__c = contentVersionList[0].Id;
                newAllegato.AQP_Titolo_Documento__c = contentVersionList[0].Title;
            }

            insert newAllegato;

            // Creo il nuovo ContentDocumentLink per associare il file all'allegato ARCO
            ContentDocumentLink newLink = new ContentDocumentLink(
                    ContentDocumentId = contentDocumentId,
                    LinkedEntityId = newAllegato.Id,
                    ShareType = 'V'
            );
            insert newLink;

            /*// Rimuovo il legame standard tra il file e l'utente che ha effettuato l'upload
            List<ContentDocumentLink> linksToDelete = [
                    SELECT Id FROM ContentDocumentLink
                    WHERE ContentDocumentId = :contentDocumentId AND LinkedEntityId IN (
                            SELECT Id FROM User WHERE Id = :UserInfo.getUserId()
                    )
            ];
            if (!linksToDelete.isEmpty()) {
                delete linksToDelete;
            }*/
        }

        // Aggiorniamo il campo AQP_Acquisito__c a true
        List<AQP_Checklist_Item__c> checklistItemsToUpdate = [
                SELECT Id, AQP_Acquisito__c,AQP_Case__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_IdTitolo__c = :idTitolo AND AQP_IdClasse__c = :idClasse AND AQP_Case__c = :caseId
        ];
        if (!checklistItemsToUpdate.isEmpty()) {
            for (AQP_Checklist_Item__c item : checklistItemsToUpdate) {
                item.AQP_Acquisito__c = true;
            }
            update checklistItemsToUpdate;
        }
    }

    @AuraEnabled
    public static void deleteFile(Id contentVersionId) {

        if(String.isNotEmpty(contentVersionId)){
            // Cancelliamo il ContentDocument
            List<ContentVersion> contentVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: contentVersionId];
            if(contentVersions.size() > 0){
                List<Id> contentDocumentIdList = new List<Id>();
                for(ContentVersion cv : contentVersions){
                    contentDocumentIdList.add(cv.ContentDocumentId);
                }
                delete [SELECT Id FROM ContentDocument WHERE Id IN: contentDocumentIdList];
            }

            //Recupero l'allegato Arco
            AQP_Allegato_Arco__c allegatoArco =  [SELECT Id, AQP_ContentVersion__c, AQP_Case__c, AQP_IdTitolo__c, AQP_IdClasse__c
            FROM AQP_Allegato_Arco__c WHERE AQP_ContentVersion__c = :contentVersionId];

            String idClasse = allegatoArco.AQP_IdClasse__c;
            String idTitolo = allegatoArco.AQP_IdTitolo__c;
            Id caseId = allegatoArco.AQP_Case__c;

            //Cancello l'allegato e successivamente controllo se ce ne sono altri
            delete allegatoArco;

            List<AQP_Allegato_Arco__c> remainingAllegatiArco = [SELECT Id FROM AQP_Allegato_Arco__c WHERE AQP_IdTitolo__c = :idTitolo AND AQP_IdClasse__c = :idClasse AND AQP_Case__c = :caseId];

            // Se non ci sono più allegati, impostiamo AQP_Acquisito__c a false
            if (remainingAllegatiArco.isEmpty()) {
                List<AQP_Checklist_Item__c> checklistItemsToUpdate = [
                        SELECT Id, AQP_Acquisito__c
                        FROM AQP_Checklist_Item__c
                        WHERE AQP_IdTitolo__c = :idTitolo
                        AND AQP_IdClasse__c = :idClasse
                        AND AQP_Case__c = :caseId
                ];
                if (!checklistItemsToUpdate.isEmpty()) {
                    for (AQP_Checklist_Item__c item : checklistItemsToUpdate) {
                        item.AQP_Acquisito__c = false;
                    }
                    update checklistItemsToUpdate;
                }
            }
        }
    }

    @AuraEnabled
    public static Boolean validateFileSize(Id contentVersionId) {
        Integer maxSize = 5 * 1024 * 1024; // 5MB
        Boolean isValid = true;
        List<ContentVersion> cvList = [
                SELECT Id, ContentDocumentId, Title, VersionData
                FROM ContentVersion
                WHERE Id = :contentVersionId
                LIMIT 1
        ];
        if(!cvList.isEmpty()){
            Integer sizeInBytes = cvList[0].VersionData != null ? cvList[0].VersionData.size() : 0;
            isValid = sizeInBytes <= maxSize;
            if (!isValid) {
                // Cancella il ContentDocument (elimina anche Version e Link)
                delete [SELECT Id FROM ContentDocument WHERE Id = :cvList[0].ContentDocumentId];
            }
        }
        return isValid;
    }

}