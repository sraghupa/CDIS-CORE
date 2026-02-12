CREATE PROCEDURE cdis2_deployment_deployer (IN v_release_version integer, v_step integer,OUT ex_message nvarchar(2555))
    LANGUAGE SQLSCRIPT
    SQL SECURITY INVOKER
    AS
BEGIN

/*****************************
Procedure to automatically deploy changed objects - DO NOT call this procedure manually! Only to be used as part of deployment pipeline job!
 *****************************/
 
 
declare v_create nclob;
declare v_drop nvarchar(500);
declare v_drop_c integer;
declare v_create_c integer;
declare v_modified_c integer;
declare v_modified nvarchar(5000);
declare v_exists int;
declare v_lookup_table nvarchar(255);

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
  ex_message :=  'Execution failed. '||::SQL_ERROR_CODE || ' : ' || ::SQL_ERROR_MESSAGE;
END;

v_modified_c :=0;
v_drop_c:=0;
v_create_c:=0;

-- compile all the statements

select count(*) into v_drop_c from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where drop_statement is not null and drop='Y' and release_version=v_release_version and deployment_order=v_step; 
select count(*) into v_create_c from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where create_statement is not null and create='Y' and release_version=v_release_version and deployment_order=v_step;
select count(*) into v_modified_c from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where modified_statement is not null and modified='Y' and release_version=v_release_version and deployment_order=v_step;

if v_drop_c >0 then
	select drop_statement into v_drop from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where drop_statement is not null and drop='Y' and release_version=v_release_version and deployment_order=v_step;
	select v_drop from dummy; 
end if;

if v_create_c > 0 then
	select create_statement into v_create from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where create_statement is not null and create='Y' and release_version=v_release_version and deployment_order=v_step;
	select v_create from dummy;
end if;

if v_modified_c > 0 then
	select modified_statement into v_modified from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" where modified_statement is not null and modified='Y' and release_version=v_release_version and deployment_order=v_step;
	select v_modified from dummy;
end if;

--
--execute immediate v_drop;
--execute immediate v_create;
--execute immediate v_modified;


END;