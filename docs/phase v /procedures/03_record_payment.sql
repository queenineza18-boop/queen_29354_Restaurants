- File: 03_test_payment_requirements.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: [YOUR GROUP]
-- Project: Restaurant Order and Sales Tracking System
-- Phase V: PL/SQL Development



SQL> SELECT METHOD_CODE, METHOD_NAME, IS_CASH
  2  FROM PAYMENT_METHOD
  3  ORDER BY METHOD_CODE;

no rows selected

SQL>
SQL> PROMPT =========================================
=========================================
SQL> PROMPT 3. PAYMENT TABLE RECORD COUNT
3. PAYMENT TABLE RECORD COUNT
SQL> PROMPT =========================================
=========================================
SQL>
SQL> SELECT COUNT(*) AS TOTAL_PAYMENTS
  2  FROM PAYMENT;

TOTAL_PAYMENTS
--------------
             0

SQL>
SQL> PROMPT =========================================
=========================================
SQL> PROMPT 4. ORDER TABLE RECORD COUNT
4. ORDER TABLE RECORD COUNT
SQL> PROMPT =========================================
=========================================
SQL>
SQL> SELECT COUNT(*) AS TOTAL_ORDERS
  2  FROM ORDERS;

TOTAL_ORDERS
------------
           0

SQL> @plsql/tests/03_test_payment_requirements.sql
SP2-0310: unable to open file "plsql/tests/03_test_payment_requirements.sql"
SQL> @C:\Users\YOUR_USERNAME\Documents\queen_29354_Restaurants\plsql\tests\03_test_payment_requirements.sql
SP2-0310: unable to open file "C:\Users\YOUR_USERNAME\Documents\queen_29354_Restaurants\plsql\tests\03_test_payment_requirements.sql"
SQL> SELECT CONSTRAINT_NAME, SEARCH_CONDITION
  2  FROM USER_CONSTRAINTS
  3  WHERE TABLE_NAME = 'PAYMENT'
  4  AND CONSTRAINT_TYPE = 'C';

CONSTRAINT_NAME                                                                                                                  SEARCH_CONDITION
-------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------
SYS_C008313                                                                                                                      "PAYMENT_ID" IS NOT NULL
SYS_C008314                                                                                                                      "ORDER_ID" IS NOT NULL
SYS_C008315                                                                                                                      "METHOD_CODE" IS NOT NULL
SYS_C008316                                                                                                                      "PAID_AT" IS NOT NULL
SYS_C008317                                                                                                                      "AMOUNT" IS NOT NULL
SYS_C008318                                                                                                                      "STATUS" IS NOT NULL
CK_PAYMENT_AMOUNT                                                                                                                amount > 0
CK_PAYMENT_STATUS                                                                                                                status IN ('SETTLED', 'VOID')

8 rows selected.

SQL> SELECT METHOD_CODE, METHOD_NAME, IS_CASH
  2  FROM PAYMENT_METHOD
  3  ORDER BY METHOD_CODE;

no rows selected

SQL> SELECT CONSTRAINT_NAME, SEARCH_CONDITION
  2  FROM USER_CONSTRAINTS
  3  WHERE TABLE_NAME IN ('OUTLET', 'PAYMENT_METHOD')
  4  AND CONSTRAINT_TYPE = 'C'
  5  ORDER BY TABLE_NAME, CONSTRAINT_NAME;

CONSTRAINT_NAME                                                                                                                  SEARCH_CONDITION
-------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------
CK_OUTLET_IS_ACTIVE                                                                                                              is_active IN ('Y', 'N')
SYS_C008220                                                                                                                      "OUTLET_CODE" IS NOT NULL
SYS_C008221                                                                                                                      "OUTLET_NAME" IS NOT NULL
SYS_C008222                                                                                                                      "CITY" IS NOT NULL
SYS_C008223                                                                                                                      "IS_ACTIVE" IS NOT NULL
CK_PAYMENT_METHOD_CASH                                                                                                           is_cash IN ('Y', 'N')
SYS_C008276                                                                                                                      "METHOD_CODE" IS NOT NULL
SYS_C008277                                                                                                                      "METHOD_NAME" IS NOT NULL
SYS_C008278                                                                                                                      "IS_CASH" IS NOT NULL

