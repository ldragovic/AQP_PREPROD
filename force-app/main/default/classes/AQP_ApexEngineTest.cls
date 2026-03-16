/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description:
 *    *Data: 18/06/2024
 *    *TestClass: Classe di test per AQP_ApexEngine
 *
 *
 *************/
@isTest
public with sharing class AQP_ApexEngineTest {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        //AQP_TestSetupClass.creaCaseConTassonomia(tax);

        Case c = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        c.AQP_OwnerTemp__c = UserInfo.getUserId();
        insert c;
    }

    @IsTest
    static void apexOrchestratorTest() {
        String methodName = 'apexOrchestrator';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }

        Test.stopTest();
    }

    @IsTest
    static void opAutomaticaTest() {
        String methodName = 'IP_OperAutomatica';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void opAutomaticaSuccessTest() {
        String methodName = 'IP_OperAutomatica';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();

        input.put('prossimaOperazione', 'FineProcesso');
        input.put('OrdineOperazione', '0');
        input.put('Fase', '0');
        input.put('Processo', 'Nessuno');
        input.put('CanaleIngresso', 'Compartimento FrontOffice');
        input.put('Azione', 'FineProceso');

        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void ipMilestoneTest() {
        String methodName = 'chiamaIPMilestone';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void aggiornaTaskRitornoTest3() {
        String methodName = 'AggiornaTaskRitorno';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void recuperaEsitoTest2() {
        String methodName = 'RecuperaEsito';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void getConfigurazioniTest() {
        String methodName = 'getConfigurazioniMil';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void getBloccoSbloccoConfTest() {
        String methodName = 'getBloccoSbloccoConf';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        List<Case> c = [SELECT id FROM Case LIMIT 1];

        input.put('Fase', '1');
        input.put('CaseId', c[0].Id);
        input.put('Operazione', '2');
        input.put('Processo', 'Test');

        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void getBloccoSbloccoConfSuccessTest() {
        String methodName = 'getBloccoSbloccoConf';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }
    @IsTest
    static void getBloccoSbloccoConfFatt() {
        String methodName = 'getBloccoSbloccoConf';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();
        List<Case> c = [SELECT id,AQP_Ultima_Fase_Manuale__c FROM Case LIMIT 1];
        c[0].AQP_Ultima_Fase_Manuale__c='99';
        update c[0];
        input.put('Fase', '1');
        input.put('CaseId', c[0].Id);
        input.put('Operazione', '2');
        input.put('Processo', 'Test');
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void updateOwnerTest() {
        String methodName = 'updateOwner';
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();

        List<Case> c = [SELECT id FROM Case LIMIT 1];
        input.put('ContextId', c[0].Id);
        Test.startTest();
        try {
            engine.invokeMethod(methodName, input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void ErrorMethodTest() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();

        Test.startTest();
        try {
            engine.ErrorMethod('Error', input, outMap, options);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @IsTest
    static void operazioneSuccessivaTest() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        AQP_ApexEngine engine = new AQP_ApexEngine();

        AQP_ApexEngine.OperAuto opAuto = new AQP_ApexEngine.OperAuto();

        opAuto.OrdineOperazione = '1';
        opAuto.Fase = '1';
        opAuto.Processo = 'Test';
        opAuto.CanaleIngresso = 'CRM';
        opAuto.caseId = null;
        opAuto.TipoOper = 'Automatico';
        opAuto.Azione = 'Fine Processo';
        opAuto.Stato = false;

        Test.startTest();
        try {
            engine.operazioneSuccessiva(opAuto);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }

    @isTest
    static void IP_OperAutomaticaTest() {
        AQP_ApexEngine.OperAuto opAuto = new AQP_ApexEngine.OperAuto();
        opAuto.OrdineOperazione = '1';
        opAuto.Fase = '1';
        opAuto.Processo = 'Test';
        opAuto.CanaleIngresso = 'CRM';
        opAuto.caseId = null;
        opAuto.TipoOper = 'Automatico';
        opAuto.Azione = 'Fine Processo';
        opAuto.Stato = false;
        Test.startTest();
        try {
            new AQP_ApexEngine().IP_OperAutomatica(new Map<String, Object>{
                'prossimaOperazione' => JSON.deserializeUntyped(Json.serialize(opAuto))
            }, new Map<String, Object>(), new Map<String, Object>());
        } catch(Exception ex) { }
        Test.stopTest();
    }

    @isTest
    static void RecuperaEsitoTest() {
        Test.startTest();
        new AQP_ApexEngine().RecuperaEsito(new Map<String, Object>{
            'Processo' => '',
            'Esito' => '',
            'nomeIntegrazione' => '',
            'caseId' => '',
            'DR_Gestisci_Task' => new Map<String, Object> {
                'task' => new Map<String, Object>{
                    'AQP_Parametri__c' => '1#2'
                }
            }
        }, new Map<String, Object>(), new Map<String, Object>());
        new AQP_ApexEngine().RecuperaEsito(new Map<String, Object>{
            'Processo' => '',
            'Esito' => '',
            'nomeIntegrazione' => '1',
            'caseId' => '',
            'DR_Gestisci_Task' => new Map<String, Object> {
                'task' => new Map<String, Object>{
                    'AQP_Parametri__c' => '1#2'
                }
            }
        }, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void AggiornaTaskRitornoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert c;
        Task t = [SELECT Id FROM Task WHERE WhatId = :c.Id LIMIT 1];
        if(t == null) { t = new Task(); }
        t.AQP_Azione__c = 'RiattivaCase';
        t.AQP_Fase__c = '6';
        t.AQP_OrdineOperazione__c = '5';
        t.AQP_Fase_Successiva__c = '6#6#6#6';
        t.AQP_Operazione_Successiva__c = '5#8#6#7';
        t.AQP_Parametri__c = 'Attesa ESITO WF#OK#KO CEC#KO CONT';
        t.Status = 'Open';
        t.AQP_Tipo_Azione__c = 'Manuale';
        t.Subject = 'In attesa Esito SAP';
        t.WhatId = c.Id;
        upsert t;
        AQP_ApexEngineCallable.Engine eng = new AQP_ApexEngineCallable.Engine();
        eng.Azione = 'riattivacase';
        eng.Parametri = '';
        eng.ContextId = c.Id;
        eng.FaseSuccessiva = '';
        eng.OperazioneSuccessiva = '';
        eng.TipoAzione = '';
        eng.Fase = '';
        eng.OrdineOperazione = '';        
        Map<String, Object> input = (Map<String, Object>)JSON.deserializeUntyped(json.serialize(eng));
        input.put('ritorno', '');
        input.put('messaggio', '');
        Test.startTest();
        new AQP_ApexEngine().AggiornaTaskRitorno(input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void AggiornaTaskRitornoTest2() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert c;
        Task t = [SELECT Id FROM Task WHERE WhatId = :c.Id LIMIT 1];
        if(t == null) { t = new Task(); }
        t.AQP_Azione__c = 'RiattivaCase';
        t.AQP_Fase__c = '6';
        t.AQP_OrdineOperazione__c = '5';
        t.AQP_Fase_Successiva__c = '6#6#6#6';
        t.AQP_Operazione_Successiva__c = '5#8#6#7';
        t.AQP_Parametri__c = 'Attesa ESITO WF#OK#KO CEC#KO CONT';
        t.Status = 'Open';
        t.AQP_Tipo_Azione__c = 'Manuale';
        t.Subject = 'In attesa Esito SAP';
        t.WhatId = c.Id;
        upsert t;
        AQP_ApexEngineCallable.Engine eng = new AQP_ApexEngineCallable.Engine();
        eng.Azione = 'chiamaintegrazione';
        eng.Parametri = '';
        eng.ContextId = c.Id;
        eng.FaseSuccessiva = '';
        eng.OperazioneSuccessiva = '';
        eng.TipoAzione = '';
        eng.Fase = '';
        eng.OrdineOperazione = '';        
        Map<String, Object> input = (Map<String, Object>)JSON.deserializeUntyped(json.serialize(eng));
        input.put('ritorno', '');
        input.put('messaggio', '');
        Test.startTest();
        new AQP_ApexEngine().AggiornaTaskRitorno(input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }
}