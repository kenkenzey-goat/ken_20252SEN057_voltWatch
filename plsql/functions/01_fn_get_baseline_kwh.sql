-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/functions/01_fn_get_baseline_kwh.sql
-- Purpose      : Lookup historical baseline daily kWh for a meter prior to a date
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_get_baseline_kwh (
    p_meter_id     IN daily_reading.meter_id%TYPE,
    p_before_date  IN daily_reading.reading_date%TYPE DEFAULT SYSDATE
) RETURN NUMBER
IS
    v_baseline_kwh NUMBER(10, 3);
    v_meter_exists PLS_INTEGER;
    e_meter_not_found EXCEPTION;
BEGIN
    SELECT COUNT(*)
      INTO v_meter_exists
      FROM meter
     WHERE meter_id = p_meter_id;

    IF v_meter_exists = 0 THEN
        RAISE e_meter_not_found;
    END IF;

    SELECT NVL(ROUND(AVG(total_kwh), 3), 0)
      INTO v_baseline_kwh
      FROM daily_reading
     WHERE meter_id = p_meter_id
       AND reading_date < TRUNC(p_before_date);

    RETURN v_baseline_kwh;

EXCEPTION
    WHEN e_meter_not_found THEN
        RAISE_APPLICATION_ERROR(-20001, 'Meter ID ' || p_meter_id || ' does not exist.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_get_baseline_kwh: ' || SQLERRM);
END fn_get_baseline_kwh;
/