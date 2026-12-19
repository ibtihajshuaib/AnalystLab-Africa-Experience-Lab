# Data Preparation Documentation

**Project:** E-commerce Business Performance and Customer Behaviour Analysis (Maven Fuzzy Factory)
**Programme:** AnalystLab Africa Experience Lab, Week 2, Track 1 (Data Analytics)
**Author:** Ibtihaj Onozasi Shuaib

This document records every step taken to import, check, clean and prepare the data, so the work can be reproduced and audited. It covers Task 1 of the assignment and its Deliverable 1 (documented transformation steps).

---

## 1. Environment

| Item | Detail |
|---|---|
| Database | PostgreSQL 18, managed with pgAdmin 4 (database `maven_fuzzy_factory`) |
| Cleaning for the dashboard | Power Query Editor in Power BI Desktop |
| Dashboard | Power BI Desktop (`maven_fuzzy_factory_dashboard.pbix`) |

## 2. Source files

| File | Rows loaded | Primary key | Foreign keys |
|---|---|---|---|
| website_sessions.csv | 472,871 | website_session_id | user_id |
| website_pageviews.csv | 1,048,575 | website_pageview_id | website_session_id |
| orders_mav.csv | 32,313 | order_id | website_session_id, primary_product_id |
| order_items.csv | 40,025 | order_item_id | order_id, product_id |
| order_item_refunds.csv | 1,731 | order_item_refund_id | order_item_id, order_id |
| products.csv | 4 | product_id | none |
| maven_fuzzy_factory_data_dictionary.csv | n/a | n/a | n/a |

The data dictionary was used to confirm the meaning and type of each field before import.

## 3. Step 1: Import into PostgreSQL

1. Created the six tables with explicit data types and primary keys (see Section 1 of `maven_fuzzy_factory_analysis.sql`).
2. Imported each CSV with pgAdmin (Import/Export Data, header on, comma delimiter).
3. **Problem found:** the import of `order_item_refunds` failed with `date/time field value out of range: "4/13/2012 1:09"`. The source dates are in `MM/DD/YYYY HH24:MI` text format, which PostgreSQL could not read directly as `TIMESTAMP`.
4. **Fix:** changed every `created_at` column to `TEXT`, imported the CSVs, then converted back with `TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI')`.
5. Verified the row counts after import (table in Section 2).

## 4. Step 2: Data quality checks

| Check | Method | Result |
|---|---|---|
| Row counts | `COUNT(*)` per table | See Section 2 |
| Duplicate keys | Primary key constraints; Remove Duplicates in Power Query | None found; no rows removed |
| True NULL values | `COUNT(*) FILTER (WHERE col IS NULL)` on website_sessions | 0 in every column |
| Missing values stored as text | `GROUP BY utm_source, utm_campaign` and `GROUP BY http_referer` | Text value `'NULL'` in 83,328 sessions (UTM fields) and 39,917 sessions (referrer) |
| Data types | Compared CSV text with intended types | `created_at` arrived as text in `MM/DD/YYYY HH24:MI` format |
| Referential integrity | Five `LEFT JOIN ... WHERE key IS NULL` checks | 0 orphan records in every check |
| Revenue consistency | `SUM(price_usd)` in orders_mav versus order_items | Both $1,938,509.75 |
| Categorical values | `GROUP BY device_type`, `is_repeat_session`; `SELECT * FROM products` | 2 device types; repeat flag 0 or 1 (394,318 new, 78,553 repeat); 4 products |
| Date coverage | `MIN` and `MAX` of `created_at` per table | Sessions, orders, items: 19 Mar 2012 to 19 Mar 2015. Refunds: 6 Apr 2012 to 1 Apr 2015. Pageviews: 19 Mar 2012 to 16 Jan 2015 |

### Finding: truncated pageviews file

`website_pageviews.csv` contains exactly 1,048,575 data rows (1,048,576 lines including the header), which is the Excel row limit. Its last row is dated 16 January 2015, while sessions and orders continue to 19 March 2015. The file was therefore cut off at source, and about two months of pageviews are missing. Re-importing does not fix this. No Task 2 query or dashboard visual uses pageviews, so the limitation does not affect the results.

## 5. Step 3: Cleaning decisions

