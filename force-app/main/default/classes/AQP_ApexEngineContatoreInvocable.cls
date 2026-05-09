/**
 * Created by F.Irrissuto on 24/07/2023.
 */

global with sharing class AQP_ApexEngineContatoreInvocable {
    global class contWrInputs {
        @InvocableVariable(Required=true)
        public Integer index;
        @InvocableVariable(Required=true)
        public String faseSuccessiva;
        @InvocableVariable(Required=true)
        public String operazioneSuccessiva;
        @InvocableVariable(Required=true)
        public Id caseId;
    }

    global class contWrOutputs {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String errorMessage;
    }


    @InvocableMethod(Label='AQP_GestioneContatoreInvocable' Description='AQP_GestioneContatoreEngine')
    public static List<contWrOutputs> runEngine(List<contWrInputs> input) {
        List<contWrOutputs> outputList = new List<contWrOutputs>();
        contWrOutputs outputWr = new contWrOutputs();
        List<String> faseSuccList = input[0].faseSuccessiva.split('#');
        List<String> operaSuccList = input[0].operazioneSuccessiva.split('#');

        //chiamata IP con fase successiva faseSuccList[input[0].index] e operazione successiva operaSuccList[input[0].index]

        String procedureName = 'AQP_Motore_Posiziona';
        String procedureNameMotoreAuto = 'AQPMotoreRecessoN_Automatico';
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ipInputAuto = new Map<String, Object>();
        Map<String, Object> ipOutput = new Map<String, Object>();
        Map<String, Object> ipOutputAuto = new Map<String, Object>();
        Map<String, Object> ipOptions = new Map<String, Object>();

        /* Populating input map for an Integration Procedure. Follow whatever structure your VIP expects */

        ipInput.put('caseId', input[0].caseId);
        ipInputAuto.put('caseId', input[0].caseId);
        ipInput.put('FaseSucc', faseSuccList[input[0].index]);
        ipInput.put('OperazioneSucc', operaSuccList[input[0].index]);
        
        /* Call the IP via runIntegrationService, and save the output to ipOutput */
        ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);
        ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureNameMotoreAuto, ipInputAuto, ipOptions);
        outputWr.success = (Boolean) ipOutput.get('success');
        outputWr.errorMessage =(String) ipOutput.get('error');

        outputList.add(outputWr);
        return outputList;

    }
}