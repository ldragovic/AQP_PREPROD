global with sharing class AQP_ApexEngineMilestoneInvocable {
    global class milestoneInputs {
        @InvocableVariable(Required=true)
        public String caseId;
    }

    global class milestoneResult {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String errorMessage;
    }

    @InvocableMethod(Label='AQP_MilestoneInvocable' Description='AQP_Engine')
    public static List<milestoneResult> runEngine(List<milestoneInputs> input) {
        try {
            List<milestoneResult> assList = new List<milestoneResult>();

            milestoneInputs i = input[0];
            String procedureName = 'AQP_Gestione_MilestoneFlow';
            Map<String, Object> ipInput = new Map<String, Object>();
            Map<String, Object> ipContext = new Map<String, Object>();
            Map<String, Object> ipOutput = new Map<String, Object>();
            Map<String, Object> ipOptions = new Map<String, Object>();

            /* Populating input map for an Integration Procedure.*/
            // ipContext.put('ContextId', i.caseId);
            // ipInput.put('Input', ipContext);
            ipInput.put('recordId', i.caseId);
            /* Call the IP via runIntegrationService, and save the output to ipOutput */
            ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);

            milestoneResult ass = new milestoneResult();
            ass.success = true;
            assList.add(ass);
            return assList;
        } catch (Exception e) {
            system.debug('Eccezione: ' + e.getMessage());

            return null;
        }
    }
}