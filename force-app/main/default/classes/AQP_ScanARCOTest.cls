@isTest
private class AQP_ScanARCOTest {
    @TestSetup
    static void makeData(){
        User testUser = new AQP_TestDataFactory.UserBuilder()
                .buildAndSave();
                
        Group backOfficeGroup = new Group(Name = 'Compartimento_BackOffice', DeveloperName = 'Compartimento_BackOffice');
        insert backOfficeGroup;

        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withStep(1)
                .withIsAllowAssignCase(false)
                .withOwner(testUser.Id)
                .buildAndSave();

        Case c02 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withStep(1)
                .build();
        c02.Origin = 'Email';
        insert c02;
    }

    @isTest
    static void testPostMethodSuccess() {
        // Create a test user with a specific email address
        Case c = [SELECT Id,CaseNumber FROM Case LIMIT 1];


        RestRequest request = new RestRequest();
        request.requestURI = '/services/apexrest/scanARCO';
        request.httpMethod = 'POST';
        
        AQP_ScanARCO.ScanARCORequest requestBody = new AQP_ScanARCO.ScanARCORequest();
        requestBody.Ticket_ID = c.CaseNumber+';Operazione';
        String requestBodyJson = JSON.serialize(requestBody);
        request.requestBody = Blob.valueOf(requestBodyJson);
        RestContext.request = request;

        Test.startTest();
        AQP_ScanARCO.ScanARCOResponse response = AQP_ScanARCO.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodSuccess_noOwner() {
        // Create a test user with a specific email address
        Case c = [SELECT Id,CaseNumber, Origin FROM Case WHERE Origin = 'Email' LIMIT 1];

        RestRequest request = new RestRequest();
        request.requestURI = '/services/apexrest/scanARCO';
        request.httpMethod = 'POST';

        AQP_ScanARCO.ScanARCORequest requestBody = new AQP_ScanARCO.ScanARCORequest();
        requestBody.Ticket_ID = c.CaseNumber+';Operazione';
        String requestBodyJson = JSON.serialize(requestBody);
        request.requestBody = Blob.valueOf(requestBodyJson);
        RestContext.request = request;

        Test.startTest();
        AQP_ScanARCO.ScanARCOResponse response = AQP_ScanARCO.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethod_op() {
        //caso in cui l' operazione è uguale a S
        Case c = [SELECT Id,CaseNumber FROM Case LIMIT 1];

        RestRequest request = new RestRequest();
        request.requestURI = '/services/apexrest/scanARCO';
        request.httpMethod = 'POST';

        AQP_ScanARCO.ScanARCORequest requestBody = new AQP_ScanARCO.ScanARCORequest();
        requestBody.Ticket_ID = c.CaseNumber+';s';
        String requestBodyJson = JSON.serialize(requestBody);
        request.requestBody = Blob.valueOf(requestBodyJson);
        RestContext.request = request;

        Test.startTest();
        AQP_ScanARCO.ScanARCOResponse response = AQP_ScanARCO.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethod_op_s() {
        //caso in cui l' operazione è uguale a S
        Case c = [SELECT Id,CaseNumber, Origin FROM Case WHERE Origin = 'Email' LIMIT 1];

        RestRequest request = new RestRequest();
        request.requestURI = '/services/apexrest/scanARCO';
        request.httpMethod = 'POST';

        AQP_ScanARCO.ScanARCORequest requestBody = new AQP_ScanARCO.ScanARCORequest();
        requestBody.Ticket_ID = c.CaseNumber+';s';
        String requestBodyJson = JSON.serialize(requestBody);
        request.requestBody = Blob.valueOf(requestBodyJson);
        RestContext.request = request;

        Test.startTest();
        AQP_ScanARCO.ScanARCOResponse response = AQP_ScanARCO.post();
        Test.stopTest();
    }
    

    @isTest
    static void testPostMethod_admin() {
        //caso in cui l' operazione è uguale a S
        Case c = [SELECT Id,CaseNumber, Origin FROM Case WHERE Origin = 'Email' LIMIT 1];
        c.Ownerid = [SELECT Id FROM group WHERE DeveloperName = 'Compartimento_BackOffice' LIMIT 1].Id;
        update c;

        RestRequest request = new RestRequest();
        request.requestURI = '/services/apexrest/scanARCO';
        request.httpMethod = 'POST';

        AQP_ScanARCO.ScanARCORequest requestBody = new AQP_ScanARCO.ScanARCORequest();
        requestBody.Ticket_ID = c.CaseNumber+';s';
        String requestBodyJson = JSON.serialize(requestBody);
        request.requestBody = Blob.valueOf(requestBodyJson);
        RestContext.request = request;

        Test.startTest();
        AQP_ScanARCO.ScanARCOResponse response = AQP_ScanARCO.post();
        Test.stopTest();
    }
}