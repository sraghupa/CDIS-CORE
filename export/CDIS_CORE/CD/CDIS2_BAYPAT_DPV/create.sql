CREATE PROCEDURE CDIS_CORE.CDIS2_BAYPAT_DPV(IN initial nvarchar(1))
LANGUAGE SQLSCRIPT
AS
BEGIN 

declare delta timestamp= current_timestamp;

if initial ='Y'
then
insert into "CDIS_CORE".S_DPV_BAYPAT_ACC
select distinct id from "CDIS_CORE".UDM_ACC_CON;
end if;

delete from "CDIS_STAGE".OUT_BAYPAT where days_between(sys_created,current_timestamp)>30;

insert into "CDIS_STAGE".OUT_BAYPAT
select * from "CDIS_CORE"."OUT_BAYPAT_VIEW_CDIS2";

END;