-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/procedures/04_prc_close_alert_inspection.sql
-- Purpose      : Close an open alert, record field inspection, and log audit
-- ============================================================================

CREATE OR REPLACE PROCEDURE prc_close_alert_inspection (
    p_alert_id      IN  alert.alert_id%TYPE,
    p_inspector_id  IN  inspection.inspector_id%TYPE,
    p_findings      IN  inspection.findings%TYPE,
    p_action_taken  IN  inspection.outcome%TYPE,
    o_inspection_id OUT inspection.inspection_id%TYPE
)
IS
    v_alert_status alert.alert_status%TYPE;
    v_household_id inspection.household_id%TYPE;
    e_not_open     EXCEPTION;
BEGIN
    SAVEPOINT sp_before_close_alert;

    SELECT a.alert_status, m.household_id
      INTO v_alert_status, v_household_id
      FROM alert a
      JOIN meter m ON m.meter_id = a.meter_id
     WHERE a.alert_id = p_alert_id
       FOR UPDATE OF a.alert_status;

    IF v_alert_status <> 'OPEN' THEN
        RAISE e_not_open;
    END IF;

    INSERT INTO inspection (
        alert_id, household_id, inspector_id,
        scheduled_date, completed_date, outcome, findings
    ) VALUES (
        p_alert_id, v_household_id, p_inspector_id,
        TRUNC(SYSDATE), TRUNC(SYSDATE), p_action_taken, p_findings
    )
    RETURNING inspection_id INTO o_inspection_id;

    UPDATE alert
       SET alert_status = 'RESOLVED',
           notes        = SUBSTR(NVL(notes, '') || ' | Resolved: ' || NVL(p_action_taken, 'Closed'), 1, 500)
     WHERE alert_id = p_alert_id;

    INSERT INTO audit_log (table_name, operation_type, record_pk, details, logged_at)
    VALUES ('ALERT', 'UPDATE', TO_CHAR(p_alert_id),
            'Closed alert via inspection_id=' || o_inspection_id || ' by user_id=' || p_inspector_id, SYSTIMESTAMP);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_before_close_alert;
        RAISE_APPLICATION_ERROR(-20040, 'Alert ID ' || p_alert_id || ' does not exist.');
    WHEN e_not_open THEN
        ROLLBACK TO sp_before_close_alert;
        RAISE_APPLICATION_ERROR(-20041, 'Alert ID ' || p_alert_id || ' is already ' || v_alert_status || '.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_before_close_alert;
        RAISE_APPLICATION_ERROR(-20099, 'Error in prc_close_alert_inspection: ' || SQLERRM);
END prc_close_alert_inspection;
/