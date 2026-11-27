import { cloneElement, useCallback, useEffect, useId, useMemo, useState, type ReactElement, type ReactNode } from 'react';
import { createRoot } from 'react-dom/client';
import {
  Bar, BarChart, Brush, CartesianGrid, Legend, Line, LineChart, ReferenceLine,
  ResponsiveContainer, Tooltip, XAxis, YAxis,
} from 'recharts';
import StationMap from './StationMap';
import {
  colors, downloadCsv, environments, fmt, metrics, names, variableNames,
  type Metric, type Source, type Study, type Variable,
} from './study';
import './style.css';

const pages = [
  ['overview', 'Overview'], ['accuracy', 'Forecast Accuracy'], ['stations', 'Station Explorer'],
  ['series', 'Time Series'], ['statistics', 'Statistical Analysis'],
] as const;
type Page = typeof pages[number][0];
const pageFromHash = (): Page => pages.find(([id]) => '#' + id === location.hash)?.[0] ?? 'overview';
const providers = ['smhi', 'yr'] as const;
const sources = ['observed', ...providers] as const;
const fullPeriod = '12 Nov – 12 Dec 2025';

function Field({ title, children }: { title: string; children: ReactElement<{ id?: string }> }) {
  const id = useId();
  return <div className="field"><label htmlFor={id}>{title}</label>{cloneElement(children, { id })}</div>;
}
function Card({ title, subtitle, children }: { title: string; subtitle?: string; children: ReactNode }) {
  return <section className="card"><h2>{title}</h2>{subtitle && <p className="sub">{subtitle}</p>}{children}</section>;
}
function Table({ headers, rows }: { headers: string[]; rows: ReactNode[][] }) {
  return <div className="table-scroll" tabIndex={0} role="region" aria-label="Scrollable results table"><table>
    <thead><tr>{headers.map(h => <th key={h} scope="col">{h}</th>)}</tr></thead>
    <tbody>{rows.map((row, i) => <tr key={i}>{row.map((cell, j) =>
      j === 0 ? <th key={j} scope="row">{cell}</th> : <td key={j}>{cell}</td>,
    )}</tr>)}</tbody>
  </table></div>;
}
function App({ study }: { study: Study }) {
  const [page, setPage] = useState(pageFromHash);
  const [variable, setVariable] = useState<Variable>('temperature');
  const [environment, setEnvironment] = useState('All environments');
  const [stationId, setStationId] = useState(188850);
  const [metric, setMetric] = useState<Metric>('MAE');
  const [dataset, setDataset] = useState<'results' | 'reference'>('reference');
  const [loss, setLoss] = useState<1 | 2>(1);
  const [start, setStart] = useState('2025-11-12');
  const [end, setEnd] = useState('2025-12-12');
  const [visible, setVisible] = useState<Source[]>([...sources]);

  useEffect(() => {
    const handle = () => { setPage(pageFromHash()); window.scrollTo(0, 0); };
    window.addEventListener('hashchange', handle);
    return () => window.removeEventListener('hashchange', handle);
  }, []);
  const stations = useMemo(() => study.stations.filter(s =>
    environment === 'All environments' || s.environment === environment,
  ), [study, environment]);
  const station = stations.find(s => s.id === stationId) ?? stations[0];
  const selectStation = useCallback((id: number) => setStationId(id), []);
  const results = stations.map(s => ({
    ...study[dataset].find(r => r.id === s.id && r.variable === variable)!, name: s.name,
  }));
  const series = useMemo(() => {
    const points = study.hours.map((time, i) => {
      const [observed, smhi, yr] = study.series[station.id][variable][i];
      return { time, observed, smhi, yr };
    });
    return points.filter(p => p.time.slice(0, 10) >= start && p.time.slice(0, 10) <= end);
  }, [study, station.id, variable, start, end]);
  const unit = variable === 'temperature' ? '°C' : 'm/s';
  const metricUnit = metric === 'Hit' ? '%' : unit;
  const selected = results.find(r => r.id === station.id)!;
  const meanMae = (provider: 'smhi' | 'yr') =>
    results.reduce((sum, r) => sum + r[`${provider}MAE`], 0) / results.length;
  const datasetFilter = <Field title="Results source"><select value={dataset} onChange={e => setDataset(e.target.value as typeof dataset)}>
    <option value="reference">Reported in thesis</option><option value="results">Recomputed from archive</option>
  </select></Field>;
  const stationFilter = <Field title="Station"><select value={station.id} onChange={e => selectStation(Number(e.target.value))}>
    {stations.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
  </select></Field>;
  const chartRows = results.map(r => ({ name: r.name, smhi: r[`smhi${metric}`], yr: r[`yr${metric}`] }));
  const accuracyChart = <div className="chart"><ResponsiveContainer width="100%" height={chartRows.length * 36 + 58}>
    <BarChart data={chartRows} layout="vertical" margin={{ right: 29, top: 6, bottom: 8 }}>
      <CartesianGrid horizontal={false} stroke="#e9edf3" />
      <XAxis type="number" unit={metric === 'Hit' ? '%' : ''} domain={metric === 'Hit' ? [0, 100] : metric === 'Bias' ? [min => Math.min(0, min), max => Math.max(0, max)] : [0, 'auto']} tick={{ fontSize: 12 }} />
      <YAxis type="category" dataKey="name" width={117} tick={{ fontSize: 11 }} interval={0} />
      <Tooltip formatter={(v, name) => [`${fmt(Number(v), metric === 'Hit' ? 1 : 3)} ${metricUnit}`, name]} />
      <Legend /><ReferenceLine x={0} stroke="#9ba6b9" />
      {providers.map(p => <Bar key={p} dataKey={p} name={names[p]} fill={colors[p]} barSize={9} radius={2} />)}
    </BarChart>
  </ResponsiveContainer></div>;

  const map = <StationMap stations={stations} selected={station.id} onSelect={selectStation} />;
  const title = pages.find(([id]) => id === page)![1];

  return <>
    <a className="skip" href="#content" onClick={e => { e.preventDefault(); document.getElementById('content')?.focus(); }}>Skip to content</a>
    <aside className="sidebar">
      <a className="brand" href="#overview"><span className="brand-icon" aria-hidden="true">≈</span><span>Weather<br />Intelligence</span></a>
      <nav aria-label="Dashboard">{pages.map(([id, label], index) => <a href={`#${id}`} key={id}
        aria-current={id === page ? 'page' : undefined}><span aria-hidden="true">{['◫','▥','⊙','∿','≋'][index]}</span>{label}</a>)}</nav>
      <div className="side-foot">Elsa Svärdström<br /><span>Uppsala University · Statistics</span></div>
    </aside>
    <main id="content" tabIndex={-1}>
      <header className={`hero ${page === 'overview' ? 'overview' : ''}`}>
        <div><p className="eyebrow">SWEDISH FORECAST VERIFICATION</p>
        <h1>{page === 'overview' ? 'Weather Intelligence' : title}</h1>
        <p>{page === 'overview' ? 'How closely did SMHI and Yr forecasts match hourly observations across Sweden?' :
          ({ accuracy: 'Compare forecast errors by station, environment and weather variable.',
             stations: 'Explore the locations and local performance of the study stations.',
             series: 'Inspect hourly forecasts and observations throughout the study.',
             statistics: 'Compare paired forecast losses and audit the thesis results.' })[page]}</p></div>
        <span className="period">{fullPeriod} · UTC</span>
      </header>
      <div className="filters">
        <Field title="Weather variable"><select value={variable} onChange={e => setVariable(e.target.value as Variable)}>
          {Object.entries(variableNames).map(([id, label]) => <option key={id} value={id}>{label}</option>)}
        </select></Field>
        <Field title="Environment"><select value={environment} onChange={e => setEnvironment(e.target.value)}>
          {['All environments', ...Object.keys(environments)].map(e => <option key={e}>{e}</option>)}
        </select></Field>
        {page === 'series' || page === 'stations' ? stationFilter : null}
        {page !== 'series' ? datasetFilter : null}
        {(page === 'accuracy' || page === 'overview') && <Field title="Chart metric"><select value={metric} onChange={e => setMetric(e.target.value as Metric)}>
          {Object.entries(metrics).map(([key, label]) => <option key={key} value={key}>{key === 'Hit' ? label : key + ' · ' + label}</option>)}
        </select></Field>}
      </div>
      {page === 'overview' && <>
        <div className="kpis">
          <div><span>Stations in selection</span><strong>{stations.length}<small> / {study.stations.length}</small></strong></div>
          <div><span>Study duration</span><strong>{study.hours.length / 24}<small> days</small></strong></div>
          {providers.map(p => <div key={p}><span style={{ color: colors[p] }}>{names[p]} · Mean station MAE</span>
            <strong>{fmt(meanMae(p))}<small> {unit}</small></strong></div>)}
        </div>
        <div className="grid">
          <Card title="Forecast accuracy by station" subtitle={`${metrics[metric]} · ${metricUnit} · hourly verification`}>{accuracyChart}</Card>
          <Card title="Study network" subtitle="Select a station on the map or in Station Explorer.">
            {map}
            <div className="map-selection"><strong>{station.name}</strong><span>{station.environment}</span><a href="#stations">Station Explorer</a></div>
          </Card>
        </div>
        <Card title="Study findings" subtitle="Based on the full study period and all 13 stations.">
          <p>Average temperature MAE was similar for the two services. Yr / MET Norway had lower wind-speed MAE at all three mountain stations. Station-level performance varied across the study network.</p>
        </Card>
      </>}
      {page === 'accuracy' && <>
        <Card title={metrics[metric]} subtitle={metric === 'Hit' ? `Share of errors within ±2 ${unit}. Higher is better.` :
          metric === 'Bias' ? `Forecast minus observation (${unit}). Values closer to zero have less signed bias.` :
          `Errors in ${unit}. Lower is better.`}>{accuracyChart}</Card>
        <Card title="Station metrics" subtitle="Complete study period. Each cell shows SMHI / Yr.">
          <Table headers={['Station','Environment','Bias','MAE','RMSE','Hit rate']} rows={results.map(r => [
            r.name, stations.find(s => s.id === r.id)!.environment,
            ...(['Bias','MAE','RMSE','Hit'] as const).map(m => providers.map(p =>
              fmt(r[`${p}${m}`], m === 'Hit' ? 1 : 3) + (m === 'Hit' ? '%' : ''),
            ).join(' / ')),
          ])} />
        </Card>
      </>}
      {page === 'stations' && <div className="grid">
        <Card title="Station map">{map}<ul className="map-legend">{Object.entries(environments).map(([name, color]) =>
          <li key={name}><i style={{ background: color }} />{name}</li>)}</ul></Card>
        <Card title={station.name} subtitle={station.environment}>
          <dl className="station-detail"><div><dt>Station ID</dt><dd>{station.id}</dd></div>
            <div><dt>Elevation</dt><dd>{fmt(station.elevation, 2)} m</dd></div>
            <div><dt>Coordinates</dt><dd>{fmt(station.lat, 4)}° N, {fmt(station.lon, 4)}° E</dd></div>
            <div><dt>Complete hourly triplets</dt><dd>{study.results.find(r => r.id === station.id && r.variable === variable)?.n} / 720</dd></div>
          </dl>
          <Table headers={['Provider', `MAE (${unit})`, 'Hit rate']} rows={providers.map(p =>
            [names[p], fmt(selected[`${p}MAE`]), fmt(selected[`${p}Hit`], 1) + '%'],
          )} />
          <a className="button" href="#series">View station time series</a>
        </Card>
      </div>}
      {page === 'series' && <Card title={`${station.name} · ${variableNames[variable]}`}
        subtitle="Hourly UTC. Missing values appear as gaps. Drag the range selector to zoom.">
        <div className="series-controls">
          <Field title="From (UTC)"><input type="date" min="2025-11-12" max={end} value={start}
            onChange={e => setStart(e.target.value || '2025-11-12')} /></Field>
          <Field title="Through (UTC)"><input type="date" min={start} max="2025-12-12" value={end}
            onChange={e => setEnd(e.target.value || '2025-12-12')} /></Field>
          <button onClick={() => { setStart('2025-11-12'); setEnd('2025-12-12'); }}>Reset dates</button>
          <button disabled={!series.length} onClick={() => downloadCsv(`${station.id}-${variable}.csv`, [
            ['timestamp_utc', `observed (${unit})`, `SMHI (${unit})`, `MET Norway (${unit})`],
            ...series.map(row => [row.time, row.observed, row.smhi, row.yr]),
          ])}>Download selected dates as CSV</button>
        </div>
        <fieldset className="toggles"><legend>Show series</legend>{sources.map(p =>
          <label key={p} style={{ color: colors[p] }}><input type="checkbox" checked={visible.includes(p)}
            disabled={visible.length === 1 && visible.includes(p)}
            onChange={e => setVisible(previous => e.target.checked ? [...previous, p] : previous.filter(x => x !== p))} /> {names[p]}</label>,
        )}</fieldset>
        {series.length ? <div className="chart"><ResponsiveContainer width="100%" height={390}>
          <LineChart data={series} key={`${station.id}${start}${end}`} margin={{ right: 24, top: 15, bottom: 8 }}>
            <CartesianGrid stroke="#e9edf3" vertical={false} />
            <XAxis dataKey="time" ticks={undefined} minTickGap={38} tickFormatter={t => t.slice(5,10)}
              tick={{ fontSize: 11 }} />
            <YAxis unit={` ${unit}`} width={65} domain={['auto','auto']} tick={{ fontSize: 11 }} />
            <Tooltip labelFormatter={t => String(t).replace('T', ' ').slice(0,16) + ' UTC'} />
            {visible.map(p => <Line key={p} dataKey={p} name={names[p]} stroke={colors[p]}
              strokeWidth={p === 'observed' ? 2 : 1.5} dot={false} isAnimationActive={false} />)}
            {series.length > 1 && <Brush dataKey="time" height={26} tickFormatter={t => t.slice(5,10)} />}
          </LineChart>
        </ResponsiveContainer></div> : <p role="status">No hourly data for this date range.</p>}
      </Card>}
      {page === 'statistics' && <>
        <Card title="Diebold–Mariano test" subtitle="Station-level, two-sided tests over the full study period. Nominal threshold α = 0.05.">
          <div className="series-controls"><Field title="Loss function"><select value={loss} onChange={e => setLoss(Number(e.target.value) as 1 | 2)}>
            <option value={1}>Absolute error (L1)</option><option value={2}>Squared error (L2)</option>
          </select></Field>
          <a className="button" href={import.meta.env.BASE_URL + 'verification.csv'} download>Download verification CSV</a></div>
          <Table headers={['Station','DM statistic','p-value','Result at 5%']} rows={results.map(r => {
            const dm = loss === 1 ? r.dm1 : r.dm2;
            const p = loss === 1 ? r.p1 : r.p2;
            return [r.name, fmt(dm,4), dataset === 'reference' && p === 0 ? '0 (rounded)' : p < .0001 ? '< 0.0001' : fmt(p,4),
              p >= .05 ? 'Inconclusive' : dm < 0 ? 'Lower loss for SMHI' : 'Lower loss for Yr'];
          })} />
        </Card>
        <Card title="Detectability of absolute-loss differences" subtitle={`Δ = SMHI MAE − Yr MAE, in ${unit}. MDE follows the thesis convention.`}>
          <Table headers={['Station','Δ MAE','MDE','|Δ| > MDE']} rows={results.map(r =>
            [r.name, fmt(r.delta), fmt(r.mde), r.delta == null || r.mde == null ? 'Unreported' : Math.abs(r.delta) > r.mde ? 'Yes' : 'No'],
          )} />
          <p>The MDE column uses a two-sided 95% normal critical value times the Newey–West standard error. It is a detectability threshold under the thesis definition. The column does not estimate power at a specified alternative.</p>
        </Card>
      </>}
      <details className="method" open={page === 'statistics' ? true : undefined}>
        <summary>Methodology, verification and limitations</summary>
        <p>Elsa Svärdström, Uppsala University, Bachelor’s thesis in statistics (Fall 2025), <em>Jämförelse av SMHI:s och YR:s 24-timmarsprognoser för temperatur och vindhastighet</em>. Station metadata follow Table 11. Reported results come from Tables 1–10.</p>
        <p>Forecasts were collected in daily 24-hour windows starting at 18:00 UTC. The archive pairs forecast and observation by station and valid UTC hour. Metrics use only hours with all three values. Missing observations and forecast hours remain missing in the time-series view. Hit rate includes the ±2 boundary, with a numerical tolerance of 10⁻¹².</p>
        <p>All station MAE and RMSE values agree with the thesis at its published precision. The archive’s direct floating-point comparison reproduces all 52 reported hit rates. The recomputed version includes exact-boundary hits and differs from 24 printed hit rates by up to 0.316 percentage points. Some bias and inferential entries also differ. The verification CSV records both versions. Recomputed inference uses the archived R implementation: forecast::dm.test with h = 24 and default ACF variance, and a separate Bartlett Newey–West estimate with lag 23 for MDE. The thesis text describes HAC for both.</p>
        <p>The study covers 30 late-autumn and early-winter days at selected Swedish stations. Weather, model versions, geography, site exposure and missing-data patterns limit generalization. The tests are exploratory and use unadjusted p-values across stations and loss functions. An inconclusive result does not establish equivalence.</p>
      </details>
      <footer>Derived historical study data. Sources <a href="https://www.smhi.se/data/om-smhis-data/villkor-for-anvandning">SMHI</a> (forecasts and station observations) and <a href="https://api.met.no/doc/TermsOfService">MET Norway</a> (forecasts shown as Yr), <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>. Values were aligned, reformatted and analyzed for this dashboard.</footer>
    </main>
  </>;
}

function Root() {
  const [study, setStudy] = useState<Study>();
  const [failed, setFailed] = useState(false);
  useEffect(() => {
    fetch(import.meta.env.BASE_URL + 'study.json')
      .then(res => { if (!res.ok) throw new Error(String(res.status)); return res.json(); })
      .then(setStudy).catch(() => setFailed(true));
  }, []);
  if (study) return <App study={study} />;
  return <div className="loading"><h1>Weather Intelligence</h1><p role="status">{failed ?
    'The study data could not be loaded.' : 'Loading study data…'}</p>
    {failed && <button onClick={() => location.reload()}>Retry</button>}</div>;
}

createRoot(document.getElementById('root')!).render(<Root />);
