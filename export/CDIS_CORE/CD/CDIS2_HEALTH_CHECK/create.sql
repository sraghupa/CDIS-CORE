Create Procedure CDIS_CORE.CDIS2_HEALTH_CHECK(in JOB_ID NVARCHAR(50))
LANGUAGE SQLSCRIPT
AS
BEGIN 

--declare JOB_ID Nvarchar(50);

--delete from CDIS_CORE.CDIS2_HC_GET_RESULT;
--delete from CDIS_CORE.CDIS2_HC_FLAG_RESULT;
----------------------------------------------------------Rule_01: Groups with multiple entity types-------------------------------------------------------------------------------------

insert into cdis_core.CDIS2_HC_GET_RESULT 
	(select :JOB_ID,'ACC_CON_UDC' as ENTITY_TYPE, count(distinct gr_id) as COUNT,'RULE_01' as RULE_ID,'Groups with multiple entity types' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
	from udm_key_map
	where gr_id in
		(select distinct gr_id--,count(distinct entity_type_udc)
		from udm_key_map km
		inner join udm_perma_map pm on km.perma_match_id=pm.perma_match_id
		where entity_type_udc is not null and entity_type_score=1 and gr_id is not null
		group by gr_id having count(distinct entity_type_udc)>1)
);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
	(select distinct gr_id,pm.acc_con_id as ID,acc1.source_system,acc1.source_system_lk,:JOB_ID,'Rule_01' as FAILED_RULE,'Groups with multiple entity types'  as CHECK, current_timestamp as MODIFIED_AT
	from udm_key_map km
	inner join acc_con_udc acc on km.acc_con_id=acc.id
	inner join udm_perma_map pm on km.perma_match_id=pm.perma_match_id
 	inner join udm_acc_con acc1 on acc.id=acc1.id
	where entity_type_udc is not null and entity_type_score=1
	and gr_id in (
		select distinct gr_id
		from udm_key_map km
		inner join udm_perma_map pm on km.perma_match_id=pm.perma_match_id
		where entity_type_udc is not null and entity_type_score=1
		group by gr_id having count(distinct entity_type_udc)>1)		 
	order by 1);
	
