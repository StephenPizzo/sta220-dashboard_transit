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

## Data Sources

All raw input files needed to reproduce this project are saved in `data/`:

SEPTA Regional Rail Schedule (GTFS `.txt` files): Southeastern Pennsylvania Transportation Authority, *Regional Rail GTFS Feed* (`data/septa_trips.txt`, `data/septa_stops.txt`, `data/septa_stop_times.txt`, `data/septa_calendar.txt`). Download [`gtfs_public.zip` directly from SEPTA](https://www3.septa.org/developer/gtfs_public.zip) or via [SEPTA GitHub Releases](https://github.com/septadev/GTFS/releases) (direct latest ZIP: [`gtfs_public.zip`](https://github.com/septadev/GTFS/releases/latest/download/gtfs_public.zip)). Unzip `gtfs_public.zip`, then unzip `google_rail.zip` inside it to access `trips.txt`, `stops.txt`, `stop_times.txt`, and `calendar.txt`.
Municipal Boundaries (GeoJSON): New Jersey Office of GIS (NJOGIS), *Municipal Boundaries of NJ, Hosted, 3424* (`data/njgin_municipal_boundaries.geojson`). Go to the [NJGIN Open Data dataset page](https://njogis-newjersey.opendata.arcgis.com/maps/1c6b26a9a14e4132895194e80d6b30f8_0/about), click the **Download** icon on the left sidebar, and select **GeoJSON**.
Commute Time Baseline (Census CSV): U.S. Census Bureau, *2020–2024 American Community Survey (ACS) 5-Year Estimates* for Mercer County, NJ municipalities. Open [Table S0801 on data.census.gov](https://data.census.gov/table/ACSST5Y2024.S0801?g=050XX00US34021$0600000) and click **CSV** (or **Zip**) in the top toolbar above the table.
Driving Time & Distance Routing: Generated programmatically inside `scripts/01_import.R` using the [`osrm` R package (CRAN)](https://cran.r-project.org/package=osrm) over OpenStreetMap road networks (no manual file download required).
Cost Reference Rates (Not File Downloads):
IRS 2026 Standard Mileage Rate (`$0.76/mile`, July 1 – Dec. 31, 2026):** [IRS Standard Mileage Rates](https://www.irs.gov/tax-professionals/standard-mileage-rates).
SEPTA 2026 Regional Rail Fares (`$11.00` NJ Zone single ride; `$255.00` Monthly Anywhere TrailPass = `$6.38/trip` across 40 trips):** [SEPTA Fare Information](https://www.septa.org/fares/).

## Packages and Versions

R version: 4.6.1
shiny version: 1.15.0
tidyverse version: 2.0.0
sf version: 1.1.3
osrm version: 6.0.0


