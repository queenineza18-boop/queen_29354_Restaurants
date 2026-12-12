# Phase VI – Triggers, Auditing, Security and Tracing (DRAFT)

**Student:** Queen Ineza · **Student ID:** 29354 · **Group:** C
**Project:** Restaurant Order and Sales Tracking System (ROSTS)
**Course:** INSY 8311 – Database Development with PL/SQL
**Database:** Oracle 21c XE, PDB `C_29354_QUEEN_RESTAURANT_DB`, schema `QUEEN_ADMIN`

> Tests run on 2026-12-12 on PDB C_29354_QUEEN_RESTAURANT_DB. Full output of every test: `screenshots/phase6/output/`.

## Objects delivered

| Script (`plsql/triggers/`) | Object |
|---|---|
| `01_holidays_table.sql` | `HOLIDAYS` (Rwanda 2026–2027), `DML_ATTEMPT_LOG` |
| `02_fn_is_restricted_day.sql` | `PKG_DML_GUARD` spec, `FN_IS_RESTRICTED_DAY` |
| `03_pr_log_dml_attempt.sql` | `PR_LOG_DML_ATTEMPT` (autonomous transaction) |
| `04_pkg_dml_guard_body.sql` | `PKG_DML_GUARD` body (`CHECK_DML`, test date, bulk-load bypass) |
| `05_trg_simple_protected_tables.sql` | `TRG_ORDERS_DML_GUARD`, `TRG_PAYMENT_DML_GUARD`, `TRG_MENU_ITEM_DML_GUARD` |
| `06_trg_order_line_compound.sql` | `TRG_ORDER_LINE_DML_GUARD` (compound) |
| `07_security_roles.sql` (as SYS) | role `ROSTS_CLERK`, user `ROSTS_CASHIER` |
| `08_sql_injection_demo.sql` | `FN_FIND_MENU_ITEM_UNSAFE` / `FN_FIND_MENU_ITEM_SAFE` |
| `09_run_loader_with_bypass.sql` | runs the Phase IV loader with the bypass |

Also: `queries/01_dml_attempt_audit.sql`, `trace/01_enable_trace.sql`, `tests/phase6/`.

## Tests to show

- [x] Weekday INSERT / UPDATE / DELETE denied – `tests/phase6/01`
- [x] Weekend INSERT allowed – `tests/phase6/02`
- [x] Holiday INSERT denied – `tests/phase6/03`
- [x] Every attempt in the audit log with the user's name – `queries/01` Q2 after tests 01–03
- [x] Clear error message (ORA-20501 / ORA-20502 text) – output of tests 01 and 03
- [x] TKPROF output for both transactions – `trace/tx1_order_tkprof.txt`, `trace/tx2_report_tkprof.txt`
- [x] SQL injection attempt fails – `tests/phase6/05`
- [x] Unprivileged user blocked – `tests/phase6/06`

## 1. Holidays: How does your function decide which holidays belong to "the upcoming month", and what happens at the end of a month or a year?

`FN_IS_RESTRICTED_DAY` (`02_fn_is_restricted_day.sql`) works out the upcoming month from a reference date, normally `SYSDATE`:

- start = `TRUNC(ADD_MONTHS(ref,1),'MM')`, the first day of next month;
- end = `ADD_MONTHS(start,1)`, the first day of the month after, not included.

A date is denied as a holiday only if it is in `HOLIDAYS` **and** falls inside that window.

`ADD_MONTHS` and `TRUNC(...,'MM')` work on calendar months, so:

- month lengths (28, 30 or 31 days) don't matter;
- the year change is handled. On 15 Dec 2026 the window is 1–31 Jan 2027, so Sat 2 Jan 2027 (day after New Year) is denied with ORA-20502. Test 03 checks this.

A holiday in the *current* month is not caught by the holiday rule. For example, Sat 26 Dec 2026 seen from 15 Dec is allowed, because it is not in the upcoming month. On a weekday it is still blocked by the weekday rule.

The weekday is read with `TO_CHAR(d,'DY','NLS_DATE_LANGUAGE=ENGLISH')`, so the result does not depend on the session language.

