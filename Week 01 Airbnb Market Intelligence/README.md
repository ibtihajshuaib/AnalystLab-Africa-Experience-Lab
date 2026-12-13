# Airbnb Market Intelligence: Track A (Data Analytics)

AnalystLab Africa Experience Lab, Week 1.
Assignment: Airbnb Market Performance and Listing Insights Dashboard.
Author: Ibtihaj Onozasi Shuaib | Version 1.0 | 13 December 2026

## 1. Project purpose

This project prepares, validates and documents Airbnb listing and review data for 10 major cities, and presents it in an interactive four-page Power BI dashboard. The dashboard helps stakeholders understand listing distribution, advertised pricing (within each local currency), property characteristics, host indicators and historical review activity.

All findings describe **advertised prices** and **review records**. They do not describe revenue, bookings, occupancy, profit or guest satisfaction, because the data does not contain them.

## 2. Current status

| Item | Status |
|---|---|
| Data inspection (Listings, Reviews) | Done |
| Data cleaning and processed files | Done |
| Review of the two data dictionaries | Done |
| Data-quality assessment | Done |
| KPI definition sheet | Done |
| Power BI model and dashboard (4 pages) | Done |
| Dashboard validation and screenshots | Done |
| Findings, recommendations, executive summary | Done |

## 3. Folder structure

| Folder | Contents |
|---|---|
| `requirements.txt` (project root) | Exact package versions used (pandas, numpy, duckdb, jupyter and their dependencies) |
| `01_Raw_Data/` | Original CSV files. Never modified. Not committed to Git (see section 5) |
| `02_Code/` | `01_listings_inspection.ipynb` (inspection) and `02_cleaning.ipynb` (cleaning and exports) |
| `03_processed_Data/` | Cleaned and aggregated files created by the cleaning notebook |
| `04_PowerBI/` | `airbnb_market_dashboard.pbix` and its PDF export |
| `05_Reports/` | Validation screenshots and dashboard evidence |
| `06_Documentation/` | Project Documentation, Data-Quality Assessment, KPI Definition Sheet, Executive Summary |

**Files hosted on Google Drive instead of GitHub:** `01_Raw_Data/` (the supplied dataset), `03_processed_Data/listings_clean.csv` and the `.pbix` file. They are large and contain host identifiers, so they are shared through this link: Https://drive.google.com/drive/folders/1ZruVOz8x5ssMJa_nLASFi1hv5H8BuE83. `listings_clean.csv` is recreated by running the notebooks.

## 4. Tools

- Python 3.14 (virtual environment `.venv`)
- pandas, Jupyter Notebook in Visual Studio Code
- Power BI Desktop (dashboard)

Microsoft Excel is not used, as required by the assignment. The large Reviews file is processed with pandas in memory, which handles this volume. DuckDB is installed in the environment but was not used for the analysis.

## 5. Setup

From the project root in PowerShell:

```powershell
python -m venv .venv
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.\.venv\Scripts\Activate.ps1
pip install pandas jupyter ipykernel
pip freeze > requirements.txt
```

To recreate the exact environment from the saved `requirements.txt` instead:

```powershell
pip install -r requirements.txt
```

Place the four supplied files in `01_Raw_Data/`:

- `Listings.csv`
- `Reviews.csv`
- `Listings_data_dictionary(1).csv`
- `Reviews_data_dictionary(1).csv`

The raw files are large (Reviews.csv has about 5.4 million rows), so add `01_Raw_Data/` to `.gitignore` instead of committing it.

Loading Reviews.csv with pandas needs a few gigabytes of free memory.

## 6. How to reproduce the work

1. Open `02_Code/01_listings_inspection.ipynb` and run all cells. This loads Listings and Reviews, profiles every column and checks keys, relationships, prices and review dates.
2. Open `02_Code/02_cleaning.ipynb` (run the loading cell first, so that `listings` and `reviews` exist) and run all cells. This creates the processed files and prints five validation checks.
3. Confirm the validation printout matches the expected values (section 9).
4. Open `04_PowerBI/airbnb_market_dashboard.pbix` in Power BI Desktop. It reads `listings_clean.csv` and `reviews_monthly_by_city_room.csv` from `03_processed_Data/`; if Power BI asks for the file location, point it to that folder.

## 7. Output files (`03_processed_Data/`)

