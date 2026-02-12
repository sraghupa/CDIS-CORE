CREATE PROCEDURE CDIS2_MATCH_REVIEW_CLOSE_BULK_US (IN p_country_code nvarchar(2),p_entity_type nvarchar(255), IN p_threshold int)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

  DECLARE v_query VARCHAR(2000);
  DECLARE v_min_gr_id bigint;
  DECLARE v_group_number bigint;
  DECLARE v_JobStartedAt timestamp = current_timestamp;

  DECLARE CURSOR c_mr FOR
	select GR_ID,ACC_CON_ID,GROUP_NUMBER,entity_type
  	from cdis_core.delta_match_review 
  	where acc_con_id 
  	in (select id 
    	from cdis_core.view_delta_udm_acc_con 
    	where country_code = 'US'
    	and entity_type = 'CONTACT'

    	)
  	and group_number not in ( --- ausschließen der Gruppe, falls match_score < p_threshold
    	select distinct group_number 
    	from cdis_core.delta_match_review 
    	where acc_con_id 
    	in (select id 
    		from cdis_core.view_delta_udm_acc_con 
    		where country_code = 'US'
    		and entity_type = 'CONTACT'
    		) 
    	and match_score < 73 
    	and entity_type = 'CONTACT'
    	and is_current = 'Y' 
    	and job_id 
    	in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW'))
    and entity_type = 'CONTACT' 
  	and is_current = 'Y' 
  	and job_id 
  	in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW') 
    and group_number 
    not in ( --- ausschließen der Gruppen mit mehreren Country_Code
			select mr.group_number
			from cdis_core.delta_match_review mr                                                    
     		inner join cdis_core.view_delta_udm_acc_con acc on mr.acc_con_id=acc.id                                   
     		where mr.entity_type = 'CONTACT'                               
     		and is_current = 'Y'                                  
     		and mr.job_id 
     		in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW')
     		and mr.group_number is not null						                               
      		group by mr.group_number                                       
     		having count (distinct country_code) >1)
    and IFNULL(gr_id,0) != 1071505005  --- ausschließen der Bayer Gruppe
	and group_number in 
	(select group_number from 
		(select group_number,count(*) from cdis_core.delta_match_review where job_id in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW') and group_number in 
		(select group_number from cdis_core.delta_match_review where job_id in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW') and acc_con_id in (select Id from cdis_core.udm_acc_con where country_code = 'US') 
 		and is_current = 'Y' and review_status = 'P' and entity_type = 'CONTACT')
 		and group_number not in (select group_number from cdis_core.delta_match_review where job_id in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW') and 
 		acc_con_id in (select Id from cdis_core.udm_acc_con where country_code <> 'US') and is_current = 'Y' and review_status = 'P'  
		and entity_type = 'CONTACT') 
		group by group_number order by 2 desc))             
    order by group_number asc, gr_id desc;

  v_group_number = 0;

  FOR cur_row as c_mr DO
  
    if (v_group_number <> cur_row.group_number) 
    then -- neue group_number: 
      
      -- Merke GROUP_NUMBER und GR_ID als MIN_GR_ID (unabhängig davon, ob es hier um CDIS-Record handelt oder nicht)
      if cur_row.group_number is null 
      then v_group_number = 0; 
      else  v_group_number = cur_row.group_number;
      end if;
      if cur_row.gr_id is null 
      then v_min_gr_id = cur_row.acc_con_id; 
      else v_min_gr_id = cur_row.gr_id;
      end if;
      
      v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || v_min_gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  
    
    else -- innerhalb der gleichen group_number
      
        if (cur_row.gr_id = cur_row.acc_con_id) 
        then --für cdis record behalte die gr_id
          
          v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || cur_row.gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  
 
                 
        else -- für nicht-cdis-records nehme die gemerkte min_gr_id dieser group_number 
          
          v_query = 'Insert into CDIS_CORE.UI_MATCH_REVIEW  values ( ''' || cur_row.group_number ||'_'|| v_JobStartedAt || ''', ' || v_min_gr_id || ', ' || cur_row.acc_con_id || ', ' || cur_row.group_number || ', ''' ||  cur_row.ENTITY_TYPE || ''', ''R'', ''CDIS'', '''|| v_JobStartedAt || ''', ''N'');';  

             
        end if;

    end if;
    
  EXECUTE IMMEDIATE v_query;
  
  END FOR;
   
  commit;

END;