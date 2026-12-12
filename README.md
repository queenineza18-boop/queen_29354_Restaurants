# Restaurant Order and Sales Tracking System (ROSTS)

| | |
| --- | --- |
| Student | Queen Ineza |
| Student ID | 29354 |
| Group | C |
| Course | INSY 8311 Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| PDB | `C_29354_QUEEN_RESTAURANT_DB` (Oracle Database 21c XE) |
| Schema owner | `QUEEN_ADMIN` |

A small restaurant's orders, bills, payments and stock, kept in one Oracle database with
the rules written in PL/SQL, so a cashier never does the arithmetic by hand and every
change leaves a trace.

## 1. Problem

Rwanda's food service sector is large and mostly small. The 2023 Establishment Census
counted 269,326 establishments; accommodation and food service is 23.0 % of them, and
employs 12.9 % of the country's 927,739 workers. 92.2 % of these businesses have fewer
than four staff (NISR, 2024).

At that size the work is on paper. A waiter writes on a pad, the cashier re-adds the bill,
mobile money and the cash drawer are matched at closing, and stock is counted by eye once
a week. That gives five daily problems:

1. A bill re-added under pressure is a wrong total, a dispute, or an unauthorised discount.
2. The receipt and the payment sit in different places, so the cash-up does not balance and the gap goes unnoticed.
3. Stock is not linked to sales, so milk runs out at 12:30 or is thrown away.
4. A changed price or a deleted order leaves no trace and belongs to nobody.
5. Sales questions ("best seller", "busiest hour", "last Tuesday") are answered from memory.

Research says the same. Staff in restaurants with a management system report easier work
and higher sales, but rate the technical cost high, and small restaurants are the least
positive (Memis Kocaman, 2021). A system for one restaurant has to follow that
restaurant's own process and its perishable stock or it will not be used (Zamora Saltos &
Rodríguez Borges, 2024).

## 2. Objectives

**Main objective:** build an Oracle database with PL/SQL that records a restaurant's
orders, bills and payments correctly and reports its sales, using real point-of-sale data.

**Specific objectives:**

1. Normalise real POS receipts into 15 related tables in Third Normal Form.
2. Compute bills, tax and balances in PL/SQL so totals are never re-added by hand.
3. Refuse invalid states (overpayment, payment on a cancelled order, negative prices) with database constraints and PL/SQL rules.
4. Restrict and audit data changes (weekday/holiday rule, audit log).
5. Answer sales questions (best sellers, daily takings, busiest hours) with analytic SQL.

## 3. Data source

| Item | Detail |
| --- | --- |
| Dataset | Anonymous Transactional Dataset, version 2 — https://data.mendeley.com/datasets/kcgf45y24m/2 (DOI 10.17632/kcgf45y24m.2) |
| Authors | Engel, Gaol, Kurniawan & Budiharto (2026), Mendeley Data |
| What it is | Real point-of-sale receipts from a food-and-beverage business with three outlets, January – September 2025: 53,820 receipts, 96 products |
| Licence | CC BY 4.0, reuse with attribution |
| Personal data | None. No customer name, phone or card number; only a 0/1 loyalty flag |
| Loaded here | `data/raw/pos_shop001_2025-01-02.csv` … `-07.csv` (550 receipts, SHOP001, 2–7 January 2025) and `data/raw/products_catalog.csv` (96 products), 70,421 bytes |
| Derived | Staff, ingredients and recipes do not exist in the source; they are clearly labelled sample rows |

Full description and quality counts: [data/dataset_card.md](data/dataset_card.md).

## 4. Business process (Phase I)

- Process modelled: Restaurant Order and Sales Tracking System (BPMN swimlanes: Customer, Waiter, Kitchen Staff, Cashier)
- Modelling tool: draw.io
- Published diagram link: https://drive.google.com/file/d/1u5NxWtJLkALkz_7u6xKMhuSlJt_xlZSJ/view?usp=drive_link
- Diagram (PDF): [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf)  |  Editable source: [business_process_diagram.drawio](docs/business_process/business_process_diagram.drawio)
- Explanation: [docs/business_process/](docs/business_process/)

![Business process diagram](docs/business_process/business_process_diagram.png)

## 5. Database design (Phase II and IV)

