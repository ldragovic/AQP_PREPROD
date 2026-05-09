@IsTest
private class AQP_PC_WizardAnagraficaControllerTest {
    private class UnfreezeMockOk implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                '{' +
                '"Status_Code":"OK",' +
                '"Status_Message":"OK",' +
                '"BUT000_BUSINESS_PARTNER":"BP-PC-UNFREEZE-001",' +
                '"BUT000_BPKIND":"Z010",' +
                '"BUT000_NAME_FIRST":"Mario",' +
                '"BUT000_NAME_LAST":"Rossi",' +
                '"BUT000_NAME_ORG1":"",' +
                '"DFKKBPTAXNUM_COD_FISCALE":"RSSMRA80A01H501U",' +
                '"Conti_Contrattuali":[],' +
                '"ADDRESSES":[]' +
                '}'
            );
            return res;
        }
    }

    private class UnfreezeMockKo implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Status_Code":"KO","Status_Message":"ERR","BUT000_BUSINESS_PARTNER":""}');
            return res;
        }
    }

    private static Id getAccountRtId(String devName) {
        Map<String, Schema.RecordTypeInfo> byDev = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        return byDev.containsKey(devName) ? byDev.get(devName).getRecordTypeId() : null;
    }

    private static String firstPicklistValue(Schema.SObjectField fieldRef) {
        for (Schema.PicklistEntry e : fieldRef.getDescribe().getPicklistValues()) {
            if (e.isActive()) {
                return e.getValue();
            }
        }
        return null;
    }

    private static void ensureUnfreezeIntegrationConfig() {
        List<AQP_Integrazioni__c> rows = [
            SELECT Id, Name, AQP_Path__c, AQP_Method__c, AQP_Timeout__c, AQP_Client_Id__c, AQP_Client_Secret__c
            FROM AQP_Integrazioni__c
            WHERE Name = 'AQP_GetUnfreezeBP'
            LIMIT 1
        ];
        if (rows.isEmpty()) {
            insert new AQP_Integrazioni__c(
                Name = 'AQP_GetUnfreezeBP',
                AQP_Path__c = 'https://example.com/getUnfreezeBP',
                AQP_Method__c = 'GET',
                AQP_Timeout__c = '10000',
                AQP_Client_Id__c = 'cid',
                AQP_Client_Secret__c = 'csecret'
            );
        }
    }

    private static Id ensureTassonomiaId() {
        String tassName = 'UT Tassonomia Wizard PC';
        List<AQP_Tassonomia__c> rows = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = :tassName LIMIT 1];
        if (!rows.isEmpty()) {
            return rows[0].Id;
        }
        AQP_Tassonomia__c t = new AQP_Tassonomia__c(
            Name = tassName,
            AQP_Codice__c = '000000009999999',
            AQP_Steps__c = '1',
            AQP_Record_Type_DeveloperName__c = 'AQP_Richiesta_Informazioni',
            AQP_Attivo__c = true,
            AQP_App__c = false,
            AQP_Flag_Dis__c = false,
            AQP_Generazione_Automatica_PDF__c = false,
            AQP_Invia_PEC_SMS_Chiusura__c = false,
            AQP_Invio_Case_SAP__c = false,
            AQP_Sopralluogo__c = false,
            AQP_Web__c = false,
            Processo__c = 'PortaleClientiAssociazioneBP',
            Processo_picklist__c = 'PortaleClientiAssociazioneBP',
            AQP_Macrocategoria__c = 'Multicanale',
            AQP_Categoria__c = 'Richiesta',
            AQP_Sottocategoria__c = 'Verifica Associazione BP'
        );
        insert t;
        return t.Id;
    }

    private static String buildPrivatoPayload(Boolean skipCA) {
        String unique = String.valueOf(DateTime.now().getTime());
        Map<String, Object> body = new Map<String, Object>{
            'BPCodeWS' => 'BP-PC-' + unique,
            'accountRTDevName' => 'AQP_Privato',
            'AQP_Nome__c' => 'Mario',
            'AQP_Cognome__c' => 'Rossi',
            'AQP_Codice_Fiscale__c' => 'RSSMRA80A01H501U',
            'AQP_Sesso__c' => 'M',
            'AQP_Luogo_di_nascita__c' => 'Bari',
            'AQP_Data_di_nascita__c' => '1980-01-01',
            'AQP_Email__c' => 'mario.rossi.' + unique + '@example.com',
            'AQP_Telefono__c' => '0801111111',
            'AQP_Cellulare__c' => '3331111111',
            'AQP_IVA_in_uso__c' => 'CLM01',
            'AQP_Categoria__c' => 'Z010',
            'skipCAForFlow' => skipCA,
            'Indirizzo' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Roma',
                'country' => 'IT',
                'postalCode' => '70100',
                'province' => 'BA',
                'localita' => 'Bari',
                'numCivico' => '10'
            },
            'IndirizzoFatturazione' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Sparano',
                'country' => 'IT',
                'postalCode' => '70121',
                'province' => 'BA',
                'localita' => 'Bari',
                'numCivico' => '20'
            }
        };
        return JSON.serialize(body);
    }

    private static String buildNonPrivatoPayload(String rtDevName, String cfOrIva, Boolean skipCA) {
        String unique = String.valueOf(DateTime.now().getTime());
        String formaGiuridica = firstPicklistValue(Account.AQP_Forma_giuridica__c);
        String tipoRegistro = firstPicklistValue(Account.AQP_Tipo_Registro__c);
        Map<String, Object> body = new Map<String, Object>{
            'BPCodeWS' => 'BP-PC-' + rtDevName + '-' + unique,
            'accountRTDevName' => rtDevName,
            'AQP_Numero_Identificativo_Iscrizione__c' => 'ISCR-' + unique,
            'AQP_Ragione_Sociale__c' => 'Ragione ' + rtDevName + ' ' + unique,
            'AQP_Codice_Fiscale_P_iva__c' => cfOrIva,
            'AQP_Forma_giuridica__c' => formaGiuridica,
            'AQP_Tipo_Registro__c' => tipoRegistro,
            'AQP_Email__c' => 'azienda.' + unique + '@example.com',
            'AQP_Telefono__c' => '0801111111',
            'AQP_Cellulare__c' => '3331111111',
            'AQP_IVA_in_uso__c' => 'CLM01',
            'AQP_Categoria__c' => 'Z022',
            'skipCAForFlow' => skipCA,
            'Indirizzo' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Roma',
                'country' => 'IT',
                'postalCode' => '70100',
                'province' => 'BA',
                'localita' => 'Bari',
                'numCivico' => '10'
            },
            'IndirizzoFatturazione' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Sparano',
                'country' => 'IT',
                'postalCode' => '70121',
                'province' => 'BA',
                'localita' => 'Bari',
                'numCivico' => '20'
            }
        };
        return JSON.serialize(body);
    }

    private static Id createPrivatoAccountViaWizard() {
        Map<String, String> outMap = AQP_PC_WizardAnagraficaController.insertBPandCA(buildPrivatoPayload(true), false);
        return (Id) outMap.get('IdBusinessPartner');
    }

    @IsTest
    static void testInsertBPandCA_skipCA_success() {
        Test.startTest();
        Map<String, String> outMap = AQP_PC_WizardAnagraficaController.insertBPandCA(buildPrivatoPayload(true), false);
        Test.stopTest();

        System.assertNotEquals(null, outMap);
        System.assertNotEquals(null, outMap.get('IdBusinessPartner'));
        System.assertEquals(null, outMap.get('IdBillingAccount'));
    }

    @IsTest
    static void testInsertBPandCA_emptyPayload_returnsError() {
        Map<String, String> outMap = AQP_PC_WizardAnagraficaController.insertBPandCA('{}', false);
        System.assertEquals('Errore nella creazione degli account', outMap.get('Error'));
    }

    @IsTest
    static void testCheckConguenzaCF_branches() {
        Id nonWebId = createPrivatoAccountViaWizard();
        Account nonWeb = [SELECT Id, AQP_Codice_Fiscale__c FROM Account WHERE Id = :nonWebId LIMIT 1];
        nonWeb.AQP_Codice_Fiscale__c = 'RSSMRA80A01H501U';
        update nonWeb;

        String duplicate = AQP_PC_WizardAnagraficaController.checkConguenzaCF('Mario', 'Rossi', 'RSSMRA80A01H501U');
        System.assert(duplicate != null && duplicate.contains('Esiste'));

        Id webRtId = getAccountRtId('AQP_Persona_Fisica_WEB');
        if (webRtId != null) {
            Id webOnlyId = createPrivatoAccountViaWizard();
            Account webOnly = [SELECT Id, RecordTypeId, AQP_Codice_Fiscale__c FROM Account WHERE Id = :webOnlyId LIMIT 1];
            webOnly.RecordTypeId = webRtId;
            webOnly.AQP_Codice_Fiscale__c = 'VRDLGI80A01H501U';
            update webOnly;

            String out = AQP_PC_WizardAnagraficaController.checkConguenzaCF('Luigi', 'Verdi', 'VRDLGI80A01H501U');
            System.assert(!String.isBlank(out));
            System.assert(!out.contains('Esiste'));
        } else {
            System.assert(true, 'RecordType AQP_Persona_Fisica_WEB non disponibile');
        }
    }

    @IsTest
    static void testGetCaseContactData() {
        Map<String, String> emptyByBlank = AQP_PC_WizardAnagraficaController.getCaseContactData(null);
        System.assertEquals(0, emptyByBlank.size());

        Id accountId = createPrivatoAccountViaWizard();
        Contact c = new Contact(
            FirstName = 'Mario',
            LastName = 'Rossi',
            AccountId = accountId,
            Email = 'mario.rossi@example.com',
            MobilePhone = '3332221111',
            Phone = '0802221111'
        );
        insert c;
        Case cs = new Case(
            Subject = 'Case PC',
            Status = 'New',
            Origin = 'Web',
            AccountId = accountId,
            ContactId = c.Id,
            AQP_Tassonomia__c = ensureTassonomiaId(),
            AQP_TechSkip__c = true,
            AQP_SkipTrigger__c = true,
            AQP_Skip_Engine__c = true
        );
        insert cs;

        Map<String, String> data = AQP_PC_WizardAnagraficaController.getCaseContactData(cs.Id);
        System.assertEquals('mario.rossi@example.com', data.get('email'));
        System.assertEquals('3332221111', data.get('mobilePhone'));
        System.assertEquals('0802221111', data.get('phone'));
    }

    @IsTest
    static void testGetCaseContactData_caseWithoutContact_returnsEmpty() {
        Id accountId = createPrivatoAccountViaWizard();
        Case cs = new Case(
            Subject = 'Case No Contact',
            Status = 'New',
            Origin = 'Web',
            AccountId = accountId,
            AQP_Tassonomia__c = ensureTassonomiaId(),
            AQP_TechSkip__c = true,
            AQP_SkipTrigger__c = true,
            AQP_Skip_Engine__c = true
        );
        insert cs;

        Map<String, String> data = AQP_PC_WizardAnagraficaController.getCaseContactData(cs.Id);
        System.assertEquals(0, data.size());
    }

    @IsTest
    static void testInsertBPandCA_noBPCA_nonPrivatoBranches() {
        Test.startTest();
        Map<String, String> impresaOut = AQP_PC_WizardAnagraficaController.insertBPandCA(buildNonPrivatoPayload('AQP_Impresa', 'RSSMRA80A01H501U', true), true);
        Map<String, String> paOut = AQP_PC_WizardAnagraficaController.insertBPandCA(buildNonPrivatoPayload('AQP_PA', '80012345678', true), true);
        Map<String, String> condoOut = AQP_PC_WizardAnagraficaController.insertBPandCA(buildNonPrivatoPayload('AQP_Condominio', '12345678901', true), true);
        Test.stopTest();

        if (!String.isBlank(impresaOut.get('IdBusinessPartner'))) {
            Account impresa = [
                SELECT Id, AQP_Record_Type_Bozza__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c
                FROM Account
                WHERE Id = :impresaOut.get('IdBusinessPartner')
                LIMIT 1
            ];
            System.assertEquals('AQP_Impresa', impresa.AQP_Record_Type_Bozza__c);
            System.assertEquals('RSSMRA80A01H501U', impresa.AQP_Codice_Fiscale__c);
            System.assertEquals(null, impresa.AQP_Partita_IVA__c);
        } else {
            System.assert(impresaOut.containsKey('Errore IdBusinessPartner '));
        }

        if (!String.isBlank(paOut.get('IdBusinessPartner'))) {
            Account pa = [
                SELECT Id, AQP_Record_Type_Bozza__c, AQP_Codice_Fiscale__c
                FROM Account
                WHERE Id = :paOut.get('IdBusinessPartner')
                LIMIT 1
            ];
            System.assertEquals('AQP_PA', pa.AQP_Record_Type_Bozza__c);
            System.assertEquals('80012345678', pa.AQP_Codice_Fiscale__c);
        } else {
            System.assert(paOut.containsKey('Errore IdBusinessPartner '));
        }

        if (!String.isBlank(condoOut.get('IdBusinessPartner'))) {
            Account condo = [
                SELECT Id, AQP_Record_Type_Bozza__c, AQP_Partita_IVA__c
                FROM Account
                WHERE Id = :condoOut.get('IdBusinessPartner')
                LIMIT 1
            ];
            System.assertEquals('AQP_Condominio', condo.AQP_Record_Type_Bozza__c);
            System.assertEquals('12345678901', condo.AQP_Partita_IVA__c);
        } else {
            System.assert(condoOut.containsKey('Errore IdBusinessPartner '));
        }
    }

    @IsTest
    static void testUnfreezeBPAndGetAccountId() {
        Boolean thrown = false;
        try {
            AQP_PC_WizardAnagraficaController.unfreezeBPAndGetAccountId(null);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assertEquals(true, thrown);

        ensureUnfreezeIntegrationConfig();
        Test.setMock(HttpCalloutMock.class, new UnfreezeMockOk());
        Test.startTest();
        String accountId = AQP_PC_WizardAnagraficaController.unfreezeBPAndGetAccountId('RSSMRA80A01H501U');
        Test.stopTest();

        System.assertNotEquals(null, accountId);
        Account bp = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :accountId LIMIT 1];
        System.assertEquals('BP-PC-UNFREEZE-001', bp.AQP_Business_Partner__c);
    }

    @IsTest
    static void testUnfreezeBPAndGetAccountId_errorResponse() {
        ensureUnfreezeIntegrationConfig();
        Test.setMock(HttpCalloutMock.class, new UnfreezeMockKo());
        Boolean thrown = false;
        try {
            Test.startTest();
            AQP_PC_WizardAnagraficaController.unfreezeBPAndGetAccountId('RSSMRA80A01H501U');
            Test.stopTest();
        } catch (AuraHandledException e) {
            Test.stopTest();
            thrown = true;
        }
        System.assertEquals(true, thrown);
    }
}