-- =====================================================================
-- File        : database/dml/05_staging_load.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Step 1 of 3 of the load. Reads the untouched raw files in
--               data/raw/ through two external tables and copies them,
--               still as text, into staging tables. Nothing is cleaned
--               here; the raw files are never edited.
-- Run after   : database/ddl/04_view.sql
-- Input       : &raw_dir = full path of the repo's data\raw folder on the
--               database machine, e.g. C:\Users\<you>\Qn\repo\data\raw
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

ACCEPT raw_dir CHAR PROMPT 'Full path of data\raw folder: '
CREATE OR REPLACE DIRECTORY rosts_raw_dir AS '&raw_dir';

BEGIN
  FOR t IN (SELECT table_name FROM user_tables
             WHERE table_name IN ('STG_RECEIPT_EXT','STG_PRODUCT_EXT',
                                  'STG_RECEIPT','STG_PRODUCT'))
  LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(t.table_name) || ' PURGE';
  END LOOP;
END;
/

-- Receipts: every daily file, 11 columns, header skipped.
-- Records end at LF; a CR left by Windows line endings is stripped in 06_clean.sql.
CREATE TABLE stg_receipt_ext (
  outlet           VARCHAR2(20),
  sale_date        VARCHAR2(20),
  sale_time        VARCHAR2(20),
  net_sales        VARCHAR2(30),
  tax              VARCHAR2(30),
  total_amount     VARCHAR2(30),
  receipt_number   VARCHAR2(40),
  items            VARCHAR2(400),
  total_item       VARCHAR2(10),
  payment_method   VARCHAR2(20),
  use_loyalty_card VARCHAR2(10)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY rosts_raw_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY 0x'0A'
    SKIP 1
    BADFILE rosts_raw_dir:'stg_receipt.bad'
    LOGFILE rosts_raw_dir:'stg_receipt.log'
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('pos_shop001_2025-*.csv')
)
REJECT LIMIT UNLIMITED;

-- Product catalogue: ProductId, ProductName, Variant, Category, Price, Description
CREATE TABLE stg_product_ext (
  product_id    VARCHAR2(10),
  product_name  VARCHAR2(120),
  variant       VARCHAR2(80),
  category      VARCHAR2(60),
  price         VARCHAR2(30),
  description   VARCHAR2(1000)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY rosts_raw_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY 0x'0A'
    SKIP 1
    BADFILE rosts_raw_dir:'stg_product.bad'
    LOGFILE rosts_raw_dir:'stg_product.log'
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('products_catalog.csv')
)
REJECT LIMIT UNLIMITED;

-- Copy to ordinary staging tables (text only, same values)
CREATE TABLE stg_receipt TABLESPACE queen_restaurant_data AS
  SELECT ROWNUM AS stg_row, e.* FROM stg_receipt_ext e;
CREATE TABLE stg_product TABLESPACE queen_restaurant_data AS
  SELECT ROWNUM AS stg_row, e.* FROM stg_product_ext e;

-- Evidence: rows read (expected 550 receipts and 96 products)
SELECT 'STG_RECEIPT' AS staging_table, COUNT(*) AS rows_loaded FROM stg_receipt
UNION ALL
SELECT 'STG_PRODUCT', COUNT(*) FROM stg_product;

-- Data quality counts (Phase II asks for counts, not just issues)
SELECT COUNT(*)                                                    AS receipts,
       COUNT(DISTINCT receipt_number)                              AS distinct_receipt_numbers,
       SUM(CASE WHEN TO_NUMBER(RTRIM(total_amount,CHR(13))) = 0 THEN 1 ELSE 0 END) AS zero_value_receipts,
       SUM(CASE WHEN INSTR(items, ',') > 0 THEN 1 ELSE 0 END)      AS multi_item_receipts,
       COUNT(DISTINCT payment_method)                              AS payment_spellings
  FROM stg_receipt;
