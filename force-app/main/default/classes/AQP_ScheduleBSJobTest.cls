/**
 * Created by Do.Migliaccio on 02/10/2024.
 */
@IsTest
public with sharing class AQP_ScheduleBSJobTest {
    @TestSetup
    static void makeData(){
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoContratto', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
    }

    @IsTest
    public static void testSchedule_Per_Fattura_Sblocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Fattura';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Sblocco');
        Test.stopTest();
    }    

    @IsTest
    public static void testSchedule_Per_Fattura_Blocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Fattura';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        //AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        //System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Blocco');
        Test.stopTest();
    }  

    @IsTest
    public static void testSchedule_Per_Contratto_Sblocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withContract(contr.Id)
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Contratto';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContratto());
        //AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        //System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Sblocco');
        Test.stopTest();
    }    

    @IsTest
    public static void testSchedule_Per_Contratto_Blocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withContract(contr.Id)
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Contratto';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContratto());
        //AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        //System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Blocco');
        Test.stopTest();
    }  

    @IsTest
    public static void testSchedule_Per_Conto_Contrattuale_Sblocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withBillingAccount(acc.Id)
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Conto Contrattuale';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContoContrattuale());
        //AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        //System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Sblocco');
        Test.stopTest();
    }    

    @IsTest
    public static void testSchedule_Per_Conto_Contrattuale_Blocco() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withBillingAccount(acc.Id)
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Conto Contrattuale';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContoContrattuale());
        //AQP_ScheduleBSJob myClass01 = new AQP_ScheduleBSJob (bsMap, newCasesList, mapFattCase);
        //System.schedule('Test Schedule', chron, myClass01);
        AQP_BSBatchCaseQueueable.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase), 'Blocco');
        Test.stopTest();
    } 

    @IsTest
    public static void twoCase() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withBillingAccount(acc.Id)
            .buildAndSave();
        Case caseLetturazione2 = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato(new AQP_TestDataFactory.RepartiBuilder('Lazio', 'ROMA').buildAndSave().Id)
            .withDataRichiesta(System.now())
            .withTipologia('Rateizzazione')
            .withBillingAccount(acc.Id)
            .buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Conto Contrattuale';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{
            'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco }
        };
        List<Case> newCasesList = new List<Case>{ caseLetturazione, caseLetturazione2 };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{
            caseLetturazione.Id => new List<Fattura__c>{ fatt }
        };

        String chron = '0 0 23 * * ?';

        Test.startTest();
        try {
            System.enqueueJob(new AQP_BSBatchCaseQueueable(newCasesList, bsMap, mapFattCase, 'Sblocco'));
        } catch(Exception ex) {
            System.debug(LoggingLevel.DEBUG, ex.getMessage());
            System.debug(LoggingLevel.DEBUG, ex.getStackTraceString());
        }
        Test.stopTest();
    } 

    @isTest
    static void shouldOtherTest() {
        Test.startTest();
        new AQP_BloccoSbloccoSAP();
        AQP_BloccoSbloccoSAP.setLog('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', '', '', '', 'AQP_Integration_Log');
        AQP_BloccoSbloccoSAP.sendEmailKO('', '', '', '', '');
        AQP_BloccoSbloccoSAP.sendEmailKO('', 'pippo@yopmail.com###', '', '', '');
        AQP_BloccoSbloccoSAP.sendEmailKO('', 'pippo@yopmail.com', '', '', '');
        Test.stopTest();
    }
}