CREATE PROCEDURE CDIS2_MATCH_REVIEW_CLOSE_BULK_C360 (IN p_country_code nvarchar(2),p_entity_type nvarchar(255), IN p_threshold int)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

-- this procedure closes all pending match reviews for the given country code, entity type, and minimum match score
-- the procedure ignores cross country groups and reviews with more than 10 GR_IDs in them
-- all merges are inserted into UI_MATCH_REVIEW table and will get processed by GROUP MAINTENANCE job

-- this procedure works in the same way as CDIS2_MATCH_REVIEW_CLOSE_BULK
-- except that it only closes review groups that include at least one Customer360 record

  DECLARE v_query VARCHAR(2000);
  DECLARE v_min_gr_id bigint;
  DECLARE v_group_number bigint;
  DECLARE v_JobStartedAt timestamp = current_timestamp;

  DECLARE CURSOR c_mr FOR
	-- this statement determines which groups are in scope to be closed by the procedure
  	select GR_ID,ACC_CON_ID,GROUP_NUMBER,entity_type,case when gr_id is null then 100000000000000 else gr_id end as gr_id_sort
  	from cdis_core.delta_match_review 
  	where acc_con_id 
  	in (select id 
    	from cdis_core.view_delta_udm_acc_con 
    	where country_code = :p_country_code 
    	and entity_type = :p_entity_type
    	)
  	and group_number not in ( --- exclude groups where match_score < p_threshold
    	select distinct group_number 
    	from cdis_core.delta_match_review 
    	where acc_con_id 
    	in (select id 
    		from cdis_core.view_delta_udm_acc_con 
    		where country_code = :p_country_code 
    		and entity_type = :p_entity_type
    		) 
    	and match_score < :p_threshold 
    	and entity_type = :p_entity_type
    	and is_current = 'Y' 
    	and job_id 
    	in (select job_id 
      		from cdis_core.UI_Pointer 
      		where is_current = 'Y' 
      		and module = 'MATCH_REVIEW'))
    and entity_type = :p_entity_type 
  	and is_current = 'Y' 
  	and job_id 
  	in (select job_id
  		from cdis_core.UI_Pointer 
  		where is_current = 'Y'
  		and module = 'MATCH_REVIEW') 
    and gr_id is not null
    and group_number 
    not in ( --- exclude groups with more than one country code
			select mr.group_number
			from cdis_core.delta_match_review mr                                                    
     		inner join cdis_core.view_delta_udm_acc_con acc on mr.acc_con_id=acc.id                                   
     		where mr.entity_type = :p_entity_type                                 
     		and is_current = 'Y'                                  
     		and mr.job_id 
     		in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW')
     		and mr.group_number is not null						                               
      		group by mr.group_number                                       
     		having count (distinct country_code) >1)
      and group_number not in ( --- exclude reviews that contain >10 existing gr_ids
			select mr.group_number
			from cdis_core.delta_match_review mr                                                    
     		inner join cdis_core.view_delta_udm_acc_con acc on mr.acc_con_id=acc.id                                   
     		where mr.entity_type = :p_entity_type                                 
     		and is_current = 'Y'                                  
     		and mr.job_id 
     		in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW')
     		and mr.group_number is not null						                               
      		group by mr.group_number                                       
     		having count (distinct acc.gr_id) >10)
     and group_number 
     in ( --- only include review groups that feature C360 records
			select mr.group_number
			from cdis_core.delta_match_review mr                                                    
     		inner join cdis_core.view_delta_udm_acc_con acc on mr.acc_con_id=acc.id                                   
     		where mr.entity_type = :p_entity_type                                 
     		and is_current = 'Y'                                  
     		and mr.job_id 
     		in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW')
     		and acc.source_system like 'C360%'
     	)
    and IFNULL(gr_id,0) != 1071505005  --- ausschließen der Bayer Gruppe                 
    order by group_number asc, 5 asc,gr_id asc; 
	-- do not remove this order by statement! If you remove it, the whole logic will not work anymore!


-- looping through the above entries and preparing the insert statements for UI_MATCH_REVIEW table
  v_group_number = 0;

  FOR cur_row as c_mr DO
  
    if (v_group_number <> cur_row.group_number) 
    then -- if group number changes 
      
      -- save GROUP_NUMBER & GR_ID as MIN_GR_ID (whether the records are CDIS records or not)
      if cur_row.group_number is null 
      then v_group_number = 0; 
      else  v_group_number = cur_row.group_number;
      end if;
      if cur_row.gr_id is null 
      then v_min_gr_id = 0; 
      else v_min_gr_id = cur_row.gr_id;
      end if;
      
      v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || v_min_gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  
    
    else -- within a given group number
      
        if (cur_row.gr_id = cur_row.acc_con_id) 
        then --cdis records keep the existing GR_ID
          
          v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || cur_row.gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  
 
                 
        else -- non-CDIS records are all merged into the min group number
          
          v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || v_min_gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  

             
        end if;

    end if;
    
  EXECUTE IMMEDIATE v_query;
  
  END FOR;
   
   -- retroactively updating the timestamp so that the timestamp is the same for all merge inserts performed by this procedure run
	update CDIS_CORE.ui_match_review
   set modified_at=current_timestamp
   where modified_by='CDIS' and modified_at=v_JobStartedAt;
   
  commit;

END;