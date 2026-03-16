/**
 * Created by Do.Migliaccio on 18/09/2024.
 */
@IsTest
public with sharing class AQP_ErrorLogUtility_Test {

    @IsTest
    public static void createLogs_v1(){
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLog('AQP_Test1','Metodo1','Variabile1','Causa1','Linea1', 'AQP_Log_RT');
        Test.stopTest();
    }
    @IsTest
    public static void createLogs_GoException_v1(){
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLog('AQP_Test1','Metodo1','Variabile1','Causa1','Linea1', 'NO_RT');
        Test.stopTest();
    }

    @IsTest
    public static void createLogs_v2(){
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLog('AQP_Test2','Metodo2','Variabile2','Causa2','Linea2', 'AQP_Log_RT','response2');
        Test.stopTest();
    }

    @IsTest
    public static void createLogs_GoException_v2(){
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLog('AQP_Test2','Metodo2','Variabile2','Causa2','Linea2', 'RT_NoExist','response2');
        Test.stopTest();
    }

    @IsTest
    public static void createLogs_GoException(){
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLogForCase('AQP_Test3','Metodo3','Variabile3','Causa3','Linea3', 'CaseId3','AQP_Log_RT');
        Test.stopTest();
    }
}