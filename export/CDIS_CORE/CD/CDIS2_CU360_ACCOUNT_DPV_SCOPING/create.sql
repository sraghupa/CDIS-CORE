CREATE PROCEDURE CDIS2_CU360_ACCOUNT_DPV_SCOPING()
LANGUAGE SQLSCRIPT
AS
BEGIN 


---truncate account scoping tables
 truncate table "CDIS_CORE"."S_DPV_C360";
 truncate table "CDIS_CORE"."DT_C360_NON_SCOPE_ACC_GROUPS";  
  

 ---loading data for matching groups
INSERT INTO CDIS_CORE.DT_C360_NON_SCOPE_ACC_GROUPS
SELECT DISTINCT GR_ID FROM CDIS_CORE.UDM_KEY_MAP 
where GR_ID IS NOT NULL AND  ACC_CON_ID IN 
(SELECT ID FROM "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC"--('PLACEHOLDER' = ('$$p_timestamp$$','''" +  TalendDate.formatDate("yyyy-MM-dd HH:mm:ss.SSS", (Date)globalMap.get("currentDate"))  +"''')) 
 WHERE (IN_UDCCON = 'Y' OR IN_TBFCON = 'Y' OR IN_GRCCON = 'Y'));
 
 
 
-- Get the groups that have only active process flags and are in scope for this run
INSERT INTO CDIS_CORE.S_DPV_C360
select  distinct flag.id as GR_ID,'Y'  
FROM "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" FLAG --('PLACEHOLDER' = ('$$p_timestamp$$','''" +  TalendDate.formatDate("yyyy-MM-dd HH:mm:ss.SSS", (Date)globalMap.get("currentDate"))  +"''')) flag 
INNER JOIN CDIS_CORE.UDM_KEY_MAP kmap
on flag.id = kmap.gr_id
inner join CDIS_CORE.UDM_ACC_CON acc
on kmap.acc_con_id = acc.id
inner join CDIS_CORE.U_DPV_SYSTEMS sys
on ((sys.source_system = acc.source_system and sys.consumer = 'C360'and sys.enabled = 'Y' and acc.entity_type = 'ACCOUNT')
or (acc.source_system = 'CDIS' and kmap.gr_id in(select distinct gr_id from CDIS_CORE.C360_DPV_GROUP_HISTORY where HAS_C360 = 'Y')))
inner join CDIS_CORE.U_DPV_COUNTRIES cnt
on cnt.country_code = acc.country_code 
where flag.IN_360ACC = 'Y'
and flag.IN_CSMCON = 'N'
and cnt.consumer = 'C360'
and cnt.enabled = 'Y'
AND flag.id NOT IN
(select DISTINCT gr_id from CDIS_CORE.DT_C360_NON_SCOPE_ACC_GROUPS) 
MINUS 
select distinct kmap.gr_id,'Y' 
FROM CDIS_CORE.UDM_KEY_MAP kmap
inner join CDIS_CORE.UDM_ACC_CON acc
on kmap.acc_con_id = acc.id
inner join CDIS_CORE.U_C360_DPV_SYSTEM_CONFIG sys
on (sys.source_system = acc.source_system and sys.consumer = 'C360' and sys.source_enabled = 'Y' and sys.entity_type = 'ACCOUNT' 
and sys.country_code = acc.country_code
and sys.country_enabled = 'Y' and (sys.source_onhold = 'Y' or sys.country_onhold = 'Y'));

 
--Set flags to 'N' for empty or lost C360 groups in scope
update CDIS_CORE.S_DPV_C360
set HAS_C360 = 'N' 
where gr_id in 
(select gr_id
	from CDIS_CORE.S_DPV_C360
	where HAS_C360 = 'Y' 
	and gr_id not in
		(
		select distinct ifnull(kmap.gr_id, 0) 
		from CDIS_CORE.UDM_ACC_CON acc
		inner join CDIS_CORE.UDM_KEY_MAP kmap
		on kmap.acc_con_id = acc.id
		where (acc.source_system in (select distinct source_system from CDIS_CORE.U_DPV_SYSTEMS 
		WHERE CONSUMER = 'C360' AND ENABLED = 'Y' )) and acc.entity_type = 'ACCOUNT')) ;

--Call procedure for newly flag data
--call CDIS2_SCOPING_C360_SUBGROUP(200000); 
 
 
 ---FOR CI DPV JOB
--truncate C360_CI_PROCESSING_ACCOUNT WHERE SENT_AT = 'Y'
--and DAYS_BETWEEN(INSERTED_AT, CURRENT_TIMESTAMP) > " + context.CI_retentionDays
--truncate C360_CI_CDIS_RELATED_ACCOUNTS
--truncate C360_CI_DETAILS_ACCOUNT
--truncate C360_CI_ADDRESSES_ACCOUNT
--truncate C360_CI_COMMUNICATORS_ACCOUNT





END;