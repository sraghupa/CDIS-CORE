CREATE  PROCEDURE CDIS2_DATA_RETENTION_NEW()
LANGUAGE SQLSCRIPT
AS
BEGIN 

----NEED TO CONSIDER WE SENT DELETION TO CDC thenw we will be deleting it
---------------Creating scoping tables for record is deleted and which 5 year old----------------------------
/*CREATE LOCAL TEMPORARY TABLE #TT_DM_UDM_ACC_CON
AS (SELECT ID FROM "CDIS_CORE"."UDM_ACC_CON"  WHERE MODIFIED_AT<ADD_YEARS(CURRENT_DATE, -5)
AND COUNTRY_CODE=:"p_COUNTRY_CODE" AND IS_DELETED = 'Y');*/

CREATE LOCAL TEMPORARY TABLE #TT_DM_UDM_ACC_CON
AS (SELECT DISTINCT UDM.ID FROM "CDIS_CORE"."UDM_ACC_CON" UDM
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM AND 
UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE WHERE UDM.MODIFIED_AT<=ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y'AND IS_DELETED = 'Y');

CREATE LOCAL TEMPORARY TABLE #TT_DM_UDM_ADDRESSES AS
(SELECT DISTINCT ADR.ACC_CON_ID AS ID FROM "CDIS_CORE"."UDM_ADDRESSES" ADR
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON ADR.ACC_CON_ID=UDM.ID  
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND ADR.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y');

CREATE LOCAL TEMPORARY TABLE #TT_UDM_CONTACT_DETAILS AS
(SELECT DISTINCT CON.ACC_CON_ID AS ID FROM "CDIS_CORE"."UDM_CONTACT_DETAILS" CON
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON CON.ACC_CON_ID=UDM.ID  
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND CON.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y');

CREATE LOCAL TEMPORARY TABLE #TT_DM_UDM_ID_NUMBERS AS
(SELECT DISTINCT IDM.ACC_CON_ID AS ID FROM "CDIS_CORE"."UDM_ID_NUMBERS" IDM
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON IDM.ACC_CON_ID=UDM.ID  
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND IDM.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y');

CREATE LOCAL TEMPORARY TABLE #TT_DM_UDM_RELATIONS AS
((SELECT DISTINCT REL.ACC_CON_ID1 AS ID FROM "CDIS_CORE"."UDM_RELATIONS" REL
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON REL.ACC_CON_ID1=UDM.ID 
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID1 IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND REL.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y'
UNION
SELECT DISTINCT REL.ACC_CON_ID1 AS ID FROM "CDIS_CORE"."UDM_RELATIONS" REL
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON REL.ACC_CON_ID2=UDM.ID 
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID2 IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND REL.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y')
UNION
(SELECT DISTINCT REL.ACC_CON_ID2 AS ID FROM "CDIS_CORE"."UDM_RELATIONS" REL
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON REL.ACC_CON_ID1=UDM.ID 
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID1 IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND REL.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y'
UNION
SELECT DISTINCT REL.ACC_CON_ID2 AS ID FROM "CDIS_CORE"."UDM_RELATIONS" REL
INNER JOIN "CDIS_CORE"."UDM_ACC_CON" UDM ON REL.ACC_CON_ID2=UDM.ID
INNER JOIN "CDIS_CORE"."U_DATA_RETENTION_CONFIG" U_DT ON UDM.SOURCE_SYSTEM=U_DT.SOURCE_SYSTEM 
AND UDM.COUNTRY_CODE=U_DT.COUNTRY_CODE 
WHERE ACC_CON_ID2 IN(SELECT ID FROM #TT_DM_UDM_ACC_CON) 
AND REL.MODIFIED_AT>ADD_YEARS(CURRENT_DATE, -(U_DT.RETENTION_YEARS))
AND U_DT.IS_ACTIVE = 'Y'));

--------------  Creating final result and execluding ToV's as well------

CREATE LOCAL TEMPORARY TABLE #TT_DM_RESULT  AS (
SELECT DISTINCT ID FROM #TT_DM_UDM_ACC_CON M1
MINUS
(SELECT DISTINCT ID FROM  #TT_DM_UDM_ADDRESSES 
union
SELECT DISTINCT ID FROM  #TT_UDM_CONTACT_DETAILS 
union
SELECT DISTINCT ID FROM  #TT_DM_UDM_ID_NUMBERS 
union 
SELECT DISTINCT ID FROM  #TT_DM_UDM_RELATIONS
UNION  
SELECT ID FROM "CDIS_CORE"."CRY_INFO" WHERE HAS_TOV = 1 ));

----------Creating final scoping which will use further as reference----------------

drop table TT_DATA_RETENTIONS_PHYSDEL;
create table TT_DATA_RETENTIONS_PHYSDEL as(
select * from delta_udm_Acc_Con where ID in(
SELECT ID FROM #TT_DM_RESULT ) AND GR_ID IS NOT NULL);


-----Deletion from Process falg tables------

delete from "CDIS_CORE"."PROCESS_FLAGS_MBATCH_ADD"
where id in (select distinct id from udm_addresses 
where acc_con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL)
); 

delete from "CDIS_CORE"."PROCESS_FLAGS_MBATCH_REL"
where id in (select distinct id from udm_relations 
where acc_con_id1 in(select id from TT_DATA_RETENTIONS_PHYSDEL)
or acc_con_id2 in(select id from TT_DATA_RETENTIONS_PHYSDEL)
) ;

delete from "CDIS_CORE"."PROCESS_FLAGS_MBATCH_CONDET"
where id in (select distinct id from udm_contact_details
where acc_con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL)
) ;

delete from "CDIS_CORE"."PROCESS_FLAGS_MBATCH_IDN"
where id in (select distinct id from udm_id_numbers 
where acc_con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL)
) ;

delete from  "CDIS_CORE"."PROCESS_FLAGS_MBATCH_ACC" 
where id in (select distinct id from udm_acc_Con
where id in(select id from TT_DATA_RETENTIONS_PHYSDEL)
) ;

------------------Deletion from CORE tables ------------------

delete from acc_con_udc where id in (select distinct id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS'); 
delete from udm_acc_con where id in (select distinct id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');

-----update CDIS records with null due to data retentions/privacy policy-----

update udm_acc_con set
"TITLE"= null,
	 "TITLE_CODE" = null,	
	 "ACAD_TITLE"= null,
	 "ACAD_TITLE_CODE"= null,	
	 "GENDER"= null,
	 "FIRST_NAME"= null,	 
	 "MIDDLE_NAME"= null,	 
	 "LAST_NAME"= null,	
	 "PROFESSION"= null,
	 "PROFESSION_CODE"= null,
	 "MED_AREA_1"= null,
	 "MED_AREA_1_CODE"= null,
	 "MED_SUB_AREA_1"= null,
	 "MED_SUB_AREA_1_CODE"= null,
	 "MED_AREA_2"= null,
	 "MED_AREA_2_CODE"= null,
	 "MED_SUB_AREA_2"= null,
	 "MED_SUB_AREA_2_CODE"= null,
	 "SPECIALISATION"= null,
	 "SPECIALISATION_CODE"= null,
	 "LIFECYCLE_STATUS"= null,
	 "LIFECYCLE_STATUS_CODE"= null,
	 "NAME_1"= null,	 
	 "NAME_2"= null,	
	 "NAME_3"= null,	
	 "NAME_4"= null,	 
	 "WEBSITE"= null,
	 "ACC_TYPE"= null,
	 "ACC_TYPE_CODE"= null,
	 "ACC_SUBTYPE"= null,
	 "ACC_SUBTYPE_CODE"= null,
	 "MAIN_FOCUS"= null,
	 "MAIN_FOCUS_CODE"= null,
	 "PR_ACCOUNT_ID"= null,
	 "PR_ADDRESS_ID"= null,
	 "VAT_NUMBER"= null,
	 "COUNTRY"= null,	
	 "LANGUAGE"= null,
	 "DIVISION"	 = null,
	 is_deleted = 'Y',
	 is_to_be_forgotten='Y',
	 modified_at = current_timestamp,
	 modified_by = 'DATA_RETENTIONS_CDIS'
from udm_acc_con where SOURCE_SYSTEM = 'CDIS' AND id in (
select  GR_ID  FROM "CDIS_CORE"."DELTA_UDM_ACC_CON" WHERE GR_ID IN(select GR_ID from TT_DATA_RETENTIONS_PHYSDEL) AND  
gr_id is not null group by gr_id having count(distinct id)=1);


update acc_con_udc set 
 "TITLE_UDC"= null,
	 "TITLE_UDC_CODE"= null,
	 "ACAD_TITLE_UDC"= null,
	 "ACAD_TITLE_UDC_CODE"= null,
	 "GENDER_ID_UDC"= null,
	-- "ENTITY_INFOCODE"= null,
	 "FIRST_NAME_UDC"= null,
	 "MIDDLE_NAME_UDC"= null,
	  "LAST_NAME_UDC"= null,
	  "NAME_1_UDC"= null,
	  "NAME_2_UDC"= null,
	  "NAME_3_UDC"= null,
	  "NAME_4_UDC" = null,
	  "S_ORG_NAME" = null,
	  "S_PERS_NAME" = null,
	  "MODIFIED_AT" = current_timestamp,
	 "MODIFIED_BY" = 'DATA_RETENTIONS_CDIS'
from acc_con_udc where  id in (
select  GR_ID  FROM "CDIS_CORE"."DELTA_UDM_ACC_CON" WHERE GR_ID IN(select GR_ID from TT_DATA_RETENTIONS_PHYSDEL) AND  
gr_id is not null group by gr_id having count(distinct id)=1);


DELETE from udm_perma_map where acc_Con_id in (select distinct id from TT_DATA_RETENTIONS_PHYSDEL);

DELETE FROM udm_key_map_perma where PERMA_MATCH_ID not in( SELECT PERMA_MATCH_ID  from udm_perma_map WHERE
PERMA_MATCH_ID IS NOT NULL )
AND PERMA_MATCH_ID not in(SELECT PERMA_MATCH_ID_OLD FROM DT_PERMA_CHANGES WHERE IS_PROCESSED  ='N'AND
PERMA_MATCH_ID_OLD IS NOT NULL);

-------CSM & CSS - any US-AH/SIEBEL values picked manually? If so, need to set is_manual=N-----------

UPDATE delta_udm_content_specific_master set manual = 'N' where value in(
select udm.id from delta_udm_content_specific_master csm 
inner join udm_acc_con udm on csm.value=udm.id
inner join u_content_specific_attr_config u on u.id=csm.csm_attr_id
and source_table IN ('DELTA_UDM_ACC_CON','DELTA_UDM_ACC_CON_REF')and manual='Y' and csm.gr_id in (
select distinct gr_id from TT_DATA_RETENTIONS_PHYSDEL));

UPDATE delta_udm_content_specific_master set manual = 'N' where value in(
select adr.id from delta_udm_content_specific_master csm 
inner join udm_addresses adr on csm.value=adr.id
inner join u_content_specific_attr_config u on u.id=csm.csm_attr_id
and source_table IN('DELTA_UDM_ADDRESSES','DELTA_UDM_ADDRESSES_REF')and manual='Y' and csm.gr_id in (
select distinct gr_id from TT_DATA_RETENTIONS_PHYSDEL));

UPDATE delta_udm_content_specific_master set manual = 'N' where value in(
select con.id from delta_udm_content_specific_master csm 
inner join udm_contact_details con on csm.value=con.id
inner join u_content_specific_attr_config u on u.id=csm.csm_attr_id
and source_table='DELTA_UDM_CONTACT_DETAILS' AND  manual='Y' and csm.gr_id in (
select distinct gr_id from TT_DATA_RETENTIONS_PHYSDEL));

------------------Deletion from STAGE tables------------------

delete from cdis_stage.delta_dac_acc_con where (source,source_key) in(select source_system,source_id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');
delete from cdis_stage.delta_dac_address where (source,acc_con_id) in(select source_system,source_id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');
delete from cdis_stage.delta_dac_contact_detail where (source,issued_by_id) in(select source_system,source_id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');
delete from cdis_stage.delta_dac_external_key where (source,acc_con_id) in(select source_system,source_id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');
delete from cdis_stage.delta_dac_relation where (source,source_system_lk) in(select source_system,source_id from TT_DATA_RETENTIONS_PHYSDEL WHERE SOURCE_SYSTEM <>'CDIS');

------------------Deletion from CORE tables ------------------

delete from addresses_udc where address_id in (select distinct id from udm_addresses where acc_Con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL));
delete from udm_addresses where acc_con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL);
delete from contact_details_udc where contact_details_id in (select distinct id from udm_contact_details where acc_Con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL));
delete from udm_contact_details where acc_con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL);
delete from udm_id_numbers where acc_Con_id in(select id from TT_DATA_RETENTIONS_PHYSDEL);
delete from relations_udc where id in (select distinct id from udm_relations where acc_con_id1 
in(select id from TT_DATA_RETENTIONS_PHYSDEL) OR acc_con_id2 in(select id from TT_DATA_RETENTIONS_PHYSDEL ));

--------set CSM + CSS Flags for all non single record gruppen---------
insert into cdis_core.tt_cdis_process_flag_updates
select distinct gr_id,'CDIS_GROUP','IN_CSMCON','Y' from TT_DATA_RETENTIONS_PHYSDEL where
gr_id is not null;
 
insert into cdis_core.tt_cdis_process_flag_updates
select distinct gr_id,'CDIS_GROUP','IN_CSSCON','Y' from TT_DATA_RETENTIONS_PHYSDEL where
gr_id is not null;

---Set in_GRCCON=Y for other records in affected groups to recalculate the CDIS records---------
insert into cdis_core.tt_cdis_process_flag_updates
select distinct ID ,'ACC_CON','IN_GRCCON','Y' from delta_udm_acc_con where gr_id in(
select gr_id from TT_DATA_RETENTIONS_PHYSDEL where gr_id is not null);

call "CDIS_CORE"."UPDATE_PROCESS_FLAGS";

END;