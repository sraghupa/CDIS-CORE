create procedure tt_etvhx_2 ( OUT out1 nvarchar(255))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

declare v_execute nvarchar(500);
declare v_result nvarchar(50);


v_execute =   'call tt_etvhx()'; 

--EXEC IMMEDIATE v_execute into out1;

EXECUTE IMMEDIATE 'call tt_etvhx()' into out1;


END