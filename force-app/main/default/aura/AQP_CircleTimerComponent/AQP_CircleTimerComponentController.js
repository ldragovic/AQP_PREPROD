({
  doInit: function (component, event, helper) {
    // component.set("v.loading", true);
  },

  scriptsLoaded: function (component, event, helper) {
    console.log("script loaded");
    component.set("v.isScriptLoaded", true);
    console.log(component.get("v.isScriptLoaded"));
    console.log("Start create Chart Bar");

    var el = component.find("barTargetAura").getElement();
    console.log("Find Element " + el);

    var ctx = el.getContext("2d");

    console.log("ctx: " + ctx);
    var datasets;

    const data = {
      datasets: [
        {
          label: "My First Dataset",
          data: [300, 50],
          backgroundColor: ["rgb(0, 150, 0)", "rgb(210, 210, 210)"],
          hoverOffset: 4
        }
      ]
    };
    var myBarChart = new Chart(ctx, {
      type: "doughnut",
      data: data,
      options: {
        tooltips: { enabled: false },
        hover: { mode: null },
        cutoutPercentage: 70
      }
    });
  }
});