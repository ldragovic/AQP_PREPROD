@IsTest
private class AQP_WizardAnagraficaController_SmokeTest {
    private static Account makeBp(String suffix) {
        Account bp = new Account(
            Name = 'BP Smoke ' + suffix,
            RecordTypeId = AQP_Constants.privatoAccountRecordTypeId,
            AQP_Business_Partner__c = 'BP-SMOKE-' + suffix,
            AQP_Codice_Fiscale__c = 'RSSMRA80A01H501U',
            AQP_SkipTech__c = true
        );
        insert bp;
        return bp;
    }

    private static Account makeCa(Id bpId, String suffix) {
        Account ca = new Account(
            Name = 'CA Smoke ' + suffix,
            ParentId = bpId,
            RecordTypeId = AQP_Constants.billingAccountRecordTypeId,
            AQP_Conto_Contrattuale__c = 'CA-SMOKE-' + suffix,
            AQP_SkipTech__c = true
        );
        insert ca;
        return ca;
    }

    @IsTest
    static void testDecodeAndHelpers() {
        String sexM = AQP_WizardAnagraficaController.getSexByDayOfBirth('15');
        String sexF = AQP_WizardAnagraficaController.getSexByDayOfBirth('52');
        String dob = AQP_WizardAnagraficaController.getDateOfBirth('85A01');
        Integer year = AQP_WizardAnagraficaController.getYearOfBirth('85');
        Map<String, String> place = AQP_WizardAnagraficaController.getPlaceOfBirth('XXXX');
        Map<String, String> decoded = AQP_WizardAnagraficaController.decodeFiscalCode('RSSMRA85A01H501U');
        List<AQP_Regioni_Estere__mdt> md = AQP_WizardAnagraficaController.getAllMetadata();

        System.assertEquals('M', sexM);
        System.assertEquals('F', sexF);
        System.assertNotEquals(null, dob);
        System.assertNotEquals(null, year);
        System.assertNotEquals(null, place);
        System.assertEquals('y', place.get('error'));
        System.assertNotEquals(null, decoded);
        System.assertNotEquals(null, md);
    }

    @IsTest
    static void testAdditionalSafeMethods() {
        Test.startTest();
        Boolean isPriv = AQP_WizardAnagraficaController.isBPAccountPrivato(null);
        String byId = AQP_WizardAnagraficaController.isBPAccountPrivatoById('001000000000000AAA');
        Test.stopTest();

        System.assertEquals(false, isPriv);
        System.assertNotEquals(null, byId);
    }

    @IsTest
    static void testDecodeFiscalCodeKnownPlace() {
        insert new AQP_Wizard_Comuni_Catastali__c(
            AQP_Codice_Catastale__c = 'H501',
            AQP_Comune__c = 'ROMA',
            AQP_Provincia__c = 'RM'
        );

        Map<String, String> decoded = AQP_WizardAnagraficaController.decodeFiscalCode('RSSMRA85A01H501U');
        System.assertEquals('ROMA', decoded.get('comune'));
        System.assertEquals('RM', decoded.get('provincia'));
    }

    @IsTest
    static void testGetAllAddressByBPNoSyncBranch() {
        Account bp = makeBp(String.valueOf(DateTime.now().getTime()));
        makeCa(bp.Id, String.valueOf(DateTime.now().getTime()));

        List<vlocity_cmt__Premises__c> rows = AQP_WizardAnagraficaController.getAllAddressByBP(bp.Id);
        Boolean foundSynthetic = false;
        for (vlocity_cmt__Premises__c p : rows) {
            if (p.vlocity_cmt__PremisesIdentifier__c == 'TBD') {
                foundSynthetic = true;
                break;
            }
        }
        System.assertEquals(true, foundSynthetic);
    }

