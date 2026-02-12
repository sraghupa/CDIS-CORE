create procedure cdis_core.test_deploy_proc (in p_country_code nvarchar(2),in p_limit int)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 
	select * from test_deploy_1;
	select * from test_deploy_view;
END
;