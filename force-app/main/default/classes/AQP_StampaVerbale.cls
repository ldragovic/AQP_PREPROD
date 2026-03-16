global class AQP_StampaVerbale {
    global class inputWr {
        @InvocableVariable(Required=true)
        public String caseId;
        @InvocableVariable(Required=true)
        public String verbaleName;
        @InvocableVariable(Required=true)
        public String docTemplateName;
    }
    global class AssignmentResult {
        @InvocableVariable
        public Boolean success;
        @InvocableVariable
        public String resultString;
    }

    @InvocableMethod(label='stampaVerbaleApex')
    public static List<AssignmentResult> stampaVerbale(List<inputWr> inputList){
        List<AssignmentResult> resultList = new List<AssignmentResult>();
        AssignmentResult result = new AssignmentResult();
        System.debug('stampaVerbale START');
        List<Case> caseList = [select CaseNumber from case where Id = :inputList[0].caseId];
        System.debug('caseList: ' + caseList);
        if (caseList.isEmpty()) {
            result.success=false;
            result.resultString='KO';
            resultList.add(result);
            return resultList;
        }
        Case c = caseList[0];
        String titoloFile = inputList[0].verbaleName+' - ' + c.CaseNumber;
        List<vlocity_cmt__DocumentTemplate__c>  tempList = [select Id from vlocity_cmt__DocumentTemplate__c where Name =:inputList[0].docTemplateName LIMIT 1] ;
        System.debug('tempList: ' + tempList);
        if (tempList.isEmpty()) {
            result.success=false;
            result.resultString='KO';
            resultList.add(result);
            return resultList;
        }
        vlocity_cmt__DocumentTemplate__c  template = tempList[0];
        Map<String, Object> response = (Map<String, Object>)vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration',
        new Map<String, Object>{
                'keepIntermediate' => false,
                'objectId' => c.Id,
                'returnAsPdf' => false,
                'templateId' => template.Id,
                'title' => titoloFile,
                'outputFileFormat' => 'docx',
                'contextId' => c.Id
        }, new Map<String, Object>());
        System.debug('response: ' + response);
        if ((Boolean)response.get('isSuccessfulTransaction')==false) {
            result.success=false;
            result.resultString='KO';
            resultList.add(result);
            return resultList;
        }
        result.success=true;
        result.resultString='OK';
        resultList.add(result);
        return resultList;
    }
}