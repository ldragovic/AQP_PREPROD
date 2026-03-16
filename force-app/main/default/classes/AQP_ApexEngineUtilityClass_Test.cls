@isTest
private with sharing class AQP_ApexEngineUtilityClass_Test {
    @isTest
    static void getNextOperationActionTest() {
        AQP_ApexEngineUtilityClass.sceltaAzioneBlockWr wrp = new AQP_ApexEngineUtilityClass.sceltaAzioneBlockWr();
        wrp.azioneScelta = 'azioneScelta';
        Map<String, Object> mapwrp = new Map<String, Object>{
            'azioneScelta-Block' => wrp
        };
        Map<String, Object> input = new Map<String, Object>{
            'OperazioneSuccessiva' => 'Pippo#Pluto',
            'FaseSuccessiva' => 'Pippo#Pluto',
            'Parametri' => 'Pippo#Pluto',
            'IndicatoreArera' => 'IndicatoreArera',
            'Scelta Azione' => mapwrp
        };
        Test.startTest();
        new AQP_ApexEngineUtilityClass().invokeMethod('getNextOperationAction', input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void updateTaskStatusCompleteTest() {
        Task t = new Task();
        t.AQP_Azione__c = 'RiattivaCase';
        t.AQP_Fase__c = '6';
        t.AQP_OrdineOperazione__c = '5';
        t.AQP_Fase_Successiva__c = '6#6#6#6';
        t.AQP_Operazione_Successiva__c = '5#8#6#7';
        t.AQP_Parametri__c = 'Attesa ESITO WF#OK#KO CEC#KO CONT';
        t.Status = 'Open';
        t.AQP_Tipo_Azione__c = 'Manuale';
        t.Subject = 'In attesa Esito SAP';
        t.WhatId = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave().Id;
        insert t;
        Map<String, Object> input = new Map<String, Object>{
            'relatedTask' => new List<Object>{ JSON.deserializeUntyped(JSON.serialize(t)) }
        };
        Map<String, Object> inputBad = new Map<String, Object>{
            'relatedTask' => new List<Object>{ t }
        };
        Test.startTest();
        new AQP_ApexEngineUtilityClass().invokeMethod('updateTaskStatusComplete', input, new Map<String, Object>(), new Map<String, Object>());
        new AQP_ApexEngineUtilityClass().invokeMethod('updateTaskStatusComplete', inputBad, new Map<String, Object>(), new Map<String, Object>());
        new AQP_ApexEngineUtilityClass().invokeMethod('updateTaskStatusComplete', new Map<String, Object>(), new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }
}