----------------------------------------------------------Rule_02: Records without entity type udc but not in eascon----------------------------------------------------------------------
--Remark -->use case function to distinguish between 'ACCOUNT','CONTACT','UNASSIGNED' as ENTITY_TYPE under GET_RESULT table

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID, 'ACC_CON_UDC' as ENTITY_TYPE, count(distinct id) as COUNT,'RULE_02' as RULE_ID,'Records without ENTITY_TYPE_UDC but not IN_EASCON' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_acc_con where id in 
	(select distinct acc_con_id
	from udm_perma_map
	where (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED')
	and acc_con_id not in (
					SELECT ID AS ACC_CON_ID FROM 
					"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_EASCON='Y')
	)
	and (source_system like 'PMD%' or source_system  like 'P08%')
	;
	--group by id;
	

	
Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
	(select distinct null,udm.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'Rule_02' as FAILED_RULE, 'Records without ENTITY_TYPE_UDC but not IN_EASCON' as CHECK, current_timestamp as MODIFIED_AT 
	from udm_perma_map pm
	inner join udm_acc_con udm on pm.acc_con_id=udm.id
	where (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED')
	and udm.id not in (
		SELECT ID AS ACC_CON_ID FROM 
		"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_EASCON='Y') 
	and (udm.source_system like 'PMD%' or udm.source_system  like 'P08%')
	order by ID);
		
		
		
----------------------------------------------------------Rule_03: Records with wrong ENTITY_TYPE_UDC----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID, 'ACC_CON_UDC' as ENTITY_TYPE, count(distinct acc_con_id) as COUNT,'RULE_03' as RULE_ID,'Records with wrong ENTITY_TYPE_UDC' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from udm_perma_map where acc_con_id in 
	(select distinct acc_con_ID from udm_perma_map where (entity_type_udc not in ('ACCOUNT','CONTACT','UNASSIGNED') or entity_type_udc is null));

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
(select distinct km.gr_id,pm.acc_con_id,udm.source_system,udm.source_system_lk,:JOB_ID,'Rule_03' as FAILED_RULE, 'Records with wrong ENTITY_TYPE_UDC' as CHECK, current_timestamp as MODIFIED_AT 
from udm_perma_map pm
inner join udm_acc_con udm on udm.id=pm.acc_con_id
inner join udm_key_map km on pm.acc_con_id=km.acc_con_id
where  (entity_type_udc not in ('ACCOUNT','CONTACT','UNASSIGNED') or entity_type_udc is null));


----------------------------------------------------------Rule_04: Records with invalid HCX_TYPE----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID, 'UDM_CDIS_GROUP' as ENTITY_TYPE, count(distinct gr_id) as COUNT,'RULE_04' as RULE_ID,'Records with invalid HCX_TYPE' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from UDM_CDIS_GROUP where attribute='HCX_TYPE'
and value not in ('HCO','HCP','NON-HCX','NA','UNASSIGNED','NON-HCX');

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
(select distinct CG.gr_id,udm.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'Rule_04' as FAILED_RULE, 'Records with invalid HCX_TYPE' as CHECK, current_timestamp as MODIFIED_AT 
from UDM_CDIS_GROUP cg
inner join udm_acc_con udm on cg.gr_id=udm.id  where cg.attribute='HCX_TYPE'
and cg.value not in ('HCO','HCP','NON-HCX','NA','UNASSIGNED','NON-HCX'));


----------------------------------------------------------Rule_05: Records without GR_ID but not IN_STRATCON/IN_MATCON review----------------------------------------------------------------------


Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID, 'UDM_CDIS_GROUP' as ENTITY_TYPE, count(distinct id) as COUNT,'RULE_05' as RULE_ID,'Records without GR_ID but not IN_STRAT/MATCON' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_acc_con where id in 
(
select distinct acc.id from
udm_acc_con acc left join
udm_key_map km on acc.id=km.acc_con_id
where acc.source_system not in ('CDIS') and km.gr_id is null
and acc.id not in (
	SELECT ID  FROM 
	"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE (IN_STRATCON='Y' or IN_REVCON='Y' or IN_MATCON='Y' )
)
and acc.id not in (
	select acc_con_id from delta_match_review where review_status='P' 
	and job_id in (
	select job_id from ui_pointer where module='MATCH_REVIEW' and is_current='Y'
	)
)
);

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
(select distinct km.GR_id,udm.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'RULE_05' as RULE_ID,'Records without GR_ID but not IN_STRAT/MATCON' as CHECK, current_timestamp as MODIFIED_AT
from udm_acc_con udm left join
udm_key_map km on udm.id=km.acc_con_id
where udm.source_system not in ('CDIS') and km.gr_id is null
and udm.id not in (
	SELECT ID  FROM 
	"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE (IN_STRATCON='Y' or IN_REVCON='Y' or IN_MATCON='Y' )
)
and udm.id not in (
	select acc_con_id from delta_match_review where review_status='P' 
	and job_id in (
	select job_id from ui_pointer where module='MATCH_REVIEW' and is_current='Y'
	)
)
);

----------------------------------------------------------Rule_06: CDIS records with acc_con_id<>gr_id----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
(select :JOB_ID, 'UDM_ACC_CON' as ENTITY_TYPE, count(distinct id) as COUNT,'RULE_06' as RULE_ID,'CDIS records with acc_con_id<>gr_id' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from udm_acc_con where id in 
(
select distinct acc.ID from udm_acc_con acc
inner join udm_key_map u on acc.id=u.acc_con_id
where acc.source_system='CDIS' and u.gr_id <>u.acc_con_id));

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
(select distinct u.GR_id,udm.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'RULE_06' as RULE_ID,'CDIS records with acc_con_id<>gr_id' as CHECK, current_timestamp as MODIFIED_AT
from udm_acc_con udm
inner join udm_key_map u on udm.id=u.acc_con_id
where udm.source_system='CDIS' and u.gr_id <>udm.id);


----------------------------------------------------------Rule_07: Groups with multiple CDIS records----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
(select :JOB_ID, 'UDM_KEY_MAP' as ENTITY_TYPE, count(distinct gr_id) as COUNT,'RULE_07' as RULE_ID,'Groups with multiple CDIS records' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from udm_key_map where gr_id in 
(select distinct km.gr_id--,count(distinct acc.id)
from udm_acc_con acc
inner join udm_key_map km on km.acc_con_id=acc.id
and acc.source_system='CDIS' and gr_id is not null
group by gr_id having count(distinct acc.id)>1));

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
	(select distinct u.GR_id,udm.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'RULE_07' as RULE_ID,'Groups with multiple CDIS records' as CHECK, current_timestamp as MODIFIED_AT
	from udm_key_map u
	inner join udm_acc_con udm on u.acc_con_id=udm.id
	and udm.source_system='CDIS' and u.gr_id is not null
	group by u.gr_id,udm.ID,udm.source_system,udm.source_system_lk having count(distinct udm.id)>1);



----------------------------------------------------------Rule_08: Groups without CSM picks and IN_CSMCON=N----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
(select :JOB_ID, 'UDM_KEY_MAP' as ENTITY_TYPE, count(distinct gr_id) as COUNT,'RULE_08' as RULE_ID,'Groups without CSM picks and IN_CSMCON=N' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_key_map km where gr_id in 
(select distinct km.gr_id
from udm_key_map km
inner join udm_acc_con acc on km.gr_id=acc.id and km.gr_id is not null
left join delta_udm_content_specific_master csm on km.gr_id=csm.gr_id
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f on f.id=km.gr_id 
where csm.id is null
and f.in_csmcon='N'));

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
	(select distinct km.GR_id,acc.ID,acc.source_system,acc.source_system_lk,:JOB_ID,'RULE_08' as RULE_ID,'Groups without CSM picks and IN_CSMCON=N' as CHECK, current_timestamp as MODIFIED_AT
	from udm_key_map km
	inner join udm_acc_con acc on km.gr_id=acc.id and km.gr_id is not null
	left join delta_udm_content_specific_master csm on km.gr_id=csm.gr_id
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f on f.id=km.gr_id 
	where csm.id is null and f.in_csmcon='N');



----------------------------------------------------------Rule_09: Pending match reviews with multiple entity types----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,'DELTA_MATCH_REVIEW' as entity_type,count(*) as count, 
'RULE_09' as RULE_ID,'Match reviews with multiple entity types' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from (
select distinct group_number,entity_type,job_id
from delta_match_review r inner join acc_con_udc u on r.acc_con_id=u.id
	where review_status='P' 
	and (group_number,entity_type,job_id) in (
select distinct group_number,entity_type,job_id from delta_match_review r inner join udm_perma_map pm on r.acc_con_id=pm.acc_con_id
	where review_status='P' 
	and r.job_id in (
	select job_id from ui_pointer where module='MATCH_REVIEW' and is_current='Y')
	group by group_number,entity_type,job_id having count(distinct entity_type_udc)>1
)
);

 
----------------------------------------------------------Rule_10: Non PMD/P08 records in EAS review ----------------------------------------------------------------------



-- CRM records in EAS review

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'ACC_CON_UDC' as entity_type,count(*) as count, 
'RULE_10' as RULE_ID,'Non PMD/P08 records in EAS review' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from cdis_core.udm_perma_map pm inner join cdis_core.udm_acc_con a on a.id=pm.acc_con_id
where  (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED' or entity_type_udc not in ('ACCOUNT','CONTACT'))
and (source_system not like 'PMD%' and source_system not like 'P08%');




Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct null,a.id,null,null,:JOB_ID,
'RULE_10' as FAILED_RULE,'Non PMD/P08 records in EAS review' as CHECK, current_timestamp as MODIFIED_AT
from cdis_core.udm_perma_map pm inner join cdis_core.udm_acc_con a on a.id=pm.acc_con_id
where  (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED' or entity_type_udc not in ('ACCOUNT','CONTACT'))
and (source_system not like 'PMD%' and source_system not like 'P08%');


----------------------------------------------------------Rule_11: gr id without hcx type but not in hcxcon/in_hcxrvw ----------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,'UDM_CDIS_GROUP' as entity_type,count(*) as count, 
'RULE_11' as RULE_ID,'GR_ID without HCX type but not IN_HCXCON/HCXRVW' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f
left join cdis_core.udm_cdis_group cd on f.id=cd.gr_id
and attribute='HCX_TYPE' and (in_hcxcon='N' and in_hcxrvw='N')
where (value = 'UNASSIGNED' or cd.gr_id is null)
and gr_id in (select distinct gr_id from cdis_core.delta_udm_acc_con group by gr_id having count(distinct id)>1);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct f.id,null,null,null,:JOB_ID,
'Rule_11' as FAILED_RULE, 'GR_ID without HCX type but not IN_HCXCON/HCXRVW' as CHECK , current_timestamp as MODIFIED_AT
from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f
left join cdis_core.udm_cdis_group cd on f.id=cd.gr_id
and attribute='HCX_TYPE' and (in_hcxcon='N' and in_hcxrvw='N')
where (value = 'UNASSIGNED' or cd.gr_id is null)
and gr_id in (select distinct gr_id from cdis_core.delta_udm_acc_con group by gr_id having count(distinct id)>1);



----------------------------------------------------------Rule_12: empty groups not marked as deleted ----------------------------------------------------------------------


Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'UDM_ACC_CON' as entity_type,count(*) as count, 
'RULE_12' as RULE_ID,'Empty groups not marked as deleted' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from udm_acc_con where source_system='CDIS' 
and id in (
select distinct gr_id from udm_key_map
group by gr_id having count(distinct acc_con_id)=1
) and is_deleted='N';


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct gr_id,id,source_system,null,:JOB_ID,
'RULE_12' as FAILED_RULE,'Empty groups not marked as deleted' as CHECK, current_timestamp as MODIFIED_AT
from delta_udm_acc_con where source_system='CDIS' 
and id in (
select distinct gr_id from udm_key_map
group by gr_id having count(distinct acc_con_id)=1
) and is_deleted='N';



----------------------------------------------------------Rule_13: Deleted CDIS records with active subordinates ----------------------------------------------------------------------



-- deleted CDIS records with active subordinates

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'UDM_ACC_CON' as entity_type,count(distinct gr_id) as count, 
'RULE_13' as RULE_ID,'Deleted CDIS records with active subordinates' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
	from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id
	where gr_id in (
	select k.gr_id 
	from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id and acc.source_system<>'CDIS'
	and is_deleted='N'
	inner join udm_acc_con acc1 on acc1.id=k.gr_id
	where acc1.is_deleted='Y'
);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct gr_id,null,null,null,:JOB_ID,
'RULE_13' as failed_rule,'Deleted CDIS records with active subordinates' as CHECK, current_timestamp as MODIFIED_AT
	from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id
	where gr_id in (
	select k.gr_id 
	from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id and acc.source_system<>'CDIS'
	and is_deleted='N'
	inner join udm_acc_con acc1 on acc1.id=k.gr_id
	where acc1.is_deleted='Y'
);



----------------------------------------------------------Rule_14: CDIS records without GR_ID ----------------------------------------------------------------------



Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'UDM_KEY_MAP' as entity_type,count(distinct acc_con_id) as count, 
'RULE_14' as RULE_ID,'CDIS records without GR_ID' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution
from udm_acc_con acc
inner join udm_key_map u on acc.id=u.acc_con_id
where acc.source_system='CDIS' and u.gr_id is null;


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct null,acc_con_id,acc.source_system,null,:JOB_ID,
'RULE_14' as failed_rule,'CDIS records without GR_ID' as CHECK, current_timestamp as MODIFIED_AT
from udm_acc_con acc
inner join udm_key_map u on acc.id=u.acc_con_id
where acc.source_system='CDIS' and u.gr_id is null;



----------------------------------------------------------Rule_15: ACC_CON records without _udc entries but no cleansing flag  ----------------------------------------------------------------------



Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'ACC_CON_UDC' as entity_type,count(*) as count, 
'RULE_15' as RULE_ID,'Uncleansed ACC_CON records' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_acc_con acc left join acc_con_udc u
on acc.id=u.id
where u.id is null and acc.source_system not in ('CDIS','GUMS')
and acc.id not in (
SELECT ID AS ACC_CON_ID FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_UDCCON='Y'
);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct null,acc.id,acc.source_system,acc.source_system_lk,:JOB_ID,
'RULE_15' as failed_rule,'Uncleansed ACC_CON records' as CHECK, current_timestamp as MODIFIED_AT
from udm_acc_con acc left join acc_con_udc u
on acc.id=u.id
where u.id is null and acc.source_system not in ('CDIS','GUMS')
and acc.id not in (
SELECT ID AS ACC_CON_ID FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_UDCCON='Y'
);




----------------------------------------------------------Rule_16: ADDR records without _udc entries but no cleansing flag   ----------------------------------------------------------------------


Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'ADDRESSES_UDC' as entity_type,count(distinct acc.id) as count, 
'RULE_16' as RULE_ID,'Uncleansed ADDR records' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_addresses acc left join addresses_udc u
on acc.id=u.address_id
where u.address_id is null and acc.source_system<>'CDIS'
and acc.id not in (
SELECT ID  FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ADD" WHERE IN_GACCON='Y'
);

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct null,acc.id,acc.source_system,null,:JOB_ID,
'RULE_16' as failed_rule,'Uncleansed ADDR records' as CHECK, current_timestamp as MODIFIED_AT
from udm_addresses acc left join addresses_udc u
on acc.id=u.address_id
where u.address_id is null and acc.source_system<>'CDIS'
and acc.id not in (
SELECT ID  FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ADD" WHERE IN_GACCON='Y'
);


----------------------------------------------------------Rule_17: CONDET records without _udc entries but no cleansing flag   ----------------------------------------------------------------------



Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,
'CONTACT_DETAILS_UDC' as entity_type,count(distinct acc.id) as count, 
'RULE_17' as RULE_ID,'Uncleansed CONDET records' as CHECK, current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from udm_contact_details acc left join contact_details_udc u
on acc.id=u.contact_details_id
where u.contact_details_id is null and acc.source_system<>'CDIS'
and acc.id not in (
SELECT ID  FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CONDET" WHERE IN_CDCCON='Y'
);

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct null,acc.id,acc.source_system,null,:JOB_ID,
'RULE_17' as FAILED_RULE,'Uncleansed CONDET records'  as CHECK, current_timestamp as MODIFIED_AT
from udm_contact_details acc left join contact_details_udc u
on acc.id=u.contact_details_id
where u.contact_details_id is null and acc.source_system<>'CDIS'
and acc.id not in (
SELECT ID  FROM 
"_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CONDET" WHERE IN_CDCCON='Y'
);




----------------------------------------------------------Rule_18: Unimported ARIBA key in STAGE   ----------------------------------------------------------------------



insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select distinct :JOB_ID,'DELTA_PMD_LFA1_EXTERNAL_KEY',count(distinct st.source_id),'RULE_18' as RULE_ID,'Unimported ARIBA key in STAGE' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution
 from cdis_stage.DELTA_PMD_LFA1_EXTERNAL_KEY st 
left join udm_id_numbers idn on idn.source_system_lk=st.source_id
and idn.id_number=st.external_key and idn.issued_by=st.issued_by
and idn.source_system='PMD-SUPPLIER'
left join udm_acc_con acc on acc.source_system_lk=st.source_id and acc.source_system='PMD-SUPPLIER'
where st.issued_by='ARIBA' and st.external_key='Y'
and st.is_deleted='N' and sys_transfer_status='IMPORTED'
and idn.id is  null
and acc.id is not null
;

insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct NULL as gr_id,NULL,acc.source_system,st.source_id,:JOB_ID,'RULE_18'  as FAILED_RULE,'Unimported ARIBA key in STAGE' as check, current_timestamp as MODIFIED_AT
 from cdis_stage.DELTA_PMD_LFA1_EXTERNAL_KEY st 
left join udm_id_numbers idn on idn.source_system_lk=st.source_id
and idn.id_number=st.external_key and idn.issued_by=st.issued_by
and idn.source_system='PMD-SUPPLIER'
left join udm_acc_con acc on acc.source_system_lk=st.source_id and acc.source_system='PMD-SUPPLIER'
where st.issued_by='ARIBA' and st.external_key='Y'
and st.is_deleted='N' and sys_transfer_status='IMPORTED'
and idn.id is  null
and acc.id is not null
;



----------------------------------------------------------Rule_19: Incorrect Process Flags   ----------------------------------------------------------------------

insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID,'DT_PROCESS_FLAGS', count(*),'RULE_19' as RULE_ID,'Incorrect Process Flags' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution 
from cdis_core.dt_process_flags
where entity not in ('ACC_CON','ADDRESSES','CDIS_GROUP','ID_NUMBERS','RELATIONS','CONTACT_DETAILS');

insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select null as gr_id,pf.id,ac.source_system,ac.source_id,:JOB_ID, 
'RULE_19' as FAILED_RULE,'Incorrect Process Flags' as check, current_timestamp as MODIFIED_AT
from cdis_core.dt_process_flags pf
left outer join delta_udm_acc_con ac on pf.id=ac.id
where pf.entity not in ('ACC_CON','ADDRESSES','CDIS_GROUP','ID_NUMBERS','RELATIONS','CONTACT_DETAILS');



----------------------------------------------------------Rule_20: groups without CSM picks for Crystal name   ----------------------------------------------------------------------
insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID,'DELTA_UDM_CONTENT_SPECIFIC_MASTER',count(distinct acc.gr_id),'RULE_20' as RULE_ID,'Groups without CSM picks for Crystal' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution 
from delta_udm_acc_con acc
inner join delta_udm_content_specific_master csm on acc.gr_id=csm.gr_id
and acc.gr_id is not null
and csm_attr_id in (1,3)
where csm.value is null;


insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select distinct acc.gr_id,acc.ID as ID,acc.source_system,acc.source_id,:JOB_ID,
'RULE_20' as FAILED_RULE,'Groups without CSM picks for Crystal' as check, current_timestamp as MODIFIED_AT
from delta_udm_acc_con acc
inner join delta_udm_content_specific_master csm on acc.gr_id=csm.gr_id
and acc.gr_id is not null
and csm_attr_id in (1,3)
where csm.value is null
order by gr_id, source_system;
  
 
 
----------------------------------------------------------Rule_21: REF_ID or COUNTRY_CODE NULL   ----------------------------------------------------------------------

 Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select  :JOB_ID, 'ACC_CON_UDC' as ENTITY_TYPE, count(distinct id) as COUNT,'RULE_21' as RULE_ID,
'Records without Country Code' as CHECK, current_timestamp as MODIFIED_AT,'N' as automatic_resolution 
from udm_acc_con where id in 
       (select distinct id
       from udm_acc_con
       where ref_id is null
       
       and (source_system like 'PMD%' or source_system  like 'P08%')
       group by id);



Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
       (select distinct null,udc.ID,udm.source_system,udm.source_system_lk,:JOB_ID,'Rule_21' as FAILED_RULE, 'Records without country code' as CHECK, current_timestamp as MODIFIED_AT 
       from acc_con_udc udc
       inner join udm_acc_con udm on udc.id=udm.id
       where udm.country_code is null or udm.ref_id is null

       and (udm.source_system like 'PMD%' or udm.source_system  like 'P08%')
       order by ID);

 ----------------------Rule 22 --Country ID null------------------------------------------

insert into CDIS_CORE.CDIS2_HC_GET_RESULT
(select distinct :JOB_ID,
'DELTA_PMD_KNA1',count(distinct kna1.KUNNR),'RULE_22' as RULE_ID,'Unconfigured Country Code' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution
from cdis_stage.DELTA_PMD_KNA1 kna1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on kna1.land1=con.country_code
and con.source_system='PMD-CUSTOMER'
where con.source_system is null

union

select distinct :JOB_ID,'DELTA_PMD_KNA1',count(distinct kna1.KUNNR),'RULE_22' as RULE_ID,'Unconfigured Country Code' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution
from cdis_stage.DELTA_PMD_KNA1 kna1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on kna1.land1=con.country_code
and con.source_system='P08-CUSTOMER'
where con.source_system is null

union
select distinct :JOB_ID,'DELTA_PMD_LFA1',count(distinct lfa1.LIFNR),'RULE_22' as RULE_ID,'Unconfigured Country Code' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution
from cdis_stage.DELTA_PMD_LFA1 lfa1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on lfa1.land1=con.country_code
and con.source_system='PMD-SUPPLIER'
where con.source_system is null

union

select distinct :JOB_ID,'DELTA_PMD_LFA1',count(distinct lfa1.LIFNR),'RULE_22' as RULE_ID,'Unconfigured Country Code' as CHECK, current_timestamp as MODIFIED_AT ,'Y' as automatic_resolution
from cdis_stage.DELTA_PMD_LFA1 lfa1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on lfa1.land1=con.country_code
and con.source_system='P08-SUPPLIER'
where con.source_system is null);
   
Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT

(select acc.gr_id,acc.id,acc.source_system,acc.source_id,:JOB_ID, 
'RULE_22' as FAILED_RULE,'Incorrect Country Code' as check, current_timestamp as MODIFIED_AT 
from cdis_stage.DELTA_PMD_KNA1 kna1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on kna1.land1=con.country_code
and con.source_system='PMD-CUSTOMER'  inner join cdis_core.delta_udm_acc_con acc on 
kna1.KUNNR=acc.source_system_lk
where con.source_system is null
union
 select acc.gr_id,acc.id,acc.source_system,acc.source_id,:JOB_ID, 
'RULE_22' as FAILED_RULE,'Incorrect Country Code' as check, current_timestamp as MODIFIED_AT 
from cdis_stage.DELTA_PMD_KNA1 kna1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on kna1.land1=con.country_code
and con.source_system='P08-CUSTOMER'  inner join cdis_core.delta_udm_acc_con acc on 
kna1.KUNNR=acc.source_system_lk
where con.source_system is null
union
select acc.gr_id,acc.id,acc.source_system,acc.source_id,:JOB_ID, 
'RULE_22' as FAILED_RULE,'Incorrect Country Code' as check, current_timestamp as MODIFIED_AT 
from cdis_stage.DELTA_PMD_LFA1 lfa1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on lfa1.land1=con.country_code
and con.source_system='PMD-SUPPLIER'  inner join cdis_core.delta_udm_acc_con acc on 
lfa1.LIFNR=acc.source_system_lk
where con.source_system is null
 union 
 select acc.gr_id,acc.id,acc.source_system,acc.source_id,:JOB_ID, 
'RULE_22' as FAILED_RULE,'Incorrect Country Code' as check, current_timestamp as MODIFIED_AT 
from cdis_stage.DELTA_PMD_LFA1 lfa1 
left join "CDIS_CORE"."U_SYS_NONDAC_DELTA_CONFIG" con on lfa1.land1=con.country_code
and con.source_system='P08-SUPPLIER' inner join cdis_core.delta_udm_acc_con acc on 
lfa1.LIFNR=acc.source_system_lk
where con.source_system is null
);   
  


Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
(select  :JOB_ID,'ACC_CON' as ENTITY_TYPE, count(distinct acc1.id) as COUNT,'RULE23' as RULE_ID,
'Records without PERMA ID'as CHECK, 
current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from "CDIS_CORE"."U_PERMA_EXACT_CONFIG" con
inner join udm_acc_con acc1 on acc1.source_system=con.source_system
inner join udm_acc_con acc2 on acc2.source_system=con.filter_value and acc1.source_system_lk
=acc2.source_system_lk and acc1.id<>acc2.id
inner join udm_perma_map pm1 on pm1.acc_con_id=acc1.id
inner join udm_perma_map pm2 on pm2.acc_con_id=acc2.id
and (pm1.perma_match_id<>pm2.perma_match_id or pm1.entity_type_udc<>pm2.entity_type_udc)
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf1 on pf1.id=acc1.id and pf1.in_permacon='N' and pf1.in_udccon='N'
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf2 on pf2.id=acc2.id and pf2.in_permacon='N' and pf2.in_udccon='N'

union

-- U_PERMA_EXTKEY_CONFIG violations
select  :JOB_ID,'ACC_CON' as ENTITY_TYPE, count(distinct acc1.id) as COUNT,'RULE23' as RULE_ID,
'Records without PERMA ID'as CHECK, 
current_timestamp as MODIFIED_AT,'Y' as automatic_resolution
from "CDIS_CORE"."U_PERMA_EXTKEY_CONFIG" con
inner join udm_id_numbers idn1 on idn1.source_system=con.source_system and con.issued_by=idn1.issued_by and idn1.is_deleted='N'
inner join udm_acc_con acc1 on acc1.id=idn1.acc_con_id and con.country_code=acc1.country_code
inner join udm_acc_con acc2 on acc2.source_system_lk=idn1.id_number and acc1.country_code=acc2.country_code
and con.field2filter='DELTA_UDM_ACC_CON.SOURCE_SYSTEM' and acc2.source_system=filter_value
inner join udm_perma_map pm1 on pm1.acc_con_id=acc1.id
inner join udm_perma_map pm2 on pm2.acc_con_id=acc2.id
and (pm1.perma_match_id<>pm2.perma_match_id or pm1.entity_type_udc<>pm2.entity_type_udc)
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf1 on pf1.id=acc1.id and pf1.in_permacon='N' and pf1.in_udccon='N'
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf2 on pf2.id=acc2.id and pf2.in_permacon='N' and pf2.in_udccon='N'

);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
(
select distinct null,acc1.ID,acc1.source_system,acc1.source_system_lk,
:JOB_ID,'Rule_23' as FAILED_RULE, 'Records without Perma ID' as CHECK, current_timestamp as MODIFIED_AT 
from "CDIS_CORE"."U_PERMA_EXACT_CONFIG" con
inner join udm_acc_con acc1 on acc1.source_system=con.source_system
inner join udm_acc_con acc2 on acc2.source_system=con.filter_value and acc1.source_system_lk
=acc2.source_system_lk and acc1.id<>acc2.id
inner join udm_perma_map pm1 on pm1.acc_con_id=acc1.id
inner join udm_perma_map pm2 on pm2.acc_con_id=acc2.id
and (pm1.perma_match_id<>pm2.perma_match_id or pm1.entity_type_udc<>pm2.entity_type_udc)
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf1 on pf1.id=acc1.id and pf1.in_permacon='N' and pf1.in_udccon='N'
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf2 on pf2.id=acc2.id and pf2.in_permacon='N' and pf2.in_udccon='N'

union

-- U_PERMA_EXTKEY_CONFIG violations
select distinct null,acc1.ID,acc1.source_system,acc1.source_system_lk,
:JOB_ID,'Rule_23' as FAILED_RULE, 'Records without Perma ID' as CHECK, current_timestamp as MODIFIED_AT 
from "CDIS_CORE"."U_PERMA_EXTKEY_CONFIG" con
inner join udm_id_numbers idn1 on idn1.source_system=con.source_system and con.issued_by=idn1.issued_by and idn1.is_deleted='N'
inner join udm_acc_con acc1 on acc1.id=idn1.acc_con_id and con.country_code=acc1.country_code
inner join udm_acc_con acc2 on acc2.source_system_lk=idn1.id_number and acc1.country_code=acc2.country_code
and con.field2filter='DELTA_UDM_ACC_CON.SOURCE_SYSTEM' and acc2.source_system=filter_value
inner join udm_perma_map pm1 on pm1.acc_con_id=acc1.id
inner join udm_perma_map pm2 on pm2.acc_con_id=acc2.id
and (pm1.perma_match_id<>pm2.perma_match_id or pm1.entity_type_udc<>pm2.entity_type_udc)
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf1 on pf1.id=acc1.id and pf1.in_permacon='N' and pf1.in_udccon='N'
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf2 on pf2.id=acc2.id and pf2.in_permacon='N' and pf2.in_udccon='N'
); 

---------------------------------------------------------Rule-24-----------------------------------------

insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID,'GROUPS', count(*),'RULE_24' as RULE_ID,'Records with partial group' as CHECK,
current_timestamp as MODIFIED_AT,'N' as automatic_resolution 
from
(
       select group_number,rev.job_id,count(distinct acc_con_id) as cnt,min(acc_con_id) as m
       from (select top 20 distinct job_id,ended_at from dt_process_events where module='GROUP_MAINTENANCE' 
       and ended_at is not null order by ended_at desc) l
       inner join (select top 1 distinct ended_at from dt_process_events where module='HEALTH_CHECK' and ended_at is not null order by ended_at desc) hc
       on l.ended_at > hc.ended_at
       inner join delta_match_review rev
       on rev.job_id=l.job_id 
       and review_status='C' and group_number is not null
       and acc_con_id in (select distinct id from udm_acc_con where source_system<>'CDIS')
       group by group_number,rev.job_id
) a
inner join udm_key_map km on km.acc_con_id=a.m
inner join
(
       select distinct gr_id,count(distinct acc_con_id) as cnt,min(acc_con_id) as m
       from udm_key_map
       where gr_id is not null and gr_id<>acc_con_id
       group by gr_id
)
b
on b.gr_id=km.gr_id
and a.cnt>b.cnt;
--order by job_id desc



insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select null as gr_id,a.m ,'CDIS',a.group_number,:JOB_ID, 
'RULE_24' as FAILED_RULE,'Partial Groups' as check, current_timestamp as MODIFIED_AT
from
(
       select group_number,rev.job_id,count(distinct acc_con_id) as cnt,min(acc_con_id) as m
       from (select top 20 distinct job_id,ended_at from dt_process_events where module='GROUP_MAINTENANCE' 
       and ended_at is not null order by ended_at desc) l
       inner join (select top 1 distinct ended_at from dt_process_events where module='HEALTH_CHECK' and ended_at is not null order by ended_at desc) hc
       on l.ended_at > hc.ended_at
       inner join delta_match_review rev
       on rev.job_id=l.job_id 
       and review_status='C' and group_number is not null
       and acc_con_id in (select distinct id from udm_acc_con where source_system<>'CDIS')
       group by group_number,rev.job_id
) a
inner join udm_key_map km on km.acc_con_id=a.m
inner join
(
       select distinct gr_id,count(distinct acc_con_id) as cnt,min(acc_con_id) as m
       from udm_key_map
       where gr_id is not null and gr_id<>acc_con_id
       group by gr_id
)
b
on b.gr_id=km.gr_id
and a.cnt>b.cnt;
--order by job_id desc  

-----------------------------------------------------------Rule 25----------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
select :JOB_ID,'DELTA_MATCH_REVIEW',count(*),'RULE_25' as RULE_ID ,'subordinates are different review groups' as CHECK,
current_timestamp as MODIFIED_AT,'N' as automatic_resolution 
from (
select acc_con_id
from "CDIS_CORE"."DELTA_MATCH_REVIEW" 
where job_id in 
(select distinct job_id from "CDIS_CORE"."UI_POINTER" where MODULE='MATCH_REVIEW' and is_current='Y')
group by acc_con_id having count(distinct assoc_group_number)>1
);
 


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select  null as gr_id,acc_con_id,'CDIS', null as source_system_lk,:JOB_ID, 
'RULE_25' as FAILED_RULE,'subordinates are different review groups' as CHECK,current_timestamp as MODIFIED_AT
from (
select acc_con_id
from "CDIS_CORE"."DELTA_MATCH_REVIEW" 
where job_id in 
(select distinct job_id from "CDIS_CORE"."UI_POINTER" where MODULE='MATCH_REVIEW' and is_current='Y')
group by acc_con_id having count(distinct assoc_group_number)>1
);

------------------------------------Rule 27-------------------------------------------------------

insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select null as gr_id,id ,'CDIS' ,null as source_system_lk,:JOB_ID, 
'RULE_26' as FAILED_RULE,'Incorrect Process Flags' as check, current_timestamp as MODIFIED_AT

from cdis_core.dt_process_flags 
where (flag,entity) not in (select flag, entity from CDIS_CORE.U_TMPL_PROCESS_FLAGS)
group by :job_id,id;

---------------------------------------------------------------Rule 28--------------------------------------

insert into CDIS_CORE.CDIS2_HC_GET_RESULT

select :JOB_ID,'U_DAC_SYSTEM_CONFIG', count(*),'RULE_28' as RULE_ID,'Records exclude from matching' as CHECK,
current_timestamp as MODIFIED_AT,'N' as automatic_resolution 
from (
select distinct Source_system,'1','1',country_code,entity_type,'1'  from cdis_core.DELTA_UDM_ACC_CON where (Source_system,country_code,entity_type) not in (


(select distinct Source_system,country_code,entity_type from  cdis_core.U_DAC_SYSTEM_CONFIG where source_system not in ('CDIS','CRYSTAL') order by 2,3,1)
)

and is_deleted='N' and source_system not in ('CDIS','CRYSTAL') order by 2);


insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select gr_id,id ,source_system,source_system_lk,:JOB_ID, 
'RULE_28' as FAILED_RULE,'Exclude from Matching' as check, current_timestamp as MODIFIED_AT

from (
select distinct gr_id,id,source_system_lk,Source_system,country_code,entity_type  from cdis_core.DELTA_UDM_ACC_CON where (Source_system,country_code,entity_type) not in (


(select distinct Source_system,country_code,entity_type from  cdis_core.U_DAC_SYSTEM_CONFIG where source_system not in ('CDIS','CRYSTAL') order by 2,3,1)
)

and is_deleted='N' and source_system not in ('CDIS','CRYSTAL') order by 2);

----------------------------------Rule29-------------------------------------------------------------------
Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
 select :JOB_ID,'UDM_RELATIONS',count(*),'RULE_29'as RULE_ID,'NO MATCH GROUPS Occured' as CHECK,
 current_timestamp as  MODIFIED_AT,'N' as automatic_resolution from (
select distinct acc1.gr_id,rel.created_at
from cdis_core.udm_relations rel
inner join cdis_core.delta_udm_acc_Con acc1
on acc1.id=rel.acc_Con_id1
inner join cdis_core.delta_udm_acc_Con acc2
on acc2.id=rel.acc_Con_id2
inner join
       (
       select max(ended_at) as ended_at
       from cdis_core.dt_process_events where module='GROUP_MAINTENANCE'
       and ended_at is not null
       ) gmat
on rel.created_at < gmat.ended_at
where rel.source_system='CDIS'
and super_type='CDIS_NO_MATCH'
and acc1.gr_id=acc2.gr_id
and rel.is_deleted='N'
);


Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select  gr_id,null as acc_con_id,'CDIS', null as source_system_lk,:JOB_ID, 
'RULE_29' as FAILED_RULE,'NO MATCH GROUPS Occured' as CHECK,current_timestamp as MODIFIED_AT
from (

select distinct acc1.gr_id,rel.created_at
from cdis_core.udm_relations rel
inner join cdis_core.delta_udm_acc_Con acc1
on acc1.id=rel.acc_Con_id1
inner join cdis_core.delta_udm_acc_Con acc2
on acc2.id=rel.acc_Con_id2
inner join
       (
       select max(ended_at) as ended_at
       from cdis_core.dt_process_events where module='GROUP_MAINTENANCE'
       and ended_at is not null
       ) gmat
on rel.created_at < gmat.ended_at
where rel.source_system='CDIS'
and super_type='CDIS_NO_MATCH'
and acc1.gr_id=acc2.gr_id
and rel.is_deleted='N'
);
 
------------------------------------------------Rule 30----------------------------------------------------
Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
 select :JOB_ID,'UI_HCX_REVIEW',count(*),'RULE_30'as RULE_ID,'MANUAL flag not set' as CHECK,
 current_timestamp as  MODIFIED_AT,'N' as automatic_resolution from (
select distinct gr_id from (
select distinct s.gr_id,ui.hcx_type_actual,acc.hcx_type,u.attribute,
case when ui.hcx_type_actual<>acc.hcx_type then 'Different HCX types' else 'Same HCX Type' end as hcx_status,
case when u.attribute is null then 'MANUAL flag not set' else 'MANUAL flag set' end as manual_flag
from (
select distinct gr_id,max(modified_at) as modified_at
from ui_hcx_review where is_processed='Y' and modified_at > '31.01.2021'
group by gr_id) s
inner join ui_hcx_review ui on ui.gr_id=s.gr_id and ui.modified_at=s.modified_at
inner join delta_udm_acc_con acc on acc.gr_id=ui.gr_id
left join udm_cdis_group u on u.gr_id=ui.gr_id and u.attribute='HCX_MANUAL' and u.value='Y'
)
where manual_flag=
'MANUAL flag not set' or hcx_status='Different HCX types');




Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select  gr_id,null as acc_con_id,'CDIS', null as source_system_lk,:JOB_ID, 
'RULE_30' as FAILED_RULE,'MANUAL flag not set' as CHECK,current_timestamp as MODIFIED_AT
from (select distinct gr_id from (
select distinct s.gr_id,ui.hcx_type_actual,acc.hcx_type,u.attribute,
case when ui.hcx_type_actual<>acc.hcx_type then 'Different HCX types' else 'Same HCX Type' end as hcx_status,
case when u.attribute is null then 'MANUAL flag not set' else 'MANUAL flag set' end as manual_flag
from (
select distinct gr_id,max(modified_at) as modified_at
from ui_hcx_review where is_processed='Y' and modified_at > '31.01.2021'
group by gr_id) s
inner join ui_hcx_review ui on ui.gr_id=s.gr_id and ui.modified_at=s.modified_at
inner join delta_udm_acc_con acc on acc.gr_id=ui.gr_id
left join udm_cdis_group u on u.gr_id=ui.gr_id and u.attribute='HCX_MANUAL' and u.value='Y'
)
where manual_flag=
'MANUAL flag not set' or hcx_status='Different HCX types');

-------------------------------------------------------------------------------------------------

Insert into CDIS_CORE.CDIS2_HC_GET_RESULT
 select :JOB_ID,'U_CONTENT_SPECIFIC_MASTER_CONFIG',count(*),'RULE_31'as RULE_ID,'TRUST_SCORE C360 VIOLATION WITH PMD' 
 as CHECK,
 current_timestamp as  MODIFIED_AT,'N' as automatic_resolution from(
SELECT CONFIG.*,CONFIG2.*,* FROM(
(select* from "CDIS_CORE"."U_CONTENT_SPECIFIC_MASTER_CONFIG") CONFIG
INNER JOIN (SELECT ID,SOURCE_SYSTEM,FILTER_VALUE FROM "CDIS_CORE"."U_PERMA_EXACT_CONFIG" WHERE SOURCE_SYSTEM LIKE 'C360%'
OR FILTER_VALUE LIKE'C360%') RULES1
ON CONFIG.SOURCE_SYSTEM=RULES1.SOURCE_SYSTEM
INNER JOIN (SELECT ID,SOURCE_SYSTEM,FILTER_VALUE FROM "CDIS_CORE"."U_PERMA_EXACT_CONFIG" WHERE SOURCE_SYSTEM LIKE 'C360%'
OR FILTER_VALUE LIKE'C360%') RULES2
ON CONFIG.SOURCE_SYSTEM=RULES2.SOURCE_SYSTEM
AND RULES1.ID=RULES2.ID
inner JOIN (select* from "CDIS_CORE"."U_CONTENT_SPECIFIC_MASTER_CONFIG") CONFIG2
ON RULES2.FILTER_VALUE=CONFIG2.SOURCE_SYSTEM
AND CONFIG.CSM_ATTR_ID=CONFIG2.CSM_ATTR_ID
AND CONFIG.COUNTRY_CODE=CONFIG2.COUNTRY_CODE
AND ifnull(CONFIG.TYPE,'NULL')=ifnull(CONFIG2.TYPE,'NULL')
)
WHERE ((CONFIG.SOURCE_SYSTEM LIKE 'C360%' and CONFIG.TRUST_SCORE<=CONFIG2.TRUST_SCORE) OR (CONFIG2.SOURCE_SYSTEM LIKE 'C360%'
and CONFIG.TRUST_SCORE>=CONFIG2.TRUST_SCORE)) AND
CONFIG.csm_attr_id in(select distinct id from "CDIS_CORE"."U_CONTENT_SPECIFIC_ATTR_CONFIG" where content_id in(8,9,10))
);

Insert into CDIS_CORE.CDIS2_HC_FLAG_RESULT
select null as gr_id,id as acc_con_id,source_system,NULL as source_system_lk,:JOB_ID, 
'RULE_31' as FAILED_RULE,'TRUST_SCORE C360 VIOLATION WITH PMD' as CHECK,current_timestamp as MODIFIED_AT
from(
SELECT CONFIG.*FROM(
(select* from "CDIS_CORE"."U_CONTENT_SPECIFIC_MASTER_CONFIG") CONFIG
INNER JOIN (SELECT ID,SOURCE_SYSTEM,FILTER_VALUE FROM "CDIS_CORE"."U_PERMA_EXACT_CONFIG" WHERE SOURCE_SYSTEM LIKE 'C360%'
OR FILTER_VALUE LIKE'C360%') RULES1
ON CONFIG.SOURCE_SYSTEM=RULES1.SOURCE_SYSTEM
INNER JOIN (SELECT ID,SOURCE_SYSTEM,FILTER_VALUE FROM "CDIS_CORE"."U_PERMA_EXACT_CONFIG" WHERE SOURCE_SYSTEM LIKE 'C360%'
OR FILTER_VALUE LIKE'C360%') RULES2
ON CONFIG.SOURCE_SYSTEM=RULES2.SOURCE_SYSTEM
AND RULES1.ID=RULES2.ID
inner JOIN (select* from "CDIS_CORE"."U_CONTENT_SPECIFIC_MASTER_CONFIG") CONFIG2
ON RULES2.FILTER_VALUE=CONFIG2.SOURCE_SYSTEM
AND CONFIG.CSM_ATTR_ID=CONFIG2.CSM_ATTR_ID
AND CONFIG.COUNTRY_CODE=CONFIG2.COUNTRY_CODE
AND ifnull(CONFIG.TYPE,'NULL')=ifnull(CONFIG2.TYPE,'NULL')
)
WHERE ((CONFIG.SOURCE_SYSTEM LIKE 'C360%' and CONFIG.TRUST_SCORE<=CONFIG2.TRUST_SCORE) OR (CONFIG2.SOURCE_SYSTEM LIKE 'C360%'
and CONFIG.TRUST_SCORE>=CONFIG2.TRUST_SCORE)) AND
CONFIG.csm_attr_id in(select distinct id from "CDIS_CORE"."U_CONTENT_SPECIFIC_ATTR_CONFIG" where content_id in(8,9,10))
);

end;