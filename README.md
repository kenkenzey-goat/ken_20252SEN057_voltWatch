# VoltWatch: Household Electricity Billing and Abnormal-Consumption Alert System

- **Student:** GAKIRE Ken Kenzey (`20252SEN057`)
- **Course:** INSY 8311 Database Development with PL/SQL (Semester I, 2026–2027)
- **Instructor:** Eric Maniraguha
- **Database & Schema:** `KEN_ADMIN` on pluggable database `B_20252SEN057_KEN_VW_DB` (`VW_DATA` data tablespace, `VW_IDX` index tablespace)
- **Repository:** https://github.com/kenkenzey-goat/ken_20252SEN057_voltWatch

---

## 1. Problem Statement

Electricity utilities bill households from meter readings, but billing errors, faulty meters, meter tampering, and sudden unusual usage often go unnoticed for weeks. Customers experience bill shock while utilities lose revenue to non-technical losses. Readings are frequently maintained in spreadsheets or flat files without validation rules to reject bad data or an audit trail recording who changed what.

---

## 2. Objectives

- **Main Objective:** Build an Oracle database with PL/SQL that stores smart-meter readings, generates bills, detects abnormal consumption, and records changes in an audit log.

### Specific Objectives

1. Design a 3NF relational schema covering households, meters, daily readings, tariff bands, anomaly rules, bills, alerts, inspections, application users, and audit logs.
2. Load and validate household power data using the UCI Individual Household Electric Power Consumption dataset and sample readings.
3. Implement PL/SQL packages, triggers, and `DBMS_SCHEDULER` jobs for anomaly evaluation, billing calculation, and audit logging.
4. Enforce business rules and data integrity through constraints, triggers, and reporting views (`VW_HOUSEHOLD_BILLS`, `VW_ACTIVE_ALERTS`).
5. Provide an Oracle APEX interface where inspectors review and close alerts using PL/SQL logic.

---

## 3. Data Source

- **Dataset:** Individual Household Electric Power Consumption, UCI Machine Learning Repository (Hebrail & Berard, 2006).
- **Coverage & Volume:** One household near Paris, France, with 2,075,259 one-minute observations from December 2006 to November 2010 covering whole-house active power, voltage, current intensity, and three sub-meters (kitchen, laundry, and water heater/air conditioner), with roughly 1.25% missing values.
- **License & Identifiers:** CC BY 4.0; no personal data; DOI: https://doi.org/10.24432/C58K54 (UCI site: https://archive.ics.uci.edu).
- **Aggregation & Notes:** Minute readings aggregate to daily totals/averages per meter and metering point. The 3NF schema supports multiple households and meters; dataset details and sample notes are tracked in `data/`.

---

## 4. Architecture, PL/SQL Automation & Innovation

- **3NF Tables (10):** `HOUSEHOLD`, `APP_USER`, `TARIFF_BAND`, `ANOMALY_RULE`, `METER`, `DAILY_READING`, `BILL`, `ALERT`, `INSPECTION`, `AUDIT_LOG`.
- **PL/SQL Packages:** `VOLTWATCH_ANOMALY_PKG`, `VOLTWATCH_BILLING_PKG`, and `PKG_VOLTWATCH_OPS` (specification & body).
- **Standalone Functions & Procedures:**
  - Functions: `FN_GET_BASELINE_KWH`, `FN_CALC_BILL_AMOUNT`, `FN_VALIDATE_READING`, `FN_RISK_SCORE`.
  - Procedures: `PRC_RECORD_DAILY_READING`, `PRC_GENERATE_HOUSEHOLD_BILL`, `PRC_RAISE_ANOMALY_ALERT`, `PRC_CLOSE_ALERT_INSPECTION`.
