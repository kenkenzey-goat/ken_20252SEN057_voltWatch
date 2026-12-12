-- ============================================================================
-- VoltWatch Reporting Views & End-to-End Verification Script
-- Target Schema : KEN_ADMIN (in B_20252SEN057_KEN_VW_DB)
-- Run After     : 01_create_3nf_schema.sql, 02_seed_and_load_data.sql,
--                 and 03_plsql_automation_layer.sql
-- ============================================================================

-- ============================================================================
-- 1. REPORTING VIEWS
-- ============================================================================
CREATE OR REPLACE VIEW vw_household_bills AS
SELECT b.bill_id,
       h.account_number,
       h.household_name,
       b.billing_period,
       tb.band_code,
       tb.rate_per_kwh,
       b.total_kwh,
       b.amount_due,
       b.payment_status,
       b.issue_date,
       b.due_date
FROM bill b
JOIN household h ON h.household_id = b.household_id
JOIN tariff_band tb ON tb.tariff_band_id = b.tariff_band_id;

CREATE OR REPLACE VIEW vw_active_alerts AS
SELECT a.alert_id,
       h.account_number,
       h.household_name,
       m.meter_serial,
       dr.reading_date,
       ar.rule_code,
       ar.severity,
       a.measured_value,
       a.alert_status,
       a.notes,
       a.triggered_at
FROM alert a
JOIN meter m ON m.meter_id = a.meter_id
JOIN household h ON h.household_id = m.household_id
JOIN anomaly_rule ar ON ar.rule_id = a.rule_id
LEFT JOIN daily_reading dr ON dr.reading_id = a.reading_id;

-- ============================================================================
-- 2. FUNCTIONAL TESTS (BILL PAYMENT & TRIGGER AUDIT)
-- ============================================================================
DECLARE
  v_status bill.payment_status%TYPE;
BEGIN
  SELECT payment_status
  INTO v_status
  FROM bill
  WHERE bill_id = 2;

  IF v_status <> 'PAID' THEN
    voltwatch_billing_pkg.mark_bill_paid(2);
  END IF;

  COMMIT;
END;
/

-- ============================================================================
-- 3. VERIFICATION QUERIES
-- ============================================================================

-- Confirm views exist
SELECT view_name
FROM user_views
WHERE view_name IN ('VW_HOUSEHOLD_BILLS', 'VW_ACTIVE_ALERTS')
ORDER BY view_name;

-- Confirm zero invalid objects in KEN_ADMIN
SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID';

-- Confirm scheduler jobs are enabled
SELECT job_name, state, enabled, repeat_interval
FROM user_scheduler_jobs
ORDER BY job_name;

-- Confirm row counts across all 10 normalized tables
SELECT 'HOUSEHOLD'     AS table_name, COUNT(*) AS row_count FROM household     UNION ALL
SELECT 'APP_USER',                    COUNT(*)            FROM app_user      UNION ALL
SELECT 'TARIFF_BAND',                 COUNT(*)            FROM tariff_band   UNION ALL
SELECT 'ANOMALY_RULE',                COUNT(*)            FROM anomaly_rule  UNION ALL
SELECT 'METER',                       COUNT(*)            FROM meter         UNION ALL
SELECT 'DAILY_READING',               COUNT(*)            FROM daily_reading UNION ALL
SELECT 'BILL',                        COUNT(*)            FROM bill          UNION ALL
SELECT 'ALERT',                       COUNT(*)            FROM alert         UNION ALL
SELECT 'INSPECTION',                  COUNT(*)            FROM inspection    UNION ALL
SELECT 'AUDIT_LOG',                   COUNT(*)            FROM audit_log;

-- Inspect household bills, active alerts, and recent audit log entries
SELECT *
FROM vw_household_bills
ORDER BY billing_period, account_number, bill_id;

SELECT *
FROM vw_active_alerts
ORDER BY alert_id;

SELECT audit_id, table_name, operation_type, record_pk, details, logged_at
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 10 ROWS ONLY;