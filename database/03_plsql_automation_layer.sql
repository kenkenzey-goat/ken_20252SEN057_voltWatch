
-- ============================================================================
-- 1. ANOMALY DETECTION PACKAGE
-- ============================================================================
CREATE OR REPLACE PACKAGE voltwatch_anomaly_pkg AS
  -- Evaluates one daily_reading row against all active anomaly rules
  PROCEDURE evaluate_reading(
    p_reading_id IN daily_reading.reading_id%TYPE
  );

  -- Evaluates all readings for a specific date (defaults to yesterday)
  PROCEDURE evaluate_readings_by_date(
    p_reading_date IN DATE DEFAULT TRUNC(SYSDATE) - 1
  );

  -- Evaluates all historical readings currently in daily_reading
  PROCEDURE evaluate_all_readings;
END voltwatch_anomaly_pkg;
/

CREATE OR REPLACE PACKAGE BODY voltwatch_anomaly_pkg AS

  PROCEDURE log_audit(
    p_table_name IN VARCHAR2,
    p_op_type    IN VARCHAR2,
    p_record_pk  IN VARCHAR2,
    p_details    IN VARCHAR2
  ) IS
  BEGIN
    INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
    VALUES (NULL, p_table_name, p_op_type, p_record_pk, p_details);
  END log_audit;

  PROCEDURE evaluate_reading(
    p_reading_id IN daily_reading.reading_id%TYPE
  ) IS
    v_rec       daily_reading%ROWTYPE;
    v_val       NUMBER;
    v_triggered BOOLEAN;
    v_exists    NUMBER;
    v_alert_id  alert.alert_id%TYPE;
  BEGIN
    SELECT *
    INTO v_rec
    FROM daily_reading
    WHERE reading_id = p_reading_id;

    FOR r IN (
      SELECT rule_id, rule_code, metric_name, threshold_value
      FROM anomaly_rule
      WHERE is_active = 'Y'
    ) LOOP
      v_triggered := FALSE;
      v_val := NULL;

      IF UPPER(r.metric_name) = 'TOTAL_KWH' THEN
        v_val := v_rec.total_kwh;
        v_triggered := (v_val > r.threshold_value);
      ELSIF UPPER(r.metric_name) = 'AVG_VOLTAGE' THEN
        v_val := v_rec.avg_voltage;
        -- Under-voltage alert triggers when average voltage drops below threshold
        v_triggered := (v_val IS NOT NULL AND v_val < r.threshold_value);
      ELSIF UPPER(r.metric_name) = 'AVG_INTENSITY' THEN
        v_val := v_rec.avg_intensity;
        v_triggered := (v_val IS NOT NULL AND v_val > r.threshold_value);
      END IF;

      IF v_triggered THEN
        SELECT COUNT(*)
        INTO v_exists
        FROM alert
        WHERE reading_id = v_rec.reading_id
          AND rule_id    = r.rule_id;

        IF v_exists = 0 THEN
          INSERT INTO alert (
            meter_id, reading_id, rule_id, measured_value, alert_status, notes
          )
          VALUES (
            v_rec.meter_id,
            v_rec.reading_id,
            r.rule_id,
            v_val,
            'OPEN',
            'Auto-detected by ' || r.rule_code || ' (measured=' || ROUND(v_val, 3) ||
            ', threshold=' || r.threshold_value || ')'
          )
          RETURNING alert_id INTO v_alert_id;

          log_audit(
            'ALERT',
            'INSERT',
            TO_CHAR(v_alert_id),
            'Triggered ' || r.rule_code || ' on reading_id=' || v_rec.reading_id
          );
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END evaluate_reading;

  PROCEDURE evaluate_readings_by_date(
    p_reading_date IN DATE DEFAULT TRUNC(SYSDATE) - 1
  ) IS
    v_count NUMBER := 0;
  BEGIN
    FOR rec IN (
      SELECT reading_id
      FROM daily_reading
      WHERE TRUNC(reading_date) = TRUNC(p_reading_date)
    ) LOOP
      evaluate_reading(rec.reading_id);
      v_count := v_count + 1;
    END LOOP;

    log_audit(
      'DAILY_READING',
      'JOB',
      TO_CHAR(TRUNC(p_reading_date), 'YYYY-MM-DD'),
      'Anomaly scan completed for ' || v_count || ' reading(s)'
    );
  END evaluate_readings_by_date;

  PROCEDURE evaluate_all_readings IS
    v_count NUMBER := 0;
  BEGIN
    FOR rec IN (
      SELECT reading_id
      FROM daily_reading
      ORDER BY reading_date
    ) LOOP
      evaluate_reading(rec.reading_id);
      v_count := v_count + 1;
    END LOOP;

    log_audit(
      'DAILY_READING',
      'JOB',
      'ALL_READINGS',
      'Full anomaly scan completed across ' || v_count || ' reading(s)'
    );
  END evaluate_all_readings;

END voltwatch_anomaly_pkg;
/

