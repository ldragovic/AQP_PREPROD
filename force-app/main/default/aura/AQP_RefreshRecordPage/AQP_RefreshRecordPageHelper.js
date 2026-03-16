({
  refreshFocusedTab: function (component, helper) {
    var workspaceAPI = component.find("workspace");
    console.log(
      "Workspace API: " + JSON.stringify(workspaceAPI.getFocusedTabInfo())
    );
    workspaceAPI
      .getFocusedTabInfo()
      .then(function (response) {
        var focusedTabId = response.tabId;
        workspaceAPI.refreshTab({
          tabId: focusedTabId,
          includeAllSubtabs: true
        });
      })
      .catch(function (error) {
        console.log(error);
      });
  },

  showAlertToast: function (titolo, messaggioEvento, tipo) {
    var toastEvent = $A.get("e.force:showToast");
    toastEvent.setParams({
      title: titolo,
      message: messaggioEvento,
      type: tipo
    });
    toastEvent.fire();
  },

  showAlertToastSticky: function (titolo, messaggioEvento, tipo) {
    var toastEvent = $A.get("e.force:showToast");
    toastEvent.setParams({
      title: titolo,
      message: messaggioEvento,
      type: tipo,
      mode: "sticky"
    });
    toastEvent.fire();
  }
});