/**
 * Created by Do.Migliaccio on 03/10/2024.
 */
@IsTest
public with sharing class AQP_ReadCsvMotoreControllerTest {
    @TestSetup
    public static void makeData() {
        AQP_Tassonomia__c ta02 = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('MulticanaleDaRiclassificare')
            .withTipoRichiesta('Multicanale')
            .withSottoclasse('Richiesta')
            .withSommarioRichiesta('Informazioni Da Web')
            .withRecordTypeUlterioriDettagli('Ulteriori_Dettagli_Nuovo_Allaccio')
            .buildAndSave();

        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Verifica Contatore Montato')
            .withTipoRichiesta('Verifica')
            .withSottoclasse('Contatore')
            .withSommarioRichiesta('Montato')
            .withVerbale('Verbale Verifica Contatore')
            .withName('Verifica - Contatore - Montato')
            .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withOrigin('Telefono').withStep(1).buildAndSave();

        Task t01c01 = new Task(WhatId = c01.id, AQP_Fase__c = '1', AQP_OrdineOperazione__c = '1', AQP_Tipo_Azione__c = 'Automatico');
        insert t01c01;

        Task t02c01 = new Task(WhatId = c01.id, AQP_Fase__c = '1', AQP_OrdineOperazione__c = '5', AQP_Tipo_Azione__c = 'Automatico');
        insert t02c01;

        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c01.Id).buildAndSave();

        AQP_Comune_Catastale__c cc = new AQP_Comune_Catastale__c(Name = 'COPERTINO');
        insert cc;
    }

    @IsTest
    public static void test_goBackOperation() {
        String engineRow =
            '{\n' +
            '  "Processo": "Verifica Contatore Montato",\n' +
            '  "CanaleIngresso": "Compartimento Front Office",\n' +
            '  "Fase": "1",\n' +
            '  "OrdineOperazione": "1",\n' +
            '  "LabelAzione": "Prossima Azione",\n' +
            '  "Azione": "SceltaAzione",\n' +
            '  "Parametri": "Chiudi Case#Presa Appuntamento",\n' +
            '  "TipoAzione": "Manuale",\n' +
            '  "FaseSuccessiva": "5#1",\n' +
            '  "OperazioneSuccessiva": "1#4",\n' +
            '  "Step": "1",\n' +
            '  "IndicatoreArera": "NULL"\n' +
            '}';

        String caseNumber = [SELECT CaseNumber FROM Case LIMIT 1].CaseNumber;

        Test.startTest();
        AQP_ReadCsvMotoreController.goBackOperation(engineRow, caseNumber);
        Test.stopTest();
    }

    @IsTest
    public static void test_goForwardOperation() {
        String engineRow =
            '{\n' +
            '  "Processo": "Verifica Contatore Montato",\n' +
            '  "CanaleIngresso": "Compartimento Front Office",\n' +
            '  "Fase": "1",\n' +
            '  "OrdineOperazione": "1",\n' +
            '  "LabelAzione": "Prossima Azione",\n' +
            '  "Azione": "SceltaAzione",\n' +
            '  "Parametri": "Chiudi Case#Presa Appuntamento",\n' +
            '  "TipoAzione": "Manuale",\n' +
            '  "FaseSuccessiva": "5#1",\n' +
            '  "OperazioneSuccessiva": "1#4",\n' +
            '  "Step": "1",\n' +
            '  "IndicatoreArera": "NULL"\n' +
            '}';

        String caseNumber = [SELECT CaseNumber FROM Case LIMIT 1].CaseNumber;

        Test.startTest();
        AQP_ReadCsvMotoreController.goForwardOperation(engineRow, caseNumber);
        Test.stopTest();
    }

    @IsTest
    public static void test_getProcessiPicklist() {
        Test.startTest();
        AQP_ReadCsvMotoreController.getProcessiPicklist();
        Test.stopTest();
    }

    @IsTest
    public static void test_createTechChain() {
        Case c = [SELECT Id, CaseNumber FROM Case LIMIT 1];

        Test.startTest();
        AQP_ReadCsvMotoreController.createTechChain(c.CaseNumber);
        Test.stopTest();
    }

    @IsTest
    public static void test_createMigrationCase() {
        String engineRow =
            '{\n' +
            '  "Processo": "MulticanaleDaRiclassificare",\n' +
            '  "CanaleIngresso": "Compartimento Front Office",\n' +
            '  "Fase": "1",\n' +
            '  "OrdineOperazione": "1",\n' +
            '  "LabelAzione": "Prossima Azione",\n' +
            '  "Azione": "SceltaAzione",\n' +
            '  "Parametri": "Chiudi Case#Presa Appuntamento",\n' +
            '  "TipoAzione": "Manuale",\n' +
            '  "FaseSuccessiva": "5#1",\n' +
            '  "OperazioneSuccessiva": "1#4",\n' +
            '  "Step": "1",\n' +
            '  "IndicatoreArera": "NULL"\n' +
            '}';
        Test.startTest();
        AQP_ReadCsvMotoreController.createMigrationCase(engineRow, true, true, true);
        Test.stopTest();
    }

    @IsTest
    public static void test_invokeValidation() {
        Case c = [SELECT Id, CaseNumber, AQP_Processo__c FROM Case LIMIT 1];
        c.AQP_TICKET_ID__c = c.CaseNumber;
        c.AQP_Fase__c = '1';
        update c;
        Validazione__c vl = new Validazione__c(Fase__c = '1', Operazione__c = '1', Parametri__c = '', Validazione__c = 'verificaVerbale', FaseSuccessiva__c = '1', OperazioneSuccessiva__c = '4', AQP_Processo__c = c.AQP_Processo__c, AQP_Sequenza__c = 1);
        insert vl;
        Test.startTest();
        AQP_ReadCsvMotoreController.invokeValidation(c.CaseNumber);
        Test.stopTest();
    }
}