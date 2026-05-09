/**
 * @description Test class for AQP_PC_AlertForteConsumi_Ctrl
 *              Covers attivazione (phone+email, phone-only, email-only)
 *              and disattivazione, plus empty-contracts branch.
 */
@IsTest
public with sharing class AQP_PC_AlertForteConsumi_Ctrl_Test {

    // ─── helpers ────────────────────────────────────────────────────

    private static Account createBusinessAccount() {
        Account bp = new Account();
        bp.Name = 'BP Test Alert';
        bp.AQP_Business_Partner__c = 'BP-ALERTFC01';
        bp.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                              .get('AQP_Privato').getRecordTypeId();
        insert bp;
        return bp;
    }

    private static Account createBillingAccount(Id parentId) {
        Account ca = new Account();
        ca.Name = 'CA Alert Test';
        ca.AQP_Conto_Contrattuale__c = 'CA-ALERTFC01';
        ca.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                              .get('Billing').getRecordTypeId();
        ca.ParentId = parentId;
        insert ca;
        return ca;
    }

    private static Contract createContract(Id billingAccountId, Id customerAccountId) {
        Contract ctr = new Contract();
        ctr.AccountId = billingAccountId;
        ctr.ContractTerm = 12;
        ctr.AQP_CustomerAccount__c = customerAccountId;
        ctr.AQP_Numero_Contratto__c = '000ALERTFC';
        insert ctr;
        return ctr;
    }

    private static AQP_Tassonomia__c createTassonomia(String name) {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name = name;
        t.Processo__c = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c = 'Verifica';
        t.AQP_Categoria__c = 'Livello';
        t.AQP_Sottocategoria__c = 'Pressione';
        t.AQP_Attivo__c = true;
        t.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert t;
        return t;
    }

    // ─── attivazione: phone + email → canale Email;SMS ──────────────

    @IsTest
    static void attivazionePhoneAndEmail() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Alert Forti Consumi - Attivazione');

        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(
            new List<String>{ ctr.Id }, '3331234567', 'test@test.it', 'WEB'
        );
        Test.stopTest();

        System.assertEquals('OK', result);
        Account updated = [SELECT AQP_Stato_Alert_Forti_Consumi__c, AQP_Canale_Alert_Forti_Consumi__c
                           FROM Account WHERE Id = :ca.Id];
        System.assertEquals('Attivo', updated.AQP_Stato_Alert_Forti_Consumi__c);
        System.assert(
            updated.AQP_Canale_Alert_Forti_Consumi__c == 'Email;SMS' ||
            updated.AQP_Canale_Alert_Forti_Consumi__c == 'SMS;Email',
            'Unexpected channel value: ' + updated.AQP_Canale_Alert_Forti_Consumi__c
        );

        List<Case> cases = [SELECT Id, Status FROM Case WHERE AQP_Contract__c = :ctr.Id];
        System.assertEquals(1, cases.size());
        System.assertEquals('Chiuso', cases[0].Status);
    }

    // ─── attivazione: phone only → canale SMS ───────────────────────

    @IsTest
    static void attivazionePhoneOnly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Alert Forti Consumi - Attivazione');

        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(
            new List<String>{ ctr.Id }, '3331234567', null, 'WEB'
        );
        Test.stopTest();

        System.assertEquals('OK', result);
        Account updated = [SELECT AQP_Canale_Alert_Forti_Consumi__c FROM Account WHERE Id = :ca.Id];
        System.assertEquals('SMS', updated.AQP_Canale_Alert_Forti_Consumi__c);
    }

    // ─── attivazione: email only → canale Email ─────────────────────

    @IsTest
    static void attivazioneEmailOnly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Alert Forti Consumi - Attivazione');

        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(
            new List<String>{ ctr.Id }, null, 'test@test.it', 'WEB'
        );
        Test.stopTest();

        System.assertEquals('OK', result);
        Account updated = [SELECT AQP_Canale_Alert_Forti_Consumi__c FROM Account WHERE Id = :ca.Id];
        System.assertEquals('Email', updated.AQP_Canale_Alert_Forti_Consumi__c);
    }

    // ─── attivazione: nessun contratto trovato ──────────────────────

    @IsTest
    static void attivazioneNoContracts() {
        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(
            new List<String>(), '333', 'a@b.it', 'WEB'
        );
        Test.stopTest();

        System.assertEquals('Selezionare almeno un contratto', result);
    }

    // ─── disattivazione happy path ──────────────────────────────────

    @IsTest
    static void disattivazioneHappyPath() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Alert Forti Consumi - Disattivazione');

        // Pre-set to Attivo so we can verify it changes
        ca.AQP_Stato_Alert_Forti_Consumi__c = 'Attivo';
        update ca;

        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi(
            new List<String>{ ctr.Id }, 'WEB'
        );
        Test.stopTest();

        System.assertEquals('OK', result);
        Account updated = [SELECT AQP_Stato_Alert_Forti_Consumi__c, AQP_Canale_Alert_Forti_Consumi__c
                           FROM Account WHERE Id = :ca.Id];
        System.assertEquals('Disattivo', updated.AQP_Stato_Alert_Forti_Consumi__c);
        System.assert(String.isBlank(updated.AQP_Canale_Alert_Forti_Consumi__c));
    }

    // ─── disattivazione: nessun contratto trovato ───────────────────

    @IsTest
    static void disattivazioneNoContracts() {
        Test.startTest();
        String result = AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi(
            new List<String>(), 'WEB'
        );
        Test.stopTest();

        System.assertEquals('Selezionare almeno un contratto', result);
    }
}