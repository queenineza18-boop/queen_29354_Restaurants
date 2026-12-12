-- =====================================================
-- File: 02_window_functions.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Five window-function analyses on the real receipts
--              (2-7 January 2025). Each starts with the business
--              question it answers.
-- =====================================================

SET LINESIZE 200
SET PAGESIZE 100


-- 1. DENSE_RANK()
-- Business question: Which are the top 3 best-selling items in each
-- menu category, so the manager knows what to keep in stock and
-- feature on the menu board?
SELECT *
FROM (
    SELECT
        CATEGORY_NAME,
        ITEM_NAME,
        VARIANT,
        UNITS_SOLD,
        REVENUE,
        DENSE_RANK() OVER (
            PARTITION BY CATEGORY_NAME
            ORDER BY UNITS_SOLD DESC
        ) AS RANK_IN_CATEGORY
    FROM VW_MENU_SALES
)
WHERE RANK_IN_CATEGORY <= 3
ORDER BY CATEGORY_NAME, RANK_IN_CATEGORY;


-- 2. ROW_NUMBER() and RANK()
-- Business question: What were the three biggest receipts on each
-- trading day, and how does RANK treat receipts with the same value?
SELECT *
FROM (
    SELECT
        TRUNC(ORDERED_AT) AS SALE_DAY,
        ORDER_NO,
        TOTAL_AMOUNT,
        ROW_NUMBER() OVER (
            PARTITION BY TRUNC(ORDERED_AT)
            ORDER BY TOTAL_AMOUNT DESC, ORDER_NO
        ) AS ROW_NUM,
        RANK() OVER (
            PARTITION BY TRUNC(ORDERED_AT)
            ORDER BY TOTAL_AMOUNT DESC
        ) AS ORDER_RANK
    FROM ORDERS
    WHERE STATUS <> 'CANCELLED'
)
WHERE ROW_NUM <= 3
ORDER BY SALE_DAY, ROW_NUM;


-- 3. LAG() and LEAD()
-- Business question: Is each outlet's daily revenue going up or down
-- compared with the day before, and what came the day after?
SELECT
    OUTLET_CODE,
    SALE_DAY,
    RECEIPTS,
    TOTAL_AMOUNT,
    LAG(TOTAL_AMOUNT) OVER (
        PARTITION BY OUTLET_CODE ORDER BY SALE_DAY
    ) AS PREVIOUS_DAY_AMOUNT,
    TOTAL_AMOUNT - LAG(TOTAL_AMOUNT) OVER (
        PARTITION BY OUTLET_CODE ORDER BY SALE_DAY
    ) AS CHANGE_VS_PREVIOUS_DAY,
    LEAD(TOTAL_AMOUNT) OVER (
        PARTITION BY OUTLET_CODE ORDER BY SALE_DAY
    ) AS NEXT_DAY_AMOUNT
FROM VW_DAILY_SALES
ORDER BY OUTLET_CODE, SALE_DAY;


-- 4. SUM() OVER() - running total
-- Business question: How does revenue build up across the week, and
-- what share of the week's revenue had been reached by each day?
SELECT
    OUTLET_CODE,
    SALE_DAY,
    TOTAL_AMOUNT,
    SUM(TOTAL_AMOUNT) OVER (
        PARTITION BY OUTLET_CODE
        ORDER BY SALE_DAY
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RUNNING_TOTAL,
    ROUND(100 * SUM(TOTAL_AMOUNT) OVER (
                    PARTITION BY OUTLET_CODE
                    ORDER BY SALE_DAY
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
              / SUM(TOTAL_AMOUNT) OVER (PARTITION BY OUTLET_CODE), 1)
        AS PCT_OF_WEEK
FROM VW_DAILY_SALES
ORDER BY OUTLET_CODE, SALE_DAY;


-- 5. RANK() with an aggregate
-- Business question: Which hour of the day brings the most receipts,
-- so the manager can schedule baristas and cashiers for the rush?
SELECT
    TO_CHAR(ORDERED_AT, 'HH24') AS HOUR_OF_DAY,
    COUNT(*)                     AS RECEIPTS,
    SUM(TOTAL_AMOUNT)            AS REVENUE,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS BUSY_RANK
FROM ORDERS
WHERE STATUS <> 'CANCELLED'
GROUP BY TO_CHAR(ORDERED_AT, 'HH24')
ORDER BY BUSY_RANK, HOUR_OF_DAY;
