# Phase V – Test Results

**Student:** Queen Ineza (29354), Group C – ROSTS  
**PDB / schema:** `C_29354_QUEEN_RESTAURANT_DB` / `QUEEN_ADMIN`

Run each script in `tests/phase5/` in order with `SET SERVEROUTPUT ON`, after all `plsql/` objects are installed. Every block ends in `ROLLBACK`, so the 550 real receipts are not changed. Results below were recorded on 2026-12-12 against the PDB; the full printed output of each script is in `tests/phase5/output/`.

| ID | Object | Type | Input | Expected | Actual | Pass |
|---|---|---|---|---|---|---|
| T1.1 | PR_CREATE_ORDER | Normal | new OPEN order 9900001 | "Order created successfully", status OPEN, total 0 | Order created successfully. Order ID: 9900001, status=OPEN total=0 | Y |
| T1.2 | PR_CREATE_ORDER | Edge | padded order no, `' open'`, `'y'` | order_no trimmed, status OPEN, loyalty Y | order_no=[T5-9900002] status=OPEN loyalty=Y | Y |
| T1.3 | PR_CREATE_ORDER | Invalid | loyalty `'X'` | ORA-20005 Loyalty value must be Y or N | ORA-20005: Loyalty value must be Y or N. | Y |
| T1.4 | PR_CREATE_ORDER | Invalid | duplicate order number | ORA-20006 Duplicate order ID or order number | ORA-20006: Duplicate order ID or order number. | Y |
| T1.5 | PR_CREATE_ORDER | Invalid | NULL order number | ORA-20002 Order number is required | ORA-20002: Order number is required. | Y |
| T2.1 | PR_ADD_ORDER_LINE | Normal | qty 2 of an active item | line_total = 2 × unit_price | Line total: 10000, expected 10000 got 10000 | Y |
| T2.2 | PR_ADD_ORDER_LINE | Edge | qty 0.5 | line added, total = round(0.5 × price, 2) | Order item added. Line total: 2500 | Y |
| T2.3 | PR_ADD_ORDER_LINE | Invalid | qty 0 | ORA-20011 Quantity must be greater than zero | ORA-20011: Quantity must be greater than zero. | Y |
| T2.4 | PR_ADD_ORDER_LINE | Invalid | menu item -1 | ORA-20014 Order or menu item was not found | ORA-20014: Order or menu item was not found. | Y |
| T2.5 | PR_ADD_ORDER_LINE | Invalid | duplicate line_no 1 | ORA-20015 Duplicate order line ID or line number | ORA-20015: Duplicate order line ID or line number. | Y |
| T2.6 | PR_ADD_ORDER_LINE | Invalid | real CLOSED receipt | ORA-20012 Items can only be added to open orders | ORA-20012: Items can only be added to open orders. | Y |
| T3.1 | PR_RECORD_PAYMENT | Normal | half the total, CASH | "Payment recorded", status stays OPEN | Payment recorded. Amount paid: 5000, status=OPEN | Y |
| T3.2 | PR_RECORD_PAYMENT | Edge | exact remaining balance, `'bca'` | status PAID, balance 0 | Payment recorded. Amount paid: 10000, status=PAID balance=0 | Y |
| T3.3 | PR_RECORD_PAYMENT | Edge | VOID payment 1000 | stored, amount_paid unchanged | Payment recorded (VOID). Amount paid stays 10000 | Y |
| T3.4 | PR_RECORD_PAYMENT | Invalid | 1000 on a fully paid order | ORA-20025 Payment ... exceeds the balance | ORA-20025: Payment of 1000 exceeds the balance of 0. | Y |
| T3.5 | PR_RECORD_PAYMENT | Invalid | method BITCOIN | ORA-20023 Unknown payment method | ORA-20023: Unknown payment method: BITCOIN | Y |
| T3.6 | PR_RECORD_PAYMENT | Invalid | amount -5 | ORA-20021 Payment amount must be greater than zero | ORA-20021: Payment amount must be greater than zero. | Y |
| T3.7 | PR_RECORD_PAYMENT | Invalid | order -1 | ORA-20026 Order was not found | ORA-20026: Order was not found. | Y |
| T4.1 | PR_RECALCULATE_ORDER_TOTALS | Normal | order with 2 × item | total = lines, net + tax = total (sum_ok=Y) | total=10000 net=9009.009 tax=990.991 sum_ok=Y | Y |
| T4.2 | PR_RECALCULATE_ORDER_TOTALS | Edge | order with no lines, p_total 999 in | p_total out 0, items 0 | empty order total=0 items=0 | Y |
| T4.3 | PR_RECALCULATE_ORDER_TOTALS | Invalid | tax rate 1.5 | ORA-20031 Tax rate must be between 0 and 1 | ORA-20031: Tax rate must be between 0 and 1. | Y |
| T4.4 | PR_RECALCULATE_ORDER_TOTALS | Invalid | real CLOSED receipt | ORA-20032 Only open orders ... | ORA-20032: Only open orders can have their totals recalculated. | Y |
| T4.5a/b/c | FN_CALCULATE_ORDER_TAX | Normal / Edge / Invalid | 20720.721; 0; -1 | 2279.279; 0; ORA-20101 | 2279.279; 0; ORA-20101: Net amount cannot be negative or null. | Y |
| T4.6a/b/c | FN_GET_ORDER_BALANCE | Normal / Edge / Invalid | real CLOSED receipt; new unpaid order; -1 | 0; = order total; ORA-20113 | 0; 10000; ORA-20113: Order was not found. | Y |
| T4.7a/b | FN_COUNT_ORDER_ITEMS | Normal / Invalid | test order; NULL | 1; ORA-20121 | 1; ORA-20121: Order ID is required. | Y |
| T4.8a/b/c | FN_IS_ORDER_FULLY_PAID | Normal / Edge / Invalid | real CLOSED receipt; empty order; -1 | 1; 0; ORA-20132 | 1; 0; ORA-20132: Order was not found. | Y |
| T5.1 | PKG.ADD_ORDER_ITEM | Normal | qty 3 | line added and header total updated | Line total: 15000, order total: 15000 | Y |
| T5.2 | PKG.GET_ORDER_BALANCE | Normal | new order | balance = total | balance=15000 | Y |
| T5.3 | PKG.RECORD_PAYMENT | Edge | full balance, GOFOOD | fully_paid=1, audit_rows=1 | Amount paid: 15000, fully_paid=1 audit_rows=1 | Y |
| T5.4 | PKG.ADD_ORDER_ITEM | Invalid | order now PAID | ORA-20012 | ORA-20012: Items can only be added to open orders. | Y |
| T5.5 | PKG spec constant | Normal | gc_tax_rate | .11 | gc_tax_rate=.11 | Y |
| T5.6 | PKG private `lock_open_order` | Invalid | call from outside | PLS-00302 component must be declared | PLS-00302: component LOCK_OPEN_ORDER must be declared | Y |
| T6 | Rollback test | Transaction | create + line + overpayment, ROLLBACK TO SAVEPOINT | ORDERS / ORDER_LINE / PAYMENT counts identical before and after; LEFTOVER_TEST_ORDERS = 0 | ORDERS 550/550, ORDER_LINE 638/638, PAYMENT 550/550, ROLLBACK TEST PASSED, LEFTOVER_TEST_ORDERS 0 | Y |
| B1 | analytics/01_cursor_bulk_collect.sql | Dry run | all orders | prints mismatched/updated counts, rolls back to sp_before_bulk | 550 orders, 16 mismatched headers found, 16 updated in bulk, rolled back to sp_before_bulk | Y |
| C1 | All objects | Compile | USER_OBJECTS / USER_ERRORS | all VALID, no rows in USER_ERRORS | All 106 objects VALID, 0 rows in USER_ERRORS | Y |
