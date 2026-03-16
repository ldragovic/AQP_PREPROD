@isTest
private with sharing class AQP_ConnectorIFMTest {
    @isTest
    static void getObjectByTelephoneTest() {
        Test.startTest();
        AQP_ConnectorIFM.WrapperObjectIFM wrpEmpty = AQP_ConnectorIFM.getObjectByTelephone('3333607328');
        Test.setFixedSearchResults(new List<Id>{ new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withPhone('3333607328').buildAndSave().Id });
        AQP_ConnectorIFM.WrapperObjectIFM wrp = AQP_ConnectorIFM.getObjectByTelephone('3333607328');
        Test.stopTest();
    }
}