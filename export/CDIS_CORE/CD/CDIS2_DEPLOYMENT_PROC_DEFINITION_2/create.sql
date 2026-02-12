Create Procedure cdis2_deployment_proc_definition_2 (
 in schema_name nvarchar(50), in table_name nvarchar(50),
 out res type_cdis2_deployment_procs
)
Language SQLScript
as
Begin

	declare v_execute nvarchar(500);
	
	v_execute :=   'call get_object_definition (''CDIS_CORE'',''UDM_ACC_CON'')'; 
	
	EXECUTE IMMEDIATE v_execute into res;


End;