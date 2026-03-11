-- ============================================================
-- RETAIL HIDDEN LOSS-MAKERS
-- Profitability & Margin Analytics
-- Tool    : SQL Server (T-SQL)
-- GitHub  : github.com/Nitish2773/retail-hidden-loss-makers
-- ============================================================
-- TABLES USED:
--   transactions (order_id, product_id, customer_id, order_date, quantity, selling_price)
--   products     (product_id, product_name, category, cost_price, discount_pct)
--   returns      (return_id, order_id, product_id, return_qty, return_date)
--   customers    (customer_id, customer_name, region, segment)
-- ============================================================


-- ============================================================
-- QUERY 1: Revenue vs Profit Gap
-- Business Question: Which products have high revenue
--                    but low or negative actual profit margin?
-- Techniques: INNER JOIN, GROUP BY, SUM, ROUND, NULLIF, HAVING
-- ============================================================

SELECT
    p.product_name,
    p.category,
    SUM(t.quantity * t.selling_price) AS revenue,
    SUM(t.quantity * p.cost_price) AS total_cost,
    SUM(t.quantity * (t.selling_price - p.cost_price)) AS profit,
    ROUND(
        SUM(t.quantity * (t.selling_price - p.cost_price))
        / NULLIF(SUM(t.quantity * t.selling_price), 0) * 100
    , 2)  AS margin_pct
FROM transactions t
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY p.product_name, p.category
HAVING SUM(t.quantity * t.selling_price) > 10000   -- only analyze meaningful products
ORDER BY revenue DESC;

-- INTERPRETATION:
-- Products where revenue is high but margin_pct is low or negative are Hidden Loss-Makers
-- Sort by revenue DESC to see the biggest revenue-generating products first
-- Flag any product where margin_pct < 5 for immediate review


-- ============================================================
-- QUERY 2: Discount Damage Analysis
-- Business Question: Which categories are discounted so heavily
--                    that discounts exceed base profit margin?
-- Techniques: INNER JOIN, GROUP BY, AVG, SUM, effective margin
-- ============================================================

SELECT
    p.category,
    AVG(p.discount_pct) AS avg_discount_pct,
    AVG(
        (t.selling_price - p.cost_price) / NULLIF(t.selling_price, 0) * 100
    ) AS base_margin_pct,
    AVG(
        (t.selling_price - p.cost_price) / NULLIF(t.selling_price, 0) * 100
    ) - AVG(p.discount_pct) AS effective_margin,
    SUM(t.quantity * t.selling_price * p.discount_pct / 100)  AS total_discount_cost
FROM transactions t
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY p.category
ORDER BY effective_margin ASC;   -- most negative (worst) categories appear first

-- INTERPRETATION:
-- effective_margin = base_margin_pct - avg_discount_pct
-- If effective_margin < 0 → every unit in this category is sold at a loss
-- total_discount_cost shows total revenue given away as discounts (in currency)
-- Categories with worst effective_margin need immediate discount caps


-- ============================================================
-- QUERY 3: Return Rate by Product
-- Business Question: Which products have the highest return rates
--                    and how much revenue is lost to returns?
-- Techniques: LEFT JOIN, COALESCE, NULLIF, return rate calculation
-- ============================================================

SELECT
    p.product_name,
    p.category,
    SUM(t.quantity) AS total_sold,
    COALESCE(SUM(r.return_qty), 0) AS total_returned,
    ROUND(
        COALESCE(SUM(r.return_qty), 0)
        / NULLIF(SUM(t.quantity), 0) * 100
    , 1) AS return_rate_pct,
    ROUND(
        COALESCE(SUM(r.return_qty), 0) * AVG(t.selling_price)
    , 2) AS revenue_lost_to_returns
FROM transactions t
LEFT JOIN returns r
    ON t.order_id = r.order_id
    AND t.product_id = r.product_id         -- match on BOTH keys to avoid wrong joins
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY return_rate_pct DESC;

-- INTERPRETATION:
-- LEFT JOIN used because products with 0 returns would be excluded by INNER JOIN
-- COALESCE converts NULL return quantities to 0 for products with no returns
-- return_rate_pct > 25% is typically a red flag in retail
-- revenue_lost_to_returns shows financial impact of returns in absolute terms


-- ============================================================
-- QUERY 4: Category-Level P&L
-- Business Question: Which product categories are net profitable
--                    vs net loss-making overall?
-- Techniques: GROUP BY, SUM, CASE WHEN for labels
-- ============================================================


SELECT
    p.category,
    SUM(t.quantity * t.selling_price) AS total_revenue,
    SUM(t.quantity * p.cost_price) AS total_cost,
    SUM(t.quantity * (t.selling_price - p.cost_price)) AS total_profit,
    ROUND(
        SUM(t.quantity * (t.selling_price - p.cost_price))
        / NULLIF(SUM(t.quantity * t.selling_price), 0) * 100
    , 1) AS margin_pct,
    CASE
        WHEN SUM(t.quantity * (t.selling_price - p.cost_price)) > 0 THEN 'Profitable'
        ELSE 'Loss-Making'
    END AS category_status
FROM transactions t
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY p.category
ORDER BY total_profit DESC;

-- INTERPRETATION:
-- CASE WHEN creates a business-readable label directly in the query result
-- category_status = 'Loss-Making' means the entire category is a net loss
-- ORDER BY total_profit DESC shows best performing categories at top, worst at bottom
-- This query produces a board-level Category P&L summary table


-- ============================================================
-- QUERY 5: Top Customer Profitability
-- Business Question: Are your highest-spending customers
--                    actually your most profitable ones?
-- Techniques: CTE, INNER JOIN x2, GROUP BY, RANK() Window Function
-- ============================================================

