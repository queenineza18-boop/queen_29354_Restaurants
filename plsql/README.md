# Phase V – PL/SQL Development

**Project Title:** Restaurant Order and Sales Tracking System (ROSTS)  
**Student Name:** Queen Ineza  
**Student ID:** 29354  
**Group:** C  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Database:** Oracle Database 21c XE, PDB `C_29354_QUEEN_RESTAURANT_DB`, schema `QUEEN_ADMIN`

## 1. Project Overview

ROSTS uses Oracle PL/SQL to automate the restaurant's order work: creating orders, adding order lines, recording payments, recalculating totals and analysing sales. The data is 550 real receipts (2–7 January 2025, 638 lines). Menu prices are **tax-inclusive** at 11 %, so the lines add up to the receipt total and net/tax are split out of it (23 000 = 20 720.721 + 2 279.279).

## 2. PL/SQL Objects and Run Order

Run as `QUEEN_ADMIN` in this order (the package uses the standalone objects):

| # | Script | Object | Kind |
|---|---|---|---|
| 1 | `functions/01_fn_calculate_order_tax.sql` | `FN_CALCULATE_ORDER_TAX` | Function – calculation |
| 2 | `functions/02_fn_get_order_balance.sql` | `FN_GET_ORDER_BALANCE` | Function – lookup |
| 3 | `functions/03_fn_count_order_items.sql` | `FN_COUNT_ORDER_ITEMS` | Function – lookup |
| 4 | `functions/04_fn_is_order_fully_paid.sql` | `FN_IS_ORDER_FULLY_PAID` | Function – validation |
| 5 | `procedures/01_pr_create_order.sql` | `PR_CREATE_ORDER` | Procedure (IN, OUT) |
| 6 | `procedures/02_pr_add_order_line.sql` | `PR_ADD_ORDER_LINE` | Procedure (IN, OUT) |
| 7 | `procedures/03_pr_record_payment.sql` | `PR_RECORD_PAYMENT` | Procedure (IN, OUT) |
| 8 | `procedures/04_pr_recalculate_order_totals.sql` | `PR_RECALCULATE_ORDER_TOTALS` | Procedure (IN, IN OUT) |
| 9 | `packages/01_pkg_restaurant_orders.sql` | `PKG_RESTAURANT_ORDERS` | Package spec + body |
| 10 | `analytics/01_cursor_bulk_collect.sql` | anonymous block | Explicit cursor, BULK COLLECT LIMIT, FORALL, SAVEPOINT |
| 11 | `analytics/02_window_functions.sql` | 5 queries | Window functions |

Tests are in `../tests/phase5/` (see `test_results.md` there).

## 3. Design Questions

### 1. What business problem does each subprogram solve, and why does the logic belong in the database?

| Subprogram | Business problem |
|---|---|
| `PR_CREATE_ORDER` | Opens a new receipt for an outlet/staff member with zero totals and validated status/loyalty flag. |
| `PR_ADD_ORDER_LINE` | Adds a menu item to an OPEN order, copying the current price so later price changes don't alter old receipts. |
| `PR_RECORD_PAYMENT` | Records a BCA/CASH/GOFOOD payment, refuses overpayment and payment on closed/cancelled orders, marks the order PAID when settled. |
| `PR_RECALCULATE_ORDER_TOTALS` | Rebuilds an order's net/tax/total from its lines so the header always matches the lines. |
| `FN_CALCULATE_ORDER_TAX` | Tax on a net amount at a given rate. |
| `FN_GET_ORDER_BALANCE` | What the customer still owes. |
| `FN_COUNT_ORDER_ITEMS` | How many lines an order has (empty orders return 0). |
| `FN_IS_ORDER_FULLY_PAID` | 1/0 flag the till can check before closing an order. |
| `PKG_RESTAURANT_ORDERS` | Groups the order + payment workflow and its constants; private `lock_open_order` and `write_audit` helpers are hidden from callers. |

The logic lives in the database because every till, report and future app then follows the same rules; the rules sit next to the data, run inside one transaction with row locks (`FOR UPDATE`), and cannot be skipped by a client that forgets them.

### 2. How does the code survive changes to column data types or sizes?

Parameters and variables are declared with `%TYPE` (e.g. `p_order_id ORDERS.ORDER_ID%TYPE`, `v_unit_price MENU_ITEM.UNIT_PRICE%TYPE`) and whole rows with `%ROWTYPE` (`v_order ORDERS%ROWTYPE`, `v_item MENU_ITEM%ROWTYPE` in the package). If `ORDERS.NET_AMOUNT` changes from `NUMBER(12,3)` to `NUMBER(14,3)`, the objects recompile with the new size and no code changes.

### 3. Which values might change, and how is hard-coding avoided?

The tax rate and status values are constants in the package spec: `PKG_RESTAURANT_ORDERS.gc_tax_rate := 0.11`, `gc_status_open`, `gc_status_paid`, `gc_pay_settled`, `gc_pay_void`. The bulk script reads `gc_tax_rate`, and `PR_RECALCULATE_ORDER_TOTALS` takes the rate as a parameter so callers pass `gc_tax_rate`. Payment methods are not hard-coded: they are checked against the `PAYMENT_METHOD` table. A change of tax rate is one edit in the spec.