- Normalisation UNF → 3NF: [docs/design/normalization.md](docs/design/normalization.md)
- ERD (physical): [docs/design/erd.png](docs/design/erd.png) — logical ERD: [docs/design/erd_logical.png](docs/design/erd_logical.png) — editable draw.io source: [docs/design/erd_physical.drawio](docs/design/erd_physical.drawio)
- Data dictionary with types, constraints and the foreign-key decision table: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)

![ERD](docs/design/erd.png)

| Table | Holds |
| --- | --- |
| `OUTLET` | the shops |
| `STAFF` | cashiers, baristas, managers |
| `MENU_CATEGORY` | menu sections |
| `MENU_ITEM` | one row per sellable product and variant |
| `PRICE_HISTORY` | every price change |
| `INGREDIENT` | stock: unit, quantity on hand, reorder level |
| `MENU_ITEM_INGREDIENT` | the recipe, one ingredient per row |
| `PAYMENT_METHOD` | CASH, BCA, GOFOOD |
| `ORDERS` | receipt header: outlet, staff, time, status, net, tax, total |
| `ORDER_LINE` | one product on one receipt |
| `PAYMENT` | money received against a receipt |
| `STOCK_MOVEMENT` | every ingredient in and out |
| `PROMOTION` | named discount with a validity window |
| `ORDER_PROMOTION` | which discount went on which receipt |
| `AUDIT_LOG` | what changed, who changed it, when |

## 6. How to run

Prerequisite: Oracle Database 21c XE (or any 19c+ CDB) and SQL*Plus. Open a terminal in
the repository folder. Replace `<your_password>` with your own values; no password is
stored in this repository except the lab-convention admin password required by the brief.

**Phase III — create the PDB** (as SYSDBA):

```
sqlplus / as sysdba
@database/setup/01_create_pdb.sql
@database/setup/02_create_user.sql
@database/setup/03_tablespaces.sql
@database/setup/04_archive_log.sql        -- local install only: restarts the CDB
@database/setup/06_enterprise_manager.sql
@database/setup/05_verify.sql
```

**Phase IV — tables, load and tests** (as the project admin):

```
sqlplus queen_admin@localhost:1521/c_29354_queen_restaurant_db
@database/ddl/01_create_table.sql
@database/ddl/02_constraints.sql
@database/ddl/03_index.sql
@database/ddl/04_view.sql
@database/dml/05_staging_load.sql         -- asks for a folder holding a copy of data\raw
                                          -- that the Oracle service can read, e.g. C:\app\<you>\rosts_raw
@database/dml/06_clean.sql
@database/dml/07_load_tables.sql
@tests/08_constraint_test.sql
@tests/09_cascade_tests.sql
@tests/10_validation.sql
```

**Phase V — PL/SQL**: run order and design answers in [plsql/README.md](plsql/README.md);
tests in [tests/phase5/](tests/phase5/).

**Phase VI — triggers and auditing** (run after the data is loaded; from then on changes are
refused Monday to Friday, so reload only with `plsql/triggers/09_run_loader_with_bypass.sql`):

```
@plsql/triggers/00_run_all.sql            -- as queen_admin
@plsql/triggers/07_security_roles.sql     -- as SYS (see the file header)
@tests/phase6/00_run_all_tests.sql
@queries/01_dml_attempt_audit.sql
@trace/01_enable_trace.sql                -- then the tkprof commands in trace/README.md
```

**Phase VII — innovation**: see [innovation/README.md](innovation/README.md).

## 7. PL/SQL, triggers and security

| Object | Purpose |
| --- | --- |
| `PR_CREATE_ORDER` | opens a new receipt |
| `PR_ADD_ORDER_LINE` | adds a priced line to an open receipt |
| `PR_RECORD_PAYMENT` | records a payment; refuses overpayment and payment on a closed or cancelled order |
| `PR_RECALCULATE_ORDER_TOTALS` | recomputes net, tax and total from the lines (prices are tax-inclusive, 11 %) |
| `FN_CALCULATE_ORDER_TAX` | tax contained in an amount |
| `FN_GET_ORDER_BALANCE` | money still owed on a receipt |
| `FN_COUNT_ORDER_ITEMS` | items on a receipt |
| `FN_IS_ORDER_FULLY_PAID` | Y/N paid in full |
| `PKG_RESTAURANT_ORDERS` | groups the order and payment logic; constants such as the tax rate live in its spec |
| `plsql/analytics/` | explicit cursor with BULK COLLECT / FORALL, and window-function analyses |

Phase VI adds the weekday/holiday restriction triggers, the attempt log and the security
roles: see `plsql/triggers/` and `docs/phase6_report`.

