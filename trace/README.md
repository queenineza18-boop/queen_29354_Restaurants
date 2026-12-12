# Phase VI – SQL Trace

Student Queen Ineza · ID 29354 · Group C · ROSTS · PDB `C_29354_QUEEN_RESTAURANT_DB` · schema `QUEEN_ADMIN`

1. As SYS run `plsql/triggers/07_security_roles.sql` (grants `DBMS_MONITOR`, `V_$DIAG_INFO`, `ALTER SESSION`).
2. As QUEEN_ADMIN run `@trace/01_enable_trace.sql`. It prints the two trace file paths.
3. Run the two `tkprof` commands written at the end of the script.

Files in this folder (produced on 2026-12-12):

| File | From |
|---|---|
| `*_ROSTS_TX1_ORDER.trc` | raw trace, transaction 1 (order + lines via package, triggers fire) |
| `*_ROSTS_TX2_REPORT.trc` | raw trace, transaction 2 (denied update + report queries) |
| `tx1_order_tkprof.txt` | tkprof output of TX1 |
| `tx2_report_tkprof.txt` | tkprof output of TX2 |

In the report, point at: parse/execute/fetch counts, elapsed time, the recursive SQL of the trigger and autonomous log insert, and the wait events.
