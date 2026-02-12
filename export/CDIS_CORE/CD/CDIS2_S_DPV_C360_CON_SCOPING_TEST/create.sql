CREATE PROCEDURE CDIS2_S_DPV_C360_CON_SCOPING_TEST()
LANGUAGE SQLSCRIPT
AS
BEGIN 

----------deletion of scoping table----
DELETE FROM "CDIS_CORE"."S_DPV_C360_CON";

----Insert into scoping table------
INSERT INTO S_DPV_C360_CON
select distinct flag.id as GR_ID,'Y'  
FROM "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" flag
INNER JOIN CDIS_CORE.UDM_KEY_MAP kmap
on flag.id = kmap.gr_id
inner join CDIS_CORE.UDM_ACC_CON con
on kmap.acc_con_id = con.id
inner join CDIS_CORE.U_DPV_SYSTEMS sys
on ((sys.source_system = con.source_system and sys.consumer = 'C360'and sys.enabled = 'Y' and con.entity_type = 'CONTACT')
or (con.source_system = 'CDIS' and kmap.gr_id in(select distinct gr_id from CDIS_CORE.C360_DPV_GROUP_HISTORY_CON where HAS_C360 = 'Y')))
inner join CDIS_CORE.U_DPV_COUNTRIES cnt
on cnt.country_code = con.country_code
where flag.IN_360CON = 'Y'
and flag.IN_CSMCON = 'N'
and cnt.consumer like 'C360%'
and cnt.enabled = 'Y'
AND flag.id NOT IN
(select DISTINCT gr_id from CDIS_CORE.DT_C360_NON_SCOPE_CON_GROUPS)
MINUS 
select distinct kmap.gr_id,'Y' 
FROM CDIS_CORE.UDM_KEY_MAP kmap
inner join CDIS_CORE.UDM_ACC_CON con
on kmap.acc_con_id = con.id
inner join CDIS_CORE.U_C360_DPV_SYSTEM_CONFIG sys
on (sys.source_system = con.source_system and sys.consumer = 'C360' and sys.source_enabled = 'Y' and sys.entity_type = 'CONTACT' 
and sys.country_code = con.country_code
and sys.country_enabled = 'Y' and (sys.source_onhold = 'Y' or sys.country_onhold = 'Y'));
END;