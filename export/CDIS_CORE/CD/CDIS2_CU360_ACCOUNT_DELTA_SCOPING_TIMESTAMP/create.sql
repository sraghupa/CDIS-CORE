CREATE PROCEDURE CDIS2_CU360_ACCOUNT_DELTA_SCOPING_TIMESTAMP(IN p_timestamp_source LONGDATE,IN p_LastRun_timestamp LONGDATE)
LANGUAGE SQLSCRIPT
AS
BEGIN 



---truncate account scoping tables

  
 truncate table "CDIS_STAGE"."S_C360_OPERATIONAL_ACCOUNT";
 
 
 ---loading data from CU360 stage to CDIS stage
  
 execute immediate
  
 'insert into "CDIS_STAGE"."S_C360_OPERATIONAL_ACCOUNT"
  select * from "CDIS_CU360_STAGE"."VIEW_DT_C360_OPERATIONAL_ACCOUNT" 
  where create_timestamp < '''||p_timestamp_source||''' and  create_timestamp>='''||p_LastRun_timestamp||'''';
  
  END;