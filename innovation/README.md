# Innovation — ROSTS web app on the live Oracle PDB

Queen Ineza · 29354 · Group C · PDB `C_29354_QUEEN_RESTAURANT_DB`

## What it does

A small web app that makes the database usable beyond SQL Developer. It covers two of the
innovation options from the brief, **user interface** and **security monitoring**, plus a live
analytics dashboard. Every page reads the real PDB; nothing is a picture or a mock-up.

| Page | What the user sees | Database objects used |
|---|---|---|
| Sales dashboard | Receipts, takings, average bill, loyalty count; takings per day; receipts per hour; top-N products (RANK); low stock | `ORDERS`, `vw_daily_sales`, `vw_menu_sales`, `vw_low_stock` |
| Cashier — new order | Pick items and quantities, choose a payment method, place and pay the order | `PR_CREATE_ORDER`, `PKG_RESTAURANT_ORDERS.ADD_ORDER_ITEM`, `.GET_ORDER_BALANCE`, `.RECORD_PAYMENT` |
| Security monitor | Denied / allowed / bypassed attempts, denied attempts per user per day, the latest attempts, next month's holidays | `DML_ATTEMPT_LOG`, `HOLIDAYS` |

**Business rules stay in PL/SQL.** The app never computes a price or a total and never writes a
table directly: it calls the procedures. If the cashier places an order on a weekday, the Phase VI
trigger refuses it, the app shows Oracle's message, rolls the whole order back, and the denied
attempt still appears on the Security monitor page.

All queries use bind variables (`:n`, `:r`), never string concatenation, so user input cannot be
turned into SQL.

## Change from the Phase 0 plan

The Phase 0 plan named Oracle APEX. The app was built in Python Streamlit instead because APEX is not
part of the Oracle Database 21c XE installation used here and would need a separate install with
ORDS (Oracle REST Data Services). Streamlit connects to the same PDB with python-oracledb in thin mode
and still calls the PL/SQL procedures, so the rule "business rules stay in PL/SQL" is unchanged.

## Tool and version

- Python 3.11, Streamlit 1.68, python-oracledb in **thin mode** (no Oracle Client install needed), pandas
- Oracle Database 21c XE

## How to connect it to the PDB and run it

From the repository folder, in PowerShell:

```powershell
python -m venv innovation\.venv
innovation\.venv\Scripts\pip install -r innovation\requirements.txt
$env:ROSTS_DB_USER = "queen_admin"
$env:ROSTS_DB_PASSWORD = "<your_password>"
$env:ROSTS_DB_DSN = "localhost:1521/c_29354_queen_restaurant_db"
innovation\.venv\Scripts\streamlit run innovation\app.py
```

The browser opens at http://localhost:8501. The password is read from the environment and is
never stored in the repository (`innovation/.venv/` and any `.env` file are git-ignored).

## Demonstration script (for the final presentation)

1. **Dashboard:** 550 receipts and 13.54 M IDR, the same figures as `tests/10_validation.sql`.
2. **Cashier on a weekday:** add two items and press *Place order and pay*. Oracle refuses with
   ORA-20501 (weekday rule) and nothing is saved.
3. **Security monitor:** the denied attempt appears at the top of *Latest attempts* with your
   user name and time.
4. **Cashier on a weekend:** the same order is accepted, priced by the database and marked PAID.

## Screenshots

In `innovation/screenshots/` (captured live on 2026-12-12):

- `01_dashboard.png`: sales dashboard
- `02_cashier_screen.png`: cashier screen
- `04_security_monitor.png`: security monitor with the DENIED / ALLOWED / BYPASSED rows written by the Phase VI tests

Open a page directly with `?page=dashboard`, `?page=cashier` or `?page=security`.
