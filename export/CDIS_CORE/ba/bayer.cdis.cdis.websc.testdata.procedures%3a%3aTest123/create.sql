CREATE PROCEDURE "CDIS_CORE"."bayer.cdis.cdis.websc.testdata.procedures::Test123" ( ) 
	LANGUAGE SQLSCRIPT
	SQL SECURITY INVOKER 
	--DEFAULT SCHEMA <default_schema_name>
	READS SQL DATA AS
BEGIN
select top 100 * from CDIS_CORE.DELTA_UDM_ACC_CON;
END;
