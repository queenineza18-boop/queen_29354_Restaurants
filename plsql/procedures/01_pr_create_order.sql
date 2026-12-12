-- =====================================================
-- File: 01_pr_create_order.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Creates a new restaurant order header (totals start at 0).
--              COMMIT is left to the caller (see plsql/README.md Q5).
-- =====================================================

CREATE OR REPLACE PROCEDURE PR_CREATE_ORDER (
    p_order_id       IN  ORDERS.ORDER_ID%TYPE,
    p_order_no       IN  ORDERS.ORDER_NO%TYPE,
    p_outlet_code    IN  ORDERS.OUTLET_CODE%TYPE,
    p_staff_id       IN  ORDERS.STAFF_ID%TYPE,
    p_status         IN  ORDERS.STATUS%TYPE,
    p_loyalty_used   IN  ORDERS.LOYALTY_USED%TYPE,
    p_result         OUT VARCHAR2
)
IS
BEGIN
    -- 1. Validate required inputs
    IF p_order_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001, 'Order ID is required.');
    END IF;

    IF p_order_no IS NULL OR TRIM(p_order_no) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Order number is required.');
    END IF;

    IF p_outlet_code IS NULL THEN
        RAISE_APPLICATION_ERROR(-20003, 'Outlet code is required.');
    END IF;

    IF p_status IS NULL OR TRIM(p_status) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20004, 'Order status is required.');
    END IF;

    IF p_loyalty_used IS NULL
       OR UPPER(TRIM(p_loyalty_used)) NOT IN ('Y', 'N') THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Loyalty value must be Y or N.'
        );
    END IF;

    -- 2. Insert the new order
    INSERT INTO ORDERS (
        ORDER_ID,
        ORDER_NO,
        OUTLET_CODE,
        STAFF_ID,
        ORDERED_AT,
        STATUS,
        NET_AMOUNT,
        TAX_AMOUNT,
        TOTAL_AMOUNT,
        AMOUNT_PAID,
        LOYALTY_USED
    )
    VALUES (
        p_order_id,
        TRIM(p_order_no),
        TRIM(p_outlet_code),
        p_staff_id,
        SYSTIMESTAMP,
        UPPER(TRIM(p_status)),
        0,
        0,
        0,
        0,
        UPPER(TRIM(p_loyalty_used))
    );

    -- 3. Return success message
    p_result := 'Order created successfully. Order ID: '
                || p_order_id;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Duplicate order ID or order number.'
        );

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20007,
            'Invalid input value or data size.'
        );

    WHEN OTHERS THEN
        RAISE;
END PR_CREATE_ORDER;
/

SHOW ERRORS PROCEDURE PR_CREATE_ORDER;

