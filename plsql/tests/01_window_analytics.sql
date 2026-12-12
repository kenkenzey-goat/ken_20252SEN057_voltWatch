-- ============================================================================
-- Student Name : GAKIRE Ken Kenzey
-- Student ID   : 20252SEN057
-- Group        : <YOUR_GROUP>
-- Project Name : VoltWatch - Household Electricity Billing & Alert System
-- File         : plsql/analytics/01_window_analytics.sql
-- Purpose      : 4 window-function business analyses on household consumption
-- ============================================================================

-- Q1: Which households rank highest in total kWh consumption per billing month?
SELECT TO_CHAR(r.reading_date, 'YYYY-MM') AS billing_month,
       h.account_number,
       h.household_name,
       SUM(r.total_kwh) AS monthly_kwh,
       RANK() OVER (
           PARTITION BY TO_CHAR(r.reading_date, 'YYYY-MM')
           ORDER BY SUM(r.total_kwh) DESC
       ) AS consumption_rank
  FROM daily_reading r
  JOIN meter m     ON m.meter_id = r.meter_id
  JOIN household h ON h.household_id = m.household_id
 GROUP BY TO_CHAR(r.reading_date, 'YYYY-MM'), h.account_number, h.household_name
 ORDER BY billing_month, consumption_rank;

-- Q2: How much did each meter's daily kWh jump or drop compared to the previous day?
SELECT m.meter_serial,
       r.reading_date,
       r.total_kwh,
       LAG(r.total_kwh) OVER (
           PARTITION BY r.meter_id
           ORDER BY r.reading_date
       ) AS prev_day_kwh,
       ROUND(r.total_kwh - LAG(r.total_kwh) OVER (
           PARTITION BY r.meter_id
           ORDER BY r.reading_date
       ), 3) AS day_over_day_delta
  FROM daily_reading r
  JOIN meter m ON m.meter_id = r.meter_id
 ORDER BY m.meter_serial, r.reading_date;

-- Q3: What is each household's cumulative running kWh total within each month?
SELECT h.account_number,
       r.reading_date,
       r.total_kwh,
       SUM(r.total_kwh) OVER (
           PARTITION BY h.household_id, TO_CHAR(r.reading_date, 'YYYY-MM')
           ORDER BY r.reading_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_monthly_kwh
  FROM daily_reading r
  JOIN meter m     ON m.meter_id = r.meter_id
  JOIN household h ON h.household_id = m.household_id
 ORDER BY h.account_number, r.reading_date;

-- Q4: How does each day's kWh compare to a 3-day rolling average for that meter?
SELECT m.meter_serial,
       r.reading_date,
       r.total_kwh,
       ROUND(AVG(r.total_kwh) OVER (
           PARTITION BY r.meter_id
           ORDER BY r.reading_date
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 3) AS rolling_3day_avg_kwh
  FROM daily_reading r
  JOIN meter m ON m.meter_id = r.meter_id
 ORDER BY m.meter_serial, r.reading_date;