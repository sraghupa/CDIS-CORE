CREATE PROCEDURE CDIS_CORE.CDIS2_MATCH_EXPLAINER_GROUP (IN p_type NVARCHAR(25),p_entity_type NVARCHAR (25),p_job_id NVARCHAR(255),p_group_number decimal(34,0))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

delete from tt_proc_cdis2_match_explainer;
delete from tt_proc_match_explainer_group;

IF :p_type='Match review' and ifnull(:p_group_number,0)>0
THEN

	IF :p_job_id='Current' then
	
		insert into tt_proc_cdis2_match_explainer select distinct acc_con_id,job_id from delta_match_review where job_id in (select distinct job_id from ui_pointer where module='MATCH_REVIEW' and is_current='Y')
		and group_number=p_group_number and entity_type=:p_entity_type;
	
	ELSE 
			
		insert into tt_proc_cdis2_match_explainer select distinct acc_con_id,job_id from delta_match_review where job_id = :p_job_id
		and group_number=:p_group_number and entity_type=:p_entity_type;
		
	END IF;
	
	ELSE IF :p_type='GR_ID' and ifnull(:p_group_number,0)>0
	THEN
				
		insert into tt_proc_cdis2_match_explainer select distinct acc_con_id,NULL from udm_key_map where gr_id= :p_group_number;
	
	
	ELSE 
	
		select 'Incorrect input parameters. Please read to documentation and try again :)' from dummy;
		
	
	END IF;
END IF;


-- gathering the info

insert into tt_proc_match_explainer_group
select a.match_level,executed_by as match_info,
a.acc_con_id1,a.acc_con_id2,match_score,
case when threshold is not null then 'Match score ' ||to_varchar(match_score)|| ' above auto close threshold, thus increased to 100 in UI & DELTA_MATCH_REVIEW' else NULL end as additional_info,
ifnull(u.s_org_name,'')||ifnull(u.s_pers_name,'') as name_1,ifnull(u1.s_org_name,'')||ifnull(u1.s_pers_name,'') as name_2, earliest_match,most_recent_match from (

-- UI merge
select distinct ui.acc_con_id as acc_con_id1,ui1.acc_con_id as acc_con_id2,'Check table UI_MATCH_REVIEW for details' as executed_by,'Merged by Data Steward' as match_level,10000 as match_score,to_varchar(min(ui.modified_at)) as earliest_match,to_varchar(max(ui.modified_at)) as most_recent_match
from ui_match_review ui
inner join ui_match_review ui1
on ui1.job_id=ui.job_id
and ui.gr_id=ui1.gr_id 
and ui.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and ui.gr_id<>ui.acc_con_id
and ui1.gr_id<>ui1.acc_con_id and ui.acc_con_id<ui1.acc_con_id
and ui1.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
group by ui.acc_con_id,ui1.acc_con_id

union

-- existing cdis group
-- this part gets ignored if we want to check an existing GR_ID - of course they are already in the same GR_ID in that case, duh
select distinct km.acc_con_id as acc_con_id1,km1.acc_con_id as acc_con_id2,NULL,'Already in same CDIS group' as match_level,1000 as match_score,NULL,NULL
from udm_key_map km
inner join udm_key_map km1
on km.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer where job_id is not null)
and km1.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer where job_id is not null)
and ifnull(km1.gr_id,-1)=ifnull(km.gr_id,-3) and km.acc_con_id<km1.acc_con_id

union

-- ext key for two records

select distinct acc_con_id1,acc_con_id2,match_info,match_level,match_score, min(job_id) as earliest_match,max(job_id) as most_recent_match from (
	select distinct res1.acc_con_id as acc_con_id1,res2.acc_con_id as acc_con_id2,
	case when res1.match_info is not null then 'Type of key: '||res1.match_info||'       Key value: ' ||res1.break_key else 'Type of key: '||substr_before(substr_after(res1.match_level,': '),'->')||'       Key value: '||substr_after(res1.match_level,'=') end as match_info,
	case when res1.match_level like 'ExtKey:%' then 'ExternalKey' else res1.match_level end as match_level,
	101 as match_score,res1.job_id
	from delta_match_strategy_res res1
	inner join delta_match_strategy_res res2 on res1.job_id=res2.job_id and res1.acc_con_id <>res2.acc_con_id
	and res1.entity_type=res2.entity_type and ifnull(res1.group_number,-1)=ifnull(res2.group_number,-2) and res1.match_level=res2.match_level
	and (res1.match_level='ExternalKey' or res1.match_level like 'ExtKey%')
	and res1.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
	and res2.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
	and res1.acc_con_id<res2.acc_con_id
)
group by acc_con_id1,acc_con_id2,match_info,match_level,match_score

