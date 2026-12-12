-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/procedures/01_prc_record_daily_reading.sql
-- Purpose      : Validate and insert a daily meter reading (IN, OUT, IN OUT)
-- ============================================================================

CREATE OR REPLACE PROCEDURE prc_record_daily_reading (
    p_meter_id       IN     daily_reading.meter_id%TYPE,
    p_reading_date   IN     daily_reading.reading_date%TYPE,
    p_total_kwh      IN     daily_reading.total_kwh%TYPE,
    p_sub_1          IN     daily_reading.sub_metering_1%TYPE DEFAULT 0,
    p_sub_2          IN     daily_reading.sub_metering_2%TYPE DEFAULT 0,
    p_sub_3          IN     daily_reading.sub_metering_3%TYPE DEFAULT 0,
    p_avg_voltage    IN     daily_reading.avg_voltage%TYPE DEFAULT 235,
    p_avg_intensity  IN     daily_reading.avg_intensity%TYPE DEFAULT 4,
    p_sample_count   IN     daily_reading.sample_count%TYPE DEFAULT 1440,
    o_reading_id     OUT    daily_reading.reading_id%TYPE,
    io_batch_counter IN OUT PLS_INTEGER
)
IS
    v_validation_msg VARCHAR2(200);
    e_invalid_input  EXCEPTION;
BEGIN
    v_validation_msg := fn_validate_reading(
        p_meter_id     => p_meter_id,
        p_reading_date => p_reading_date,
        p_total_kwh    => p_total_kwh,
        p_avg_voltage  => p_avg_voltage
    );

    IF v_validation_msg <> 'VALID' THEN
        RAISE e_invalid_input;
    END IF;

    INSERT INTO daily_reading (
        meter_id, reading_date, total_kwh,
        sub_metering_1, sub_metering_2, sub_metering_3,
        avg_voltage, avg_intensity, sample_count
    ) VALUES (
        p_meter_id, TRUNC(p_reading_date), p_total_kwh,
        p_sub_1, p_sub_2, p_sub_3,
        p_avg_voltage, p_avg_intensity, p_sample_count
    )
    RETURNING reading_id INTO o_reading_id;

    io_batch_counter := NVL(io_batch_counter, 0) + 1;

EXCEPTION
    WHEN e_invalid_input THEN
        RAISE_APPLICATION_ERROR(-20010, v_validation_msg);
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20011, 'Duplicate reading rejected for meter_id=' || p_meter_id);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error in prc_record_daily_reading: ' || SQLERRM);
END prc_record_daily_reading;
/