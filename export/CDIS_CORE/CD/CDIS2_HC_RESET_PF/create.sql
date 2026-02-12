Create Procedure CDIS_CORE.CDIS2_HC_RESET_PF(in p_job_id nvarchar(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

-- procedure to automatically resolve some CDIS Health Check issues
-- since some of these violations can be resolved by resetting some process flags, we can automate this as below
-- this procedure is called in CDIS Health Check BODS job, please don't call it manually!


----------------------------------------------------------Rule_02: Records without entity type udc but not in eascon----------------------------------------------------------------------

insert into dt_process_flags
select distinct udm.id,'ACC_CON','IN_EASCON','Y',:p_job_id     
from udm_perma_map pm
    inner join udm_acc_con udm on pm.acc_con_id=udm.id 
    and udm.source_system not in ('CDIS','GUMS')
    where (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED')
    and id not in (
        SELECT ID AS ACC_CON_ID FROM
        "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_EASCON='Y')

and (udm.source_system like 'PMD%' or udm.source_system  like 'P08%') ;
        

       
               
----------------------------------------------------------Rule_05: Records without GR_ID but not IN_STRATCON/IN_MATCON review----------------------------------------------------------------------

insert into dt_process_flags
select distinct udm.ID,'ACC_CON','IN_STRATCON','Y',:p_job_id 
from udm_acc_con udm left join
udm_key_map km on udm.id=km.acc_con_id
where udm.source_system not in ('CDIS','GUMS') and km.gr_id is null
and udm.id not in (
    SELECT ID  FROM
    "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE (IN_STRATCON='Y' or IN_REVCON='Y' or IN_MATCON='Y' )
)
and udm.id not in (
    select acc_con_id from delta_match_review where review_status='P'
    and job_id in (
    select job_id from ui_pointer where module='MATCH_REVIEW' and is_current='Y'
    )
);



----------------------------------------------------------Rule_08: Groups without CSM picks and IN_CSMCON=N----------------------------------------------------------------------

insert into dt_process_flags
    select distinct km.GR_id,'CDIS_GROUP','IN_CSMCON','Y',:p_job_id 
    from udm_key_map km
    inner join udm_acc_con acc on km.gr_id=acc.id and km.gr_id is not null
    left join delta_udm_content_specific_master csm on km.gr_id=csm.gr_id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f on f.id=km.gr_id
    where csm.id is null and f.in_csmcon='N'
;


----------------------------------------------------------------- RULE_10: Automatically clear EAS assignment for empty CDIS groups stuck in EAS process ------------------------------------

insert into ui_eas_review
select distinct a.id,'ACCOUNT',NULL,'CDIS',current_timestamp,'N'
    from udm_perma_map pm 
    inner join cdis_core.udm_acc_con a on pm.acc_con_id=a.id
    where  (entity_type_score<1 or entity_type_UDC = 'UNASSIGNED' or entity_type_udc not in ('ACCOUNT','CONTACT'))
    and (source_system ='CDIS')
    and a.id in 
    (
    	select distinct gr_id from delta_udm_acc_con where gr_id is not null group by gr_id having count(distinct id)=1
    );
    
----------------------------------------------------------Rule_11: gr id without hcx type but not in hcxcon/in_hcxrvw ----------------------------------------------------------------------

insert into dt_process_flags
    select distinct f.id, 'CDIS_GROUP','IN_HCXCON','Y',:p_job_id 
    from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" f
    left join cdis_core.udm_cdis_group cd on f.id=cd.gr_id
    and attribute='HCX_TYPE' and (in_hcxcon='N' and in_hcxrvw='N')
    where (value = 'UNASSIGNED' or cd.gr_id is null)
    and gr_id in (select distinct gr_id from cdis_core.delta_udm_acc_con group by gr_id having count(distinct id)>1)
;


---------------------------------------------------------- Rule_13: Deleted CDIS records with active subordinates ---------------------------------------------------------------------



insert into dt_process_flags
select distinct ac,'ACC_CON','IN_GRCCON','Y',:p_job_id 
from (
    select distinct gr_id,min(acc_con_id) as ac
    from udm_key_map
    where acc_con_id<>gr_id and gr_id in (
    select
    distinct gr_id
        from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id
        where gr_id is not null and gr_id in (
        select k.gr_id
        from udm_key_map k inner join udm_acc_con acc on acc.id=k.acc_con_id and acc.source_system<>'CDIS'
        and is_deleted='N'
        inner join udm_acc_con acc1 on acc1.id=k.gr_id
        where acc1.is_deleted='Y')
    )
    group by gr_id
);

----------------------------------------------------------Rule_15: ACC_CON records without _udc entries but no cleansing flag  ----------------------------------------------------------------------

insert into dt_process_flags
    select distinct acc.id,'ACC_CON','IN_UDCCON','Y',:p_job_id 
    from udm_acc_con acc left join acc_con_udc u
    on acc.id=u.id
    where u.id is null and acc.source_system not in ('CDIS','GUMS')
    and acc.id not in (
    SELECT ID AS ACC_CON_ID FROM
    "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" WHERE IN_UDCCON='Y'
    );



----------------------------------------------------------Rule_16: ADDR records without _udc entries but no cleansing flag   ----------------------------------------------------------------------

--- This rule should generally not fail anymore, as our Health Check job will perform this re-flagging automatically ---


insert into dt_process_flags
    select distinct acc.id,'ADDRESSES','IN_GACCON','Y',:p_job_id 
    from udm_addresses acc left join addresses_udc u
    on acc.id=u.address_id
    where u.address_id is null and acc.source_system<>'CDIS'
    and acc.id not in (
    SELECT ID  FROM
    "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ADD" WHERE IN_GACCON='Y'
    );



----------------------------------------------------------Rule_17: CONDET records without _udc entries but no cleansing flag   ----------------------------------------------------------------------

insert into dt_process_flags
    select distinct acc.id,'CONTACT_DETAILS','IN_CDCCON','Y',:p_job_id 
    from udm_contact_details acc left join contact_details_udc u
    on acc.id=u.contact_details_id
    where u.contact_details_id is null and acc.source_system<>'CDIS'
    and acc.id not in (
    SELECT ID  FROM
    "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CONDET" WHERE IN_CDCCON='Y'
    );


----------------------------------------------------------Rule_20: Groups without CSM picks for Crystal   ----------------------------------------------------------------------


insert into dt_process_flags
select distinct acc.gr_id,'CDIS_GROUP','IN_CSMCON','Y',:p_job_id 
from delta_udm_acc_con acc
inner join delta_udm_content_specific_master csm on acc.gr_id=csm.gr_id
and acc.gr_id is not null
and csm_attr_id in (1,3)
where csm.value is null;



------------------------------------------------------- Rule 22/23: PERMA MATCH violations ------------------------------------

-- "U_PERMA_EXACT_CONFIG" violations
insert into dt_process_flags
select acc1.id,'ACC_CON','IN_PERMACON','Y',:p_job_id 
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
select distinct acc1.id,'ACC_CON','IN_PERMACON','Y',:p_job_id 
from "CDIS_CORE"."U_PERMA_EXTKEY_CONFIG" con
inner join udm_id_numbers idn1 on idn1.source_system=con.source_system and con.issued_by=idn1.issued_by and idn1.is_deleted='N'
inner join udm_acc_con acc1 on acc1.id=idn1.acc_con_id and con.country_code=acc1.country_code
inner join udm_acc_con acc2 on acc2.source_system_lk=idn1.id_number and acc1.country_code=acc2.country_code
and con.field2filter='DELTA_UDM_ACC_CON.SOURCE_SYSTEM' and acc2.source_system=filter_value
inner join udm_perma_map pm1 on pm1.acc_con_id=acc1.id
inner join udm_perma_map pm2 on pm2.acc_con_id=acc2.id
and (pm1.perma_match_id<>pm2.perma_match_id or pm1.entity_type_udc<>pm2.entity_type_udc)
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf1 on pf1.id=acc1.id and pf1.in_permacon='N' and pf1.in_udccon='N'
inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" pf2 on pf2.id=acc2.id and pf2.in_permacon='N' and pf2.in_udccon='N';



END;