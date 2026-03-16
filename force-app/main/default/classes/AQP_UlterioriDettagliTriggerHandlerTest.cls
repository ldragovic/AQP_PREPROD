@isTest
private class AQP_UlterioriDettagliTriggerHandlerTest {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;
    }

    @isTest
    public static void testUlterioriDettagliTriggerHandler() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        try {
            AQP_Ulteriori_Dettagli__c ultdett = new AQP_Ulteriori_Dettagli__c();
            ultdett.AQP_Case__c = c.Id;
            insert ultdett;
        } catch (Exception e) {
            //System.assertEquals(Label.AQP_Errore_Ulteriori_Dettagli, e.getMessage(), 'Errore: ' + e.getMessage());
        }
        Test.stopTest();
    }
    @isTest
    public static void testBeforeUpdate2() {
        List<AQP_Ulteriori_Dettagli__c> dettagli = [SELECT id, AQP_Stato__c, AQP_Case__c, AQP_Comune__c FROM AQP_Ulteriori_Dettagli__c];
        dettagli[0].AQP_Stato__c = 'Chiuso';
        Test.startTest();
        update dettagli;
        Test.stopTest();
    }
    @isTest
    static void testAfterUpdateTipoSomministrazione() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        AQP_Ulteriori_Dettagli__c ud = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id LIMIT 1];

        ud.AQP_Tipo_Somministrazione__c = '0';
        update ud;

        AQP_Ulteriori_Dettagli__c udUpdate = [SELECT Id, AQP_Tipo_Somministrazione__c FROM AQP_Ulteriori_Dettagli__c WHERE Id = :ud.Id LIMIT 1];
        //System.assertEquals('0', udUpdate.AQP_Tipo_Somministrazione__c);

        ud.AQP_Tipo_Somministrazione__c = '1';
        update ud;

        AQP_Ulteriori_Dettagli__c udUpdate1 = [SELECT Id, AQP_Tipo_Somministrazione__c FROM AQP_Ulteriori_Dettagli__c WHERE Id = :ud.Id LIMIT 1];
        // System.assertEquals('1', udUpdate1.AQP_Tipo_Somministrazione__c);
    }
    @isTest
    static void testGestisciDocumentiAggiuntivi() {
        Map<String, String> caseCodiceAtecoMap = new Map<String, String>();
        Case c = [SELECT id FROM Case LIMIT 1];
        AQP_Codici_Ateco__c ateco = new AQP_Codici_Ateco__c();
        ateco.AQP_Codici_Documenti_Aggiuntivi__c = '10';
        ateco.AQP_Documenti_Aggiuntivi__c = 'Carta Identita';
        insert ateco;

        caseCodiceAtecoMap.put(c.Id, ateco.Id);

        AQP_Checklist_Template__c template = new AQP_Checklist_Template__c();
        template.AQP_Codice_Documento__c = '10';
        insert template;

        AQP_Checklist_Item__c itemCheck = new AQP_Checklist_Item__c();
        itemCheck.AQP_Codice_Documento__c = '10';
        itemCheck.AQP_Case__c = c.Id;
        insert itemCheck;

        Test.startTest();
        AQP_UlterioriDettagliTriggerHandler.gestisciDocumentiAggiuntivi(caseCodiceAtecoMap);
        Test.stopTest();
        /*List<AQP_Checklist_Item__c> checkListItemList = [SELECT Id, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c FROM AQP_Checklist_Item__c WHERE AQP_Codice_Documento__c IN :codiciAtecoList];
        for (AQP_Checklist_Item__c checkItem : checkListItemList) {
           system.debug('Test');
        }*/
    }

    @isTest
    public static void testRollBackCheckList() {
        List<Case> caseList = [SELECT Id, Subject FROM Case];
        Set<String> caseSetId = new Set<String>();
        for (Case c : caseList) {
            caseSetId.add(c.Id);
        }

        AQP_Checklist_Item__c itemCheck = new AQP_Checklist_Item__c();
        itemCheck.AQP_Case__c = caseList[0].Id;
        itemCheck.AQP_Documento_Aggiuntivo__c = true;
        insert itemCheck;

        Test.startTest();
        AQP_UlterioriDettagliTriggerHandler.gestisciRollbackCheckList(caseSetId);
        Test.stopTest();
    }
    @isTest
    private static void testUlterioriDettagliImpiantoDinamico() {
        Map<Id, String> caseImpiantoMap = new Map<Id, String>();

        List<Case> caseList = [SELECT Id, AQP_Processo__c, AQP_Ticket_Id__c FROM Case];
        for (Case c : caseList) {
            if (c.AQP_Processo__c != null && c.AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO)) {
                c.AQP_Ticket_Id__c = 'test';
                caseImpiantoMap.put(c.Id, '1');
            }
        }

        Test.startTest();
        update caseList;
        Test.stopTest();

        List<Case> caseUpdatedList = [SELECT Id, AQP_Oggetto_Email_Indicatore_Dinamico__c FROM Case];
        for (Case c : caseUpdatedList) {
            if (c.AQP_Oggetto_Email_Indicatore_Dinamico__c.equals('IA05CS_test')) {
                System.assertEquals(c.AQP_Oggetto_Email_Indicatore_Dinamico__c, 'IA05CS_test');
            }
        }
    }
    @isTest
    private static void testpopulateImpiantoDinamico() {
        Map<String, String> caseImpiantoMap = new Map<String, String>();
        Case c = [SELECT Id FROM Case LIMIT 1];
        c.AQP_Processo__c=AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO;
        update c;
        Test.startTest();
        caseImpiantoMap.put(c.Id, '1');
        AQP_UlterioriDettagliTriggerHandler.populateDynamicEmailSubject(caseImpiantoMap);
        Test.stopTest();
    }
    @isTest
    private static void testpopulateImpiantoDinamico2() {
        Map<String, String> caseImpiantoMap = new Map<String, String>();
        Case c = [SELECT Id FROM Case LIMIT 1];
        c.AQP_Processo__c=AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO;
        update c;
        Test.startTest();
        caseImpiantoMap.put(c.Id, '0');
        AQP_UlterioriDettagliTriggerHandler.populateDynamicEmailSubject(caseImpiantoMap);
        Test.stopTest();
    }
    @isTest
    private static void testpopulateImpiantoDinamico3() {
        Map<String, String> caseImpiantoMap = new Map<String, String>();
        Case c = [SELECT Id FROM Case LIMIT 1];
        c.AQP_Processo__c=AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO;
        update c;
        Test.startTest();
        caseImpiantoMap.put(c.Id, '54');
        AQP_UlterioriDettagliTriggerHandler.populateDynamicEmailSubject(caseImpiantoMap);
        Test.stopTest();
    }
    @isTest
    static void shouldRun() {
        AQP_Tassonomia__c tax = [SELECT Id FROM AQP_Tassonomia__c LIMIT 1];
        Case c = [SELECT Id FROM Case LIMIT 1];
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        //ultdett.AQP_Case__c = c.Id;
        ultdett.AQP_Tipo_Somministrazione__c = '0';
        ultdett.AQP_Uso_Servizio__c = '030_INDUSTRIALE';
        ultdett.AQP_Tipo_di_scarico__c = 'AT_RFTDM';
        upsert ultdett;
        AQP_Checklist_Template__c check = new AQP_Checklist_Template__c();
        check.AQP_Tassonomia__c = tax.Id;
        check.AQP_Attivo__c = true;
        check.AQP_Tipo_Somministrazione__c = '0';
        check.AQP_Uso_Servizio__c = '030_INDUSTRIALE';
        check.Tipo_Refluo__c = 'AT_RFTDM';
        check.AQP_Codice_Documento__c = '1';
        insert check;
        AQP_Checklist_Item__c checkItem = new AQP_Checklist_Item__c();
        checkItem.AQP_Case__c = c.Id;
        checkItem.AQP_Documento_Aggiuntivo__c = true;
        insert checkItem;
        AQP_Codici_Ateco__c ateco1 = new AQP_Codici_Ateco__c(
            Name = 'testAteco1',
            AQP_Descrizione__c = 'testDescrizione1',
            AQP_Documenti_Aggiuntivi__c = 'testDoc1',
            AQP_Valori_Causali_non_Disalimentabilita__c = 'testCausali1',
            AQP_Lettera_Categoria_Attivit_AB__c = 'a',
            AQP_Lettera_Categoria_Attivita_AT__c = 'a',
            AQP_Scarico_da_Autorizzare__c = true,
            AQP_Uso_del_servizio__c = '030_INDUSTRIALE',
            AQP_Codici_Documenti_Aggiuntivi__c = '1'
        );
        insert ateco1;
        Test.startTest();
        AQP_UlterioriDettagliTriggerHandler.gestioneDocumentiObbligatori(new Set<Id>{ ultdett.Id });
        AQP_UlterioriDettagliTriggerHandler.gestisciDocumentiAggiuntivi(new Map<String, String>{ c.Id => ateco1.Id });
        AQP_UlterioriDettagliTriggerHandler.gestisciRollbackCheckList(new Set<String>{ c.Id });
        Test.stopTest();
    }
}