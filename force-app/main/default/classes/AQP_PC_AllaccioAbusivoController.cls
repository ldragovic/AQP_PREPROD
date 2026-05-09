public without sharing class AQP_PC_AllaccioAbusivoController {

    @AuraEnabled
    public static Case createCaseDocument(String allFieldJson, String tassonomiaName, String fileName, String fileBody) {

        String methodName = 'insert_case_doc';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('allFieldJson', allFieldJson);
        parMap.put('tassonomiaName', tassonomiaName);
        parMap.put('fileName', fileName);
        parMap.put('fileBody', fileBody);
        inputPay.params = parMap;
        
        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
        Map<String, Object> dataMap = (Map<String, Object>) returnMap.get('data');
        Boolean result = (Boolean) dataMap.get('operationSuccess');
        String createdCaseId = (String) dataMap.get('caseId');

        if (result) {
            Case createdCaseWithInfo = [SELECT id, LastModifiedDate, Casenumber FROM Case WHERE Id = :createdCaseId];
            return createdCaseWithInfo;
        } else {
            return null;
        }
    }
}