| File | Content |
|---|---|
| `listings_clean.csv` | One row per listing, with flags, host percentages, listings per host and review counts. `name`, `host_location` and `amenities` removed |
| `review_counts_per_listing.csv` | Review count, first and last review date for each listing with at least one review |
| `reviews_monthly_by_city_room.csv` | Review records per city, room type and month (used by the dashboard) |
| `repeated_review_ids.csv` | The 320 rows involved in the 160 repeated review IDs (`listing_id`, `review_id`, `date`) |

## 8. Methodology

- **Keys:** `listing_id` is the primary key of Listings (279,712 unique values). In Reviews, `review_id` repeats for 160 IDs, always across different listings, so the pair (`listing_id`, `review_id`) is used as the key. All rows are kept and flagged.
- **Relationship:** one listing to many reviews. There are no orphan reviews. 193,556 listings (69.2%) have reviews; 86,156 (30.8%) do not.
- **Prices:** analysed within each city only, in an assumed local currency. 113 zero prices are flagged and excluded from price KPIs. Prices above the city 99th percentile or below the city 1st percentile are flagged, not deleted. The median is the headline price measure.
- **Missing values:** left as missing and shown as Not reported. No imputation was applied. Missing bedrooms are not random (concentrated in Paris, Hong Kong and Entire place listings), and missing ratings are almost entirely listings with no review records.
- **Duplicates:** no fully identical listing rows. 27 listings repeat every attribute of an earlier listing except `listing_id`; they are kept.
- **Data dictionaries:** every field in both dictionaries matches the data columns exactly.
- **Dates:** text dates converted to date type. February and March 2021 review data look incomplete and are treated as partial months.
- **Privacy:** listing names, host locations, amenities and reviewer IDs are not exported. Host IDs are used only to count listings per host and are not displayed.

## 9. Validation

Cleaning notebook checks (expected and actual values):

| Check | Expected | Actual |
|---|---|---|
| Listings | 279,712 | 279,712 |
| Listings with reviews | 193,556 | 193,556 |
| Total reviews (listing counts) | 5,373,143 | 5,373,143 |
| Total reviews (monthly table) | 5,373,143 | 5,373,143 |
| Zero prices flagged | 113 | 113 |

Dashboard values were then compared with independent pandas calculations (checks V1 to V11) and with filter tests (Paris 64,690; Paris and Rome 92,337; Private room 86,988; no filter 279,712). All matched. The checks are listed in the KPI Definition Sheet (section 8) and the discrepancies found and fixed along the way are in the Project Documentation (section 5).

## 10. Assumptions

- Local currency is assumed from the city: Paris and Rome EUR, New York USD, Sydney AUD, Rio de Janeiro BRL, Istanbul TRY, Mexico City MXN, Bangkok THB, Cape Town ZAR, Hong Kong HKD. The dataset has no currency field.
- The data dictionary defines `price` as the listing price in each country's currency and does not state a period such as per night, so it is described as the advertised listing price.
- Outlier flags use city 99th and 1st percentile rules, which are adjustable.
- Review scores are ranked only among listings with at least 10 review records.
- `district` exists only for New York, so `neighbourhood` is used for cross-city location analysis.

## 11. Limitations

- Prices are advertised prices, not realised revenue.
- Currencies differ by city, so raw prices must not be compared across cities.
- Reviews.csv has no review text or individual ratings: no sentiment analysis is possible, and review activity is not guest satisfaction.
- Host response, acceptance and review score fields are missing for roughly 33% to 46% of listings.
- Listing counts differ greatly by city (Paris 64,690 against Hong Kong 7,087).
- Findings show association, not causation.

## 12. Documentation index

| Document | Purpose |
|---|---|
| Week 1 Project Documentation | Business problem, success criteria, data preparation and model, dashboard, validation, standards, assumptions, integration statement, evidence index |
| Data-Quality Assessment | Column profiles, key checks, price validation, issue register |
| KPI Definition Sheet | Shared definitions, KPI calculations, DAX measures, control totals, validation checks |
| Executive Summary | Seven findings and three recommendations |

## 13. Attribution

- Dataset: Airbnb Listings and Reviews Dataset, supplied by AnalystLab Africa.
- The Claude AI assistant (Anthropic) was used to help draft code, KPI definitions and documentation. All code was run by the author and every output was checked against the source data.

## 14. Contact

Ibtihaj Onozasi Shuaib | ibtihajshuaib125@gmail.com | https://github.com/ibtihajshuaib | https://www.linkedin.com/in/ibtihaj-shuaib
