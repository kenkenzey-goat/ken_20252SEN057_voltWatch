-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/functions/03_fn_validate_reading.sql
-- Purpose      : Validate meter status, reading bounds, and duplicate dates
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_validate_reading (
    p_meter_id     IN daily_reading.meter_id%TYPE,
    p_reading_date IN daily_reading.reading_date%TYPE,
    p_total_kwh    IN daily_reading.total_kwh%TYPE,
    p_avg_voltage  IN daily_reading.avg_voltage%TYPE
) RETURN VARCHAR2
IS
    v_meter_status meter.status%TYPE;
    v_dup_count    PLS_INTEGER;
BEGIN
    SELECT status
      INTO v_meter_status
      FROM meter
     WHERE meter_id = p_meter_id;

    IF v_meter_status <> 'ACTIVE' THEN
        RETURN 'INVALID: Meter ' || p_meter_id || ' is not ACTIVE (' || v_meter_status || ')';
    END IF;

    IF p_total_kwh IS NULL OR p_total_kwh < 0 OR p_total_kwh > 500 THEN
        RETURN 'INVALID: total_kwh out of allowed range (0 - 500)';
    END IF;

    IF p_avg_voltage IS NOT NULL AND (p_avg_voltage < 180 OR p_avg_voltage > 260) THEN
        RETURN 'INVALID: avg_voltage out of safe range (180V - 260V)';
    END IF;

    SELECT COUNT(*)
      INTO v_dup_count
      FROM daily_reading
     WHERE meter_id = p_meter_id
       AND TRUNC(reading_date) = TRUNC(p_reading_date);

    IF v_dup_count > 0 THEN
        RETURN 'INVALID: Duplicate reading exists for meter_id=' || p_meter_id || ' on ' || TO_CHAR(p_reading_date, 'YYYY-MM-DD');
    END IF;

    RETURN 'VALID';

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'INVALID: Meter ID ' || p_meter_id || ' not found';
    WHEN OTHERS THEN
        RETURN 'INVALID: ' || SQLERRM;
END fn_validate_reading;
/