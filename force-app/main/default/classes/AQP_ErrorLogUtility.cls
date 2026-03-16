/****************************************************************
 *
 *  Author: Raffaele Mauriello
 *  Owner: Almaviva ADT
 *  Description: Classe di Utility per la generazione dei customLogs AQP_ErrorLog__c
 *  TestClass: TDB
 *
 *
 *
 *
 *
 */
public with sharing class AQP_ErrorLogUtility {
    public static void createErrorLog(String nomeClasse, String nomeMetodo, String variabiliIngresso, String causaErrore, String lineaErrore, String recordTypeDevName) {
        System.debug('****AQP_ErrorLogUtility------createErrorLog---------START');
        try {
            AQP_Log__c catchError = new AQP_Log__c();
            catchError.className__c = nomeClasse;
            catchError.methodName__c = nomeMetodo;
            catchError.payload__c = variabiliIngresso;
            catchError.cause__c = causaErrore;
            catchError.line__c = lineaErrore;
            catchError.RecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDevName).getRecordTypeId();
            catchError.response__c = '****Errore: ' + causaErrore + ' ****alla linea**** ' + lineaErrore + ' **** nel Metodo **** ' + nomeMetodo + ' **** della classe **** ' + nomeClasse;

            insert catchError;
        } catch (Exception e) {
            AQP_Log__c errorInsertLog = new AQP_Log__c();
            errorInsertLog.className__c = 'AQP_ErrorLogUtility';
            errorInsertLog.methodName__c = 'createErrorLog';
            errorInsertLog.payload__c = variabiliIngresso;
            errorInsertLog.cause__c = e.getMessage();
            errorInsertLog.line__c = String.valueOf(e.getLineNumber());
            errorInsertLog.response__c = '****Errore: ' + e.getMessage() + ' ****alla linea**** ' + e.getLineNumber() + ' **** nel Metodo **** ' + 'createErrorLog' + ' **** della classe **** ' + 'AQP_ErrorLogUtility';

            insert errorInsertLog;
        }
    }

    public static void createErrorLog(String nomeClasse, String nomeMetodo, String variabiliIngresso, String causaErrore, String lineaErrore, String recordTypeDevName, string response) {
        System.debug('****AQP_ErrorLogUtility------createErrorLog---------START');
        try {
            AQP_Log__c catchError = new AQP_Log__c();
            catchError.className__c = nomeClasse;
            catchError.methodName__c = nomeMetodo;
            catchError.payload__c = variabiliIngresso;
            catchError.cause__c = causaErrore;
            catchError.line__c = lineaErrore;
            catchError.RecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDevName).getRecordTypeId();
            catchError.response__c = response;

            insert catchError;
        } catch (Exception e) {
            AQP_Log__c errorInsertLog = new AQP_Log__c();
            errorInsertLog.className__c = 'AQP_ErrorLogUtility';
            errorInsertLog.methodName__c = 'createErrorLog';
            errorInsertLog.payload__c = variabiliIngresso;
            errorInsertLog.cause__c = e.getMessage();
            errorInsertLog.line__c = String.valueOf(e.getLineNumber());
            errorInsertLog.response__c = response;

            insert errorInsertLog;
        }
    }

    //[START MOD RM 15/03/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione KO Case
    public static void createErrorLogForCase(String nomeClasse, String nomeMetodo, String variabiliIngresso, String causaErrore, String lineaErrore, String caseId, String recordTypeDevName) {
        System.debug('****AQP_ErrorLogUtility------createErrorLogForCase---------START');
        try {
            AQP_Log__c catchError = new AQP_Log__c();
            catchError.className__c = nomeClasse;
            catchError.methodName__c = nomeMetodo;
            catchError.payload__c = variabiliIngresso;
            catchError.cause__c = causaErrore;
            catchError.line__c = lineaErrore;
            catchError.RecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDevName).getRecordTypeId();
            catchError.response__c = '****LOG : ' + causaErrore + ' ****alla linea**** ' + lineaErrore + ' **** nel Metodo **** ' + nomeMetodo + ' **** della classe **** ' + nomeClasse;
            catchError.AQP_Case__c = caseId;
            insert catchError;
        } catch (Exception e) {
            AQP_Log__c errorInsertLog = new AQP_Log__c();
            errorInsertLog.className__c = 'AQP_ErrorLogUtility';
            errorInsertLog.methodName__c = 'createErrorLog';
            errorInsertLog.payload__c = variabiliIngresso;
            errorInsertLog.cause__c = e.getMessage();
            errorInsertLog.line__c = String.valueOf(e.getLineNumber());
            errorInsertLog.response__c = '****Errore: ' + e.getMessage() + ' ****alla linea**** ' + e.getLineNumber() + ' **** nel Metodo **** ' + 'createErrorLog' + ' **** della classe **** ' + 'AQP_ErrorLogUtility';

            insert errorInsertLog;
        }
    }
}