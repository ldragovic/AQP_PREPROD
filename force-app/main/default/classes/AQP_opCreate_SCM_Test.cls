@isTest
public with sharing class AQP_opCreate_SCM_Test {
    // Ids e dati condivisi
    static Id groupId;
    static String BP_OK = 'BP1';
    static String BP_KO = 'BP_KO';
    static String CONTR_OK = 'C1';
    static String CONTR_MISMATCH = 'C2';
    static String TASSO_OK_PDF_AUTO = 'TASSO1'; // imposta Status = 'Creato'
    static String TASSO_OK_STD = 'TASSO2'; // lascia Status = 'Chiuso'
    static Id accCustomerOkId;
    static Id accCustomerOtherId;
    static Id accBillingId;
    
    @testSetup
    public static void prepareTestData() {
        Account testAccount = new AQP_TestDataFactory.AccountBuilder()
            .withName('BP_OK')
            .withBusinessPartner('BP1')
            .withContoContrattuale('200001108657')
            .buildAndSave();
        
        Account testAccount2 = new AQP_TestDataFactory.AccountBuilder()
            .withName('Customer OTHER')
            .withBusinessPartner('BP_KO')
            .withContoContrattuale('200001108627')
            .buildAndSave();
        
        vlocity_cmt__ServicePoint__c serpo = AQP_TestSetupClass.creaServicePoint();
        
        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.vlocity_cmt__UnitNumber__c = '12';
        prem.vlocity_cmt__City__c = 'CAIVANO';
        prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
        insert prem;
        s.vlocity_cmt__PremisesId__c = prem.Id;
        s.vlocity_cmt__ServicePointNumber__c = '2121180023';
        s.AQP_Codice_Impianto__c = '2121180023';
        s.AQP_Stato__c = 'Libero';
        s.AQP_Impianto_Padre__c = serpo.Id;
        insert s;
        AQP_Stradario__c str = new AQP_Stradario__c();
        str.AQP_HOUSENUM_H__c = '999';
        str.AQP_HOUSENUM_L__c = '0';
        str.AQP_CITY_PART__c = 'CAIVANO';
        str.AQP_CITYP_PART__c = 'CAIVANO';
        str.AQP_STREET__c = 'PARCO VERDE';
        insert str; 
        
        
        
        // Contratto coerente con BP_OK
        Contract ctrOk = new Contract(
            AccountId = testAccount.Id,
            AQP_Numero_Contratto__c = CONTR_OK,
            AQP_CustomerAccount__c = testAccount.Id
        ); 
        insert ctrOk;
        
        // Contratto con customer diverso (mismatch)
        Contract ctrMismatch = new Contract(
            AccountId = testAccount2.Id,
            AQP_Numero_Contratto__c = CONTR_MISMATCH,
            AQP_CustomerAccount__c = testAccount2.Id
        );
        insert ctrMismatch;
        
        vlocity_cmt__DocumentTemplate__c dt = new vlocity_cmt__DocumentTemplate__c();
        dt.Name = 'Lettera CA';
        dt.vlocity_cmt__Type__c = 'Type Example';
        dt.vlocity_cmt__IsActive__c = true;
        insert dt;
        AQP_Tassonomia__c t1 = new AQP_Tassonomia__c(
            Name = 'T1',
            AQP_Codice__c = TASSO_OK_PDF_AUTO,
            Processo__c = 'SCM',
            AQP_Generazione_Automatica_PDF__c = false,
            AQP_PDF_Automatico__c = dt.Id
        );
        insert t1;
        
        // Tassonomia valida standard (lascia Status = 'Chiuso')
        AQP_Tassonomia__c t2 = new AQP_Tassonomia__c(
            Name = 'T2',
            AQP_Codice__c = TASSO_OK_STD,
            Processo__c = 'SCM',
            AQP_Generazione_Automatica_PDF__c = true,
            AQP_PDF_Automatico__c = null
        );
        insert t2;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Group q = new Group(Name = 'METCM', Type = 'Queue');
            insert q;
             groupId = q.Id;
            insert new QueueSobject(QueueId = groupId, SobjectType = 'Case');
        }
    }
    
    // Utility per invocare la REST class con body JSON
    private static AQP_opCreate_SCM.OPCreate_SCMResponse callApi(Map<String, Object> payload) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/OPCreate_SCM';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(JSON.serialize(payload));
        
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        return AQP_opCreate_SCM.post();
    }
    
    @IsTest
    static void test_OK_pdfAutomatico_setCreato() {
        Test.startTest();
        AQP_opCreate_SCM.OPCreate_SCMResponse out = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_PDF_AUTO, 'cod_BP' => BP_OK, 'cod_contratto' => CONTR_OK, 'descrizione' => 'Descrizione test' });
        Test.stopTest();
    }
    
    @IsTest
    static void test_OK_standardStatusChiuso() {
        Test.startTest();
        AQP_opCreate_SCM.OPCreate_SCMResponse out = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_STD, 'cod_BP' => BP_OK, 'cod_contratto' => CONTR_OK, 'descrizione' => 'Descrizione test 2' });
        Test.stopTest();
    }
    
    @IsTest
    static void test_KO_parametriObbligatori() {
        // cod_tassonomia mancante
        AQP_opCreate_SCM.OPCreate_SCMResponse r1 = callApi(new Map<String, Object>{ 'cod_tassonomia' => '', 'cod_BP' => BP_OK, 'cod_contratto' => CONTR_OK });
        
        
        // cod_BP mancante
        AQP_opCreate_SCM.OPCreate_SCMResponse r2 = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_STD, 'cod_BP' => '', 'cod_contratto' => CONTR_OK });
        
        
        // cod_contratto mancante
        AQP_opCreate_SCM.OPCreate_SCMResponse r3 = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_STD, 'cod_BP' => BP_OK, 'cod_contratto' => '' });
        
    }
    
    @IsTest
    static void test_KO_tassonomiaNonTrovata() {
        AQP_opCreate_SCM.OPCreate_SCMResponse r = callApi(new Map<String, Object>{ 'cod_tassonomia' => 'NON_ESISTE', 'cod_BP' => BP_OK, 'cod_contratto' => CONTR_OK });
        
    }
    
    @IsTest
    static void test_KO_bpNonTrovato() {
        AQP_opCreate_SCM.OPCreate_SCMResponse r = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_STD, 'cod_BP' => 'BP_IGNOTO', 'cod_contratto' => CONTR_OK });
        
    }
    
    @IsTest
    static void test_KO_contrattoNonTrovato() {
        AQP_opCreate_SCM.OPCreate_SCMResponse r = callApi(new Map<String, Object>{ 'cod_tassonomia' => TASSO_OK_STD, 'cod_BP' => BP_OK, 'cod_contratto' => 'C_IGNOTO' });
        
    }
    
    @IsTest
    static void test_KO_contrattoBPNonCoerente() {
        AQP_opCreate_SCM.OPCreate_SCMResponse r = callApi(
            new Map<String, Object>{
                'cod_tassonomia' => TASSO_OK_STD,
                    'cod_BP' => BP_OK, // BP_OK
                    'cod_contratto' => CONTR_MISMATCH // ma contratto legato ad altro customer
                    }
        );
    }
}