({
    doInit: function (component, event, helper) {
        helper.subscribeToCustomNotifications(component);
        console.log(":)");
    }
})