/**************
 *
 *
 *    File: AQP_PC_ProcessiController.cls
 *    Authors: Raffaele Mauriello
 *    Description: Classe che contiene i metodi generici per tutti gli LWC del portale clienti
 *    Data: 03-09-2025
 *    TestClass:
 *
 *
 *************/
public without sharing class AQP_PC_ProcessiController {
    //COSTANTI DOCUMENTI
    public static final String DOCUMENTO_CODICE_FISCALE = 'CODICE_FISCALE';
    public static final String DOCUMENTO_VISURA_CAMERALE = 'VISURA_CAMERALE';

    @AuraEnabled
    public static List<Account> getCustomerBpList() {
        Set<Id> accountIdSet = new Set<Id>();
        //List<User> currentUser = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        //MESSO ID SCHIATTATO DI RIVIELLO PER TEST
        Id currentUserId = UserInfo.getUserId();
        Id testUserId = currentUserId; //== '005Fg00000VLIGSIA5' ? '005Fg00000VoQ0qIAF' : '005Fg00000Vp5VMIAZ';
        List<User> currentUser = [
            SELECT Id, ContactId
            FROM User
            WHERE Id = :testUserId
        ];
        List<String> acceptableRecordTypes = new List<String>{ 'AQP_Privato', 'AQP_PA', 'AQP_Impresa', 'AQP_Condominio' };

        if (!currentUser.isEmpty() && currentUser[0].ContactId != null) {
            List<AccountContactRelation> accountContactRelationList = [
                SELECT AccountId
                FROM AccountContactRelation
                WHERE ContactId = :currentUser[0].ContactId
            ];
            List<Account> accountList = new List<Account>();
            for (accountContactRelation acr : accountContactRelationList) {
                accountIdSet.add(acr.AccountId);
            }

            System.debug('BP ID : ' + accountIdSet);
            return [
                SELECT Id, Name, AQP_Business_Partner__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_Partita_Iva__c, vlocity_cmt__PremisesId__r.Name, AQP_Nome__c, AQP_Cognome__c, RecordType.DeveloperName, Account_RecordType_DevName__c
                FROM Account
                WHERE Id IN :accountIdSet AND RecordType.DeveloperName IN :acceptableRecordTypes
            ];
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static Contact getUserMainContact() {
        //List<User> userList = [SELECT Id, ContactId FROM User WHERE Id = '005Fg00000Vp5VMIAZ' LIMIT 1];
        List<User> userList = [
            SELECT Id, ContactId
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        if (!userList.isEmpty() && userList[0].ContactId != null) {
            return [
                SELECT Id, Phone, Email, AQP_Partita_IVA__c, AQP_CF_dell_account__c, AQP_Codice_Fiscale__c, AQP_Key_WEB__c
                FROM Contact
                WHERE Id = :userList[0].ContactId
            ];
        }

        return null;
    }

    @AuraEnabled
    public static List<Contract> getCustomerContractList(Id accountId) {
        System.debug('BP ID : ' + accountId);
        return [
            SELECT
                Id,
                AQP_Asset__r.vlocity_cmt__ServicePointId__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                AccountId,
                Account.AQP_Iban_Entrata__c,
                Account.AQP_Cellulare_Alert_Forti_Consumi__c,
                Account.AQP_Email_Alert_Forti_Consumi__c,
                Account.AQP_Stato_Alert_Forti_Consumi__c,
                Account.AQP_Stato_BollettaMail__c,
                Account.AQP_Cellulare_BollettaMail__c,
                Account.AQP_Email_BollettaMail__c,
                Account.Name,
                Account.Parent.AQP_Business_Partner__c,
                Account.AQP_Conto_Contrattuale__c,
                Account.Parent.Name,
                Account.vlocity_cmt__PremisesId__r.Name,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                AQP_Numero_Contratto__c,
                AQP_Stato_Contratto__c,
                StartDate,
                Status,
                AQP_Categoria_tariffa__c
            FROM Contract
            WHERE AQP_CustomerAccount__c = :accountId AND AQP_Stato_Contratto__c != '05'
        ];
    }

    @AuraEnabled
    public static List<Contract> getCustomerContractsList(List<Id> accountId) {
        System.debug('BP ID : ' + accountId);
        List<Contract> contractList = [
            SELECT
                Id,
                AccountId,
                AQP_Asset__r.vlocity_cmt__ServicePointId__c,
                Account.Name,
                Account.AQP_Conto_Contrattuale__c,
                Account.Parent.AQP_Business_Partner__c,
                Account.Parent.Name,
                Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                Account.vlocity_cmt__PremisesId__r.Name,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name,
                AQP_Numero_Contratto__c,
                StartDate,
                EndDate,
                Status,
                AQP_Categoria_tariffa__c,
                AQP_Stato_Contratto__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c
            FROM Contract
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 86
            /* RIMOSSO - esclusione contratti cessati (stato '05'): il filtro è gestito lato FE
            WHERE AQP_CustomerAccount__c IN :accountId AND AQP_Stato_Contratto__c != '05'
            */
            WHERE AQP_CustomerAccount__c IN :accountId
            ORDER BY LastModifiedDate
        ];

        Date endDateForClosedContracts = getClosedContractsEndDate();
        for (Contract currentContract : contractList) {
            if (currentContract.AQP_Stato_Contratto__c == '05') {
                currentContract.EndDate = endDateForClosedContracts;
            }
        }

        return contractList;
    }

    @TestVisible
    private static Date getClosedContractsEndDate() {
        Integer monthsFromLabel = 0;
        try {
            monthsFromLabel = Integer.valueOf(Label.AQP_PC_max_mesi_cessazione_contratto);
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Valore non numerico per la label AQP_PC_max_mesi_cessazione_contratto: ' + e.getMessage());
        }

        return Date.today().addMonths(-monthsFromLabel);
    }

    @AuraEnabled
    public static Case createWebCase(String allFieldJson, Id caseId, String tassonomiaName) {
        if (caseId != null) {
            //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
            Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
            draftCase.Id = caseId;
            draftCase.AQP_Draft_Case__c = false;
            draftCase.AQP_Data_richiesta__c = System.now();


            //COLLEGO ABITATO AL CASE
            draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
            System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

            Map<Id, AQP_Checklist_Item__c> checkItemMap = new Map<Id, AQP_Checklist_Item__c>(
                [
                    SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c,AQP_Acquisito__c
                    FROM AQP_Checklist_Item__c
                    WHERE AQP_Case__c = :caseId AND AQP_Portale_Clienti__c = TRUE
                ]
            );
            List<String> codiciCheckAcquisiti = new List<String>();
            for (AQP_Checklist_Item__c checkItemPortale : checkItemMap.values()) {
                if (checkItemPortale.AQP_Acquisito__c && checkItemPortale.AQP_IdClasse__c != null && checkItemPortale.AQP_IdTitolo__c != null) {
                    codiciCheckAcquisiti.add(checkItemPortale.AQP_IdClasse__c.leftPad(2, '0') + '-' + checkItemPortale.AQP_IdTitolo__c.leftPad(2, '0'));
                }
            }
            insertAllegatiArco(draftCase.Id);
            update draftCase;
            // Aggiorna AQP_Acquisito__c sulle checklist item rimanenti del case
            if (!codiciCheckAcquisiti.isEmpty()) {
                List<AQP_Checklist_Item__c> remainingItems = [
                    SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c,AQP_Acquisito__c
                    FROM AQP_Checklist_Item__c
                    WHERE AQP_Case__c = :caseId
                ];
                List<AQP_Checklist_Item__c> toUpdate = new List<AQP_Checklist_Item__c>();
                for (AQP_Checklist_Item__c cItem : remainingItems) {
                    String cItemKey = cItem.AQP_IdClasse__c + '-' + cItem.AQP_IdTitolo__c;
                    if (codiciCheckAcquisiti.contains(cItemKey)) {
                        cItem.AQP_Acquisito__c = true;
                        toUpdate.add(cItem);
                    }
                }
                if (!toUpdate.isEmpty()) {
                    update toUpdate;
                }
            }
            //START 10/12/2025 AM - Variazioni Clienti
            System.debug('##Prima di insertVarazioniClienti');
            System.debug('##draftCase.AQP_PC_Input_Parameters__c => ' + draftCase.AQP_PC_Input_Parameters__c);
            System.debug('##JSON.serialize(draftCase.AQP_PC_Input_Parameters__c) => ' + JSON.serialize(draftCase.AQP_PC_Input_Parameters__c));
            insertVarazioniClienti(caseId, draftCase.AQP_PC_Input_Parameters__c);
            //END 10/12/2025 AM - Variazioni Clienti
            aqpAdminCaseChangeOwner(draftCase.Id);
            startAqpEngine(draftCase.Id);
            Case updatedCaseWithInfo = [
                SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
                FROM Case
                WHERE Id = :caseId
            ];
            if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
                updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
                update updatedCaseWithInfo;
            }
            return updatedCaseWithInfo;
        } else {
            Case webCase = (Case) JSON.deserialize(allFieldJson, Case.class);
            System.debug('LWCR CASE :' + JSON.serializePretty(allFieldJson));

            Id aqpCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Case').getRecordTypeId();
            webCase.recordTypeId = aqpCaseRecordTypeId;
            List<AQP_Tassonomia__c> tassonomiaList = [
                SELECT id
                FROM AQP_Tassonomia__c
                WHERE Name = :tassonomiaName
            ];
            if (!tassonomiaList.isEmpty()) {
                webCase.AQP_Tassonomia__c = tassonomiaList[0].id;
            }

            //INVIO AL BACKOFFICE
            List<Group> groupList = [
                SELECT Id
                FROM Group
                WHERE DeveloperName = 'Compartimento_BackOffice' AND Type = 'Queue'
            ];
            if (groupList.isEmpty()) {
                webCase.OwnerId = groupList[0].Id;
            }
            insert webCase;
            insertAllegatiArco(webCase.Id);
            aqpAdminCaseChangeOwner(webCase.Id);
            startAqpEngine(webCase.Id);
            System.debug('SERIALIZE CASE :' + JSON.serializePretty(webCase));
            Case createdCaseWithInfo = [
                SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
                FROM Case
                WHERE Id = :webCase.Id
            ];
            if (createdCaseWithInfo.AQP_Ticket_Id__c == null) {
                createdCaseWithInfo.AQP_Ticket_Id__c = createdCaseWithInfo.Casenumber;
                update createdCaseWithInfo;
            }
            return createdCaseWithInfo;
        }
    }

    public static Boolean insertAllegatiArco(Id caseId) {
        try {
            Map<Id, AQP_Checklist_Item__c> checkItemMap = new Map<Id, AQP_Checklist_Item__c>(
                [
                    SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c
                    FROM AQP_Checklist_Item__c
                    WHERE AQP_Case__c = :caseId AND AQP_Portale_Clienti__c = TRUE
                ]
            );

            List<ContentDocumentLink> cdLinkList = [
                SELECT Id, ContentDocumentId, LinkedEntityId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :checkItemMap.keySet()
            ];
            Set<Id> documentIdSet = new Set<Id>();
            Map<Id, Id> contentDocument_ChecklistItem_Map = new Map<Id, Id>();
            for (ContentDocumentLink cdLink : cdLinkList) {
                documentIdSet.add(cdLink.ContentDocumentId);
                contentDocument_ChecklistItem_Map.put(cdLink.ContentDocumentId, cdLink.LinkedEntityId);
            }

            List<ContentVersion> contentVersionList = [
                SELECT Id, ContentDocumentId, Title
                FROM ContentVersion
                WHERE ContentDocumentId IN :documentIdSet
            ];
            List<AQP_Allegato_Arco__c> arcoList = new List<AQP_Allegato_Arco__c>();
            List<Id> arcoContentDocumentIds = new List<Id>();
            for (ContentVersion cv : contentVersionList) {
                Id checklistId = contentDocument_ChecklistItem_Map.get(cv.ContentDocumentId);

                AQP_Allegato_Arco__c arco = new AQP_Allegato_Arco__c();
                arco.AQP_Case__c = caseId;
                arco.AQP_ContentVersion__c = cv.Id;
                arco.AQP_Stato_Invio_ARCO__c = 'Da Inviare';
                arco.AQP_IdClasse__c = checkItemMap.get(checklistId).AQP_IdClasse__c;
                arco.AQP_IdTitolo__c = checkItemMap.get(checklistId).AQP_IdTitolo__c;
                arco.AQP_Nome_Documento__c = checkItemMap.get(checklistId).AQP_Nome_Documento__c;
                arco.AQP_Titolo_Documento__c = cv.Title;
                arco.AQP_NumeroTentativiInvio_ARCO__c = 0;
                arco.AQP_Data_Invio_ARCO__c = null;
                arco.AQP_DescrizioneErrore_ARCO__c = null;
                arcoList.add(arco);
                arcoContentDocumentIds.add(cv.ContentDocumentId);
            }
            insert arcoList;

            // Crea ContentDocumentLink tra ContentDocument e record AQP_Allegato_Arco__c
            List<ContentDocumentLink> arcoLinks = new List<ContentDocumentLink>();
            for (Integer i = 0; i < arcoList.size(); i++) {
                arcoLinks.add(new ContentDocumentLink(
                    ContentDocumentId = arcoContentDocumentIds[i],
                    LinkedEntityId = arcoList[i].Id,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                ));
            }
            if (!arcoLinks.isEmpty()) {
                insert arcoLinks;
            }

            // Memorizza i codici acquisiti prima della cancellazione (checkItemMap contiene i portale clienti = true)
            
            delete checkItemMap.values();

           
            return true;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line  ' + e.getLineNumber());
            return false;
        }
    }
    @AuraEnabled
    public static Object getContatoreByContract(Id contractId) {
        try {
            List<Contract> contList = [
                SELECT AQP_Service_Point__c
                FROM Contract
                WHERE Id = :contractId
            ];
            if (contList.isEmpty()) {
                return null;
            }
            Id spId = contList[0].AQP_Service_Point__c;
            Id contRTId = AQP_Constants.CONTATORE_RT;
            List<vlocity_cmt__InventoryItem__c> contatoriList = [
                SELECT Id, vlocity_cmt__SerialNumber__c
                FROM vlocity_cmt__InventoryItem__c
                WHERE vlocity_cmt__ServicePointId__c = :spId AND RecordTypeId = :contRTId
            ];
            if (contatoriList.isEmpty()) {
                return null;
            }
            return contatoriList[0];
        } catch (Exception e) {
            system.debug('EXCEPTION : ' + e.getMessage() + 'at line ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static list<Case> getCaseBozza(string tassonomia) {
        try {
            string recordTypeBozza = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();

            List<String> tassonomieList = new List<String>();
            tassonomieList = tassonomia.split(';');

            return [
                SELECT id, LastModifiedDate, CaseNumber, AQP_TICKET_ID__c, AQP_Tassonomia__r.Name, Account.Name, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name, AQP_PC_Input_Parameters__c, Parent.CaseNumber
                FROM Case
                WHERE AQP_Tassonomia__r.Name IN :tassonomieList AND RecordTypeId = :recordTypeBozza AND CreatedById = :UserInfo.getUserId()
                ORDER BY LastModifiedDate DESC
            ];
            //return Database.query(queryString);
        } catch (Exception e) {
            return new List<Case>();
        }
    }

    @AuraEnabled
    public static Case createCaseBozza(String allFieldJson, String tassonomiaName) {
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class);
        System.debug('caseBozza: ' + draftCase);

        Id draftCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();

        draftCase.recordTypeId = draftCaseRecordTypeId;
        draftCase.AQP_SkipTrigger__c = true;
        draftCase.AQP_TechSkip__c = true;
        if (String.isBlank(draftCase.Origin)) {
            draftCase.Origin = 'WEB';
        }
        //draftCase.AQP_Skip_Engine__c = true;
        draftCase.AQP_Draft_Case__c = true;

        List<AQP_Tassonomia__c> tassonomiaList = [
            SELECT id, Processo__c
            FROM AQP_Tassonomia__c
            WHERE Name = :tassonomiaName
        ];
        if (!tassonomiaList.isEmpty()) {
            draftCase.AQP_Tassonomia__c = tassonomiaList[0].id;
            draftCase.AQP_Processo__c = tassonomiaList[0].Processo__c;
        }

        insert draftCase;
        Case createdCaseWithInfo = [
            SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
            FROM Case
            WHERE Id = :draftCase.Id
        ];
        if (createdCaseWithInfo.AQP_Ticket_Id__c == null) {
            createdCaseWithInfo.AQP_Ticket_Id__c = createdCaseWithInfo.Casenumber;
            update createdCaseWithInfo;
        }
        return createdCaseWithInfo;
    }

    @AuraEnabled
    public static Case updateCaseBozza(String allFieldJson, Id caseId) {
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_SkipTrigger__c = true;
        //draftCase.AQP_Skip_Engine__c = true;
        draftCase.AQP_TechSkip__c = true;
        draftCase.AQP_Draft_Case__c = true;
        update draftCase;

        Case createdCaseWithInfo = [
            SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c, AQP_Service_Point__c, AQP_Abitato__c
            FROM Case
            WHERE Id = :caseId
        ];
        Map<String, String> servicePointCityMap = new Map<String, String>();
        Boolean checkChangeAbitato = false;
        if (draftCase.AQP_Service_Point__c != null) {
            List<vlocity_cmt__ServicePoint__c> premiseQuery = [SELECT Id, vlocity_cmt__PremisesId__r.AQP_Frazione__c FROM vlocity_cmt__ServicePoint__c WHERE Id = :draftCase.AQP_Service_Point__c];
            for (vlocity_cmt__ServicePoint__c servicePointId : premiseQuery) {
                if (premiseQuery.size() > 0) {
                    servicePointCityMap.put(servicePointId.Id, servicePointId.vlocity_cmt__PremisesId__r.AQP_Frazione__c.toUpperCase());
                }
            }
            Map<String, Id> mapAbitato = new Map<String, Id>();
            List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Comune__c, AQP_Comune_SAP__c FROM AQP_Reparti__c WHERE AQP_Comune__c IN :servicePointCityMap.values() OR AQP_Comune_SAP__c IN :servicePointCityMap.values()];
            for (AQP_Reparti__c reparto : repartoList) {
                mapAbitato.put(reparto.AQP_Comune__c.toUpperCase(), reparto.Id);
                if (reparto.AQP_Comune_SAP__c != null) {
                    mapAbitato.put(reparto.AQP_Comune_SAP__c.toUpperCase(), reparto.Id);
                }
            }
            if (createdCaseWithInfo.AQP_Abitato__c != mapAbitato.get(servicePointCityMap.get(createdCaseWithInfo.AQP_Service_Point__c))) {
                createdCaseWithInfo.AQP_Abitato__c = mapAbitato.get(servicePointCityMap.get(createdCaseWithInfo.AQP_Service_Point__c));
                checkChangeAbitato = true;
            }
        }
        if (createdCaseWithInfo.AQP_Ticket_Id__c == null || checkChangeAbitato) {
            createdCaseWithInfo.AQP_Ticket_Id__c = createdCaseWithInfo.Casenumber;
            update createdCaseWithInfo;
        }
        return createdCaseWithInfo;
    }

    @AuraEnabled
    public static Boolean changeTassonomiaCaseBozza(Id caseId, String tassonomiaName) {
        try {
            List<Case> createdCaseWithInfo = [
                SELECT id, AQP_Tassonomia__r.Name, LastModifiedDate, Casenumber
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
            ];
            if (!createdCaseWithInfo.isEmpty()) {
                if (!createdCaseWithInfo[0].AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaName)) {
                    List<AQP_Tassonomia__c> tassonomiaList = [
                        SELECT id, Processo__c
                        FROM AQP_Tassonomia__c
                        WHERE Name = :tassonomiaName
                    ];
                    if (!tassonomiaList.isEmpty()) {
                        createdCaseWithInfo[0].AQP_Tassonomia__c = tassonomiaList[0].id;
                        createdCaseWithInfo[0].AQP_Processo__c = tassonomiaList[0].Processo__c;
                    }
                    update createdCaseWithInfo;
                    return true;
                }
            }

            return true;
        } catch (Exception e) {
            return false;
        }
    }

    @AuraEnabled
    public static Case getCaseInfo(List<String> fieldList, Id caseId) {
        try {
            String fieldQuery = '';
            for (String field : fieldList) {
                fieldQuery += field + ', ';
            }
            fieldQuery = fieldQuery.removeEnd(', ');

            String queryString = 'SELECT  ' + fieldQuery + ' FROM Case WHERE Id = :caseId ';
            return Database.query(queryString);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Object getCasesInfo(List<String> fieldList, Id caseId) {
        try {
            String fieldQuery = '';
            for (String field : fieldList) {
                fieldQuery += field + ', ';
            }
            fieldQuery = fieldQuery.removeEnd(', ');
            String queryString = '';
            if (caseId != null) {
                queryString = 'SELECT  ' + fieldQuery + ' FROM Case WHERE Id = :caseId ';
            } else {
                Set<Id> accountIdSet = new Set<Id>();
                Id currentUserId = UserInfo.getUserId();
                //MESSO ID SCHIATTATO DI RIVIELLO PER TEST
                Id testUserId = currentUserId; // == '005Fg00000VLIGSIA5' ? '005Fg00000VoQ0qIAF' : '005Fg00000Vp5VMIAZ';
                List<User> currentUser = [
                    SELECT Id, ContactId
                    FROM User
                    WHERE Id = :testUserId
                ];
                List<String> acceptableRecordTypes = new List<String>{ 'AQP_Privato', 'AQP_PA', 'AQP_Impresa', 'AQP_Condominio' };

                if (!currentUser.isEmpty() && currentUser[0].ContactId != null) {
                    List<AccountContactRelation> accountContactRelationList = [
                        SELECT AccountId
                        FROM AccountContactRelation
                        WHERE ContactId = :currentUser[0].ContactId
                    ];
                    List<Account> accountList = new List<Account>();
                    for (accountContactRelation acr : accountContactRelationList) {
                        accountIdSet.add(acr.AccountId);
                    }
                }
                queryString = 'SELECT  ' + fieldQuery + ' FROM Case WHERE OwnerId=:testUserId OR AccountId IN :accountIdSet ORDER BY AQP_Data_richiesta__c desc';
            }
            return Database.query(queryString);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 61
    public static void deleteDraftCases(Set<Id> caseIds) {
        if (caseIds == null || caseIds.isEmpty()) {
            return;
        }
        // 1. ContentDocument via ChecklistItem
        List<AQP_Checklist_Item__c> checklistItems = [
            SELECT Id FROM AQP_Checklist_Item__c WHERE AQP_Case__c IN :caseIds
        ];
        Set<Id> checklistItemIds = new Map<Id, AQP_Checklist_Item__c>(checklistItems).keySet();
        if (!checklistItemIds.isEmpty()) {
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink cdl : [
                SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :checklistItemIds
            ]) {
                docIds.add(cdl.ContentDocumentId);
            }
            if (!docIds.isEmpty()) {
                delete [SELECT Id FROM ContentDocument WHERE Id IN :docIds];
            }
        }

        // 2. Ulteriori Dettagli e relativi Ubicazione Impianto
        List<AQP_Ulteriori_Dettagli__c> ultDettList = [
            SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c IN :caseIds
        ];
        Set<Id> ultDettIds = new Map<Id, AQP_Ulteriori_Dettagli__c>(ultDettList).keySet();

        // 3. Appuntamenti e relativi Ubicazione Impianto
        List<AQP_Appuntamento__c> appuntamentiList = [
            SELECT Id FROM AQP_Appuntamento__c WHERE AQP_Case__c IN :caseIds
        ];
        Set<Id> appuntamentoIds = new Map<Id, AQP_Appuntamento__c>(appuntamentiList).keySet();

        // Raccoglie Ubicazione Impianto da UltDett e Appuntamenti
        Map<Id, AQP_Ubicazione_Impianto__c> ubicazioniMap = new Map<Id, AQP_Ubicazione_Impianto__c>();
        if (!ultDettIds.isEmpty()) {
            for (AQP_Ubicazione_Impianto__c u : [
                SELECT Id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c IN :ultDettIds
            ]) {
                ubicazioniMap.put(u.Id, u);
            }
        }
        if (!appuntamentoIds.isEmpty()) {
            for (AQP_Ubicazione_Impianto__c u : [
                SELECT Id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Appuntamento__c IN :appuntamentoIds
            ]) {
                ubicazioniMap.put(u.Id, u);
            }
        }
        if (!ubicazioniMap.isEmpty()) {
            delete ubicazioniMap.values();
        }

        // 4. Figli lookup su Case (SetNull/Cascade)
        List<AQP_Allegato_Arco__c> allegatiArco = [SELECT Id FROM AQP_Allegato_Arco__c WHERE AQP_Case__c IN :caseIds];
        if (!allegatiArco.isEmpty()) { delete allegatiArco; }

        List<AQP_ApprovazioneLettera__c> approvazioniLettera = [SELECT Id FROM AQP_ApprovazioneLettera__c WHERE AQP_Case__c IN :caseIds];
        if (!approvazioniLettera.isEmpty()) { delete approvazioniLettera; }

        List<AQP_Comunicazioni__c> comunicazioni = [SELECT Id FROM AQP_Comunicazioni__c WHERE AQP_Case__c IN :caseIds];
        if (!comunicazioni.isEmpty()) { delete comunicazioni; }

        List<AQP_Fattura_di_Rettifica__c> fattureRettifica = [SELECT Id FROM AQP_Fattura_di_Rettifica__c WHERE AQP_Case__c IN :caseIds];
        if (!fattureRettifica.isEmpty()) { delete fattureRettifica; }

        List<AQP_Log__c> logList = [SELECT Id FROM AQP_Log__c WHERE AQP_Case__c IN :caseIds];
        if (!logList.isEmpty()) { delete logList; }

        // 5. Pareri
        List<AQP_Parere_AET__c> pareriAet = [SELECT Id FROM AQP_Parere_AET__c WHERE AQP_Case__c IN :caseIds];
        if (!pareriAet.isEmpty()) { delete pareriAet; }

        List<AQP_Parere_CIS__c> pareriCis = [SELECT Id FROM AQP_Parere_CIS__c WHERE AQP_Case__c IN :caseIds];
        if (!pareriCis.isEmpty()) { delete pareriCis; }

        List<AQP_Parere_SASCU__c> pareriSascu = [SELECT Id FROM AQP_Parere_SASCU__c WHERE AQP_Case__c IN :caseIds];
        if (!pareriSascu.isEmpty()) { delete pareriSascu; }

        // 6. Altri figli
        List<AQP_Scheda_Manutenzione_Impianto_Tronchi__c> schedeManutenzione = [SELECT Id FROM AQP_Scheda_Manutenzione_Impianto_Tronchi__c WHERE AQP_Case__c IN :caseIds];
        if (!schedeManutenzione.isEmpty()) { delete schedeManutenzione; }

        List<AQP_Variazioni_Clienti__c> variazioniClienti = [SELECT Id FROM AQP_Variazioni_Clienti__c WHERE AQP_IDRICHIESTAASSOCIATA__c IN :caseIds];
        if (!variazioniClienti.isEmpty()) { delete variazioniClienti; }

        List<Task_WFSAP__c> taskWfsap = [SELECT Id FROM Task_WFSAP__c WHERE AQP_Case__c IN :caseIds];
        if (!taskWfsap.isEmpty()) { delete taskWfsap; }

        List<Fattura__c> fatture = [SELECT Id FROM Fattura__c WHERE Case__c IN :caseIds];
        if (!fatture.isEmpty()) { delete fatture; }

        List<Info_Non_Migrata__c> infoNonMigrata = [SELECT Id FROM Info_Non_Migrata__c WHERE AQP_Ticket_ID_ACS__c IN :caseIds];
        if (!infoNonMigrata.isEmpty()) { delete infoNonMigrata; }

        // 7. Appuntamenti e UltDett (dopo ubicazioni)
        if (!appuntamentiList.isEmpty()) { delete appuntamentiList; }
        if (!ultDettList.isEmpty()) { delete ultDettList; }

        // 8. Case
        delete [SELECT Id FROM Case WHERE Id IN :caseIds];
    }

    @AuraEnabled
    public static Boolean deleteDraft(Id caseId) {
        try {
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 61
            deleteDraftCases(new Set<Id>{ caseId });
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    @AuraEnabled
    public static Boolean deleteUploadedFile(Id recordId, Id caseId) {
        try {
            System.debug('STARTED DELETEUPLADEDFILE' + recordId + ' caseId: ' + caseId);
            //Recupero il checklistItem collegato:
            List<ContentDocumentLink> cdLinkRelatedChecklist = [
                SELECT Id, LinkedEntityId
                FROM ContentDocumentLink
                WHERE LinkedEntityId != :caseId AND LinkedEntityId != :UserInfo.getUserId() AND ContentDocumentId = :recordId
            ];
            if (!cdLinkRelatedChecklist.isEmpty() && cdLinkRelatedChecklist[0].LinkedEntityId != null) {
                AQP_Checklist_Item__c checkListItemToDelete = new AQP_Checklist_Item__c();
                checkListItemToDelete.Id = cdLinkRelatedChecklist[0].LinkedEntityId;
                delete checkListItemToDelete;
            }

            ContentDocument cd = new ContentDocument();
            cd.Id = recordId;
            delete cd;

            return true;
        } catch (Exception e) {
            system.debug('EXCEPTION : ' + e.getMessage() + 'at line ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static string validateContractRateizzazione(Id contractId) {
        try {
            List<Contract> contList = [
                SELECT
                    AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                    Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                    AQP_CustomerAccount__r.Name,
                    Account.vlocity_cmt__PremisesId__c,
                    AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                    Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                    AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                    Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c
                FROM Contract
                WHERE Id = :contractId
            ];
            String campiNonPresenti = '';

            if (contList.isEmpty()) {
                return 'Contract non trovato';
            }
            Contract cont = contList[0];

            if (cont.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c == null) {
                campiNonPresenti += 'CAP Destinatario, ';
            }
            if (cont.AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c == null) {
                campiNonPresenti += 'CAP Intestatario, ';
            }
            if (cont.AQP_CustomerAccount__r.Name == null) {
                campiNonPresenti += 'Denominazione Destinatario, ';
            }
            if (cont.Account.vlocity_cmt__PremisesId__c == null) {
                campiNonPresenti += 'Indirizzo Destinatario, ';
            }
            if (cont.AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c == null) {
                campiNonPresenti += 'Località Intestatario, ';
            }
            if (cont.Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c == null) {
                campiNonPresenti += 'Località Destinatario, ';
            }

            if (cont.AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c == null) {
                campiNonPresenti += 'Provincia Intestatario, ';
            }
            if (cont.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c == null) {
                campiNonPresenti += 'Provincia Destinatario, ';
            }

            if (campiNonPresenti == '') {
                return 'OK';
            }

            return 'Il Contratto scelto non è utlizzabile per richieste di Rateizzazione in quanto mancano le seguenti informazioni: ' + campiNonPresenti;
        } catch (Exception e) {
            system.debug('EXCEPTION : ' + e.getMessage() + 'at line ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static ContentDocumentLink getDocumentoRiconoscimento() {
        try {
            Id currentUserId = UserInfo.getUserId();
            User currentUser = [
                SELECT Id, ContactId
                FROM User
                WHERE Id = :currentUserId
                LIMIT 1
            ];

            if (currentUser.ContactId == null) {
                return null;
            }

            Contact relatedContact = [
                SELECT Id, AQP_PC_DataScadenzaId__c
                FROM Contact
                WHERE Id = :currentUser.ContactId
                LIMIT 1
            ];

            Date dataScadenza = relatedContact.AQP_PC_DataScadenzaId__c;
            Date todayDate = Date.today();

            // Valori utili a diagnosi quando il metodo ritorna null per data scaduta/mancante.
            System.debug(LoggingLevel.INFO, 'getDocumentoRiconoscimento - userId=' + currentUserId + ', contactId=' + currentUser.ContactId + ', dataScadenza=' + dataScadenza + ', today=' + todayDate);

            // Non recuperare il documento se la data è assente o già scaduta.
            if (dataScadenza == null || dataScadenza < todayDate) {
                return null;
            }

            List<ContentDocumentLink> contactLinkedFiles = [
                SELECT Id, ContentDocumentId, ContentDocument.Title
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :currentUser.ContactId AND ContentDocument.Title LIKE '1-3%' AND ContentDocument.FileExtension IN ('pdf', 'docx', 'jpg', 'jpeg', 'png')
                ORDER BY ContentDocument.CreatedDate DESC
                LIMIT 1
            ];

            if (!contactLinkedFiles.isEmpty()) {
                return contactLinkedFiles[0];
            }

            // Fallback legacy: in alcuni record storici il documento era collegato allo User.
            List<ContentDocumentLink> userLinkedFiles = [
                SELECT Id, ContentDocumentId, ContentDocument.Title
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :currentUserId AND ContentDocument.Title LIKE '1-3%' AND ContentDocument.FileExtension IN ('pdf', 'docx', 'jpg', 'jpeg', 'png')
                ORDER BY ContentDocument.CreatedDate DESC
                LIMIT 1
            ];

            if (!userLinkedFiles.isEmpty()) {
                return userLinkedFiles[0];
            }

            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, ContentDocumentLink> getAttachedDocumentByChecklist(Id caseId) {
        try {
            List<AQP_Checklist_Item__c> checkListItemByCase = [
                SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_Case__c = :caseId AND CreatedById = :UserInfo.getUserId()
            ];
            Set<Id> checklistByUserSet = new Set<Id>();

            Map<Id, String> itemByTypeMap = new Map<Id, String>();
            Map<String, ContentDocumentLink> documentId_documentTypeMap = new Map<String, ContentDocumentLink>();
            if (!checkListItemByCase.isEmpty()) {
                for (AQP_Checklist_Item__c checkListItem : checkListItemByCase) {
                    itemByTypeMap.put(checkListItem.Id, 'DOC_' + checkListItem.AQP_IdClasse__c + '_' + checkListItem.AQP_IdTitolo__c);
                }

                if (!itemByTypeMap.isEmpty()) {
                    List<ContentDocumentLink> linkedFiles = [
                        SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.Title
                        FROM ContentDocumentLink
                        WHERE LinkedEntityId IN :itemByTypeMap.keySet()
                    ];

                    if (!linkedFiles.isEmpty()) {
                        for (ContentDocumentLink cdl : linkedFiles) {
                            if (itemByTypeMap.containsKey(cdl.LinkedEntityId)) {
                                documentId_documentTypeMap.put(itemByTypeMap.get(cdl.LinkedEntityId), cdl);
                            }
                        }
                        return documentId_documentTypeMap;
                    }
                }
            }

            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String restrictFileUpload(Id contentDocumentId, Id caseId, String documentType) {
        try {
            if (contentDocumentId == null) {
                return 'KO';
            }
            if (caseId == null) {
                return 'KO';
            }

            ContentVersion cv = [
                SELECT Id, Title, ContentDocumentId, ContentSize, VersionData
                FROM ContentVersion
                WHERE ContentDocumentId = :contentDocumentId AND IsLatest = TRUE
                LIMIT 1
            ];

            if (cv == null) {
                return 'Nessuna ContentVersion trovata per il ContentDocumentId fornito.';
            }

            Integer sizeBytes = 0;
            if (cv.ContentSize != null) {
                sizeBytes = Integer.valueOf(cv.ContentSize);
            } else if (cv.VersionData != null) {
                sizeBytes = cv.VersionData.size();
            }

            Integer maxBytes = 5 * 1024 * 1024;

            if (sizeBytes > maxBytes) {
                ContentDocument cd = [
                    SELECT Id
                    FROM ContentDocument
                    WHERE Id = :contentDocumentId
                    LIMIT 1
                ];
                delete cd;
                return 'KO';
            }

            AQP_PC_Document_Checklist__mdt documentMdt = AQP_PC_Document_Checklist__mdt.getInstance(documentType);
            System.debug('documentMdt: ' + documentMdt);

            // Evita duplicati: se esiste già un checklist item portale con stessa IdClasse+IdTitolo per questo case, non ricreare
            if (documentMdt != null) {
                List<AQP_Checklist_Item__c> existingItems = [
                    SELECT Id
                    FROM AQP_Checklist_Item__c
                    WHERE AQP_Case__c = :caseId
                      AND AQP_Portale_Clienti__c = TRUE
                      AND AQP_IdClasse__c = :documentMdt.AQP_Id_Classe__c
                      AND AQP_IdTitolo__c = :documentMdt.AQP_Id_Titolo__c
                    LIMIT 1
                ];
                if (!existingItems.isEmpty()) {
                    return 'OK';
                }
            }

            // Data Richiesta: 20260421 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83 (fix DUPLICATE_VALUE)
            // Crea una copia del documento così ogni chiamata lavora su un ContentDocumentId distinto
            ContentVersion cvCopy = new ContentVersion();
            cvCopy.Title = cv.Title;
            cvCopy.PathOnClient = cv.Title;
            cvCopy.VersionData = cv.VersionData;
            cvCopy.FirstPublishLocationId = caseId;
            insert cvCopy;
            Id newContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cvCopy.Id LIMIT 1].ContentDocumentId;

            List<AQP_Checklist_Item__c> checkListItemList = new List<AQP_Checklist_Item__c>();
            AQP_Checklist_Item__c cItem = new AQP_Checklist_Item__c();
            cItem.AQP_Case__c = caseId;
            //cItem.AQP_Codice_Documento__c = documentMdt.;
            cItem.AQP_IdTitolo__c = documentMdt?.AQP_Id_Titolo__c;
            cItem.AQP_IdClasse__c = documentMdt?.AQP_Id_Classe__c;
            cItem.AQP_Acquisito__c = true;
            cItem.AQP_Portale_Clienti__c = true;
            Date todayDate = Date.today();
            cItem.AQP_Data_ricezione_documento__c = todayDate;
            cItem.AQP_Nome_Documento__c = documentMdt?.AQP_Nome_Documento__c + ' - ' + UserInfo.getName();
            //cItem.AQP_Nome_Documento__c = cv.Title;
            checkListItemList.add(cItem);
            insert checkListItemList;

            ContentDocumentLink cdlinkChecklist = new ContentDocumentLink(ContentDocumentId = newContentDocumentId, LinkedEntityId = checkListItemList[0].Id, ShareType = 'V', Visibility = 'AllUsers');
            insert cdlinkChecklist;
            return 'OK';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String invokeDomiciliazione(Id caseId) {
        AQP_sendCaseToAQPTech.responseDomiciliazioneWrapper responseWrap = AQP_sendCaseToAQPTech.createRequestChiusuraDomiciliazione(caseId);
        if (responseWrap.Esito == 'OK') {
            Case c = new Case();
            c.Id = caseId;
            c.AQP_SkipTrigger__c = true;
            c.AQP_TechSkip__c = true;

            c.Status = 'Chiuso';
            c.Esito__c = 'Positivo';
            update c;
        }
        //START 01/12/2025 AM - U117
        else {
            Case c = new Case();
            c.Id = caseId;
            c.AQP_SkipTrigger__c = true;
            c.AQP_TechSkip__c = true;

            c.AQP_Errore_Motore__c = responseWrap.DescrizioneEsito;
            update c;
        }
        //END 01/12/2025 AM - U117

        return JSON.serialize(responseWrap);
    }

    @Future(callout=true)
    public static void aqpAdminCaseChangeOwner(String caseId) {
        String methodName = 'assign_case_to_queue';
        String queueName = 'Compartimento_BackOffice';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('caseId', caseId);
        parMap.put('queueName', queueName);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
    }

    @Future(callout=true)
    public static void startAqpEngine(String caseId) {
        String methodName = 'start_engine';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('caseId', caseId);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
    }

    @AuraEnabled
    public static Contract getContractVoltura(String contractNumber) {
        List<Contract> contractList = new List<Contract>();
        if (String.isBlank(contractNumber)) {
            return null;
        }

        try {
            contractList = [
                SELECT Id, AQP_Numero_Contratto__c, AQP_Stato_Contratto__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, Account.AQP_Conto_Contrattuale__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c
                FROM Contract
                WHERE AQP_Numero_Contratto__c = :contractNumber AND AQP_Stato_Contratto__c != '05'
                LIMIT 1
            ];

            if (!contractList.isEmpty()) {
                return contractList[0];
            }

            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Boolean checkVolturaAvailable(String contractNumber) {
        List<Contract> contractList = new List<Contract>();
        if (String.isBlank(contractNumber)) {
            return true;
        }

        List<String> processiList = new List<String>{ AQP_Constants.NOME_PROCESSO_VOLTURA, AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA, AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO, 'RecessoServizio', 'RecessoUfficio' };

        try {
            contractList = [
                SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, Account.AQP_Conto_Contrattuale__c
                FROM Contract
                WHERE AQP_Numero_Contratto__c = :contractNumber
                LIMIT 1
            ];

            if (!contractList.isEmpty()) {
                List<AggregateResult> numberOfCasesOpenList = [
                    SELECT Count(Id) countCases
                    FROM Case
                    WHERE AQP_Contract__c = :contractList[0].Id AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Processo__c IN :processiList AND RecordType.DeveloperName != 'AQP_PC_Bozza'
                ];

                Integer numberOfCasesOpen = 0;
                if (!numberOfCasesOpenList.isEmpty()) {
                    numberOfCasesOpen = (Integer) numberOfCasesOpenList[0].get('countCases');
                }

                if (numberOfCasesOpen > 0) {
                    return false;
                } else {
                    return true;
                }
            }

            return true;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AQP_Ulteriori_Dettagli__c getUlterioriDettagli(String caseId) {
        try {
            List<AQP_Ulteriori_Dettagli__c> ultDettList = [
                SELECT id, AQP_Case__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Tipo_di_scarico__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
            ];
            if (!ultDettList.isEmpty()) {
                return ultDettList[0];
            }
            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class Comunicazione {
        public String subject { get; set; }
        public String body { get; set; }
    }

    public static Comunicazione mergeFieldEmailTemplate(String developerNameEmailTemplate, string whatId, string whoId) {
        EmailTemplate emailTemplateList = [
            SELECT Id, DeveloperName, Subject, Body
            FROM EmailTemplate
            WHERE DeveloperName = :developerNameEmailTemplate
            LIMIT 1
        ];
        Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(emailTemplateList.Id, whoId, whatId);
        Comunicazione c = replaceCustomValueEmail(email);
        c.body = c.body.replaceAll('\\r', '');
        system.debug('BODY WITHOUD R  : ' + c.body);
        c.body = c.body.replaceAll('\\n', '\n');
        system.debug('BODY WITHOUD N  : ' + c.body);
        c.body = c.body.replaceAll('\\t', '\t');
        system.debug('BODY WITHOUD T  : ' + c.body);
        return c;
    }
    public static Map<String, String> valueReplMap = new Map<String, String>();
    public static Comunicazione replaceCustomValueEmail(Messaging.SingleEmailMessage em) {
        Comunicazione comToReturn = new Comunicazione();
        String bodyRepl = em.getPlainTextBody();
        String subjectRepl = em.getSubject();
        if (subjectRepl.contains('VALORE DI REPLACE es %%VAL0%%')) {
            for (String k : valueReplMap.keySet()) {
                if (subjectRepl.contains(k)) {
                    subjectRepl = subjectRepl.replace(k, valueReplMap.get(k));
                }
            }
            comToReturn.subject = subjectRepl;
        } else {
            comToReturn.subject = subjectRepl;
        }
        if (bodyRepl.contains('%%ReactivationLink%%')) {
            for (String str : valueReplMap.keySet()) {
                if (bodyRepl.contains(str)) {
                    bodyRepl = bodyRepl.replace(str, valueReplMap.get(str));
                }
            }
            comToReturn.body = bodyRepl;
        } else {
            comToReturn.body = bodyRepl;
        }
        if (bodyRepl.contains('%%CodiceBP%%')) {
            for (String str : valueReplMap.keySet()) {
                if (bodyRepl.contains(str)) {
                    bodyRepl = bodyRepl.replace(str, valueReplMap.get(str));
                }
            }
            comToReturn.body = bodyRepl;
        } else {
            comToReturn.body = bodyRepl;
        }

        if (bodyRepl.contains('%%AccId%%')) {
            for (String str : valueReplMap.keySet()) {
                if (bodyRepl.contains(str)) {
                    bodyRepl = bodyRepl.replace(str, valueReplMap.get(str));
                }
            }
            comToReturn.body = bodyRepl;
        } else {
            comToReturn.body = bodyRepl;
        }

        if (bodyRepl.contains('%%ContId%%')) {
            for (String str : valueReplMap.keySet()) {
                if (bodyRepl.contains(str)) {
                    bodyRepl = bodyRepl.replace(str, valueReplMap.get(str));
                }
            }
            comToReturn.body = bodyRepl;
        } else {
            comToReturn.body = bodyRepl;
        }
        return comToReturn;
    }

    public static string sendSMS(string body, string numero, string caseId) {
        try {
            AQP_Comunicazioni__c cSMS = new AQP_Comunicazioni__c();
            cSMS.AQP_Body__c = body;
            cSMS.RecordTypeId = AQP_Constants.COMUNICAZIONE_SMS_RECORDTYPEID;
            cSMS.AQP_EmailTo__c = numero;
            if (caseId != null) {
                cSMS.AQP_Case__c = caseId;
            }
            cSMS.AQP_Stato__c = 'Da Inviare';
            insert cSMS;
            return 'OK';
        } catch (Exception e) {
            return 'KO';
        }
    }

    @Future(callout=true)
    public static void startAqpEngineFromStep(String caseId, String fase, String ordineOperazione, string faseSucc, string ordOperSucc) {
        String methodName = 'start_engine_from_step';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('caseId', caseId);
        parMap.put('fase', fase);
        parMap.put('ordineOperazione', ordineOperazione);
        parMap.put('faseSucc', faseSucc);
        parMap.put('ordineOperazioneSucc', ordOperSucc);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
    }

    @Future(callout=true)
    public static void startAqpEngineFromStepAuto(String caseId, String fase, String ordineOperazione) {
        String methodName = 'start_engine_from_step_auto';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('caseId', caseId);
        parMap.put('fase', fase);
        parMap.put('ordineOperazione', ordineOperazione);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
    }

    private static Id getBackOfficeQueueId() {
        List<Group> groupList = [
            SELECT Id
            FROM Group
            WHERE DeveloperName = 'Compartimento_BackOffice' AND Type = 'Queue'
            LIMIT 1
        ];
        return groupList.isEmpty() ? null : groupList[0].Id;
    }

    @AuraEnabled
    public static Case createCaseVoltura(String allFieldJson, Id caseId, String tassonomiaName) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        draftCase.AQP_Data_richiesta__c = System.now();

        //FIX GESTIONE MANUALE TICKET
        String caseParameter = draftCase.AQP_PC_Input_Parameters__c;
        Map<String, Object> caseParameterMap = (Map<String, Object>) JSON.deserializeUntyped(caseParameter);
        Boolean goToGestioneManuale = false;
        if (caseParameter != null) {
            if (caseParameterMap.containsKey('AccolloDebitoria')) {
                String accollo = (String) caseParameterMap.get('AccolloDebitoria');
                if (accollo.equalsIgnoreCase('PARZIALE') || accollo.equalsIgnoreCase('NO')) {
                    goToGestioneManuale = true;
                }
            }

            if (caseParameterMap.containsKey('Inaccessibile')) {
                String inaccessibilita = (String) caseParameterMap.get('Inaccessibile');
                if (inaccessibilita.equalsIgnoreCase('SI')) {
                    draftCase.AQP_Causale_Rilevazione_Lettura__c = 'Contatore inaccessibile all’Utente';
                    goToGestioneManuale = true;
                }
            }
        }

        //RM FIX GESTIONE ULTERIORI DETTAGLI
        List<AQP_Ulteriori_Dettagli__c> ultDettList = [
            SELECT id, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Uso_Servizio__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :draftCase.Id
        ];
        if (!ultDettList.isEmpty()) {
            if (ultDettList[0].AQP_Moduli_Impegnativi_Contr_Nr__c > 1) {
                goToGestioneManuale = true;
            }
            if (ultDettList[0].AQP_Uso_Servizio__c != '010_DOMESTICO' && ultDettList[0].AQP_Uso_Servizio__c != '011_DOMESTICO_NR') {
                goToGestioneManuale = true;
            }
        }

        //COLLEGO ABITATO AL CASE
        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

        //CREO ANCHE LA CHECKLIST PER VOLTURA -- MI SALVO PRIMA DI CANCELLARE I DOCUMENTI ACQUISITI 🥰
        List<AQP_Checklist_Item__c> checklistItemToDeleteList = [SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Acquisito__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :draftCase.Id];
        List<String> codiciCheckAcquisiti = new List<String>();
        for (AQP_Checklist_Item__c checkItemPortale : checklistItemToDeleteList) {
            if (checkItemPortale.AQP_Acquisito__c && checkItemPortale.AQP_IdClasse__c != null && checkItemPortale.AQP_IdTitolo__c != null) {
                codiciCheckAcquisiti.add(checkItemPortale.AQP_IdClasse__c.leftPad(2, '0') + '-' + checkItemPortale.AQP_IdTitolo__c.leftPad(2, '0'));
            }
        }

        if (goToGestioneManuale == false) {
            draftCase.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        }

        update draftCase;

        insertAllegatiArco(draftCase.Id);

        if (!codiciCheckAcquisiti.isEmpty()) {
            List<AQP_Checklist_Item__c> remainingItems = [
                SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c,AQP_Acquisito__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_Case__c = :caseId
            ];
            List<AQP_Checklist_Item__c> toUpdate = new List<AQP_Checklist_Item__c>();
            for (AQP_Checklist_Item__c cItem : remainingItems) {
                String cItemKey = cItem.AQP_IdClasse__c + '-' + cItem.AQP_IdTitolo__c;
                if (codiciCheckAcquisiti.contains(cItemKey)) {
                    cItem.AQP_Acquisito__c = true;
                    toUpdate.add(cItem);
                }
            }
            if (!toUpdate.isEmpty()) {
                update toUpdate;
            }
        }

        aqpAdminCaseChangeOwner(draftCase.Id);
        if (goToGestioneManuale == true) {
            //VADO IN 1 1
            startAqpEngine(draftCase.Id);
        } else {
            startAqpEngineFromStep(draftCase.Id, '99', '98', '1', '200');
        }

        Case updatedCaseWithInfo = [
            SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
            FROM Case
            WHERE Id = :caseId
        ];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    @AuraEnabled
    public static Case createCaseNC(String allFieldJson, Id caseId, String tassonomiaName) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();

        //COLLEGO ABITATO AL CASE
        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

        List<vlocity_cmt__ServicePoint__c> impiantoList = [
            SELECT id, AQP_Stato__c
            FROM vlocity_cmt__ServicePoint__c
            WHERE Id = :draftCase?.AQP_Service_Point__c
        ];
        if (impiantoList.size() > 0) {
            impiantoList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
            update impiantoList[0];
        }

        List<String> documentiAcquisiti = handleChecklistContrattualistica(draftCase.Id);

        update draftCase;

        handleChecklistContrattualistica(documentiAcquisiti, 'AQP_Nuovo_Contratto', draftCase.Id);

        insertAllegatiArco(draftCase.Id);
        aqpAdminCaseChangeOwner(draftCase.Id);
        startAqpEngineFromStep(draftCase.Id, '1', '20', '1#1', '28#21');
        Case updatedCaseWithInfo = [
            SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
            FROM Case
            WHERE Id = :caseId
        ];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    @AuraEnabled
    public static Case createCaseInnovazione(String allFieldJson, Id caseId, String tassonomiaName, Boolean flagNonConcordato, Boolean isSenzaPrev) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();

        if (!flagNonConcordato && !isSenzaPrev) {
            draftCase.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        }

        //COLLEGO ABITATO AL CASE
        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

        //CREO ANCHE LA CHECKLIST PER INNOVAZIONE -- MI SALVO PRIMA DI CANCELLARE I DOCUMENTI ACQUISITI
        List<AQP_Checklist_Item__c> checklistItemToDeleteList = [SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Acquisito__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :draftCase.Id];
        List<String> codiciCheckAcquisiti = new List<String>();
        for (AQP_Checklist_Item__c checkItemPortale : checklistItemToDeleteList) {
            if (checkItemPortale.AQP_Acquisito__c && checkItemPortale.AQP_IdClasse__c != null && checkItemPortale.AQP_IdTitolo__c != null) {
                codiciCheckAcquisiti.add(checkItemPortale.AQP_IdClasse__c.leftPad(2, '0') + '-' + checkItemPortale.AQP_IdTitolo__c.leftPad(2, '0'));
            }
        }

        update draftCase;
        insertAllegatiArco(draftCase.Id);

        if (isSenzaPrev) {
            aqpAdminCaseChangeOwner(draftCase.Id);
            startAqpEngine(draftCase.Id);
        } else {
            //GESTIONE DOCUMENTI
            List<AQP_Checklist_Item__c> checklistItemToCreateList = new List<AQP_Checklist_Item__c>();
            List<AQP_Checklist_Template__c> checklistTemplate = [
                SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c, AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c, AQP_Codice_Documento__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c
                FROM AQP_Checklist_Template__c
                WHERE AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c = 'AQP_Innovazione_Con_Preventivo'
            ];

            //CREO CHECKLIST CORRETTA
            System.debug('LISTA CODICI : ' + codiciCheckAcquisiti);
            for (AQP_Checklist_Template__c cTemp : checklistTemplate) {
                AQP_Checklist_Item__c cItem = new AQP_Checklist_Item__c();

                //GESTIONE ACQUISITO

                String cItemKey = cTemp.AQP_IdClasse__c + '-' + cTemp.AQP_IdTitolo__c;
                if (codiciCheckAcquisiti.contains(cItemKey)) {
                    cItem.AQP_Acquisito__c = true;
                }

                cItem.AQP_Case__c = draftCase.Id;
                cItem.AQP_Codice_Documento__c = cTemp.AQP_Codice_Documento__c;
                cItem.AQP_Nome_Documento__c = cTemp.AQP_Nome_Documento__c;
                cItem.AQP_IdTitolo__c = cTemp.AQP_IdTitolo__c;
                cItem.AQP_IdClasse__c = cTemp.AQP_IdClasse__c;
                cItem.AQP_Obbligatorio_per_l_accettazione__c = cTemp.AQP_Obbligatorio_per_l_accettazione__c;
                cItem.AQP_Obbligatorio_per_l_esecuzione__c = cTemp.AQP_Obbligatorio_per_l_esecuzione__c;
                checklistItemToCreateList.add(cItem);
            }

            if (!checklistItemToCreateList.isEmpty()) {
                insert checklistItemToCreateList;
            }
            
            aqpAdminCaseChangeOwner(draftCase.Id);
            if (flagNonConcordato) {
                startAqpEngine(draftCase.Id);
            } else {
                List<AQP_Appuntamento__c> appsAperti = [SELECT id, AQP_Concordato__c, AQP_Riservato__c, AQP_Id_Appuntamento__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Stato__c, AQP_Id_Fascia__c, AQP_Fascia_da_App_Riservato__c, AQP_Fascia_A_App_Riservato__c, AQP_Data_Appuntamento_Riservato__c, AQP_Id_App_Prima_Data__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :draftCase.Id AND (AQP_Stato__c = 'APERTO' OR AQP_Stato__c = 'RISERVATO')];
                if(appsAperti.size() > 0){
                    appsAperti[0].AQP_Stato__c = 'DA CONFERMARE';
                    update appsAperti;
                }
                startAqpEngineFromStepAuto(draftCase.Id, '1', '6');
            }
        }
        Case updatedCaseWithInfo = [
            SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c
            FROM Case
            WHERE Id = :caseId
        ];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    @AuraEnabled
    public static Case createCaseNA(String allFieldJson, Id caseId, String tassonomiaName, Boolean flagNonConcordato) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();
        if (!flagNonConcordato) {
            draftCase.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        }

        if (draftCase.ParentId != null) {
            List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                SELECT id, AQP_Stato__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE AQP_Impianto_Padre__c = :draftCase?.Parent?.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO
            ];
            if (!impiantiFigliList.isEmpty()) {
                impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                update impiantiFigliList;

                //COLLEGO ABITATO AL CASE
                // draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
                //System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

                draftCase.AQP_Service_Point__c = impiantiFigliList[0].Id;
                draftCase.AQP_Nuovo_Allaccio_Figlio__c = true;
            } else {
                throw new AuraHandledException('Non sono state trovate rastrelliere libere per procedere alla richiesta. Contattare Acquedotto Pugliese per ulteriori informazioni');
            }
        }

        //CREO ANCHE LA CHECKLIST PER NA -- MI SALVO PRIMA DI CANCELLARE I DOCUMENTI ACQUISITI
        List<AQP_Checklist_Item__c> checklistItemToDeleteList = [SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Acquisito__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :draftCase.Id];
        List<String> codiciCheckAcquisiti = new List<String>();
        for (AQP_Checklist_Item__c checkItemPortale : checklistItemToDeleteList) {
            if (checkItemPortale.AQP_Acquisito__c && checkItemPortale.AQP_IdClasse__c != null && checkItemPortale.AQP_IdTitolo__c != null) {
                codiciCheckAcquisiti.add(checkItemPortale.AQP_IdClasse__c.leftPad(2, '0') + '-' + checkItemPortale.AQP_IdTitolo__c.leftPad(2, '0'));
            }
        }

        /*if (!checklistItemToDeleteList.isEmpty()) {
            delete checklistItemToDeleteList;
        }*/

        update draftCase;
        insertAllegatiArco(draftCase.Id);
        if (flagNonConcordato) {
            aqpAdminCaseChangeOwner(draftCase.Id);
            startAqpEngine(draftCase.Id);
        } else {
            //CREO MANUALMENTE INDICATORE IA05/IA06
            List<Configurazione_Milestone__c> configurazioneMilestoneList = [
                SELECT Id, Name, Indicatore_Arera__c
                FROM Configurazione_Milestone__c
                WHERE Processo__c = 'NuovoAllaccio' AND Fase__c = '1' AND Operazione__c = '1'
            ];

            List<AQP_AreraMilestoneItem__c> areraMilestoneList = new List<AQP_AreraMilestoneItem__c>();
            for (Configurazione_Milestone__c confMilestone : configurazioneMilestoneList) {
                AQP_AreraMilestoneItem__c milestoneItem = new AQP_AreraMilestoneItem__c();
                milestoneItem.Active__c = true;
                milestoneItem.Case__c = draftCase.Id;
                milestoneItem.Data_Partenza__c = draftCase.AQP_Data_richiesta__c;
                milestoneItem.Indicatore_Arera__c = confMilestone.Indicatore_Arera__c;
                areraMilestoneList.add(milestoneItem);
            }

            if (!areraMilestoneList.isEmpty()) {
                insert areraMilestoneList;
            }

            List<AQP_Checklist_Item__c> checklistItemToCreateList = new List<AQP_Checklist_Item__c>();
            List<AQP_Checklist_Template__c> checklistTemplate = [
                SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c, AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c, AQP_Codice_Documento__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c
                FROM AQP_Checklist_Template__c
                WHERE AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio'
            ];

            //CREO CHECKLIST CORRETTA
            System.debug('LISTA CODICI : ' + codiciCheckAcquisiti);
            for (AQP_Checklist_Template__c cTemp : checklistTemplate) {
                AQP_Checklist_Item__c cItem = new AQP_Checklist_Item__c();

                //GESTIONE ACQUISITO

                String cItemKey = cTemp.AQP_IdClasse__c + '-' + cTemp.AQP_IdTitolo__c;
                if (codiciCheckAcquisiti.contains(cItemKey)) {
                    cItem.AQP_Acquisito__c = true;
                }

                cItem.AQP_Case__c = draftCase.Id;
                cItem.AQP_Codice_Documento__c = cTemp.AQP_Codice_Documento__c;
                cItem.AQP_Nome_Documento__c = cTemp.AQP_Nome_Documento__c;
                cItem.AQP_IdTitolo__c = cTemp.AQP_IdTitolo__c;
                cItem.AQP_IdClasse__c = cTemp.AQP_IdClasse__c;
                cItem.AQP_Obbligatorio_per_l_accettazione__c = cTemp.AQP_Obbligatorio_per_l_accettazione__c;
                cItem.AQP_Obbligatorio_per_l_esecuzione__c = cTemp.AQP_Obbligatorio_per_l_esecuzione__c;
                checklistItemToCreateList.add(cItem);
            }

            if (!checklistItemToCreateList.isEmpty()) {
                insert checklistItemToCreateList;
            }

            aqpAdminCaseChangeOwner(draftCase.Id);
            startAqpEngineFromStepAuto(draftCase.Id, '1', '115');
        }
        Case updatedCaseWithInfo = [SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c FROM Case WHERE Id = :caseId];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    @AuraEnabled
    public static Case createCaseRateizzazione(String allFieldJson, Id caseId, String tassonomiaName) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class);
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();

        //COLLEGO ABITATO AL CASE
        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

        String proceedScenario = '';
        if (String.isNotBlank(draftCase.AQP_PC_Input_Parameters__c)) {
            Map<String, Object> inputParams = (Map<String, Object>) JSON.deserializeUntyped(draftCase.AQP_PC_Input_Parameters__c);
            Object scenarioObj = inputParams.get('ProceedScenario');
            if (scenarioObj != null) {
                proceedScenario = String.valueOf(scenarioObj);
            }
        }
        System.debug('ProceedScenario: ' + proceedScenario);

        if (proceedScenario == 'MANUAL_PROCEED') {
            draftCase.AQP_Tipologia__c = 'Rateizzazione';
        }

        update draftCase;
        insertAllegatiArco(draftCase.Id);
        aqpAdminCaseChangeOwner(draftCase.Id);

        if (proceedScenario == 'AUTO_PROCEED' || proceedScenario == 'AUTO_PROCEED_WARNING') {
            startAqpEngineFromStepAuto(draftCase.Id, '99', '99');
        } else if (proceedScenario == 'MANUAL_PROCEED') {
            startAqpEngineFromStep(draftCase.Id, '2', '4', '2', '100');
        }

        Case updatedCaseWithInfo = [SELECT id, LastModifiedDate, Casenumber, AQP_Ticket_Id__c FROM Case WHERE Id = :caseId];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.Casenumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 75
    @AuraEnabled
    public static Case createCaseRimborso(String allFieldJson, Id caseId, String tassonomiaName) {
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class);
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();

        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        update draftCase;
        insertAllegatiArco(draftCase.Id);
        aqpAdminCaseChangeOwner(draftCase.Id);
        startAqpEngineFromStepAuto(draftCase.Id, '1', '2');
        //startAqpEngineFromStep(draftCase.Id, '1', '2', '2', '1');

        Case updatedCaseWithInfo = [SELECT Id, LastModifiedDate, CaseNumber, AQP_Ticket_Id__c FROM Case WHERE Id = :caseId];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.CaseNumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    @AuraEnabled
    public static Case creaCaseStampaPDR(String allFieldJson, Id caseId, String tassonomiaName) {
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class);
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.AQP_Data_richiesta__c = System.now();
        if (String.isBlank(draftCase.Origin)) draftCase.Origin = 'WEB';

        Id backOfficeQueueId = getBackOfficeQueueId();
        if (backOfficeQueueId != null) {
            draftCase.OwnerId = backOfficeQueueId;
        }

        draftCase.AQP_Abitato__c = getAbitatoId(draftCase.Id);
        System.debug('ABITATO: ' + draftCase.AQP_Abitato__c);

        update draftCase;
        insertAllegatiArco(draftCase.Id);
        aqpAdminCaseChangeOwner(draftCase.Id);
        startAqpEngineFromStepAuto(draftCase.Id, '99', '99');

        Case updatedCaseWithInfo = [SELECT Id, LastModifiedDate, CaseNumber, AQP_Ticket_Id__c, Origin, OwnerId, AQP_Indirizzo_Email__c, AQP_Numero_Piano_Rata_Testo__c FROM Case WHERE Id = :caseId];
        if (updatedCaseWithInfo.AQP_Ticket_Id__c == null) {
            updatedCaseWithInfo.AQP_Ticket_Id__c = updatedCaseWithInfo.CaseNumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    public class wrapperGestioneApp {
        @auraEnabled
        public Case ticket { get; set; }
        @auraEnabled
        public List<AQP_Appuntamento__c> appuntamenti { get; set; }
        @auraEnabled
        public Datetime limiteDataConcordata { get; set; }
    }

    @AuraEnabled
    public static wrapperGestioneApp getAppuntamenti(string caseId) {
        try {
            wrapperGestioneApp wrp = new wrapperGestioneApp();
            List<Case> cases = [
                SELECT
                    id,
                    RecordTypeId,
                    AQP_Appuntamento_Concordato__c,
                    Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                    AQP_Categoria__c,
                    AQP_Service_Point__r.AQP_Longitudine__c,
                    AQP_Service_Point__r.AQP_Latitiudine__c,
                    AQP_Macrocategoria__c,
                    Status,
                    AQP_Migrato__c,
                    Parent.RecordTypeId,
                    Parent.Status,
                    Parent.AQP_Migrato__c,
                    AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                    AQP_Service_Point__c,
                    AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                    AQP_Processo__c,
                    CaseNumber,
                    AQP_TICKET_ID__c,
                    Account.AQP_Business_Partner__c,
                    AQP_Contract__c,
                    AQP_Contract__r.AQP_CA__c,
                    ParentId,
                    Parent.AQP_TICKET_ID__c,
                    AQP_Data_richiesta__c,
                    AQP_Tassonomia__c,
                    AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                    AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                    AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                    Account.AQP_Ragione_Sociale__c,
                    Account.AQP_Indirizzo_Residenza__c,
                    Contact.FirstName,
                    Contact.LastName,
                    Account.RecordType.DeveloperName,
                    Account.Name,
                    Account.AQP_Sesso__c,
                    Account.AQP_Luogo_di_nascita__c,
                    Account.AQP_Data_di_nascita__c,
                    Account.AQP_Numero_Identificativo_Iscrizione__c,
                    Account.AQP_Codice_Fiscale__c,
                    Account.AQP_Codice_Fiscale_Numerico__c,
                    Contact.Phone,
                    Contact.AQP_Codice_Fiscale__c,
                    AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                    Account.AQP_Indirizzo_Residenza__StateCode__s,
                    Account.AQP_Email__c,
                    Account.Fax,
                    Account.AQP_Indirizzo_Residenza__PostalCode__s,
                    Account.AQP_Cellulare__c,
                    Account.AQP_Telefono__c,
                    Account.AQP_Indirizzo_Residenza__CountryCode__s,
                    Account.AQP_Indirizzo_Residenza__Street__s,
                    Account.AQP_Indirizzo_Residenza__City__s
                FROM Case
                WHERE Id = :caseId
            ];
            if (cases.size() == 0) {
                wrp.appuntamenti = new List<AQP_Appuntamento__c>();
                return wrp;
            } else {
                wrp.ticket = cases[0];
            }
            wrp.appuntamenti = [
                SELECT Id, AQP_CAUSALE_ESITO_APT__c, AQP_Causale_Esito_Appuntamento__c, AQP_Concordato__c, AQP_Causale__c, Name, AQP_Id_Fascia__c, AQP_TIPO_SERVIZIO__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Id_Appuntamento__c, AQP_Stato__c, AQP_Riservato__c, AQP_Causale_Esito__c
                FROM AQP_Appuntamento__c
                WHERE AQP_Case__c = :caseId
                ORDER BY AQP_Id_Appuntamento__c DESC
            ];
            List<AQP_Appuntamento__c> listToDelete = new List<AQP_Appuntamento__c>();
            for (AQP_Appuntamento__c app : wrp.appuntamenti) {
                if (app.AQP_Riservato__c && app.AQP_Stato__c != 'ANNULLATO' && app.AQP_Stato__c != 'ATTIVITA CONCLUSA') {
                    app.AQP_Stato__c = 'RISERVATO';
                    update app;
                } else {
                    if (!app.AQP_Riservato__c) {
                        listToDelete.add(app);
                    }
                }
            }
            delete listToDelete;
            Datetime now = Datetime.now();
            Datetime nowTemp = now.addDays(7);

            Long millis = (nowTemp.getTime() - now.getTime()) / 3;
            Id busHourId = [
                SELECT Id
                FROM BusinessHours
                WHERE IsDefault = TRUE
                LIMIT 1
            ]
            .Id;
            wrp.limiteDataConcordata = BusinessHours.add(busHourId, Datetime.now(), millis);
            return wrp;
        } catch (Exception e) {
            throw new AuraHandledException('Si è verificato un problema.');
        }
    }

    public class nuovoContrattoWrapper {
        @auraEnabled
        public String checkMessage { get; set; }
        @auraEnabled
        public Boolean checkSuccess { get; set; }
        @auraEnabled
        public String checkOutcome { get; set; }
        @auraEnabled
        public Case ticketNuovoAllaccio { get; set; }
        // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
        @auraEnabled
        public String provinciaImpianto { get; set; }
    }

    @AuraEnabled
    public static nuovoContrattoWrapper checkNuovoAllaccioPadre(String caseNumber) {
        NuovoContrattoWrapper ncWrap = new NuovoContrattoWrapper();
        ncWrap.checkMessage = '';
        ncWrap.checkSuccess = true;
        ncWrap.checkOutcome = '';

        try {
            List<Case> caseList = [
                SELECT Id, AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__InstallationType__c, AQP_Service_Point__r.AQP_Stato__c, AccountId, AQP_Service_Point__r.AQP_Impianto_Padre__c, AQP_Processo__c, Status
                FROM Case
                WHERE
                    AQP_Ticket_Id__c = :caseNumber
                    AND AQP_Macrocategoria__c = 'Contrattualistica'
                    AND AQP_Categoria__c = 'Nuova Somministrazione'
                    AND (AQP_Sottocategoria__c = 'Nuovo Allaccio'
                    OR AQP_Sottocategoria__c = 'Nuovo Allaccio Migrato')
                    AND (Esito__c = :AQP_Constants.CASE_ESITO_POSITIVO
                    OR Status = :AQP_Constants.CASE_STATO_CHIUSO)
            ];
            if (caseList.isEmpty()) {
                //VALIDAZIONE nuovoAllaccioPadreChiusoPositivo
                ncWrap.checkMessage = Label.AQP_PC_NC_Ticket_Errato;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }
            if (
                !((caseList[0].AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) ||
                caseList[0].AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) ||
                caseList[0].AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione')) &&
                caseList[0].AQP_Service_Point__c != null &&
                caseList[0].Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO))
            ) {
                //VALIDAZIONE nuovoAllaccioPadreChiusoPositivo
                ncWrap.checkMessage = Label.AQP_PC_NC_Ticket_Errato;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }

            if (caseList[0].AQP_Service_Point__c != null && caseList[0].AQP_Service_Point__r.AQP_Stato__c != null) {
                //VALIDAZIONE  checkStatoImpiantoLiberoNuovoContratto

                List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :caseList[0].AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO];
                if (!impiantiFigliList.isEmpty()) {
                    /* || caseList[0].AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) || caseList[0].AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione') */
                    ncWrap.checkMessage = Label.AQP_PC_NC_Check_Ok;
                    ncWrap.checkSuccess = true;
                    ncWrap.checkOutcome = 'OK';
                    ncWrap.ticketNuovoAllaccio = caseList[0];
                    return ncWrap;
                } else {
                    ncWrap.checkMessage = 'L\'impianto indicato non è Multiplo o non esistono slot liberi';
                    ncWrap.checkSuccess = false;
                    ncWrap.checkOutcome = 'KO';
                    return ncWrap;
                }
            } else {
                ncWrap.checkMessage = Label.AQP_PC_NC_No_Impianto;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static nuovoContrattoWrapper checkNuovoAllaccio(String caseNumber) {
        NuovoContrattoWrapper ncWrap = new NuovoContrattoWrapper();
        ncWrap.checkMessage = '';
        ncWrap.checkSuccess = true;
        ncWrap.checkOutcome = '';

        try {
            List<Case> caseList = [
                // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
                SELECT Id, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Stato__c, AccountId, AQP_Service_Point__r.AQP_Impianto_Padre__c,
                    AQP_Service_Point__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c
                FROM Case
                WHERE
                    AQP_Ticket_Id__c = :caseNumber
                    AND AQP_Macrocategoria__c = 'Contrattualistica'
                    AND AQP_Categoria__c = 'Nuova Somministrazione'
                    AND (AQP_Sottocategoria__c = 'Nuovo Allaccio'
                    OR AQP_Sottocategoria__c = 'Nuovo Allaccio Migrato')
                    AND (Esito__c = :AQP_Constants.CASE_ESITO_POSITIVO
                    OR Status = :AQP_Constants.CASE_STATO_CHIUSO)
            ];
            if (caseList.isEmpty()) {
                //VALIDAZIONE nuovoAllaccioPadreChiusoPositivo
                ncWrap.checkMessage = Label.AQP_PC_NC_Ticket_Errato;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }

            List<Contract> contrattiAttivi = [
                SELECT AQP_Stato_Contratto__c
                FROM Contract
                WHERE
                    AQP_Stato_Contratto__c = '03'
                    AND AQP_Asset__c IN (
                        SELECT id
                        FROM Asset
                        WHERE vlocity_cmt__ServicePointId__c = :caseList[0]?.AQP_Service_Point__c
                    )
            ];

            if (caseList[0].AQP_Service_Point__c != null && caseList[0].AQP_Service_Point__r.AQP_Stato__c != null) {
                //VALIDAZIONE checkTicketNuovoContrattoManuale
                List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                    SELECT Id, AQP_Stato__c
                    FROM vlocity_cmt__ServicePoint__c
                    WHERE AQP_Impianto_Padre__c = :caseList[0].AQP_Service_Point__c
                ];

                for (vlocity_cmt__ServicePoint__c impFigli : impiantiFigliList) {
                    if (impFigli.AQP_Stato__c == AQP_Constants.IMPIANTO_STATO_LIBERO) {
                        ncWrap.checkMessage = Label.AQP_PC_NC_Allaccio_Figlio;
                        ncWrap.checkSuccess = false;
                        ncWrap.checkOutcome = 'RASTRELLIERA';
                        return ncWrap;
                    }
                }

                //VALIDAZIONE  checkStatoImpiantoLiberoNuovoContratto
                if (!caseList[0].AQP_Service_Point__r.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_LIBERO)) {
                    ncWrap.checkMessage = Label.AQP_PC_NC_Impianto_Libero;
                    ncWrap.checkSuccess = false;
                    ncWrap.checkOutcome = 'KO';
                    return ncWrap;
                }

                if (String.isNotBlank(caseList[0].AQP_Service_Point__r.AQP_Impianto_Padre__c) || !impiantiFigliList.isEmpty()) {
                    ncWrap.checkMessage = Label.AQP_PC_NC_Impianto_Libero;
                    ncWrap.checkSuccess = false;
                    ncWrap.checkOutcome = 'KO';
                    return ncWrap;
                }
            } else {
                ncWrap.checkMessage = Label.AQP_PC_NC_No_Impianto;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }

            if (!contrattiAttivi.isEmpty()) {
                //VALIDAZIONE impiantoDelCasePadreSenzaContrattoAttivo
                ncWrap.checkMessage = Label.AQP_PC_NC_Impianto_Attivo;
                ncWrap.checkSuccess = false;
                ncWrap.checkOutcome = 'KO';
                return ncWrap;
            }

            ncWrap.checkMessage = Label.AQP_PC_NC_Check_Ok;
            ncWrap.checkSuccess = true;
            ncWrap.checkOutcome = 'OK';
            ncWrap.ticketNuovoAllaccio = caseList[0];
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
            ncWrap.provinciaImpianto = caseList[0].AQP_Service_Point__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
            return ncWrap;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //START 09/12/2025 AM - Variazioni Clienti
    @AuraEnabled
    public static Case createCaseVariazioniClienti(String allFieldJson, Id caseId) {
        //RIPRENDO IL TICKET DALLA BOZZA E LO CAMBIO NEL CASO CON I DATI AGGIORNATI
        Case draftCase = (Case) JSON.deserialize(allFieldJson, Case.class); //CI ASPETTIAMO SOLO LA MODIFICA DEI DATI INSERITI NEI WIZARD/FORM
        draftCase.Id = caseId;
        draftCase.AQP_Draft_Case__c = false;
        draftCase.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        draftCase.AQP_Data_richiesta__c = System.now();

        update draftCase;

        insertVarazioniClienti(caseId, JSON.serialize(draftCase.AQP_PC_Input_Parameters__c));

        aqpAdminCaseChangeOwner(draftCase.Id);
        startAqpEngine(draftCase.Id);
        Case updatedCaseWithInfo = [
            SELECT Id, LastModifiedDate, CaseNumber, AQP_TICKET_ID__c
            FROM Case
            WHERE Id = :caseId
        ];
        if (updatedCaseWithInfo.AQP_TICKET_ID__c == null) {
            updatedCaseWithInfo.AQP_TICKET_ID__c = updatedCaseWithInfo.CaseNumber;
            update updatedCaseWithInfo;
        }
        return updatedCaseWithInfo;
    }

    private class VariazioniJSONWrap {
        public String City;
        public String Street;
        public String PostalCode;
        public String civico;
        public String MotivazioneVariazioni;
        public Boolean IsVariazioni;
        public String CA;
        public String Bp;
        public String Contract;
        public String Name;
        public String Surname;
        public String CodiceFiscale;
        public String PartitaIva;
        public String RagioneSociale;
        public Integer NumeroComponenti;
    }

    public static Boolean insertVarazioniClienti(String caseId, String variazioniClientiJSON) {
        System.debug('##Dentro insertVarazioniClienti');
        if (String.isBlank(variazioniClientiJSON)) {
            return false;
        }

        System.debug('##Dentro insertVarazioniClienti - prima del wrap');
        VariazioniJSONWrap vcWrp = (VariazioniJSONWrap) JSON.deserialize(variazioniClientiJSON, VariazioniJSONWrap.class);

        System.debug('##Dentro insertVarazioniClienti - dopo il wrap => ' + vcWrp);
        if (vcWrp == null || vcWrp.IsVariazioni != true) {
            return false;
        }

        System.debug('##Dentro insertVarazioniClienti - prima di insert');
        System.debug('##Dentro insertVarazioniClienti - caseId => ' + caseId);
        AQP_Variazioni_Clienti__c vc = new AQP_Variazioni_Clienti__c(
            AQP_IDRICHIESTAASSOCIATA__c = caseId,
            AQP_LOCALITA__c = getFieldValueStr(vcWrp.City),
            AQP_VIA__c = getFieldValueStr(vcWrp.Street),
            AQP_CAP__c = getFieldValueStr(vcWrp.PostalCode),
            AQP_CIVICO__c = getFieldValueStr(vcWrp.civico),
            AQP_CODICE_FISCALE__c = getFieldValueStr(vcWrp.CodiceFiscale),
            AQP_NOME__c = getFieldValueStr(vcWrp.Name),
            AQP_COGNOME__c = getFieldValueStr(vcWrp.Surname),
            AQP_PARTITA_IVA__c = getFieldValueStr(vcWrp.PartitaIva),
            AQP_MOTIVO_RICHIESTA__c = getFieldValueStr(vcWrp.MotivazioneVariazioni),
            AQP_RAGSOCIALE_NOMINATIVO__c = getFieldValueStr(vcWrp.RagioneSociale),
            AQP_NUMERO_COMPONENTI_NUCLEO_FAMILIARE__c = getFieldValueInteger(vcWrp.NumeroComponenti)
        );

        try {
            insert vc;
            System.debug('##Dentro insertVarazioniClienti - dopo insert');
        } catch (Exception ex) {
            System.debug('##Dentro insertVarazioniClienti - eccezione => ' + ex);
            throw new AuraHandledException(ex.getMessage());
        }

        return true;
    }

    private static String getFieldValueStr(String value) {
        if (value == null) {
            return null;
        }

        if (String.isBlank(value)) {
            return null;
        }

        return value;
    }

    private static Decimal getFieldValueDecimal(Decimal value) {
        if (value == null) {
            return null;
        }

        return value;
    }

    private static Integer getFieldValueInteger(Integer value) {
        if (value == null) {
            return null;
        }

        return value;
    }
    //END 09/12/2025 AM - Variazioni Clienti

    //LDRAGO 20260122 - Disattivazione servizi START
    public static Boolean deactivateAllServices(String bpCode) {
        try {
            Id accountId = [SELECT Id FROM Account WHERE AQP_Business_Partner__c = :bpCode].Id;
            List<Contract> contracts = getCustomerContractList(accountId);
            List<String> numContratti = new List<String>();
            for (Contract c : contracts) {
                numContratti.add(c.Id);
            }
            if (numContratti.isEmpty()) {
                return null;
            }

            //disattivo alert forti consumi
            String alertResponse = AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi(numContratti, 'WEB');
            if (String.isBlank(alertResponse) || !alertResponse.equalsIgnoreCase('OK')) {
                return false;
            }

            //disattivo bolletta mail
            AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMail(numContratti, 'WEB');
            if (!AQP_PC_BollettaMail_Controller.isResponseOk(resp)) {
                return false;
            }

            system.debug('Tutti i servizi sono stati disattivati con successo');
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public class DeactivateServicesJob implements Queueable, Database.AllowsCallouts {
        private String bpCode;
        public DeactivateServicesJob(String bpCode) {
            this.bpCode = bpCode;
        }

        public void execute(QueueableContext qc) {
            Boolean ok = AQP_PC_ProcessiController.deactivateAllServices(bpCode);
            if (ok != true) {
                System.debug('Disattivazione servizi FALLITA per BP: ' + bpCode);
            }
        }
    }

    //LDRAGO 20260122 - Disattivazione servizi END

    //RM FIX GESTIONE ABITATO
    public static Id getAbitatoId(Id caseId) {
        System.debug('GET_ABITATO_ID: ' + caseId);
        List<Case> caseList = [SELECT Id, AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Service_Point__c FROM Case WHERE Id = :caseId LIMIT 1];

        System.debug('caseList CONTRACT SERVICE POINT: ' + caseList[0].AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
        System.debug('caseList SERVICE POINT: ' + caseList[0].AQP_Service_Point__c);
        if (!caseList.isEmpty() && (caseList[0].AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c != null || caseList[0].AQP_Service_Point__c != null)) {
            System.debug('STO IN CASE');
            String servicePointId = caseList[0].AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c != null ? caseList[0].AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c : caseList[0].AQP_Service_Point__c;
            if (servicePointId != null) {
                System.debug('STO IN servicePointId');
                List<vlocity_cmt__ServicePoint__c> impiantoList = [SELECT Id, vlocity_cmt__PremisesId__r.AQP_Frazione__c FROM vlocity_cmt__ServicePoint__c WHERE Id = :servicePointId];
                if (!impiantoList.isEmpty()) {
                    System.debug('STO IN impianto');
                    String frazioneImpianto = impiantoList[0].vlocity_cmt__PremisesId__r.AQP_Frazione__c.toUpperCase();
                    System.debug('STO IN FRAZIONE IMPIANTO' + frazioneImpianto);
                    Map<String, Id> mapAbitato = new Map<String, Id>();

                    List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Comune__c, AQP_Comune_SAP__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :frazioneImpianto OR AQP_Comune_SAP__c = :frazioneImpianto];
                    for (AQP_Reparti__c reparto : repartoList) {
                        System.debug('STO IN REPARTI');
                        mapAbitato.put(reparto.AQP_Comune__c.toUpperCase(), reparto.Id);
                        System.debug('STO IN mapAbitato : ' + JSON.serializePretty(mapAbitato));
                        if (reparto.AQP_Comune_SAP__c != null) {
                            mapAbitato.put(reparto.AQP_Comune_SAP__c.toUpperCase(), reparto.Id);
                        }
                    }
                    System.debug('STO IN mapAbitato : ' + JSON.serializePretty(mapAbitato));
                    return mapAbitato.get(frazioneImpianto);
                }
            }
            return null;
        }
        return null;
    }

    //RM GESTIONE CHECKLIST PER CONTRATTUALISTICA
    public static List<String> handleChecklistContrattualistica(Id caseId) {
        List<AQP_Checklist_Item__c> checklistItemToDeleteList = [SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Acquisito__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :caseId];
        List<String> codiciCheckAcquisiti = new List<String>();
        for (AQP_Checklist_Item__c checkItemPortale : checklistItemToDeleteList) {
            if (checkItemPortale.AQP_Acquisito__c && checkItemPortale.AQP_IdClasse__c != null && checkItemPortale.AQP_IdTitolo__c != null) {
                codiciCheckAcquisiti.add(checkItemPortale.AQP_IdClasse__c.leftPad(2, '0') + '-' + checkItemPortale.AQP_IdTitolo__c.leftPad(2, '0'));
            }
        }
        return codiciCheckAcquisiti;
    }

    //RM GESTIONE CHECKLIST PER CONTRATTUALISTICA
    public static void handleChecklistContrattualistica(List<String> codiciCheckAcquisiti, String processoDevName, Id caseId) {
        //GESTIONE DOCUMENTI
        List<AQP_Checklist_Item__c> checklistItemToCreateList = new List<AQP_Checklist_Item__c>();
        List<AQP_Checklist_Template__c> checklistTemplate = [
            SELECT Id, AQP_IdClasse__c, AQP_IdTitolo__c, AQP_Nome_Documento__c, AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c, AQP_Codice_Documento__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c
            FROM AQP_Checklist_Template__c
            WHERE AQP_Tassonomia__r.AQP_Record_Type_DeveloperName__c = :processoDevName
        ];

        //CREO CHECKLIST CORRETTA
        System.debug('LISTA CODICI : ' + codiciCheckAcquisiti);
        for (AQP_Checklist_Template__c cTemp : checklistTemplate) {
            AQP_Checklist_Item__c cItem = new AQP_Checklist_Item__c();

            //GESTIONE ACQUISITO

            String cItemKey = cTemp.AQP_IdClasse__c + '-' + cTemp.AQP_IdTitolo__c;
            if (codiciCheckAcquisiti.contains(cItemKey)) {
                cItem.AQP_Acquisito__c = true;
            }

            cItem.AQP_Case__c = caseId;
            cItem.AQP_Codice_Documento__c = cTemp.AQP_Codice_Documento__c;
            cItem.AQP_Nome_Documento__c = cTemp.AQP_Nome_Documento__c;
            cItem.AQP_IdTitolo__c = cTemp.AQP_IdTitolo__c;
            cItem.AQP_IdClasse__c = cTemp.AQP_IdClasse__c;
            cItem.AQP_Obbligatorio_per_l_accettazione__c = cTemp.AQP_Obbligatorio_per_l_accettazione__c;
            cItem.AQP_Obbligatorio_per_l_esecuzione__c = cTemp.AQP_Obbligatorio_per_l_esecuzione__c;
            checklistItemToCreateList.add(cItem);
        }

        if (!checklistItemToCreateList.isEmpty()) {
            insert checklistItemToCreateList;
        }
    }
}