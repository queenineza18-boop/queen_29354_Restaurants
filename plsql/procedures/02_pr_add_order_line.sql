-- =====================================================
-- File: 02_pr_add_order_line.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Adds a menu item to an existing OPEN order, copying the
--              current tax-inclusive price. COMMIT is left to the caller.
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

-- The test block that used to follow here (it used menu item 89, but
-- menu_item_id starts at 1000) now lives in tests/phase5/02_test_pr_add_order_line.sql
