-- =====================================================
-- File: 01_cursor_bulk_collect.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Explicit cursor + BULK COLLECT ... LIMIT + FORALL.
--              Business task: check every order header against its
--              lines in batches and re-split net/tax for orders whose
--              header no longer matches the lines (prices are
--              tax-inclusive, so sum(line_total) = total_amount and
--              net = total / 1.11).
--              Runs as a DRY RUN by default: the changes are made after
--              a SAVEPOINT, reported, then rolled back. Set
--              c_dry_run := FALSE and the script COMMITs instead.
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    c_dry_run    CONSTANT BOOLEAN     := TRUE;
    c_batch_size CONSTANT PLS_INTEGER := 100;
    c_tax_rate   CONSTANT NUMBER      := PKG_RESTAURANT_ORDERS.gc_tax_rate;

    -- explicit cursor: headers whose total differs from their lines
    CURSOR c_mismatched_orders IS
        SELECT o.ORDER_ID,
               ROUND(SUM(ol.LINE_TOTAL), 0) AS LINE_SUM
        FROM ORDERS o
        JOIN ORDER_LINE ol ON ol.ORDER_ID = o.ORDER_ID
        WHERE o.STATUS <> 'CANCELLED'
        GROUP BY o.ORDER_ID, o.TOTAL_AMOUNT
        HAVING ROUND(SUM(ol.LINE_TOTAL), 0) <> o.TOTAL_AMOUNT;

    TYPE t_order_ids IS TABLE OF ORDERS.ORDER_ID%TYPE;
    TYPE t_totals    IS TABLE OF ORDERS.TOTAL_AMOUNT%TYPE;

    v_order_ids  t_order_ids;
    v_totals     t_totals;
    v_checked    PLS_INTEGER := 0;
    v_updated    PLS_INTEGER := 0;
    v_all_orders PLS_INTEGER;

    e_bulk_errors EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_bulk_errors, -24381);
BEGIN
    SELECT COUNT(*) INTO v_all_orders FROM ORDERS;
    DBMS_OUTPUT.PUT_LINE('Orders in table: ' || v_all_orders);

    SAVEPOINT sp_before_bulk;

    OPEN c_mismatched_orders;
    LOOP
        FETCH c_mismatched_orders
        BULK COLLECT INTO v_order_ids, v_totals
        LIMIT c_batch_size;

        EXIT WHEN v_order_ids.COUNT = 0;
        v_checked := v_checked + v_order_ids.COUNT;

        FORALL i IN 1 .. v_order_ids.COUNT SAVE EXCEPTIONS
            UPDATE ORDERS
            SET TOTAL_AMOUNT = v_totals(i),
                NET_AMOUNT   = ROUND(v_totals(i) / (1 + c_tax_rate), 3),
                TAX_AMOUNT   = v_totals(i)
                               - ROUND(v_totals(i) / (1 + c_tax_rate), 3)
            WHERE ORDER_ID = v_order_ids(i);

        v_updated := v_updated + SQL%ROWCOUNT;
    END LOOP;
    CLOSE c_mismatched_orders;

    DBMS_OUTPUT.PUT_LINE('Mismatched headers found: ' || v_checked);
    DBMS_OUTPUT.PUT_LINE('Headers updated in bulk : ' || v_updated);

    IF c_dry_run THEN
        ROLLBACK TO SAVEPOINT sp_before_bulk;
        DBMS_OUTPUT.PUT_LINE('Dry run: rolled back to sp_before_bulk.');
    ELSE
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Changes committed.');
    END IF;

EXCEPTION
    WHEN e_bulk_errors THEN
        FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE('Row ' || SQL%BULK_EXCEPTIONS(j).ERROR_INDEX
                || ' failed: '
                || SQLERRM(-SQL%BULK_EXCEPTIONS(j).ERROR_CODE));
        END LOOP;
        IF c_mismatched_orders%ISOPEN THEN CLOSE c_mismatched_orders; END IF;
        ROLLBACK TO SAVEPOINT sp_before_bulk;
        DBMS_OUTPUT.PUT_LINE('Bulk update failed; rolled back to savepoint.');
    WHEN OTHERS THEN
        IF c_mismatched_orders%ISOPEN THEN CLOSE c_mismatched_orders; END IF;
        ROLLBACK TO SAVEPOINT sp_before_bulk;
        DBMS_OUTPUT.PUT_LINE('Unexpected error: ' || SQLERRM);
        RAISE;
END;
/
