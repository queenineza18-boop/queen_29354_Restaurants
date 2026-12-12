# Project Proposal — Restaurant Order and Sales Tracking System (ROSTS)

**Student:** Queen Ineza · **ID:** 29354 · **Group:** C
**Course:** INSY 8311 Database Development with PL/SQL · **Instructor:** Eric Maniraguha
**GitHub:** https://github.com/queenineza18-boop/queen_29354_Restaurants

> Draft built from the project as implemented. Check every sentence and put it in your own words.
> The brief asks for a document of at most 2 pages in Times New Roman 12 pt, headings 13–16 pt bold,
> 1.15 line spacing, justified.

## 1. Problem statement

Most food-service businesses in Rwanda are very small: 92.2 % of establishments have fewer than
four staff (NISR, 2024). At that size, orders, bills and payments are kept on paper. The cashier
re-adds bills under pressure, receipts and payments are reconciled by hand at closing, stock is
not linked to sales, and price changes or deleted orders leave no trace. The owner answers
questions such as "what sells best?" or "when are we busiest?" from memory.

## 2. Proposed solution

An Oracle pluggable database that records orders, order lines, payments, menu prices and stock
in normalised tables, with the business rules written in PL/SQL so that no client can store a
wrong bill: totals and tax are computed by the database, overpayment and payment on a cancelled
order are refused, changes are restricted by a weekday/holiday rule, and every attempt is audited.

**Main objective:** record a restaurant's orders, bills and payments correctly and report its
sales, using real point-of-sale data.

**Specific objectives:** (1) normalise real receipts into 3NF tables; (2) compute bills and tax
in PL/SQL; (3) refuse invalid states with constraints and PL/SQL rules; (4) restrict and audit
data changes; (5) answer sales questions with analytic SQL.

## 3. Data source

*Anonymous Transactional Dataset*, version 2 (Engel et al., 2026), Mendeley Data, CC BY 4.0.
Real POS receipts of a food-and-beverage business, January–September 2025, plus a 96-product
catalogue. No personal data. The project uses one outlet's first week: 550 receipts.

## 4. Planned tables

OUTLET, STAFF, MENU_CATEGORY, MENU_ITEM, PRICE_HISTORY, INGREDIENT, MENU_ITEM_INGREDIENT,
PAYMENT_METHOD, ORDERS, ORDER_LINE, PAYMENT, STOCK_MOVEMENT, PROMOTION, ORDER_PROMOTION,
AUDIT_LOG (15 tables, 3NF).

## 5. Planned PL/SQL features

Procedures to create an order, add a line, record a payment and recalculate totals; functions
for tax, balance, item count and paid status; a package grouping the order logic; an explicit
cursor with BULK COLLECT / FORALL; window-function sales analyses; exception handling and
transactions; triggers enforcing the weekday/holiday rule with an audit log.

## 6. Innovation

A Streamlit web app connected to the PDB: a live sales dashboard, a cashier screen that records
orders by calling the PL/SQL procedures, and a security monitor on the audit log.

## 7. References

Engel, M. M., Gaol, F. L., Kurniawan, A., & Budiharto, W. (2026). *Anonymous transactional dataset* (Version 2) [Data set]. Mendeley Data. https://doi.org/10.17632/kcgf45y24m.2

Memis Kocaman, E. (2021). Operational effects of using restaurant management system: An assessment according to business features. *International Journal of Gastronomy and Food Science, 25*, 100408. https://doi.org/10.1016/j.ijgfs.2021.100408

National Institute of Statistics of Rwanda. (2024). *Establishment Census 2023*. https://statistics.gov.rw/data-sources/censuses/Establishment-Census/establishment-census-2023

Oracle. (2026a). CREATE TRIGGER statement. In *Oracle Database PL/SQL language reference, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/CREATE-TRIGGER-statement.html

Oracle. (2026b). *Simphony point of sale*. https://www.oracle.com/food-beverage/restaurant-pos-systems/simphony-pos/

Zamora Saltos, C. E., & Rodríguez Borges, C. (2024). Diseño de un sistema de gestión de inventario para un restaurante manabita. *Revista InGenio, 7*(2). https://revistas.uteq.edu.ec/index.php/ingenio/article/view/808/893

Formatted version for submission: `C_29354_Queen_ROSTS_proposal.docx` in this folder.