-- ============================================================================
-- 2. BILLING PACKAGE
-- ============================================================================
CREATE OR REPLACE PACKAGE voltwatch_billing_pkg AS
  -- Resolves the active tariff band for a daily average kWh rate
  FUNCTION get_tariff_band_id(
    p_avg_daily_kwh IN NUMBER,
    p_as_of_date    IN DATE DEFAULT SYSDATE
  ) RETURN tariff_band.tariff_band_id%TYPE;

  -- Generates or updates the monthly bill for one household (YYYY-MM)
  PROCEDURE generate_household_bill(
    p_household_id   IN household.household_id%TYPE,
    p_billing_period IN VARCHAR2
  );

  -- Generates monthly bills for all ACTIVE households (defaults to previous month)
  PROCEDURE generate_monthly_bills(
    p_billing_period IN VARCHAR2 DEFAULT TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'YYYY-MM')
  );

  -- Marks an existing bill as PAID
  PROCEDURE mark_bill_paid(
    p_bill_id IN bill.bill_id%TYPE
  );
END voltwatch_billing_pkg;
/

CREATE OR REPLACE PACKAGE BODY voltwatch_billing_pkg AS

  FUNCTION get_tariff_band_id(
    p_avg_daily_kwh IN NUMBER,
    p_as_of_date    IN DATE DEFAULT SYSDATE
  ) RETURN tariff_band.tariff_band_id%TYPE IS
    v_band_id tariff_band.tariff_band_id%TYPE;
  BEGIN
    SELECT tariff_band_id
    INTO v_band_id
    FROM tariff_band
    WHERE p_avg_daily_kwh >= min_kwh
      AND (max_kwh IS NULL OR p_avg_daily_kwh <= max_kwh)
      AND effective_from <= TRUNC(p_as_of_date)
      AND (effective_to IS NULL OR effective_to >= TRUNC(p_as_of_date))
    ORDER BY min_kwh DESC
    FETCH FIRST 1 ROWS ONLY;

    RETURN v_band_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      SELECT tariff_band_id
      INTO v_band_id
      FROM tariff_band
      WHERE band_code = 'BAND_STD';
      RETURN v_band_id;
  END get_tariff_band_id;

  PROCEDURE generate_household_bill(
    p_household_id   IN household.household_id%TYPE,
    p_billing_period IN VARCHAR2
  ) IS
    v_period_start DATE;
    v_period_end   DATE;
    v_total_kwh    NUMBER(12,4);
    v_reading_days NUMBER;
    v_avg_daily    NUMBER(12,4);
    v_band_id      tariff_band.tariff_band_id%TYPE;
    v_rate         tariff_band.rate_per_kwh%TYPE;
    v_amount_due   NUMBER(12,2);
    v_bill_id      bill.bill_id%TYPE;
  BEGIN
    v_period_start := TO_DATE(p_billing_period || '-01', 'YYYY-MM-DD');
    v_period_end   := LAST_DAY(v_period_start);

    SELECT NVL(SUM(dr.total_kwh), 0), COUNT(dr.reading_id)
    INTO v_total_kwh, v_reading_days
    FROM daily_reading dr
    JOIN meter m ON m.meter_id = dr.meter_id
    WHERE m.household_id = p_household_id
      AND dr.reading_date BETWEEN v_period_start AND v_period_end;

    -- Skip households with zero readings in the target billing period
    IF v_reading_days = 0 THEN
      RETURN;
    END IF;

    v_avg_daily  := v_total_kwh / v_reading_days;
    v_band_id    := get_tariff_band_id(v_avg_daily, v_period_end);

    SELECT rate_per_kwh
    INTO v_rate
    FROM tariff_band
    WHERE tariff_band_id = v_band_id;

    v_amount_due := ROUND(v_total_kwh * v_rate, 2);

    MERGE INTO bill b
    USING (
      SELECT p_household_id AS household_id, p_billing_period AS billing_period
      FROM DUAL
    ) src
    ON (b.household_id = src.household_id AND b.billing_period = src.billing_period)
    WHEN MATCHED THEN
      UPDATE SET
        b.tariff_band_id = v_band_id,
        b.total_kwh      = v_total_kwh,
        b.amount_due     = v_amount_due,
        b.issue_date     = TRUNC(SYSDATE),
        b.due_date       = TRUNC(SYSDATE) + 15
      WHERE b.payment_status <> 'PAID'
    WHEN NOT MATCHED THEN
      INSERT (
        household_id, tariff_band_id, billing_period,
        total_kwh, amount_due, issue_date, due_date, payment_status
      )
      VALUES (
        p_household_id, v_band_id, p_billing_period,
        v_total_kwh, v_amount_due, TRUNC(SYSDATE), TRUNC(SYSDATE) + 15, 'UNPAID'
      );

    SELECT bill_id
    INTO v_bill_id
    FROM bill
    WHERE household_id = p_household_id
      AND billing_period = p_billing_period;

    INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
    VALUES (
      NULL,
      'BILL',
      'JOB',
      TO_CHAR(v_bill_id),
      'Generated bill for household_id=' || p_household_id ||
      ', period=' || p_billing_period || ', total_kwh=' || v_total_kwh ||
      ', amount_due=' || v_amount_due
    );
  END generate_household_bill;

  PROCEDURE generate_monthly_bills(
    p_billing_period IN VARCHAR2 DEFAULT TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'YYYY-MM')
  ) IS
  BEGIN
    FOR h IN (
      SELECT household_id
      FROM household
      WHERE status = 'ACTIVE'
    ) LOOP
      generate_household_bill(h.household_id, p_billing_period);
    END LOOP;
  END generate_monthly_bills;

  PROCEDURE mark_bill_paid(
    p_bill_id IN bill.bill_id%TYPE
  ) IS
  BEGIN
    UPDATE bill
    SET payment_status = 'PAID'
    WHERE bill_id = p_bill_id
      AND payment_status <> 'PAID';

    IF SQL%ROWCOUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20001, 'Bill not found or already marked PAID: ' || p_bill_id);
    END IF;
  END mark_bill_paid;

