-- =====================================================
-- File: 01_pkg_restaurant_orders.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: PKG_RESTAURANT_ORDERS groups the order and payment
--              logic: add items, record payments, recalculate
--              totals and look up balances. Business constants
--              (tax rate, statuses) live in the spec so no
--              subprogram hard-codes them. The body holds two
--              PRIVATE subprograms (lock_open_order, write_audit)
--              that callers outside the package cannot use.
--              COMMIT is left to the caller (see plsql/README.md Q5).
-- =====================================================

CREATE OR REPLACE PACKAGE PKG_RESTAURANT_ORDERS
AS
    -- Business constants (change here, not in every subprogram)
    gc_tax_rate       CONSTANT NUMBER       := 0.11;  -- 11 %, prices are tax-inclusive
    gc_status_open    CONSTANT VARCHAR2(10) := 'OPEN';
    gc_status_paid    CONSTANT VARCHAR2(10) := 'PAID';
    gc_pay_settled    CONSTANT VARCHAR2(10) := 'SETTLED';
    gc_pay_void       CONSTANT VARCHAR2(10) := 'VOID';

    PROCEDURE ADD_ORDER_ITEM (
        p_order_line_id IN ORDER_LINE.ORDER_LINE_ID%TYPE,
        p_order_id      IN ORDER_LINE.ORDER_ID%TYPE,
        p_menu_item_id  IN ORDER_LINE.MENU_ITEM_ID%TYPE,
        p_line_no       IN ORDER_LINE.LINE_NO%TYPE,
        p_quantity      IN ORDER_LINE.QUANTITY%TYPE,
        p_result        OUT VARCHAR2
    );

    PROCEDURE RECORD_PAYMENT (
        p_payment_id  IN  PAYMENT.PAYMENT_ID%TYPE,
        p_order_id    IN  PAYMENT.ORDER_ID%TYPE,
        p_method_code IN  PAYMENT.METHOD_CODE%TYPE,
        p_amount      IN  PAYMENT.AMOUNT%TYPE,
        p_result      OUT VARCHAR2
    );

    PROCEDURE RECALCULATE_TOTALS (
        p_order_id IN     ORDERS.ORDER_ID%TYPE,
        p_total    IN OUT ORDERS.TOTAL_AMOUNT%TYPE
    );

    FUNCTION GET_ORDER_BALANCE (
        p_order_id IN ORDERS.ORDER_ID%TYPE
    ) RETURN NUMBER;

    FUNCTION IS_FULLY_PAID (
        p_order_id IN ORDERS.ORDER_ID%TYPE
    ) RETURN NUMBER;

END PKG_RESTAURANT_ORDERS;
/

SHOW ERRORS PACKAGE PKG_RESTAURANT_ORDERS;


