@RestResource(urlMapping='/upsertCAasAdmin')
global class AQP_upsertCAasAdmin {
    @HttpPost
    global static string doPost(string request) {
        AQP_GetSynch_SAP.ResponseGetSynch response = new AQP_GetSynch_SAP.ResponseGetSynch();
        try {
            System.debug(request);
            string reqSAP = request.replaceAll('\\\"', '"');
            reqSAP = reqSAP.replaceAll('0000-00-00', '');
            response = (AQP_GetSynch_SAP.ResponseGetSynch) JSON.deserialize(reqSAP, AQP_GetSynch_SAP.ResponseGetSynch.class);
            AQP_GetSynch_SAP.upsertSynchedData(response);
            return 'OK';
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'upsertCAasAdmin', JSON.serialize(response), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return e.getStackTraceString() + ' - MESSAGGE : ' + e.getMessage();
        }
    }
}