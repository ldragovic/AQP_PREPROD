@isTest
public with sharing class AQP_PC_WidgetControllerTest {
    public AQP_PC_WidgetControllerTest() {
    }

    @isTest
    public static void getMenuDataTest() {
        String resourceName = 'AQP_PC_WidgetCommerciali'; // RICORDARSI DI CARICARE LA RISORSA STATICA PER TEST
        Test.startTest();
        AQP_PC_WidgetController.getMenuData(resourceName);
        Test.stopTest();
    }

    @isTest
    public static void getMenuDataNullTest() {
        String resourceName = 'SCOTT MCTOMINAY';
        Test.startTest();
        AQP_PC_WidgetController.getMenuData(resourceName);
        Test.stopTest();
    }

    @IsTest
    public static void upperCaseMenuTest() {
        List<AQP_PC_WidgetController.menuInfo> menuInfoList = new List<AQP_PC_WidgetController.menuInfo>();
        AQP_PC_WidgetController.menuInfo menuItem = new AQP_PC_WidgetController.menuInfo();
        menuItem.nomeMenu = 'Contratti';
        menuItem.isClickable = true;
        menuItem.isExternal = true;
        menuItem.iconaMenu = 'Contratti';
        menuItem.sizeIcona = 'Contratti';
        menuItem.descrizioneMenu = 'Contratti';
        menuItem.redirectUrl = 'Contratti';

        menuInfoList.add(menuItem);

        Test.startTest();
        AQP_PC_WidgetController.upperCaseMenu(menuInfoList);
        Test.stopTest();

        System.assertEquals('CONTRATTI', menuInfoList[0].nomeMenu);
        System.assertEquals(true, menuInfoList[0].isExternal);
    }
}