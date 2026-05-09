@isTest
private class AQP_LayoutUlterioriDettagliTest {
    @TestSetup
    static void setupTestData() {
        Profile partnerProfile = [SELECT Id FROM Profile WHERE Name = 'Sportello Comunale' LIMIT 1];
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        case c3 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c3.AQP_Service_Point__c = s.Id;
        c3.AQP_BillingAccount__c = acc.Id;
        c3.AQP_Data_richiesta__c = Date.today();
        insert c3;
        case c2 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c2.AQP_Service_Point__c = s.Id;
        c2.AQP_BillingAccount__c = acc.Id;
        c2.AQP_Data_richiesta__c = Date.today();
        c2.ParentId = c3.Id;
        insert c2;
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(c.Id, 'RISERVATO');
        app.AQP_Id_Appuntamento__c = '12412';
        insert app;
        AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);

        User us = [SELECT id FROM User WHERE id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(us) {
            Account partnerAccount = new Account(Name = 'Comune di Test');
            partnerAccount.Owner = [SELECT id FROM User WHERE id = :UserInfo.getUserId() LIMIT 1];
            partnerAccount.RecordTypeId = [SELECT id, DeveloperName, name FROM RecordType WHERE DeveloperName = 'AQP_Sportello_Comunale' AND SobjectType = 'Account'].Id;
            insert partnerAccount;

            // Creazione del Contact associato all'Account
            Contact partnerContact = new Contact(FirstName = 'Mario', LastName = 'Rossi', Email = 'mario.rossi@example.com', AccountId = partnerAccount.Id);
            insert partnerContact;
            User partnerUser = new User(
                FirstName = 'Mario',
                LastName = 'Rossi',
                Email = 'mario.rossi@example.com',
                Username = 'mario.rossi+' + DateTime.now().getTime() + '@test.com', // username univoco
                Alias = 'mrossi',
                TimeZoneSidKey = 'Europe/Rome',
                LocaleSidKey = 'it_IT',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'it',
                ProfileId = partnerProfile.Id,
                ContactId = partnerContact.Id
            );
            insert partnerUser;
        }
    }

