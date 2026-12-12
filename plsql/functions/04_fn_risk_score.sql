-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/functions/04_fn_risk_score.sql
-- Purpose      : Calculate 0-100 anomaly risk score from spike ratio & open alerts
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_risk_score (
    p_meter_id     IN daily_reading.meter_id%TYPE,
    p_reading_date IN daily_reading.reading_date%TYPE,
    p_total_kwh    IN daily_reading.total_kwh%TYPE
) RETURN NUMBER
IS
    v_baseline_kwh NUMBER(10, 3);
    v_open_alerts  PLS_INTEGER;
    v_ratio_score  NUMBER(10, 2) := 0;
    v_total_score  NUMBER(5, 2);
BEGIN
    v_baseline_kwh := fn_get_baseline_kwh(p_meter_id, p_reading_date);

    IF v_baseline_kwh > 0 THEN
        v_ratio_score := LEAST(70, GREATEST(0, ((p_total_kwh - v_baseline_kwh) / v_baseline_kwh) * 50));
    ELSIF p_total_kwh > 25 THEN
        v_ratio_score := 60;
    END IF;

    SELECT COUNT(*)
      INTO v_open_alerts
      FROM alert
     WHERE meter_id = p_meter_id
       AND alert_status = 'OPEN';

    v_total_score := LEAST(100, ROUND(v_ratio_score + (v_open_alerts * 15), 2));
    RETURN v_total_score;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error calculating risk score: ' || SQLERRM);
END fn_risk_score;
/