@isTest
public with sharing class AQP_PC_AdminOpertaionsEngineTest {
    @IsTest
    static void insertAccountTest() {
        Account acc = new Account();
        acc.Name = 'Giovanni Di Lorenzo';
        acc.AQP_Key_WEB__c = 'Giovanni Di Lorenzo-Privato_Capitano';
        acc.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = recordTypePrivato;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'account' => acc };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'insert_account', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void updateAccountTest() {
        Account acc = new Account();
        acc.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = recordTypePrivato;
        acc.Name = 'Mario Testi';
        insert acc;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'account' => acc };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'update_account', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void updateAccountWithPremiseTest() {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.Name = 'Premise Test';
        prem.AQP_Frazione__c = 'MARANO';
        insert prem;

        Account acc = new Account();
        acc.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = recordTypePrivato;
        acc.Name = 'Mario Testi';
        insert acc;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'account' => acc };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'update_account_with_premise', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void insertAccountWithPremiseTest() {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.Name = 'Premise Test';
        prem.AQP_Frazione__c = 'MARANO';

        Account acc = new Account();
        acc.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = recordTypePrivato;
        acc.Name = 'Mario Testi';
        //insert acc;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'account' => acc, 'premise' => prem };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'insert_account_with_premise', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void assignCaseToQueueTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;

        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String queueName = 'Compartimento_BackOffice';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id, 'queueName' => queueName };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'assign_case_to_queue', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void startEngineTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;

        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'start_engine', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void startEngineAutomaticoTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String fase = '1';
        String ordineOp = '12';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id, 'fase' => fase, 'ordineOperazione' => ordineOp };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'start_engine_from_step_auto', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void setPwTest() {
        Account businessAccount = new Account();
        businessAccount.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        businessAccount.RecordTypeId = recordTypePrivato;
        businessAccount.Name = 'Mario Testi';
        insert businessAccount;

        Contact contactAccount = new Contact();
        contactAccount.FirstName = 'Mario';
        contactAccount.LastName = 'Testi';
        contactAccount.AccountId = businessAccount.Id;
        insert contactAccount;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'AQP Portale Cliente Profile' LIMIT 1];
        String uniqueValue = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'TestPrivato',
            Email = 'aqp.internal.' + uniqueValue + '@example.com',
            Username = 'aqp.internal.' + uniqueValue + '@example.com',
            Alias = 'aqpit',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = p.Id,
            contactId = contactAccount.Id
        );
        insert u;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'userId' => u.Id, 'userPw' => 'PAPERO12!Aaa' };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'set_password', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void startEngineFromStepTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String fase = '1';
        String ordineOp = '12';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id, 'fase' => fase, 'ordineOperazione' => ordineOp, 'faseSucc' => '3', 'ordineOperazioneSucc' => '5' };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'start_engine_from_step', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void startSendEmailTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String fase = '1';
        String ordineOp = '12';

        String recordId = c.Id;
        String subject = 'Test0';
        String bodyEmail = 'Testone';
        string emailTo = 'testmail@mail.it';
        Boolean isAlert = true;
        String nameAlert = 'ATTEZNIONE';
        String objAlert = 'Case';
        string emailApi = 'API';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'recordId' => recordId, 'email' => emailTo, 'subject' => subject, 'bodyEmail' => bodyEmail, 'isAlert' => isAlert, 'nameAlert' => nameAlert, 'objAlert' => objAlert, 'emailApi' => emailApi };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'send_email', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        try {
            AQP_PC_AdminOpertaionsEngine.doPost();
        } catch (Exception e) {
            SYstem.debug('ERRORRE ' + e.getMessage() + ' at line ' + e.getLineNumber());
        }

        Test.stopTest();
    }

    @IsTest
    static void startSendEmailNoAlertTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String fase = '1';
        String ordineOp = '12';

        String recordId = c.Id;
        String subject = 'Test0';
        String bodyEmail = 'Testone';
        string emailTo = 'testmail@mail.it';
        Boolean isAlert = false;
        String nameAlert = 'ATTEZNIONE';
        String objAlert = 'Case';
        string emailApi = 'API';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'recordId' => recordId, 'email' => emailTo, 'subject' => subject, 'bodyEmail' => bodyEmail, 'isAlert' => isAlert, 'nameAlert' => nameAlert, 'objAlert' => objAlert, 'emailApi' => emailApi };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'send_email', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void startEngineFromStepDueTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        String fase = '1';
        String ordineOp = '12';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id, 'fase' => fase, 'ordineOperazione' => ordineOp, 'faseSucc' => '3', 'ordineOperazioneSucc' => '5' };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'start_engine_from_step', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void insertCaseDocTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        //String allFieldJson = '{"Description": "PROVA" , "AQP_Tassonomia__c":' + tassonomiaProva.Id + '}';

        Map<String, Object> fields = new Map<String, Object>{ 'AQP_Tassonomia__c' => tassonomiaProva.Id };
        String allFieldJson = JSON.serialize(fields);

        String tassonomiaName = '12';
        String fileName = '12';
        String fileBody = '12';

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'allFieldJson' => allFieldJson, 'tassonomiaName' => tassonomiaName, 'fileName' => fileName, 'fileBody' => fileBody };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'insert_case_doc', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }

    @IsTest
    static void updateAccountWithPremiseDueTest() {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.Name = 'Premise Test';
        prem.AQP_Frazione__c = 'MARANO';
        insert prem;

        Account acc = new Account();
        acc.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = recordTypePrivato;
        acc.Name = 'Mario Testi';
        insert acc;

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.updateAccountWithPremise(prem, acc);
        Test.stopTest();
    }

    @IsTest
    static void insertCaseDocDirectTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;

        String allFieldJSon = '{"Description" : "TEST"}';
        String tassonomiaName = 'Verifica - Livello - Pressione';
        String fileName = 'Prova.doc';
        String fileBody = 'Provaaaaaa';
        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.insertCaseDoc(allFieldJSon, tassonomiaName, fileName, fileBody);
        Test.stopTest();
    }

    @IsTest
    static void delInvoiceTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;
        Case c = new Case();
        c.AQP_Tassonomia__c = tassonomiaProva.Id;
        insert c;

        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        Map<String, Object> params = new Map<String, Object>{ 'caseId' => c.Id };
        Map<String, Object> bodyMap = new Map<String, Object>{ 'methodName' => 'delete_pdr_invoice', 'params' => params };
        req.requestBody = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        AQP_PC_AdminOpertaionsEngine.doPost();
        Test.stopTest();
    }
}