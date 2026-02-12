CREATE PROCEDURE CDIS_CORE.process_parameter (
IN p_module NVARCHAR(50),
IN p_job_id NVARCHAR(50),
IN p_parameter  NVARCHAR(50),
IN p_value NVARCHAR(1000)
)
LANGUAGE SQLSCRIPT
AS
BEGIN 
  INSERT INTO  "CDIS_CORE"."DT_PROCESS_PARAMETER" ("MODULE", "JOB_ID", "PARAMETER", "VALUE")
      VALUES (p_module, p_job_id, p_parameter, p_value);
END