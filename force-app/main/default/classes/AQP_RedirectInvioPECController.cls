/**
 * Created by Do.Migliaccio on 27/07/2023.
 *
 * Controller apex dell'LWC aQP_RedirectInvioPEC
 * Praticamente costruisce il link del sito esterno per inviare le pec.
 * Dal custom metadata si prende l'url base e la stringa da manipolare che ha il ruolo di token.
 * il token segue questo formato:
 * ticket=Ticket ID#nomeutente=LoginRemedy#password=*****
 * Ticket ID deve essere sostituito dal -> caseNumber senza '0' iniziali
 * LoginRemedy deve essere sostituito -> con le info dell'utente corrente seguendo il formato 'NOME+spazio+COGNOME'
 *                                      (Cit. giulia adaxi : Dall'analisi dei log il sistema l'utente della sessione corrente lo riporta come NOME+spazio+COGNOME.)
 * ultimo,*****, va sostituito da -> password unica che dovrà comunicarci AQP
 *
 * il tutto va codificato in base64 e concatenato al link base. Il link completo quindi verrà fornito all'LWC al momento della connectedCallback
 * Esempio:
 * http://iwas-test.aqp.it/mail2acsweb/sendmail.xhtml?token=dGlja2V0PTI3NTY4MDkjbm9tZXV0ZW50ZT1NT05HRUxMSSBOSUNPTEVUVEEjcGFzc3dvcmQ9YWRtaW4=
 * Decoded - Base64 : ticket=2756809#nomeutente=MONGELLI NICOLETTA#password=admin
 */

public without sharing class AQP_RedirectInvioPECController {
    public class wrapperEsito {
        String esito;
        String valore;
    }

    @AuraEnabled
    public static string getProcesso(String caseId) {
        try {
            Case c = [SELECT AQP_Processo__c, OwnerId FROM Case WHERE id = :caseId LIMIT 1];
            if (c.OwnerId == UserInfo.getUserId()) {
                return c.AQP_Processo__c;
            } else {
                return 'KOUTENTE';
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getPECRedirectUrl(Id caseId, Boolean flagCom) {
        wrapperEsito result = new wrapperEsito();
        result.valore = 'Informazioni Incomplete.';
        result.esito = 'true';

        AQP_Info_PEC_Manuale__mdt mdtPEC = null;
        mdtPEC = [SELECT Password__c, UrlMailPEC__c, UrlMailPEC_StringaDaCodificare__c FROM AQP_Info_PEC_Manuale__mdt WHERE DeveloperName = 'Info_PEC_Manuale' LIMIT 1];

        if (mdtPEC != null) {
            result.valore = mdtPEC.UrlMailPEC__c;
            result.esito = 'true';

            Case c = new Case();
            c = [SELECT AQP_TICKET_ID__c, AQP_Data_Ricezione_PEC_Da_Comune_IA65__c, RecordTypeId FROM Case WHERE Id = :caseId LIMIT 1];
            if (c != null) {
                if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId && c.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c == null) {
                    String label_RicIA65 = (String) Schema.getGlobalDescribe().get('Case').getDescribe().fields.getMap().get('AQP_Data_Ricezione_PEC_Da_Comune_IA65__c').getDescribe().getLabel();
                    result.valore = 'Campo \'' + label_RicIA65 + '\' non compilato.';
                    result.esito = 'false';
                } else {
                    //Dovresti avere da manipolare -> ticket=Ticket ID#nomeutente=LoginRemedy#password=*****
                    Id currentUserId = UserInfo.getUserId();
                    User u = null;
                    u = [SELECT AQP_Utente__c FROM User WHERE Id = :currentUserId LIMIT 1];
                    if (u != null && u.AQP_Utente__c != null) {
                        // Ho tutte le informazioni per procedere a comporre il token completo.
                        String caseNumber = c.AQP_TICKET_ID__c;
                        if (caseNumber.startsWith('OC')) {
                            caseNumber = caseNumber.removeStart('OC');
                        }
                        Integer trunkedCaseNumber = Integer.valueOf(caseNumber); //da 00001234 -> 1234 ; Poi fai string valueOf(1234)
                        String tokenToManipulate = mdtPEC.UrlMailPEC_StringaDaCodificare__c.replace('Ticket ID', String.valueOf(trunkedCaseNumber));
                        String userInfo = String.valueOf(u.AQP_Utente__c).toUpperCase();
                        tokenToManipulate = tokenToManipulate.replace('LoginRemedy', userInfo);
                        tokenToManipulate = tokenToManipulate.replace('*****', mdtPEC.Password__c);
                        String base64Token = EncodingUtil.base64Encode(Blob.valueof(tokenToManipulate));

                        result.valore = result.valore + base64Token;
                        result.esito = 'true';
                    } else {
                        //Consenti ugualmente il redirect ma all' url base, senza token.
                        result.esito = 'true';
                    }
                    if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA64_RecordTypeId && flagCom) {
                        c.AQP_Data_PEC_A_Comune_IA64__c = DateTime.now();
                        update c;
                    } else if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId && !flagCom) {
                        c.AQP_Data_Invio_Pec_Cliente_IA65__c = DateTime.now();
                        update c;
                    }
                }
            }
        }
        String stringaRitorno = JSON.serialize(result);
        return stringaRitorno;
    }
}