`HOLIDAYS` holds the Rwanda holidays for 2026–2027. Movable ones (Easter, Eid) have `is_confirmed = 'N'` and must be checked each year.

![HOLIDAYS table](../screenshots/phase6/00_triggers_and_holidays_2.png)

## 2. Triggers: Why did you need a compound trigger? What problem would you face if you used only simple triggers?

ORDERS, PAYMENT and MENU_ITEM use simple BEFORE statement triggers. For ORDER_LINE I wanted two things:

- refuse the statement once, before any row changes;
- log a summary of what an allowed statement did (rows changed, which orders).

With simple triggers only:

- **A statement-level trigger** cannot see the rows, so it cannot report what changed.
- **A row-level trigger** fires once per row. A 600-line load would make 600 checks and 600 log rows. If it queried ORDER_LINE to build a summary, it would get **ORA-04091 (mutating table)**.
- **Three separate triggers** (before statement, row, after statement) would need a package variable to share the collected ids. That state is left behind if a statement fails halfway.

The compound trigger `TRG_ORDER_LINE_DML_GUARD` keeps everything in one place:

- BEFORE STATEMENT checks the rule and raises -20501 or -20502;
- BEFORE EACH ROW collects order ids in a PL/SQL collection;
- AFTER STATEMENT writes one ALLOWED row, for example "2 row(s) in 1 order(s): 100123".

Its variables are reset for every statement, and it never reads ORDER_LINE, so a mutating-table error cannot happen.

![USER_TRIGGERS](../screenshots/phase6/00_triggers_and_holidays_1.png)

## 3. Auditing: When an action is denied, the change is cancelled. How do you make sure the denied attempt is still saved in the audit log?

The trigger calls `PR_LOG_DML_ATTEMPT` *before* it raises the error. That procedure has `PRAGMA AUTONOMOUS_TRANSACTION`: it inserts into `DML_ATTEMPT_LOG` and commits in its own, separate transaction. When `RAISE_APPLICATION_ERROR` then cancels the DML, and the caller rolls back, only the main transaction is undone. The log row is already committed.

Test 01 proves it: 12 denied statements, then ROLLBACK, and 12 new DENIED rows are still there.

Each row stores:

- user, from `SYS_CONTEXT('USERENV','SESSION_USER')`, which gives the real person even inside definer-rights package code;
- OS user;
- time;
- rule date;
- table;
- operation;
- result (ALLOWED, DENIED or BYPASSED);
- message.

A separate table was used because the Phase IV `AUDIT_LOG` has no result column and its action check allows only INSERT, UPDATE, DELETE and REFUSED.

The report queries are in `queries/01_dml_attempt_audit.sql`.

![Audit query Q1](../screenshots/phase6/01_dml_attempt_audit_1.png)

![Audit query Q2](../screenshots/phase6/01_dml_attempt_audit_2.png)

## 4. Performance: Using your TKPROF output, how do the two transactions differ in parse, execute and fetch counts and times? What would you change based on these results?

`trace/01_enable_trace.sql` traces two transactions:

- **TX1** uses `DBMS_MONITOR` with waits and binds. It creates a weekend order with two lines through `PKG_RESTAURANT_ORDERS`, so the triggers and the autonomous log inserts fire.
- **TX2** uses `sql_trace`. It runs a denied weekday price update, then the report queries.

Measured on 2026-12-12 (`trace/tx1_order_tkprof.txt`, `trace/tx2_report_tkprof.txt`, tkprof `sys=no sort=exeela,fchela`):

| | TX1 (order) | TX2 (report) |
|---|---|---|
| Parse count / elapsed (s), non-recursive | 10 / 0.03 | 7 / 0.02 |
| Execute count / elapsed (s), non-recursive | 11 / 0.01 | 7 / 0.00 |
| Fetch count / elapsed (s), non-recursive | 2 / 0.00 | 6 / 0.00 |
| Rows, non-recursive | 10 | 12 |
| Recursive calls: parse / execute / fetch | 106 / 581 / 1050 | 85 / 114 / 420 |
| Recursive elapsed (s) | 0.29 | 0.17 |
| Top statement by elapsed | `INSERT INTO ORDERS ... RETURNING ORDER_ID` (0.03 s, recursive depth 1, from the package) | `SELECT * FROM vw_daily_sales` (0.01 s, 6 rows) |
| Wait events | `log file sync` ×2 (autonomous log commits), SQL*Net round trips | SQL*Net round trips only |