9 rows selected.

SQL>
SQL> -- =====================================================
SQL> -- File: 03_test_pr_record_payment.sql
SQL> -- Student Name: Queen Ineza
SQL> -- Student ID: 29354
SQL> -- Group: [YOUR GROUP]
SQL> -- Project: Restaurant Order and Sales Tracking System
SQL> -- Phase V: PL/SQL Development
SQL> -- Description: Tests payment recording and rollback
SQL> -- =====================================================
SQL>
SQL> SET SERVEROUTPUT ON;
SQL>
SQL> DECLARE
  2      v_result       VARCHAR2(300);
  3      v_paid_amount  ORDERS.AMOUNT_PAID%TYPE;
  4      v_order_total  ORDERS.TOTAL_AMOUNT%TYPE;
  5      v_payment_count NUMBER;
  6  BEGIN
  7      -- 1. Create temporary outlet
  8      INSERT INTO OUTLET (
  9          OUTLET_CODE, OUTLET_NAME, CITY, OPENING_DATE, IS_ACTIVE
 10      )
 11      VALUES (
 12          'TEST29354', 'Phase V Test Outlet',
 13          'Kigali', SYSDATE, 'Y'
 14      );
 15
 16      -- 2. Create temporary payment method
 17      INSERT INTO PAYMENT_METHOD (
 18          METHOD_CODE, METHOD_NAME, IS_CASH
 19      )
 20      VALUES ('CASH', 'Cash Payment', 'Y');
 21
 22      -- 3. Create a temporary order with a total of 60,000
 23      INSERT INTO ORDERS (
 24          ORDER_ID, ORDER_NO, OUTLET_CODE, STAFF_ID,
 25          ORDERED_AT, STATUS, NET_AMOUNT, TAX_AMOUNT,
 26          TOTAL_AMOUNT, AMOUNT_PAID, LOYALTY_USED
 27      )
 28      VALUES (
 29          90001, 'TEST-90001', 'TEST29354', NULL,
 30          SYSTIMESTAMP, 'OPEN', 60000, 0,
 31          60000, 0, 'N'
 32      );
 33
 34      -- 4. Record payment
 35      PR_RECORD_PAYMENT(
 36          p_payment_id  => 90001,
 37          p_order_id    => 90001,
 38          p_method_code => 'CASH',
 39          p_amount      => 30000,
 40          p_status      => 'SETTLED',
 41          p_result      => v_result
 42      );
 43
 44      DBMS_OUTPUT.PUT_LINE(v_result);
 45
 46      -- 5. Verify updated order balance
 47      SELECT AMOUNT_PAID, TOTAL_AMOUNT
 48      INTO v_paid_amount, v_order_total
 49      FROM ORDERS
 50      WHERE ORDER_ID = 90001;
 51
 52      DBMS_OUTPUT.PUT_LINE('Order total: ' || v_order_total);
 53      DBMS_OUTPUT.PUT_LINE('Amount paid: ' || v_paid_amount);
 54      DBMS_OUTPUT.PUT_LINE('Remaining balance: '
 55                           || (v_order_total - v_paid_amount));
 56
 57      -- 6. Verify payment record
 58      SELECT COUNT(*)
 59      INTO v_payment_count
 60      FROM PAYMENT
 61      WHERE PAYMENT_ID = 90001
 62      AND STATUS = 'SETTLED';
 63
 64      DBMS_OUTPUT.PUT_LINE('Settled payment records: '
 65                           || v_payment_count);
 66
 67      -- 7. Roll back all temporary test data
 68      ROLLBACK;
 69
 70      DBMS_OUTPUT.PUT_LINE('ROLLBACK successful. Test data removed.');
 71
 72  EXCEPTION
 73      WHEN OTHERS THEN
 74          ROLLBACK;
 75          DBMS_OUTPUT.PUT_LINE('TEST FAILED: ' || SQLERRM);
 76          RAISE;
 77  END;
 78  /
Payment recorded successfully. Amount paid: 30000
Order total: 60000
Amount paid: 30000
Remaining balance: 30000
Settled payment records: 1
ROLLBACK successful. Test data removed.

PL/SQL procedure successfully completed.

SQL>