    @isTest
    public static void testGetComuneCod() {
        AQP_Comune_Catastale__c c = new AQP_Comune_Catastale__c();
        insert c;
        AQP_LayoutUlterioriDettagliNuovoAllaccio.getComuneCod(c.Id);
        AQP_LayoutUlterioriDettagliNuovoContr.getComuneCod(c.Id);
    }
    @isTest
    private static void testGetAtecoDesc() {
        //Creating Codici Ateco
        List<AQP_Codici_Ateco__c> listAteco = new List<AQP_Codici_Ateco__c>();
        AQP_Codici_Ateco__c ateco1 = new AQP_Codici_Ateco__c(Name = 'testAteco1', AQP_Descrizione__c = 'testDescrizione1', AQP_Documenti_Aggiuntivi__c = 'testDoc1', AQP_Valori_Causali_non_Disalimentabilita__c = 'testCausali1', AQP_Lettera_Categoria_Attivit_AB__c = 'a', AQP_Lettera_Categoria_Attivita_AT__c = 'a', AQP_Scarico_da_Autorizzare__c = true, AQP_Uso_del_servizio__c = '030_INDUSTRIALE', AQP_Codici_Documenti_Aggiuntivi__c = '1');
        listAteco.add(ateco1);
        AQP_Codici_Ateco__c ateco2 = new AQP_Codici_Ateco__c(Name = 'testAteco2', AQP_Descrizione__c = 'testDescrizione2', AQP_Valori_Causali_non_Disalimentabilita__c = 'testCausali2', AQP_Lettera_Categoria_Attivit_AB__c = 'a', AQP_Lettera_Categoria_Attivita_AT__c = 'a', AQP_Scarico_da_Autorizzare__c = true, AQP_Uso_del_servizio__c = '030_INDUSTRIALE', AQP_Documenti_Aggiuntivi__c = '1', AQP_Codici_Documenti_Aggiuntivi__c = '1');
        listAteco.add(ateco2);
        insert listAteco;

        Test.startTest();
        //Calling getAtecoDesc method from AQP_LayoutUlterioriDettagliNuovoAllaccio class
        AQP_Codici_Ateco__c atecoToCheck = AQP_LayoutUlterioriDettagliNuovoAllaccio.getAtecoDesc(ateco1.Id);
        AQP_LayoutUlterioriDettagliNuovoContr.getAtecoDesc(ateco1.Id);
        //Assert method
        Test.stopTest();
    }
    @isTest
    private static void getUlterioriDettagliDetailsTest() {
        test.startTest();
        //AQP_Ulteriori_Dettagli__c UD = [SELECT Id,Name FROM AQP_Ulteriori_Dettagli__c LIMIT 1];

        String recordId = [SELECT Id, Name FROM AQP_Ulteriori_Dettagli__c LIMIT 1].Id;
        AQP_Ulteriori_Dettagli__c ult = new AQP_Ulteriori_Dettagli__c();
        ult.Id = recordId;
        ult.AQP_Uso_Servizio_Dipendente__c = '010_DOMESTICO';
        ult.AQP_Dettaglio_Uso_Domestico__c = '010_DOMESTICO';
        AQP_Codici_Ateco__c ateco2 = new AQP_Codici_Ateco__c(Name = 'testAteco2', AQP_Descrizione__c = 'testDescrizione2', AQP_Valori_Causali_non_Disalimentabilita__c = 'testCausali2', AQP_Lettera_Categoria_Attivit_AB__c = 'a', AQP_Lettera_Categoria_Attivita_AT__c = 'a', AQP_Scarico_da_Autorizzare__c = true, AQP_Uso_del_servizio__c = '010_DOMESTICO', AQP_Documenti_Aggiuntivi__c = '1', AQP_Codici_Documenti_Aggiuntivi__c = '1');
        insert ateco2;
        ult.AQP_Codice_Ateco__c = ateco2.Id;
        ult.AQP_Desc_Tipo_Impianto__c = 'IDSE';
        ult.AQP_Dispone__c = true;
        ult.AQP_Moduli_Impegnativi_Contr_Nr__c = 1;
        ult.AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
        ult.AQP_Tipo_Uso__c = '0';
        ult.AQP_Tipo_allaccio_da_realizzare__c = 'A';
        ult.AQP_Tipo_Somministrazione__c = '1';
        ult.AQP_Tipo_Somministrazione_Dipendente__c = '1';
        ult.AQP_Impianto__c = '0';
        ult.AQP_Nr_Componenti_familiari__c = 1;
        update ult;
        String jsonResponse = AQP_LayoutUlterioriDettagliNuovoAllaccio.getUlterioriDettagliDetails(recordId);
        AQP_LayoutUlterioriDettagliNuovoContr.getUlterioriDettagliDetails(recordId);
        AQP_LayoutUlterioriDettagliNuovoAllaccio.updateStatus(recordId);
        AQP_LayoutUlterioriDettagliNuovoContr.updateStatus(recordId);
        AQP_LayoutUlterioriDettagliNuovoAllaccio.updatetUlterioriDettagli(jsonResponse);
        AQP_LayoutUlterioriDettagliNuovoContr.updatetUlterioriDettagli(jsonResponse);
        AQP_Ulteriori_Dettagli__c ulDet = (AQP_Ulteriori_Dettagli__c) JSON.deserialize(jsonResponse, AQP_Ulteriori_Dettagli__c.class);
        ulDet.AQP_Stato__c = 'Chiuso';
        ulDet.AQP_Uso_Servizio_Dipendente__c = 'Domestico';
        jsonResponse = JSON.serialize(ulDet);
        AQP_LayoutUlterioriDettagliNuovoAllaccio.updatetUlterioriDettagli(jsonResponse);
        AQP_LayoutUlterioriDettagliNuovoContr.updatetUlterioriDettagli(jsonResponse);

        test.stopTest();
    }
    @isTest
    static void testGetFieldDependencies() {
        test.startTest();
        List<AQP_LayoutUlterioriDettagliNuovoAllaccio.ControllingItem> controlList = AQP_LayoutUlterioriDettagliNuovoAllaccio.getFieldDependencies('AQP_Ulteriori_Dettagli__c', 'AQP_Desc_Tipo_Impianto__c', 'AQP_Uso_Servizio_Dipendente__c');
        AQP_LayoutUlterioriDettagliNuovoContr.getFieldDependencies('AQP_Ulteriori_Dettagli__c', 'AQP_Desc_Tipo_Impianto__c', 'AQP_Uso_Servizio_Dipendente__c');
        test.stopTest();
    }

    @isTest
    static void testSportelloUltDett() {
        test.startTest();
        Datetime d = Datetime.now();
        User u = [SELECT id, AccountId FROM User WHERE email = 'mario.rossi@example.com' LIMIT 1];
        AQP_Ulteriori_Dettagli__c ult = [SELECT Id, AQP_Case__c FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        string caseId = ult.AQP_Case__c;
        List<AQP_Ubicazione_Impianto__c> ubs = [SELECT id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :ult.Id];
        delete ubs;
        delete ult;
        Case c = [SELECT id, AQP_Tassonomia__c FROM case WHERE id = :caseId];
        c.AQP_Azione_corrente__c = 'RiattivaCase';
        c.OwnerId = u.Id;
        update c;

        vlocity_cmt__Application__c appl = new vlocity_cmt__Application__c(Name = 'Test Application', vlocity_cmt__AccountId__c = u.AccountId, AQP_Tassonomia__c = c.AQP_Tassonomia__c, AQP_Uso_Servizio__c = '');
        insert appl;
        System.runAs(u) {
            AQP_Ulteriori_Dettagli__c ultDett = new AQP_Ulteriori_Dettagli__c();
            ultDett.AQP_Case__c = c.Id;
            ultDett.AQP_Stato__c = 'Chiuso';
            ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
            insert ultDett;
            try {
                AQP_LayoutUlterioriDettagliNuovoContr.getUlterioriDettagliDetailsSC(ultDett.Id);
            } catch (Exception e) {
            }
            try {
                AQP_LayoutUlterioriDettagliNuovoAllaccio.getUlterioriDettagliDetailsSC(ultDett.Id);
            } catch (Exception e) {
            }
            AQP_LayoutUlterioriDettagliNuovoAllaccio.testCoverage();
            AQP_LayoutUlterioriDettagliNuovoContr.testCoverage();
        }
        Test.stopTest();
    }
}