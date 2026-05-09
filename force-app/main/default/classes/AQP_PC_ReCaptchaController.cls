/**
 * Created by fabriziocitro on 07/07/25.
 */

public without sharing class AQP_PC_ReCaptchaController {
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> verifyRecaptcha(String token) {
        String secretKey = '6Le7NfwrAAAAAPVNGzMnE6a9ZEwpkdFNG4SDx4gJ';
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://www.google.com/recaptcha/api/siteverify');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody('secret=' + secretKey + '&response=' + token);
        //req.setBody('secret=' + secretKey + '&response=' + 'fakeTokenPerTestareIlKOdelRecaptcha');
        
        HttpResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            return (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        } else {
            throw new AuraHandledException('Errore nella richiesta di verifica reCAPTCHA');
        }
    }
    
    @AuraEnabled
    public static Map<String, Object> loginUser(String username, String password, String startUrl) {
        Map<String, Object> result = new Map<String, Object>();
        try {
            if (String.isBlank(startUrl) || !startUrl.startsWith('/')) {
                startUrl = '/';
            }
            // Effettua il login
            String aqpUsername = username + '.pcaqp';
            List<User> users = [Select id,username,email from User where username = :aqpUsername limit 1];
            if(users.size()>0){
                if(users[0].email!=username){
                    result.put('success', false);
                    result.put('error', 'Conferma la modifica mediante il link ricevuto sulla nuova email e procedi al login.');
                    return result;
                }
            }
            PageReference loginResult = Site.login(aqpUsername, password, startUrl);
            if (loginResult != null) {
                result.put('success', true);
                result.put('redirectUrl', loginResult.getUrl());
            } else {
                result.put('success', false);
                result.put('error', 'Assicurarsi che i dati inseriti siano corretti');
            }
        } catch (Exception ex) {
            System.debug('Eccezione nel tentativo di login: ' + ex.getMessage() + ' at line : ' + ex.getLineNumber());
            result.put('success', false);
            result.put('error', ex.getMessage());
        }
        System.debug('restul login: ' + result);
        return result;
    }
}