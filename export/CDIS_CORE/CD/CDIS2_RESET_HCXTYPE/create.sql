CREATE PROCEDURE CDIS2_RESET_HCXTYPE(IN v_ENTITY_TYPE nvarchar(255),IN v_TARGET_COLUMN nvarchar(255),IN v_KEY_PHRASE nvarchar(255), IN v_COUNTRY_CODE nvarchar(3))
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE v_query VARCHAR(1000);
  DECLARE v_JobStartedAt timestamp = current_timestamp;
  DECLARE v_Module VARCHAR(50) = 'RESET_HCXTYPE';
  
  DECLARE CURSOR c_gr FOR
	select 
	distinct 
	cg.GR_ID from 
	UDM_ACC_CON acc
	inner join ACC_CON_UDC au on acc.id=au.id
	inner join udm_key_map km on km.acc_con_id=acc.id
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.2050''')) v on km.GR_ID = v.ID   
	left join udm_cdis_group cg on km.gr_id=cg.gr_id and cg.ATTRIBUTE='HCX_TYPE'
	where SOURCE_SYSTEM='CDIS' and ENTITY_TYPE_UDC=v_ENTITY_TYPE and COUNTRY_CODE=v_COUNTRY_CODE
	and ((v_TARGET_COLUMN='ACC_COMBITYPE' and UPPER(ACC_TYPE||ACC_SUBTYPE)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='ACC_TYPE' and UPPER(ACC_TYPE)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='ACC_SUBTYPE' and UPPER(ACC_SUBTYPE)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='MAIN_FOCUS' and UPPER(MAIN_FOCUS)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='NAME' and UPPER(ifnull(NAME_1,'')||' '||ifnull(NAME_2,'')||' '||ifnull(NAME_3,'')||' '||ifnull(NAME_4,'')) like '%'||UPPER(v_KEY_PHRASE)||'%')
	         or (v_TARGET_COLUMN='PROFESSION' and UPPER(PROFESSION)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='MED_AREA_1' and UPPER(MED_AREA_1)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='MED_AREA_2' and UPPER(MED_AREA_2)=UPPER(v_KEY_PHRASE))
	         or (v_TARGET_COLUMN='SPECIALISATION' and UPPER(SPECIALISATION)=UPPER(v_KEY_PHRASE)))
	         and not (IN_HCXCON='Y' and cg.VALUE='UNASSIGNED')  
	         and ifnull(DIVISION,'') <> 'CS';
  
  v_query = 'insert into dt_process_events values (''RESET_HCXTYPE'',''' ||v_Module||v_JobStartedAt||''', '''||v_JobStartedAt ||''', null)';
  --SELECT v_query FROM DUMMY;
  EXEC v_query;
    
  FOR cur_row as c_gr DO
  
    --- 1. Set HCX_TYPE= 'UNASSIGNED' 
    v_query = 'Insert into CDIS_CORE.UI_HCX_REVIEW 
    values ( ' || cur_row.gr_id || ', ''UNASSIGNED'', null,  
					''CDIS'',  ''' || v_JobStartedAt || ''', ''N'')';  
    
    --SELECT v_query FROM DUMMY;
    EXEC v_query;
    
    --- 2. Set Process Flag IN_HCXCON = 'Y'
    v_query = 'insert into dt_process_flags values ('||cur_row.gr_id||', ''CDIS_GROUP'', ''IN_HCXCON'', ''Y'', '''||v_Module||v_JobStartedAt||''')';
    --SELECT v_query FROM DUMMY;
    EXEC v_query;

  END FOR;
  
  v_query = 'update dt_process_events set ENDED_AT = '''||current_timestamp ||''' where job_id='''||v_Module||v_JobStartedAt||''''  ;
  --SELECT v_query FROM DUMMY;
  EXEC v_query;
  
  /* CDIS1:
update DELTA_UDM_ACC_CON set IN_HCXCON='Y', HCX_TYPE= 'UNASSIGNED',MODIFIED_AT=current_timestamp, MODIFIED_BY='RESET_HCXTYPE'  
where SOURCE_SYSTEM='CDIS' and ENTITY_TYPE=v_ENTITY_TYPE and COUNTRY_CODE=v_COUNTRY_CODE
and ((v_TARGET_COLUMN='ACC_COMBITYPE' and UPPER(ACC_TYPE||ACC_SUBTYPE)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='ACC_TYPE' and UPPER(ACC_TYPE)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='ACC_SUBTYPE' and UPPER(ACC_SUBTYPE)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='MAIN_FOCUS' and UPPER(MAIN_FOCUS)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='NAME' and UPPER(ifnull(NAME_1,'')||' '||ifnull(NAME_2,'')||' '||ifnull(NAME_3,'')||' '||ifnull(NAME_4,'')) like '%'||UPPER(v_KEY_PHRASE)||'%')
         or (v_TARGET_COLUMN='PROFESSION' and UPPER(PROFESSION)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='MED_AREA_1' and UPPER(MED_AREA_1)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='MED_AREA_2' and UPPER(MED_AREA_2)=UPPER(v_KEY_PHRASE))
         or (v_TARGET_COLUMN='SPECIALISATION' and UPPER(SPECIALISATION)=UPPER(v_KEY_PHRASE)))
         and not (IN_HCXCON='Y' and HCX_TYPE='UNASSIGNED')
         and ifnull(DIVISION,'') <> 'CS';
  */
  
END;