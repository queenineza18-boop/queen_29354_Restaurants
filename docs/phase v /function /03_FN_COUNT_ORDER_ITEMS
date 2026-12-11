
 
 Student Name: Queen Ineza
 Student ID: 29354
Group: [YOUR GROUP]
 Project: Restaurant Order and Sales Tracking System
 Phase V: PL/SQL Development
Description: Counts the number of items in an order
File: 03_fn_count_order_items.sql

CREATE OR REPLACE FUNCTION FN_COUNT_ORDER_ITEMS (
    p_order_id IN ORDERS.ORDER_ID%TYPE
)
RETURN NUMBER
IS
    v_item_count NUMBER;
BEGIN
    IF p_order_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20121, 'Order ID is required.');
    END IF;

    SELECT COUNT(*)
    INTO v_item_count
    FROM ORDER_LINE
    WHERE ORDER_ID = p_order_id;

    RETURN v_item_count;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20122, 'Invalid order ID value.');
    WHEN OTHERS THEN
        RAISE;
END FN_COUNT_ORDER_ITEMS;
/

SHOW ERRORS FUNCTION FN_COUNT_ORDER_ITEMS;
