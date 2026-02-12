create PROCEDURE CDIS2_GAC_CHECK_DUPLICATES()
LANGUAGE SQLSCRIPT
AS
BEGIN 

UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) AND IS_DUPLICATE='Y' AND ADDRESS_ID IN(select id from(
select add.id,ROW_NUMBER() OVER (PARTITION BY add.STREET,add.CITY,add.ZIPCODE,add.COUNTRY_CODE,add.ACC_CON_ID ORDER BY add.IS_DELETED ASC,ifnull(MEX1.best_addresses_id1,0) desc,ifnull(MEX2.best_addresses_id2,0) desc,
ifnull(CSM.address_id,0) desc,ifnull(REV.address_id,0) desc,ifnull(SUB.address_id,0) desc,add.MODIFIED_AT DESC) AS ROW_NUM from "CDIS_CORE"."UDM_ADDRESSES" ADD
left outer join (select distinct best_addresses_id1 from udm_mex_edges WHERE best_addresses_id1 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX1 on MEX1.best_addresses_id1=ADD.ID
left outer join (select distinct best_addresses_id2 from udm_mex_edges WHERE best_addresses_id2 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX2 on MEX2.best_addresses_id2=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."CONTENT_SPECIFIC_MASTER_UDM_ADDRESSES" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC)) CSM on CSM.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) REV on REV.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW_SUBGROUP" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) SUB on SUB.ADDRESS_ID=ADD.ID
WHERE add.ACC_CON_ID IN(SELECT ACC_CON_ID FROM UDM_ADDRESSES WHERE ID IN(SELECT ADDRESS_ID FROM S_GAC))) where ROW_NUM=1);

UPDATE ADDRESSES_UDC SET IS_DUPLICATE='Y' WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) AND IS_DUPLICATE='N' AND ADDRESS_ID IN(select id from(
select add.id,ROW_NUMBER() OVER (PARTITION BY add.STREET,add.CITY,add.ZIPCODE,add.COUNTRY_CODE,add.ACC_CON_ID ORDER BY add.IS_DELETED ASC,ifnull(MEX1.best_addresses_id1,0) desc,ifnull(MEX2.best_addresses_id2,0) desc,
ifnull(CSM.address_id,0) desc,ifnull(REV.address_id,0) desc,ifnull(SUB.address_id,0) desc,add.MODIFIED_AT DESC) AS ROW_NUM from "CDIS_CORE"."UDM_ADDRESSES" ADD
left outer join (select distinct best_addresses_id1 from udm_mex_edges WHERE best_addresses_id1 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX1 on MEX1.best_addresses_id1=ADD.ID
left outer join (select distinct best_addresses_id2 from udm_mex_edges WHERE best_addresses_id2 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX2 on MEX2.best_addresses_id2=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."CONTENT_SPECIFIC_MASTER_UDM_ADDRESSES" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC)) CSM on CSM.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) REV on REV.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW_SUBGROUP" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) SUB on SUB.ADDRESS_ID=ADD.ID
WHERE add.ACC_CON_ID IN(SELECT ACC_CON_ID FROM UDM_ADDRESSES WHERE ID IN(SELECT ADDRESS_ID FROM S_GAC))) where ROW_NUM>1);

UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC_MDM) AND IS_DUPLICATE='Y' AND ADDRESS_ID IN(select id from(
select add.id,ROW_NUMBER() OVER (PARTITION BY add.STREET,add.CITY,add.ZIPCODE,add.COUNTRY_CODE,add.ACC_CON_ID ORDER BY add.IS_DELETED ASC,ifnull(MEX1.best_addresses_id1,0) desc,ifnull(MEX2.best_addresses_id2,0) desc,
ifnull(CSM.address_id,0) desc,ifnull(REV.address_id,0) desc,ifnull(SUB.address_id,0) desc,add.MODIFIED_AT DESC) AS ROW_NUM from "CDIS_CORE"."UDM_ADDRESSES" ADD
left outer join (select distinct best_addresses_id1 from udm_mex_edges WHERE best_addresses_id1 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX1 on MEX1.best_addresses_id1=ADD.ID
left outer join (select distinct best_addresses_id2 from udm_mex_edges WHERE best_addresses_id2 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX2 on MEX2.best_addresses_id2=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."CONTENT_SPECIFIC_MASTER_UDM_ADDRESSES" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC)) CSM on CSM.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) REV on REV.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW_SUBGROUP" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) SUB on SUB.ADDRESS_ID=ADD.ID
WHERE add.ACC_CON_ID IN(SELECT ACC_CON_ID FROM UDM_ADDRESSES WHERE ID IN(SELECT ADDRESS_ID FROM S_GAC))) where ROW_NUM=1);

UPDATE ADDRESSES_UDC SET IS_DUPLICATE='Y' WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC_MDM) AND IS_DUPLICATE='N' AND ADDRESS_ID IN(select id from(
select add.id,ROW_NUMBER() OVER (PARTITION BY add.STREET,add.CITY,add.ZIPCODE,add.COUNTRY_CODE,add.ACC_CON_ID ORDER BY add.IS_DELETED ASC,ifnull(MEX1.best_addresses_id1,0) desc,ifnull(MEX2.best_addresses_id2,0) desc,
ifnull(CSM.address_id,0) desc,ifnull(REV.address_id,0) desc,ifnull(SUB.address_id,0) desc,add.MODIFIED_AT DESC) AS ROW_NUM from "CDIS_CORE"."UDM_ADDRESSES" ADD
left outer join (select distinct best_addresses_id1 from udm_mex_edges WHERE best_addresses_id1 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX1 on MEX1.best_addresses_id1=ADD.ID
left outer join (select distinct best_addresses_id2 from udm_mex_edges WHERE best_addresses_id2 IN(SELECT ADDRESS_ID FROM S_GAC)) MEX2 on MEX2.best_addresses_id2=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."CONTENT_SPECIFIC_MASTER_UDM_ADDRESSES" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC)) CSM on CSM.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) REV on REV.ADDRESS_ID=ADD.ID
left outer join (select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW_SUBGROUP" WHERE ADDRESS_ID IN(SELECT ADDRESS_ID FROM S_GAC) and job_id in(select job_id from ui_pointer where is_current='Y')) SUB on SUB.ADDRESS_ID=ADD.ID
WHERE add.ACC_CON_ID IN(SELECT ACC_CON_ID FROM UDM_ADDRESSES WHERE ID IN(SELECT ADDRESS_ID FROM S_GAC))) where ROW_NUM>1);

UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE IS_DUPLICATE='Y' AND ADDRESS_ID in(select distinct best_addresses_id1 from udm_mex_edges WHERE best_addresses_id1 is not null);
UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE IS_DUPLICATE='Y' AND ADDRESS_ID in(select distinct best_addresses_id2 from udm_mex_edges WHERE best_addresses_id2 is not null);
UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE IS_DUPLICATE='Y' AND ADDRESS_ID in(select distinct ADDRESS_ID from "CDIS_CORE"."CONTENT_SPECIFIC_MASTER_UDM_ADDRESSES" WHERE ADDRESS_ID IS NOT NULL);
UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE IS_DUPLICATE='Y' AND ADDRESS_ID in(select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW" WHERE ADDRESS_ID IS NOT NULL);
UPDATE ADDRESSES_UDC SET IS_DUPLICATE='N' WHERE IS_DUPLICATE='Y' AND ADDRESS_ID in(select distinct ADDRESS_ID from "CDIS_CORE"."DELTA_MATCH_REVIEW_SUBGROUP" WHERE ADDRESS_ID IS NOT NULL);

END;