- **Triggers:** `TRG_DAILY_READING_AI` and `TRG_BILL_AUDIT_AIU`.
- **Scheduled Jobs (`DBMS_SCHEDULER`):** `VW_DAILY_ANOMALY_SCAN_JOB` (daily at `01:00`) and `VW_MONTHLY_BILLING_JOB` (monthly on day `1` at `02:00`).
- **Reporting Views:** `VW_HOUSEHOLD_BILLS` and `VW_ACTIVE_ALERTS`.
- **UI & Automation Innovation:** Oracle APEX interface connected to the Oracle database so inspectors can review alerts and bills while business rules and scheduled scans remain centralized in PL/SQL and `DBMS_SCHEDULER`.

---

## 5. Repository Structure & Execution Order

Run the SQL scripts sequentially as **`KEN_ADMIN`** connected to **`B_20252SEN057_KEN_VW_DB`**:

1. `database/01_create_3nf_schema.sql` — Creates the 10 3NF tables, constraints, and indexes in `VW_DATA` and `VW_IDX`.
2. `database/02_seed_and_load_data.sql` — Populates reference and sample data (`HOUSEHOLD`, `APP_USER`, `TARIFF_BAND`, `ANOMALY_RULE`, `METER`, `DAILY_READING`, `BILL`, `ALERT`, `INSPECTION`, `AUDIT_LOG`).
3. `database/03_plsql_automation_layer.sql` — Compiles PL/SQL functions, procedures, packages (`VOLTWATCH_ANOMALY_PKG`, `VOLTWATCH_BILLING_PKG`, `PKG_VOLTWATCH_OPS`), triggers, scheduler jobs, and runs initial automation tests.
4. `database/04_views_and_tests.sql` — Creates `VW_HOUSEHOLD_BILLS` and `VW_ACTIVE_ALERTS` and runs end-to-end verification queries.
5. `tests/01_phase5_plsql_tests.sql` — Executes Phase V object validity checks, core function checks, negative input validation, savepoint rollback proof, and `PKG_VOLTWATCH_OPS` batch/summary checks.

Additional repository folders:

- `database/` — Sequential SQL scripts (`01` through `04`)
- `plsql/` — Modular PL/SQL units (`functions/`, `procedures/`, `packages/`, `analytics/`)
- `tests/` — Automated PL/SQL verification scripts (`01_phase5_plsql_tests.sql`)
- `screenshots/` — Verification screenshots
- `data/` — Dataset notes and sample data (`sample_readings.csv`)
- `docs/research/` — Research log (`docs/research/research_log.md`)
- `docs/proposal/` — Project proposal documentation
- `docs/presentation/` — Presentation slides
- `innovation/` — APEX and automation deliverables

---

## 6. Phase V Test Verification Summary (`tests/01_phase5_plsql_tests.sql`)

Executed in `KEN_ADMIN_VW` (`B_20252SEN057_KEN_VW_DB`) with zero errors:

- **Object Validity:** All 10 Phase V objects compiled `VALID` (`10 rows selected`), zero `USER_ERRORS` rows, and zero invalid objects in the Phase V check (`no rows selected`).
- **Core Functions (`METER_ID = 3`):** `BASELINE_KWH = 18.49`, `SAMPLE_BILL_AMT = 31.2`, and `SPIKE_RISK_SCORE = 100`.
- **Negative Input & Rollback Proof:** Rejected `-5` kWh (`[PASS - Invalid Negative kWh Rejected] ORA-20010: INVALID: total_kwh out of allowed range (0 - 500)`) and rolled back a temporary reading (`reading_id=45`, `batch_counter=1`) to a savepoint (`[PASS - Rollback Proof] Before count=5, After count=5`), with `TRG_DAILY_READING_AI` restored to `ENABLED`.
- **Package Operations (`PKG_VOLTWATCH_OPS`):** Verified `PRC_BATCH_EVALUATE_READINGS` (`scanned=0, new_alerts=0`) and `FN_HOUSEHOLD_SUMMARY` (`Kigali Sample Residence 01 | Open Alerts: 4 | Unpaid Balance: $0.00`).

---

## 7. Phase VI Verification Summary (Views, Triggers, Scheduler & Audit Log)

Executed in `KEN_ADMIN_VW` (`B_20252SEN057_KEN_VW_DB`):

