-- =====================================================================
-- File        : plsql/triggers/06_trg_order_line_compound.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Compound trigger on ORDER_LINE:
--                 BEFORE STATEMENT  - checks the rule once (denied -> error)
--                 BEFORE EACH ROW   - collects affected order ids in memory
--                 AFTER STATEMENT   - logs ONE ALLOWED row with a summary
--                                     (rows changed, distinct orders).
--               It never queries ORDER_LINE itself, so no ORA-04091
--               mutating-table error is possible.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

CREATE OR REPLACE TRIGGER trg_order_line_dml_guard
FOR INSERT OR UPDATE OR DELETE ON order_line
COMPOUND TRIGGER

    TYPE t_ids IS TABLE OF PLS_INTEGER INDEX BY PLS_INTEGER;   -- order_id -> rows
    g_orders  t_ids;
    g_rows    PLS_INTEGER := 0;
    g_op      VARCHAR2(10);

    BEFORE STATEMENT IS
    BEGIN
        g_orders.DELETE;
        g_rows := 0;
        g_op   := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
        -- Denied -> RAISE_APPLICATION_ERROR here, before any row is touched.
        -- Allowed -> logged in AFTER STATEMENT with the summary instead.
        pkg_dml_guard.check_dml('ORDER_LINE', g_op, p_log_allowed => FALSE);
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
        v_id PLS_INTEGER := NVL(:NEW.order_id, :OLD.order_id);
    BEGIN
        g_rows := g_rows + 1;
        g_orders(v_id) := CASE WHEN g_orders.EXISTS(v_id) THEN g_orders(v_id) + 1 ELSE 1 END;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        v_list VARCHAR2(200);
        v_id   PLS_INTEGER := g_orders.FIRST;
    BEGIN
        IF NOT pkg_dml_guard.is_bulk_load THEN
        WHILE v_id IS NOT NULL AND NVL(LENGTH(v_list),0) < 180 LOOP
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || v_id;
            v_id   := g_orders.NEXT(v_id);
        END LOOP;
        pr_log_dml_attempt('ORDER_LINE', g_op, 'ALLOWED',
            g_rows || ' row(s) in ' || g_orders.COUNT || ' order(s): ' || NVL(v_list,'-'),
            pkg_dml_guard.get_check_date, g_rows);
        END IF;
    END AFTER STATEMENT;

END trg_order_line_dml_guard;
/
SHOW ERRORS TRIGGER trg_order_line_dml_guard
