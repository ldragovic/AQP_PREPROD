/**
 * Created by Do.Migliaccio on 01/10/2024.
 */
@IsTest
public with sharing class AQP_warningMorositaClassTest {
    @IsTest
    public static void getInfoMorositaTest(){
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
                .withStep(2)
                .withIsAllowAssignCase(false)
                .buildAndSave();

        Test.startTest();
        AQP_warningMorositaClass.getInfoMorosita(caseLetturazione.id);
        Test.stopTest();
    }
}