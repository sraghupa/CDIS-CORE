create procedure cdis_core.cdis2_match_review_stats_c360 (in p_country_code nvarchar(2))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

select distinct entity_type,min_score, count(distinct group_number)  as c from (
	select distinct entity_type,group_number, min(match_score) as min_score
	from cdis_core.delta_match_review
	where  job_id=(select distinct job_id from cdis_core.ui_pointer where module='MATCH_REVIEW' and is_current='Y')
	and review_status='P' and is_current='Y'
	and 
	(acc_con_id in (select distinct id from cdis_core.udm_acc_con where country_code=:p_country_code)
	or
	(address_id is not null and address_id in (select distinct id from cdis_core.udm_addresses where country_code=:p_country_code ) 
	))
	and (group_number,entity_type)  in
	(  -- only include C360 review groups
		select mr.group_number,mr.entity_type
			from cdis_core.delta_match_review mr                                                    
     		inner join cdis_core.view_delta_udm_acc_con acc on mr.acc_con_id=acc.id                                   
     		where is_current = 'Y'                                  
     		and mr.job_id 
     		in (select job_id 
     			from cdis_core.UI_Pointer 
     			where is_current = 'Y' 
     			and module = 'MATCH_REVIEW')
     		and mr.group_number is not null	
     		and acc.source_system like 'C360%'
	)    
	group by group_number,entity_type
)
group by entity_type,min_score
order by 1,2 desc;

end;