**VoltWatch: Household Electricity Billing and Abnormal-Consumption Alert System**

**Student:** GAKIRE Ken Kenzey 

**ID:** 20252SEN057
**Course:** INSY 8311 Database Development with PL/SQL

**Instructor:** Eric Maniraguha
**Phase:** 0 (Research, Data Source and Project Proposal), Final Exam, Semester I 2026-2027
**Repository:** https://github.com/kenkenzey-goat/ken\_20252SEN057\_voltWatch





**Problem statement**

Electricity utilities bill households from meter readings, but billing errors, faulty meters, meter tampering and sudden unusual usage often go unnoticed for weeks. Customers get bill shock and the utility loses revenue (non-technical losses). Readings are usually kept in spreadsheets or flat files with no rules to reject bad data and no audit trail of who changed what.





**Objectives**

**Main objective:** Build an Oracle database with PL/SQL that stores smart-meter readings, produces bills, detects abnormal consumption and records every change in an audit log.

**Specific objectives**

1. Design a 3NF schema for households, meters, daily readings, tariffs, bills, alerts, inspections and users.
2. Load and validate real power data (about 1,400 days, four metering points).
3. Implement PL/SQL procedures, functions, cursors and a package for billing and anomaly detection.
4. Enforce business rules with triggers (no negative or duplicate readings, no edits to closed billing periods) and an audit log.
5. Provide an Oracle APEX interface where an inspector reviews and closes alerts, calling the PL/SQL procedures.





**Data source**

**Individual Household Electric Power Consumption**; UCI Machine Learning Repository (Hebrail \& Berard, 2006). One house near Paris, France; 2,075,259 one-minute readings from December 2006 to November 2010; whole-house active power, voltage and three sub-meters (kitchen, laundry, and water heater with air conditioner). About 1.25% of rows have missing values. Licence: CC BY 4.0. No personal data. DOI: https://doi.org/10.24432/C58K54 (UCI site: https://archive.ics.uci.edu). Minute readings will be calculated by finding the total by day for each metering point (whole house plus three sub-meters), giving about 5,700 rows. The schema supports many households; this dataset covers one. Confirm the file columns and row counts after download and record them in `data/README.md`.





**Innovation**

**Option:** User interface, with a smart-automation extra.
**Tool:** Oracle APEX app connected to the Oracle database. Inspectors view alerts and bills and close alerts through the PL/SQL procedure `pkg\_voltwatch.close\_alert`. A DBMS\_SCHEDULER job runs the anomaly check every night. Business rules stay in PL/SQL.





**Planned tables**

HOUSEHOLD, METER, DAILY\_READING, TARIFF\_BAND, BILL, ANOMALY\_RULE, ALERT, INSPECTION, APP\_USER, AUDIT\_LOG.





**Planned PL/SQL features**

* **Procedures:** `load\_daily\_readings`, `generate\_monthly\_bill`, `raise\_alert`, `close\_alert`
* **Functions:** `calc\_bill\_amount`, `get\_baseline\_kwh`, `risk\_score`
* **Cursors:** loop over meters per billing run; loop over yesterday's readings in the nightly check
* **Package:** `pkg\_voltwatch` groups billing and alert logic
* **Triggers:** reject negative or duplicate readings; block changes to readings in a closed billing period; audit INSERT/UPDATE/DELETE on BILL and ALERT
* **Exceptions:** custom errors for invalid readings and closed periods
* **Scheduler:** nightly anomaly job (DBMS\_SCHEDULER)





**Repository layout**

`docs/research/` research log | `docs/proposal/` proposal | `docs/presentation/` slides | `data/` dataset notes and sample | `innovation/` (later phases)





**References**

docs/research/research\_log.md

