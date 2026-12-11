# sta220-dashboard_transit
# Mercer County to Philadelphia Commuting Dashboard

# Overview
 Location: Mercer County, New Jersey (all 12 municipalities: East Windsor Township, Ewing Township, Hamilton Township, Hightstown Borough, Hopewell Borough, Hopewell Township, Lawrence Township, Pennington Borough, Princeton, Robbinsville Township, Trenton City, and West Windsor Township)
 Audience: Current or prospective Mercer County residents who commute (or are considering commuting) to Center City Philadelphia.
 The Decision: Which Mercer County municipality offers the fastest and most affordable commute to Philadelphia, and how does taking the SEPTA Trenton Line compare to driving directly?
 Live Dashboard Link: https://01a243cf-98ee-be2c-dd92-6d42d5e010f4.share.connect.posit.cloud/

---

# Repository Structure
```text
├── README.md                  # Project overview, data sources, and reproduction steps
├── Executive_Summary.docx     # 1-page single-spaced executive summary
├── Research_Log.docx          # Coding decisions, workbook exceptions, and AI chat logs
├── OPRA_Log.docx              # Exact OPRA request wording, submission dates, and responses
├── data/
│   ├── njgin_municipal_boundaries.geojson   # Raw NJ municipal boundary polygons
│   └── clean_mercer_master.csv              # Cleaned master dataset for all 12 municipalities
├── scripts/
│   ├── 01_import.R            # Imports raw spatial/transit/routing data and outputs clean datasets
│   ├── 02_figure1.R           # Standalone script for Figure 1 (Commute Time Comparison)
│   ├── 03_figure2.R           # Standalone script for Figure 2 (Commute Cost Comparison)
│   └── 04_figure3.R           # Standalone script for Figure 3 (Mercer County Spatial Map)
└── app/
    ├── app.R                  # RShiny interactive dashboard application
    ├── manifest.json          # Deployment dependency manifest for Posit Connect Cloud
    └── data/
        ├── clean_mercer_master.csv          # Cleaned dataset read directly by app.R
        └── njgin_municipal_boundaries.geojson # Boundary file read directly by app.R