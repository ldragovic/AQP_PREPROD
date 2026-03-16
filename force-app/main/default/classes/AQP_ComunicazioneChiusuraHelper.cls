/**
 * Created by Do.Migliaccio on 24/10/2023.
 * Classe che comunica con il flow 'AQP_ComunicazioneChiusura'
 * In particolare aiuta il flow ad eseguire il merge dei campi dell'email template associato a tassonomia-esito-causale
 * del case che passa in stato chiuso in modo da poter creare il record dell'oggetto 'comunicazione' nel modo corretto.
 */

public without sharing class AQP_ComunicazioneChiusuraHelper {
    /* @InvocableMethod(Label='mergeTemplateFields')
    public static List<List<String>> mergeTemplateFields(List<String> idsFromFlow) {
        List<List<String>> collection = new List<List<String>>();

        if (!idsFromFlow.isEmpty()) {
            try {
                for (Integer i = 0; i < idsFromFlow.size(); i++) {
                    List<String> splittedString = idsFromFlow.get(i).split('##');

                    String templateId = splittedString.get(0);
                    String whoId = splittedString.get(1);
                    whoId = (whoId == '') ? null : whoId;
                    String whatId = splittedString.get(2);

                    Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(templateId, whoId, whatId);
                    List<String> result = new List<String>();
                    System.debug('Before-email.getSubject(): ' + email.getSubject());
                    System.debug('Before-email.getPlainTextBody(): ' + email.getPlainTextBody());
                    //Check altri campi nel Subject
                    if (email.getSubject().contains('{%%')) {
                        String subjectWithAdditionalMerge = replaceAdditionalFields(email.getSubject(), whatId);
                        result.add(subjectWithAdditionalMerge);
                        System.debug('After-email.getSubject(): ' + subjectWithAdditionalMerge);
                    } else {
                        result.add(email.getSubject());
                    }
                    //check altri campi nel Body
                    if (email.getPlainTextBody().contains('{%%')) {
                        String bodyWithAdditionalMerge = replaceAdditionalFields(email.getPlainTextBody(), whatId);
                        result.add(bodyWithAdditionalMerge);
                        System.debug('After-email.getPlainTextBody(): ' + bodyWithAdditionalMerge);
                    } else {
                        result.add(email.getPlainTextBody());
                    }
                    collection.add(result);
                    system.debug('Collection Result: ' + collection);
                }
            } catch (Exception e) {
                System.debug('AQP_ComunicazioneChiusuraHelper.mergeTemplateFields - Error: ' + e.getMessage() + ' at line: ' + e.getLineNumber());
            }
        }
        return collection;
    }*/

    public static String replaceAdditionalFields(String textToProcess, Id whatId) {
        //Dato che dei campi accessibili tramite lookup non viene fatto il merge nell'email template scriviamo un
        //metodo che aiuta a fare il merge dei campi (oltre ai campi sul case e contact, whatId e whoId) nell'email template
        //{%%LookupField__r.Field__c%%} -> questo è la stringa che ci indica cosa sostituire.
        try {
            /*
            Find {%%
            Followed by any character (.) at least once (+), the minimum number of times possible (?) to the next part.
            Find %%}
             */
            Set<String> placeHolders = new Set<String>();
            Pattern p = Pattern.compile('\\{%%.+?\\%%}');
            Matcher m = p.matcher(textToProcess);

            String fieldToQuery = '';
            while (m.find()) {
                String foundPlaceHolder = m.group(0).substringBetween('{%%', '%%}');
                if (!fieldToQuery.contains(foundPlaceHolder)) {
                    fieldToQuery = fieldToQuery + foundPlaceHolder + ',';
                    placeHolders.add(foundPlaceHolder);
                }
            }

            fieldToQuery = fieldToQuery.removeEnd(',');

            String queryString = 'SELECT ' + fieldToQuery + ' FROM Case where Id =: whatId';
            sObject caseReturned = Database.query(queryString);
            if (caseReturned == null) {
                return textToProcess;
            }
            for (String s : placeHolders) {
                String lookupObject = s.substringBefore('.');
                String field = s.substringAfter('.');
                String valueFound;
                if (caseReturned.getSObject(lookupObject) == null) {
                    valueFound = 'N/A';
                } else {
                    valueFound = (String) caseReturned.getSObject(lookupObject).get(field);
                }
                String valueToReplace = '{%%' + s + '%%}';
                textToProcess = textToProcess.replace(valueToReplace, valueFound);
            }
        } catch (Exception e) {
            System.debug('AQP_ComunicazioneChiusuraHelper.replaceAdditionalFields -> Exception e: ' + e.getMessage() + ' at line ' + e.getLineNumber());
            return textToProcess;
        }
        return textToProcess;
    }

    //[START MOD RM 06/02/2024]  @Author:r.mauriello@almaviva.it @Description: Bulk Replace
    @InvocableMethod(Label='mergeTemplateFields')
    public static List<AQP_Comunicazioni__c> mergeTemplateFields(List<String> idsFromFlow) {
        List<AQP_Comunicazioni__c> completeEmailCase = new List<AQP_Comunicazioni__c>();
        if (!idsFromFlow.isEmpty()) {
            try {
                Map<String, String> caseTemplateMap = new Map<String, String>();
                System.debug('idsFromFlow: ' + idsFromFlow);
                Set<Id> templateIdSet = new Set<Id>();
                for (Integer i = 0; i < idsFromFlow.size(); i++) {
                    List<String> splittedString = idsFromFlow.get(i).split('##');
                    String templateId = splittedString.get(0);
                    String caseId = splittedString.get(2);
                    if (!caseTemplateMap.containsKey(caseId)) {
                        caseTemplateMap.put(caseId, templateId);
                    }
                    templateIdSet.add(templateId);
                }

                Map<String, EmailTemplate> templateIdMap = new Map<String, EmailTemplate>();
                if (!templateIdSet.isEmpty()) {
                    Map<Id, EmailTemplate> emailTemplateMap = new Map<Id, EmailTemplate>(
                        [
                            SELECT Id, Name, DeveloperName, IsActive, Subject, Body
                            FROM EmailTemplate
                            WHERE Id IN :templateIdSet
                        ]
                    );

                    //Cerco i field da mergiare
                    Set<String> placeHolders = new Set<String>();

                    //Pattern Campi Merge Fields {!Case.nomeCampo}
                    Pattern p = Pattern.compile('\\{!Case\\.[^}]+\\}');
                    Set<String> fieldToQuerySet = new Set<String>();

                    //Pattern Lookup Custom
                    Pattern pLookup = Pattern.compile('\\{%%.+?\\%%}');

                    for (EmailTemplate e : emailTemplateMap.values()) {
                        //*Campi Standard
                        Matcher mSubject = p.matcher(e.Subject);
                        Matcher mBody = p.matcher(e.Body);
                        while (mSubject.find()) {
                            String foundPlaceHolder = mSubject.group(0).substringBetween('{!Case.', '}');
                            fieldToQuerySet.add(foundPlaceHolder);
                        }

                        while (mBody.find()) {
                            String foundPlaceHolder = mBody.group(0).substringBetween('{!Case.', '}');
                            fieldToQuerySet.add(foundPlaceHolder);
                        }

                        //*Campi Lookup
                        Matcher mLookupSubject = pLookup.matcher(e.Subject);
                        Matcher mLookupBody = pLookup.matcher(e.Body);

                        while (mLookupSubject.find()) {
                            String foundPlaceHolder = mLookupSubject.group(0).substringBetween('{%%', '%%}');
                            fieldToQuerySet.add(foundPlaceHolder);
                        }

                        while (mLookupBody.find()) {
                            String foundPlaceHolder = mLookupBody.group(0).substringBetween('{%%', '%%}');
                            fieldToQuerySet.add(foundPlaceHolder);
                        }
                    }

                    //Creo la struttura della query string
                    String queryStringField = '';
                    for (String field : fieldToQuerySet) {
                        queryStringField = queryStringField + field + ',';
                    }

                    queryStringField = queryStringField.removeEnd(',');

                    String queryString;
                    Set<String> caseMapIdSet = caseTemplateMap.keySet();
                    if (String.isNotBlank(queryStringField)) {
                        queryString = 'SELECT Id,AQP_Email_Ricontatto__c , AQP_Numero_Ricontatto__c,' + queryStringField + ' FROM Case where Id IN : caseMapIdSet';
                    } else {
                        queryString = 'SELECT Id,AQP_Email_Ricontatto__c , AQP_Numero_Ricontatto__c FROM Case where Id IN : caseMapIdSet';
                    }

                    List<Case> caseList = Database.query(queryString);

                    /* START MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/
                    SObjectType caseObjType = ((SObject) (Type.forName('Schema.Case').newInstance())).getSObjectType();
                    DescribeSObjectResult describeCase = caseObjType.getDescribe();
                    /* END MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/

                    for (Case c : caseList) {
                        SObject caseDescribe = (SObject) c;

                        if (caseTemplateMap.containsKey(c.Id)) {
                            String templateId = caseTemplateMap.get(c.Id);
                            if (emailTemplateMap.containsKey(templateId)) {
                                EmailTemplate temp = emailTemplateMap.get(templateId);
                                String replacedSubject = temp.Subject;

                                if (temp.Subject.contains('{!Case.')) {
                                    Matcher mSubject = p.matcher(temp.Subject);
                                    while (mSubject.find()) {
                                        String fieldToReplace = mSubject.group(0).substringBetween('{!Case', '}').remove('.');
                                        /* START MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/
                                        //replacedSubject = replacedSubject.replace('{!Case.' + fieldToReplace + '}', String.valueOf(c.get(fieldToReplace)));
                                        String typeField = String.valueOf(describeCase.fields.getMap().get(fieldToReplace).getDescribe().getType());
                                        String fieldToReplaceStr = '';
                                        //*[START MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001304
                                        if (typeField.equalsIgnoreCase('datetime') && c.get(fieldToReplace)!=null) {
                                            Datetime dateGMTSubject = (Datetime) c.get(fieldToReplace);
                                            fieldToReplaceStr = dateGMTSubject.format('dd/MM/yyyy HH:mm:ss', 'Europe/Rome');
                                        } else if (typeField.equalsIgnoreCase('date')  && c.get(fieldToReplace)!=null) {
                                            Date dateSubject = (Date) c.get(fieldToReplace);
                                            //String fieldToReplaceStrTempBody = dataBody.format('dd/MM/yyyy');
                                            // Aggiungi uno zero iniziale se il giorno o il mese sono minori di 10
                                            String day = (dateSubject.day() < 10) ? '0' + dateSubject.day() : String.valueOf(dateSubject.day());
                                            String month = (dateSubject.month() < 10) ? '0' + dateSubject.month() : String.valueOf(dateSubject.month());
                                            String year = String.valueOf(dateSubject.year());
                                            String fieldToReplaceStrTempBody = day + '/' + month + '/' + year;
                                            fieldToReplaceStr = fieldToReplaceStrTempBody;
                                        } else {
                                            fieldToReplaceStr = String.valueOf(c.get(fieldToReplace));
                                        }
                                        //*[END MOD RM 16/05/2024] @Author:r.mauriello@almaviva.it @Description: BG-001304

                                        System.debug('##fieldToReplace => ' + fieldToReplace);
                                        System.debug('##fieldToReplaceStr => ' + fieldToReplaceStr);
                                        replacedSubject = replacedSubject.replace('{!Case.' + fieldToReplace + '}', fieldToReplaceStr);
                                        /* END MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/
                                    }
                                }

                                if (temp.Subject.contains('{%%')) {
                                    Matcher mSubjectLookup = pLookup.matcher(temp.Subject);
                                    while (mSubjectLookup.find()) {
                                        String fieldLookupToReplace = mSubjectLookup.group(0).substringBetween('{%%', '%%}');
                                        String lookupObject = fieldLookupToReplace.substringBefore('.');
                                        String lookupField = fieldLookupToReplace.substringAfter('.');
                                        String valueToReplace = '{%%' + fieldLookupToReplace + '%%}';
                                        if (c.getSObject(lookupObject) != null) {
                                            System.debug('Sto nel object: ' + c.getSObject(lookupObject));
                                            String valueField = (String) c.getSObject(lookupObject).get(lookupField);
                                            replacedSubject = replacedSubject.replace(valueToReplace, valueField);
                                        } else {
                                            replacedSubject = replacedSubject.replace(valueToReplace, 'N/A');
                                        }
                                    }
                                }

                                String replacedBody = temp.Body;
                                if (temp.Body.contains('{!Case.')) {
                                    Matcher mBody = p.matcher(temp.Body);
                                    while (mBody.find()) {
                                        String fieldToReplaceBody = mBody.group(0).substringBetween('{!Case', '}').remove('.');

                                        /* START MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/
                                        //replacedBody = replacedBody.replace('{!Case.' + fieldToReplaceBody + '}', String.valueOf(c.get(fieldToReplaceBody)));
                                        String typeField = String.valueOf(describeCase.fields.getMap().get(fieldToReplaceBody).getDescribe().getType());
                                        String fieldToReplaceStrBody = '';
                                        System.debug('##fieldToReplaceBody => ' + fieldToReplaceBody);
                                        System.debug('##typeField => ' + typeField);

                                        //*[START MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001304
                                        if (typeField.equalsIgnoreCase('datetime') &&  c.get(fieldToReplaceBody)!=null) {
                                            Datetime dateGMTBody = (Datetime) c.get(fieldToReplaceBody);
                                            fieldToReplaceStrBody = dateGMTBody.format('dd/MM/yyyy HH:mm:ss', 'Europe/Rome');
                                        } else if (typeField.equalsIgnoreCase('date') && c.get(fieldToReplaceBody)!=null) {
                                            Date dataBody = (Date) c.get(fieldToReplaceBody);
                                            //String fieldToReplaceStrTempBody = dataBody.format('dd/MM/yyyy');
                                            // Aggiungi uno zero iniziale se il giorno o il mese sono minori di 10
                                            String day = (dataBody.day() < 10) ? '0' + dataBody.day() : String.valueOf(dataBody.day());
                                            String month = (dataBody.month() < 10) ? '0' + dataBody.month() : String.valueOf(dataBody.month());
                                            String year = String.valueOf(dataBody.year());
                                            String fieldToReplaceStrTempBody = day + '/' + month + '/' + year;
                                            fieldToReplaceStrBody = fieldToReplaceStrTempBody;
                                        } else {
                                            fieldToReplaceStrBody = String.valueOf(c.get(fieldToReplaceBody));
                                        }
                                        //*[END MOD RM 16/05/2024] @Author:r.mauriello@almaviva.it @Description: BG-001304

                                        System.debug('##fieldToReplaceStrBody => ' + fieldToReplaceStrBody);
                                        fieldToReplaceBody = '{!Case.' + fieldToReplaceBody + '}';
                                        System.debug('##fieldToReplaceBody => ' + fieldToReplaceBody);
                                        replacedBody = replacedBody.replace(fieldToReplaceBody, fieldToReplaceStrBody);
                                        /* END MOD 07/03/2024 Author:a.musto@almaviva.it BG-001083*/
                                    }
                                }

                                if (temp.Body.contains('{%%')) {
                                    Matcher mBodyLookup = pLookup.matcher(temp.Body);
                                    while (mBodyLookup.find()) {
                                        String fieldLookupToReplace = mBodyLookup.group(0).substringBetween('{%%', '%%}');
                                        String lookupObject = fieldLookupToReplace.substringBefore('.');
                                        String lookupField = fieldLookupToReplace.substringAfter('.');
                                        String valueToReplace = '{%%' + fieldLookupToReplace + '%%}';
                                        System.debug('Campi da sostituire : ' + fieldLookupToReplace + ' ' + lookupObject + ' ' + lookupField + ' ' + valueToReplace);

                                        if (c.getSObject(lookupObject) != null) {
                                            String valueField = (String) c.getSObject(lookupObject).get(lookupField);
                                            replacedBody = replacedBody.replace(valueToReplace, valueField);
                                        } else {
                                            replacedBody = replacedBody.replace(valueToReplace, 'N/A');
                                        }
                                    }
                                }

                                System.debug('ReplacedSubject: ' + replacedSubject);
                                System.debug('ReplacedBody: ' + replacedBody);

                                AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
                                com.AQP_Oggetto_PEC__c = replacedSubject;
                                com.AQP_Body__c = replacedBody;
                                com.AQP_Stato__c = 'Da Inviare';
                                com.AQP_Case__c = c.Id;
                                if (String.isNotBlank(c.AQP_Email_Ricontatto__c)) {
                                    com.AQP_EmailTo__c = c.AQP_Email_Ricontatto__c;
                                    com.RecordTypeId = AQP_Constants.COMUNICAZIONI_PEC_RECORDTYPEID;
                                } else if (String.isNotBlank(c.AQP_Numero_Ricontatto__c)) {
                                    com.RecordTypeId = AQP_Constants.COMUNICAZIONI_SMS_RECORDTYPEID;
                                    com.AQP_EmailTo__c = c.AQP_Numero_Ricontatto__c;
                                }

                                completeEmailCase.add(com);
                            }
                        }
                    }
                }
            } catch (Exception e) {
                System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            }
        }

        if (!completeEmailCase.isEmpty()) {
            insert completeEmailCase;
        }
        return completeEmailCase;
    }
}