CREATE PROCEDURE UNLOAD_TABLES()
LANGUAGE SQLSCRIPT
AS
BEGIN 

/***This procedure unloads temp and archival tables from HANA memory ***/

DECLARE vCounter INTEGER;
DECLARE vDate VARCHAR(20);
DECLARE vDropTab VARCHAR(1000);
DECLARE vRowCounter INTEGER := 0;
DECLARE vRowFlag INTEGER;
DECLARE vTableName VARCHAR(255);


truncate table "CDIS_CORE"."TT_PROC_UNLOAD_TABLES" ;



insert into TT_PROC_UNLOAD_TABLES
select sp.schema_name,sp.table_name
from M_TABLE_PERSISTENCE_STATISTICS sp
inner join m_tables m on sp.schema_name=m.schema_name
and sp.table_name=m.table_name
where sp.schema_name = 'CDIS_CORE' and m.table_size>0 
and ( sp.table_name like '%\_HIST' ESCAPE '\'  or sp.table_name like '%\_OLD' ESCAPE '\'
or sp.table_name like '%\_ARCHIVE%' ESCAPE '\'  or sp.table_name like '%\_HISTORY%' ESCAPE '\'
or sp.table_name like '%\_TRACE%' ESCAPE '\'  or sp.table_name like '%\_OLD' ESCAPE '\' )
and is_column_table='TRUE'

union

 SELECT SCHEMA_NAME,TABLE_NAME FROM
     (SELECT SCHEMA_NAME,TABLE_NAME FROM M_TABLES WHERE SCHEMA_NAME = 'CDIS_CORE'
 	   AND TABLE_NAME lIKE 'TT_%' and table_size > 0 and is_column_table='TRUE'
 	   AND SUBSTR(TABLE_NAME,4,5) IN (SELECT CWID FROM U_CLEANUP_CWID)
 	  )
  
union

	select sp.schema_name,sp.table_name
	from M_TABLE_PERSISTENCE_STATISTICS sp
	inner join m_tables m on m.table_name=sp.table_name and m.schema_name=sp.schema_name
	and is_column_table='TRUE' and table_size>0
	left join M_TABLE_STATISTICS ts on sp.schema_name=ts.schema_name and sp.table_name=ts.table_name
	where sp.schema_name = 'CDIS_CORE' and sp.table_name not like 'NO_MATCH_EDGES%' and sp.table_name not like 'DT%'
	and sp.table_name <>'MASKING_REST_ADDRESSES'
	and ifnull(ts.last_modify_time,'01.01.2020')<add_days(current_date, -1)
	
union

select sp.schema_name,sp.table_name
from M_TABLE_PERSISTENCE_STATISTICS sp
inner join m_tables m on sp.schema_name=m.schema_name
and sp.table_name=m.table_name
left join M_TABLE_STATISTICS ts on sp.schema_name=ts.schema_name and sp.table_name=ts.table_name
where sp.schema_name like 'CDIS_CORE' and m.table_size>0  and sp.table_name not like 'UDM%'
and ts.last_modify_time is null
and is_column_table='TRUE';

SELECT COUNT(*)
 INTO vRowCounter 
 FROM  "CDIS_CORE"."TT_PROC_UNLOAD_TABLES";

 FOR vCounter IN 0..:vRowCounter-1 DO
  	SELECT SCHEMA_NAME||'."'||TABLE_NAME||'"' INTO vTableName FROM "CDIS_CORE"."TT_PROC_UNLOAD_TABLES" LIMIT 1 OFFSET :vCounter;
 
  vDropTab := 'UNLOAD '|| :vTableName;
  	EXEC vDropTab;
 END FOR;
	  
 	  
END;