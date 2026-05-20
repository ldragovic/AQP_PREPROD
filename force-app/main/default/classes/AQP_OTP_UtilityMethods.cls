public without sharing class AQP_OTP_UtilityMethods {
    @AuraEnabled
    public static String executeSendOTP(List<String> inputsFromFE) {
        String returnValue = 'false';
        system.debug('inputs from FE: ' + inputsFromFE);
        if (inputsFromFE.size() == 2) {
            try {
                
                String recipientAddress = inputsFromFE.get(1); // email o numero di telefono
                GuestInfoWrapper guestWRP = canSendOTP(recipientAddress);
                if (!guestWRP.canSend) {
                    throw new AuraHandledException('Hai superato il numero massimo di richieste OTP (3 per ora). Riprova più tardi.');
                }
                
                String otpNumber = generaOTP();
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
                
                //String otpNumber = inputsFromFE.get(1);
                
                inputs.put('otpNumberFromApex', otpNumber);
                
                //Può assumere come valore sia Email che Numero di telefono. Nel flow poi:
                //Se SMS, verrà concatenato al "@[aqp..]" e poi aggiunto alla lista dei recupients.
                //Se email, verrà aggiunto direttamente alla lista dei recipients.
                
                //String recipientAddress = inputsFromFE.get(2);
                inputs.put('recipientAddressFromApex', recipientAddress);
                
                system.debug('Inputs: ' + inputs);
                
                storeOTPInfo(recipientAddress, otpNumber, guestWRP);
                Boolean isSMS = sendEmailOrSMS.equalsIgnoreCase('isSMS');
                callSendEmail(otpNumber, recipientAddress, isSMS);
                
                returnValue = 'true'; //test
                /*
                if (guestWRP.updateGuestInfo) { //evito uncommitted work pending per via della callout di invio SMS
                    update guestWRP.infoToUpdate;
                }
                 */
            } catch (AuraHandledException aex) {
                throw aex;
            } catch (Exception e) {
                returnValue = 'false';
                System.debug('##Errore RegistrationWizardController.executeSendOTP => ' + e);
                throw new AuraHandledException('Errore durante l\'invio OTP: ' + e.getMessage());
            }
        }
        return returnValue;
    }
    
    @Future(Callout=true)
    static void callSendEmail(string otpNumber, string recipientAddress, Boolean isSMS) {
        if (Test.isRunningTest()) return;
        if(isSMS){
            string body = 'Il tuo codice di verifica AQP è: '+otpNumber;
            //AQP_PC_ProcessiController.sendSMS(body, recipientAddress, null);
            Map<String, Object> flowInputs = new Map<String, Object>();
            flowInputs.put('numeroDestinatarioInput', recipientAddress);
            flowInputs.put('testoDaInviareInput', body);
            Flow.Interview smsFlow = Flow.Interview.createInterview('AQP_Subflow_InvioSMS', flowInputs);
            smsFlow.start();
        }else{
            Map<String, Object> parMap = new Map<String, Object>();
            parMap.put('isAlert', true);
            parMap.put('nameAlert', 'AQP_OTP_Alert');
            parMap.put('objAlert', recipientAddress);
            AQP_PC_AdminOperationsClient.call('send_email', parMap);
        }
    }
    
    @AuraEnabled
    public static String storeOTPInfo(String riferimento, String otp, GuestInfoWrapper guestInfo) {
        try {
            System.debug('storeOTPInfo guestInfo: ' + guestInfo);
            if (guestInfo.updateGuestInfo) {
                
                //AQP_OTP_GuestUserInfo__c info = guestInfoList[0];
                AQP_OTP_GuestUserInfo__c info = guestInfo.infoToUpdate;
                
                // Aggiorno OTP e data di generazione
                info.AQP_OTP__c = otp;
                info.AQP_OTP_GenerationTime__c = System.now();
                if(isValidEmail(riferimento)){
                    info.AQP_Email__c = riferimento;
                }
                // Incremento tentativi
                info.AQP_Attempt_Count__c = (info.AQP_Attempt_Count__c == null ? 1 : info.AQP_Attempt_Count__c + 1);
                
                // Se il campo non è mai stato valorizzato, lo imposto adesso
                if (info.AQP_Attempt_Start__c == null) {
                    info.AQP_Attempt_Start__c = System.now();
                }
                
                update info;
                return 'updated';
            } else {
                // Creo nuovo record
                AQP_OTP_GuestUserInfo__c newInfo = new AQP_OTP_GuestUserInfo__c();
                newInfo.Name = riferimento;
                newInfo.AQP_OTP__c = otp;
                newInfo.AQP_OTP_GenerationTime__c = System.now();
                newInfo.AQP_Attempt_Count__c = 1;
                newInfo.AQP_Attempt_Start__c = System.now();
                
                //20251031 LDRAGO START
                if(isValidEmail(riferimento)){
                    newInfo.AQP_Email__c = riferimento;
                }
                //20251031 LDRAGO END
                
                insert newInfo;
                
                return 'created';
            }
            
        } catch (Exception ex) {
            System.debug('Errore in storeOTPInfo: ' + ex.getMessage());
            throw new AuraHandledException('Errore durante il salvataggio OTP: ' + ex.getMessage());
        }
    }
    
    //20251031 LDRAGO START
    public static Boolean isValidEmail(String email) {
        if (String.isBlank(email)) return false;
        String emailRegex = '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$';
        return Pattern.matches(emailRegex, email);
    }
    //20251031 LDRAGO END
    
    private static GuestInfoWrapper canSendOTP(String riferimento) {
        GuestInfoWrapper guestWRP = new GuestInfoWrapper();
        guestWRP.updateGuestInfo = false;
        guestWRP.canSend = true;
        List<AQP_OTP_GuestUserInfo__c> guestInfoList = [
            SELECT Id, Name, AQP_OTP__c, AQP_OTP_GenerationTime__c, AQP_Attempt_Count__c, AQP_Attempt_Start__c
            FROM AQP_OTP_GuestUserInfo__c
            WHERE Name = :riferimento
            LIMIT 1
        ];
        
        if (!guestInfoList.isEmpty()) {
            AQP_OTP_GuestUserInfo__c info = guestInfoList[0];
            
            if (info.AQP_Attempt_Start__c != null && Datetime.now().getTime() - info.AQP_Attempt_Start__c.getTime() <= 60 * 60 * 1000) {
                if (info.AQP_Attempt_Count__c != null && info.AQP_Attempt_Count__c >= 3) {
                    //return false; // limite superato
                    guestWRP.canSend = false;
                }
            } else {
                // Reset se scaduta l'ora
                info.AQP_Attempt_Count__c = 0;
                info.AQP_Attempt_Start__c = Datetime.now();
                //update info;
                System.debug('else guestWRP populate: ' + guestWRP.updateGuestInfo);
            }
            guestWRP.infoToUpdate = info;
            guestWRP.updateGuestInfo = true;
        }
        //return true; // nessun record - finestra scaduta - tentativi < 3
        return guestWRP;
    }
    
    @AuraEnabled
    public static Boolean verifyOTP(String riferimento, String otpInserito, Boolean updateMobile) {
        try {
            if(updateMobile==null){
                updateMobile = false;
            }
            List<AQP_OTP_GuestUserInfo__c> guestInfoList = [
                SELECT AQP_OTP__c, AQP_OTP_GenerationTime__c,
                    AQP_Attempt_Start__c, AQP_Attempt_Count__c
                FROM AQP_OTP_GuestUserInfo__c
                WHERE Name = :riferimento
                LIMIT 1
            ];
            
            if (!guestInfoList.isEmpty()) {
                AQP_OTP_GuestUserInfo__c info = guestInfoList[0];
                
                if (info.AQP_OTP__c == otpInserito) {
                    Long minutiPassati = (System.now().getTime() - info.AQP_OTP_GenerationTime__c.getTime()) / (1000 * 60);
                    if (minutiPassati <= 30) {
                        if(updateMobile){
                            User u = [Select id,ContactId from User where Id = :UserInfo.getUserId() limit 1];
                            Contact c = [Select id from Contact where id=:u.ContactId limit 1];
                            c.Phone = riferimento;
                            update c;
                        }
                        return true; // OTP valido
                    }
                }
            }
            
            return false; // OTP errato o scaduto
        } catch (Exception ex) {
            System.debug('Errore in verifyOTP: ' + ex.getMessage());
            return false;
        }
    }
    
    public static String generaOTP() {
        String otpNumber = '';
        for (Integer i = 0; i < 5; i++) {
            Integer digit = Math.mod(Math.abs(Crypto.getRandomInteger()), 10); // da 0 a 9
            otpNumber += String.valueOf(digit);
        }
        return otpNumber;
    }
    
    public class GuestInfoWrapper {
        public AQP_OTP_GuestUserInfo__c infoToUpdate;
        public Boolean updateGuestInfo;
        public Boolean canSend;
    }
    
    
}