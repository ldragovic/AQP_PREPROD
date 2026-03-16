@isTest
private with sharing class AQP_RicercaViaSitControllerTest {
    @isTest
    static void getUbicazioneDettagliInfoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        insert ub;
        Test.startTest();
        AQP_RicercaViaSitController.getUbicazioneDettagliInfo(null);
        AQP_RicercaViaSitController.getUbicazioneDettagliInfo(ub.Id);
        Test.stopTest();
    }

    @isTest
    static void getIndirizziSapTest() {
        new AQP_TestDataFactory.StradarioBuilder('1', '10', 'Via Leonardo', 'Cardito').buildAndSave();
        Test.startTest();
        AQP_RicercaViaSitController.getIndirizziSap('Via Leonardo', 'Cardito', '7');
        AQP_RicercaViaSitController.getIndirizziSap('', '', '');
        try { AQP_RicercaViaSitController.getIndirizziSap(null, null, null); } catch(Exception ex) { }
        Test.stopTest();
    }

    @isTest
    static void updateAddressInfoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        ub.AQP_Localita__c = 'Napoli';
        insert ub;
        AQP_Info_Manto_Stradale__c mantoStradale = new AQP_Info_Manto_Stradale__c();
        mantoStradale.AQP_Comune__c = 'Napoli';
        insert mantoStradale;
        vlocity_cmt__Premises__c premise = new vlocity_cmt__Premises__c();
        premise.vlocity_cmt__StreetAddress__c = 'Via Leonardo';
        insert premise;
        Test.startTest();
        AQP_RicercaViaSitController.updateAddressInfo(ub.Id, null, null, null);
        AQP_Reparti__c record = new AQP_TestDataFactory.RepartiBuilder().build();
        record.AQP_Longitudine_Centroide__c = '123456';
        record.AQP_Latitudine_Centroide__c = '654321';
        insert record;
        ub.AQP_Reparto__c = record.Id;
        update ub;
        AQP_RicercaViaSitController.updateAddressInfo(ub.Id, null, null, null);
        Test.stopTest();
    }

    @isTest
    static void updateStradarioInfoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        insert ub;
        vlocity_cmt__Premises__c premise = new vlocity_cmt__Premises__c();
        premise.vlocity_cmt__StreetAddress__c = 'Via Leonardo';
        insert premise;
        AQP_Stradario__c str = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'Via Leonardo', 'Cardito').buildAndSave();
        Test.startTest();
        AQP_RicercaViaSitController.updateStradarioInfo(ub.Id, str.Id, null);
        AQP_RicercaViaSitController.updateStradarioInfo(null, null, null);
        Test.stopTest();
    }

    @isTest
    static void resetUbicazioniImpiantoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        ub.AQP_Latitudine__c = 'Test';
        ub.AQP_Longitutine__c = 'Test';
        insert ub;
        Test.startTest();
        AQP_RicercaViaSitController.resetUbicazioniImpianto(null);
        AQP_RicercaViaSitController.resetUbicazioniImpianto(ub.Id);
        AQP_Stradario__c record = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'VIA XI FEBBRAIO', 'Napoli').build();
        record.AQP_STREET__c = AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI;
        insert record;
        ub.AQP_Stradario__c = record.Id;
        update ub;
        AQP_RicercaViaSitController.resetUbicazioniImpianto(ub.Id);
        Test.stopTest();
    }

    @isTest
    static void associaCoordinateCentroideTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Reparti__c record = new AQP_TestDataFactory.RepartiBuilder().build();
        record.AQP_Longitudine_Centroide__c = '123456';
        record.AQP_Latitudine_Centroide__c = '654321';
        insert record;
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        ub.AQP_Latitudine__c = 'Test';
        ub.AQP_Longitutine__c = 'Test';
        ub.AQP_Reparto__c = record.Id;
        //ub.AQP_Localita_Abitato__c = 'Napoli';
        insert ub;
        Test.startTest();
        AQP_RicercaViaSitController.associaCoordinateCentroide(ub.Id);
        Test.stopTest();
    }

    @isTest
    static void associaStradaDenominarsiTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withOrigin('Telefono')
                .withStep(1)
                .buildAndSave();
        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Ulteriori_Dettagli__c = ud.Id;
        ub.AQP_Latitudine__c = 'Test';
        ub.AQP_Longitutine__c = 'Test';
        ub.AQP_Reparto__c = new AQP_TestDataFactory.RepartiBuilder().buildAndSave().Id;
        //ub.AQP_Localita_Abitato__c = 'Napoli';
        insert ub;
        AQP_Stradario__c record = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'VIA XI FEBBRAIO', 'Napoli').build();
        record.AQP_STREET__c = AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI;
        insert record;
        Test.startTest();
        AQP_RicercaViaSitController.associaStradaDenominarsi(ub.Id, 'Napoli');
        Test.stopTest();
    }
}