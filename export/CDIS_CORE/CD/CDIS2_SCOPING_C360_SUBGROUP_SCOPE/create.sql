CREATE PROCEDURE CDIS2_SCOPING_C360_SUBGROUP_SCOPE (IN p_CI_Send_Count integer)
LANGUAGE SQLSCRIPT
AS
BEGIN

CREATE LOCAL TEMPORARY COLUMN TABLE #TT_FLAG_IN_360SUB_360SUBCAL
("ID" DECIMAL(34,0) CS_FIXED) ;

CREATE LOCAL TEMPORARY COLUMN TABLE #TT_C360_SUBGROUP_MINUS
("GR_ID" DECIMAL(34,0) CS_FIXED,
HAS_C360 NVARCHAR(1));

INSERT INTO #TT_C360_SUBGROUP_MINUS
(select distinct kmap.gr_id,'Y' 
FROM CDIS_CORE.UDM_KEY_MAP kmap
inner join CDIS_CORE.UDM_ACC_CON acc
on kmap.acc_con_id = acc.id
inner join CDIS_CORE.U_C360_DPV_SYSTEM_CONFIG sys
on (sys.source_system = acc.source_system and sys.consumer = 'C360_SUBGROUP' 
and sys.source_enabled = 'Y' and sys.entity_type = 'ACCOUNT' 
and sys.country_code = acc.country_code
and sys.country_enabled = 'Y' and (sys.source_onhold = 'Y' or sys.country_onhold = 'Y')));

INSERT INTO #TT_FLAG_IN_360SUB_360SUBCAL
SELECT ID FROM "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" 
WHERE IN_360SUBCAL = 'N' AND IN_360SUB= 'Y'
MINUS
(select DISTINCT gr_id from CDIS_CORE.DT_C360_NON_SCOPE_ACC_GROUPS where gr_id is not null)
MINUS 
(SELECT DISTINCT GR_ID FROM #TT_C360_SUBGROUP_MINUS where gr_id is not null);

CREATE LOCAL TEMPORARY COLUMN TABLE #TT_S_DPV_C360_SUBGROUP
("GR_ID" DECIMAL(34,0) CS_FIXED) ;

CREATE LOCAL TEMPORARY COLUMN TABLE #TT_S_DPV_C360_SUBGROUP_OPL
("ACC_CON_ID" DECIMAL(34,0) CS_FIXED,
	 "HAS_C360" VARCHAR(2)) ;

EXECUTE IMMEDIATE 
'INSERT INTO #TT_S_DPV_C360_SUBGROUP
select top '||p_CI_Send_Count||' distinct kmap.GR_ID
FROM #TT_FLAG_IN_360SUB_360SUBCAL flag 
inner join
CDIS_CORE.UDM_KEY_MAP kmap
on flag.id  = kmap.gr_id
inner join CDIS_CORE.UDM_ACC_CON acc
on kmap.acc_con_id = acc.id
inner join CDIS_CORE.UDM_KEY_MAP_C360_SUBGROUP ukm
on  acc.id = ukm.acc_con_id 
inner join CDIS_CORE.U_DPV_COUNTRIES cnt 
on cnt.country_code = acc.country_code
inner join CDIS_CORE.U_DPV_SYSTEMS sys
on (sys.source_system = acc.source_system and sys.consumer = ''C360''and sys.enabled = ''Y'' and acc.entity_type = ''ACCOUNT'')
WHERE cnt.consumer = ''C360_SUBGROUP''
and cnt.enabled = ''Y''';


INSERT INTO #TT_S_DPV_C360_SUBGROUP_OPL
select 
distinct acc.id as ACC_CON_ID,'Y' as HAS_C360  
FROM #TT_S_DPV_C360_SUBGROUP scope 
inner join
CDIS_CORE.UDM_KEY_MAP kmap
on scope.gr_id  = kmap.gr_id
inner join CDIS_CORE.UDM_ACC_CON acc
on kmap.acc_con_id = acc.id
inner join CDIS_CORE.UDM_KEY_MAP_C360_SUBGROUP ukm
on  acc.id = ukm.acc_con_id 
inner join CDIS_CORE.U_DPV_COUNTRIES cnt 
on cnt.country_code = acc.country_code
inner join CDIS_CORE.U_DPV_SYSTEMS sys
on (sys.source_system = acc.source_system and sys.consumer = 'C360'and sys.enabled = 'Y' and acc.entity_type = 'ACCOUNT')
WHERE cnt.consumer = 'C360_SUBGROUP'
and cnt.enabled = 'Y';

 truncate table S_DPV_C360_SUBGROUP_OPL;
INSERT INTO S_DPV_C360_SUBGROUP_OPL
SELECT * FROM #TT_S_DPV_C360_SUBGROUP_OPL ;

END;