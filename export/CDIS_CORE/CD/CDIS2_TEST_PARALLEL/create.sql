create procedure cdis_core.CDIS2_TEST_PARALLEL ()
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 


BEGIN PARALLEL EXECUTION
insert into TT_UDM_KEY_MAP_PERMA_GMAT 
select * from UDM_KEY_MAP_PERMA;
insert into TT_UDM_PERMA_MAP_GMAT 
select * from UDM_PERMA_MAP;
END;

END;