- **Reporting Views:** `VW_HOUSEHOLD_BILLS` (`2` rows for `2026-12`: `HH-0001` at `$14.42` `PAID` and `HH-0002` at `$3.26` `UNPAID`) and `VW_ACTIVE_ALERTS` (`4` open alerts for `HH-0001` on `MTR-VW-1001` under `SPIKE_DAILY_KWH`, `HIGH` severity, `28.9` kWh) execute cleanly.
- **Triggers & Audit Log (`LOGGED_AT`):** Both `TRG_BILL_AUDIT_AIU` (`INSERT OR UPDATE` on `BILL`) and `TRG_DAILY_READING_AI` (`INSERT` on `DAILY_READING`) are `ENABLED`, recording changes with `TIMESTAMP(6)` values in `AUDIT_LOG.LOGGED_AT` and tested via live `BILL` update (`sp_bill_audit_test` savepoint rollback).
- **Scheduler Jobs (`DBMS_SCHEDULER`):** `VW_DAILY_ANOMALY_SCAN_JOB` (`FREQ=DAILY;BYHOUR=1;BYMINUTE=0;BYSECOND=0`) and `VW_MONTHLY_BILLING_JOB` (`FREQ=MONTHLY;BYMONTHDAY=1;BYHOUR=2;BYMINUTE=0;BYSECOND=0`) are `ENABLED = TRUE` and `STATE = SCHEDULED`. Manual execution of `VW_DAILY_ANOMALY_SCAN_JOB` completed with `STATUS = SUCCEEDED`, `ERROR# = 0`, `RUN_COUNT = 1`, and recorded `AUDIT_ID = 47` (`OPERATION_TYPE = JOB`, `TABLE_NAME = DAILY_READING`, `RECORD_PK = 2026-12-11`).

---

## 8. Verification Screenshots

- **01 — 3NF Schema Creation:** ![3NF Schema Creation](screenshots/01_create_3nf_schema.png)
- **02 — Seed & Daily Readings:** ![Seed and Load Data](screenshots/02_seed_and_load_data.png)
- **03 — PL/SQL Packages, Triggers & Jobs:** ![PL/SQL Automation Layer](screenshots/03_plsql_automation_layer.png)
- **04 — Views & End-to-End Tests:** ![Views and Tests](screenshots/04_views_and_tests.png)
- **Phase V — PDB & Trigger Status:** ![PDB and Trigger Status](screenshots/01_pdb_and_trigger_status.png)
- **Phase V — Valid PL/SQL Objects:** ![Phase V Valid Objects](screenshots/02_phase5_valid_objects.png)
- **Phase V — Test Execution Output:** ![Phase V Test Execution](screenshots/03_phase5_test_execution.png)
- **Phase VI — Views & Triggers:** ![Phase VI Views and Triggers](screenshots/01_phase6_views_and_triggers.png)
- **Phase VI — Scheduler & Audit Log:** ![Phase VI Scheduler and Audit](screenshots/02_phase6_scheduler_and_audit.png)
- **Phase VI — Bill Audit Trigger:** ![Phase VI Bill Audit Trigger](screenshots/03_phase6_bill_audit_trigger.png)

---

## 9. Phase 0 & Phase I – Business Process Modeling

- **Research Log:** `docs/research/research_log.md`
- **Business Process Description:** Models the Automated Household Electricity Billing and Abnormal-Consumption Investigation process for VoltWatch—covering daily smart-meter reading ingestion and validation, baseline and tariff retrieval, abnormal-consumption alert generation and bill holds, field inspector review via Oracle APEX, billing/dispute handling, payment recording, and archival/cleanup, along with `[CREATE]`, `[RETRIEVE]`, `[UPDATE]`, and `[ARCHIVE/DELETE]` data interactions.
- **Modeling Tool Used:** diagrams.net (draw.io)
- **Published Diagram Link:** https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=ProjectLayout.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1J3JqG-bqglG-a5ejy8hJ3Kl0ix_659ov%26export%3Ddownload
- **Supporting Explanation Document:** Business Process Explanation PDF (Diagram export: Business Process Diagram PDF)
