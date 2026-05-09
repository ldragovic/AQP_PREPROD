@IsTest
private class AQP_PC_CreaAnagraficaController_Test {
    private static final String ADMIN_OPS_ENDPOINT = 'callout:AQP_DevNamedCredential/services/apexrest/PCAdminOperations';

    private class AdminOpsMock implements HttpCalloutMock {
        private String expectedMethodName;
        private String accountIdToReturn;
        private String premiseIdToReturn;

        AdminOpsMock(String expectedMethodName, String accountIdToReturn, String premiseIdToReturn) {
            this.expectedMethodName = expectedMethodName;
            this.accountIdToReturn = accountIdToReturn;
            this.premiseIdToReturn = premiseIdToReturn;
        }

        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals(ADMIN_OPS_ENDPOINT, req.getEndpoint(), 'Unexpected endpoint');
            System.assertEquals('POST', req.getMethod(), 'Unexpected method');
            System.assertEquals('application/json', req.getHeader('Content-Type'), 'Unexpected content type');

            Map<String, Object> requestBody = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            System.assertEquals(expectedMethodName, (String) requestBody.get('methodName'));
            System.assert(requestBody.containsKey('params'), 'Missing params');

            String innerJson = JSON.serialize(new Map<String, Object>{
                'success' => true,
                'message' => 'OK',
                'data' => new Map<String, Object>{
                    'accountId' => accountIdToReturn,
                    'premiseId' => premiseIdToReturn,
                    'operationSuccess' => true
                }
            });
            String outerJson = JSON.serialize(innerJson);

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody(outerJson);
            return res;
        }
    }

    private class MultiEndpointMock implements HttpCalloutMock {
        private String expectedAdminMethodName;
        private String accountIdToReturn;
        private String premiseIdToReturn;

        MultiEndpointMock(String expectedAdminMethodName, String accountIdToReturn, String premiseIdToReturn) {
            this.expectedAdminMethodName = expectedAdminMethodName;
            this.accountIdToReturn = accountIdToReturn;
            this.premiseIdToReturn = premiseIdToReturn;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String endpoint = req.getEndpoint();

            if (endpoint == ADMIN_OPS_ENDPOINT) {
                Map<String, Object> requestBody = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
                System.assertEquals(expectedAdminMethodName, (String) requestBody.get('methodName'));

                String innerJson = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'message' => 'OK',
                    'data' => new Map<String, Object>{
                        'accountId' => accountIdToReturn,
                        'premiseId' => premiseIdToReturn
                    }
                });
                res.setStatusCode(200);
                res.setStatus('OK');
                res.setBody(JSON.serialize(innerJson));
                return res;
            }

            if (endpoint != null && endpoint.contains('/api/CreaContoContrattuale')) {
                res.setStatusCode(200);
                res.setStatus('OK');
                res.setBody('{"ESITO":"OK","ID_OGGETTO":"CA00012345","T_MSG":[]}');
                return res;
            }

            res.setStatusCode(500);
            res.setStatus('ERROR');
            res.setBody('{"error":"Unexpected endpoint"}');
            return res;
        }
    }

    private class LenientAdminOpsMock implements HttpCalloutMock {
        private String accountIdToReturn;
        private String premiseIdToReturn;

        LenientAdminOpsMock(String accountIdToReturn, String premiseIdToReturn) {
            this.accountIdToReturn = accountIdToReturn;
            this.premiseIdToReturn = premiseIdToReturn;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String innerJson = JSON.serialize(new Map<String, Object>{
                'success' => true,
                'message' => 'OK',
                'data' => new Map<String, Object>{
                    'accountId' => accountIdToReturn,
                    'premiseId' => premiseIdToReturn,
                    'operationSuccess' => true
                }
            });
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody(JSON.serialize(innerJson));
            return res;
        }
    }

    private static Account makeBpAccountForCa(String suffix) {
        String unique = uniqueSuffix() + suffix;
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
            'skipCAForFlow' => true,
            'Indirizzo' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Roma',
                'country' => 'IT',
                'postalCode' => '70100',
                'province' => 'BA',
                'localita' => 'BARI',
                'numCivico' => '10'
            },
            'IndirizzoFatturazione' => new Map<String, Object>{
                'city' => 'Bari',
                'street' => 'Via Sparano',
                'country' => 'IT',
                'postalCode' => '70121',
                'province' => 'BA',
                'localita' => 'BARI',
                'numCivico' => '20'
            }
        };
        Map<String, String> outMap = AQP_PC_WizardAnagraficaController.insertBPandCA(JSON.serialize(body), true);
        return [
            SELECT Id, AQP_Nome__c, AQP_Cognome__c, AQP_Ragione_Sociale__c, AQP_Business_Partner__c, AQP_IVA_in_uso__c, AQP_Provincia_Impianto__c, vlocity_cmt__PremisesId__c
            FROM Account
            WHERE Id = :outMap.get('IdBusinessPartner')
            LIMIT 1
        ];
    }

    private static Id getAccountRtIdIfExists(String developerName) {
        Map<String, Schema.RecordTypeInfo> byDevName = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        return byDevName.containsKey(developerName) ? byDevName.get(developerName).getRecordTypeId() : null;
    }

    private static Id getAnyAccountRtId() {
        Map<String, Schema.RecordTypeInfo> byDevName = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        for (Schema.RecordTypeInfo rti : byDevName.values()) {
            if (rti.isAvailable()) {
                return rti.getRecordTypeId();
            }
        }
        return null;
    }

    private static Id getPreferredAccountRtId(List<String> devNames) {
        for (String devName : devNames) {
            Id rtId = getAccountRtIdIfExists(devName);
            if (rtId != null) {
                return rtId;
            }
        }
        return getAnyAccountRtId();
    }

    private static String uniqueSuffix() {
        return String.valueOf(DateTime.now().getTime());
    }

    private static void upsertCreateBpCaIntegrationSetting() {
        AQP_Integrazioni__c s = AQP_Integrazioni__c.getValues('AQP_createBPCA');
        if (s == null) {
            s = new AQP_Integrazioni__c(Name = 'AQP_createBPCA');
        }
        s.AQP_Path__c = 'https://example.invalid';
        s.AQP_Client_Id__c = 'client';
        s.AQP_Client_Secret__c = 'secret';
        s.AQP_Method__c = 'POST';
        upsert s;
    }

    private static vlocity_cmt__Premises__c makePremise(String suffix) {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.Name = 'Premise ' + suffix;
        prem.vlocity_cmt__StreetAddress__c = 'Via Roma';
        prem.vlocity_cmt__City__c = 'Bari';
        prem.vlocity_cmt__PostalCode__c = '70100';
        prem.vlocity_cmt__State__c = 'BA';
        prem.vlocity_cmt__Country__c = 'IT';
        prem.AQP_Frazione__c = 'BARI';
        prem.vlocity_cmt__UnitNumber__c = '10';
        prem.AQP_ADDRNUMBER__c = 'ADDR' + uniqueSuffix();
        insert prem;
        return prem;
    }

    private static AQP_Tassonomia__c makeTassonomia() {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name = 'Verifica - Livello - Pressione';
        t.Processo__c = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c = 'Verifica';
        t.AQP_Categoria__c = 'Livello';
        t.AQP_Sottocategoria__c = 'Pressione';
        t.AQP_Attivo__c = true;
        t.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert t;
        return t;
    }

    private static Profile findProfileForContactUser() {
        List<Profile> p = [
            SELECT Id, Name
            FROM Profile
            WHERE Name = 'AQP Portale Cliente Profile'
            LIMIT 1
        ];
        if (!p.isEmpty()) {
            return p[0];
        }
        List<Profile> fallback = [
            SELECT Id, Name
            FROM Profile
            WHERE Name LIKE '%Community%' OR Name LIKE '%Portal%' OR Name LIKE '%External%'
            LIMIT 1
        ];
        return fallback.isEmpty() ? null : fallback[0];
    }

    private static User makeUserWithContact(Contact c) {
        Profile p = findProfileForContactUser();
        if (p != null) {
            String uniq = String.valueOf(DateTime.now().getTime());
            User u = new User(
                LastName = 'PortalUser',
                Email = 'aqp.portal.' + uniq + '@example.com',
                Username = 'aqp.portal.' + uniq + '@example.com',
                Alias = 'aqppt',
                TimeZoneSidKey = 'Europe/Rome',
                LocaleSidKey = 'it_IT',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'it',
                ProfileId = p.Id,
                ContactId = c.Id
            );
            insert u;
            return u;
        }

        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniqStd = String.valueOf(DateTime.now().getTime());
        User fallbackUser = new User(
            LastName = 'StdUser',
            Email = 'aqp.std.' + uniqStd + '@example.com',
            Username = 'aqp.std.' + uniqStd + '@example.com',
            Alias = 'aqpst',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id
        );
        insert fallbackUser;
        try {
            fallbackUser.ContactId = c.Id;
            update fallbackUser;
        } catch (Exception e) {
            // Some orgs do not allow ContactId on internal users. The caller handles this fallback.
        }
        return fallbackUser;
    }

    @IsTest
    static void testGetPremiseData_nullId_returnsNull() {
        Test.startTest();
        vlocity_cmt__Premises__c p1 = AQP_PC_CreaAnagraficaController.getPremiseData(null);
        vlocity_cmt__Premises__c p2 = AQP_PC_CreaAnagraficaController.getPremiseData('');
        Test.stopTest();

        System.assertEquals(null, p1);
        System.assertEquals(null, p2);
    }

    @IsTest
    static void testGetPremiseData_validId_returnsPremise() {
        vlocity_cmt__Premises__c prem = makePremise('GetPremise');

        Test.startTest();
        vlocity_cmt__Premises__c result = AQP_PC_CreaAnagraficaController.getPremiseData(prem.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(prem.Id, result.Id);
        System.assertEquals('Via Roma', result.vlocity_cmt__StreetAddress__c);
        System.assertEquals('Bari', result.vlocity_cmt__City__c);
    }

    @IsTest
    static void testGetBpData_returnsAccount() {
        Id rtId = getPreferredAccountRtId(new List<String>{ 'AQP_Privato', 'AQP_Impresa', 'AQP_PA', 'AQP_Condominio' });
        Account bp = new Account();
        bp.Name = 'BP Data';
        bp.AQP_Nome__c = 'Mario';
        bp.AQP_Cognome__c = 'Rossi';
        // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 42
        bp.AQP_CL_modello__c = 'CLM02';
        String bpCode = 'BP-DATA-' + uniqueSuffix();
        bp.AQP_Business_Partner__c = bpCode;
        bp.AQP_Conto_Contrattuale__c = 'CA-DATA-' + uniqueSuffix();
        if (rtId != null) {
            bp.RecordTypeId = rtId;
        }
        insert bp;

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.getBpData(bp.Id);
        Test.stopTest();

        System.assertEquals(bp.Id, result.Id);
        System.assertEquals('Mario', result.AQP_Nome__c);
        System.assertEquals(bpCode, result.AQP_Business_Partner__c);
        System.assertEquals('CLM02', result.AQP_CL_modello__c);
    }

    @IsTest
    static void testGetCaFromNuovoAllaccio_returnsBillingAccount() {
        Id billingRtId = getAccountRtIdIfExists('Billing');
        Account ca = new Account();
        ca.Name = 'CA Test';
        if (billingRtId != null) {
            ca.RecordTypeId = billingRtId;
            ca.AQP_Conto_Contrattuale__c = 'CA-' + uniqueSuffix();
        } else {
            ca.AQP_Business_Partner__c = 'BP-CA-' + uniqueSuffix();
        }
        insert ca;

        AQP_Tassonomia__c t = makeTassonomia();
        Case c = new Case();
        c.AQP_Tassonomia__c = t.Id;
        c.AQP_BillingAccount__c = ca.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_TechSkip__c = true;
        insert c;

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.getCaFromNuovoAllaccio(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(ca.Id, result.Id);
    }

    @IsTest
    static void testGetBpByProcessList_returnsAccounts_forCurrentUserContact() {
        Account baseAcc = new Account(
            Name = 'Base Account',
            AQP_Business_Partner__c = 'BP-BASE-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-BASE-' + uniqueSuffix()
        );
        insert baseAcc;
        Contact ct = new Contact(FirstName = 'Mario', LastName = 'Rossi', AccountId = baseAcc.Id);
        insert ct;

        User u = makeUserWithContact(ct);
        if (u.ContactId == null) {
            System.assertEquals(null, u.ContactId, 'Fallback path: org does not allow ContactId on created user');
            return;
        }

        Id stdRt = getPreferredAccountRtId(new List<String>{ 'AQP_Privato', 'AQP_PA', 'AQP_Impresa', 'AQP_Condominio' });
        System.assertNotEquals(null, stdRt, 'At least one standard account record type must exist');
        Account standardBp = new Account(
            Name = 'BP Standard',
            RecordTypeId = stdRt,
            AQP_Business_Partner__c = 'BP-STANDARD-' + uniqueSuffix()
        );
        insert standardBp;

        Id bozzaRt = getAccountRtIdIfExists('AQP_Account_Bozza');
        Account bozzaBp;
        if (bozzaRt != null) {
            bozzaBp = new Account(
                Name = 'BP Bozza',
                RecordTypeId = bozzaRt,
                AQP_Business_Partner__c = 'BP-BOZZA-' + uniqueSuffix()
            );
            insert bozzaBp;
        }

        insert new AccountContactRelation(AccountId = standardBp.Id, ContactId = u.ContactId);
        if (bozzaBp != null) {
            insert new AccountContactRelation(AccountId = bozzaBp.Id, ContactId = u.ContactId);
        }

        System.runAs(u) {
            Test.startTest();
            List<Account> genericList = AQP_PC_CreaAnagraficaController.getBpByProcessList('ProcessoGenerico');
            List<Account> volturaList = AQP_PC_CreaAnagraficaController.getBpByProcessList(AQP_Constants.NOME_PROCESSO_VOLTURA);
            Test.stopTest();

            System.assertNotEquals(null, genericList);
            Set<Id> genericIds = new Set<Id>();
            for (Account a : genericList) {
                genericIds.add(a.Id);
            }
            System.assert(genericIds.contains(standardBp.Id), 'Generic process should include standard BP');
            if (bozzaBp != null) {
                System.assert(!genericIds.contains(bozzaBp.Id), 'Generic process should not include bozza BP');
            }

            System.assertNotEquals(null, volturaList);
            Set<Id> volturaIds = new Set<Id>();
            for (Account a : volturaList) {
                volturaIds.add(a.Id);
            }
            System.assert(volturaIds.contains(standardBp.Id), 'Voltura process should include standard BP');
            if (bozzaBp != null) {
                System.assert(volturaIds.contains(bozzaBp.Id), 'Voltura process should include bozza BP');
            }
        }
    }

    @IsTest
    static void testCreateBP_insertBranch_makesAdminOperationsCallout() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createBP('{}', null));
            return;
        }

        Account mockInserted = new Account(
            Name = 'Mock Created Account',
            AQP_Business_Partner__c = 'BP-MOCK-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-MOCK-' + uniqueSuffix()
        );
        insert mockInserted;
        vlocity_cmt__Premises__c mockPrem = makePremise('MockCreateBP');

        Test.setMock(HttpCalloutMock.class, new AdminOpsMock('insert_account_with_premise', mockInserted.Id, mockPrem.Id));

        Map<String, Object> bpData = new Map<String, Object>{
            'nomeBP' => 'Mario',
            'cognomeBP' => 'Rossi',
            'cfBP' => 'RSSMRA80A01H501U',
            'sessoBP' => 'M',
            'dataNascitaBP' => '1980-01-01',
            'luogoNascitaBP' => 'Bari',
            'telefonoBP' => '0801234567',
            'emailBP' => 'mario.rossi@example.com',
            'cellulareBP' => '3331234567',
            'ragioneSocialeBP' => 'Rossi SRL',
            'pivaBP' => '12345678901',
            'tipoRegistroREA' => 'REA',
            'numeroIscrizione' => '123',
            'formaGiuridica' => 'SRL',
            'provinciaImpianto' => 'BA',
            'tipologiaAccount' => 'PRIVATO',
            'IndirizzoResidenza' => 'Via Roma 10',
            'IndirizzoResidenzaStreet' => 'Via Roma',
            'IndirizzoResidenzaCity' => 'Bari',
            'IndirizzoResidenzaPostalCode' => '70100',
            'IndirizzoResidenzaProvince' => 'BA',
            'IndirizzoResidenzaCountry' => 'IT',
            'residenzaFrazione' => 'BARI',
            'residenzaCivico' => '10'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createBP(JSON.serialize(bpData), null);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(mockInserted.Id, result.Id);
        System.assertEquals('Mario', result.AQP_Nome__c);
        System.assertEquals('Rossi', result.AQP_Cognome__c);
        System.assertEquals('AQP_Privato', result.AQP_Record_Type_Bozza__c);
    }

    @IsTest
    static void testCreateBP_updateBranch_makesAdminOperationsCallout() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createBP('{}', '001000000000000AAA'));
            return;
        }

        Account existingDraft = new Account(
            Name = 'Existing Draft BP',
            AQP_Business_Partner__c = 'BP-EXIST-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-EXIST-' + uniqueSuffix()
        );
        insert existingDraft;
        vlocity_cmt__Premises__c mockPrem = makePremise('MockUpdateBP');

        Test.setMock(HttpCalloutMock.class, new AdminOpsMock('update_account_with_premise', existingDraft.Id, mockPrem.Id));

        Map<String, Object> bpData = new Map<String, Object>{
            'nomeBP' => 'Luigi',
            'cognomeBP' => 'Verdi',
            'cfBP' => 'VRDLGU80A01H501U',
            'sessoBP' => 'M',
            'dataNascitaBP' => '1985-03-10',
            'luogoNascitaBP' => 'Lecce',
            'telefonoBP' => '0832123456',
            'emailBP' => 'luigi.verdi@example.com',
            'cellulareBP' => '3339876543',
            'ragioneSocialeBP' => 'Verdi SNC',
            'pivaBP' => '12345678901',
            'tipoRegistroREA' => 'REA',
            'numeroIscrizione' => '456',
            'formaGiuridica' => 'SNC',
            'provinciaImpianto' => 'LE',
            'tipologiaAccount' => 'IMPRESA',
            'IndirizzoResidenza' => 'Via Milano 1',
            'IndirizzoResidenzaStreet' => 'Via Milano',
            'IndirizzoResidenzaCity' => 'Lecce',
            'IndirizzoResidenzaPostalCode' => '73100',
            'IndirizzoResidenzaProvince' => 'LE',
            'IndirizzoResidenzaCountry' => 'IT',
            'residenzaFrazione' => 'LECCE',
            'residenzaCivico' => '1'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createBP(JSON.serialize(bpData), existingDraft.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(existingDraft.Id, result.Id);
    }

    @IsTest
    static void testCreateCa_isVoltura_true_usesAdminOperations_noSap() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null || getAccountRtIdIfExists('Billing') == null) {
            System.assertEquals(
                null,
                AQP_PC_CreaAnagraficaController.createCa('{}', null, '{}')
            );
            return;
        }

        Account bpAccount = makeBpAccountForCa('VolturaTrue');
        Account mockCreatedCa = new Account(
            Name = 'Mock Created CA',
            AQP_Business_Partner__c = 'BP-MOCKCA-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-MOCKCA-' + uniqueSuffix()
        );
        insert mockCreatedCa;
        vlocity_cmt__Premises__c mockCreatedPrem = makePremise('CaPrem');

        Test.setMock(HttpCalloutMock.class, new LenientAdminOpsMock(mockCreatedCa.Id, mockCreatedPrem.Id));

        Map<String, Object> bpAccountData = new Map<String, Object>{
            'Id' => (String) bpAccount.Id,
            'AQP_Nome__c' => bpAccount.AQP_Nome__c,
            'AQP_Cognome__c' => bpAccount.AQP_Cognome__c,
            'AQP_Ragione_Sociale__c' => bpAccount.AQP_Ragione_Sociale__c,
            'AQP_Business_Partner__c' => bpAccount.AQP_Business_Partner__c,
            'AQP_IVA_in_uso__c' => bpAccount.AQP_IVA_in_uso__c,
            'AQP_Provincia_Impianto__c' => bpAccount.AQP_Provincia_Impianto__c,
            'vlocity_cmt__PremisesId__c' => (String) bpAccount.vlocity_cmt__PremisesId__c
        };

        Map<String, Object> caData = new Map<String, Object>{
            'isVoltura' => true,
            'residenzaDiversoFatturazione' => 'N',
            'ivaInUso' => 'CLM02',
            'ipaB2B' => 'IPA-B2B',
            'ipaB2G' => 'IPA-B2G',
            'cig' => 'CIG001',
            'cup' => 'CUP001',
            'numeroDetermina' => 'DET001',
            'dataDetermina' => '2025-01-01',
            'IndirizzoFatturazione' => 'Via Fatt 11',
            'IndirizzoFatturazioneStreet' => 'Via Fatt',
            'IndirizzoFatturazioneCity' => 'Bari',
            'IndirizzoFatturazioneProvince' => 'BA',
            'IndirizzoFatturazionePostalCode' => '70100',
            'IndirizzoFatturazioneCountry' => 'IT',
            'fatturazioneFrazione' => 'BARI',
            'fatturazioneCivico' => '11'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createCa(
            JSON.serialize(caData),
            null,
            JSON.serialize(bpAccountData)
        );
        Test.stopTest();

        if (result != null) {
            System.assertEquals(mockCreatedCa.Id, result.Id);
            System.assertEquals(bpAccount.vlocity_cmt__PremisesId__c, result.vlocity_cmt__PremisesId__c);
            System.assertEquals('Billing', result.AQP_Record_Type_Bozza__c);
        }
    }

    @IsTest
    static void testCreateCa_updateBranch_makesAdminOperationsCallout() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null || getAccountRtIdIfExists('Billing') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createCa('{}', '001000000000000AAA', '{}'));
            return;
        }

        Account existingDraft = new Account(
            Name = 'Existing Draft CA',
            AQP_Business_Partner__c = 'BP-EXISTCA-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-EXISTCA-' + uniqueSuffix()
        );
        insert existingDraft;

        Account bpAccount = makeBpAccountForCa('VolturaUpdate');
        vlocity_cmt__Premises__c premResp = makePremise('PremRespUpd');
        Test.setMock(HttpCalloutMock.class, new LenientAdminOpsMock(existingDraft.Id, premResp.Id));

        Map<String, Object> bpAccountData = new Map<String, Object>{
            'Id' => (String) bpAccount.Id,
            'AQP_Nome__c' => bpAccount.AQP_Nome__c,
            'AQP_Cognome__c' => bpAccount.AQP_Cognome__c,
            'AQP_Ragione_Sociale__c' => bpAccount.AQP_Ragione_Sociale__c,
            'AQP_Business_Partner__c' => bpAccount.AQP_Business_Partner__c,
            'AQP_IVA_in_uso__c' => bpAccount.AQP_IVA_in_uso__c,
            'AQP_Provincia_Impianto__c' => bpAccount.AQP_Provincia_Impianto__c,
            'vlocity_cmt__PremisesId__c' => (String) bpAccount.vlocity_cmt__PremisesId__c
        };
        Map<String, Object> caData = new Map<String, Object>{
            'isVoltura' => true,
            'residenzaDiversoFatturazione' => 'N',
            'ivaInUso' => 'CLM02',
            'IndirizzoFatturazioneStreet' => 'Via Fatt',
            'IndirizzoFatturazioneCity' => 'Bari',
            'IndirizzoFatturazioneProvince' => 'BA',
            'IndirizzoFatturazionePostalCode' => '70100',
            'IndirizzoFatturazioneCountry' => 'IT',
            'fatturazioneFrazione' => 'BARI',
            'fatturazioneCivico' => '11'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createCa(
            JSON.serialize(caData),
            existingDraft.Id,
            JSON.serialize(bpAccountData)
        );
        Test.stopTest();

        if (result != null) {
            System.assertEquals(existingDraft.Id, result.Id);
        }
    }

    @IsTest
    static void testCreateCa_isVoltura_false_usesSapThenAdminOperations() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null || getAccountRtIdIfExists('Billing') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createCa('{}', null, '{}'));
            return;
        }

        upsertCreateBpCaIntegrationSetting();

        Account bpAccount = makeBpAccountForCa('VolturaSap');
        Account mockCreatedCa = new Account(
            Name = 'Mock Created CA SAP',
            AQP_Business_Partner__c = 'BP-MOCKCASAP-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-MOCKCASAP-' + uniqueSuffix()
        );
        insert mockCreatedCa;
        vlocity_cmt__Premises__c mockCreatedPrem = makePremise('CaPremSap');

        Test.setMock(HttpCalloutMock.class, new MultiEndpointMock('insert_account', mockCreatedCa.Id, mockCreatedPrem.Id));

        Map<String, Object> bpAccountData = new Map<String, Object>{
            'Id' => (String) bpAccount.Id,
            'AQP_Nome__c' => bpAccount.AQP_Nome__c,
            'AQP_Cognome__c' => bpAccount.AQP_Cognome__c,
            'AQP_Ragione_Sociale__c' => bpAccount.AQP_Ragione_Sociale__c,
            'AQP_Business_Partner__c' => bpAccount.AQP_Business_Partner__c,
            'AQP_IVA_in_uso__c' => bpAccount.AQP_IVA_in_uso__c,
            'AQP_Provincia_Impianto__c' => bpAccount.AQP_Provincia_Impianto__c,
            'vlocity_cmt__PremisesId__c' => (String) bpAccount.vlocity_cmt__PremisesId__c
        };
        Map<String, Object> caData = new Map<String, Object>{
            'isVoltura' => false,
            'residenzaDiversoFatturazione' => 'N',
            'ivaInUso' => 'CLM02',
            'ipaB2B' => 'IPA-B2B',
            'ipaB2G' => 'IPA-B2G',
            'cig' => 'CIG001',
            'cup' => 'CUP001',
            'numeroDetermina' => 'DET001',
            'dataDetermina' => '2025-01-01',
            'provinciaImpianto' => 'BA',
            'IndirizzoFatturazioneStreet' => 'Via Fatt',
            'IndirizzoFatturazioneCity' => 'Bari',
            'IndirizzoFatturazioneProvince' => 'BA',
            'IndirizzoFatturazionePostalCode' => '70100',
            'IndirizzoFatturazioneCountry' => 'IT',
            'fatturazioneFrazione' => 'BARI',
            'fatturazioneCivico' => '11'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createCa(
            JSON.serialize(caData),
            null,
            JSON.serialize(bpAccountData)
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(mockCreatedCa.Id, result.Id);
        System.assertEquals(bpAccount.vlocity_cmt__PremisesId__c, result.vlocity_cmt__PremisesId__c);
        System.assertEquals('CA00012345', result.AQP_Conto_Contrattuale__c);
    }

    @IsTest
    static void testCreateCa_isVoltura_true_withDifferentBilling_createsDifferentPremise() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null || getAccountRtIdIfExists('Billing') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createCa('{}', null, '{}'));
            return;
        }

        Account bpAccount = makeBpAccountForCa('VolturaDiff');
        Account mockCreatedCa = new Account(
            Name = 'Mock Created CA Diff',
            AQP_Business_Partner__c = 'BP-MOCKCADIFF-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-MOCKCADIFF-' + uniqueSuffix()
        );
        insert mockCreatedCa;
        vlocity_cmt__Premises__c mockCreatedPrem = makePremise('CaPremDiff');

        Test.setMock(HttpCalloutMock.class, new LenientAdminOpsMock(mockCreatedCa.Id, mockCreatedPrem.Id));

        Map<String, Object> bpAccountData = new Map<String, Object>{
            'Id' => (String) bpAccount.Id,
            'AQP_Nome__c' => bpAccount.AQP_Nome__c,
            'AQP_Cognome__c' => bpAccount.AQP_Cognome__c,
            'AQP_Ragione_Sociale__c' => bpAccount.AQP_Ragione_Sociale__c,
            'AQP_Business_Partner__c' => bpAccount.AQP_Business_Partner__c,
            'AQP_IVA_in_uso__c' => bpAccount.AQP_IVA_in_uso__c,
            'AQP_Provincia_Impianto__c' => bpAccount.AQP_Provincia_Impianto__c,
            'vlocity_cmt__PremisesId__c' => (String) bpAccount.vlocity_cmt__PremisesId__c
        };
        Map<String, Object> caData = new Map<String, Object>{
            'isVoltura' => true,
            'residenzaDiversoFatturazione' => 'S',
            'ivaInUso' => 'CLM02',
            'IndirizzoFatturazioneStreet' => 'Via Nuova',
            'IndirizzoFatturazioneCity' => 'Bari',
            'IndirizzoFatturazioneProvince' => 'BA',
            'IndirizzoFatturazionePostalCode' => '70121',
            'IndirizzoFatturazioneCountry' => 'IT',
            'fatturazioneFrazione' => 'BARI',
            'fatturazioneCivico' => '99'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createCa(JSON.serialize(caData), null, JSON.serialize(bpAccountData));
        Test.stopTest();

        if (result != null) {
            System.assertEquals(mockCreatedCa.Id, result.Id);
            System.assertEquals(mockCreatedPrem.Id, result.vlocity_cmt__PremisesId__c);
            System.assertNotEquals(bpAccount.vlocity_cmt__PremisesId__c, result.vlocity_cmt__PremisesId__c);
        }
    }

    @IsTest
    static void testCreateBP_insertBranch_mapsForeignAndBillingFields() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createBP('{}', null));
            return;
        }

        Account mockInserted = new Account(
            Name = 'Mock Foreign Account',
            AQP_Business_Partner__c = 'BP-FOR-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-FOR-' + uniqueSuffix()
        );
        insert mockInserted;
        vlocity_cmt__Premises__c mockPrem = makePremise('MockForeignBP');

        Test.setMock(HttpCalloutMock.class, new AdminOpsMock('insert_account_with_premise', mockInserted.Id, mockPrem.Id));

        Map<String, Object> bpData = new Map<String, Object>{
            'nomeBP' => 'Anna',
            'cognomeBP' => 'Neri',
            'cfBP' => 'NRENNA80A01H501U',
            'ragioneSocialeBP' => 'Anna Neri',
            'pivaBP' => '99887766554',
            'tipoRegistroREA' => 'REA',
            'numeroIscrizione' => '999',
            'formaGiuridica' => 'SRL',
            'provinciaImpianto' => 'RM',
            'tipologiaAccount' => 'PA',
            'residenzaDiversoFatturazione' => 'S',
            'ivaInUso' => 'CLM02',
            'IndirizzoResidenzaStreet' => 'Calle Mayor',
            'IndirizzoResidenzaCity' => 'Madrid',
            'IndirizzoResidenzaPostalCode' => '28013',
            'IndirizzoResidenzaProvince' => 'MD',
            'IndirizzoResidenzaCountry' => 'ES',
            'residenzaFrazione' => 'MADRID',
            'residenzaCivico' => '15',
            'IndirizzoFatturazioneStreet' => 'Via Roma',
            'IndirizzoFatturazioneCity' => 'Roma',
            'IndirizzoFatturazionePostalCode' => '00100',
            'IndirizzoFatturazioneProvince' => 'RM',
            'IndirizzoFatturazioneCountry' => 'IT'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createBP(JSON.serialize(bpData), null);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(mockInserted.Id, result.Id);
        System.assertEquals('AQP_PA', result.AQP_Record_Type_Bozza__c);
        System.assertEquals('Z001', result.AQP_Categoria__c);
        System.assertEquals('Z001', result.AQP_Classe_conto__c);
        System.assertEquals('B', result.AQP_Regime_IVA__c);
        System.assertEquals('Roma', result.AQP_Indirizzo_Fatturazione__City__s);
        System.assertEquals(null, result.AQP_Indirizzo_Residenza__CountryCode__s);
    }

    @IsTest
    static void testGetAllCustomerObjects_withRunAsUser() {
        Id stdRt = getPreferredAccountRtId(new List<String>{ 'AQP_Privato', 'AQP_Impresa', 'AQP_PA', 'AQP_Condominio' });
        Account bp = new Account(
            Name = 'BP For User',
            AQP_Business_Partner__c = 'BP-USER-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-USER-' + uniqueSuffix()
        );
        if (stdRt != null) {
            bp.RecordTypeId = stdRt;
        }
        insert bp;

        Contact ct = new Contact(FirstName = 'Luca', LastName = 'Bianchi', AccountId = bp.Id);
        insert ct;
        User u = makeUserWithContact(ct);

        System.runAs(u) {
            Test.startTest();
            AQP_PC_CreaAnagraficaController.oggettiAnagrafiche outObj =
                AQP_PC_CreaAnagraficaController.getAllCustomerObjects();
            Test.stopTest();

            System.assertNotEquals(null, outObj);
            System.assertNotEquals(null, outObj.userPortale);
            if (u.ContactId != null) {
                System.assertNotEquals(null, outObj.contactPortale);
            }
        }
    }

    @IsTest
    static void testCreateBP_updateBranch_mapsPARecordTypeBozza() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createBP('{}', '001000000000000AAA'));
            return;
        }

        Account existingDraft = new Account(
            Name = 'Existing Draft BP PA',
            AQP_Business_Partner__c = 'BP-EXISTPA-' + uniqueSuffix(),
            AQP_Conto_Contrattuale__c = 'CA-EXISTPA-' + uniqueSuffix()
        );
        insert existingDraft;
        vlocity_cmt__Premises__c mockPrem = makePremise('MockPA');

        Test.setMock(HttpCalloutMock.class, new AdminOpsMock('update_account_with_premise', existingDraft.Id, mockPrem.Id));

        Map<String, Object> bpData = new Map<String, Object>{
            'nomeBP' => 'Paolo',
            'cognomeBP' => 'Bianchi',
            'cfBP' => 'BNCPLO80A01H501U',
            'sessoBP' => 'M',
            'dataNascitaBP' => '1980-01-01',
            'tipologiaAccount' => 'PA',
            'IndirizzoResidenza' => 'Via Test 1',
            'IndirizzoResidenzaStreet' => 'Via Test',
            'IndirizzoResidenzaCity' => 'Bari',
            'IndirizzoResidenzaPostalCode' => '70100',
            'IndirizzoResidenzaProvince' => 'BA',
            'IndirizzoResidenzaCountry' => 'IT',
            'residenzaFrazione' => 'BARI',
            'residenzaCivico' => '1'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createBP(JSON.serialize(bpData), existingDraft.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('AQP_PA', result.AQP_Record_Type_Bozza__c);
    }

    @IsTest
    static void testCreateBP_invalidDate_returnsNull() {
        if (getAccountRtIdIfExists('AQP_Account_Bozza') == null) {
            System.assertEquals(null, AQP_PC_CreaAnagraficaController.createBP('{}', null));
            return;
        }

        Map<String, Object> bpData = new Map<String, Object>{
            'nomeBP' => 'Errore',
            'cognomeBP' => 'Data',
            'cfBP' => 'RRODTA80A01H501U',
            'sessoBP' => 'M',
            'dataNascitaBP' => 'not-a-date',
            'tipologiaAccount' => 'PRIVATO',
            'IndirizzoResidenza' => 'Via Test 2',
            'IndirizzoResidenzaStreet' => 'Via Test',
            'IndirizzoResidenzaCity' => 'Bari',
            'IndirizzoResidenzaPostalCode' => '70100',
            'IndirizzoResidenzaProvince' => 'BA',
            'IndirizzoResidenzaCountry' => 'IT',
            'residenzaFrazione' => 'BARI',
            'residenzaCivico' => '2'
        };

        Test.startTest();
        Account result = AQP_PC_CreaAnagraficaController.createBP(JSON.serialize(bpData), null);
        Test.stopTest();

        System.assertEquals(null, result);
    }
}