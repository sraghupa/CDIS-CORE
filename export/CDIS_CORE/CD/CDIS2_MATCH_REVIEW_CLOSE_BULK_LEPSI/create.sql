CREATE PROCEDURE CDIS2_MATCH_REVIEW_CLOSE_BULK_LEPSI ()


-- this procedure closes all pending match reviews that involve LEPSI IE PMD<->P08 matches that have matching CDQ external keys but are stuck as pending match reviews nonetheless
-- the procedure ignores cross country groups and reviews with more than 10 GR_IDs in them; it also only closes groups 
-- all merges are inserted into UI_MATCH_REVIEW table and will get processed by GROUP MAINTENANCE job


LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

  DECLARE v_query VARCHAR(2000);
  DECLARE v_min_gr_id bigint;
  DECLARE v_group_number bigint;
  DECLARE v_JobStartedAt timestamp = current_timestamp;

  DECLARE CURSOR c_mr FOR

  	select distinct GR_ID,ACC_CON_ID,GROUP_NUMBER,entity_type,case when gr_id is null then 100000000000000 else gr_id end as gr_id_sort from (
  	
  	select distinct ukm.gr_id, ukm.acc_con_id, rev.group_number, rev.entity_type,lepsi.min_score from 

 (
       select distinct rev.entity_type,rev.group_number,acc.country_code,min(rev.match_score) as min_score
       from delta_udm_acc_con acc
       inner join udm_id_numbers idn on acc.id=idn.acc_con_id
       and (issued_by = 'YDE_P08_MONSANTO_CUSTOMER_NO' or
       issued_by = 'YCR_P08_MONSANTO_VENDOR_NO' or
       issued_by = 'YDE_CDIS_P08_MON_CUSTOMER_NO' or
       issued_by = 'YCR_CDIS_P08_MON_VENDOR_NO'
       )
       inner join 
       delta_udm_acc_con acc1 on acc1.source_system_lk=idn.id_number
       and
       (
       (acc.source_system = 'PMD-SUPPLIER' and acc1.source_system like 'P08-SUPPLIER' and (idn.issued_by = 'YCR_P08_MONSANTO_VENDOR_NO' or idn.issued_by = 'YCR_CDIS_P08_MON_VENDOR_NO' ))
       or 
       (acc.source_system ='PMD-CUSTOMER' and acc1.source_system like 'P08-CUSTOMER' and (idn.issued_by ='YDE_P08_MONSANTO_CUSTOMER_NO' or idn.issued_by ='YDE_CDIS_P08_MON_CUSTOMER_NO'))
       )
       and ifnull(acc.gr_id,1)<>ifnull(acc1.gr_id,2)
       inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC"  pf on pf.id=acc.id 
       inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC"  pf1 on pf1.id=acc1.id 
       inner join ui_pointer ui on ui.module='MATCH_REVIEW' and ui.is_current='Y' 
       inner join delta_match_review rev on acc.id=rev.acc_con_id and rev.job_id=ui.job_id and rev.review_status='P' and rev.is_current='Y' and ui.job_id = rev.job_id
       inner join delta_match_review rev1 on acc1.id=rev1.acc_con_id and rev1.job_id=ui.job_id and rev1.is_current='Y'
       and rev.group_number=rev1.group_number and rev1.entity_type=rev.entity_type
       inner join (
             select distinct rev.job_id,group_number,rev.entity_type from delta_match_review rev inner join delta_udm_acc_con acc on acc.id=rev.acc_con_id
             and rev.review_status='P' and rev.is_current='Y' and rev.group_number is not null
             inner join ui_pointer ui on ui.module='MATCH_REVIEW' and ui.is_current='Y'  and ui.job_id = rev.job_id
            and (rev.job_id,group_number,rev.entity_type) in 
            (
            	select distinct rev.job_id,group_number,rev.entity_type--,ifnull(a1.gr_id,0)
				 from delta_match_review rev inner join delta_udm_acc_con acc on acc.id=rev.acc_con_id
	             and rev.review_status='P' and rev.is_current='Y' and rev.group_number is not null 
	             inner join ui_pointer ui on ui.module='MATCH_REVIEW' and ui.is_current='Y' and ui.job_id = rev.job_id
	             left join  (select gr_id from cdis_core.udm_key_map where gr_id is not null group by gr_id having count(*) > 2 ) a1 on a1.gr_id=acc.gr_id
	             group by rev.job_id,group_number,rev.entity_type
	             having count(distinct a1.gr_id) <2
            )
                
       ) scope
       on scope.group_number=rev.group_number and scope.entity_type=rev.entity_type and scope.job_id=rev.job_id
       inner join (
             select distinct rev.job_id,group_number,rev.entity_type from delta_match_review rev inner join delta_udm_acc_con acc on acc.id=rev.acc_con_id
             and rev.review_status='P' and rev.is_current='Y' and rev.group_number is not null
             inner join ui_pointer ui on ui.module='MATCH_REVIEW' and ui.is_current='Y' and ui.job_id = rev.job_id
             group by rev.job_id,group_number,rev.entity_type having count(distinct acc.country_code)=1) 
       country on country.job_id=rev.job_id and country.group_number=rev.group_number and country.group_number=rev.group_number
       where (pf.in_revcon='Y' )
       group by rev.entity_type,rev.group_number,acc.country_code
       
   
) lepsi
inner join ui_pointer ui on ui.module='MATCH_REVIEW' and ui.is_current='Y' 
inner join delta_match_review rev 
on lepsi.group_number =rev.group_number and rev.job_id=ui.job_id 
and rev.review_status='P' and rev.is_current='Y' and ui.job_id = rev.job_id 
and lepsi.entity_type = rev.entity_type
inner join cdis_core.udm_key_map ukm
on rev.acc_con_id = ukm.acc_con_id
where lepsi.min_Score = 100
 ) 	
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