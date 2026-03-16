({
    doInit : function(component, event, helper) {
        window.open("https://www.indicepa.gov.it/ipa-portale/consultazione/fatturazione-ordini/ricerca-servizio-fatturazione-elettronica", "_blank");
        $A.get("e.force:closeQuickAction").fire();
    }
})