import { LightningElement, track, api } from "lwc";
import { loadScript, loadStyle } from "lightning/platformResourceLoader";
import chartjs from "@salesforce/resourceUrl/vlocity_cmt__chartjs";

export default class AQP_CircleTimerChart extends LightningElement {
  isChartJsInitialized;
  @api timerValue;
  @api deltaTotValue;
  @api passedTime;
  @api epochTimer;
  @api areraItemId;
  @api activeAreraItem;
  chart;
  greenCircle;
  greyCircle;

  config = {
    type: "doughnut",
    data: {
      datasets: [
        {
          label: "Timer",
          data: [50, 50],
          backgroundColor: ["rgb(0, 150, 0)", "rgb(255, 64, 64)"],
          hoverOffset: 4
        }
      ]
    },
    options: {
      tooltips: { enabled: false },
      hover: { mode: null },
      cutoutPercentage: 70
    }
  };

  /*connectedCallback() {
    this.greenCircle = 50;
    this.greyCircle = 50;
  }*/

  renderedCallback() {
    if (this.isChartJsInitialized) {
      if (this.chart) {
        this.updateTimerChart();
      }
      return;
    }
    this.isChartJsInitialized = true;
    Promise.all([loadScript(this, chartjs)])
      .then(() => {
        const ctx = this.template
          .querySelector("canvas.linechart")
          .getContext("2d");

        /*const ctx = this.template
          .querySelector("[data-id=" + { areraItemId } + "]")
          .getContext("2d");*/

        this.chart = new window.Chart(ctx, this.config);
        this.chart.canvas.parentNode.style.height = "100%";
        this.chart.canvas.parentNode.style.width = "100%";
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error loading ChartJS",
            message: error.message,
            variant: "error"
          })
        );
      });
  }

  updateTimerChart() {
    try {
      if (this.passedTime >= 100) {
        this.chart.data.datasets[0].data[0] = 0;
        this.chart.data.datasets[0].data[1] = 100;
      } else {
        this.chart.data.datasets[0].data[0] = this.timerValue;
        this.chart.data.datasets[0].data[1] = this.passedTime;
      }

      this.chart.update();
    } catch (error) {
      console.error(error.message);
      console.log("Chart? :", this.chart);
    }
  }
}