# Weather Intelligence

An interactive verification dashboard for Elsa Svärdström’s bachelor’s thesis in statistics at Uppsala University, fall 2025. It compares archived SMHI and MET Norway forecasts (labelled YR in the thesis) with hourly observations at 13 Swedish stations from 12 November 2025, 18:00 UTC to 12 December 2025, 17:00 UTC.

- **Overview** summarizes the network and equal-weight mean station MAE.
- **Forecast Accuracy** compares bias, MAE, RMSE and hit rate across stations. Choose the archive calculation or the reported thesis values.
- **Station Explorer** links a Leaflet station map to local coverage and performance. The station selector also works with the keyboard.
- **Time Series** shows observed and forecast values, with UTC date filters, a chart range selector, individual series controls and CSV export.
- **Statistical Analysis** covers paired Diebold–Mariano tests, absolute and squared loss, the thesis’s detectability threshold, and a downloadable audit.

**[Open the live dashboard](https://elsasvardstrom.github.io/weather-intelligence/)** · [Read the bachelor’s thesis](Bachelor%27s%20Thesis.pdf) · [Download the verification CSV](dashboard/public/verification.csv)

![Desktop overview with a station-level accuracy chart and a map of Sweden](docs/images/overview.png)

| Forecast accuracy | Hourly time series |
| --- | --- |
| ![Wind speed accuracy on a desktop](docs/images/forecast-accuracy.png) | ![Hourly station forecasts and observations on mobile](docs/images/time-series-mobile.png) |

## Research findings

- **Temperature.** The thesis reports mean station MAE of **0.845 °C for SMHI** and **0.854 °C for Yr**. Performance differed markedly between stations.
- **Wind speed.** The thesis reports mean station MAE of **1.587 m/s for SMHI** and **1.492 m/s for Yr**. Yr had lower MAE at each of the three mountain stations.
- **Statistical evidence.** At the nominal 5% threshold, the thesis reports a significant difference in absolute loss at **2 of 13 stations for temperature** and **10 of 13 for wind speed**. The tests use unadjusted p-values. These results describe the selected stations and study period.

The dashboard shows the results as printed in the thesis by default. Choose **Recomputed from archive** to explore the independently aligned and recalculated values.

## Technical implementation

React and TypeScript render the interface, Recharts handles the comparison charts and hourly series, and Leaflet renders the station map. Vite builds the static site for the `/weather-intelligence/` path. The browser loads precomputed JSON and applies filters locally. The GitHub Actions workflow tests the study data, type-checks the app, builds it and deploys `dashboard/dist` to GitHub Pages.

## Run locally

Install Node.js 22.12 or newer. From the repository root, run:

```sh
cd dashboard
npm ci
npm test
npm run dev
```

Open the URL printed by Vite, including the `/weather-intelligence/` path. To test the production build, run `npm run build` and then `npm run preview`. The project uses React, TypeScript, Vite, Recharts and Leaflet. All study data are served as static files. The map requests basemap tiles from OpenStreetMap when connected to the internet.

## Repository structure

| Path | Contents |
| --- | --- |
| `dashboard/` | Application, public study data, tests and reproduction scripts |
| `data/` | Source datasets, archived analysis, and earlier collection snapshots |
| `docs/images/` | Dashboard screenshots |
| [Bachelor's Thesis.pdf](Bachelor%27s%20Thesis.pdf) | Original thesis |
| `.github/workflows/weather-pages.yml` | GitHub Pages build and deployment |

The original collection scripts remain at the repository root. The historical R analysis is preserved as `data/exarb_code.R`. It contains machine-specific paths from the study. The dashboard’s separate reproduction script runs from a fresh checkout.

## Data and reproducibility

The supplied ZIP contains 17,831 entries including Git metadata, a Python environment, cache files, spreadsheets, analysis scripts and figures. Preparation used two consolidated forecast CSVs and 13 station observation CSVs. The 15 input CSVs and the final R analysis were copied from the source archive. The original thesis PDF already in the repository matches the supplied PDF byte for byte. The source archive itself remains separate.

- `dashboard/public/study.json` contains 720 UTC timestamps, station metadata, paired series and results. Series triplets are ordered as observation, SMHI, MET Norway. Null values preserve data gaps.
- `dashboard/scripts/stations.tsv` and `dashboard/scripts/thesis-results.tsv` transcribe metadata and station results from the thesis. Tables 1–10 are on PDF pages 25, 27–29 and 32–36. Station metadata come from Table 11 on PDF page 47.
- `dashboard/public/verification.csv` aligns printed and recomputed values by station and variable. The `.thesis` columns are printed values. The `.computed` columns are recalculations. A blank thesis MDE means the thesis did not tabulate it.
- `dashboard/scripts/prepare.R` rebuilds both static files with R packages `forecast`, `sandwich` and `jsonlite`. Run it from the dashboard folder against the archived CSVs checked into `data/`.

```sh
cd dashboard
Rscript scripts/prepare.R ../data
npm test
```

Source SHA-256 checksums.

| File | SHA-256 |
| --- | --- |
| weather-study.zip | `139a39905f44fad2f03e96a03c4dc8ad94f57572459c4e5dd0ee47b29b4f5b27` |
| Bachelor's Thesis.pdf | `ef373b687423ace76baa4587850ac14dad76774a7c58f5cbdc168a86b149ae4f` |

### Reproduction results

Each provider archive has 9,360 unique station-hours. Both providers have six missing forecast hours per station for each variable. Stockholm Bromma has three missing temperature and four missing wind observations. Uppsala has five missing wind observations. Metrics and inference use hours where the observation and both forecasts are available for the selected variable. This gives 9,279 temperature triplets and 9,273 wind triplets. The observation exports have swapped wind headers. As in the archive’s R analysis, the speed is taken from `Vindriktning`. The Vinga export includes a separate quality-code column.

| Quantity | Matches at the precision printed in the thesis |
| --- | ---: |
| MAE | 52 / 52 |
| RMSE | 52 / 52 |
| Bias | 45 / 52 |
| Hit rate with the dashboard’s inclusive tolerance | 28 / 52 |
| DM statistic | 51 / 52 |
| DM p-value | 48 / 52 |
| Signed mean absolute-loss difference | 12 / 12 |
| MDE | 11 / 12 |

The archive’s direct floating-point calculation `abs(error) <= 2` reproduces all 52 reported hit rates. It can exclude values mathematically on the boundary. The dashboard’s recomputed version includes them using a tolerance of 10⁻¹². The largest difference from a printed hit rate is about 0.316 percentage points. For example, MET Norway’s Haparanda wind bias is about 1.666 m/s in the archive versus 1.670 m/s in the thesis.

The recomputed DM test follows the archived calls to `forecast::dm.test`, with a two-sided test, h = 24, loss power 1 or 2, the default ACF estimator and the small-sample correction used by the package. The thesis text describes HAC variance estimation. The archived R applies Bartlett Newey–West with lag 23 separately to the MDE for absolute loss. MDE here means 1.96 times the HAC standard error, following the thesis convention. The observed loss difference is SMHI minus MET Norway. Negative values favour SMHI. The reproduction retains nominal p-values across stations and loss functions. A 30-day sample, station selection, possible dependence across stations, the missingness assumption and local exposure limit generalizability.

## Data attribution and licensing

- **SMHI** forecasts and station observations were drawn from SMHI's forecast and open observation services. The dashboard credits SMHI and discloses that data were aligned, reformatted and analyzed. [SMHI Open Data terms, CC BY 4.0](https://www.smhi.se/data/om-smhis-data/villkor-for-anvandning)
- **MET Norway** point forecasts came from the Locationforecast 2.0 API. This is an independent derived research display. The dashboard credits MET Norway. Yr identifies the forecast source as named in the thesis. No provider logos are included. [MET Weather API terms](https://api.met.no/doc/TermsOfService) · [Yr data policy](https://developer.yr.no/doc/License/)
- **OpenStreetMap** tiles are requested on demand with attribution. No offline tile cache is included. [Tile usage policy](https://operations.osmfoundation.org/policies/tiles/) · [OpenStreetMap copyright](https://www.openstreetmap.org/copyright)
- The PDF is cited as the source of the thesis tables and remains separate. The weather data licence does not grant a licence to the PDF or the application code.

The selected inputs and release files were checked for common secret patterns. The app requires no API key, account or environment file. The original archive, embedded history, virtual environment and SQLite cache are outside the published app.
