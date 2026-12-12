CREATE OR REPLACE FUNCTION FN_CALCULATE_ORDER_TAX (
    p_net_amount IN NUMBER,
    p_tax_rate IN NUMBER
)
RETURN NUMBER
IS
    v_tax_amount NUMBER(12,2);
BEGIN
    IF p_net_amount IS NULL OR p_net_amount < 0 THEN
        RAISE_APPLICATION_ERROR(-20101,
            'Net amount cannot be negative or null.');
    END IF;

    IF p_tax_rate IS NULL OR p_tax_rate < 0 OR p_tax_rate > 1 THEN
        RAISE_APPLICATION_ERROR(-20102,
            'Tax rate must be between 0 and 1.');
    END IF;

    v_tax_amount := ROUND(p_net_amount * p_tax_rate, 2);

    RETURN v_tax_amount;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20103,
            'Invalid amount or tax rate.');
    WHEN OTHERS THEN
        RAISE;
END FN_CALCULATE_ORDER_TAX;
/
SELECT FN_CALCULATE_ORDER_TAX(60000, 0.18) AS TAX_AMOUNT
FROM DUAL;
