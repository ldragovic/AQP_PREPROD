/**
 * Created by Do.Migliaccio on 06/09/2023.
 * Classe per invocare metodo da flow, dati:
 * recordID;
 * Restituisce il value (come Stringa), non l'api, del campo picklist AQP_Calibro dell'oggetto vlocityInventoryItem
 */

public with sharing class AQP_FetchPicklistValue {

    @InvocableMethod(Label='fetchPicklistValue')
    public static List<String> fetchPicklistValue(List<String> recordId){
        List<String> result = new List<String>();
        try{
            vlocity_cmt__InventoryItem__c inv = [SELECT toLabel(AQP_Calibro__c) FROM vlocity_cmt__InventoryItem__c where Id =: recordId LIMIT 1];
            if(inv!=null && inv.AQP_Calibro__c != null){
                String picklistValueLabel = (String) inv.AQP_Calibro__c;
                result.add(picklistValueLabel);
            }
        }catch (Exception e){
            System.debug('AQP_FetchPicklistValue - Error: '+e.getMessage()+ ' at line: '+e.getLineNumber());
        }
        return result;
    }
}