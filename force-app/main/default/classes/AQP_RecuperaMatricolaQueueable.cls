public class AQP_RecuperaMatricolaQueueable implements Queueable, Database.AllowsCallouts {

    public class eleWrapper {
        public Date einbdat;
        public String matricolaSERNR;
    }
    private Id caseId;
    public AQP_RecuperaMatricolaQueueable(Id caseId) {
        this.caseId = caseId;
    }

    public void execute(QueueableContext context) {
        try {
            List<Case> caseList = [SELECT Id,AQP_Contract__r.AQP_Numero_Contratto__c,AQP_Processo__c,AQP_Data_richiesta__c,AQP_Matricola_Precedente__c FROM Case WHERE Id=:caseId];
            if(!caseList.isEmpty()) {
                AQP_SAPUtility.retWrapper retWr = new AQP_SAPUtility.retWrapper();
                retWr = AQP_SAPIntegrazioneLettere.getNumeratoriStart(caseId, caseList[0].AQP_Contract__r.AQP_Numero_Contratto__c, null);
                System.debug('retWr: ' + JSON.serializePretty(retWr));
                if (String.isNotEmpty(retWr.esito) && retWr.esito.endsWithIgnoreCase('OK')) {
                    String SERNRValue; //matricola da scrivere sul verbale
                    Datetime dataRicClienteCase = caseList[0].AQP_Data_richiesta__c;
                    List<Map<String, Object>> bodyList = retWr.body;
                    if (caseList[0].AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_MONTATO) {
                        for (Map<String, Object> item : bodyList) {
                            String einbdatStr = (String) item.get('EINBDAT');
                            String bis_NumStr = (String) item.get('BIS_NUM');
                            if (String.isNotBlank(einbdatStr) && einbdatStr != '00000000' && String.isNotBlank(bis_NumStr) && bis_NumStr != '00000000') {
                                Date dataInstallazione = Date.valueOf(einbdatStr);
                                Date dataRimozione = Date.valueOf(bis_NumStr);
                                if (dataRicClienteCase != null && dataRicClienteCase > dataInstallazione && dataRicClienteCase < dataRimozione) {
                                    SERNRValue = (String) item.get('SERNR');
                                    break;
                                }
                            }
                        }
                    } else if (caseList[0].AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_SOSTITUITO) {
                        List<eleWrapper> eleWrList = new List<eleWrapper>();
                        for (Map<String, Object> it : bodyList) {
                            String einbdatStr = (String) it.get('EINBDAT');
                            if (String.isNotBlank(einbdatStr) && einbdatStr != '00000000') {
                                eleWrapper e = new eleWrapper();
                                e.einbdat = Date.valueOf(einbdatStr);
                                e.matricolaSERNR = (String) it.get('SERNR');
                                eleWrList.add(e);
                            }
                        }
                        if (!eleWrList.isEmpty()) {
                            for (Integer i = 0; i < eleWrList.size(); i++) {
                                for (Integer j = i + 1; j < eleWrList.size(); j++) {
                                    if (eleWrList[i].einbdat < eleWrList[j].einbdat) {
                                        eleWrapper temp = eleWrList[i];
                                        eleWrList[i] = eleWrList[j];
                                        eleWrList[j] = temp;
                                    }
                                }
                            }
                            if (eleWrList.size() >= 2) {
                                SERNRValue = eleWrList[1].matricolaSERNR;
                            }
                        }
                    }
                    if(String.isNotEmpty(SERNRValue) && SERNRValue != caseList[0].AQP_Matricola_Precedente__c){
                            caseList[0].AQP_Matricola_Precedente__c=SERNRValue;
                            update caseList[0];
                        }
                    }
                }
        } catch (Exception e) {
            System.debug('Errore AQP_RecuperaMatricolaQueueable alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_RecuperaMatricolaQueueable', 'numeratoriRequest', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }
    }
}