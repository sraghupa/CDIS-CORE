CREATE PROCEDURE CDIS_CORE.process_events (
IN p_event NVARCHAR(1),  -- 'S' => started, 'E' => ended
IN p_module NVARCHAR(50),
IN p_job_id NVARCHAR(50),
IN p_started_at  LONGDATE,
IN p_ended_at LONGDATE
)
LANGUAGE SQLSCRIPT
AS
BEGIN 

   IF p_event = 'S' 
   THEN
      INSERT INTO  "CDIS_CORE"."DT_PROCESS_EVENTS" ("MODULE", "JOB_ID", "STARTED_AT", "ENDED_AT")
      VALUES (p_module, p_job_id, p_started_at, null);
   END IF;
   
   
   IF p_event = 'E'
   THEN
     UPDATE "CDIS_CORE"."DT_PROCESS_EVENTS" 
     SET "ENDED_AT" = p_ended_at
     WHERE 
     "MODULE" = p_module and 
     "JOB_ID" = p_job_id;
   END IF;

END