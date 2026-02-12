Create Procedure cdis2_deployment_proc_definition (
 in schema_name nvarchar(50), in table_name nvarchar(50),
 out et_items cdis_core.tt_cdis2_deployment_procs
)
Language SQLScript
as
Begin

 --et_items = select * from CDIS_CORE.UDM_ACC_CON where id = :p_vbeln;

	declare v_execute nvarchar(500);
	
	v_execute :=   'call get_object_definition (''CDIS_CORE'',''UDM_ACC_CON'')'; 
	
	EXECUTE IMMEDIATE v_execute into et_items;


End;