CREATE PROCEDURE CDIS2_UPDATE_AMAT()
LANGUAGE SQLSCRIPT
AS
BEGIN
UPDATE "CDIS_CORE"."S_AMAT_PASS" SET NAME_ADDRESS='Y',EXTERNAL_KEY='Y'
WHERE ACC_CON_ID IN (select distinct ab.acc_con_id from "CDIS_CORE"."S_AMAT_PASS" ab
inner join "CDIS_CORE"."UDM_ACC_CON" ba
on ab.acc_con_id=ba.id
where ba.source_system='VEEVA_EC2' and ba.country_code='GR' and ba.Entity_type='ACCOUNT' and ba.name_1='Ιδιωτικό Ιατρείο');

UPDATE "CDIS_CORE"."S_AMAT_PASS" SET NAME_ADDRESS='N',EXTERNAL_KEY='N',HIERARCHY='N',CONTACT_DETAILS='N'
WHERE external_key IN(Select distinct ab.external_key from "CDIS_CORE"."S_AMAT_PASS" ab
LEFT join "CDIS_CORE"."U_DAC_SYSTEM_CONFIG" cd
 ON ab.external_key = cd.external_key
 INNER join "CDIS_CORE"."UDM_ACC_CON" ba
 on ab.acc_con_id=ba.id
where cd.source_system LIKE'C360%' and cd.country_code='US' and ba.name_1='DATA MINIMIZED'and cd.Entity_type='ACCOUNT');

END;