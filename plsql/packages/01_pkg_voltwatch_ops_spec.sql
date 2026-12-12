-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/packages/01_pkg_voltwatch_ops_spec.sql
-- Purpose      : Package specification grouping VoltWatch billing & alert ops
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_voltwatch_ops AS
    c_due_days      CONSTANT PLS_INTEGER := 15;
    c_spike_rule    CONSTANT anomaly_rule.rule_code%TYPE := 'SPIKE_DAILY_KWH';

    PROCEDURE prc_batch_evaluate_readings (
        p_target_date   IN  DATE DEFAULT NULL,
        o_scanned_count OUT PLS_INTEGER,
        o_alerts_raised OUT PLS_INTEGER
    );

    PROCEDURE prc_run_monthly_billing_cycle (
        p_billing_period IN  bill.billing_period%TYPE,
        o_bills_created  OUT PLS_INTEGER
    );

    FUNCTION fn_household_summary (
        p_household_id IN household.household_id%TYPE
    ) RETURN VARCHAR2;
END pkg_voltwatch_ops;
/