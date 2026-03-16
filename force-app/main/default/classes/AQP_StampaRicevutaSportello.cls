@RestResource(urlMapping='/stampaRicevutaSportello')
global without sharing class AQP_StampaRicevutaSportello {

    @HttpPost
    global static String doPost() {
        RestRequest  req = RestContext.request;
        RestResponse res = RestContext.response;

        Map<String, String> params = (Map<String,String>) JSON.deserialize(
            req.requestBody.toString(),
            Map<String,String>.class
        );
        String caseId = params.get('caseId');

        if (String.isBlank(caseId)) {
            res.statusCode = 400;
            return 'KO: caseId mancante';
        }

        try {
            Boolean success = AQP_StampaRicevutaController.stampaRicevuta(
                caseId,
                'stampaRicevutaSportelloComunale'
            );

            if (success) {
                res.statusCode = 200;
                return 'OK';
            } else {
                res.statusCode = 500;
                return 'KO: generazione fallita';
            }

        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog(
                'AQP_StampaRicevutaSportello',
                'doPost',
                'caseId=' + caseId,
                'Exception in doPost: ' + e.getMessage(),
                '',
                'AQP_Log_RT'
            );
            res.statusCode = 500;
            return 'KO: ' + e.getMessage();
        }
    }
}