({
    handleClick: function (cmp, event, helper) {
        var message = {
            recordId: cmp.get("v.caseId"),
            actionToDo: "refreshTab",
            text: "Case aggiornato"
        };

        cmp.find("aqpCustomAlerts").publish(message);
        cmp.find("aqpRefAlerts").publish(message);
    }
});