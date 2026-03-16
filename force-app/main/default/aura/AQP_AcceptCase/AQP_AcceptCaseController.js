({
	doInit: function (component, event, helper) {
		var action = component.get("c.checkCaseOwnership");
		action.setParams({ caseId: component.get("v.recordId") });

		action.setCallback(this, function (response) {
			var state = response.getState();
			console.log("STATO: " + state);
			if (state === "SUCCESS") {
				var acceptCaseResponse = response.getReturnValue();
				console.log(acceptCaseResponse);
				component.set("v.renderAcceptButton", acceptCaseResponse.success);
				component.set("v.message", acceptCaseResponse.message);
				if (acceptCaseResponse.isTicketTrasferiti === true) {
					var toastEvent = $A.get("e.force:showToast");
					toastEvent.setParams({
						title: "Attenzione",
						message:
							"Prima di effettuare modifiche al case prendere in carico il ticket tramite l’apposito pulsante",
						type: "warning"
					});
					toastEvent.fire();
				}
			} else {
				component.set(
					"v.message",
					"Errore. Contattare il System Administrator"
				);
			}
		});

		$A.enqueueAction(action);
	},

	acceptCase: function (component, event, helper) {
		component.set("v.genericLoading", true);

		var action = component.get("c.acceptCaseOwnership");
		action.setParams({ caseId: component.get("v.recordId") });
		action.setCallback(this, function (response) {
			var state = response.getState();
			console.log("STATO: " + state);
			if (state === "SUCCESS") {
				var acceptedOwnership = response.getReturnValue();
				if (acceptedOwnership.success === true) {
					var toastEvent = $A.get("e.force:showToast");
					toastEvent.setParams({
						title: "Eccellente!",
						message: "Case Accettato con successo",
						type: "success"
					});
					toastEvent.fire();
					component.set("v.genericLoading", false);
					helper.refreshFocusedTab(component, event, helper);
					$A.enqueueAction(component.get("c.doInit"));
				} else {
					var toastEvent = $A.get("e.force:showToast");
					toastEvent.setParams({
						title: "Attenzione!",
						message: acceptedOwnership.message,
						type: "error"
					});
					toastEvent.fire();
					component.set("v.genericLoading", false);
					//$A.enqueueAction(component.get('c.close'));
				}
			}
		});

		$A.enqueueAction(action);
	}

	/* close : function(component, event, helper){
          var dismissActionPanel = $A.get("e.force:closeQuickAction");
          dismissActionPanel.fire();
      }*/
});