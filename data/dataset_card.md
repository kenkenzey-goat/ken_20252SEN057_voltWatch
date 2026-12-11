\# VoltWatch Dataset Card

\#\# Source & Metadata  
\- \*\*Dataset Title:\*\* Individual Household Electric Power Consumption (UCI Machine Learning Repository)  
\- \*\*Creators:\*\* Georges Hebrail and Alice Berard (2006)  
\- \*\*Source Link:\*\* https\://archive.ics.uci.edu  
\- \*\*Dataset Page / DOI:\*\* https\://doi.org/10.24432/C58K54  
\- \*\*Licence:\*\* Creative Commons Attribution 4.0 International (CC BY 4.0)  
\- \*\*Format & Size:\*\* Tabular household power consumption dataset; working/sample slice has 678–679 records (\`16/12/2006 17:24\` to \`17/12/2006 04:41\` in the CSV slice; full UCI dataset has 2,075,259 rows and 9 columns). Raw file is kept untouched in \`data/raw/\` (at least 500 records).  
\- \*\*Collection Period:\*\* December 2006 to November 2010 (1-minute intervals; aggregated daily across metering points in VoltWatch, yielding roughly 5,700 daily rows in full scope)  
\- \*\*What One Record Represents:\*\* A single 1-minute electricity reading from one household near Paris, France, recording date, time, active/reactive power, voltage, intensity, and three sub-meter energy readings.  
\- \*\*Personal Data:\*\* None (single household; no names, phone numbers, ID numbers, or addresses).

\#\# Data Quality Audit (Unmodified Raw Data — No Cleaning Applied Yet)  
\- \*\*Dataset rows in working/sample file:\*\* 679 rows (678 readings from \`16/12/2006 17:24\` to \`17/12/2006 04:41\` noted in \`sample\_readings.csv\`; full UCI set has \~1.25% missing values across 2,075,259 rows).  
\- \*\*Observed first 5 rows (\`16/12/2006\`, \`17:24:00\`–\`17:28:00\`):\*\*  
  \- 0 missing values in those 5 rows; \`Sub\_metering\_1\` is \`0.000\` across all 5 rows, \`Sub\_metering\_2\` is \`1.000\` (with \`2.000\` at \`17:26:00\`), and \`Sub\_metering\_3\` is \`16.000\` at \`17:25:00\` and \`17.000\` on the other 4 rows.  
\- \*\*Exact issue counts to verify directly on your 679-row file before committing:\*\*  
  \- Missing / \`?\` / blank cells: \`\[insert exact count\]\`  
  \- Duplicate rows or duplicate \`(Date, Time)\` timestamps: \`\[insert exact count\]\`  
  \- Text-formatted dates, times, or numbers needing type conversion: \`\[insert exact count\]\`  
  \- Zero or unusual values per column: \`\[insert exact counts\]\`  
