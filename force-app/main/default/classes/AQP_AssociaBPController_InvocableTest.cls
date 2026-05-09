@IsTest
private class AQP_AssociaBPController_InvocableTest {
    private static Id getAccountRtId(String developerName) {
        Map<String, Schema.RecordTypeInfo> byDev = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        return byDev.containsKey(developerName) ? byDev.get(developerName).getRecordTypeId() : null;
    }

    private static Id ensureTassonomiaId() {
        String tassName = 'UT Tassonomia Associa Invocable';
        List<AQP_Tassonomia__c> rows = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = :tassName LIMIT 1];
        if (!rows.isEmpty()) {
            return rows[0].Id;
        }
        AQP_Tassonomia__c t = new AQP_Tassonomia__c(
            Name = tassName,
            AQP_Codice__c = '000000009999998',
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

    private static Account makeAccount(String name, String rtDevName) {
        String unique = String.valueOf(DateTime.now().getTime());
        Map<String, Object> body = new Map<String, Object>{
            'BPCodeWS' => 'BP-INV-' + unique,
            'accountRTDevName' => 'AQP_Privato',
            'AQP_Nome__c' => 'Mario',
            'AQP_Cognome__c' => 'Rossi',
            'AQP_Codice_Fiscale__c' => 'RSSMRA80A01H501U',
            'AQP_Sesso__c' => 'M',
            'AQP_Luogo_di_nascita__c' => 'Bari',
            'AQP_Data_di_nascita__c' => '1980-01-01',
            'AQP_Email__c' => 'invocable.' + unique + '@example.com',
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
        Map<String, String> outMap = AQP_PC_WizardAnagraficaController.insertBPandCA(JSON.serialize(body), false);
        Account a = [SELECT Id, Name, RecordTypeId FROM Account WHERE Id = :outMap.get('IdBusinessPartner') LIMIT 1];
        a.Name = name;
        Id rtId = getAccountRtId(rtDevName);
        if (rtId != null) {
            a.RecordTypeId = rtId;
        }
        update a;
        return a;
    }

    @IsTest
    static void testInvocable_invalidInput_throws() {
        Boolean thrown = false;
        try {
            AQP_AssociaBPController.associaCaseContactToBusinessPartner(new List<AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest>{
                new AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest()
            });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assertEquals(true, thrown);
    }

    @IsTest
    static void testInvocable_caseWithoutContact_throws() {
        Account source = makeAccount('Source No Contact', 'AQP_Privato');
        Account target = makeAccount('Target No Contact', 'AQP_Privato');
        Case cs = new Case(
            Subject = 'Case NC',
            Status = 'New',
            Origin = 'Web',
            AccountId = source.Id,
            AQP_Tassonomia__c = ensureTassonomiaId(),
            AQP_TechSkip__c = true,
            AQP_SkipTrigger__c = true,
            AQP_Skip_Engine__c = true
        );
        insert cs;

        AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest req = new AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest();
        req.caseId = cs.Id;
        req.businessPartnerId = target.Id;

        Boolean thrown = false;
        try {
            AQP_AssociaBPController.associaCaseContactToBusinessPartner(new List<AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest>{ req });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assertEquals(true, thrown);
    }

    @IsTest
    static void testInvocable_success_createsRelation_andUpdatesContact() {
        Id webRt = getAccountRtId('AQP_Persona_Fisica_WEB');
        String sourceRt = webRt != null ? 'AQP_Persona_Fisica_WEB' : 'AQP_Privato';

        Account source = makeAccount('Source WEB', sourceRt);
        source.AQP_Nome__c = 'Mario';
        source.AQP_Cognome__c = 'Rossi';
        source.AQP_Codice_Fiscale__c = 'RSSMRA80A01H501U';
        source.AQP_Luogo_di_nascita__c = 'Bari';
        source.AQP_Sesso__c = 'M';
        source.AQP_Nazionalita__c = 'IT';
        source.AQP_Partita_IVA__c = '12345678901';
        source.AQP_Ragione_Sociale__c = 'Ragione Rossi';
        source.AQP_Codice_Fiscale_Numerico__c = '12345678901';
        update source;

        Account target = makeAccount('Target BP', 'AQP_Privato');

        Contact c = new Contact(
            FirstName = 'Old',
            LastName = 'Name',
            AccountId = source.Id,
            Email = 'invocable.' + String.valueOf(DateTime.now().getTime()) + '@example.com'
        );
        insert c;

        AccountContactRelation sourceRel = [
            SELECT Id, AQP_As__c
            FROM AccountContactRelation
            WHERE AccountId = :source.Id AND ContactId = :c.Id
            LIMIT 1
        ];
        sourceRel.AQP_As__c = 'Altro';
        update sourceRel;

        Case cs = new Case(
            Subject = 'Case Success',
            Status = 'New',
            Origin = 'Web',
            AccountId = source.Id,
            ContactId = c.Id,
            AQP_Tassonomia__c = ensureTassonomiaId(),
            AQP_TechSkip__c = true,
            AQP_SkipTrigger__c = true,
            AQP_Skip_Engine__c = true
        );
        insert cs;

        AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest req = new AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest();
        req.caseId = cs.Id;
        req.businessPartnerId = target.Id;

        Test.startTest();
        AQP_AssociaBPController.associaCaseContactToBusinessPartner(new List<AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest>{ req });
        Test.stopTest();

        List<AccountContactRelation> acrTarget = [
            SELECT Id, AccountId, ContactId, AQP_As__c
            FROM AccountContactRelation
            WHERE AccountId = :target.Id AND ContactId = :c.Id
        ];
        System.assertEquals(1, acrTarget.size());
        System.assertEquals('Altro', acrTarget[0].AQP_As__c);

        Contact cAfter = [
            SELECT Id, AccountId, FirstName, LastName, AQP_Codice_Fiscale__c, AQP_CF_dell_account__c, AQP_Ragione_Sociale__c, AQP_Partita_IVA__c
            FROM Contact
            WHERE Id = :c.Id
        ];
        System.assertEquals(target.Id, cAfter.AccountId);
        System.assertEquals('Mario', cAfter.FirstName);
        System.assertEquals('Rossi', cAfter.LastName);

    }

    @IsTest
    static void testInvocable_targetRelationAlreadyExists_noDuplicate() {
        Account source = makeAccount('Source Existing', 'AQP_Privato');
        Account target = makeAccount('Target Existing', 'AQP_Privato');

        Contact c = new Contact(
            FirstName = 'Anna',
            LastName = 'Verdi',
            AccountId = source.Id,
            Email = 'existing.' + String.valueOf(DateTime.now().getTime()) + '@example.com'
        );
        insert c;

        insert new AccountContactRelation(AccountId = target.Id, ContactId = c.Id, IsActive = true);

        Case cs = new Case(
            Subject = 'Case Existing',
            Status = 'New',
            Origin = 'Web',
            AccountId = source.Id,
            ContactId = c.Id,
            AQP_Tassonomia__c = ensureTassonomiaId(),
            AQP_TechSkip__c = true,
            AQP_SkipTrigger__c = true,
            AQP_Skip_Engine__c = true
        );
        insert cs;

        AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest req = new AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest();
        req.caseId = cs.Id;
        req.businessPartnerId = target.Id;

        Test.startTest();
        AQP_AssociaBPController.associaCaseContactToBusinessPartner(new List<AQP_AssociaBPController.FlowAssociateCaseContactToBPRequest>{ req });
        Test.stopTest();

        Integer countRel = [
            SELECT COUNT()
            FROM AccountContactRelation
            WHERE AccountId = :target.Id AND ContactId = :c.Id
        ];
        System.assertEquals(1, countRel);
    }
}