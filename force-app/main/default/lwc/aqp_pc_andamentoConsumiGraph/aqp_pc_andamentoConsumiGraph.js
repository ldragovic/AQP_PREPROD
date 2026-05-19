import { LightningElement, api } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import FORM_FACTOR from '@salesforce/client/formFactor';
import D3 from '@salesforce/resourceUrl/d3';

import LBL_EmptyMock from '@salesforce/label/c.AQP_PC_ACG_Empty_Mock';
import LBL_EmptyNoData from '@salesforce/label/c.AQP_PC_ACG_Empty_NoData';
import LBL_MeterSerial from '@salesforce/label/c.AQP_PC_ACG_Tooltip_MeterSerial';
import LBL_ReadingType from '@salesforce/label/c.AQP_PC_ACG_Tooltip_ReadingType';
// import LBL_POD from '@salesforce/label/c.AQP_PC_ACG_Tooltip_POD';
import LBL_CardTitle from '@salesforce/label/c.AQP_PC_ACG_CardTitle';
import LBL_UnitM3 from '@salesforce/label/c.AQP_PC_ACG_Units_m3';


export default class Aqp_pc_andamentoConsumiGraph extends LightningElement {
  // `pod: LBL_POD` mantenuto commentato su richiesta.
  labels = { cardTitle: LBL_CardTitle, emptyMock: LBL_EmptyMock, emptyNoData: LBL_EmptyNoData, meterSerial: LBL_MeterSerial, readingType: LBL_ReadingType, unitM3: LBL_UnitM3 };


  // --- API: range di date impostabile dal padre ---
  _startDate; // Date a mezzanotte (locale)
  _endDate;   // Date a mezzanotte (locale)

  @api
  set startDate(v) {
    const d = this._coerceToMidnight(v);
    if (d) this._startDate = d;
    else this._ensureDefaults();
    this._refreshIfReady();
  }
  get startDate() { return this._startDate ? this._startDate.toISOString() : null; }

  @api
  set endDate(v) {
    const d = this._coerceToMidnight(v);
    if (d) this._endDate = d;
    else this._ensureDefaults();
    this._refreshIfReady();
  }
  get endDate() { return this._endDate ? this._endDate.toISOString() : null; }

  // --- API: payload dal padre nel formato
  // { "Consumi": [ { data, valore, meterSerialNumber?, readingType?, ciu? }, ... ] }
  _rawPayload;
  _externalSeries = null;

  @api
  set payload(v) {
    this._rawPayload = v;
    this._externalSeries = this._parseDataset(v);
    this._refreshIfReady();
  }
  get payload() { return this._rawPayload; }

  // --- API: controllo del mock quando mancano dati dal padre ---
  _mockData = null;

  @api
  set mockData(v) {
    this._mockData = this._toBool(v, true);
    this._refreshIfReady();
  }
  get mockData() { return this._mockData; }

  // stato interno
  d3Initialized = false;
  resizeObserver;
  svg; chartG; xAxisG; yAxisG; barsG;
  tooltipG; tooltipRect; tooltipTextDate; tooltipTextVal;
  // tooltipTextPod;
  tooltipTextMatricola; tooltipTextTipo;

  // Margini base
  margin = { top: 16, right: 16, bottom: 36, left: 52 };
  height = 330;

  // ====== Helpers ======
  _toBool(v, def = true) {
    if (typeof v === 'boolean') return v;
    if (v == null) return def;
    if (typeof v === 'string') {
      const s = v.trim().toLowerCase();
      return s === '' || s === 'true' || s === '1' || s === 'yes';
    }
    return !!v;
  }

  _cloneAtMidnight(d) {
    const x = new Date(d.getFullYear(), d.getMonth(), d.getDate());
    x.setHours(0, 0, 0, 0);
    return x;
  }
  _coerceToMidnight(v) {
    if (!v && v !== 0) return null;
    let d = null;
    if (v instanceof Date) d = new Date(v.getTime());
    else if (typeof v === 'number') d = new Date(v);
    else if (typeof v === 'string') {
      const m = v.match(/^\d{4}-\d{2}-\d{2}$/);
      d = new Date(m ? `${v}T00:00:00` : v);
    }
    return d && !isNaN(d) ? this._cloneAtMidnight(d) : null;
  }
  _defaultStart() {
    const t = this._cloneAtMidnight(new Date());
    t.setMonth(t.getMonth() - 3);
    return t;
  }
  _defaultEnd() { return this._cloneAtMidnight(new Date()); }
  _ensureDefaults() {
    if (!this._endDate) this._endDate = this._defaultEnd();
    if (!this._startDate) this._startDate = this._defaultStart();
    if (this._startDate > this._endDate) {
      const tmp = this._startDate; this._startDate = this._endDate; this._endDate = tmp;
    }
  }
  get _fmt() { return window.d3.timeFormat('%d/%m/%y'); }

