-- 1. Seed TARIFF_BAND reference rows
INSERT INTO tariff_band (band_code, band_name, min_kwh, max_kwh, rate_per_kwh, effective_from, effective_to)
VALUES ('BAND_LOW', 'Residential Lifeline (0-5 kWh/day)', 0, 5, 0.12, DATE '2026-01-01', NULL);

INSERT INTO tariff_band (band_code, band_name, min_kwh, max_kwh, rate_per_kwh, effective_from, effective_to)
VALUES ('BAND_STD', 'Residential Standard (5-15 kWh/day)', 5.001, 15, 0.18, DATE '2026-01-01', NULL);

INSERT INTO tariff_band (band_code, band_name, min_kwh, max_kwh, rate_per_kwh, effective_from, effective_to)
VALUES ('BAND_HIGH', 'Residential High Usage (>15 kWh/day)', 15.001, NULL, 0.26, DATE '2026-01-01', NULL);

-- 2. Seed ANOMALY_RULE reference rows
INSERT INTO anomaly_rule (rule_code, rule_name, metric_name, threshold_value, severity, is_active)
VALUES ('SPIKE_DAILY_KWH', 'Abnormal Daily Consumption Spike', 'TOTAL_KWH', 25.0000, 'HIGH', 'Y');

INSERT INTO anomaly_rule (rule_code, rule_name, metric_name, threshold_value, severity, is_active)
VALUES ('LOW_VOLT_DROP', 'Under-Voltage Brownout Condition', 'AVG_VOLTAGE', 215.0000, 'MEDIUM', 'Y');

INSERT INTO anomaly_rule (rule_code, rule_name, metric_name, threshold_value, severity, is_active)
VALUES ('HIGH_CURRENT_PEAK', 'High Average Current Draw', 'AVG_INTENSITY', 12.0000, 'HIGH', 'Y');

-- 3. Seed HOUSEHOLD & METER rows (for loading sample_readings)
INSERT INTO household (account_number, household_name, address_line, city_sector, status, registered_date)
VALUES ('HH-0001', 'Kigali Sample Residence 01', 'KG 14 Ave 22', 'Niboye', 'ACTIVE', DATE '2026-01-10');

INSERT INTO household (account_number, household_name, address_line, city_sector, status, registered_date)
VALUES ('HH-0002', 'Kigali Sample Residence 02', 'KG 28 St 09', 'Kicukiro', 'ACTIVE', DATE '2026-01-15');

INSERT INTO app_user (household_id, full_name, email, role_name, is_active)
VALUES (NULL, 'Ken Admin', 'ken.admin@voltwatch.local', 'ADMIN', 'Y');

INSERT INTO app_user (household_id, full_name, email, role_name, is_active)
VALUES (NULL, 'Field Inspector 01', 'inspector01@voltwatch.local', 'INSPECTOR', 'Y');

INSERT INTO meter (household_id, meter_serial, meter_type, install_date, status)
SELECT household_id, 'MTR-VW-1001', 'SMART_SINGLE', DATE '2026-01-10', 'ACTIVE'
FROM household WHERE account_number = 'HH-0001';

INSERT INTO meter (household_id, meter_serial, meter_type, install_date, status)
SELECT household_id, 'MTR-VW-1002', 'SMART_SINGLE', DATE '2026-01-15', 'ACTIVE'
FROM household WHERE account_number = 'HH-0002';

-- 4. Load aggregated daily sample_readings into DAILY_READING
-- Replace or expand the SELECT rows below with your full sample_readings dataset
INSERT INTO daily_reading (
  meter_id, reading_date, total_kwh,
  sub_metering_1, sub_metering_2, sub_metering_3,
  avg_voltage, avg_intensity, sample_count
)
SELECT m.meter_id, s.reading_date, s.total_kwh,
       s.sub_metering_1, s.sub_metering_2, s.sub_metering_3,
       s.avg_voltage, s.avg_intensity, s.sample_count
