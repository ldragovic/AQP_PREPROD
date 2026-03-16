/**
 * Created by Do.Migliaccio on 04/10/2024.
 */
@IsTest
public with sharing class AQP_OscuramentoDatiClassTest {
    @TestSetup
    public static void  makedata(){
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
                .buildAndSave();

        Fattura__c f01 = new AQP_TestDataFactory.FatturaBuilder(c01.Id)
                .withNumeroFattura('00001')
                .buildAndSave();
    }

    @IsTest
    public static void test_oscuramentoDatiInAzione(){
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_OscuramentoDatiClass.oscuramentoDatiInAzione(c.Id);
        Test.stopTest();
    }
}