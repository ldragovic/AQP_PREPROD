@isTest
        private class AQP_GeneraLetteraChiusura_CtrlTest {
            @isTest
            static void testCreatePDFCase() {
                Skip_DocumentGenerationProcess_Trigger__c sk = new Skip_DocumentGenerationProcess_Trigger__c();
                sk.AQP_SkipTriggerBoolean__c = false;
                insert sk;
                AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
                insert abi;
                AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
                Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
                vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
                Asset a = new Asset();
                a.Name = 'Asset test';
                a.vlocity_cmt__ServicePointId__c = s.Id;
                a.AccountId = acc.Id;
                insert a;
                Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
                insert testContratto;
                Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
                c.AQP_Service_Point__c = s.Id;
                c.AQP_BillingAccount__c = acc.Id;
                c.AQP_Data_richiesta__c = Date.today();
                c.AQP_Contract__c = testContratto.Id;
                c.AQP_SkipTrigger__c = true;
                c.AQP_Abitato__c = abi.Id;
                insert c;
                AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
                ultDett.AQP_Stato__c = 'Chiuso';
                ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
                update ultDett;
                AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
                List<Case> caseList = [SELECT Id, CaseNumber, AQP_Tassonomia__r.AQP_Template_Chiusura__r.name FROM Case WHERE id = :c.Id LIMIT 1];
                ContentVersion cv = new ContentVersion(Title = 'Lettera di Chiusura: ' + caseList[0].CaseNumber, VersionData = Blob.valueOf('Test Document Content'), PathOnClient = 'test.txt');
                insert cv;
                cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId = caseList[0].Id;
                cdl.ContentDocumentId = cv.ContentDocumentId;
                insert cdl;
                vlocity_cmt__DocumentTemplate__c dt = [SELECT Id  FROM vlocity_cmt__DocumentTemplate__c];
                dt.Name='LetteraCA';
                update dt;
                
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"isSuccessfulTransaction":true}');
                res.setStatusCode(200);
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_DeleteFile());
                String result = AQP_GeneraLetteraChiusura_Ctrl.createPDFCase(caseList[0].Id);
                Test.stopTest();
            }
            
            @isTest
            static void testCreatePDFCase2() {
                Skip_DocumentGenerationProcess_Trigger__c sk = new Skip_DocumentGenerationProcess_Trigger__c();
                sk.AQP_SkipTriggerBoolean__c = false;
                insert sk;
                AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
                insert abi;
                AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
                Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
                vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
                Asset a = new Asset();
                a.Name = 'Asset test';
                a.vlocity_cmt__ServicePointId__c = s.Id;
                a.AccountId = acc.Id;
                insert a;
                Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
                insert testContratto;
                Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
                c.AQP_Service_Point__c = s.Id;
                c.AQP_BillingAccount__c = acc.Id;
                c.AQP_Data_richiesta__c = Date.today();
                c.AQP_Contract__c = testContratto.Id;
                c.AQP_SkipTrigger__c = true;
                c.AQP_Abitato__c = abi.Id;
                insert c;
                AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
                ultDett.AQP_Stato__c = 'Chiuso';
                ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
                update ultDett;
                AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
                List<Case> caseList = [SELECT Id, CaseNumber, AQP_Tassonomia__r.AQP_Template_Chiusura__r.name FROM Case WHERE id = :c.Id LIMIT 1];
                ContentVersion cv = new ContentVersion(Title = 'Lettera di Chiusura: ' + caseList[0].CaseNumber, VersionData = Blob.valueOf('Test Document Content'), PathOnClient = 'test.txt');
                insert cv;
                cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId = caseList[0].Id;
                cdl.ContentDocumentId = cv.ContentDocumentId;
                insert cdl;
                vlocity_cmt__DocumentTemplate__c dt = [SELECT Id  FROM vlocity_cmt__DocumentTemplate__c];
                dt.Name='Raccomandata_AR';
                update dt;
                
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"isSuccessfulTransaction":true}');
                res.setStatusCode(200);
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_DeleteFile());
                String result = AQP_GeneraLetteraChiusura_Ctrl.createPDFCase(caseList[0].Id);
                Test.stopTest();
            }
            
            
            @isTest
            static void testCreatePDFCase3() {
                Skip_DocumentGenerationProcess_Trigger__c sk = new Skip_DocumentGenerationProcess_Trigger__c();
                sk.AQP_SkipTriggerBoolean__c = false;
                insert sk;
                AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
                insert abi;
                AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
                Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
                vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
                Asset a = new Asset();
                a.Name = 'Asset test';
                a.vlocity_cmt__ServicePointId__c = s.Id;
                a.AccountId = acc.Id;
                insert a;
                Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
                insert testContratto;
                Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
                c.AQP_Service_Point__c = s.Id;
                c.AQP_BillingAccount__c = acc.Id;
                c.AQP_Data_richiesta__c = Date.today();
                c.AQP_Contract__c = testContratto.Id;
                c.AQP_SkipTrigger__c = true;
                c.AQP_Abitato__c = abi.Id;
                insert c;
                AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
                ultDett.AQP_Stato__c = 'Chiuso';
                ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
                update ultDett;
                AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
                List<Case> caseList = [SELECT Id, CaseNumber, AQP_Tassonomia__r.AQP_Template_Chiusura__r.name FROM Case WHERE id = :c.Id LIMIT 1];
                ContentVersion cv = new ContentVersion(Title = 'Lettera di Chiusura: ' + caseList[0].CaseNumber, VersionData = Blob.valueOf('Test Document Content'), PathOnClient = 'test.txt');
                insert cv;
                cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId = caseList[0].Id;
                cdl.ContentDocumentId = cv.ContentDocumentId;
                insert cdl;
                vlocity_cmt__DocumentTemplate__c dt = [SELECT Id  FROM vlocity_cmt__DocumentTemplate__c];
                dt.Name='Chiusura Verifica Livello Pressione';
                update dt;
                
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"isSuccessfulTransaction":true}');
                res.setStatusCode(200);
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_DeleteFile());
                String result = AQP_GeneraLetteraChiusura_Ctrl.createPDFCase(caseList[0].Id);
                Test.stopTest();
            }
            
            @isTest
            private static void testDeleteFileAsAdmin() {
                ContentVersion cv = new ContentVersion(Title = 'Test Document', VersionData = Blob.valueOf('Test Document Content'), PathOnClient = 'test.txt');
                insert cv;
                
                cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
                
                // Set up the mock request and response objects
                RestRequest req = new RestRequest();
                RestResponse res = new RestResponse();
                
                // Set the request parameters
                req.requestURI = '/services/apexrest/AQP/deleteFile/';
                req.httpMethod = 'POST';
            req.requestBody = Blob.valueOf('{"fileId":"' + cv.ContentDocumentId + '"}');
            
            // Call the REST method
            RestContext.request = req;
            RestContext.response = res;
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_DeleteFile());
            AQP_GeneraLetteraChiusura_Ctrl.futuredeletefile(cv.ContentDocumentId);
            Test.stopTest();
        }
        
        @isTest
        static void runTrigger() {
            Skip_DocumentGenerationProcess_Trigger__c sk = new Skip_DocumentGenerationProcess_Trigger__c();
            sk.AQP_SkipTriggerBoolean__c = false;
            insert sk;
            AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Letturazione')
                .withSommarioRichiesta('Lettura')
                .withSottoclasse('Servizi Rilevazione')
                .withTipoRichiesta('Letturazione')
                .withVerbale('Verbale Installazione Lettura Contatore')
                .withName('Letturazione - Servizi Rilevazione - Lettura')
                .withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type')
                .buildAndSave();
            Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
                .withMacroCategoria('Letturazione')
                .withCategoria('Servizi Rilevazione')
                .withSottoCategoria('Lettura')
                .withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)
                .buildAndSave();
            ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = caseLetturazione.Id;
            cdl.Visibility = 'AllUsers';
            cdl.ShareType = 'V';
            cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
            insert cdl;
            String contentId = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentId__c;
            AQP_DettagliDocumentGeneration__c doc = new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
            AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRIchiesta('Approvata').buildAndSave();
            AQP_Allegati_Lettera__c allegatiLettera = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).withContentId(contentId).withIdContentVersion(contentId).buildAndSave();
            AQP_Comunicazioni__c comunicazioni = new AQP_TestDataFactory.ComunicazioniBuilder(caseLetturazione.Id).withStato('Da Inviare').buildAndSave();
            List<DocumentGenerationProcess> listDoc = [SELECT Id, ResponseText FROM DocumentGenerationProcess];
            DocumentGenerationProcess docTrig;
            if (listDoc.isEmpty()) {
                docTrig = new DocumentGenerationProcess();
            docTrig.RequestText = '{"keepIntermediate":false,"title":"Verbale S/R Contatore - OC0000021915033","templateContentVersionId":"' + cv.Id + '"}';
            docTrig.TokenData = 'Processed';
            docTrig.Type = 'GenerateAndConvert';
            docTrig.ReferenceObject = caseLetturazione.Id;
            insert docTrig;
        } else {
            docTrig = listDoc.get(0);
        }
        doc.Job_Id__c = docTrig.Id;
        doc.Type__c = 'UPLOAD_DOC_ARCO';
        update doc;
        Test.startTest();
        docTrig.ResponseText = cv.Id;
        update docTrig;
        Test.stopTest();
    }
}