
Student Name: Queen Ineza
Student ID: 29354
Group: C
Project: Restaurant Order and Sales Tracking System
Description: Demonstration of SQL Window Functions
File Name: 02_window_functions.sql

-- 1. ROW_NUMBER()
-- Assigns a unique sequential number to each order.
SELECT
    ORDER_NO,
    TOTAL_AMOUNT,
    ROW_NUMBER() OVER (
        ORDER BY TOTAL_AMOUNT DESC
    ) AS ROW_NUM
FROM ORDERS;


-- 2. RANK()
-- Ranks orders according to their total amount.
SELECT
    ORDER_NO,
    TOTAL_AMOUNT,
    RANK() OVER (
        ORDER BY TOTAL_AMOUNT DESC
    ) AS ORDER_RANK
FROM ORDERS;


-- 3. DENSE_RANK()
-- Ranks orders without skipping rank numbers.
SELECT
    ORDER_NO,
    TOTAL_AMOUNT,
    DENSE_RANK() OVER (
        ORDER BY TOTAL_AMOUNT DESC
    ) AS DENSE_RANK_RESULT
FROM ORDERS;


-- 4. LAG()
-- Displays the previous order's total amount.
SELECT
    ORDER_NO,
    TOTAL_AMOUNT,
    LAG(TOTAL_AMOUNT) OVER (
        ORDER BY ORDERED_AT
    ) AS PREVIOUS_AMOUNT
FROM ORDERS;


-- 5. SUM() OVER()
-- Calculates the running total of order amounts.
SELECT
    ORDER_NO,
    TOTAL_AMOUNT,
    SUM(TOTAL_AMOUNT) OVER (
        ORDER BY ORDERED_AT
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS RUNNING_TOTAL
FROM ORDERS;