    @IsTest
    static void testGetBPWrapperBranches() {
        Account bpNoData = makeBp('EMPTY' + String.valueOf(DateTime.now().getTime()));
        String jsonEmpty = '[{"Id":"' + bpNoData.Id + '"}]';
        List<AQP_WizardAnagraficaController.BPWrapper> emptyRes =
            AQP_WizardAnagraficaController.getBPWrapper(jsonEmpty, null);
        System.assertEquals(1, emptyRes.size());

        Account bp = makeBp('CAONLY' + String.valueOf(DateTime.now().getTime()));
        Account ca = makeCa(bp.Id, 'CAONLY' + String.valueOf(DateTime.now().getTime()));
        String json = '[{"Id":"' + bp.Id + '"}]';
        List<AQP_WizardAnagraficaController.BPWrapper> res =
            AQP_WizardAnagraficaController.getBPWrapper(json, null);
        Boolean foundCa = false;
        for (AQP_WizardAnagraficaController.BPWrapper w : res) {
            if (w.BillingAccountId == ca.Id) {
                foundCa = true;
                break;
            }
        }
        System.assertEquals(true, foundCa);
    }

    @IsTest
    static void testGetContractsSkipProcessWithMatricola() {
        Account bp = makeBp('CONTR' + String.valueOf(DateTime.now().getTime()));
        Account ca = makeCa(bp.Id, 'CONTR' + String.valueOf(DateTime.now().getTime()));

        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(Name = 'Premise Smoke');
        insert prem;
        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(vlocity_cmt__PremisesId__c = prem.Id);
        insert sp;

        Asset ast = new Asset(Name = 'Asset Smoke', AccountId = ca.Id, vlocity_cmt__ServicePointId__c = sp.Id);
        insert ast;

        Contract c = new Contract(
            AccountId = ca.Id,
            AQP_CustomerAccount__c = bp.Id,
            AQP_Numero_Contratto__c = 'NC-SMOKE-' + String.valueOf(DateTime.now().getTime()),
            AQP_Stato_Contratto__c = '03',
            StartDate = Date.today(),
            ContractTerm = 12,
            Status = 'Draft',
            AQP_Asset__c = ast.Id
        );
        insert c;

        insert new vlocity_cmt__InventoryItem__c(
            RecordTypeId = AQP_Constants.CONTATORE_RT,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
            vlocity_cmt__ServicePointId__c = sp.Id,
            vlocity_cmt__SerialNumber__c = 'MAT-SMOKE-1'
        );

        AQP_Tassonomia__c tass = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();

        List<AQP_WizardAnagraficaController.ContrattoWrapper> outRows =
            AQP_WizardAnagraficaController.getContracts(c.AQP_Numero_Contratto__c, 'MAT-SMOKE-1', '500000000000000AAA');

        System.assert(!outRows.isEmpty());
        System.assertEquals('MAT-SMOKE-1', outRows[0].MatricolaContatoreEsercizio);
    }

    @IsTest
    static void testInsertBPAndCAImpresaNoBpCa() {
        String unique = String.valueOf(DateTime.now().getTime());
        String payload = JSON.serialize(new Map<String, Object>{
            'BPCodeWS' => 'BP-IMP-' + unique,
            'CACodeWS' => 'CA-IMP-' + unique,
            'accountRTDevName' => 'AQP_Impresa',
            'AQP_Numero_Identificativo_Iscrizione__c' => 'NI-' + unique,
            'AQP_Ragione_Sociale__c' => 'Impresa Smoke ' + unique,
            'AQP_Codice_Fiscale_P_iva__c' => '12345678901',
            'AQP_Forma_giuridica__c' => 'SRL',
            'AQP_Tipo_Registro__c' => 'REA',
            'AQP_Email__c' => 'impresa.smoke.' + unique + '@example.com',
            'AQP_Telefono__c' => '0801234567',
            'AQP_Cellulare__c' => '3331234567',
            'AQP_IVA_in_uso__c' => 'CLM01',
            'AQP_Categoria__c' => 'Categoria',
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
                'numCivico' => '20',
                'isDiffResidenza' => 'Y'
            }
        });

        Map<String, String> ids = AQP_WizardAnagraficaController.insertBPandCA(payload, true);
        System.assertNotEquals(null, ids);
    }
}