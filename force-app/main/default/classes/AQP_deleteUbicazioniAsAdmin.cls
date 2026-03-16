@RestResource(urlMapping='/deleteUbicazioniAsAdmin')
global class AQP_deleteUbicazioniAsAdmin {
    @HttpPost
    global static string doPost(List<String> ubIds) {
        try {
            List<AQP_Ubicazione_Impianto__c> ubiToDelete = new List<AQP_Ubicazione_Impianto__c>();
            for(String ub : ubIds){
                AQP_Ubicazione_Impianto__c nUb = new AQP_Ubicazione_Impianto__c();
                nUb.id = ub;
                ubiToDelete.add(nUb);
            }
            delete ubiToDelete;
        } catch (Exception e) {
            return 'KO';
        }
        return 'OK';
    }
}