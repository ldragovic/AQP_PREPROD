@isTest
private with sharing class AQP_EscalationPareriBatch_Test {
    @isTest
    static void runSchedule() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('AutorizzazioneScaricoI07')
            .withSommarioRichiesta('Rinnovo')
            .withSottoclasse('Autorizzazione allo scarico')
            .withTipoRichiesta('Servizi')
            .withName('Servizi - Autorizzazione allo scarico - Rinnovo')
            .buildAndSave();
        Case caseAut = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID, tassonomia.Id)
            .withMacroCategoria('Servizi')
            .withCategoria('Autorizzazione allo scarico')
            .withSottoCategoria('Rinnovo')
            .withDataScadenzaAET(Date.today().addDays(-1))
            .withDataScadenzaCIS(Date.today().addDays(-1))
            .buildAndSave();
        AQP_Parere_AET__c parereAET = new AQP_Parere_AET__c();
        parereAET.AQP_Case__c = caseAut.Id;
        parereAET.AQP_Stato__c = AQP_Constants.PARERE_STATO_IN_ATTESA;
        insert parereAET;
        AQP_Parere_CIS__c parereCIS = new AQP_Parere_CIS__c();
        parereCIS.AQP_Case__c = caseAut.Id;
        parereCIS.AQP_Stato__c = AQP_Constants.PARERE_STATO_IN_ATTESA;
        insert parereCIS;
        Test.startTest();
        System.schedule('AQP_EscalationPareriBatch_Sched', '0 0 23 * * ?', new AQP_EscalationPareriBatch_Sched());
        Test.stopTest();
    }
}