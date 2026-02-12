create procedure cdis_core.CDIS2_MATCH_REVIEWS_INTERNATIONAL (in p_country_code nvarchar(2))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

-- this procedure gives you a list of all current manual match review groups that contain records from two different (ACC_CON) country codes
-- call the procedure with a specific single country code to get all such groups that involve records from the given country
-- call the procedure with blank input ('') to just get all international match reviews

		select * from (
		select distinct group_number,job_id,entity_type,count(distinct country_code) as count_country,
		case when count(distinct country_code) >1 then 'Multiple countries in review group' else 'One country in review group' end as info,
		string_agg(country_code,' / ') as countries
		from (
			select distinct rev.group_number,rev.job_id,rev.entity_type,acc.country_code
			from CDIS_CORE.delta_match_review rev
			inner join CDIS_CORE.udm_acc_con acc on acc.id=rev.acc_con_id
			and rev.job_id in (select distinct job_id from CDIS_CORE.ui_pointer where module='MATCH_REVIEW' and is_current='Y') -- job id for current match reviews
			and rev.review_status='P'  -- pending, i.e. manual review cases
			and rev.is_current='Y'
	
		)
		group by group_number,job_id,entity_type having count(distinct country_code)>1
		order by 4 desc
	) where countries like '%'||:p_country_code||'%';
	
	
END;