/**
 * Created by Do.Migliaccio on 11/09/2023.
 * Per lanciare il flow dal tasto dell'LWC
 */

public without sharing class AQP_modificaContattoOTPController {
    @AuraEnabled
    public static Contact retriveInfo(Id recordIdContact) {
        Contact c = [SELECT Email, MobilePhone, AQP_EmailVerificata__c, AQP_NumberoMobileVerificato__c FROM Contact WHERE Id = :recordIdContact];
        return c;
    }

    @AuraEnabled
    public static String executeFlow(List<String> inputsFromFE) {
        String returnValue = 'false';
        system.debug('inputs from FE: ' + inputsFromFE);
        if (inputsFromFE.size() == 3) {
            try {
                Map<String, Object> inputs = new Map<String, Object>();
                String flowName = 'AQP_sendOTP_Email_SMS';
                String sendEmailOrSMS = inputsFromFE.get(0);
                if (sendEmailOrSMS.equalsIgnoreCase('isEmail')) {
                    inputs.put('isEmailFromApex', true);
                    inputs.put('isSMSFromApex', false);
                } else if (sendEmailOrSMS.equalsIgnoreCase('isSMS')) {
                    inputs.put('isEmailFromApex', false);
                    inputs.put('isSMSFromApex', true);
                }

                String otpNumber = inputsFromFE.get(1);
                inputs.put('otpNumberFromApex', otpNumber);

                //Può assumere come valore sia Email che Numero di telefono. Nel flow poi:
                //Se SMS, verrà concatenato al "@[aqp..]" e poi aggiunto alla lista dei recupients.
                //Se email, verrà aggiunto direttamente alla lista dei recipients.
                String recipientAddress = inputsFromFE.get(2);
                inputs.put('recipientAddressFromApex', recipientAddress);

                system.debug('Inputs: ' + inputs);

                Flow.Interview myFlow = Flow.Interview.createInterview(flowName, inputs);
                myFlow.start();
                //[START MOD RM 14/03/2024]  @Author:r.mauriello@almaviva.it @Description: gestione ritorno SMS
                returnValue = String.valueOf(myFlow.getVariableValue('checkFlowExecution'));
            } catch (Exception e) {
                returnValue = 'false';
                System.debug('##Errore AQP_modificaContattoOTPController.executeFlow => ' + e);
            }
        }
        return returnValue;
    }

    @AuraEnabled
    public static String updateContact(String jsonContactToUpdate) {
        String resultValue = 'false';

        Contact c = (Contact) JSON.deserialize(jsonContactToUpdate, Contact.class);
        system.debug('OTP - Contact to update: ' + c);
        try {
            update c;
            resultValue = 'True';
        } catch (Exception e) {
            system.debug('UpdateContact - OTP stand Alone - ' + e.getMessage());
            resultValue = e.getMessage();
        }
        return resultValue;
    }
}