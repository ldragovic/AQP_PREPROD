public without sharing class AQP_PC_WidgetController {
    public class menuInfo {
        public Boolean isClickable { get; set; }
        public Boolean isExternal { get; set; }
        public String iconaMenu { get; set; }
        public String sizeIcona { get; set; }
        public String descrizioneMenu { get; set; }
        public list<menuInfo> sottoMenu { get; set; }
        public String nomeMenu { get; set; }
        public String redirectUrl { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static String getMenuData(String staticResourceName) {
        System.debug('Sto nel getMenu:_ ' + 'Pippo');
        List<StaticResource> srList = [SELECT id, body FROM StaticResource WHERE Name = :staticResourceName];
        if (!srList.isEmpty()) {
            Blob data = (Blob) srList[0].body;

            //START 03/12/2025 AM - U125
            //return data.toString();
            String jsonString = data.toString();

            List<menuInfo> listaMenu = (List<menuInfo>) JSON.deserialize(jsonString, List<menuInfo>.class);

            upperCaseMenu(listaMenu);

            return JSON.serializePretty(listaMenu).toString();
            //END 03/12/2025 AM - U125

        } else
            return null;
    }

    //START 03/12/2025 AM - U125
    public static void upperCaseMenu(List<menuInfo> items) {
        for (menuInfo mi : items) {

            if (mi.nomeMenu != null) {
                mi.nomeMenu = mi.nomeMenu.toUpperCase();
            }

            if (mi.sottoMenu != null) {
                upperCaseMenu(mi.sottoMenu);
            }
        }
    }

    //END 03/12/2025 AM - U125
}