CREATE PROCEDURE CDIS2_CU360_ACCOUNT_DPV_SUBGROUP_ATTR_LOAD()
LANGUAGE SQLSCRIPT
AS
BEGIN 

TRUNCATE TABLE DT_C360_CI_ATTRIBUTES_ACC_SUBGROUP;



CREATE LOCAL TEMPORARY TABLE #TT_C360_CI_ATTRIBUTES_ACC_SUBGROUP AS
(select distinct  SUB_CI,SUBGROUP_NAME,S_ORG_NAME,COUNTRY_CODE,NULL,AD_NAME1,AD_NAME2,AD_NAME3,FIPS_CODE
from (select  distinct acc_udc.S_ORG_NAME,sub_ci,subgroup_name,NAME_1,ACC.COUNTRY_CODE,acc.NAME_2 as AD_NAME1,
acc.NAME_3 as AD_NAME2,acc.NAME_4 as AD_NAME3,acc.MED_AREA_1 as FIPS_CODE
from "CDIS_CORE"."TT_UDM_KEY_MAP_C360_SUBGROUP_ACCOUNT_DPV"  keymap INNER JOIN
"CDIS_CORE"."UDM_ACC_CON"  acc on
keymap.acc_con_id_leader=acc.id inner join 
"CDIS_CORE"."ACC_CON_UDC"  acc_udc
on acc.id=acc_udc.id
left outer join (select *,row_number() over (partition by acc_con_id,type order by modified_at desc) as rownum
from 
CDIS_CORE.UDM_ADDRESSES  where is_deleted='N') addr 
on acc_udc.ID = addr.acc_con_id AND ADDR.IS_DELETED='N'AND ROWNUM<=1
where acc.ID in
(
select dpv.acc_con_id from "CDIS_CORE"."S_DPV_C360_SUBGROUP_OPL"  dpv
where dpv.HAS_C360 = 'Y'
--and acc.inserted_at =  " + "'" + TalendDate.formatDate("yyyy-MM-dd HH:mm:ss.SSS", (Date)globalMap.get("currentDate"))  + "'" +"
))
GROUP BY SUB_CI,S_ORG_NAME,SUBGROUP_NAME,NAME_1,COUNTRY_CODE,AD_NAME1,AD_NAME2,AD_NAME3,FIPS_CODE);
 
 
 insert into DT_C360_CI_ATTRIBUTES_ACC_SUBGROUP
 SELECT * FROM #TT_C360_CI_ATTRIBUTES_ACC_SUBGROUP;
 
 
 END;