**Reading the numbers (draft — check and rewrite in your own words):**

- Almost all of TX1's work is *recursive*: 581 executions behind only 11 top-level calls. Every
  insert fires a guard trigger, the trigger calls the restricted-day function (holiday lookup) and
  writes a row to `DML_ATTEMPT_LOG` in an autonomous transaction, which commits on its own and
  produces the `log file sync` waits. The business work itself is cheap; the rule and the audit cost more.
- TX2 is read-mostly: fetches return the report rows; its recursive work is mainly the denied
  update's trigger/log path and dictionary lookups for first-time parses.
- Parse counts are high relative to executions because each statement was run once on a cold
  cache ("Misses in library cache during parse: 1"); in a long-running application with bind
  variables these would be soft parses.

**What to change:** cache the holiday decision once per session or statement (the compound
trigger already does this per statement), log ALLOWED attempts in bulk or only DENIED ones if the
audit policy allows, and keep the report on the indexed `ORDERS(outlet_code, ordered_at)` path.

![TKPROF TX1](../screenshots/phase6/07_tkprof_tx1_order.png)

![TKPROF TX2](../screenshots/phase6/08_tkprof_tx2_report.png)

## 5. Access control: Who can do what in your database, and how did you enforce it?

| Who | Can | Cannot |
|---|---|---|
| `QUEEN_ADMIN` (owner) | All objects. Only user who can set the test date or turn on the bulk-load bypass. | DML on a weekday or an upcoming-month holiday, unless the bypass is on in its own session |
| Role `ROSTS_CLERK` → user `ROSTS_CASHIER` | Log in. Run `PKG_RESTAURANT_ORDERS` and `FN_FIND_MENU_ITEM_SAFE`. SELECT on 4 views. | Direct INSERT, UPDATE or DELETE on any table. Read `HOLIDAYS` or the log. Use `PKG_DML_GUARD`. |

How it is enforced:

- **Grants only through the role** (`07_security_roles.sql`, run as SYS). The cashier has a zero quota and an expired password, so it must choose its own at first login.
- **Package changes still follow the rule.** Changes made through the package fire the triggers, so the cashier is also bound by the weekday and holiday rule.
- **Owner-only switches.** `PKG_DML_GUARD` checks the session user before it changes the test date or the bypass. Anyone else gets -20503, and the refusal is logged.
- **Bulk-load bypass trade-off.** The Phase IV loader reloads every table, so it runs through `09_run_loader_with_bypass.sql`. The bypass is limited:
  - it is session-only;
  - only the owner can turn it on;
  - turning it on and off is logged as BYPASSED;
  - the wrapper turns it off right after the load.

  The remaining risk is any other DML run in that same session while the bypass is on.

![Test 06 unprivileged user](../screenshots/phase6/06_test_unprivileged_user.png)

## 6. SQL injection: Where could SQL injection happen in your code, how did you test it, and how did you prevent it?

**Where it can happen.** In dynamic SQL (`EXECUTE IMMEDIATE`) that builds its text from user input. The static SQL in the procedures, package and triggers cannot be injected. `FN_FIND_MENU_ITEM_UNSAFE` shows the risk: it concatenates the item name into the query.

**How it was tested** (test 05):

- The input `x' OR '1'='1` makes the WHERE clause always true, and the unsafe function returns every menu item.
- The safe function returns 0 rows for the same input.
- An injected column name is rejected with ORA-44003.

**How it is prevented** in `FN_FIND_MENU_ITEM_SAFE`:

- the value is passed as a bind variable (`USING :v`), so it is only data;
- the column name cannot be bound, so it goes through `DBMS_ASSERT.SIMPLE_SQL_NAME` plus a whitelist;
- the unsafe function is never granted to anyone.

