\# VoltWatch Normalization (UNF → 1NF → 2NF → 3NF)

\#\# Step-by-Step Normalization Using Real Rows

\#\#\# UNF (Unnormalized Form)  
Each raw reading row combines date, time, whole-house metrics, and multiple sub-meter readings in one row:  
1\. \`16/12/2006 \| 17:24:00 \| Global\_active\_power=4.216 \| Global\_reactive\_power=0.418 \| Voltage=234.840 \| Global\_intensity=18.400 \| Sub\_metering\_1=0.000 \| Sub\_metering\_2=1.000 \| Sub\_metering\_3=17.000\`  
2\. \`16/12/2006 \| 17:25:00 \| Global\_active\_power=5.360 \| Global\_reactive\_power=0.436 \| Voltage=233.630 \| Global\_intensity=23.000 \| Sub\_metering\_1=0.000 \| Sub\_metering\_2=1.000 \| Sub\_metering\_3=16.000\`  
3\. \`16/12/2006 \| 17:26:00 \| Global\_active\_power=5.374 \| Global\_reactive\_power=0.498 \| Voltage=233.290 \| Global\_intensity=23.000 \| Sub\_metering\_1=0.000 \| Sub\_metering\_2=2.000 \| Sub\_metering\_3=17.000\`  
4\. \`16/12/2006 \| 17:27:00 \| Global\_active\_power=5.388 \| Global\_reactive\_power=0.502 \| Voltage=233.740 \| Global\_intensity=23.000 \| Sub\_metering\_1=0.000 \| Sub\_metering\_2=1.000 \| Sub\_metering\_3=17.000\`

\#\#\# 1NF (First Normal Form)  
Each row and column holds a single atomic value with repeating sub-meter readings separated by metering point:  
\- \`16/12/2006 17:24:00 \| Metering\_Point=SUB\_1 \| Value=0.000\`  
\- \`16/12/2006 17:24:00 \| Metering\_Point=SUB\_2 \| Value=1.000\`  
\- \`16/12/2006 17:24:00 \| Metering\_Point=SUB\_3 \| Value=17.000\`  
\- \`16/12/2006 17:26:00 \| Metering\_Point=SUB\_2 \| Value=2.000\`  
\- \*\*Split explanation:\*\* Removed the repeating group of sub-meter columns so each cell holds a single atomic value per metering point and timestamp.

\#\#\# 2NF (Second Normal Form)  
Separates household account details and meter metadata from reading measurements:  
\- \`HOUSEHOLD\`: \`(household\_id=1, account\_code='HH-001', service\_address='Paris Household 1', status='ACTIVE')\`  
\- \`METER\`: \`(meter\_id=10, household\_id=1, meter\_serial='SM-SUB2', metering\_point='SUB\_2')\`  
\- \`DAILY\_READING\`: \`(reading\_id=101, meter\_id=10, reading\_date='16/12/2006', kwh\_consumed=1.000)\`  
\- \*\*Split explanation:\*\* Removed partial dependencies where household and meter attributes depended only on part of a composite key rather than the full reading key.

\#\#\# 3NF (Third Normal Form)  
Separates tariff rates, billing statements, anomaly rules, alerts, inspections, users, and audit logs into their own tables:  
\- \`TARIFF\_BAND\`: \`(tariff\_band\_id=1, band\_name='Base Tier', min\_kwh=0, max\_kwh=100, rate\_per\_kwh=0.18)\`  
\- \`BILL\`: \`(bill\_id=201, household\_id=1, period\_start='01/12/2006', period\_end='31/12/2006', status='OPEN')\`  
\- \`ANOMALY\_RULE\`: \`(rule\_id=1, rule\_name='High Consumption Spike', threshold\_pct=50, active\_flag='Y')\`  
\- \`ALERT\`: \`(alert\_id=301, meter\_id=10, rule\_id=1, alert\_date='16/12/2006', status='OPEN')\`  
\- \`INSPECTION\`: \`(inspection\_id=401, alert\_id=301, inspector\_user\_id=2, inspected\_date='17/12/2006', findings='Verified')\`  
\- \`APP\_USER\`: \`(user\_id=2, username='field\_insp\_1', role\_name='INSPECTOR')\`  
\- \`AUDIT\_LOG\`: \`(audit\_id=501, actor\_name='field\_insp\_1', action\_type='INSERT', target\_table='INSPECTION', outcome='ALLOWED')\`  
\- \*\*Split explanation:\*\* Removed transitive dependencies where non-key attributes (such as tariff rates, threshold rules, or inspection findings) depended on another non-key attribute rather than the entity's primary key.

\#\# Raw Field-to-Target Mapping & Phase IV Type Conversions  
\| Raw Field \| Target Table & Column \| Planned Phase IV Conversion / Action \|  
\|---\|---\|---\|  
\| \`Date\` (\`dd/mm/yyyy\`) \| \`DAILY\_READING.reading\_date\` \| Convert text/date string to Oracle \`DATE\` \|  
\| \`Time\` (\`hh:mm:ss\`) \| \`DAILY\_READING\` (timestamp/interval grain) \| Pair with \`Date\` or aggregate daily per meter \|  
\| \`Global\_active\_power\` (kW) \| \`DAILY\_READING.kwh\_consumed\` \| Convert string/numeric to \`NUMBER\` & aggregate daily \|  
\| \`Sub\_metering\_1\`, \`Sub\_metering\_2\`, \`Sub\_metering\_3\` (Wh) \| \`METER\` & \`DAILY\_READING\` \| Map to metering points/rows; convert Wh/text to \`NUMBER\` \|  
\| \`Global\_reactive\_power\`, \`Voltage\`, \`Global\_intensity\` \| \`DAILY\_READING\` or dropped if unused \| Convert text/numeric to \`NUMBER\` or drop if outside daily kWh scope \|  
