-- ============================================================================
-- MAVEN FUZZY FACTORY E-COMMERCE ANALYSIS (POSTGRESQL)
-- Author: Ibtihaj Onozasi Shuaib
-- Database: maven_fuzzy_factory
-- ============================================================================


-- ============================================================================
-- SECTION 1: SCHEMA SETUP & TIMESTAMP CONVERSION
-- ============================================================================

CREATE TABLE website_sessions (
    website_session_id BIGINT PRIMARY KEY,
    created_at TIMESTAMP,
    user_id BIGINT,
    is_repeat_session SMALLINT,
    utm_source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_content VARCHAR(100),
    device_type VARCHAR(50),
    http_referer TEXT
);

CREATE TABLE website_pageviews (
    website_pageview_id BIGINT PRIMARY KEY,
    created_at TIMESTAMP,
    website_session_id BIGINT,
    pageview_url TEXT
);

CREATE TABLE orders_mav (
    order_id BIGINT PRIMARY KEY,
    created_at TIMESTAMP,
    website_session_id BIGINT,
    user_id BIGINT,
    primary_product_id INT,
    items_purchased INT,
    price_usd NUMERIC(10, 2),
    cogs_usd NUMERIC(10, 2)
);

CREATE TABLE order_items (
    order_item_id BIGINT PRIMARY KEY,
    created_at TIMESTAMP,
    order_id BIGINT,
    product_id INT,
    is_primary_item SMALLINT,
    price_usd NUMERIC(10, 2),
    cogs_usd NUMERIC(10, 2)
);

CREATE TABLE order_item_refunds (
    order_item_refund_id BIGINT PRIMARY KEY,
    created_at TIMESTAMP,
    order_item_id BIGINT,
    order_id BIGINT,
    refund_amount_usd NUMERIC(10, 2)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    created_at TIMESTAMP,
    product_name TEXT
);

-- Temporarily convert created_at to TEXT to import MM/DD/YYYY HH24:MI CSV strings
ALTER TABLE website_sessions ALTER COLUMN created_at TYPE TEXT;
ALTER TABLE website_pageviews ALTER COLUMN created_at TYPE TEXT;
ALTER TABLE orders_mav ALTER COLUMN created_at TYPE TEXT;
ALTER TABLE order_items ALTER COLUMN created_at TYPE TEXT;
ALTER TABLE order_item_refunds ALTER COLUMN created_at TYPE TEXT;
ALTER TABLE products ALTER COLUMN created_at TYPE TEXT;

-- Convert created_at from TEXT to proper TIMESTAMP after CSV import
ALTER TABLE website_sessions
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');
ALTER TABLE website_pageviews
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');
ALTER TABLE orders_mav
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');
ALTER TABLE order_items
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');
ALTER TABLE order_item_refunds
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');
ALTER TABLE products
  ALTER COLUMN created_at TYPE TIMESTAMP USING TO_TIMESTAMP(created_at, 'MM/DD/YYYY HH24:MI');


-- ============================================================================
-- SECTION 2: TASK 1 — DATA QUALITY, COVERAGE & INTEGRITY CHECKS
-- ============================================================================

-- 2.1 Row count verification across all six tables
SELECT 'sessions' AS tbl, COUNT(*) AS row_count FROM website_sessions
UNION ALL SELECT 'pageviews', COUNT(*) FROM website_pageviews
UNION ALL SELECT 'orders', COUNT(*) FROM orders_mav
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'refunds', COUNT(*) FROM order_item_refunds
UNION ALL SELECT 'products', COUNT(*) FROM products;

-- 2.2 Pageviews truncation & date coverage check
SELECT 'pageviews' AS tbl, MAX(created_at) FROM website_pageviews
UNION ALL SELECT 'sessions', MAX(created_at) FROM website_sessions
UNION ALL SELECT 'orders', MAX(created_at) FROM orders_mav;

SELECT
  COUNT(*) FILTER (WHERE created_at <= '2015-01-16 19:03:00') AS sessions_in_pageview_window,
  COUNT(*) AS total_sessions,
  ROUND(100.0 * COUNT(*) FILTER (WHERE created_at <= '2015-01-16 19:03:00') / COUNT(*), 1) AS pct_covered
FROM website_sessions;

SELECT MIN(created_at) AS pageviews_start, MAX(created_at) AS pageviews_end
FROM website_pageviews;