CREATE OR REPLACE PACKAGE BODY PKG_RESTAURANT_ORDERS
AS
    e_order_not_open EXCEPTION;

    -- ---------------------------------------------------
    -- PRIVATE: lock an order row and check it is OPEN.
    -- Not declared in the spec, so only this body can call it.
    -- ---------------------------------------------------
    PROCEDURE lock_open_order (
        p_order_id IN  ORDERS.ORDER_ID%TYPE,
        p_order    OUT ORDERS%ROWTYPE
    )
    IS
    BEGIN
        SELECT *
        INTO p_order
        FROM ORDERS
        WHERE ORDER_ID = p_order_id
        FOR UPDATE;

        IF p_order.STATUS <> gc_status_open THEN
            RAISE e_order_not_open;
        END IF;
    END lock_open_order;

    -- ---------------------------------------------------
    -- PRIVATE: write one AUDIT_LOG row.
    -- ---------------------------------------------------
    PROCEDURE write_audit (
        p_table_name IN AUDIT_LOG.TABLE_NAME%TYPE,
        p_record_key IN AUDIT_LOG.RECORD_KEY%TYPE,
        p_action     IN AUDIT_LOG.ACTION%TYPE,
        p_new_value  IN AUDIT_LOG.NEW_VALUE%TYPE
    )
    IS
    BEGIN
        INSERT INTO AUDIT_LOG (TABLE_NAME, RECORD_KEY, ACTION, NEW_VALUE)
        VALUES (p_table_name, p_record_key, p_action,
                SUBSTR(p_new_value, 1, 400));
    END write_audit;

    -- ---------------------------------------------------
    PROCEDURE ADD_ORDER_ITEM (
        p_order_line_id IN ORDER_LINE.ORDER_LINE_ID%TYPE,
        p_order_id      IN ORDER_LINE.ORDER_ID%TYPE,
        p_menu_item_id  IN ORDER_LINE.MENU_ITEM_ID%TYPE,
        p_line_no       IN ORDER_LINE.LINE_NO%TYPE,
        p_quantity      IN ORDER_LINE.QUANTITY%TYPE,
        p_result        OUT VARCHAR2
    )
    IS
        v_order      ORDERS%ROWTYPE;
        v_item       MENU_ITEM%ROWTYPE;
        v_line_total ORDER_LINE.LINE_TOTAL%TYPE;
        v_total      ORDERS.TOTAL_AMOUNT%TYPE;
    BEGIN
        IF p_quantity IS NULL OR p_quantity <= 0 THEN
            RAISE_APPLICATION_ERROR(-20011,
                'Quantity must be greater than zero.');
        END IF;

        lock_open_order(p_order_id, v_order);

        SELECT *
        INTO v_item
        FROM MENU_ITEM
        WHERE MENU_ITEM_ID = p_menu_item_id;

        IF v_item.IS_ACTIVE <> 'Y' THEN
            RAISE_APPLICATION_ERROR(-20013,
                'This menu item is not active.');
        END IF;

        v_line_total := ROUND(p_quantity * v_item.UNIT_PRICE, 2);

        INSERT INTO ORDER_LINE (
            ORDER_LINE_ID, ORDER_ID, MENU_ITEM_ID, LINE_NO,
            QUANTITY, UNIT_PRICE, LINE_TOTAL
        )
        VALUES (
            p_order_line_id, p_order_id, p_menu_item_id, p_line_no,
            p_quantity, v_item.UNIT_PRICE, v_line_total
        );

        -- keep the header in step with its lines
        v_total := v_order.TOTAL_AMOUNT;
        RECALCULATE_TOTALS(p_order_id, v_total);

        p_result := 'Order item added successfully. Line total: '
                    || TO_CHAR(v_line_total)
                    || ', order total: ' || TO_CHAR(v_total);
    EXCEPTION
        WHEN e_order_not_open THEN
            RAISE_APPLICATION_ERROR(-20012,
                'Items can only be added to open orders.');
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20014,
                'Order or menu item was not found.');
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20015,
                'Duplicate order line ID or line number.');
        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(-20016,
                'Invalid value supplied for the order item.');
        WHEN OTHERS THEN
            RAISE;
    END ADD_ORDER_ITEM;

    -- ---------------------------------------------------
    PROCEDURE RECORD_PAYMENT (
        p_payment_id  IN  PAYMENT.PAYMENT_ID%TYPE,
        p_order_id    IN  PAYMENT.ORDER_ID%TYPE,
        p_method_code IN  PAYMENT.METHOD_CODE%TYPE,
        p_amount      IN  PAYMENT.AMOUNT%TYPE,
        p_result      OUT VARCHAR2
    )
    IS
    BEGIN
        -- one rule for payments: reuse the standalone procedure
        PR_RECORD_PAYMENT(
            p_payment_id  => p_payment_id,
            p_order_id    => p_order_id,
            p_method_code => p_method_code,
            p_amount      => p_amount,
            p_status      => gc_pay_settled,
            p_result      => p_result
        );

        write_audit('PAYMENT', TO_CHAR(p_payment_id), 'INSERT',
                    'order ' || p_order_id || ' ' || p_method_code
                    || ' ' || p_amount);
    END RECORD_PAYMENT;

    -- ---------------------------------------------------
    PROCEDURE RECALCULATE_TOTALS (
        p_order_id IN     ORDERS.ORDER_ID%TYPE,
        p_total    IN OUT ORDERS.TOTAL_AMOUNT%TYPE
    )
    IS
        v_order ORDERS%ROWTYPE;
        v_gross ORDER_LINE.LINE_TOTAL%TYPE;
        v_net   ORDERS.NET_AMOUNT%TYPE;
        v_tax   ORDERS.TAX_AMOUNT%TYPE;
    BEGIN
        lock_open_order(p_order_id, v_order);

        SELECT NVL(SUM(LINE_TOTAL), 0)
        INTO v_gross
        FROM ORDER_LINE
        WHERE ORDER_ID = p_order_id;

        -- prices are tax-inclusive: lines = total, split net/tax out of it
        p_total := ROUND(v_gross, 0);
        v_net   := ROUND(p_total / (1 + gc_tax_rate), 3);
        v_tax   := p_total - v_net;

        UPDATE ORDERS
        SET NET_AMOUNT   = v_net,
            TAX_AMOUNT   = v_tax,
            TOTAL_AMOUNT = p_total
        WHERE ORDER_ID = p_order_id;
    EXCEPTION
        WHEN e_order_not_open THEN
            RAISE_APPLICATION_ERROR(-20032,
                'Only open orders can have their totals recalculated.');
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20033, 'Order was not found.');
        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(-20034, 'Invalid value supplied.');
        WHEN OTHERS THEN
            RAISE;
    END RECALCULATE_TOTALS;

    -- ---------------------------------------------------
    FUNCTION GET_ORDER_BALANCE (
        p_order_id IN ORDERS.ORDER_ID%TYPE
    ) RETURN NUMBER
    IS
    BEGIN
        RETURN FN_GET_ORDER_BALANCE(p_order_id);
    END GET_ORDER_BALANCE;

    -- ---------------------------------------------------
    FUNCTION IS_FULLY_PAID (
        p_order_id IN ORDERS.ORDER_ID%TYPE
    ) RETURN NUMBER
    IS
    BEGIN
        RETURN FN_IS_ORDER_FULLY_PAID(p_order_id);
    END IS_FULLY_PAID;

END PKG_RESTAURANT_ORDERS;
/

SHOW ERRORS PACKAGE BODY PKG_RESTAURANT_ORDERS;
