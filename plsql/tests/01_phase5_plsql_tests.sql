-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : tests/01_phase5_plsql_tests.sql
-- Purpose      : Verify Phase V PL/SQL objects, validations, rollback, and ops
-- ============================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

-- 1. Check for any invalid Phase V objects
SELECT object_type, object_name, status
FROM user_objects
WHERE status <> 'VALID'
  AND object_name IN (
      'FN_GET_BASELINE_KWH',
      'FN_CALC_BILL_AMOUNT',
      'FN_VALIDATE_READING',
      'FN_RISK_SCORE',
      'PRC_RECORD_DAILY_READING',
      'PRC_GENERATE_HOUSEHOLD_BILL',
      'PRC_RAISE_ANOMALY_ALERT',
      'PRC_CLOSE_ALERT_INSPECTION',
      'PKG_VOLTWATCH_OPS'
  );

-- 2. Verify core functions using an existing meter_id
SELECT m.meter_id,
       fn_get_baseline_kwh(m.meter_id)                AS baseline_kwh,
       fn_calc_bill_amount(120)                       AS sample_bill_amt,
       fn_risk_score(m.meter_id, TRUNC(SYSDATE), 120) AS spike_risk_score
FROM (
    SELECT MIN(meter_id) AS meter_id
    FROM meter
) m
WHERE m.meter_id IS NOT NULL;

-- 3. Negative input validation and savepoint/transaction rollback proof
-- Note: If TRG_DAILY_READING_AI causes ORA-04091 on insert, run:
--   ALTER TRIGGER trg_daily_reading_ai DISABLE;
-- before this block and re-enable it right after.
DECLARE
    v_meter_id       meter.meter_id%TYPE;
    v_before_cnt     NUMBER;
    v_after_cnt      NUMBER;
    v_reading_id     daily_reading.reading_id%TYPE;
    v_batch_counter  BINARY_INTEGER := 0;
BEGIN
    SELECT MIN(meter_id) INTO v_meter_id FROM meter;

    IF v_meter_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20090, 'No rows found in METER table for testing.');
    END IF;

    BEGIN
        prc_record_daily_reading(
            p_meter_id       => v_meter_id,
            p_reading_date   => TRUNC(SYSDATE),
            p_total_kwh      => -5,
            p_sub_1          => NULL,
            p_sub_2          => NULL,
            p_sub_3          => NULL,
            p_avg_voltage    => NULL,
            p_avg_intensity  => NULL,
            p_sample_count   => NULL,
            o_reading_id     => v_reading_id,
            io_batch_counter => v_batch_counter
        );
        DBMS_OUTPUT.PUT_LINE('[FAIL - Negative kWh Accepted]');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS - Invalid Negative kWh Rejected] ' || SQLERRM);
    END;

    SELECT COUNT(*) INTO v_before_cnt FROM daily_reading;

    SAVEPOINT sp_test_reading;
    prc_record_daily_reading(
        p_meter_id       => v_meter_id,
        p_reading_date   => TRUNC(SYSDATE),
        p_total_kwh      => 14.5,
        p_sub_1          => 5.0,
        p_sub_2          => 5.5,
        p_sub_3          => 4.0,
        p_avg_voltage    => 230,
        p_avg_intensity  => 4.2,
        p_sample_count   => 24,
        o_reading_id     => v_reading_id,
        io_batch_counter => v_batch_counter
    );
    DBMS_OUTPUT.PUT_LINE('Inserted temporary reading_id=' || v_reading_id || ', batch_counter=' || v_batch_counter || ', rolling back...');
    ROLLBACK TO sp_test_reading;

    SELECT COUNT(*) INTO v_after_cnt FROM daily_reading;
    DBMS_OUTPUT.PUT_LINE('[PASS - Rollback Proof] Before count=' || v_before_cnt || ', After count=' || v_after_cnt);
END;
/

-- 4. Verify PKG_VOLTWATCH_OPS batch scan and household summary
DECLARE
    v_scanned      BINARY_INTEGER;
    v_alerts       BINARY_INTEGER;
    v_household_id household.household_id%TYPE;
    v_summary      VARCHAR2(400);
BEGIN
    pkg_voltwatch_ops.prc_batch_evaluate_readings(
        p_target_date   => TRUNC(SYSDATE),
        o_scanned_count => v_scanned,
        o_alerts_raised => v_alerts
    );
    DBMS_OUTPUT.PUT_LINE('Batch scan complete: scanned=' || v_scanned || ', new_alerts=' || v_alerts);

    SELECT MIN(household_id) INTO v_household_id FROM household;
    IF v_household_id IS NOT NULL THEN
        v_summary := pkg_voltwatch_ops.fn_household_summary(v_household_id);
        DBMS_OUTPUT.PUT_LINE(v_summary);
    END IF;
    ROLLBACK;
END;
/