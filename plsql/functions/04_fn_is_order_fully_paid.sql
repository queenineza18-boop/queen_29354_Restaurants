-- =====================================================
-- File: 04_fn_is_order_fully_paid.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Validation function. Returns 1 when an order is fully
--              paid, otherwise 0.
-- =====================================================

CREATE OR REPLACE FUNCTION FN_IS_ORDER_FULLY_PAID (
    p_order_id IN ORDERS.ORDER_ID%TYPE
)
RETURN NUMBER
IS
    v_total_amount ORDERS.TOTAL_AMOUNT%TYPE;
    v_amount_paid  ORDERS.AMOUNT_PAID%TYPE;
BEGIN
    IF p_order_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20131, 'Order ID is required.');
    END IF;

    SELECT TOTAL_AMOUNT, AMOUNT_PAID
    INTO v_total_amount, v_amount_paid
    FROM ORDERS
    WHERE ORDER_ID = p_order_id;

    IF v_total_amount > 0 AND v_amount_paid >= v_total_amount THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20132, 'Order was not found.');

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20133, 'Invalid order payment values.');

    WHEN OTHERS THEN
        RAISE;
END FN_IS_ORDER_FULLY_PAID;
/

SHOW ERRORS FUNCTION FN_IS_ORDER_FULLY_PAID;
