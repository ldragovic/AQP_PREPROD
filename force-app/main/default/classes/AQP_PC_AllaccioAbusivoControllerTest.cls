@isTest
public with sharing class AQP_PC_AllaccioAbusivoControllerTest {
    @IsTest
    public static void createCaseDocumentTest() {
        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Verifica - Livello - Pressione';
        tassonomiaProva.Processo__c = 'Verifica - Livello - Pressione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Verifica';
        tassonomiaProva.AQP_Categoria__c = 'Livello';
        tassonomiaProva.AQP_Sottocategoria__c = 'Pressione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert tassonomiaProva;

        String allFieldJSon = '{"Description" : "TEST"}';
        String tassonomiaName = 'Verifica - Livello - Pressione';
        String fileName = 'Prova.doc';
        String fileBody = 'Provaaaaaa';
        Test.setMock(HttpCalloutMock.class, new AQP_PC_AdminOperationsMock());
        Test.startTest();
        try {
            AQP_PC_AllaccioAbusivoController.createCaseDocument(allFieldJSon, tassonomiaName, fileName, fileBody);
        } catch (Exception w) {
        }

        Test.stopTest();
    }
}