/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe invocable per richiamare la sync sap on demand all'interno dei wizard
 *    *Data: 07/05/2024
 *    *TestClass
 *
 *
 *************/
global with sharing class AQP_InvocableSyncSap {
    @InvocableMethod(Label='AQP_Sync_SAP_ON_DEMAND' Description='Metodo per richiamare la sync sap ca impianto on demand' callout=true)
    global static List<syncOutput> invokeSync(List<syncInput> inputList) {
        AQP_GetSynch_SAP.ResponseGetSynch syncResp = (AQP_GetSynch_SAP.ResponseGetSynch) AQP_GetSynch_SAP.sync_createRequestGetSynchACS(inputList[0].CA, inputList[0].IMPIANTO);
        syncOutput respOut = new syncOutput();
        respOut.success = syncResp.ESITO;
        respOut.errorMessage = syncResp.ESITO_MESSAGE;
        List<syncOutput> respList = new List<syncOutput>();
        respList.add(respOut);
        return respList;
    }

    global class syncInput {
        @InvocableVariable
        public String CA;
        @InvocableVariable
        public String IMPIANTO;
    }

    global class syncOutput {
        @InvocableVariable
        public String success;

        @InvocableVariable
        public String errorMessage;
    }
}