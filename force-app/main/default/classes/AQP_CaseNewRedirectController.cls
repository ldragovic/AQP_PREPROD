public with sharing class AQP_CaseNewRedirectController {
    public AQP_CaseNewRedirectController(ApexPages.StandardSetController stdController) {
        // costruttore richiesto per gli extension controller
    }
 
    public PageReference redirect() {
        // Prendo il nome del profilo corrente
        String profName = [
            SELECT Name
            FROM Profile
            WHERE Id = :UserInfo.getProfileId()
        ]
        .Name;
        if (profName == 'Sportello Comunale') {
            // per gli admin, vai alla custom page
            PageReference pr = new PageReference('/crea-case');
            pr.setRedirect(false);
            return pr;
        } else {
            // per tutti gli altri, vai alla New Case standard in Lightning
            // il param nooverride=1 fa bypassare qualsiasi override sul New
            PageReference pr = new PageReference('/lightning/o/Case/new?nooverride=1');
            pr.setRedirect(false);
            return pr;
        }
    }
}