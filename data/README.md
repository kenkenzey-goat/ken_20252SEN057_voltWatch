# Data: Individual Household Electric Power Consumption

**Source:** UCI Machine Learning Repository (https://archive.ics.uci.edu)
**Dataset page / DOI:** https://doi.org/10.24432/C58K54
**Creators:** Georges Hebrail and Alice Berard (2006)
**Licence:** Creative Commons Attribution 4.0 International (CC BY 4.0)
**Personal data:** none (one house, no names or addresses)

## Description

One-minute electricity readings from a single house near Paris, France, from December 2006 to November 2010. Per the dataset page: 2,075,259 rows and 9 columns; about 1.25% of rows have missing values.

## Columns (from the dataset page)

| Column | Meaning | Unit |
|---|---|---|
| Date | Day of reading | dd/mm/yyyy |
| Time | Time of reading | hh:mm:ss |
| Global_active_power | Whole-house active power | kW |
| Global_reactive_power | Whole-house reactive power | kW |
| Voltage | Average voltage | V |
| Global_intensity | Average current | A |
| Sub_metering_1 | Kitchen (dishwasher, oven, microwave) | Wh |
| Sub_metering_2 | Laundry room (washing machine, tumble-drier, refrigerator, light) | Wh |
| Sub_metering_3 | Electric water heater and air conditioner | Wh |

## Sample records (first 5 rows of the file)

| Date | Time | Global_active_power | Global_reactive_power | Voltage | Global_intensity | Sub_metering_1 | Sub_metering_2 | Sub_metering_3 |
|---|---|---|---|---|---|---|---|---|
| 16/12/2006 | 17:24:00 | 4.216 | 0.418 | 234.840 | 18.400 | 0.000 | 1.000 | 17.000 |
| 16/12/2006 | 17:25:00 | 5.360 | 0.436 | 233.630 | 23.000 | 0.000 | 1.000 | 16.000 |
| 16/12/2006 | 17:26:00 | 5.374 | 0.498 | 233.290 | 23.000 | 0.000 | 2.000 | 17.000 |
| 16/12/2006 | 17:27:00 | 5.388 | 0.502 | 233.740 | 23.000 | 0.000 | 1.000 | 17.000 |
| 16/12/2006 | 17:28:00 | 3.666 | 0.528 | 235.680 | 15.800 | 0.000 | 1.000 | 17.000 |

## How it will be used

Readings are totalled by day for each metering point (whole house plus the three sub-meters), giving about 5,700 daily rows, then loaded into the DAILY_READING table in Oracle. Missing values are handled during loading.

## Files in this folder

- `README.md` (this file)
- `sample_readings.xlsx` (the same readings as an Excel table)
- `sample_readings.csv` (the first 678 readings of the file, 16/12/2006 17:24 to 17/12/2006 04:41, semicolon-separated)
