CREATE PROCEDURE event_trace_V2(IN job_id NVARCHAR(50), IN event_class NVARCHAR(255), IN event_message NVARCHAR(255),
IN repository NVARCHAR(255),  IN system_configuration NVARCHAR(255), IN job_name NVARCHAR(255), IN wf_name NVARCHAR(255), IN df_name NVARCHAR(255), OUT event_id BIGINT)
LANGUAGE SQLSCRIPT
AS
BEGIN 
DECLARE vEvent_ID BIGINT := 0;

-- Set Event ID
select to_bigint(seq_log_event_trace.NEXTVAL) into vEvent_ID from DUMMY;

-- Create event log entry
INSERT INTO  "CDIS_CORE"."LOG_EVENT_TRACE" (EVENT_ID,JOB_ID,EVENT_CLASS,EVENT_MESSAGE,TIMESTAMP_START,TIMESTAMP_END,REPOSITORY,SYSTEM_CONFIGURATION,JOB_NAME,WF_NAME,DF_NAME)
VALUES (vEvent_ID,:job_id,:event_class,:event_message,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,:repository,:system_configuration,:job_name,:wf_name,:df_name);

event_id := vEvent_ID;

END
;