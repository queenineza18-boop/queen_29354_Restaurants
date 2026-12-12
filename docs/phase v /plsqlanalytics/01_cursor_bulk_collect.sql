

 PROJECT: RESTAURANT ORDER AND SALES TRACKING SYSTEM
 STUDENT ID: 29354
 COURSE: INSY 8311
 FILE: 01_cursor_bulk_collect.sql
DESCRIPTION: EXPLICIT CURSOR WITH BULK COLLE

SET SERVEROUTPUT ON;
SET LINESIZE 200;
SET PAGESIZE 100;

PROMPT ==========================================
PROMPT CHECK CURRENT DATABASE
PROMPT ==========================================

SHOW CON_NAME;

-- STEP 1: CREATE PROCEDURE

CREATE OR REPLACE PROCEDURE PR_DISPLAY_ORDERS_BULK
AS
    CURSOR c_orders IS
        SELECT ORDER_ID,
               ORDER_NO,
               OUTLET_CODE,
               STATUS,
               TOTAL_AMOUNT
        FROM ORDERS
        ORDER BY ORDER_ID;

    TYPE t_order_batch IS TABLE OF c_orders%ROWTYPE;

    v_orders t_order_batch;
    v_total NUMBER := 0;

BEGIN
    OPEN c_orders;

    LOOP
        FETCH c_orders BULK COLLECT
        INTO v_orders LIMIT 100;

        EXIT WHEN v_orders.COUNT = 0;

        FOR i IN 1 .. v_orders.COUNT LOOP

            IF v_orders(i).ORDER_ID IS NULL THEN
                RAISE_APPLICATION_ERROR(
                    -20301,
                    'Invalid order record found.'
                );
            END IF;

            DBMS_OUTPUT.PUT_LINE(
                'Order: ' || v_orders(i).ORDER_NO ||
                ' | Outlet: ' || v_orders(i).OUTLET_CODE ||
                ' | Status: ' || v_orders(i).STATUS ||
                ' | Total: ' || v_orders(i).TOTAL_AMOUNT
            );

            v_total := v_total + 1;

        END LOOP;
    END LOOP;

    CLOSE c_orders;

    DBMS_OUTPUT.PUT_LINE(
        'Total orders processed: ' || v_total
    );

EXCEPTION
    WHEN OTHERS THEN
        IF c_orders%ISOPEN THEN
            CLOSE c_orders;
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Error processing orders: ' || SQLERRM
        );

        RAISE;
END PR_DISPLAY_ORDERS_BULK;
/

-- STEP 2: CHECK COMPILATION

SHOW ERRORS PROCEDURE PR_DISPLAY_ORDERS_BULK;

-- STEP 3: CHECK OBJECT STATUS

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PR_DISPLAY_ORDERS_BULK';

-- STEP 4: TEST PROCEDURE

PROMPT ==========================================
PROMPT TESTING EXPLICIT CURSOR BULK COLLECT
PROMPT ==========================================

EXEC PR_DISPLAY_ORDERS_BULK;

-- STEP 5: VERIFY TEST ORDERS

SELECT COUNT(*) AS TOTAL_TEST_ORDERS
FROM ORDERS
WHERE ORDER_NO LIKE 'WF-TEST-%';

PROMPT ==========================================
PROMPT CURSOR BULK COLLECT TEST COMPLETED
PROMPT ==========================================

