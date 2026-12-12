-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/packages/02_pkg_voltwatch_ops_body.sql
-- Purpose      : Package body with private helper, explicit cursor, BULK COLLECT
-- ============================================================================

CREATE OR REPLACE PACKAGE BODY pkg_voltwatch_ops AS

    -- Private helper hidden from external callers
    FUNCTION fn_is_spike_reading (
        p_meter_id     IN daily_reading.meter_id%TYPE,
        p_reading_date IN daily_reading.reading_date%TYPE,
        p_total_kwh    IN daily_reading.total_kwh%TYPE
    ) RETURN BOOLEAN
    IS
        v_threshold anomaly_rule.threshold_value%TYPE;
        v_baseline  NUMBER(10, 3);
    BEGIN
        SELECT threshold_value
          INTO v_threshold
          FROM anomaly_rule
         WHERE rule_code = c_spike_rule
           AND is_active = 'Y';

        v_baseline := fn_get_baseline_kwh(p_meter_id, p_reading_date);

        RETURN (p_total_kwh > v_threshold)
            OR (v_baseline > 0 AND p_total_kwh > (v_baseline * 1.8));
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (p_total_kwh > 25);
    END fn_is_spike_reading;

    PROCEDURE prc_batch_evaluate_readings (
        p_target_date   IN  DATE DEFAULT NULL,
        o_scanned_count OUT PLS_INTEGER,
        o_alerts_raised OUT PLS_INTEGER
    )
    IS
        CURSOR cur_readings IS
            SELECT reading_id, meter_id, reading_date, total_kwh
              FROM daily_reading
             WHERE p_target_date IS NULL
                OR TRUNC(reading_date) = TRUNC(p_target_date)
             ORDER BY reading_date, reading_id;

        TYPE t_reading_tab IS TABLE OF cur_readings%ROWTYPE;
        l_readings t_reading_tab;
        v_alert_id alert.alert_id%TYPE;
        v_exists   PLS_INTEGER;
    BEGIN
        SAVEPOINT sp_batch_scan;
        o_scanned_count := 0;
        o_alerts_raised := 0;

        OPEN cur_readings;
        FETCH cur_readings BULK COLLECT INTO l_readings;
        CLOSE cur_readings;

        o_scanned_count := l_readings.COUNT;

        FOR i IN 1 .. l_readings.COUNT LOOP
            IF fn_is_spike_reading(l_readings(i).meter_id, l_readings(i).reading_date, l_readings(i).total_kwh) THEN
                SELECT COUNT(*)
                  INTO v_exists
                  FROM alert
                 WHERE reading_id = l_readings(i).reading_id
                   AND alert_status = 'OPEN';

                IF v_exists = 0 THEN
                    prc_raise_anomaly_alert(
                        p_reading_id => l_readings(i).reading_id,
                        p_rule_code  => c_spike_rule,
                        o_alert_id   => v_alert_id
                    );
                    o_alerts_raised := o_alerts_raised + 1;
                END IF;
            END IF;
        END LOOP;

        INSERT INTO audit_log (table_name, operation_type, record_pk, details, logged_at)
        VALUES ('DAILY_READING', 'INSERT', 'PKG_SCAN',
                'Scanned ' || o_scanned_count || ' rows, raised ' || o_alerts_raised || ' alerts', SYSTIMESTAMP);

    EXCEPTION
        WHEN OTHERS THEN
            IF cur_readings%ISOPEN THEN
                CLOSE cur_readings;
            END IF;
            ROLLBACK TO sp_batch_scan;
            RAISE_APPLICATION_ERROR(-20050, 'Batch anomaly scan rolled back: ' || SQLERRM);
    END prc_batch_evaluate_readings;

    PROCEDURE prc_run_monthly_billing_cycle (
        p_billing_period IN  bill.billing_period%TYPE,
        o_bills_created  OUT PLS_INTEGER
    )
    IS
        CURSOR cur_households IS
            SELECT DISTINCT m.household_id
              FROM meter m
              JOIN daily_reading r ON r.meter_id = m.meter_id
             WHERE TO_CHAR(r.reading_date, 'YYYY-MM') = p_billing_period;

        TYPE t_hh_tab IS TABLE OF household.household_id%TYPE;
        l_households t_hh_tab;
        v_bill_id    bill.bill_id%TYPE;
        v_amount     bill.amount_due%TYPE;
    BEGIN
        SAVEPOINT sp_billing_cycle;
        o_bills_created := 0;

        OPEN cur_households;
        FETCH cur_households BULK COLLECT INTO l_households;
        CLOSE cur_households;

        FOR i IN 1 .. l_households.COUNT LOOP
            prc_generate_household_bill(
                p_household_id   => l_households(i),
                p_billing_period => p_billing_period,
                o_bill_id        => v_bill_id,
                o_amount_due     => v_amount
            );
            o_bills_created := o_bills_created + 1;
        END LOOP;

    EXCEPTION
        WHEN OTHERS THEN
            IF cur_households%ISOPEN THEN
                CLOSE cur_households;
            END IF;
            ROLLBACK TO sp_billing_cycle;
            RAISE_APPLICATION_ERROR(-20051, 'Monthly billing cycle rolled back: ' || SQLERRM);
    END prc_run_monthly_billing_cycle;

    FUNCTION fn_household_summary (
        p_household_id IN household.household_id%TYPE
    ) RETURN VARCHAR2
    IS
        v_name        household.household_name%TYPE;
        v_open_alerts PLS_INTEGER;
        v_unpaid_amt  NUMBER(10, 2);
    BEGIN
        SELECT household_name
          INTO v_name
          FROM household
         WHERE household_id = p_household_id;

        SELECT COUNT(*)
          INTO v_open_alerts
          FROM alert a
          JOIN meter m ON m.meter_id = a.meter_id
         WHERE m.household_id = p_household_id
           AND a.alert_status = 'OPEN';

        SELECT NVL(SUM(amount_due), 0)
          INTO v_unpaid_amt
          FROM bill
         WHERE household_id = p_household_id
           AND payment_status = 'UNPAID';

        RETURN v_name || ' | Open Alerts: ' || v_open_alerts || ' | Unpaid Balance: $' || TO_CHAR(v_unpaid_amt, 'FM999990.00');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'Household ID ' || p_household_id || ' not found';
    END fn_household_summary;

END pkg_voltwatch_ops;
/