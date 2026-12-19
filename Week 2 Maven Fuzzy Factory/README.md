# Maven Fuzzy Factory E-commerce Analysis: Track 1 (Data Analytics)

AnalystLab Africa Experience Lab, Week 2.
Assignment: E-commerce Sales Performance and Customer Behaviour Analysis.
Author: Ibtihaj Onozasi Shuaib | Version 1.0 | 19 December 2026

## 1. Project purpose

This project prepares, validates and analyses website session, order, product and refund data for Maven Fuzzy Factory, an online plush toy retailer, using PostgreSQL and a two-page interactive Power BI dashboard. It helps management understand sales performance, website traffic, product performance, conversion and refunds, and recommends ways to improve revenue and conversion.

All findings describe **recorded sessions, orders, item prices and refunds** for 19 March 2012 to 19 March 2015. They do not describe profit, marketing return or customer lifetime value, because the data has no marketing cost and customers are not followed beyond session and user IDs.

**Headline results**

| Metric | Value |
|---|---|
| Total orders | 32,313 |
| Total revenue | $1,938,509.75 |
| Average order value | $59.99 |
| Website sessions | 472,871 |
| Session-to-order conversion rate | 6.83% |
| Refunds | 1,731 worth $85,338.69 (4.4% of revenue) |
| Highest revenue month | December 2014 ($144,823.02) |

## 2. Current status

| Item | Status |
|---|---|
| Data import and inspection (six tables) | Done |
| Data-quality checks and cleaning (SQL and Power Query) | Done |
| SQL business analysis (Q1 to Q10 and supporting queries) | Done |
| Power BI model and dashboard (2 pages) | Done |
| Dashboard validation against SQL | Done |
| Analytical report and data preparation documentation | Done |
| Business insights and recommendations (7 insights) | Done |

## 3. Folder structure

| Folder | Contents |
|---|---|
| `01_raw_data/` | Original CSV files and the data dictionary. Never modified. Not committed to Git (see section 5) |
| `02_sql_script/` | `maven_fuzzy_factory_analysis.sql`: table creation, data-quality checks, the cleaning view, Q1 to Q10 and supporting queries |
| `03_dashboard/` | `maven_fuzzy_factory_dashboard.pbix` and `images/` (data model view and dashboard screenshots) |
| `04_report/` | Analytical Report and Business Insights and Recommendations (PDF and Word) |
| `05_documentations/` | Data Preparation Documentation and `power_query_steps.md` |

**Files hosted on Google Drive instead of GitHub:** `01_raw_data/` (the supplied datasets, including the very large pageviews file) and the dashboard demo video. They are large or supplied by the programme, so they are shared through this link: Https://drive.google.com/drive/folders/16myGnGygKP6SKk4nu6UmV10onm0dcr0t.

## 4. Tools

- PostgreSQL 18 and pgAdmin 4 (storage, data-quality checks and SQL analysis)
- Power Query (cleaning and preparation for the dashboard)
- Power BI Desktop (data model, DAX measures and dashboard)

Microsoft Excel was used only to inspect files. Do not open and re-save the CSV files in Excel, because it cuts files at 1,048,576 rows.

## 5. Setup

1. Install PostgreSQL 18 and pgAdmin 4, and create a database called `maven_fuzzy_factory`.
2. Place the supplied files in `01_raw_data/`:
   - `website_sessions.csv`
   - `website_pageviews.csv`
   - `orders_mav.csv`
   - `order_items.csv`
   - `order_item_refunds.csv`
   - `products.csv`
   - the data dictionary
3. Create the six tables with Section 1 of `02_sql_script/maven_fuzzy_factory_analysis.sql`.

The raw files are large (the pageviews file has about 1.05 million rows), so keep `01_raw_data/` out of GitHub and share it through Google Drive instead.

## 6. How to reproduce the work

1. Run Section 1 of the SQL script up to the step that changes every `created_at` column to `TEXT`. Import each CSV into the table of the same name in pgAdmin (Import/Export Data, header on, comma delimiter). Then run the rest of Section 1, which converts the dates to `TIMESTAMP`. The source dates are text in `MM/DD/YYYY HH24:MI` format, and a direct import fails with a date out of range error.
2. Run Section 2 (data-quality checks) and compare the results with the expected values in section 9.
3. Run Section 3 to create the `sessions_clean` view.
4. Run Section 4 (Q1 to Q10) and Section 5 (supporting queries).
5. Open `03_dashboard/maven_fuzzy_factory_dashboard.pbix` in Power BI Desktop. It reads the CSV files through Power Query; if Power BI asks for the file location, point each query to your `01_raw_data/` folder. The cleaning code is in `05_documentations/power_query_steps.md`.

## 7. Output files