  // ====== MOCK (fallback) ======
  _generateMockRaw(dates) {
    const today = this._cloneAtMidnight(new Date());
    const map = new Map(); // key: ms -> m³
    dates.forEach((d, idx) => {
      const t = d.getTime();
      if (t <= today.getTime()) {
        if (idx % 3 !== 0) {
          const v = Math.round(40 + Math.random() * (220 - 40));
          map.set(t, v / 1000);
        }
      }
    });
    return map;
  }

  _datesInRange() {
    this._ensureDefaults();
    const dates = [];
    const cur = new Date(this._startDate);
    while (cur.getTime() <= this._endDate.getTime()) {
      dates.push(new Date(cur.getFullYear(), cur.getMonth(), cur.getDate()));
      cur.setDate(cur.getDate() + 1);
    }
    return dates;
  }

  // ====== Parsing payload padre ======
  _parseDataset(v) {
    let obj = null;
    if (v == null) return null;
    if (typeof v === 'string') {
      try { obj = JSON.parse(v); } catch (e) { return null; }
    } else { obj = v; }

    const rows = Array.isArray(obj?.Consumi) ? obj.Consumi : [];
    if (!rows.length) return [];

    // Dedupe per giorno mantenendo (eventualmente) la lettura con valore più alto
    const acc = new Map(); // key: time(ms) -> { date, value, meterSerialNumber?, readingType?, ciu? }
    for (const r of rows) {
      const d = this._coerceToMidnight(r?.data);
      const value = Number(r?.valore);
      if (!d || !isFinite(value)) continue;
      const t = d.getTime();

      const next = {
        date: new Date(t),
        value,
        meterSerialNumber: r?.meterSerialNumber ?? null,
        readingType: r?.readingType ?? null,
        ciu: r?.ciu ?? r?.Ciu ?? null
      };
      const prev = acc.get(t);
      if (!prev || value > prev.value) acc.set(t, next);
    }

    return [...acc.values()].sort((a, b) => a.date - b.date);
  }

  _buildSeries() {
    this._ensureDefaults();
    if (this._externalSeries && this._externalSeries.length) {
      return this._externalSeries.filter(d => d.date >= this._startDate && d.date <= this._endDate);
    }
    if (!this.mockData) return [];

    const candidate = this._datesInRange();
    const raw = this._generateMockRaw(candidate);
    const series = [];
    candidate.forEach((date) => {
      const key = date.getTime();
      if (raw.has(key)) {
        series.push({ date, value: raw.get(key), meterSerialNumber: null, readingType: null, ciu: null });
      }
    });
    return series;
  }

  connectedCallback() { 
    this._ensureDefaults();
    this.mockData = this._toBool(this.mockData, true);
  }
  disconnectedCallback() { if (this.resizeObserver) this.resizeObserver.disconnect(); }

  renderedCallback() {
    if (this.d3Initialized) return;
    loadScript(this, D3 + '/d3.v7.min.js')
      .then(() => {
        this.d3Initialized = true;
        this.initChart();
        this.updateChart();
        this.initResizeObserver();
      })
      .catch(err => console.error('Errore caricamento D3:', err));
  }

  get container() { return this.template.querySelector('.chart-container'); }

  initChart() {
    const d3 = window.d3;
    const el = this.container;
    el.innerHTML = '';

    const width = el.clientWidth || 600;

    this.svg = d3.select(el).append('svg')
      .attr('width', width)
      .attr('height', this.height);

    this.chartG = this.svg.append('g')
      .attr('transform', `translate(${this.margin.left}, ${this.margin.top})`);

    this.xAxisG = this.chartG.append('g').attr('class', 'x-axis');
    this.yAxisG = this.chartG.append('g').attr('class', 'y-axis');
    this.barsG  = this.chartG.append('g').attr('class', 'bars');

    // Tooltip SVG
    this.tooltipG = this.chartG.append('g')
      .attr('class', 'tooltip')
      .style('pointer-events', 'none')
      .style('display', 'none');

    this.tooltipRect = this.tooltipG.append('rect')
      .attr('rx', 6).attr('ry', 6)
      .attr('fill', 'var(--aqp-tooltip-bg, rgba(15,45,65,.95))');

    this.tooltipTextDate = this.tooltipG.append('text')
      .attr('x', 0).attr('y', 0)
      .attr('font-size', 12)
      .attr('font-weight', '600')
      .attr('fill', 'var(--aqp-tooltip-accent, #A7D8F5)');

    this.tooltipTextVal = this.tooltipG.append('text')
      .attr('x', 0).attr('y', 0)
      .attr('font-size', 12)
      .attr('fill', 'var(--aqp-tooltip-text, #FFFFFF)');

    this.tooltipTextMatricola = this.tooltipG.append('text')
      .attr('x', 0).attr('y', 0)
      .attr('font-size', 12)
      .attr('fill', 'var(--aqp-tooltip-text, #FFFFFF)');

    this.tooltipTextTipo = this.tooltipG.append('text')
      .attr('x', 0).attr('y', 0)
      .attr('font-size', 12)
      .attr('fill', 'var(--aqp-tooltip-text, #FFFFFF)');

    // this.tooltipTextPod = this.tooltipG.append('text')
    //   .attr('x', 0).attr('y', 0)
    //   .attr('font-size', 12)
    //   .attr('fill', 'var(--aqp-tooltip-text, #FFFFFF)');
  }