-- 2.3 Full date range across transactional and behavioral tables
SELECT 'sessions' AS tbl, MIN(created_at), MAX(created_at) FROM website_sessions
UNION ALL SELECT 'pageviews', MIN(created_at), MAX(created_at) FROM website_pageviews
UNION ALL SELECT 'orders', MIN(created_at), MAX(created_at) FROM orders_mav
UNION ALL SELECT 'order_items', MIN(created_at), MAX(created_at) FROM order_items
UNION ALL SELECT 'refunds', MIN(created_at), MAX(created_at) FROM order_item_refunds;

-- 2.4 True SQL NULL check in website_sessions
SELECT COUNT(*) AS total_rows,
  COUNT(*) FILTER (WHERE utm_source IS NULL)   AS null_source,
  COUNT(*) FILTER (WHERE utm_campaign IS NULL) AS null_campaign,
  COUNT(*) FILTER (WHERE utm_content IS NULL)  AS null_content,
  COUNT(*) FILTER (WHERE http_referer IS NULL) AS null_referer,
  COUNT(*) FILTER (WHERE device_type IS NULL)  AS null_device,
  COUNT(*) FILTER (WHERE user_id IS NULL)      AS null_user
FROM website_sessions;

-- 2.5 Check how missing marketing attribution is stored (literal 'NULL' strings)
SELECT utm_source, utm_campaign, COUNT(*) AS sessions
FROM website_sessions
GROUP BY utm_source, utm_campaign
ORDER BY sessions DESC;

SELECT http_referer, COUNT(*)
FROM website_sessions
GROUP BY http_referer
ORDER BY 2 DESC;

-- 2.6 Categorical & reference table checks
SELECT device_type, COUNT(*) FROM website_sessions GROUP BY device_type;
SELECT is_repeat_session, COUNT(*) FROM website_sessions GROUP BY is_repeat_session;
SELECT * FROM products;

-- 2.7 Foreign key / orphan record checks (all should return 0)
SELECT 'orders without session' AS check_name, COUNT(*) FROM orders_mav o
  LEFT JOIN website_sessions s ON o.website_session_id = s.website_session_id
  WHERE s.website_session_id IS NULL
UNION ALL
SELECT 'items without order', COUNT(*) FROM order_items oi
  LEFT JOIN orders_mav o ON oi.order_id = o.order_id
  WHERE o.order_id IS NULL
UNION ALL
SELECT 'items without product', COUNT(*) FROM order_items oi
  LEFT JOIN products p ON oi.product_id = p.product_id
  WHERE p.product_id IS NULL
UNION ALL
SELECT 'refunds without item', COUNT(*) FROM order_item_refunds r
  LEFT JOIN order_items oi ON r.order_item_id = oi.order_item_id
  WHERE oi.order_item_id IS NULL
UNION ALL
SELECT 'pageviews without session', COUNT(*) FROM website_pageviews pv
  LEFT JOIN website_sessions s ON pv.website_session_id = s.website_session_id
  WHERE s.website_session_id IS NULL;

-- 2.8 Revenue consistency check between orders_mav and order_items
SELECT (SELECT SUM(price_usd) FROM orders_mav)  AS orders_revenue,
       (SELECT SUM(price_usd) FROM order_items) AS items_revenue;


-- ============================================================================
-- SECTION 3: DATA CLEANING VIEW (MARKETING ATTRIBUTION)
-- ============================================================================

CREATE OR REPLACE VIEW sessions_clean AS
SELECT
  website_session_id,
  created_at,
  user_id,
  is_repeat_session,
  device_type,
  NULLIF(utm_source, 'NULL')   AS utm_source,
  NULLIF(utm_campaign, 'NULL') AS utm_campaign,
  NULLIF(utm_content, 'NULL')  AS utm_content,
  NULLIF(http_referer, 'NULL') AS http_referer,
  CASE
    WHEN utm_source <> 'NULL' THEN utm_source
    WHEN http_referer IN ('NULL') OR http_referer IS NULL THEN 'direct'
    ELSE 'organic search'
  END AS marketing_source
FROM website_sessions;

-- Verify cleaned marketing_source distribution
SELECT marketing_source, COUNT(*) AS sessions
FROM sessions_clean
GROUP BY marketing_source
ORDER BY sessions DESC;


-- ============================================================================
-- SECTION 4: TASK 2 — CORE BUSINESS ANALYSIS QUERIES (Q1 - Q10)
-- ============================================================================

