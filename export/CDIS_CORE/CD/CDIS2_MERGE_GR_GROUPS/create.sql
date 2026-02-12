CREATE PROCEDURE CDIS2_MERGE_GR_GROUPS(IN gr_persist bigint, IN gr_disappear bigint)
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE v_query VARCHAR(1000);
  DECLARE v_JobStartedAt timestamp = current_timestamp;
  DECLARE v_JobID VARCHAR(50) = 'MERGE_GR_'|| v_JobStartedAt; 
  DECLARE CURSOR c_gr FOR
	select 
	km.GR_ID, acc.ID as ACC_CON_ID, au.ENTITY_TYPE_UDC
	from UDM_ACC_CON acc
	inner join ACC_CON_UDC au on acc.id=au.id
	inner join udm_key_map km on km.acc_con_id=acc.id
	where 
      km.GR_ID= :gr_disappear or
      km.GR_ID= gr_persist;

  FOR cur_row as c_gr DO
  
    v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || v_JobID || ''', ' || :gr_persist || ', ' || cur_row.acc_con_id || ', null, ''' ||  cur_row.ENTITY_TYPE_UDC || ''', ''S'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'')';  
    --SELECT v_query FROM DUMMY;
    EXEC v_query;

  END FOR;

/* CDIS 1
-- Update subordinates with new GR_id
update CDIS_CORE.DELTA_UDM_ACC_CON set gr_id = :gr_persist, modified_by = 'MERGE_PROCEDURE', modified_at = CURRENT_TIMESTAMP where gr_id = :gr_disappear and source_system <> 'CDIS';

-- update persisting golden Record with IN_GRCCON Flag
update CDIS_CORE.DELTA_UDM_ACC_CON set IN_GRCCON = 'Y' ,IN_HCXCON = 'Y',IN_HCICON = 'Y', modified_by = 'MERGE_PROCEDURE', modified_at = CURRENT_TIMESTAMP where id = :gr_persist;

-- set old golden record deleted
update CDIS_CORE.DELTA_UDM_ACC_CON set IS_DELETED = 'Y', modified_by = 'MERGE_PROCEDURE', modified_at = CURRENT_TIMESTAMP where id = :gr_disappear;
*/
END;