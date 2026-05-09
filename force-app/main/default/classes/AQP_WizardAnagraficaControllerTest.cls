@isTest
private with sharing class AQP_WizardAnagraficaControllerTest {

    @TestSetup
    static void setup(){
        Account a = new Account();
        a.Name = 'Test Account';
        a.AQP_Business_Partner__c = 'BP-TEST020202';
        a.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
        a.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';

        insert a;

        Account ca = new Account();
        ca.Name = 'CA Test Account';
        ca.AQP_Conto_Contrattuale__c = 'CA-TEST020202';
        ca.ParentId = a.Id;
        ca.RecordTypeId = AQP_Constants.billingAccountRecordTypeId;

        insert ca;

        Contract newContract = new Contract();
        newContract.AQP_CustomerAccount__c = a.Id;
        newContract.AccountId = ca.Id;
        newContract.StartDate = Date.today();
        newContract.EndDate = Date.today().addMonths(12);
        newContract.Status = 'Draft';
        newContract.AQP_Numero_Contratto__c = 'nc123';

        insert newContract;


        vlocity_cmt__InventoryItem__c v = new vlocity_cmt__InventoryItem__c();
        v.vlocity_cmt__SerialNumber__c = 'ma123';

        insert v;

        Contact c  = new Contact();
        c.FirstName = 'Test';
        c.LastName = 'Test';
        c.AccountId = a.Id;
        c.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';

        insert c;
    }

    @isTest
    static void getInfoForWizardTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWizardAnagrafica());
        AQP_WizardAnagraficaController.getInfoForWizard(caseLetturazione.Id);
        AQP_WizardAnagraficaController.getInfoForWizardAttributzioniLavori(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest 
    static void leadsTest() {
       /* Lead ld = new AQP_TestDataFactory.LeadBuilder().withCodiceFiscale('GRNRFL97C18D789N').buildAndSave();
        Test.startTest();
        AQP_WizardAnagraficaController.updateLeadInfo(JSON.serialize(ld));
        AQP_WizardAnagraficaController.getLeadsList(ld.Name, ld.AQP_Codice_Fiscale__c, null);
        AQP_WizardAnagraficaController.getAllAddressByBP('');
        Test.stopTest();*/
    } 

    @IsTest
    static void getBPWrapperTest(){
        Account a = [SELECT Id FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;

        String inputJson = '[{"Id":"'+accId+'"}]';
        AQP_WizardAnagraficaController.getBPWrapper(inputJson,'123');
    }

    @IsTest
    static void getContractTest(){
        AQP_WizardAnagraficaController.getContracts('nc123','','');
    }

    @IsTest
    static void getContractTestNA(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = 'ma123';
        insert invItem;
        Contract cont = new AQP_TestDataFactory.ContractBuilder().buildAndSave();
        Asset ass = new Asset();
        ass.Name = 'test';
        ass.AccountId = cont.AccountId;
        ass.vlocity_cmt__ServicePointId__c = serv.Id;
        insert ass;        
        cont.AQP_Asset__c = ass.Id;
        update cont;
        Test.startTest();
        AQP_WizardAnagraficaController.getContracts('N/A','ma123','');
        Test.stopTest();
    }

    @IsTest
    static void getActiveContactsOfBPTest(){
        Account a = [SELECT Id FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;
        AQP_WizardAnagraficaController.getActiveContactsOfBP(accId,null,0,0);
    }

    @IsTest
    static void getPicklistValueACRelQualitaDiTest(){
        AQP_WizardAnagraficaController.getPicklistValueACRelQualitaDi();
    }

    @IsTest
    static void getSobjectPicklistValuesTest(){
        AQP_WizardAnagraficaController.getSobjectPicklistValues('Account','AQP_Tipo_Registro__c');
        AQP_WizardAnagraficaController.getSobjectPicklistValues('Account','AQP_Forma_giuridica__c');
        AQP_WizardAnagraficaController.getSobjectPicklistValues('AccountContactRelation','AQP_As__c');
    }

    @IsTest
    static void updateContactWrapperTest(){
        String inputJson = '{"FirstName":"Test"}';
        AQP_WizardAnagraficaController.updateContactWrapper(inputJson);
    }

    @IsTest
    static void isBPAccountPrivatoTest(){
        Account a = [SELECT Id FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;
        AQP_WizardAnagraficaController.isBPAccountPrivato(accId);
    }

    @IsTest
    static void isBPAccountPrivatoByIdTest(){
        Account a = [SELECT Id FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;
        AQP_WizardAnagraficaController.isBPAccountPrivatoById(accId);
    }

    @IsTest
    static void insertWrapperTest(){
        String inputJson = '{"FirstName":"Test","LastName":"Test"}';
        AQP_WizardAnagraficaController.insertWrapper(inputJson);
    }

    @IsTest
    static void getAccountBPPrivatoWrapperTest(){
        Account a = [SELECT Id, AQP_Codice_Fiscale__c FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;
        String fiscalCode = a.AQP_Codice_Fiscale__c;
        AQP_WizardAnagraficaController.getAccountBPPrivatoWrapper(accId,fiscalCode);
        AQP_WizardAnagraficaController.getAccountBPPrivatoWrapper(null,fiscalCode);
    }

    @IsTest
    static void checkConguenzaCFTest(){
        AQP_WizardAnagraficaController.checkConguenzaCF('test','test','tsttst54r24f852t');
    }

    @IsTest
    static void insertBPandCATest(){
        String inputJson = '{"AQP_Data_di_nascita__c":"1997-03-18","accountRTDevName":"AQP_Privato","AQP_IVA_in_uso__c":"CLM02","FirstName":"Test","LastName":"Test","isDiffResidenza":"N","Indirizzo":{"city":"Caivano","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"},"IndirizzoFatturazione":{"city":"new york","isDiffResidenza":"N","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"}}';
        AQP_WizardAnagraficaController.insertBPandCA(inputJson,false);
    }
    @IsTest
    static void insertBPandCABozzaTest(){
        String inputJson = '{"AQP_Data_di_nascita__c":"1997-03-18","accountRTDevName":"AQP_Privato","AQP_IVA_in_uso__c":"CLM02","FirstName":"Test","LastName":"Test","isDiffResidenza":"N","Indirizzo":{"city":"Caivano","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"},"IndirizzoFatturazione":{"city":"new york","isDiffResidenza":"N","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"}}';
        AQP_WizardAnagraficaController.insertBPandCA(inputJson,true);
    }

    @IsTest
    static void insertCATest(){
        Account BpAcc = [SELECT Id FROM Account where Name='Test Account'];
        String inputJson = '{"AQP_IVA_in_uso__c":"CLM02","CACodeWS":"CA-TEST020202","IdBusinessPartner":"'+BpAcc.Id+'","FirstName":"Test","LastName":"Test","isDiffResidenza":"N","Indirizzo":{"city":"new york"},"IndirizzoFatturazione":{"city":"new york","isDiffResidenza":"N","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"}}';
        AQP_WizardAnagraficaController.insertCA(inputJson,false);
    }
    @IsTest
    static void insertCABozzaTest(){
        Account BpAcc = [SELECT Id FROM Account where Name='Test Account'];
        String inputJson = '{"AQP_IVA_in_uso__c":"CLM02","CACodeWS":"CA-TEST020202","IdBusinessPartner":"'+BpAcc.Id+'","FirstName":"Test","LastName":"Test","isDiffResidenza":"N","Indirizzo":{"city":"new york"},"IndirizzoFatturazione":{"city":"new york","isDiffResidenza":"N","street":"Vico Stigliano","country":"Italy","postalCode":"80027","province":"NA","localita":"Caivano","numCivico":"23"}}';
        AQP_WizardAnagraficaController.insertCA(inputJson,true);
    }
    @IsTest
    static void businessPartnerInfoTest(){
        Account a = [SELECT Id, AQP_Codice_Fiscale__c FROM Account WHERE RecordTypeId =: AQP_Constants.privatoAccountRecordTypeId LIMIT 1];
        String accId = a.Id;
        AQP_WizardAnagraficaController.businessPartnerInfo(accId);
    }

    @IsTest
    static void decodeFiscalCodeTest(){
        AQP_WizardAnagraficaController.decodeFiscalCode('BNGMKI98E12A004A');
    }

    @isTest
    static void getLeadsListAndUpdateLeadInfoAndGetAllAddressByBP(){
        Lead l = new AQP_TestDataFactory.LeadBuilder().withCodiceFiscale('BNGMKI98E12A004A').buildAndSave();
        Test.startTest();
        AQP_WizardAnagraficaController.getLeadsList('Test Test', 'BNGMKI98E12A004A', '');
        AQP_WizardAnagraficaController.updateLeadInfo(JSON.serialize(l));
        AQP_WizardAnagraficaController.getAllAddressByBP(null);
        Test.stopTest();
    }

    @isTest
    static void checkConguenzaCFContact() {
        Test.startTest();
        AQP_WizardAnagraficaController.checkConguenzaCFContact('Raffaele', 'Granato', 'GRNRFL97C18D789N');
        Test.stopTest();
    }
}