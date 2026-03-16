/**
 * Created by Do.Migliaccio on 02/10/2024.
 */
@IsTest
public with sharing class AQP_SendSMSBatchTest {
    @TestSetup
    public static void makeData(){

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
                .buildAndSave();

        AQP_Comunicazioni__c com = new AQP_TestDataFactory.ComunicazioniBuilder()
                .withCase(c01.Id)
                .withStato('Da Inviare')
                .buildAndSave();
        com.RecordTypeId = AQP_Constants.COMUNICAZIONE_SMS_RECORDTYPEID;
        com.AQP_Oggetto_PEC__c = 'oggettoPEC';
        com.AQP_Body__c = 'bodyPEC';
        com.AQP_EmailTo__c = 'adummy';
        update com;
    }

    @IsTest
    public static void testBehaviour(){
        Test.startTest();
        Id idBatch = Database.executeBatch(new AQP_SendSMSBatch(), 200);
        Test.stopTest();
    }
}