-- =====================================================
-- File: 02_fn_get_order_balance.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Lookup function. Returns what is still owed on an order
--              (total_amount - amount_paid).
-- =====================================================

CREATE OR REPLACE FUNCTION FN_GET_ORDER_BALANCE (
    p_order_id IN ORDERS.ORDER_ID%TYPE
)
RETURN NUMBER
IS
    v_total_amount ORDERS.TOTAL_AMOUNT%TYPE;
    v_amount_paid  ORDERS.AMOUNT_PAID%TYPE;
    v_balance      NUMBER(12,2);
BEGIN
    IF p_order_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20111, 'Order ID is required.');
    END IF;

    SELECT TOTAL_AMOUNT, AMOUNT_PAID
    INTO v_total_amount, v_amount_paid
    FROM ORDERS
    WHERE ORDER_ID = p_order_id;

    v_balance := v_total_amount - v_amount_paid;

    IF v_balance < 0 THEN
        RAISE_APPLICATION_ERROR(-20112, 'Paid amount exceeds order total.');
    END IF;

    RETURN v_balance;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20113, 'Order was not found.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20114, 'Invalid order balance value.');
    WHEN OTHERS THEN
        RAISE;
END FN_GET_ORDER_BALANCE;
/

SHOW ERRORS FUNCTION FN_GET_ORDER_BALANCE;
