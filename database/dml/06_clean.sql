-- =====================================================================
-- File        : database/dml/06_clean.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Step 2 of 3. Applies the Phase II cleaning checklist:
--               trim, strip CR, convert text to NUMBER / TIMESTAMP,
--               normalise payment codes, split the Items cell into one
--               row per item and match each item to the catalogue.
--               Every step writes its row count to STG_CLEAN_LOG.
-- Run after   : 05_staging_load.sql
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

BEGIN
  FOR t IN (SELECT table_name FROM user_tables
             WHERE table_name IN ('STG_CLEAN_LOG','STG_RECEIPT_CLEAN',
                                  'STG_PRODUCT_CLEAN','STG_LINE'))
  LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(t.table_name) || ' PURGE';
  END LOOP;
END;
/

CREATE TABLE stg_clean_log (
  step_no     NUMBER,
  step_name   VARCHAR2(80),
  row_count   NUMBER,
  logged_at   TIMESTAMP DEFAULT SYSTIMESTAMP
) TABLESPACE queen_restaurant_data;

-- 1. Products: trim, '-' variant -> NULL, price text -> NUMBER
CREATE TABLE stg_product_clean TABLESPACE queen_restaurant_data AS
SELECT TO_NUMBER(TRIM(product_id))                               AS product_id,
       TRIM(product_name)                                        AS item_name,
       NULLIF(TRIM(variant), '-')                                AS variant,
       TRIM(category)                                            AS category_name,
       TO_NUMBER(TRIM(price) DEFAULT NULL ON CONVERSION ERROR)   AS unit_price,
       SUBSTR(TRIM(RTRIM(description, CHR(13))), 1, 400)         AS description,
       -- the till prints "Name (Variant)" or just "Name"
       TRIM(product_name) || CASE WHEN NULLIF(TRIM(variant),'-') IS NOT NULL
                                  THEN ' (' || TRIM(variant) || ')' END AS till_name
  FROM stg_product;
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 1, 'products cleaned', COUNT(*) FROM stg_product_clean;

-- 2. Receipts: strip CR, Date+Time -> TIMESTAMP, amounts -> NUMBER,
--    'Cash'/'BCA' -> CASH/BCA, 0/1 -> N/Y
CREATE TABLE stg_receipt_clean TABLESPACE queen_restaurant_data AS
SELECT TRIM(receipt_number)                                               AS order_no,
       TRIM(outlet)                                                       AS outlet_code,
       TO_TIMESTAMP(TRIM(sale_date) || ' ' || TRIM(sale_time),
                    'YYYY-MM-DD HH24:MI:SS')                              AS ordered_at,
       TO_NUMBER(TRIM(net_sales))                                         AS net_amount,
       TO_NUMBER(TRIM(tax))                                               AS tax_amount,
       TO_NUMBER(TRIM(total_amount))                                      AS total_amount,
       TRIM(items)                                                        AS items,
       TO_NUMBER(TRIM(total_item))                                        AS total_item,
       UPPER(TRIM(payment_method))                                        AS method_code,
       CASE TRIM(RTRIM(use_loyalty_card, CHR(13))) WHEN '1' THEN 'Y' ELSE 'N' END AS loyalty_used
  FROM stg_receipt;
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 2, 'receipts cleaned', COUNT(*) FROM stg_receipt_clean;

-- 3. Split the Items cell: one row per item, in printed order (line_no)
CREATE TABLE stg_line TABLESPACE queen_restaurant_data AS
SELECT r.order_no,
       n.line_no,
       TRIM(REGEXP_SUBSTR(r.items, '[^,]+', 1, n.line_no)) AS till_name,
       CAST(NULL AS NUMBER)                                AS menu_item_id
  FROM stg_receipt_clean r
  JOIN (SELECT LEVEL AS line_no FROM dual CONNECT BY LEVEL <= 10) n
    ON n.line_no <= REGEXP_COUNT(r.items, ',') + 1;
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 3, 'item occurrences after split', COUNT(*) FROM stg_line;

-- 4. Match each occurrence to the catalogue by its till name
UPDATE stg_line l
   SET menu_item_id = (SELECT MIN(p.product_id)
                         FROM stg_product_clean p
                        WHERE UPPER(p.till_name) = UPPER(l.till_name));
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 4, 'item occurrences matched', COUNT(*) FROM stg_line WHERE menu_item_id IS NOT NULL;
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 5, 'item occurrences NOT matched', COUNT(*) FROM stg_line WHERE menu_item_id IS NULL;

-- 5. Receipts whose TotalItem disagrees with the split count
INSERT INTO stg_clean_log (step_no, step_name, row_count)
  SELECT 6, 'receipts where TotalItem <> split count', COUNT(*)
    FROM stg_receipt_clean r
   WHERE r.total_item <> (SELECT COUNT(*) FROM stg_line l WHERE l.order_no = r.order_no);

COMMIT;

-- Evidence
COLUMN step_name FORMAT A45
SELECT step_no, step_name, row_count FROM stg_clean_log ORDER BY step_no;

-- Anything that did not match must be fixed before 07 runs
SELECT order_no, line_no, till_name FROM stg_line WHERE menu_item_id IS NULL;