-- Q1: Total unique orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders_mav;

-- Q2: Total revenue (USD)
SELECT ROUND(SUM(price_usd), 2) AS total_revenue
FROM orders_mav;

-- Q3: Top 5 products by revenue (returns 4 rows because only 4 products exist)
SELECT p.product_name,
       ROUND(SUM(oi.price_usd), 2) AS revenue,
       COUNT(*) AS units_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- Q4: Product performance by primary vs. cross-sell item
SELECT p.product_name,
       CASE WHEN oi.is_primary_item = 1 THEN 'primary' ELSE 'cross-sell' END AS item_type,
       COUNT(*) AS units,
       ROUND(SUM(oi.price_usd), 2) AS revenue,
       ROUND(SUM(oi.price_usd - oi.cogs_usd), 2) AS gross_margin
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name, item_type
ORDER BY revenue DESC;

-- Q5: Sessions and share by cleaned marketing source
SELECT marketing_source,
       COUNT(*) AS sessions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM sessions_clean
GROUP BY marketing_source
ORDER BY sessions DESC;

-- Q6: Sessions and share by device type
SELECT device_type,
       COUNT(*) AS sessions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM website_sessions
GROUP BY device_type
ORDER BY sessions DESC;

-- Q7: Overall session-to-order conversion rate
SELECT COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id), 2) AS conversion_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id;

-- Q8: Total refund count and value
SELECT COUNT(*) AS refund_count,
       ROUND(SUM(refund_amount_usd), 2) AS refund_value
FROM order_item_refunds;

-- Q9: Monthly revenue ordered highest to lowest (includes partial start/end months)
SELECT TO_CHAR(created_at, 'YYYY-MM') AS month,
       ROUND(SUM(price_usd), 2) AS revenue
FROM orders_mav
GROUP BY 1
ORDER BY revenue DESC;

-- Q9b: Lowest revenue months with first/last order dates (identifies partial months)
SELECT TO_CHAR(created_at, 'YYYY-MM') AS month,
       ROUND(SUM(price_usd), 2) AS revenue,
       MIN(created_at)::date AS first_order,
       MAX(created_at)::date AS last_order
FROM orders_mav
GROUP BY 1
ORDER BY revenue ASC
LIMIT 5;

-- Q9c: Lowest complete months only (excludes partial Mar 2012 and Mar 2015)
SELECT TO_CHAR(created_at, 'YYYY-MM') AS month,
       ROUND(SUM(price_usd), 2) AS revenue
FROM orders_mav
WHERE created_at >= '2012-04-01' AND created_at < '2015-03-01'
GROUP BY 1
ORDER BY revenue ASC
LIMIT 3;

-- Q10: Average order value (AOV)
SELECT ROUND(SUM(price_usd) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM orders_mav;


-- ============================================================================
-- SECTION 5: SUPPORTING & DEEP-DIVE INSIGHT QUERIES
-- ============================================================================

-- 5.1 Conversion rate by device type
SELECT s.device_type,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id), 2) AS conv_rate_pct
FROM website_sessions s
LEFT JOIN orders_mav o ON s.website_session_id = o.website_session_id
GROUP BY s.device_type;

-- 5.2 Refund count and value by product
SELECT p.product_name,
       COUNT(*) AS refunds,
       ROUND(SUM(r.refund_amount_usd), 2) AS refund_value
FROM order_item_refunds r
JOIN order_items oi ON r.order_item_id = oi.order_item_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY refund_value DESC;

-- 5.3 Conversion rate by marketing source
SELECT sc.marketing_source,
       COUNT(DISTINCT sc.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT sc.website_session_id), 2) AS conv_rate_pct
FROM sessions_clean sc
LEFT JOIN orders_mav o ON sc.website_session_id = o.website_session_id
GROUP BY sc.marketing_source
ORDER BY sessions DESC;

-- 5.4 Mr. Fuzzy monthly refund rate trend
SELECT TO_CHAR(oi.created_at, 'YYYY-MM') AS month,
       COUNT(oi.order_item_id) AS units,
       COUNT(r.order_item_refund_id) AS refunds,
       ROUND(100.0 * COUNT(r.order_item_refund_id) / COUNT(oi.order_item_id), 2) AS refund_rate_pct
FROM order_items oi
LEFT JOIN order_item_refunds r ON r.order_item_id = oi.order_item_id
WHERE oi.product_id = 1
GROUP BY 1
ORDER BY 1;
