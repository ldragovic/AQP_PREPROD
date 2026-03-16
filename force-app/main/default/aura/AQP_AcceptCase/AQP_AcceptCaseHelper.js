({
	refreshFocusedTab : function(component, event, helper) {
		var workspaceAPI = component.find("workspace");
		console.log('Workspace API: '+ workspaceAPI.getFocusedTabInfo());
		workspaceAPI.getFocusedTabInfo().then(function(response) {
			var focusedTabId = response.tabId;
			workspaceAPI.refreshTab({
				tabId: focusedTabId,
				includeAllSubtabs: true
			});
		})
			.catch(function(error) {
				console.log(error);
			});
	},


});