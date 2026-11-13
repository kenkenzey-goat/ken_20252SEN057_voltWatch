**Data: Individual Household Electric Power Consumption**



**Source:** UCI Machine Learning Repository (https://archive.ics.uci.edu)
**Dataset page / DOI:** https://doi.org/10.24432/C58K54
**Creators:** Georges Hebrail and Alice Berard (2006)
**Licence:** Creative Commons Attribution 4.0 International (CC BY 4.0)
**Personal data:** none (one house, no names or addresses)



**Description**

One-minute electricity readings from a single house near Paris, France, from December 2006 to November 2010. Per the dataset page: 2,075,259 rows and 9 columns; about 1.25% of rows have missing values.



**Columns (from the dataset page)**

|Column|Meaning|Unit|
|-|-|-|
|Date|Day of reading|dd/mm/yyyy|
|Time|Time of reading|hh:mm:ss|
|Global\_active\_power|Whole-house active power|kW|
|Global\_reactive\_power|Whole-house reactive power|kW|
|Voltage|Average voltage|V|
|Global\_intensity|Average current|A|
|Sub\_metering\_1|Kitchen (dishwasher, oven, microwave)|Wh|
|Sub\_metering\_2|Laundry room (washing machine, tumble-drier, refrigerator, light)|Wh|
|Sub\_metering\_3|Electric water heater and air conditioner|Wh|

## 

**Sample records (first 5 rows of the file)**

|Date|Time|Global\_active\_power|Global\_reactive\_power|Voltage|Global\_intensity|Sub\_metering\_1|Sub\_metering\_2|Sub\_metering\_3|
|-|-|-|-|-|-|-|-|-|
|16/12/2006|17:24:00|4.216|0.418|234.840|18.400|0.000|1.000|17.000|
|16/12/2006|17:25:00|5.360|0.436|233.630|23.000|0.000|1.000|16.000|
|16/12/2006|17:26:00|5.374|0.498|233.290|23.000|0.000|2.000|17.000|
|16/12/2006|17:27:00|5.388|0.502|233.740|23.000|0.000|1.000|17.000|
|16/12/2006|17:28:00|3.666|0.528|235.680|15.800|0.000|1.000|17.000|



**How it will be used**

Readings are totalled by day for each metering point (whole house plus the three sub-meters), giving about 5,700 daily rows, then loaded into the DAILY\_READING table in Oracle. Missing values are handled during loading.



**Files in this folder**

* `README.md` (this file)
* `sample\_readings.xlsx` (the same readings as an Excel table)
* `sample\_readings.csv` (the first 103 readings of the file, 16/12/2006 17:24 to 19:06, semicolon-separated)

