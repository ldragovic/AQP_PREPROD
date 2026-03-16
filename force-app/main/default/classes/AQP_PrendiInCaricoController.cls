public class AQP_PrendiInCaricoController {
    @AuraEnabled
    public static AQP_SAPUtility.retWrapper prendiInCarico(Id recordId) {
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        Map<String, Object> resBody = new Map<String, Object>();
        try {
            /* START MOD 11/10/2023 Author:a.musto@almaviva.it */
            //List<Case> caseList = [Select Id, Status from Case where Id =  :recordId];
            List<Case> caseList = [SELECT Id, Status, isAllowAssignCase__c, AQP_Processo__c, AQP_Step__c FROM Case WHERE Id = :recordId];
            /* END MOD 11/10/2023 Author:a.musto@almaviva.it */
            if (caseList.isEmpty()) {
                result.esito = 'KOF';
                result.messaggio = 'Caso non trovato';
                resBody.put('toastTitle', 'Errore');
                resBody.put('toastType', 'error');
                resBody.put('toastMessage', 'Caso non trovato');
                result.body.add(resBody);
                return result;
            }
            Case c = caseList[0];

            /* START MOD 11/10/2023 Author:a.musto@almaviva.it */
            if (!c.isAllowAssignCase__c && c.AQP_Processo__c.equalsIgnoreCase('VerificaIncassi') && c.AQP_Step__c == 2) {
                result.esito = 'KOF';
                resBody.put('toastTitle', 'Errore');
                resBody.put('toastType', 'error');
                /* START MOD 18/12/2023 Author:a.musto@almaviva.it CR => BG-000644*/

                /*result.messaggio = 'Non è possibile prendere in carico il Caso perché non sono passati 15 giorni dalla data di pagamento';
                 resBody.put('toastMessage', 'Non è possibile prendere in carico il Caso perché non sono passati 15 giorni dalla data di pagamento');*/

                if (c.Status == AQP_Constants.CASE_STATO_CHIUSO) {
                    result.messaggio = 'Non è possibile prendere in carico il Caso perché chiuso a valle della verifica incassi eseguita nei 15 giorni di attesa.';
                    resBody.put('toastMessage', 'Non è possibile prendere in carico il Caso perché chiuso a valle della verifica incassi eseguita nei 15 giorni di attesa.');
                } else {
                    result.messaggio = 'Non è possibile prendere in carico il Caso perché non sono passati 15 giorni dalla data di pagamento';
                    resBody.put('toastMessage', 'Non è possibile prendere in carico il Caso perché non sono passati 15 giorni dalla data di pagamento');
                }
                /* END MOD 18/12/2023 Author:a.musto@almaviva.it CR => BG-000644*/
                result.body.add(resBody);
                return result;
            }
            /* END MOD 11/10/2023 Author:a.musto@almaviva.it */

            //[START MOD RM 24/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001342
            c.AQP_TechSkip__c = true;
            c.Status = AQP_Constants.CASE_STATO_PRESO_IN_CARICO;

            update c;

            result.esito = 'OK';
            resBody.put('toastTitle', 'Successo');
            resBody.put('toastType', 'success');
            resBody.put('toastMessage', 'Caso Preso in Carico');
            result.body.add(resBody);
            return result;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_PrendiInCaricoController', 'prendiInCarico', recordId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            result.esito = 'KOF';
            result.messaggio = e.getMessage();
            resBody.put('toastTitle', 'Errore');
            resBody.put('toastType', 'error');
            resBody.put('toastMessage', 'Errrore nella presa in carico del Caso');
            result.body.add(resBody);
            return result;
        }
    }
}