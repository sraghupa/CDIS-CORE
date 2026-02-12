CREATE PROCEDURE CDIS2_AMAT_GR_NAME_1()
LANGUAGE SQLSCRIPT
AS
BEGIN 

UPDATE "CDIS_CORE"."S_AMAT_PASS" SET NAME_ADDRESS='N',EXTERNAL_KEY='N',HIERARCHY='N'
WHERE ACC_CON_ID IN (select distinct ab.acc_con_id from "CDIS_CORE"."S_AMAT_PASS" ab
inner join "CDIS_CORE"."UDM_ACC_CON" ba
on ab.acc_con_id=ba.id
where ba.source_system='VEEVA_EC2' and ba.country_code='GR' and ba.name_1='Ιδιωτικό Ιατρείο');

END;