## 8. Innovation

A Streamlit web app connected live to the PDB (python-oracledb, thin mode). It combines the
**user interface** and **security monitoring** options of the brief:

- **Sales dashboard:** receipts, takings, average bill, takings per day, receipts per hour, top products, low stock.
- **Cashier screen:** records an order by *calling* `PR_CREATE_ORDER` and `PKG_RESTAURANT_ORDERS`;
  prices, totals and the weekday/holiday rule are enforced by Oracle, and a refused order is rolled back.
- **Security monitor:** denied / allowed attempts from `DML_ATTEMPT_LOG`, per user per day.

Setup, run instructions and screenshots: [innovation/README.md](innovation/README.md).

## 9. Data pipeline, challenges and future work

Diagram: [docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png)

| # | Stage | In this project |
|---|---|---|
| 1 | Data source | Mendeley *Anonymous Transactional Dataset* v2 (CC BY 4.0) → `data/raw/` (7 files, 550 receipts, 96 products) |
| 2 | Quality check and design | Counts in `data/dataset_card.md`; UNF → 3NF in `docs/design/normalization.md`; ERD and data dictionary |
| 3 | Database | PDB `C_29354_QUEEN_RESTAURANT_DB`, user `QUEEN_ADMIN`, data / index / temp tablespaces |
| 4 | Cleaning and loading | External tables → staging (text) → typed and split rows → 15 tables (`database/dml/05–07`) |
| 5 | Business logic | Procedures, functions, `PKG_RESTAURANT_ORDERS`, bulk cursor, window functions |
| 6 | Rules, security, auditing | Weekday/holiday triggers, `DML_ATTEMPT_LOG`, `rosts_clerk` role, SQL-injection-safe code |
| 7 | Innovation | Streamlit app reading the views and calling the package |
| 8 | Final results | Daily takings, best sellers, busiest hours, refused-change report |

**Challenges and how they were solved**

- *Data delivered as one wide row per receipt, with several items in one text cell.* Split during cleaning into one row per item and matched every item to the catalogue (638 lines, all matched).
- *Zero-value loyalty receipts* (16) whose lines still carry prices. Loaded them as a 100 % "Loyalty redemption" promotion instead of breaking the totals rule.
- *Windows line endings* changed the raw files on checkout. Added `.gitattributes` so the raw CSVs stay byte-for-byte as downloaded.
- *Oracle could not read files in the user's home folder.* The external tables read a copy of `data/raw` in a folder the database service can access.
- *System-generated constraint names* on identity columns. Renamed automatically after creation so every constraint follows the naming convention.
- *The weekday rule also blocks the bulk loader.* A documented, admin-only bypass is used for the load, and each bypass is logged.
- *All loaded receipts are CLOSED, not PAID.* Tests that looked for PAID receipts were corrected.

**Future work**

- Connect stock to sales with a trigger on `ORDER_LINE` that writes `STOCK_MOVEMENT` and lowers `INGREDIENT.qty_on_hand`.
- Load the full nine months and three outlets (53,820 receipts) to compare outlets and months.
- Staff logins in the app with a separate database role per job (cashier, manager).
- Mobile-money payment methods used in Rwanda (MTN MoMo, Airtel Money).

## 10. References

Engel, M. M., Gaol, F. L., Kurniawan, A., & Budiharto, W. (2026). *Anonymous transactional dataset* (Version 2) [Data set]. Mendeley Data. https://doi.org/10.17632/kcgf45y24m.2

Memis Kocaman, E. (2021). Operational effects of using restaurant management system: An assessment according to business features. *International Journal of Gastronomy and Food Science, 25*, 100408. https://doi.org/10.1016/j.ijgfs.2021.100408

National Institute of Statistics of Rwanda. (2024). *Establishment Census 2023*. NISR. https://statistics.gov.rw/data-sources/censuses/Establishment-Census/establishment-census-2023

Zamora Saltos, C. E., & Rodríguez Borges, C. (2024). Diseño de un sistema de gestión de inventario para un restaurante manabita. *Revista InGenio, 7*(2). https://revistas.uteq.edu.ec/index.php/ingenio/article/view/808/893

Oracle. (2026). *Simphony point of sale*. https://www.oracle.com/food-beverage/restaurant-pos-systems/simphony-pos/

Oracle. (2021). *Oracle Database PL/SQL language reference, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/
