# Final presentation — content outline (10 slides)

File name required by the brief: `C_29354_Queen_ROSTS_presentation.pptx` (save it in this folder).
This outline only lists what each slide should contain, using your project's real facts.
Build the slides yourself and say them in your own words.

| # | Slide | Content from your project |
|---|---|---|
| 1 | Title | Restaurant Order and Sales Tracking System (ROSTS) · Queen Ineza · 29354 · Group C · INSY 8311 · Eric Maniraguha · GitHub link |
| 2 | Problem | Small restaurants on paper: wrong bills, unmatched cash-up, no stock link, no trace of changes, no sales answers (NISR 2024: 92.2 % have < 4 staff) |
| 3 | Solution | One Oracle PDB with rules in PL/SQL; main objective + the 5 specific objectives |
| 4 | Data and design | Mendeley dataset (CC BY 4.0), 550 receipts / 638 lines / 96 products / 13,542,000 IDR; ERD (`docs/design/erd.png`); 15 tables in 3NF |
| 5 | Business process | Your Phase I swimlane diagram, one sentence per lane |
| 6 | PL/SQL | PR_CREATE_ORDER, PR_ADD_ORDER_LINE, PR_RECORD_PAYMENT, PR_RECALCULATE_ORDER_TOTALS; the 4 functions; PKG_RESTAURANT_ORDERS (tax constant, private helpers); bulk cursor; window functions; 35 tests passed |
| 7 | Triggers, security, audit | Weekday/holiday rule (ORA-20501/20502), simple + compound triggers, DML_ATTEMPT_LOG with autonomous transaction, rosts_cashier least privilege, SQL injection blocked with binds + DBMS_ASSERT |
| 8 | Innovation — LIVE | Switch to the Streamlit app: dashboard → cashier order denied on a weekday → denied row on Security monitor |
| 9 | Pipeline and results | Your `docs/pipeline/data_pipeline.png`; final results: daily takings, top products, busiest hours, audit counts |
| 10 | Conclusion | Challenges (see README §9) and future work |

## Live demo order (Task 6)
1. Open the GitHub repository and README.
2. `sqlplus queen_admin@localhost:1521/c_29354_queen_restaurant_db` → `SELECT SYS_CONTEXT('USERENV','CON_NAME') FROM dual;`
3. Run one procedure and one function (e.g. `tests/phase5/03_test_pr_record_payment.sql`, `FN_GET_ORDER_BALANCE`).
4. Trigger a denied action (`tests/phase6/01_test_weekday_denied.sql`) and show it with `queries/01_dml_attempt_audit.sql`.
5. Run the innovation app (`innovation/README.md`).
6. Present the pipeline and answer questions.