union

-- name address

select distinct res1.acc_con_id as acc_con_id1,res2.acc_con_id as acc_con_id2,res1.break_key,res1.match_level,mini.match_score,min(res1.job_id) as earliest_match, max(res1.job_id) as most_recent_match
from delta_match_strategy_res res1
inner join delta_match_strategy_res res2 on res1.job_id=res2.job_id and res1.acc_con_id <>res2.acc_con_id
and res1.entity_type=res2.entity_type and ifnull(res1.group_number,-1)=ifnull(res2.group_number,-2) and res1.match_level=res2.match_level
and res1.match_level in ('NameAddress','NameAddress_CS')
and res1.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res2.acc_con_id in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res1.acc_con_id<res2.acc_con_id
inner join (
	select distinct job_id,entity_type,group_number,match_level,min(match_score) as match_score 
	from delta_match_strategy_res where match_level in ('NameAddress','NameAddress_CS') 
	group by job_id,entity_type,match_level,group_number
) mini
on mini.job_id=res1.job_id and mini.entity_type=res1.entity_type and mini.match_level=res1.match_level and mini.group_number=res1.group_number
group by res1.acc_con_id,res2.acc_con_id,res1.break_key,res1.match_level,mini.match_score

union

-- contact detail

select distinct res1.acc_con_id,res2.acc_con_id,res1.break_key as matching_email,res1.match_level,100 as match_score,min(res1.job_id) as earliest_match, max(res1.job_id) as most_recent_match
from delta_match_strategy_res res1
inner join delta_match_strategy_res res2 on res1.job_id=res2.job_id and res1.acc_con_id <>res2.acc_con_id
and res1.entity_type=res2.entity_type and res1.entity_type='CONTACT' and ifnull(res1.group_number,-1)=ifnull(res2.group_number,-2) and res1.match_level=res2.match_level
and res1.match_level like 'ContactDetail%'
and res1.acc_con_id  in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res2.acc_con_id  in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res1.acc_con_id<res2.acc_con_id
inner join (
	select distinct job_id,entity_type,match_level,min(match_score) as match_score 
	from delta_match_strategy_res where match_level like 'ContactDetail%' 
	group by job_id,entity_type,match_level
) mini
on mini.job_id=res1.job_id and mini.entity_type=res1.entity_type and mini.match_level=res1.match_level
group by res1.acc_con_id,res2.acc_con_id,res1.break_key,res1.match_level

union

-- hierarchy

select distinct res1.acc_con_id as acc_con_id1,res2.acc_con_id as acc_con_id2,res1.match_info,'Hierarchy match' as match_level,100 as match_score,min(res1.job_id) as earliest_match, max(res1.job_id) as most_recent_match
from delta_match_strategy_res res1
inner join delta_match_strategy_res res2 on res1.job_id=res2.job_id and res1.acc_con_id <>res2.acc_con_id
and res1.entity_type=res2.entity_type and res1.entity_type='ACCOUNT' and ifnull(res1.group_number,-1)=ifnull(res2.group_number,-2) and res1.match_level=res2.match_level
and res1.match_level like 'HR%'
and res1.acc_con_id  in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res2.acc_con_id  in (select distinct acc_con_id from tt_proc_cdis2_match_explainer)
and res1.acc_con_id<res2.acc_con_id
group by res1.acc_con_id,res2.acc_con_id,res1.break_key,res1.match_info
) a
inner join udm_acc_con acc on acc.id=acc_con_id1 and acc.source_system <>'CDIS'			-- exclude CDIS records from results
inner join udm_acc_con acc1 on acc1.id=acc_con_id2 and acc1.source_system <>'CDIS'  
inner join delta_udm_acc_con u on u.id=acc_con_id1
inner join delta_udm_acc_con u1 on u1.id=acc_con_id2
left join u_match_threshold thres on a.match_score<100 and u.country_code=thres.country_code and thres.country_code=u1.country_code and thres.entity_type=u.entity_type and thres.match_level=a.match_level and thres.threshold<=a.match_score
;

select * from tt_proc_match_explainer_group 
order by 1;

END;