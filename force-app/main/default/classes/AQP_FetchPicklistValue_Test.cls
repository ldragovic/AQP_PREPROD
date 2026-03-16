/**
 * Created by Do.Migliaccio on 18/09/2024.
 */

@IsTest
public with sharing class AQP_FetchPicklistValue_Test {

    @IsTest
    public static void test_fetchPicklistValue(){
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
                AQP_Calibro__c = 'MC. 3'
        );
        insert testItem;

        List<String> recordId = new List<String>();
        recordId.add(testItem.Id);

        Test.startTest();
        AQP_FetchPicklistValue.fetchPicklistValue(recordId);
        Test.stopTest();

    }


}