WITH customer_summary AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        c.region,
        SUM(t.quantity * t.selling_price) AS revenue,
        SUM(t.quantity * (t.selling_price - p.cost_price)) AS profit
    FROM transactions t
    INNER JOIN products p ON t.product_id = p.product_id
    INNER JOIN customers c ON t.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name, c.segment, c.region
)
SELECT
    *,
    RANK() OVER (ORDER BY revenue DESC)     AS revenue_rank,
    RANK() OVER (ORDER BY profit DESC)      AS profit_rank,
    -- customers where revenue_rank is much better than profit_rank are value-destroyers
    (RANK() OVER (ORDER BY revenue DESC)) - (RANK() OVER (ORDER BY profit DESC)) AS rank_gap   -- positive = revenue rank better than profit rank
FROM customer_summary
ORDER BY profit_rank ASC;

-- INTERPRETATION:
-- revenue_rank vs profit_rank comparison is the key insight
-- Large positive rank_gap means customer spends a lot but generates little profit
-- These are typically heavy discount buyers or high-return customers
-- Focus loyalty programs on customers where profit_rank is high (low number = top rank)


-- ============================================================
-- QUERY 6: Seasonal Loss Patterns
-- Business Question: Which months show the worst margin performance
--                    and how does it compare to the previous month?
-- Techniques: CTE, DATEPART, GROUP BY, LAG() Window Function
-- ============================================================

WITH monthly_metrics AS (
    SELECT TOP 5
        YEAR(t.order_date) AS yr,
        MONTH(t.order_date) AS mth,
        SUM(t.quantity * t.selling_price)   AS revenue,
        ROUND(
            SUM(t.quantity * (t.selling_price - p.cost_price))
            / NULLIF(SUM(t.quantity * t.selling_price), 0) * 100
        , 1)                    AS margin_pct
    FROM transactions t
    INNER JOIN products p ON t.product_id = p.product_id
    GROUP BY YEAR(t.order_date), MONTH(t.order_date)
)
SELECT
    yr,
    mth,
    revenue,
    margin_pct,
    LAG(margin_pct, 1) OVER (ORDER BY yr, mth)   AS prev_month_margin,
    margin_pct - LAG(margin_pct, 1) OVER (ORDER BY yr, mth) AS margin_change
FROM monthly_metrics
ORDER BY yr, mth;

-- INTERPRETATION:
-- LAG(margin_pct, 1) looks back 1 row to get previous month's margin
-- margin_change = current - previous: negative means margin dropped month-over-month
-- Look for patterns: festive months (Oct-Dec in India) often show negative margin_change
-- This reveals structural loss months that need proactive discount floor policies next year


-- ============================================================
-- QUERY 7: Hidden Loss-Maker Composite Score
-- Business Question: Which products score HIGH RISK across
--                    ALL THREE dimensions simultaneously?
-- Techniques: 3 chained CTEs, INNER JOINs, composite score, CASE WHEN risk labels
-- ============================================================

WITH discount_scores AS (
    -- CTE 1: Normalize discount risk to 0-100 scale
    -- 60% is used as max expected discount (adjust based on your data)
    SELECT
        product_id,
        AVG(discount_pct) * 100 / 60.0 AS disc_score
    FROM products
    GROUP BY product_id
),

return_scores AS (
    -- CTE 2: Calculate return rate per product as 0-100 risk score
    SELECT
        t.product_id,
        COALESCE(SUM(r.return_qty), 0)
        / NULLIF(SUM(t.quantity), 0) * 100  AS ret_score
    FROM transactions t
    LEFT JOIN returns r
        ON t.order_id = r.order_id
        AND t.product_id = r.product_id
    GROUP BY t.product_id
),

margin_scores AS (
    -- CTE 3: Convert low margin into a high risk score
    -- (1 - margin) means lower margin = higher score = higher risk
    SELECT
        p.product_id,
        (1 - AVG(
            (t.selling_price - p.cost_price)
            / NULLIF(t.selling_price, 0)
        )) * 100  AS marg_score
    FROM transactions t
    INNER JOIN products p ON t.product_id = p.product_id
    GROUP BY p.product_id
)

-- FINAL: Join all 3 CTEs and calculate composite score
SELECT
    p.product_name,
    p.category,
    ROUND(d.disc_score, 1) AS discount_risk_score,
    ROUND(r.ret_score, 1)  AS return_risk_score,
    ROUND(m.marg_score, 1) AS margin_risk_score,
    ROUND((d.disc_score + r.ret_score + m.marg_score) / 3, 1)  AS composite_score,
    CASE
        WHEN ROUND((d.disc_score + r.ret_score + m.marg_score) / 3, 1) > 60 THEN 'HIGH RISK'
        WHEN ROUND((d.disc_score + r.ret_score + m.marg_score) / 3, 1) > 35 THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END  AS risk_label
FROM products p
INNER JOIN discount_scores d ON p.product_id = d.product_id
INNER JOIN return_scores   r ON p.product_id = r.product_id
INNER JOIN margin_scores   m ON p.product_id = m.product_id
ORDER BY composite_score DESC;

-- INTERPRETATION:
-- composite_score = average of the 3 normalized risk scores
-- HIGH RISK (>60)   : Immediate action — reprice, review returns, consider discontinuation
-- MEDIUM RISK (>35) : Monitor closely — apply targeted discount caps
-- LOW RISK (<=35)   : Healthy products — no immediate action needed
-- Top rows are your Hidden Loss-Makers — act on these first


-- ============================================================
-- END OF SCRIPT
-- ============================================================
