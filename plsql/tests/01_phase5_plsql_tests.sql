no rows selected

Error starting at line : 29 in command -
SELECT fn_get_baseline_kwh(1)                         AS baseline_kwh,
       fn_calc_bill_amount(120)                       AS sample_bill_amt,
       fn_risk_score(1, TRUNC(SYSDATE), 120)          AS spike_risk_score
FROM dual
Error at Command Line : 29 Column : 8
Error report -
SQL Error: ORA-20001: Meter ID 1 does not exist.
ORA-06512: at "KEN_ADMIN.FN_GET_BASELINE_KWH", line 29
ORA-06512: at line 1

https://docs.oracle.com/error-help/db/ora-20001/

More Details :
https://docs.oracle.com/error-help/db/ora-20001/
https://docs.oracle.com/error-help/db/ora-06512/
[PASS - Invalid Negative kWh Rejected] ORA-20010: INVALID: Meter ID 1 not found

DECLARE
*
ERROR at line 1:
ORA-20010: INVALID: Meter ID 1 not found
ORA-06512: at "KEN_ADMIN.PRC_RECORD_DAILY_READING", line 44
ORA-06512: at line 30

https://docs.oracle.com/error-help/db/ora-20010/


More Details :
https://docs.oracle.com/error-help/db/ora-20010/
https://docs.oracle.com/error-help/db/ora-06512/

OBJECT_NAME                                                                                                                      PROCEDURE_NAME                                                                                                                  
-------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------------------------------------------------------
PKG_VOLTWATCH_OPS                                                                                                                                                                                                                                                
PKG_VOLTWATCH_OPS                                                                                                                PRC_BATCH_EVALUATE_READINGS                                                                                                     
PKG_VOLTWATCH_OPS                                                                                                                PRC_RUN_MONTHLY_BILLING_CYCLE                                                                                                   
PKG_VOLTWATCH_OPS                                                                                                                FN_HOUSEHOLD_SUMMARY                                                                                                            

