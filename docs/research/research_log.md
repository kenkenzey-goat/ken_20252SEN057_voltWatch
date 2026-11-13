**Research log: VoltWatch**



|#|Source (APA)|Type|Link|Key finding|Gap it shows|
|-|-|-|-|-|-|
|1|Oprea, S.-V., Bâra, A., Puican, F. C., \& Radu, I. C. (2021). Anomaly detection with machine learning algorithms and big data in electricity consumption. *Sustainability, 13*(19), 10963. https://doi.org/10.3390/su131910963|Research paper|https://mdpi.com/2071-1050/13/19/10963|Analyses large smart-meter datasets (Irish trial) with unsupervised methods; reading errors and fraud can both be found in smart-meter data.|Focus is on algorithms; no operational database with billing, alert workflow and audit trail.|
|2|Kaleta, J., Dubinski, J., Wojdan, K., \& Swirski, K. (2021). Detection of anomalous consumers based on smart meter data. *Journal of Power Technologies, 101*(4), 202-212.|Research paper|https://papers.itc.pw.edu.pl/index.php/JPT/article/view/1779|A shape-based method flags households whose usage differs from their group; the cause may be meter failure, fraud or lifestyle.|Detection only; no process for inspectors to review and close alerts.|
|3|Rwanda Utilities Regulatory Authority. (2023). *Electricity statistics report as of the fourth quarter 2023* (source: EUCL-REG).|Report / statistics|https://www.rura.rw/fileadmin/Documents/Energy/Statistics/Electricity\_Statistics\_Report\_as\_of\_the\_Fourth\_Quarter\_2023.pdf|Quarterly national figures on generation and electricity supplied to the grid in Rwanda.|National totals only; nothing at household level on abnormal use.|
|4|Liu, X., \& Nielsen, P. S. (2016). *Regression-based online anomaly detection for smart grid data* \[Preprint]. arXiv:1606.05781.|Existing system|https://arxiv.org/pdf/1606.05781|Proposes a real-time anomaly detection system on live smart-meter streams using a regression model.|Built on a streaming stack, not a relational PL/SQL database that a small utility or student team can run.|
|5|Hebrail, G., \& Berard, A. (2006). *Individual household electric power consumption* \[Data set]. UCI Machine Learning Repository. https://doi.org/10.24432/C58K54|Dataset|https://archive.ics.uci.edu/ml/datasets/individual household electric power consumption|2,075,259 one-minute readings from one house, Dec 2006 to Nov 2010, with three sub-meters; about 1.25% missing values; CC BY 4.0.|One household and raw readings only; no billing, alerts or users.|
|6|Oracle. (n.d.). *DBMS\_SCHEDULER jobs* (Oracle APEX Administration Guide). https://docs.oracle.com/en/database/oracle/apex/24.2/aeadm/dbms\_scheduler-jobs.html|Technical source|https://docs.oracle.com/en/database/oracle/apex/24.2/aeadm/dbms\_scheduler-jobs.html|DBMS\_SCHEDULER provides scheduling functions callable from any PL/SQL program.|Shows the tool for the nightly job; read the DBMS\_SCHEDULER reference for the actual job code.|
|7|Glauner, P., et al. (2017). The challenge of non-technical loss detection using artificial intelligence: A survey. arXiv:1606.00626.|Survey (extra)|https://arxiv.org/pdf/1606.00626|Non-technical losses include theft, faulty meters and billing errors.|Surveys methods; does not give a database design.|
|8|New Times. (2025). *Kwibohora 31: Rwanda's electricity access rose from 1% to 83.2% in three decades*.|News (extra)|https://www.newtimes.co.rw/article/27782/news/energy/kwibohora-31-rwandas-electricity-access-rose-from-1-to-832-in-three-decades/amp|REG reported 83.2% of households with electricity access by May 2025.|Context for Rwanda; more connected households means more billing to monitor.|



**Dataset notes**

* **Page:** UCI Machine Learning Repository, "Individual Household Electric Power Consumption", donated 2012. Creators: Georges Hebrail and Alice Berard.
* **Fields:** date, time, global active power (kW), global reactive power (kW), voltage (V), global intensity (A), sub-metering 1 (kitchen), 2 (laundry), 3 (water heater and air conditioner), all per minute.
* **Missing values:** about 1.25% of rows have empty measurements; handle them during loading.
* **Plan:** total the minutes by day for each of the four metering points (about 5,700 rows) and load into Oracle.
* **Licence:** CC BY 4.0. A single home in France, no personal data.

