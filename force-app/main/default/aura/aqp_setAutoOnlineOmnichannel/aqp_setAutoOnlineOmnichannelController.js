/**
 * Created by A.Musto on 26/05/2023.
 */

({
    doInit: function(cmp, evt, hlp) {
        window.setTimeout(
            $A.getCallback(function() {
                try{
                    var omniAPI = cmp.find("omniToolkit");
                    omniAPI.setServicePresenceStatus({statusId: "0N51q00000001DL"});
                }catch (e){
                    console.error(e.message);
                }

            }), 5000
        )
    },

    onStatusChanged: function(component, event, helper) {
        console.log('##prova');
        try{
            let statusApiName = event.getParam('statusApiName');
            console.log('##Stato Omni => '+statusApiName);
        }catch (e){
            console.error(e.message);
        }

    },

    onLogout: function(component, event, helper) {
        console.log('##prova onLogout');
        try{
            console.log("##Logout success.");
            var reason = event.getParam('##reason');
            var omniAPI = component.find("omniToolkit");
            omniAPI.setServicePresenceStatus({statusId: "0N51q00000001DL"});
        }catch (e){
            console.error(e.message);
        }

    },
})