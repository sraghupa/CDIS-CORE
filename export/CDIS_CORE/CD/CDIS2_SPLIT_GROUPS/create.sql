CREATE PROCEDURE "CDIS2_SPLIT_GROUPS" (IN ENTITY_TYPE VARCHAR(30))
LANGUAGE SQLSCRIPT
AS
BEGIN 
/*****************************
    Write your procedure logic
 *****************************/
 DECLARE v_gr_id VARCHAR(34);
 DECLARE v_last_gr_id VARCHAR(34);
 DECLARE v_count_gr_id DECIMAL(2,0);
 DECLARE v_exec_update_query VARCHAR(255);
 DECLARE v_JobStartedAt timestamp = current_timestamp;
 DECLARE v_JobID VARCHAR(50) = 'SPLIT_GR_'|| v_JobStartedAt; 
 DECLARE CURSOR c_products FOR
 SELECT gr_id,acc_con_id 
        FROM "TT_SPLIT_TABLE" ORDER BY gr_id;
 v_last_gr_id := 'none';
 v_gr_id := 'none';
 FOR cur_row as c_products DO
    IF v_last_gr_id != cur_row.gr_id 
    THEN 
        SELECT COUNT(DISTINCT gr_id) into v_count_gr_id 
          FROM UDM_ACC_CON acc 
          inner join udm_key_map km ON acc.id=km.ACC_CON_ID
          WHERE gr_id = cur_row.gr_id;
        IF v_count_gr_id != 0 --- GR_ID from TT_SPLIT_TABLE is already in CDIS
        THEN 
            v_gr_id := cur_row.gr_id;
        ELSE --- GR_ID from TT_SPLIT_TABLE is not in CDIS
            select max(MAX_ACC_CON_ID) + 1 into v_gr_id from  (
            select max (ACC_CON_ID) as MAX_ACC_CON_ID from udm_key_map  
            union select max(ACC_CON_ID) as MAX_ACC_CON_ID from UI_MATCH_REVIEW );
            --CDIS1 (old): Call CDIS_CORE.CREATE_GR_ID(REF_ID,ENTITY_TYPE,HCX_TYPE,COUNTRY_CODE,v_gr_id);
        END IF;
    END IF; 
    v_exec_update_query := 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || v_JobID || ''', ' ||  v_gr_id || ', ' || cur_row.acc_con_id || ', null, ''' ||  ENTITY_TYPE || ''', ''S'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'')';  
    --CDIS1 (old): 'UPDATE DELTA_UDM_ACC_CON SET GR_ID = ' || v_gr_id || ', IN_GRCCON=''Y'', MODIFIED_BY = ''CDIS_REORG_SPLIT'', MODIFIED_AT = current_timestamp WHERE ' || ACC_CON_ID_SEARCH_COLUMN || ' = ''' || cur_row.acc_con_id ||'''';  
    --SELECT v_exec_update_query FROM DUMMY;
    EXEC v_exec_update_query;
    v_last_gr_id := cur_row.gr_id;
  END FOR;
  DELETE FROM TT_SPLIT_TABLE;
END;