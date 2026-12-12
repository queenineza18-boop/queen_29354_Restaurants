-- =====================================================
-- File: 03_pr_record_payment.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Records a payment (BCA / CASH / GOFOOD) against an
--              order, adds it to ORDERS.amount_paid and marks the
--              order PAID once the balance reaches zero.
--              COMMIT is left to the caller (see plsql/README.md Q5).
-- Note: this file used to hold a pasted SQL*Plus session instead of
--       the procedure; that session's test now lives in
--       tests/phase5/03_test_pr_record_payment.sql
-- =====================================================

CREATE OR REPLACE PROCEDURE PR_RECORD_PAYMENT (
    p_payment_id  IN  PAYMENT.PAYMENT_ID%TYPE,
    p_order_id    IN  PAYMENT.ORDER_ID%TYPE,
    p_method_code IN  PAYMENT.METHOD_CODE%TYPE,
    p_amount      IN  PAYMENT.AMOUNT%TYPE,
    p_status      IN  PAYMENT.STATUS%TYPE,
    p_result      OUT VARCHAR2
)
IS
    v_order_status ORDERS.STATUS%TYPE;
    v_total_amount ORDERS.TOTAL_AMOUNT%TYPE;
    v_amount_paid  ORDERS.AMOUNT_PAID%TYPE;
    v_method_code  PAYMENT_METHOD.METHOD_CODE%TYPE;
    v_status       PAYMENT.STATUS%TYPE;

    e_order_not_payable EXCEPTION;
    e_overpayment       EXCEPTION;
BEGIN
    -- 1. Validate inputs
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20021,
            'Payment amount must be greater than zero.');
    END IF;

    v_status := UPPER(TRIM(NVL(p_status, 'SETTLED')));
    IF v_status NOT IN ('SETTLED', 'VOID') THEN
        RAISE_APPLICATION_ERROR(-20022,
            'Payment status must be SETTLED or VOID.');
    END IF;

    -- 2. Payment method must exist (NO_DATA_FOUND otherwise)
    BEGIN
        SELECT METHOD_CODE
        INTO v_method_code
        FROM PAYMENT_METHOD
        WHERE METHOD_CODE = UPPER(TRIM(p_method_code));
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20023,
                'Unknown payment method: ' || p_method_code);
    END;

    -- 3. Lock the order row so two tills cannot pay it at once
    SELECT STATUS, TOTAL_AMOUNT, AMOUNT_PAID
    INTO v_order_status, v_total_amount, v_amount_paid
    FROM ORDERS
    WHERE ORDER_ID = p_order_id
    FOR UPDATE;

    IF v_order_status IN ('CANCELLED', 'CLOSED') THEN
        RAISE e_order_not_payable;
    END IF;

    IF v_status = 'SETTLED'
       AND v_amount_paid + p_amount > v_total_amount THEN
        RAISE e_overpayment;
    END IF;

    -- 4. Insert the payment
    INSERT INTO PAYMENT (
        PAYMENT_ID, ORDER_ID, METHOD_CODE, PAID_AT, AMOUNT, STATUS
    )
    VALUES (
        p_payment_id, p_order_id, v_method_code,
        SYSTIMESTAMP, p_amount, v_status
    );

    -- 5. Only a settled payment changes what has been paid
    IF v_status = 'SETTLED' THEN
        v_amount_paid := v_amount_paid + p_amount;

        UPDATE ORDERS
        SET AMOUNT_PAID = v_amount_paid,
            STATUS      = CASE
                            WHEN v_amount_paid >= v_total_amount
                            THEN 'PAID'
                            ELSE STATUS
                          END
        WHERE ORDER_ID = p_order_id;
    END IF;

    p_result := 'Payment recorded successfully. Amount paid: '
                || TO_CHAR(v_amount_paid);

EXCEPTION
    WHEN e_order_not_payable THEN
        RAISE_APPLICATION_ERROR(-20024,
            'Order ' || p_order_id || ' is ' || v_order_status
            || ' and cannot take payments.');

    WHEN e_overpayment THEN
        RAISE_APPLICATION_ERROR(-20025,
            'Payment of ' || p_amount || ' exceeds the balance of '
            || TO_CHAR(v_total_amount - v_amount_paid) || '.');

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20026, 'Order was not found.');

    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20027, 'Duplicate payment ID.');

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20028,
            'Invalid value supplied for the payment.');

    WHEN OTHERS THEN
        RAISE;
END PR_RECORD_PAYMENT;
/

SHOW ERRORS PROCEDURE PR_RECORD_PAYMENT;
