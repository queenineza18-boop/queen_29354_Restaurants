
-- =====================================================
-- File: 02_pr_add_order_line.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: [YOUR GROUP]
-- Project: Restaurant Order and Sales Tracking System
-- Phase V: PL/SQL Development
-- Description: Adds a menu item to an existing order
-- =====================================================

CREATE OR REPLACE PROCEDURE PR_ADD_ORDER_LINE (
    p_order_line_id IN ORDER_LINE.ORDER_LINE_ID%TYPE,
    p_order_id      IN ORDER_LINE.ORDER_ID%TYPE,
    p_menu_item_id  IN ORDER_LINE.MENU_ITEM_ID%TYPE,
    p_line_no       IN ORDER_LINE.LINE_NO%TYPE,
    p_quantity      IN ORDER_LINE.QUANTITY%TYPE,
    p_result        OUT VARCHAR2
)
IS
    v_unit_price    MENU_ITEM.UNIT_PRICE%TYPE;
    v_is_active     MENU_ITEM.IS_ACTIVE%TYPE;
    v_order_status  ORDERS.STATUS%TYPE;
    v_line_total    ORDER_LINE.LINE_TOTAL%TYPE;
BEGIN
    -- Validate quantity
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'Quantity must be greater than zero.'
        );
    END IF;

    -- Check whether the order exists
    SELECT STATUS
    INTO v_order_status
    FROM ORDERS
    WHERE ORDER_ID = p_order_id;

    -- Only allow adding items to open orders
    IF v_order_status <> 'OPEN' THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'Items can only be added to open orders.'
        );
    END IF;

    -- Check whether the menu item exists
    SELECT UNIT_PRICE, IS_ACTIVE
    INTO v_unit_price, v_is_active
    FROM MENU_ITEM
    WHERE MENU_ITEM_ID = p_menu_item_id;

    -- Check whether menu item is active
    IF v_is_active <> 'Y' THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'This menu item is not active.'
        );
    END IF;

    -- Calculate line total
    v_line_total := ROUND(p_quantity * v_unit_price, 2);

    -- Insert order line
    INSERT INTO ORDER_LINE (
        ORDER_LINE_ID,
        ORDER_ID,
        MENU_ITEM_ID,
        LINE_NO,
        QUANTITY,
        UNIT_PRICE,
        LINE_TOTAL
    )
    VALUES (
        p_order_line_id,
        p_order_id,
        p_menu_item_id,
        p_line_no,
        p_quantity,
        v_unit_price,
        v_line_total
    );

    p_result := 'Order item added successfully. Line total: '
                || TO_CHAR(v_line_total);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Order or menu item was not found.'
        );

    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Duplicate order line ID or line number.'
        );

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20016,
            'Invalid value supplied for the order item.'
        );

    WHEN OTHERS THEN
        RAISE;
END PR_ADD_ORDER_LINE;
/

SHOW ERRORS PROCEDURE PR_ADD_ORDER_LINE;




SET SERVEROUTPUT ON;

DECLARE
    v_result       VARCHAR2(200);
    v_line_total   ORDER_LINE.LINE_TOTAL%TYPE;
BEGIN
    -- Create temporary test outlet
    INSERT INTO OUTLET (
        OUTLET_CODE,
        OUTLET_NAME,
        CITY,
        OPENING_DATE,
        IS_ACTIVE
    )
    VALUES (
        'TEST29354',
        'Phase V Test Outlet 29354',
        'Kigali',
        SYSDATE,
        'Y'
    );

    -- Create test order
    PR_CREATE_ORDER(
        p_order_id     => 90001,
        p_order_no     => 'TEST-90001',
        p_outlet_code  => 'TEST29354',
        p_staff_id     => NULL,
        p_status       => 'OPEN',
        p_loyalty_used => 'N',
        p_result       => v_result
    );

    DBMS_OUTPUT.PUT_LINE(v_result);

    -- Add Vanilla Latte (menu item 89)
    PR_ADD_ORDER_LINE(
        p_order_line_id => 90001,
        p_order_id      => 90001,
        p_menu_item_id  => 89,
        p_line_no       => 1,
        p_quantity      => 2,
        p_result        => v_result
    );

    DBMS_OUTPUT.PUT_LINE(v_result);

    -- Verify calculated line total
    SELECT LINE_TOTAL
    INTO v_line_total
    FROM ORDER_LINE
    WHERE ORDER_LINE_ID = 90001;

    DBMS_OUTPUT.PUT_LINE(
        'Verified line total: ' || TO_CHAR(v_line_total)
    );

    -- Undo all temporary test data
    ROLLBACK;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Test failed: ' || SQLERRM);
        RAISE;
END;
/