| File | Content |
|---|---|
| `maven_fuzzy_factory_analysis.sql` | All SQL: schema, checks, cleaning view, Q1 to Q10 and four supporting analyses |
| `sessions_clean` (SQL view) | Sessions with the text "NULL" turned into real nulls and a `marketing_source` field (gsearch, bsearch, socialbook, organic search, direct) |
| `maven_fuzzy_factory_dashboard.pbix` | Two-page dashboard: Business Performance and Products and Refunds |
| Analytical Report | Business background, data and model, preparation, SQL analysis, dashboard, limitations and summary |
| Business Insights and Recommendations | Seven insights with evidence and recommended actions |
| Data Preparation Documentation | Import, checks, cleaning decisions, Power Query steps, relationships and validation |
| `power_query_steps.md` | Power Query code for each query |

**Data model**

![Power BI data model](03_dashboard/images/power_bi_model_view.png)

**Dashboard pages**

![Business Performance](03_dashboard/images/dashboard_page1_business_performance.png)
![Products and Refunds](03_dashboard/images/dashboard_page2_products_and_refunds.png)

## 8. Methodology

- **Keys and relationships:** every table has a primary key (`website_session_id`, `website_pageview_id`, `order_id`, `order_item_id`, `order_item_refund_id`, `product_id`). The chain is sessions to orders to order items to refunds, with products linked to order items. There are no orphan records in any of the five relationship checks.
- **Dates:** text dates were converted to date-time using US format (`MM/DD/YYYY`). March 2012 and March 2015 are partial months (the data starts and ends on the 19th).
- **Missing marketing values:** there are no true nulls, but 83,328 sessions store the text "NULL" in the UTM fields and 39,917 sessions have no referrer. These were converted to real nulls and kept, because they are real visits.
- **Marketing source:** the UTM source when present; otherwise "direct" (no referrer) or "organic search" (search engine referrer). This gives gsearch 316,035, bsearch 62,823, organic search 43,411, direct 39,917 and socialbook 10,685 sessions.
- **Revenue:** summed from `price_usd`. Orders and order items both total $1,938,509.75. Refunds link to items through `order_item_id`.
- **Conversion:** orders divided by sessions.
- **Duplicates:** none. Primary keys were enforced and Remove Duplicates in Power Query removed no rows.
- **Pageviews:** the supplied file stops at 1,048,575 rows on 16 January 2015 (the Excel row limit), about two months before the other tables end. No metric uses pageviews.
- **Product analysis:** the products file has no category, so products are analysed by name and by primary item versus cross-sell.

## 9. Validation

Dashboard totals compared with the SQL results:

| Check | Expected (SQL) | Actual (Power BI) |
|---|---|---|
| Total orders | 32,313 | 32,313 |
| Total revenue | $1,938,509.75 | $1,938,509.75 |
| Total refunds | $85,338.69 | $85,338.69 |
| Refund count | 1,731 | 1,731 |
| Average order value | $59.99 | $59.99 |
| Website sessions | 472,871 | 472,871 |
| Conversion rate | 6.83% | 6.83% |

The conversion rate by marketing source and device, the sessions by device and the refund table by product also match the SQL results. The five orphan checks return 0.

## 10. Assumptions

- Amounts are in US dollars, as the column names (`price_usd`, `cogs_usd`, `refund_amount_usd`) indicate.
- Conversion is measured per session, not per customer.
- "Organic search" is inferred from a search engine referrer when no UTM tag is present, and "direct" from a missing referrer.
- Refund rate is refunds divided by units sold; the value-based refund rate is refund value divided by revenue.
- Month-level revenue in the dashboard is assigned through the session date, so a few orders placed just after midnight at a month end may fall in a different month from the SQL result.
- Estimates in the insights (the mobile conversion illustration of about $87,000 and about 200 excess refunds worth around $10,000) are labelled as illustrations, not forecasts.

## 11. Limitations

- There is no marketing spend, so channel profitability and return on spend cannot be measured.
- Conversion is per session, so repeat visits by one person count separately.
- The pageviews file is incomplete, so page-level funnel analysis was not attempted.
- March 2012 and March 2015 are partial months.
- Only four products exist, so product conclusions rest on a small base.
- Findings show association, not causation. The cause of the 2014 refund spike is not in the data.

## 12. Documentation index

| Document | Purpose |
|---|---|
| Analytical Report | Business background, data and model, preparation and quality, SQL analysis, dashboard, limitations, summary |
| Business Insights and Recommendations | Seven findings with evidence and recommended actions |
| Data Preparation Documentation | Import problem and fix, checks, cleaning decision log, Power Query steps, relationships, validation |
| `power_query_steps.md` | Power Query code for each of the five queries |

## 13. Attribution

- Dataset: Maven Fuzzy Factory e-commerce dataset, supplied by AnalystLab Africa.
- The Claude AI assistant (Anthropic) was used to help draft SQL queries, DAX measures and documentation. All queries were run by the author and every output was checked against the source data.

## 14. Contact

Ibtihaj Onozasi Shuaib | ibtihajshuaib125@gmail.com | https://github.com/ibtihajshuaib | https://www.linkedin.com/in/ibtihaj-shuaib
