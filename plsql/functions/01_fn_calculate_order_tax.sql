-- =====================================================
-- File: 01_fn_calculate_order_tax.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development
-- Description: Calculation function. Returns the tax on a
--              pre-tax (net) amount. The restaurant rate is
--              11 % (PKG_RESTAURANT_ORDERS.gc_tax_rate).
-- =====================================================

CREATE OR REPLACE FUNCTION FN_CALCULATE_ORDER_TAX (
    p_net_amount IN ORDERS.NET_AMOUNT%TYPE,
    p_tax_rate   IN NUMBER
)
RETURN NUMBER
IS
    v_tax_amount ORDERS.TAX_AMOUNT%TYPE;
BEGIN
    IF p_net_amount IS NULL OR p_net_amount < 0 THEN
        RAISE_APPLICATION_ERROR(-20101,
            'Net amount cannot be negative or null.');
    END IF;

    IF p_tax_rate IS NULL OR p_tax_rate < 0 OR p_tax_rate > 1 THEN
        RAISE_APPLICATION_ERROR(-20102,
            'Tax rate must be between 0 and 1.');
    END IF;

    v_tax_amount := ROUND(p_net_amount * p_tax_rate, 3);

    RETURN v_tax_amount;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20103,
            'Invalid amount or tax rate.');
    WHEN OTHERS THEN
        RAISE;
END FN_CALCULATE_ORDER_TAX;
/

SHOW ERRORS FUNCTION FN_CALCULATE_ORDER_TAX;

-- Quick check: 20720.721 net at 11 % -> 2279.279 (receipt total 23000)
SELECT FN_CALCULATE_ORDER_TAX(20720.721, 0.11) AS TAX_AMOUNT
FROM DUAL;