END voltwatch_billing_pkg;
/

-- ============================================================================
-- 3. AUTOMATION & AUDIT TRIGGERS
-- ============================================================================

-- Automatically evaluate new readings for anomalies and log the insert
CREATE OR REPLACE TRIGGER trg_daily_reading_ai
AFTER INSERT ON daily_reading
FOR EACH ROW
BEGIN
  INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
  VALUES (
    NULL,
    'DAILY_READING',
    'INSERT',
    TO_CHAR(:NEW.reading_id),
    'New reading for meter_id=' || :NEW.meter_id ||
    ' on ' || TO_CHAR(:NEW.reading_date, 'YYYY-MM-DD') ||
    ' (' || :NEW.total_kwh || ' kWh)'
  );

  voltwatch_anomaly_pkg.evaluate_reading(:NEW.reading_id);
END;
/

-- Audit bill creation and status transitions
CREATE OR REPLACE TRIGGER trg_bill_audit_aiu
AFTER INSERT OR UPDATE OF payment_status, amount_due ON bill
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
    VALUES (
      NULL,
      'BILL',
      'INSERT',
      TO_CHAR(:NEW.bill_id),
      'Created bill period=' || :NEW.billing_period ||
      ', amount_due=' || :NEW.amount_due || ', status=' || :NEW.payment_status
    );
  ELSIF UPDATING THEN
    INSERT INTO audit_log (user_id, table_name, operation_type, record_pk, details)
    VALUES (
      NULL,
      'BILL',
      'UPDATE',
      TO_CHAR(:NEW.bill_id),
      'Bill updated: status ' || :OLD.payment_status || ' -> ' || :NEW.payment_status ||
      ', amount ' || :OLD.amount_due || ' -> ' || :NEW.amount_due
    );
  END IF;
END;
/

-- ============================================================================
-- 4. DBMS_SCHEDULER JOBS
-- ============================================================================
BEGIN
  -- Clean up existing jobs if re-running script
  FOR j IN (
    SELECT job_name
    FROM user_scheduler_jobs
    WHERE job_name IN ('VW_DAILY_ANOMALY_SCAN_JOB', 'VW_MONTHLY_BILLING_JOB')
  ) LOOP
    DBMS_SCHEDULER.DROP_JOB(job_name => j.job_name, force => TRUE);
  END LOOP;

  -- Daily anomaly check at 01:00 AM
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'VW_DAILY_ANOMALY_SCAN_JOB',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN voltwatch_anomaly_pkg.evaluate_readings_by_date(TRUNC(SYSDATE) - 1); COMMIT; END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY;BYHOUR=1;BYMINUTE=0;BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Daily VoltWatch anomaly threshold scan'
  );

  -- Monthly billing generation on the 1st of each month at 02:00 AM
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'VW_MONTHLY_BILLING_JOB',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN voltwatch_billing_pkg.generate_monthly_bills(); COMMIT; END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=MONTHLY;BYMONTHDAY=1;BYHOUR=2;BYMINUTE=0;BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Monthly VoltWatch household billing run'
  );
END;
/

-- ============================================================================
-- 5. SMOKE TEST & OBJECT STATUS VERIFICATION
-- ============================================================================
BEGIN
  -- Evaluate existing readings (including 2006-12-16 and 2006-12-17)
  voltwatch_anomaly_pkg.evaluate_all_readings;

  -- Generate bill for December 2006 (from sample_readings.csv) and December 2026
  voltwatch_billing_pkg.generate_monthly_bills('2006-12');
  voltwatch_billing_pkg.generate_monthly_bills('2026-12');
  COMMIT;
END;
/

-- Confirm zero invalid objects
SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID';

-- Confirm scheduled jobs are enabled
SELECT job_name, state, enabled, repeat_interval
FROM user_scheduler_jobs
ORDER BY job_name;

-- Inspect generated alerts, bills, and audit log entries
SELECT alert_id, meter_id, reading_id, rule_id, measured_value, alert_status, notes
FROM alert
ORDER BY alert_id;

SELECT bill_id, household_id, tariff_band_id, billing_period, total_kwh, amount_due, payment_status
FROM bill
ORDER BY billing_period, household_id;

SELECT audit_id, table_name, operation_type, record_pk, details
FROM audit_log
ORDER BY audit_id DESC;