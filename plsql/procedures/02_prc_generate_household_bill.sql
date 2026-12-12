-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/procedures/02_prc_generate_household_bill.sql
-- Purpose      : Calculate and upsert monthly bill for a household (IN, OUT)
-- ============================================================================

CREATE OR REPLACE PROCEDURE prc_generate_household_bill (
    p_household_id   IN  household.household_id%TYPE,
    p_billing_period IN  bill.billing_period%TYPE,
    o_bill_id        OUT bill.bill_id%TYPE,
    o_amount_due     OUT bill.amount_due%TYPE
)
IS
    v_total_kwh      bill.total_kwh%TYPE;
    v_tariff_band_id tariff_band.tariff_band_id%TYPE;
    v_existing_stat  bill.payment_status%TYPE;
    e_no_readings    EXCEPTION;
    e_period_paid    EXCEPTION;
BEGIN
    IF NOT REGEXP_LIKE(p_billing_period, '^\d{4}-(0[1-9]|1[0-2])$') THEN
        RAISE_APPLICATION_ERROR(-20020, 'Billing period must follow YYYY-MM format.');
    END IF;

    SELECT NVL(SUM(r.total_kwh), 0)
      INTO v_total_kwh
      FROM daily_reading r
      JOIN meter m ON m.meter_id = r.meter_id
     WHERE m.household_id = p_household_id
       AND TO_CHAR(r.reading_date, 'YYYY-MM') = p_billing_period;

    IF v_total_kwh = 0 THEN
        RAISE e_no_readings;
    END IF;

    o_amount_due := fn_calc_bill_amount(v_total_kwh);

    SELECT tariff_band_id
      INTO v_tariff_band_id
      FROM tariff_band
     WHERE v_total_kwh >= min_kwh
       AND (max_kwh IS NULL OR v_total_kwh <= max_kwh)
       AND TRUNC(SYSDATE) >= TRUNC(effective_from)
       AND (effective_to IS NULL OR TRUNC(SYSDATE) <= TRUNC(effective_to))
     ORDER BY min_kwh DESC
     FETCH FIRST 1 ROWS ONLY;

    BEGIN
        SELECT bill_id, payment_status
          INTO o_bill_id, v_existing_stat
          FROM bill
         WHERE household_id = p_household_id
           AND billing_period = p_billing_period;

        IF v_existing_stat = 'PAID' THEN
            RAISE e_period_paid;
        END IF;

        UPDATE bill
           SET tariff_band_id = v_tariff_band_id,
               total_kwh      = v_total_kwh,
               amount_due     = o_amount_due,
               issue_date     = TRUNC(SYSDATE),
               due_date       = TRUNC(SYSDATE) + 15
         WHERE bill_id = o_bill_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            INSERT INTO bill (
                household_id, tariff_band_id, billing_period,
                total_kwh, amount_due, payment_status, issue_date, due_date
            ) VALUES (
                p_household_id, v_tariff_band_id, p_billing_period,
                v_total_kwh, o_amount_due, 'UNPAID', TRUNC(SYSDATE), TRUNC(SYSDATE) + 15
            )
            RETURNING bill_id INTO o_bill_id;
    END;

EXCEPTION
    WHEN e_no_readings THEN
        RAISE_APPLICATION_ERROR(-20021, 'No meter readings found for household_id=' || p_household_id || ' in ' || p_billing_period);
    WHEN e_period_paid THEN
        RAISE_APPLICATION_ERROR(-20022, 'Bill ' || o_bill_id || ' is already PAID and cannot be regenerated.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error in prc_generate_household_bill: ' || SQLERRM);
END prc_generate_household_bill;
/