### 4. What Oracle errors can each subprogram raise, and how do users get clear messages?

Predefined exceptions are caught and turned into `RAISE_APPLICATION_ERROR` messages; business rules use user-defined exceptions (`e_order_not_payable`, `e_overpayment`, `e_order_not_open`, `e_bulk_errors` with `PRAGMA EXCEPTION_INIT(-24381)`).

| Subprogram | Error codes and messages |
|---|---|
| `PR_CREATE_ORDER` | -20001..-20005 missing/invalid input; -20006 `DUP_VAL_ON_INDEX` duplicate ID/number; -20007 `VALUE_ERROR` |
| `PR_ADD_ORDER_LINE` | -20011 quantity ≤ 0; -20012 order not OPEN; -20013 item inactive; -20014 `NO_DATA_FOUND` order/item; -20015 duplicate line; -20016 `VALUE_ERROR` |
| `PR_RECORD_PAYMENT` | -20021 amount ≤ 0; -20022 bad status; -20023 unknown method; -20024 order CLOSED/CANCELLED; -20025 overpayment; -20026 order not found; -20027 duplicate payment ID; -20028 `VALUE_ERROR` |
| `PR_RECALCULATE_ORDER_TOTALS` | -20031 bad tax rate; -20032 order not OPEN; -20033 not found; -20034 `VALUE_ERROR` |
| `FN_CALCULATE_ORDER_TAX` | -20101 bad amount; -20102 bad rate; -20103 `VALUE_ERROR` |
| `FN_GET_ORDER_BALANCE` | -20111 null ID; -20112 overpaid; -20113 not found; -20114 `VALUE_ERROR` |
| `FN_COUNT_ORDER_ITEMS` | -20121 null ID; -20122 `VALUE_ERROR` |
| `FN_IS_ORDER_FULLY_PAID` | -20131 null ID; -20132 not found; -20133 `VALUE_ERROR` |
| `PKG_RESTAURANT_ORDERS` | Reuses the codes above so a message means the same thing everywhere. |

`WHEN OTHERS THEN RAISE` re-raises anything unexpected so it is never silently swallowed.

### 5. Where does COMMIT happen, and why?

**Never inside the procedures or the package – always in the caller.** One business action (create order → add lines → pay) is several calls; if the third fails, the caller rolls back all of them and no half-paid order is left. The procedures only lock rows (`FOR UPDATE`) and change data. The only COMMIT in Phase V code is in `analytics/01_cursor_bulk_collect.sql`, which is itself the caller: it sets `SAVEPOINT sp_before_bulk`, does the FORALL update, and either `ROLLBACK TO SAVEPOINT` (dry run, the default, or on error) or `COMMIT`. `tests/phase5/06_test_rollback.sql` proves a failed transaction leaves the data unchanged.

### 6. What do the window-function results tell the business?

1. **DENSE_RANK per category** – the top 3 items in each category: what to keep in stock and promote.
2. **ROW_NUMBER / RANK per day** – the biggest receipts each day; RANK shows ties, ROW_NUMBER gives one winner. Shows what group/large orders look like.
3. **LAG / LEAD per outlet** – day-over-day revenue change, so a bad day is spotted quickly.
4. **Running SUM** – how revenue builds over the week and what % of the week was reached by each day: supports cash-flow and target tracking.
5. **RANK of hours** – the busiest hours, for staff scheduling.

### 7. How do you prove every object compiled without errors?

```sql
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY')
 ORDER BY object_type, object_name;          -- all must be VALID

SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, sequence;                    -- must return no rows
```

Each script also ends with `SHOW ERRORS`. Screenshots of both queries go in the screenshots folder.

### 8. Naming convention

| Prefix | Used for | Example |
|---|---|---|
| `PR_` | Standalone procedures | `PR_RECORD_PAYMENT` |
| `FN_` | Standalone functions | `FN_GET_ORDER_BALANCE` |
| `PKG_` | Packages | `PKG_RESTAURANT_ORDERS` |
| `gc_` | Package (global) constants | `gc_tax_rate` |
| `c_` | Cursors and local constants | `c_mismatched_orders`, `c_batch_size` |
| `e_` | User-defined exceptions | `e_overpayment` |
| `p_` | Parameters | `p_order_id` |
| `v_` | Local variables | `v_line_total` |
| `t_` | Collection types | `t_order_ids` |
| `sp_` | Savepoints | `sp_before_bulk` |

Prefixes show at a glance what a name is and stop a variable from shadowing a column (`p_order_id` vs `ORDER_ID`).

## 4. Testing Strategy

`tests/phase5/` holds one script per subprogram with **normal**, **edge** and **invalid** cases, plus a rollback test. Every test block ends in `ROLLBACK`, so the real receipts are never changed. Expected and actual results are recorded in `tests/phase5/test_results.md`.

## 5. Notes

- The bulk script compares each header with `ROUND(SUM(line_total))`. Receipts with a promotion or loyalty discount may legitimately differ from their lines, which is why it runs as a dry run by default; review its output before setting `c_dry_run := FALSE`.
