\# VoltWatch Logical Data Dictionary (Phase II — Logical Model)

\*Oracle physical data types, sizes, and constraints are added in Phase IV; this file lists logical meaning and required or unique status.\*

\#\# Entities and Columns  
1\. \*\*HOUSEHOLD\*\* — Residential customer account billed by VoltWatch.  
   \- \`household\_id\`: Unique household identifier (Required, Unique)  
   \- \`account\_code\`: Customer account identifier (Required, Unique)  
   \- \`service\_address\`: Service location description (Required, Not Unique)  
   \- \`status\`: Account status such as active or closed (Required, Not Unique)  
2\. \*\*METER\*\* — Meter or metering point associated with a household.  
   \- \`meter\_id\`: Unique meter identifier (Required, Unique)  
   \- \`household\_id\`: Owning household reference (Required, Not Unique)  
   \- \`meter\_serial\`: Meter serial or metering-point label (Required, Unique)  
   \- \`installed\_date\`: Date meter went into service (Required, Not Unique)  
3\. \*\*DAILY\_READING\*\* — Daily electricity consumption record for a meter.  
   \- \`reading\_id\`: Unique reading identifier (Required, Unique)  
   \- \`meter\_id\`: Source meter reference (Required, Not Unique)  
   \- \`reading\_date\`: Date of the reading (Required, Not Unique)  
   \- \`kwh\_consumed\`: Measured electricity consumption (Required, Not Unique)  
4\. \*\*TARIFF\_BAND\*\* — Rate tier used to calculate household electricity bills.  
   \- \`tariff\_band\_id\`: Unique tariff band identifier (Required, Unique)  
   \- \`band\_name\`: Rate tier name (Required, Unique)  
   \- \`min\_kwh\`: Lower usage limit for the tier (Required, Not Unique)  
   \- \`max\_kwh\`: Upper usage limit for the tier (Optional, Not Unique)  
   \- \`rate\_per\_kwh\`: Charge rate per consumption unit (Required, Not Unique)  
5\. \*\*BILL\*\* — Periodic billing statement for a household.  
   \- \`bill\_id\`: Unique bill identifier (Required, Unique)  
   \- \`household\_id\`: Billed household reference (Required, Not Unique)  
   \- \`period\_start\`: Billing period start date (Required, Not Unique)  
   \- \`period\_end\`: Billing period end date (Required, Not Unique)  
   \- \`total\_amount\`: Total billed amount (Required, Not Unique)  
   \- \`status\`: Billing status such as open, held, or paid (Required, Not Unique)  
6\. \*\*ANOMALY\_RULE\*\* — Rule defining abnormal consumption thresholds.  
   \- \`rule\_id\`: Unique rule identifier (Required, Unique)  
   \- \`rule\_name\`: Rule title (Required, Unique)  
   \- \`threshold\_pct\`: Percentage increase threshold above baseline (Required, Not Unique)  
   \- \`active\_flag\`: Active rule indicator (Required, Not Unique)  
7\. \*\*ALERT\*\* — Abnormal-consumption alert generated for a meter.  
   \- \`alert\_id\`: Unique alert identifier (Required, Unique)  
   \- \`meter\_id\`: Flagged meter reference (Required, Not Unique)  
   \- \`rule\_id\`: Triggered rule reference (Required, Not Unique)  
   \- \`alert\_date\`: Date alert was created (Required, Not Unique)  
   \- \`status\`: Alert state such as open or resolved (Required, Not Unique)  
8\. \*\*INSPECTION\*\* — Inspection record created when an alert is reviewed.  
   \- \`inspection\_id\`: Unique inspection identifier (Required, Unique)  
   \- \`alert\_id\`: Inspected alert reference (Required, Not Unique)  
   \- \`inspector\_user\_id\`: User conducting the inspection (Required, Not Unique)  
   \- \`inspected\_date\`: Date of inspection (Required, Not Unique)  
   \- \`findings\`: Inspection notes and outcome (Required, Not Unique)  
9\. \*\*APP\_USER\*\* — System user account (inspector, billing officer, or admin).  
   \- \`user\_id\`: Unique user identifier (Required, Unique)  
   \- \`username\`: Login username (Required, Unique)  
   \- \`role\_name\`: Role name (Required, Not Unique)  
10\. \*\*AUDIT\_LOG\*\* — Record of actions and rule enforcement outcomes.  
    \- \`audit\_id\`: Unique audit entry identifier (Required, Unique)  
    \- \`actor\_name\`: User or system actor (Required, Not Unique)  
    \- \`action\_type\`: Action performed (Required, Not Unique)  
    \- \`target\_table\`: Affected table name (Required, Not Unique)  
    \- \`event\_timestamp\`: Date and time of action (Required, Not Unique)  
    \- \`outcome\`: Result such as allowed or denied (Required, Not Unique)  
