-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/functions/02_fn_calc_bill_amount.sql
-- Purpose      : Calculate bill amount from TARIFF_BAND based on total kWh
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_calc_bill_amount (
    p_total_kwh IN bill.total_kwh%TYPE
) RETURN bill.amount_due%TYPE
IS
    v_rate_per_kwh tariff_band.rate_per_kwh%TYPE;
    e_negative_kwh EXCEPTION;
BEGIN
    IF p_total_kwh IS NULL OR p_total_kwh < 0 THEN
        RAISE e_negative_kwh;
    END IF;

    SELECT rate_per_kwh
      INTO v_rate_per_kwh
      FROM tariff_band
     WHERE p_total_kwh >= min_kwh
       AND (max_kwh IS NULL OR p_total_kwh <= max_kwh)
       AND TRUNC(SYSDATE) >= TRUNC(effective_from)
       AND (effective_to IS NULL OR TRUNC(SYSDATE) <= TRUNC(effective_to))
     ORDER BY min_kwh DESC
     FETCH FIRST 1 ROWS ONLY;

    RETURN ROUND(p_total_kwh * v_rate_per_kwh, 2);

EXCEPTION
    WHEN e_negative_kwh THEN
        RAISE_APPLICATION_ERROR(-20002, 'Total kWh cannot be null or negative.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'No active tariff band configured for ' || p_total_kwh || ' kWh.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_calc_bill_amount: ' || SQLERRM);
END fn_calc_bill_amount;
/