  updateChart(animate = false) {
    const d3 = window.d3;
    const data = this._buildSeries();

    const el = this.container;
    const width = el.clientWidth || 600;

    // Etichette inclinate SEMPRE
    const rotateLabels = true;
    const bottomMargin = rotateLabels ? 68 : 36;

    const innerWidth  = Math.max(100, width - this.margin.left - this.margin.right);
    const innerHeight = Math.max(80,  this.height - this.margin.top - bottomMargin);

    // Scale
    const x = d3.scaleBand()
      .domain(data.map(d => d.date))
      .range([0, innerWidth])
      .padding(0.2);

    const maxY = d3.max(data, d => d.value) || 0;
    const yTop = maxY > 0 ? maxY * 1.1 : 1;
    const y = d3.scaleLinear()
      .domain([0, yTop])
      .range([innerHeight, 0]);

    this.svg.attr('width', width).attr('height', this.height);

    // Ticks X
    const labels = data.map(d => d.date);
    const minLabelPx = 22;
    const estPxPerTick = innerWidth / Math.max(1, labels.length);
    const step = Math.max(1, Math.ceil(minLabelPx / Math.max(1, estPxPerTick)));
    const tickValues = labels.length
      ? labels.filter((_, i) => i % step === 0 || i === labels.length - 1)
      : [];

    const xAxis = d3.axisBottom(x)
      .tickValues(tickValues)
      .tickFormat(d => this._fmt(d));

    const yAxis = d3.axisLeft(y).ticks(6).tickFormat(d => `${d} ${this.labels.unitM3}`);

    this.xAxisG.attr('transform', `translate(0, ${innerHeight})`).call(xAxis);

    this.xAxisG.selectAll('text')
      .attr('transform', 'rotate(-45)')
      .style('text-anchor', 'end')
      .attr('dx', '-0.5em')
      .attr('dy', '0.4em');

    this.yAxisG.attr('transform', 'translate(0,0)').call(yAxis);

    // Grid Y
    this.chartG.selectAll('.y-grid').remove();
    this.chartG.append('g')
      .attr('class', 'y-grid')
      .call(d3.axisLeft(y).ticks(6).tickSize(-innerWidth).tickFormat(''))
      .selectAll('line').attr('stroke-opacity', 0.15);

    // Stato "vuoto"
    this.chartG.selectAll('.empty-msg').remove();
    if (data.length === 0) {
      this.barsG.selectAll('rect').remove();

      const emptyMsg = this.mockData
        ? this.labels.emptyMock
        : this.labels.emptyNoData;

      this.chartG.append('g')
        .attr('class', 'empty-msg')
        .append('text')
        .attr('x', innerWidth / 2)
        .attr('y', innerHeight / 2)
        .attr('text-anchor', 'middle')
        .attr('fill', 'var(--aqp-axis-text, #3F5368)')
        .text(emptyMsg);
      return;
    }

    // --- JOIN barre ---
    const barsSel = this.barsG
      .attr('transform', 'translate(0,0)')
      .selectAll('rect')
      .data(data, d => d.date.getTime())
      .join(
        enter => enter.append('rect')
          .attr('x', d => x(d.date))
          .attr('y', y(0))
          .attr('width', x.bandwidth())
          .attr('height', innerHeight - y(0))
          .attr('rx', 4).attr('ry', 4)
          .attr('fill', 'var(--aqp-bar, #29A3D9)')
          .call(enter => enter.transition().duration(animate ? 350 : 0)
            .attr('y', d => y(d.value))
            .attr('height', d => innerHeight - y(d.value))
          ),
        update => update
          .call(update => update.transition().duration(animate ? 350 : 0)
            .attr('x', d => x(d.date))
            .attr('y', d => y(d.value))
            .attr('width', x.bandwidth())
            .attr('height', d => innerHeight - y(d.value))
          ),
        exit => exit
          .call(exit => exit.transition().duration(animate ? 200 : 0)
            .attr('y', y(0))
            .attr('height', innerHeight - y(0))
          )
          .remove()
      );

    // <title> accessibilità (con metadati)
    barsSel.selectAll('title')
      .data(d => [d])
      .join('title')
      .text(d => {
        const ms = d.meterSerialNumber ?? '-';
        const rt = d.readingType ?? '-';
        // const pod = d.ciu ?? '-';
        return `${this._fmt(d.date)}: ${d.value} ${this.labels.unitM3}\n${this.labels.meterSerial} ${ms}\n${this.labels.readingType} ${rt}`;
        // return `${this._fmt(d.date)}: ${d.value} ${this.labels.unitM3}\n${this.labels.meterSerial} ${ms}\n${this.labels.readingType} ${rt}\n${this.labels.pod} ${pod}`;
      });

    // Tooltip custom
    const showOrMove = (d) => {
      const padding = 8;
      const lineH = 16;

      const ms = d.meterSerialNumber ?? '-';
      const rt = d.readingType ?? '-';
      // const pod = d.ciu ?? '-';

      this.tooltipTextDate.text(this._fmt(d.date));
      this.tooltipTextVal.text(`${d.value} ${this.labels.unitM3}`);
      this.tooltipTextMatricola.text(`${this.labels.meterSerial} ${ms}`);
      this.tooltipTextTipo.text(`${this.labels.readingType} ${rt}`);
      // this.tooltipTextPod.text(`${this.labels.pod} ${pod}`);

      // posizioni verticali
      this.tooltipTextDate.attr('x', padding).attr('y', padding + 12);
      this.tooltipTextVal.attr('x', padding).attr('y', padding + 12 + lineH);
      this.tooltipTextMatricola.attr('x', padding).attr('y', padding + 12 + lineH * 2);
      this.tooltipTextTipo.attr('x', padding).attr('y', padding + 12 + lineH * 3);
      // this.tooltipTextPod.attr('x', padding).attr('y', padding + 12 + lineH * 4);

      // larghezza/altezza box
      const w = Math.max(
        this.tooltipTextDate.node().getBBox().width,
        this.tooltipTextVal.node().getBBox().width,
        this.tooltipTextMatricola.node().getBBox().width,
        this.tooltipTextTipo.node().getBBox().width
        // this.tooltipTextPod.node().getBBox().width
      ) + padding * 2;
      const boxH = padding * 2 + (12 /*prima riga*/ + lineH * 3);
      // const boxH = padding * 2 + (12 /*prima riga*/ + lineH * 4);

      this.tooltipRect.attr('width', w).attr('height', boxH);

      const barCenterX = x(d.date) + x.bandwidth() / 2;
      const barTopY = y(d.value);
      let posX = barCenterX - w / 2;
      let posY = barTopY - (boxH + 8);

      if (posX < 0) posX = 0;
      if (posX + w > innerWidth) posX = innerWidth - w;
      if (posY < 0) posY = barTopY + 8;

      this.tooltipG.attr('transform', `translate(${posX},${posY})`).style('display', null);
    };

    const hide = () => this.tooltipG.style('display', 'none');

    barsSel
      .attr('tabindex', 0)
      .on('pointerenter', (e, d) => {
        window.d3.select(e.currentTarget).attr('fill', 'var(--aqp-bar-hover, #0F6FA6)');
        showOrMove(d);
      })
      .on('pointermove', (e, d) => showOrMove(d))
      .on('pointerleave', (e) => {
        window.d3.select(e.currentTarget).attr('fill', 'var(--aqp-bar, #29A3D9)');
        hide();
      })
      .on('focus', (e, d) => {
        window.d3.select(e.currentTarget).attr('fill', 'var(--aqp-bar-hover, #0F6FA6)');
        showOrMove(d);
      })
      .on('blur', () => {
        window.d3.selectAll('rect', this.barsG).attr('fill', 'var(--aqp-bar, #29A3D9)');
        hide();
      })
      // click/tap: mostra il tooltip (utile su mobile)
      .on('click', (e, d) => showOrMove(d));

    hide();
  }

  initResizeObserver() {
    const el = this.container;
    if (!el) return;
    this.resizeObserver = new ResizeObserver(() => {
      if (this.d3Initialized) this.updateChart(false);
    });
    this.resizeObserver.observe(el);
  }

  _refreshIfReady() {
    if (this.d3Initialized) this.updateChart(false);
  }
}