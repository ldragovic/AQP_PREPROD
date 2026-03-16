/**
 * Created by Do.Migliaccio on 17/09/2024.
 */
@IsTest
public with sharing class AQP_Partita_IVA_check_Test {
    @IsTest
    public static void test_methods(){
        AQP_Partita_IVA_check.chechPIVA('55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('ita','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('aut','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('bel','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('bgr','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('cyp','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('cze','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('deu','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('dnk','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('est','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('grc','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('esp','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('fin','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('fra','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('gbr','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('hun','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('irl','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('lux','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('ltu','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('lva','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('mlt','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('nld','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('pol','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('prt','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('rou','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('swe','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('svn','55816680882');
        AQP_Partita_IVA_check.checkPIvaManager('svk','55816680882');
    }
}