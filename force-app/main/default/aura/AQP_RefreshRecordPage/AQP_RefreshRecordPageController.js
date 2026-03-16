({
  doInit: function (component, event, helper) {
    var channel = "/event/AQP_Case_Engine_Update__e";
    const replayId = -1;

    const empApi = component.find("empApi");

    //A callback function that's invoked for every event received
    /* const callback = function (message) {
      console.log("CIAOOOONE");
      console.log("CHANNEL: " + JSON.stringify(channel));
      console.log("MESSAGEEEE: " + JSON.stringify(message));

      console.log("Parsed: " + JSON.stringify(message.data));
      console.log("CaseId:: " + JSON.stringify(message.data.payload.caseId__c));
      console.log("recordId: ", component.get("v.recordId"));

      var recordId = component.get("v.recordId");
      var messageCaseId = message.data.payload.caseId__c;
      var operazioneEseguita = message.data.payload.Operazione__c;
      //TODO Da valutare se il refresh vale solo per lo user che pubblica il PE oppure per tutti come ora
      if (messageCaseId === recordId) {
        helper.refreshFocusedTab(component, event, helper);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: "Eccellente!",
          message:
            "L'operazione è stata eseguita correttamente" +
            " La nuova operazione è " +
            operazioneEseguita,
          type: "success"
        });
        toastEvent.fire();
      }
    }; */
  },
  handleAlertMessage: function (component, message, helper) {
    console.log("MessageLWC : ", message);
    if (
      message != null &&
      message.getParam("actionToDo") !== null &&
      message.getParam("recordId") !== null &&
      message.getParam("text") !== null
    ) {
      if (
        message.getParam("actionToDo") === "refreshTab" &&
        message.getParam("recordId") === component.get("v.recordId")
      ) {
        let titolo = "Operazione Completata";
        let messaggioChiudiTab = message.getParam("text");
        let type = "success";
        helper.showAlertToast(titolo, messaggioChiudiTab, type);
        helper.refreshFocusedTab(component, helper);
      }
    }
  }
});