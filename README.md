# VoltWatch: Household Electricity Billing and Abnormal-Consumption Alert System

* **Student:** GAKIRE Ken Kenzey (`20252SEN057`)
* **Course:** INSY 8311 Database Development with PL/SQL (Semester I, 2026–2027)
* **Instructor:** Eric Maniraguha
* **Database & Schema:** `KEN_ADMIN` on pluggable database `B_20252SEN057_KEN_VW_DB` (`VW_DATA` data tablespace, `VW_IDX` index tablespace)
* **Repository:** https://github.com/kenkenzey-goat/ken_20252SEN057_voltWatch

---

## 1. Problem Statement

Electricity utilities bill households from meter readings, but billing errors, faulty meters, meter tampering, and sudden unusual usage often go unnoticed for weeks. Customers experience bill shock while utilities lose revenue to non-technical losses. Readings are frequently maintained in spreadsheets or flat files without validation rules to reject bad data or an audit trail recording who changed what.

---

## 2. Objectives

* **Main Objective:** Build an Oracle database with PL/SQL that stores smart-meter readings, generates bills, detects abnormal consumption, and records changes in an audit log.

### Specific Objectives

1. Design a 3NF relational schema covering households, meters, daily readings, tariff bands, anomaly rules, bills, alerts, inspections, application users, and audit logs.
2. Load and validate household power data using the UCI Individual Household Electric Power Consumption dataset and sample readings.
3. Implement PL/SQL packages, triggers, and `DBMS_SCHEDULER` jobs for anomaly evaluation, billing calculation, and audit logging.
4. Enforce business rules and data integrity through constraints, triggers, and reporting views (`VW_HOUSEHOLD_BILLS`, `VW_ACTIVE_ALERTS`).
5. Provide an Oracle APEX interface where inspectors review and close alerts using PL/SQL logic.

---

## 3. Data Source

* **Dataset:** Individual Household Electric Power Consumption, UCI Machine Learning Repository (Hebrail & Berard, 2006).
* **Coverage & Volume:** One household near Paris, France, with 2,075,259 one-minute observations from December 2006 to November 2010 covering whole-house active power, voltage, current intensity, and three sub-meters (kitchen, laundry, and water heater/air conditioner), with roughly 1.25% missing values.
* **License & Identifiers:** CC BY 4.0; no personal data; DOI: https://doi.org/10.24432/C58K54 (UCI site: https://archive.ics.uci.edu).
* **Aggregation & Notes:** Minute readings aggregate to daily totals/averages per meter and metering point. The 3NF schema supports multiple households and meters; dataset details and sample notes are tracked in `data/`.

---

## 4. Architecture, PL/SQL Automation & Innovation

* **3NF Tables (10):** `HOUSEHOLD`, `APP_USER`, `TARIFF_BAND`, `ANOMALY_RULE`, `METER`, `DAILY_READING`, `BILL`, `ALERT`, `INSPECTION`, `AUDIT_LOG`.
* **PL/SQL Packages:** `VOLTWATCH_ANOMALY_PKG` and `VOLTWATCH_BILLING_PKG`.
* **Triggers:** `TRG_DAILY_READING_AI` and `TRG_BILL_AUDIT_AIU`.
* **Scheduled Jobs (`DBMS_SCHEDULER`):** `VW_DAILY_ANOMALY_SCAN_JOB` (daily at `01:00`) and `VW_MONTHLY_BILLING_JOB` (monthly on day `1` at `02:00`).
* **Reporting Views:** `VW_HOUSEHOLD_BILLS` and `VW_ACTIVE_ALERTS`.
* **UI & Automation Innovation:** Oracle APEX interface connected to the Oracle database so inspectors can review alerts and bills while business rules and scheduled scans remain centralized in PL/SQL and `DBMS_SCHEDULER`.

---

## 5. Repository Structure & Execution Order

Run the SQL scripts sequentially as **`KEN_ADMIN`** connected to **`B_20252SEN057_KEN_VW_DB`**:

1. `database/01_create_3nf_schema.sql` — Creates the 10 3NF tables, constraints, and indexes in `VW_DATA` and `VW_IDX`.
2. `database/02_seed_and_load_data.sql` — Populates reference and sample data (`HOUSEHOLD`, `APP_USER`, `TARIFF_BAND`, `ANOMALY_RULE`, `METER`, `DAILY_READING`, `BILL`, `ALERT`, `INSPECTION`, `AUDIT_LOG`).
3. `database/03_plsql_automation_layer.sql` — Compiles `VOLTWATCH_ANOMALY_PKG`, `VOLTWATCH_BILLING_PKG`, triggers, scheduler jobs, and runs initial automation tests.
4. `database/04_views_and_tests.sql` — Creates `VW_HOUSEHOLD_BILLS` and `VW_ACTIVE_ALERTS` and runs end-to-end verification queries.

Additional repository folders:

* `database/` — Sequential SQL scripts (`01` through `04`)
* `screenshots/` — Verification screenshots (`01` through `04`)
* `data/` — Dataset notes and sample data (`sample_readings.csv`)
* `docs/research/` — Research log (`docs/research/research_log.md`)
* `docs/proposal/` — Project proposal documentation
* `docs/presentation/` — Presentation slides
* `innovation/` — APEX and automation deliverables

---

## 6. Verification Screenshots

* **01 — 3NF Schema Creation:** ![3NF Schema Creation](screenshots/01_create_3nf_schema.png)
* **02 — Seed & Daily Readings:** ![Seed and Load Data](screenshots/02_seed_and_load_data.png)
* **03 — PL/SQL Packages, Triggers & Jobs:** ![PL/SQL Automation Layer](screenshots/03_plsql_automation_layer.png)
* **04 — Views & End-to-End Tests:** ![Views and Tests](screenshots/04_views_and_tests.png)

---

## 7. Phase 0 & Phase I – Business Process Modeling

* **Research Log:** `docs/research/research_log.md`
* **Business Process Description:** Models the Automated Household Electricity Billing and Abnormal-Consumption Investigation process for VoltWatch—covering daily smart-meter reading ingestion and validation, baseline and tariff retrieval, abnormal-consumption alert generation and bill holds, field inspector review via Oracle APEX, billing/dispute handling, payment recording, and archival/cleanup, along with `[CREATE]`, `[RETRIEVE]`, `[UPDATE]`, and `[ARCHIVE/DELETE]` data interactions.
* **Modeling Tool Used:** diagrams.net (draw.io)
* **Published Diagram Link:** https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=ProjectLayout.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1J3JqG-bqglG-a5ejy8hJ3Kl0ix_659ov%26export%3Ddownload
* **Supporting Explanation Document:** Business Process Explanation PDF (Diagram export: Business Process Diagram PDF)
