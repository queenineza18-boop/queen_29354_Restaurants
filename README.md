# Restaurant Order and Sales Tracking System (ROSTS)

Queen Ineza · Student ID 29354 · Group C
INSY 8311 Database Development with PL/SQL · Instructor: Eric Maniraguha

A small restaurant's orders, bills, payments and stock, kept in one Oracle database with
the rules written in PL/SQL, and a browser screen on top so a cashier never does the
arithmetic by hand.

## 1. Problem

Rwanda's food service sector is large and mostly small. The 2023 Establishment Census
counted 269,326 establishments; accommodation and food service is 23.0 % of them, and
employs 12.9 % of the country's 927,739 workers. 92.2 % of these businesses have fewer
than four staff (NISR, 2024)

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
Rodríguez Borges, 2024). One database with the logic inside it, reached from a free
browser screen, needs no licence per till and no separate server.

## 2. Solution

One Oracle pluggable database, `grpc_29354_queen_rosts_db`, with fifteen normalised
tables and every rule in PL/SQL, so a wrong state cannot be stored by any client.

- **Billing.** `sp_place_order` writes the receipt and its lines in one transaction; a trigger prices each line from `MENU_ITEM`, a function computes net, tax and total.
- **Stock.** Each sold line writes a `STOCK_MOVEMENT` row and lowers `INGREDIENT.qty_on_hand` through the recipe table; if the stock cannot cover the line the order is rolled back (`-20001`).
- **Payment.** `sp_record_payment` records money against a receipt; triggers refuse a payment on a cancelled order (`-20003`), a payment above the bill (`-20004`), and any edit to a paid order (`-20002`).
- **Discounts.** Anything above 20 % needs the `MANAGER` role (`-20005`).
- **Audit.** `AUDIT_LOG` keeps the old value, the new value, the database user and the time for price changes, deletions and refused operations.
- **Reporting.** `v_daily_sales`, `v_top_items`, `v_low_stock` and `v_audit_recent` feed the dashboard; the manager reads SQL, not a spreadsheet.

## 3. Data source

| Item | Detail |
| --- | --- |
| Dataset | Anonymous Transactional Dataset, version 2 |
| Authors | Engel, Gaol, Kurniawan & Budiharto (2026), Mendeley Data |
| What it is | Real point-of-sale receipts from a food-and-beverage business with three outlets, 2 January – 30 September 2025: 53,820 receipts, 96 products, 3 payment methods, 11 % tax |
| Licence | CC BY 4.0, reuse with attribution |
| Personal data | None. No customer name, phone or card number; only a 0/1 loyalty flag |
| Loaded here | `data/raw/pos_shop001_2025-01-0{2..7}.csv` (550 receipts, 2–7 January 2025) and `data/raw/products_catalog.csv` (96 products) |
| Derived | Recipes, ingredients, stock and staff do not exist in the source; they are clearly labelled sample data (`record_source = DERIVED`) |

The real rows give the system its facts: receipt numbers, timestamps, item names,
quantities, 11 % tax and totals — 13,542,000 in all. Every money figure the database
asserts is checked against them.

## 4. Tables (3NF, 15 tables)

| Table | Holds |
| --- | --- |
| `OUTLET` | the shops |
| `STAFF` | cashiers, baristas, managers |
| `MENU_CATEGORY` | coffee, tea, food, merchandise |
| `MENU_ITEM` | one row per sellable product and variant |
| `PRICE_HISTORY` | every price change, who and why |
| `INGREDIENT` | stock: unit, quantity on hand, reorder level |
| `MENU_ITEM_INGREDIENT` | the recipe, one ingredient per row |
| `PAYMENT_METHOD` | CASH, BCA and anything added later |
| `ORDERS` | receipt header: outlet, staff, time, status, net, tax, total |
| `ORDER_LINE` | one product on one receipt |
| `PAYMENT` | money received against a receipt |
| `STOCK_MOVEMENT` | every ingredient in and out |
| `PROMOTION` | named discount with a validity window |
| `ORDER_PROMOTION` | which discount went on which receipt |
| `AUDIT_LOG` | what changed, who changed it, when |
