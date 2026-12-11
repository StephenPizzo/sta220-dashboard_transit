# Mercer County to Philadelphia Commute Dashboard

This dashboard helps current and prospective Mercer County residents decide which of Mercer
County's twelve municipalities offers the fastest and most affordable commute to Center City
Philadelphia, and whether taking the SEPTA Trenton Line beats driving.

**The dashboard.** Open the live dashboard at https://01a243cf-98ee-be2c-dd92-6d42d5e010f4.share.connect.posit.cloud/.

**The town, audience, and decision.**

| Item | Details |
|---|---|
| Town / County | Mercer County, New Jersey (all 12 municipalities) |
| Audience | Current or prospective Mercer County residents commuting to Philadelphia |
| Decision | Which municipality offers the fastest and most affordable Philadelphia commute, and whether taking the SEPTA train beats driving |

**Steps to run everything.**

1. In GitHub Desktop, click **Fetch origin**, then **Pull origin** (or download this repository as
   a ZIP), and double-click the `.Rproj` file in the root folder to open the project in RStudio.
2. Open `scripts/01_import.R` and run all of it 
   to process the raw files in `data/` and write `clean_mercer_master.csv` to both `data/` and
   `app/data/`.
3. Open `app/app.R` and click **Run App** in the top-right corner of the script editor (or run
   `shiny::runApp("app")` in the R Console).

## Where did the data come from?

| Source | Agency | Year | Date retrieved | Link |
|---|---|---|---|---|
| Municipal Boundaries of NJ (`njgin_municipal_boundaries.geojson`) | NJ Office of Information Technology, Office of GIS (NJGIN) | 2026 | 11/20/2026 | https://njogis-newjersey.opendata.arcgis.com/datasets/newjersey::municipal-boundaries-of-nj-hosted-3857/explore |
| SEPTA Trenton Line Schedule | Southeastern Pennsylvania Transportation Authority (SEPTA) | 2026 | 11/20/2026 | https://www.septa.org/schedules/TRE |
| SEPTA Regional Rail Fares | Southeastern Pennsylvania Transportation Authority (SEPTA) | 2026 | 11/20/2026 | https://www.septa.org/fares/ |
| SEPTA GTFS Trip Planning Data | Southeastern Pennsylvania Transportation Authority (SEPTA) | 2026 | 11/20/2026 | https://www3.septa.org/developer/ |
| Road Network Driving Times & Distances (`osrm`) | OpenStreetMap (OSM) / CRAN `osrm` | 2026 | 11/20/2026 | https://CRAN.R-project.org/package=osrm and https://www.openstreetmap.org/ |
| Standard Mileage Rate ($0.76/mile) | Internal Revenue Service (IRS) | 2026 | 11/20/2026 | https://www.irs.gov/tax-professionals/standard-mileage-rates |
| American Community Survey (ACS) Table B08303: Travel Time to Work | U.S. Census Bureau | 2020–2024 | 11/20/2026 | https://data.census.gov/table/ACSDT5Y2024.B08303?g=050XX00US34021 |

## Packages and Versions

R version: 4.6.1
shiny version: 1.15.0
tidyverse version: 2.0.0
sf version: 1.1.3
osrm version: 6.0.0


