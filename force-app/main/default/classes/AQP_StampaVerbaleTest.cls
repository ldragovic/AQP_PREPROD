@isTest
private with sharing class AQP_StampaVerbaleTest {
    @isTest
    static void stampaVerbaleTest() {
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
        new AQP_TestDataFactory.VlocityDocumentTemplate(AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA).buildAndSave();
        AQP_StampaVerbale.inputWr wrpOk = new AQP_StampaVerbale.inputWr();
        wrpOk.caseId = caseLetturazione.Id;
        wrpOk.verbaleName = 'VerbaleTest';
        wrpOk.docTemplateName = AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA;
        AQP_StampaVerbale.inputWr wrpNoTemplate = new AQP_StampaVerbale.inputWr();
        wrpNoTemplate.caseId = caseLetturazione.Id;
        wrpNoTemplate.verbaleName = 'VerbaleTest';
        wrpNoTemplate.docTemplateName = null;
        AQP_StampaVerbale.inputWr wrpNoCase = new AQP_StampaVerbale.inputWr();
        wrpNoCase.caseId = null;
        wrpNoCase.verbaleName = 'VerbaleTest';
        wrpNoCase.docTemplateName = null;
        Test.startTest();
        AQP_StampaVerbale.stampaVerbale(new List<AQP_StampaVerbale.inputWr>{ wrpOk });
        AQP_StampaVerbale.stampaVerbale(new List<AQP_StampaVerbale.inputWr>{ wrpNoTemplate });
        AQP_StampaVerbale.stampaVerbale(new List<AQP_StampaVerbale.inputWr>{ wrpNoCase });
        Test.stopTest();
    }
}