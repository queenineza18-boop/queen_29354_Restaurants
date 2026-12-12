-- =====================================================
-- File: 04_pr_recalculate_order_totals.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Recalculates an OPEN order's totals from its lines
--              (prices are tax-inclusive). Uses an IN OUT parameter.
-- =====================================================

CREATE OR REPLACE PROCEDURE PR_RECALCULATE_ORDER_TOTALS (
    p_order_id    IN     ORDERS.ORDER_ID%TYPE,
    p_tax_rate    IN     NUMBER,
    p_total       IN OUT ORDERS.TOTAL_AMOUNT%TYPE
)
IS
    v_net_amount ORDERS.NET_AMOUNT%TYPE;
    v_tax_amount ORDERS.TAX_AMOUNT%TYPE;
    v_status     ORDERS.STATUS%TYPE;
    v_gross_amount ORDER_LINE.LINE_TOTAL%TYPE;
BEGIN
    -- p_total (IN OUT): on entry the caller's last known total, on exit
    -- the recalculated total. Pass the 11 % rate from
    -- PKG_RESTAURANT_ORDERS.gc_tax_rate rather than typing 0.11.
    IF p_tax_rate IS NULL OR p_tax_rate < 0 OR p_tax_rate > 1 THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'Tax rate must be between 0 and 1.'
        );
    END IF;

    SELECT STATUS
    INTO v_status
    FROM ORDERS
    WHERE ORDER_ID = p_order_id
    FOR UPDATE;

    IF v_status <> 'OPEN' THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'Only open orders can have their totals recalculated.'
        );
    END IF;

    SELECT NVL(SUM(LINE_TOTAL), 0)
    INTO v_gross_amount
    FROM ORDER_LINE
    WHERE ORDER_ID = p_order_id;

    -- Menu prices are tax-inclusive: the lines add up to the TOTAL.
    -- Net and tax are split out of it (net = total / 1.11), the way the
    -- till prints them (e.g. 23000 = 20720.721 + 2279.279).
    p_total      := ROUND(v_gross_amount, 0);
    v_net_amount := ROUND(p_total / (1 + p_tax_rate), 3);
    v_tax_amount := p_total - v_net_amount;

    UPDATE ORDERS
    SET NET_AMOUNT = v_net_amount,
        TAX_AMOUNT = v_tax_amount,
        TOTAL_AMOUNT = p_total
    WHERE ORDER_ID = p_order_id;

    DBMS_OUTPUT.PUT_LINE('Order totals updated successfully.');
    DBMS_OUTPUT.PUT_LINE('Net amount: ' || TO_CHAR(v_net_amount));
    DBMS_OUTPUT.PUT_LINE('Tax amount: ' || TO_CHAR(v_tax_amount));
    DBMS_OUTPUT.PUT_LINE('Total amount: ' || TO_CHAR(p_total));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20033, 'Order was not found.');

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20034, 'Invalid value supplied.');

    WHEN OTHERS THEN
        RAISE;
END PR_RECALCULATE_ORDER_TOTALS;
/
SHOW ERRORS PROCEDURE PR_RECALCULATE_ORDER_TOTALS;