| # | Issue | Evidence | Decision | Where applied |
|---|---|---|---|---|
| 1 | `created_at` stored as text | Failed import; text format `MM/DD/YYYY HH24:MI` | Convert to date-time using US format | SQL and Power Query (locale: English, United States) |
| 2 | Missing marketing values stored as the text `'NULL'` | 83,328 sessions with `'NULL'` in utm_source and utm_campaign | Convert to real nulls rather than delete the rows, because these are real sessions (direct and organic traffic) | SQL view `sessions_clean`; Power Query step `NullFix` |
| 3 | No single field identifying the traffic channel | Direct and organic sessions have no UTM tag | Create `marketing_source`: use utm_source when present; otherwise `direct` if there is no referrer, or `organic search` if a search engine referred the visit | SQL view `sessions_clean`; Power Query step `Channel` |
| 4 | Date-time columns cannot join to a Date table | Date relationship needs a date-only value | Add a `date` column (`Date.From([created_at])`) to sessions and orders | Power Query step `Added Custom` |
| 5 | Numeric type consistency | Prices and amounts must be decimal | Decimal for price, cost and refund amounts; whole number for IDs and flags | Power Query `Changed Type` steps |
| 6 | Possible duplicate records | None expected | Remove Duplicates on each table's key column; confirm zero rows removed | Power Query step `Removed Duplicates` |

Resulting `marketing_source` counts: gsearch 316,035; bsearch 62,823; organic search 43,411; direct 39,917; socialbook 10,685 (total 472,871).

## 6. Step 4: Power Query applied steps

| Query | Applied steps |
|---|---|
| website_sessions | Source, Promoted Headers, Typed, NullFix, Channel, Added Custom (date), Changed Type, Removed Duplicates |
| orders_mav | Source, Promoted Headers, Changed Type, Changed Type with Locale, Added Custom (date), Changed Type1, Removed Duplicates |
| order_items | Source, Promoted Headers, Changed Type, Changed Type with Locale, Removed Duplicates |
| order_item_refunds | Source, Promoted Headers, Changed Type, Changed Type with Locale, Removed Duplicates |
| products | Source, Promoted Headers, Changed Type, Changed Type with Locale, Removed Duplicates |

`website_pageviews` was not loaded into Power BI because no dashboard visual requires it.

**Power Query M code:** the full code for each query is saved in `power_query_steps.md` (copy it from Home, then Advanced Editor, for each query).

## 7. Step 5: Data model and relationships

| From (one side) | To (many side) | Key | Direction |
|---|---|---|---|
| Date[Date] | website_sessions[date] | date | Single |
| website_sessions[website_session_id] | orders_mav[website_session_id] | website_session_id | Single |
| orders_mav[order_id] | order_items[order_id] | order_id | Single |
| products[product_id] | order_items[product_id] | product_id | Single |
| order_items[order_item_id] | order_item_refunds[order_item_id] | order_item_id | Single |

The Date table is created in DAX:

```DAX
Date = ADDCOLUMNS(
  CALENDAR(DATE(2012,3,1), DATE(2015,4,30)),
  "Year", YEAR([Date]),
  "Month", FORMAT([Date], "MMM yyyy"),
  "Month Start", DATE(YEAR([Date]), MONTH([Date]), 1))
```

The `Month` column is sorted by `Month Start`. Because filters flow from sessions down to orders, items and refunds, the device, marketing source and date slicers filter every table. A product slicer filters items and refunds but not sessions, so it is used only on the Products and Refunds page.

## 8. Step 6: Validation

After cleaning, the dashboard totals were compared with the SQL results.

| Metric | Dashboard | SQL | Match |
|---|---|---|---|
| Total orders | 32,313 | 32,313 | Yes |
| Total revenue | $1,938,509.75 | $1,938,509.75 | Yes |
| Total refunds | $85,338.69 | $85,338.69 | Yes |
| Average order value | $59.99 | $59.99 | Yes |
| Website sessions | 472,871 | 472,871 | Yes |
| Conversion rate | 6.83% | 6.83% | Yes |
| Refund count | 1,731 | 1,731 | Yes |

Matching totals show that no rows were lost or duplicated during cleaning.

## 9. Limitations

- Truncated pageviews file (Section 4).
- March 2012 and March 2015 are partial months.
- No marketing cost data, so channel profitability cannot be measured.
- `organic search` is inferred from the referrer when no UTM tag is present.
- Month-level revenue in the dashboard is assigned through the session date, while the SQL analysis uses the order date, so a few orders near a month end may fall in different months.

## 10. How to reproduce

1. Create the database and run Section 1 of `maven_fuzzy_factory_analysis.sql` (tables), up to the conversion of `created_at` to `TEXT`.
2. Import the six CSV files into the tables of the same name.
3. Run the rest of Section 1 (conversion to `TIMESTAMP`), then Sections 2 to 5.
4. Open `maven_fuzzy_factory_dashboard.pbix`, point the queries at the CSV files in your own folder, and refresh.
