create procedure cdis_core.CDIS2_PROCESS_FLAGS_GROUP (in p_gr_id decimal)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

-- this procedure returns all process flag entries for all records in the specified CDIS Group
--If you want to check the process flags for a given ACC_CON record or group, 
--you would have to query the five views mentioned above. 
--So you would e.g. first have to look up the Address IDs of a record, 
--then look for them in the process flag ADD view.

--To simplify this, you can use this HANA Procedure. 
--It will look up the flags for all records within a given CDIS group:

--This can e.g. help you to determine if a record/the group is stuck in some manual review. 
--Typical use case ("Why is this group not available in Crystal/other consumer yet?").

select 'CDIS_GROUP' as entity,* 
from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP" 
where id=:p_gr_id;

select 'ACC_CON',* from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ACC" where id in 
(select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id);

select 'ADDRESSES',* from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_ADD" where id in 
(select distinct id from cdis_core.udm_addresses where acc_con_id in (select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id));


select 'CON.DET',* from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CONDET" where id in 
(select distinct id from cdis_core.udm_contact_details where acc_con_id in (select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id));

select 'REL',* from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_REL" where id in 
(select distinct id from cdis_core.udm_relations where acc_con_id1 in (select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id)
or acc_con_id2 in (select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id));


select 'ID_NUMBERS',* from "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_IDN" where id in 
(select distinct id from cdis_core.udm_id_numbers where acc_con_id in (select distinct id from cdis_core.delta_udm_acc_con where gr_id=:p_gr_id));

END;