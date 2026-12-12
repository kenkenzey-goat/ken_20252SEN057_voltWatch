-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/procedures/03_prc_raise_anomaly_alert.sql
-- Purpose      : Raise an anomaly alert and write an audit log entry
-- ============================================================================

CREATE OR REPLACE PROCEDURE prc_raise_anomaly_alert (
    p_reading_id IN  daily_reading.reading_id%TYPE,
    p_rule_code  IN  anomaly_rule.rule_code%TYPE,
    o_alert_id   OUT alert.alert_id%TYPE
)
IS
    v_meter_id   daily_reading.meter_id%TYPE;
    v_total_kwh  daily_reading.total_kwh%TYPE;
    v_rule_id    anomaly_rule.rule_id%TYPE;
    v_threshold  anomaly_rule.threshold_value%TYPE;
    v_dup_count  PLS_INTEGER;
    e_dup_alert  EXCEPTION;
BEGIN
    SELECT meter_id, total_kwh
      INTO v_meter_id, v_total_kwh
      FROM daily_reading
     WHERE reading_id = p_reading_id;

    SELECT rule_id, threshold_value
      INTO v_rule_id, v_threshold
      FROM anomaly_rule
     WHERE rule_code = p_rule_code
       AND is_active = 'Y';

    SELECT COUNT(*)
      INTO v_dup_count
      FROM alert
     WHERE reading_id = p_reading_id
       AND rule_id = v_rule_id
       AND alert_status = 'OPEN';

    IF v_dup_count > 0 THEN
        RAISE e_dup_alert;
    END IF;

    INSERT INTO alert (
        meter_id, reading_id, rule_id,
        measured_value, alert_status, notes, triggered_at
    ) VALUES (
        v_meter_id, p_reading_id, v_rule_id,
        v_total_kwh, 'OPEN',
        'Rule ' || p_rule_code || ' exceeded threshold (' || v_threshold || ')',
        SYSTIMESTAMP
    )
    RETURNING alert_id INTO o_alert_id;

    INSERT INTO audit_log (table_name, operation_type, record_pk, details, logged_at)
    VALUES ('ALERT', 'INSERT', TO_CHAR(o_alert_id),
            'Raised alert for reading_id=' || p_reading_id || ', rule=' || p_rule_code, SYSTIMESTAMP);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20030, 'Reading ID or active Rule Code not found.');
    WHEN e_dup_alert THEN
        RAISE_APPLICATION_ERROR(-20031, 'An OPEN alert already exists for reading_id=' || p_reading_id || ' and rule ' || p_rule_code);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error in prc_raise_anomaly_alert: ' || SQLERRM);
END prc_raise_anomaly_alert;
/