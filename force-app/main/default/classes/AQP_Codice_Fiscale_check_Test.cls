/**
 * Created by Do.Migliaccio on 18/09/2024.
 */
@IsTest
public with sharing class AQP_Codice_Fiscale_check_Test {

    @IsTest
    public static void test_CalcolaNomeCognome(){
        AQP_Codice_Fiscale_check.calcNomeCognomeCF('DOME','NICO');
    }

    @IsTest
    public static void test_calcControlCharCF(){
        AQP_Codice_Fiscale_check.calcControlCharCF('CSCMTL17D41C154V');
    }

    @IsTest
    public static void test_checkControlCharCF(){
        AQP_Codice_Fiscale_check.checkControlCharCF('CSCMTL17D41C154V');
    }
    @IsTest
    public static void test_checkControlCharCFBlank(){
        AQP_Codice_Fiscale_check.checkControlCharCF('');
    }

    @IsTest
    public static void test_CheckFiscalCode(){
        AQP_Codice_Fiscale_check.CheckFiscalCode('CSCMTL17D41C154V','MARTA LUISA','CASCIANINI');
    }

    @IsTest
    public static void test_CheckFiscalCode1(){
        AQP_Codice_Fiscale_check.CheckFiscalCode1('CSCMTL17D41C154V','MARTA LUISA');
    }

    @IsTest
    public static void test_CheckFiscalCodeAura(){
        AQP_Codice_Fiscale_check.CheckFiscalCodeOnlyCF('CSCMTL17D41C154V');
    }

    @IsTest
    public static void test_getBirthDate(){
        AQP_Codice_Fiscale_check.getBirthDate('CSCMTL17D41C154V');
    }

    @IsTest
    public static void test_getGender(){
        AQP_Codice_Fiscale_check.getGender('CSCMTL17D41C154V');
    }

    @IsTest
    public static void test_CodifyOmocodica(){
        AQP_Codice_Fiscale_check.CodifyOmocodica('CSCMTL17D41C154V');
    }
    @IsTest
    public static void test_substituteNumber(){
        AQP_Codice_Fiscale_check.substituteNumber('CSCMTL17D41C154V');
    }

}