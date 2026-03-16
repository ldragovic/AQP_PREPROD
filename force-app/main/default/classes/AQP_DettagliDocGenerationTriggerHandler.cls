/**
 * @description Utility class for AQP_DettagliDocGenerationTriggerHandler after Trigger operations (AQP_DettagliDocumentGeneration__c)
 *              Test Class:
 * @author      Carmine Calvanese
 * @since       2023-07-27
 */

public class AQP_DettagliDocGenerationTriggerHandler extends AQP_TriggerHandlerBase {
    private static AQP_DettagliDocGenerationTriggerHandler singleton;
    public static AQP_DettagliDocGenerationTriggerHandler instance {
        get {
            if (singleton == null) {
                singleton = new AQP_DettagliDocGenerationTriggerHandler();
            }
            return singleton;
        }
    }

    protected override void handleAfterUpdate() {
        try {
            System.debug('AFTER UPDATE ' + Trigger.new);
            AQP_DettagliDocumentGeneration__c dettaglio = (AQP_DettagliDocumentGeneration__c) Trigger.new.get(0);
            AQP_DettagliDocumentGeneration__c oldDettaglio = (AQP_DettagliDocumentGeneration__c) Trigger.old.get(0);
            if (dettaglio != null) {
                if (oldDettaglio.ContentId__c != dettaglio.ContentId__c && dettaglio.ContentId_From_Allegati__c != null && dettaglio.ContentId__c != null && dettaglio.AQP_Stato__c == null) {
                    List<AQP_Allegati_Lettera__c> allegato = [
                        SELECT id, AQP_idContentVersion__c, AQP_ContentId__c, AQP_Approvazione_Lettera__r.AQP_Case__c
                        FROM AQP_Allegati_Lettera__c
                        WHERE AQP_ContentId__c = :dettaglio.ContentId_From_Allegati__c AND AQP_Approvazione_Lettera__r.AQP_Case__c = :dettaglio.Reference_Object__c AND (AQP_Approvazione_Lettera__r.AQP_Stato_Richiesta__C = 'Approvata' OR AQP_Approvazione_Lettera__r.AQP_Stato_Richiesta__C = 'Firma Documenti In Corso')
                        LIMIT 1
                    ];
                    List<AQP_Comunicazioni__c> comList = [SELECT id FROM AQP_Comunicazioni__c WHERE AQP_Case__c = :allegato.get(0).AQP_Approvazione_Lettera__r.AQP_Case__c AND AQP_Stato__c = 'Da Inviare' LIMIT 1];
                    List<String> contentIdList = new List<String>{ allegato.get(0).AQP_ContentId__c, dettaglio.ContentId__c };
                    List<ContentDocumentLink> cdl = [SELECT id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :allegato.get(0).AQP_Approvazione_Lettera__r.AQP_Case__c];
                    List<string> contentDocumentIds = new List<String>();
                    for (ContentDocumentLink c : cdl) {
                        contentDocumentIds.add(c.ContentDocumentId);
                    }
                    List<ContentVersion> cvList = new List<ContentVersion>();
                    List<ContentVersion> cvListTemp = [SELECT id, ContentId__c, ContentDocumentId FROM ContentVersion WHERE ContentDocumentId = :contentDocumentIds];
                    for (ContentVersion cv : cvListTemp) {
                        if (contentIdList.indexOf(cv.ContentId__c) >= 0) {
                            cvList.add(cv);
                        }
                    }
                    List<ContentDocument> cdToDelete = new List<ContentDocument>();
                    List<AQP_AllegatiComunicazioni__c> allegatiComunicazioni = [SELECT id, AQP_ContentVersion__c FROM AQP_AllegatiComunicazioni__c WHERE AQP_Comunicazioni__c = :comList.get(0).Id AND AQP_ContentVersion__c = :allegato.get(0).AQP_idContentVersion__c];
                    Map<String, String> mapAllegati = new Map<String, String>();
                    for (AQP_AllegatiComunicazioni__c a : allegatiComunicazioni) {
                        System.debug('Comu contentV id ===> ' + a.AQP_ContentVersion__c);
                        mapAllegati.put(a.AQP_ContentVersion__c, a.Id);
                    }
                    AQP_Allegati_Lettera__c newAllegato = new AQP_Allegati_Lettera__c();
                    AQP_AllegatiComunicazioni__c newAllegatoComunicazione = new AQP_AllegatiComunicazioni__c();

                    //[START MOD CC 19/10/2023] @Author: Carmine Calvanese @Description:
                    List<ContentVersion> idOfNewContentVersione = new List<ContentVersion>();
                    for (ContentVersion cv : cvList) {
                        if (cv.Id == allegato.get(0).AQP_idContentVersion__c) {
                            System.debug('Elimato ====> ' + cv.Id);
                            ContentDocument cd = new ContentDocument(Id = cv.ContentDocumentId);
                            cdToDelete.add(cd);
                        } else {
                            idOfNewContentVersione.add(cv);
                        }
                    }

                    if (!idOfNewContentVersione.isEmpty()) {
                        for (ContentVersion cv : idOfNewContentVersione) {
                            newAllegatoComunicazione.Id = mapAllegati.get(allegato.get(0).AQP_idContentVersion__c);
                            System.debug('Allegato content id ===> ' + allegato.get(0).AQP_idContentVersion__c);
                            newAllegatoComunicazione.AQP_Comunicazioni__c = comList.get(0).Id;
                            newAllegatoComunicazione.AQP_ContentVersion__c = cv.Id;

                            newAllegato = allegato.get(0);
                            newAllegato.AQP_idContentVersion__c = cv.Id;
                            newAllegato.AQP_ContentId__c = cv.ContentId__c;
                        }
                    }
                    //[END MOD CC 19/10/2023] @Author: Carmine Calvanese @Description:

                    upsert newAllegatoComunicazione;
                    update newAllegato;
                    delete cdToDelete;
                }
            }
        } catch (Exception e) {
            System.debug(e.getCause());
        }
    }
}