![Test 05 SQL injection](../screenshots/phase6/05_test_sql_injection.png)

## 7. Testing: Your rule depends on the current date. How did you test weekend and holiday behaviour on a normal weekday?

`FN_IS_RESTRICTED_DAY` accepts an optional check date and reference date. `PKG_DML_GUARD.SET_TEST_DATE(check_date, ref_date)` stores them in package variables, which last for this session only, so the triggers act as if today were that date. Only `QUEEN_ADMIN` may call it, and `CLEAR_TEST_DATE` resets it.

The tests use these dates:

- Wed 16 Dec 2026 for the weekday tests;
- Sat 19 Dec 2026 for the weekend test;
- Sat 2 Jan 2027, with reference 15 Dec 2026, for the holiday test.

Every test ends in ROLLBACK. Run them all with `@tests/phase6/00_run_all_tests.sql`; the output is spooled to `tests/phase6/phase6_test_output.txt`.

| Test | Expected | Result |
|---|---|---|
| 01 weekday INSERT/UPDATE/DELETE on 4 tables | 12 × ORA-20501, 12 DENIED rows kept after ROLLBACK | 12 × ORA-20501; 12 DENIED rows kept after ROLLBACK — PASS |
| 02 weekend INSERT | allowed, 3 ALLOWED rows, compound summary "2 row(s) in 1 order(s)" | 3 ALLOWED rows; "2 row(s) in 1 order(s)" — PASS |
| 03 holiday (Sat 02-Jan-2027, ref 15-Dec-2026) | ORA-20502 | ORA-20502 on Sat 02-Jan-2027 — PASS |
| 04 bypass on/off | allowed while on, ORA-20501 after off | allowed while on (BYPASSED logged), ORA-20501 after off — PASS |
| 05 SQL injection | unsafe returns all rows, safe returns 0, ORA-44003 | unsafe returned all rows, safe returned 0, ORA-44003 — PASS |
| 06 unprivileged user | ORA-00942/01031 on DML, bypass blocked, view readable | ORA-00942 on INSERT/UPDATE/DELETE, PLS-00201 on bypass, view readable (6 rows) — PASS |

![Test 01 weekday denied](../screenshots/phase6/01_test_weekday_denied_1.png)

![Test 02 weekend allowed](../screenshots/phase6/02_test_weekend_allowed.png)

![Test 03 holiday denied](../screenshots/phase6/03_test_holiday_denied_1.png)

![Test 04 bypass](../screenshots/phase6/04_test_bypass_and_override_1.png)

## 8. Feedback: What worked well in this phase, what was difficult, and what would you improve if you had more time?

During Phases V and VI, I gained practical experience in developing and securing my Restaurant Order and Sales Tracking System. However, I also faced several challenges throughout the development process.

In Phase V, one of my biggest challenges was understanding and implementing PL/SQL procedures, functions, and packages. I sometimes experienced compilation errors and difficulties connecting the business logic to my existing database tables. Working with explicit cursors, BULK COLLECT, and window functions was also challenging because I needed to understand how they work and how they apply to restaurant operations.

Another challenge was testing procedures, handling exceptions, and managing transactions correctly. I had to repeat some tests, identify errors, and make corrections to ensure that the database behaved as expected.

In Phase VI, I also faced challenges understanding how to enforce business rules using triggers, implement auditing, and apply database security. Ensuring that denied operations were recorded correctly in the audit log and understanding SQL Trace and TKPROF required additional practice and testing.

I addressed these challenges by practising SQL commands, reviewing my code, correcting errors, and testing my database objects step by step.

Overall, these phases helped me improve my practical knowledge of Oracle PL/SQL, database development, security, and performance monitoring. I learned that building a database system requires patience, careful testing, and a good understanding of how different database components work together.

For future improvement, I would like to strengthen my PL/SQL skills, improve the security of my system, and develop a more interactive user interface for restaurant management.

## Limitations

- Movable holidays must be confirmed each year.
- The rule uses the database server's date and time zone.
- The ALLOWED rows are also autonomous, so an allowed statement that is later rolled back still shows as ALLOWED (it records the attempt, not the commit).
