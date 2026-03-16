/**
 * Created by A.Musto on 07/07/2023.
 */

public with sharing class AQP_BloccoSbloccoQueueable implements Queueable, Database.AllowsCallouts{
    public String jsonStringCstr;
    public Type sObjectObjTypeCstr;
    public Boolean isFattureCstr;

    public AQP_BloccoSbloccoQueueable(String jsonString, Type sObjectObjType, Boolean isFatture) {
        jsonStringCstr = jsonString;
        sObjectObjTypeCstr = sObjectObjType;
        isFattureCstr = isFatture;
    }

    public void execute(QueueableContext context) {
        if(isFattureCstr){
            List<Fattura__c> fattToUpdate = (List<Fattura__c>) JSON.deserialize(jsonStringCstr,sObjectObjTypeCstr);
            update fattToUpdate;
        }else{
            AQP_BloccoSbloccoSAP.setLockUnlockOnRecordObject(jsonStringCstr, sObjectObjTypeCstr);
        }
    }
}