FROM (
  SELECT 'MTR-VW-1001' AS meter_serial, DATE '2026-12-01' AS reading_date, 12.4500 AS total_kwh, 1.2000 AS sub_metering_1, 1.8500 AS sub_metering_2, 6.4000 AS sub_metering_3, 234.500 AS avg_voltage, 3.680 AS avg_intensity, 1440 AS sample_count FROM DUAL UNION ALL
  SELECT 'MTR-VW-1001' AS meter_serial, DATE '2026-12-02' AS reading_date, 14.1200 AS total_kwh, 1.5000 AS sub_metering_1, 2.1000 AS sub_metering_2, 7.1000 AS sub_metering_3, 233.800 AS avg_voltage, 4.120 AS avg_intensity, 1440 AS sample_count FROM DUAL UNION ALL
  SELECT 'MTR-VW-1001' AS meter_serial, DATE '2026-12-03' AS reading_date, 28.9000 AS total_kwh, 4.2000 AS sub_metering_1, 5.4000 AS sub_metering_2, 11.8000 AS sub_metering_3, 229.400 AS avg_voltage, 8.550 AS avg_intensity, 1440 AS sample_count FROM DUAL UNION ALL
  SELECT 'MTR-VW-1002' AS meter_serial, DATE '2026-12-01' AS reading_date,  8.7600 AS total_kwh, 0.8000 AS sub_metering_1, 1.1000 AS sub_metering_2, 4.5000 AS sub_metering_3, 235.100 AS avg_voltage, 2.590 AS avg_intensity, 1440 AS sample_count FROM DUAL UNION ALL
  SELECT 'MTR-VW-1002' AS meter_serial, DATE '2026-12-02' AS reading_date,  9.3400 AS total_kwh, 0.9500 AS sub_metering_1, 1.2500 AS sub_metering_2, 4.9000 AS sub_metering_3, 234.900 AS avg_voltage, 2.760 AS avg_intensity, 1440 AS sample_count FROM DUAL
) s
JOIN meter m ON m.meter_serial = s.meter_serial;

-- 5. Seed initial BILL, ALERT, INSPECTION, and AUDIT_LOG records
INSERT INTO bill (household_id, tariff_band_id, billing_period, total_kwh, amount_due, issue_date, due_date, payment_status)
SELECT h.household_id, tb.tariff_band_id, '2026-12', 415.0000, 74.70, DATE '2026-12-05', DATE '2026-12-20', 'UNPAID'
FROM household h
CROSS JOIN tariff_band tb
WHERE h.account_number = 'HH-0001'
  AND tb.band_code = 'BAND_STD';

INSERT INTO alert (meter_id, reading_id, rule_id, measured_value, alert_status, notes)
SELECT dr.meter_id, dr.reading_id, ar.rule_id, dr.total_kwh, 'OPEN', 'Daily kWh exceeded 25.00 threshold'
FROM daily_reading dr
JOIN meter m ON m.meter_id = dr.meter_id
JOIN anomaly_rule ar ON ar.rule_code = 'SPIKE_DAILY_KWH'
WHERE m.meter_serial = 'MTR-VW-1001'
  AND dr.reading_date = DATE '2026-12-03';

INSERT INTO inspection (alert_id, household_id, inspector_id, scheduled_date, outcome, findings)
SELECT a.alert_id, m.household_id, u.user_id, DATE '2026-12-14', 'PENDING', 'Scheduled check for abnormal daily spike'
FROM alert a
JOIN meter m ON m.meter_id = a.meter_id
JOIN app_user u ON u.email = 'inspector01@voltwatch.local'
WHERE ROWNUM = 1;

INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
SELECT user_id, 'DAILY_READING', 'INSERT', 'SEED_BATCH_01', 'Seeded reference bands, rules, and sample readings'
FROM app_user
WHERE email = 'ken.admin@voltwatch.local';

COMMIT;

-- Row-count verification across all 10 tables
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