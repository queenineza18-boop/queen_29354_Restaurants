


Student Name: Queen Ineza
 Student ID: 29354
 Group: [YOUR GROUP]
 Project: Restaurant Order and Sales Tracking System
 Phase V: PL/SQL Development
 Description: Recalculates order totals and tax
 File: 04_pr_recalculate_order_totals.sql


CREATE OR REPLACE PROCEDURE PR_RECALCULATE_ORDER_TOTALS (
    p_order_id    IN     ORDERS.ORDER_ID%TYPE,
    p_tax_rate    IN     NUMBER,
    p_total       IN OUT ORDERS.TOTAL_AMOUNT%TYPE
)
IS
    v_net_amount ORDERS.NET_AMOUNT%TYPE;
    v_tax_amount ORDERS.TAX_AMOUNT%TYPE;
    v_status     ORDERS.STATUS%TYPE;
BEGIN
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
    INTO v_net_amount
    FROM ORDER_LINE
    WHERE ORDER_ID = p_order_id;

    v_tax_amount := ROUND(v_net_amount * p_tax_rate, 2);
    p_total := v_net_amount + v_tax_amount;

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
