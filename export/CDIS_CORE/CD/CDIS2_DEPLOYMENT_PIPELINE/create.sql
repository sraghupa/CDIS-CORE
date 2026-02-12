CREATE PROCEDURE CDIS_CORE.CDIS2_DEPLOYMENT_PIPELINE (in v_release_version int,v_step nvarchar(25),v_automatic nvarchar(1))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS

BEGIN 

-- declare exit handler to log SQL exception errors

declare v_execute nvarchar(500);
declare view_def nvarchar(500);
declare exec_log nvarchar(500);


DECLARE vCounter INTEGER;
DECLARE vRowCounter INTEGER := 0;

-- ===================================== PART I: copy definitions from source environment ====================================================
if v_step='COPY'

then

delete from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" ;

	 -- insert definitions for procedures
	 insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION"
	 select d.release_version,source_schema_name,object_type,object_name,drop,create,modified,deployment_order,
		(case  when upper(drop)='Y' then 'drop procedure '||p.procedure_name ||'; '
		end
		) as drop_p,
		(case  when upper(create)='Y' then to_nvarchar(definition)
		end
		) as create_p,modified_statement
		from "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" d
		inner join procedures p on upper(d.source_schema_name)=p.schema_name and 
		upper(d.object_type)='PROCEDURE' and upper(d.object_name)=p.procedure_name
		and d.release_version=v_release_version;
	 
		 -- insert definitions for HANA views
	
	 insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION"
	 select d.release_version,source_schema_name,object_type,object_name,drop,create,modified,deployment_order,
		(case  when upper(drop)='Y' then 'drop view '||v.view_name ||'; '
		end
		) as drop_p,
		(case  when upper(create)='Y' then 'create view '||v.view_name||def||' as '|| to_nvarchar(definition)
		end
		) as create_p,modified_statement
		from "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" d
		inner join views v on upper(d.source_schema_name)=v.schema_name and 
		upper(d.object_type)='VIEW' and upper(d.object_name)=v.view_name
		and is_column_view='FALSE'
		and d.release_version=v_release_version
		inner join
		(
			select view_name,'('||string_agg (column_name,','order by position)||')' as def from (
				SELECT distinct view_name,'"'||column_name||'"' as column_name,position FROM VIEW_COLUMNS WHERE SCHEMA_NAME like 'CDIS%'
	
		) group by view_name
		 ) def on def.view_name=v.view_name
		 ;
	  
	
	

-- for tables: 
	 insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION"
	select dep.release_version,dep.source_schema_name,dep.object_type,dep.object_name,dep.drop,dep.create,dep.modified,dep.deployment_order,
	(case  when upper(drop)='Y' then 'drop table '||st.table_name ||'; '
		end
		) as drop_p,
		(case  when upper(create)='Y' then def||case when length(pk)>16 then pk else '' end||')'
		end
		) as create_p,modified_statement
		 from (
	select table_name, 'CREATE '||case when is_column_table='TRUE' then 'COLUMN' else 'ROW' end ||' TABLE '||table_name||'('||string_agg (cs_data_type,','order by position) as def from (
	select dep.*,is_column_table,tc.table_name,tc.position,'"'||tc.column_name||'" '||case when data_type_name='TIMESTAMP' then cs_data_type_name||' CS_'||cs_data_type_name||' ' else data_type_name||
	' ( '||length|| case when scale is not null then ','||scale else '' end  || ') ' end ||
	                     case when cs_data_type_name='FIXED' then 'CS_FIXED ' else '' end||
	                     case when is_nullable='FALSE' then 'NOT NULL ' else '' end 
	                     as cs_data_type
	                     FROM  "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" dep 
	                     left join TABLE_COLUMNS tc
	                     on dep.object_type='TABLE' and upper(dep.object_name)=tc.table_name and upper(dep.source_schema_name)=tc.schema_name
	                     and dep.release_version=v_release_version and dep.create='Y'
	                     left join constraints c
	                     on tc.schema_name=c.schema_name and tc.table_name=c.table_name and tc.column_name=c.column_name
	                     and dep.create='Y'
	                     inner join m_tables mt on mt.table_name=tc.table_name and mt.schema_name=tc.schema_name
	                     order by tc.table_name,tc.position     
	) group by table_name,is_column_table
	) st
	inner join "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" dep
	on st.table_name=dep.object_name
	left join
	(
		select distinct table_name, p1||string_agg(column,',')||p2 as pk from (
		select distinct tc.table_name,', PRIMARY KEY (' as p1, case when is_primary_key='TRUE' then c.column_name else '' end as column, ')' as p2
		                     FROM  "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" dep inner join TABLE_COLUMNS tc
		                     on dep.object_type='TABLE' and upper(dep.object_name)=tc.table_name and upper(dep.source_schema_name)=tc.schema_name
		                     and dep.release_version=v_release_version
		                     left join constraints c
		                     on tc.schema_name=c.schema_name and tc.table_name=c.table_name and tc.column_name=c.column_name
		                     inner join m_tables mt on mt.table_name=tc.table_name and mt.schema_name=tc.schema_name and create='Y'
		            ) group by table_name,p1,p2 
	) pks on pks.table_name=st.table_name;
	
	
	
	 -- for calculation views: 
	
	 insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION"
	select dep.release_version,dep.source_schema_name,dep.object_type,dep.object_name,dep.drop,dep.create,dep.modified,dep.deployment_order,
	null,sy.cdata,null from "CDIS_CORE"."CDIS2_DEPLOYMENT_DBOBJECTS" dep
	inner join _sys_repo.active_object sy on sy.object_suffix = 'calculationview'
	and dep.object_name=sy.object_name and sy.package_id=dep.source_schema_name
	and dep.release_version=v_release_version;
	
	 -- generate final results: Where is record (not) available?
	 select * from  "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION"  where release_version=v_release_version;

end if;


-- ========================= PART II: ASSISTED/AUTOMATED DEPLOYMENT ON TARGET ENV =================================================================

if v_step='DEPLOY'
then
-- deploy release to target environment

-- first copy over all the data from source environment
-- then, add the current object definition from target environment to save it - can be used for comparison or rollback
-- same logic for grabbing the current definitions as in the other step, but using left joins instead of inner in case the objects to be deployed don't exist yet!

delete from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY"  where release_version=v_release_version;

insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 
 select  d.*,
		to_nvarchar(definition),'Pending'
		from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" d
		left join procedures p on upper(d.source_schema_name)=p.schema_name and 
		upper(d.object_name)=p.procedure_name
		where upper(d.object_type)='PROCEDURE'
		and d.release_version=v_release_version;
	
insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 	 	
	 select d.*,
		 'create view '||v.view_name||def||' as '|| to_nvarchar(definition),'Pending'
		from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" d
		left join views v on upper(d.source_schema_name)=v.schema_name and 
		upper(d.object_type)='VIEW' and upper(d.object_name)=v.view_name
		and is_column_view='FALSE'
		and d.release_version=v_release_version
		left join
		(
			select view_name,'('||string_agg (column_name,','order by position)||')' as def from (
				SELECT distinct view_name,'"'||column_name||'"' as column_name,position FROM VIEW_COLUMNS WHERE SCHEMA_NAME like 'CDIS%'
	
		) group by view_name
		 ) def on def.view_name=v.view_name
		where upper(d.object_type)='VIEW' ;
	


-- for tables: 
insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 	
	select dep.*,
	def||case when length(pk)>16 then pk else '' end||')','Pending'
		 from 
	"CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" dep
	left join
		 (
	select table_name, 'CREATE '||case when is_column_table='TRUE' then 'COLUMN' else 'ROW' end ||' TABLE '||table_name||'('||string_agg (cs_data_type,','order by position) as def from (
	select dep.*,is_column_table,tc.table_name,tc.position,'"'||tc.column_name||'" '||case when data_type_name='TIMESTAMP' then cs_data_type_name||' CS_'||cs_data_type_name||' ' else data_type_name||
	' ( '||length|| case when scale is not null then ','||scale else '' end  || ') ' end ||
	                     case when cs_data_type_name='FIXED' then 'CS_FIXED ' else '' end||
	                     case when is_nullable='FALSE' then 'NOT NULL ' else '' end 
	                     as cs_data_type
	                     FROM  "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" dep left join TABLE_COLUMNS tc
	                     on dep.object_type='TABLE' and upper(dep.object_name)=tc.table_name and upper(dep.source_schema_name)=tc.schema_name
	                     and dep.release_version=v_release_version
	                     left join constraints c
	                     on tc.schema_name=c.schema_name and tc.table_name=c.table_name and tc.column_name=c.column_name
	                     left join m_tables mt on mt.table_name=tc.table_name and mt.schema_name=tc.schema_name
	                     order by tc.table_name,tc.position     
	) group by table_name,is_column_table
	) st
	on st.table_name=dep.object_name
	left join
	(
		select distinct table_name, p1||string_agg(column,',')||p2 as pk from (
		select distinct tc.table_name,', PRIMARY KEY (' as p1, case when is_primary_key='TRUE' then c.column_name else '' end as column, ')' as p2
		                     FROM  "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" dep inner join TABLE_COLUMNS tc
		                     on dep.object_type='TABLE' and upper(dep.object_name)=tc.table_name and upper(dep.source_schema_name)=tc.schema_name
		                     and dep.release_version=v_release_version
		                     left join constraints c
		                     on tc.schema_name=c.schema_name and tc.table_name=c.table_name and tc.column_name=c.column_name
		                     inner join m_tables mt on mt.table_name=tc.table_name and mt.schema_name=tc.schema_name and create='Y'
		            ) group by table_name,p1,p2 
	) pks on pks.table_name=st.table_name
	where dep.object_type='TABLE'
;


insert into "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 
	-- for calc views
	select dep.*,sy.cdata,'Pending' from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION" dep
	left join _sys_repo.active_object sy on sy.object_suffix = 'calculationview'
	and dep.object_name=sy.object_name and sy.package_id=dep.source_schema_name
	and dep.release_version=v_release_version
	where dep.object_type='CALCULATION VIEW';
 
-- ====================== PART 2.1 - AUTOMATED DEPLOYMENT =================================
	if ifnull(v_automatic,'N') = 'Y'
	then
		-- loop through objects to be deployed
		-- call deployment procedure
		-- log errors - if there are no errors, proceed and store this output
		-- if there are errors, log those as well and cancel execution immediately!
	
		exec_log='';
		
	SELECT max(deployment_order)
 	INTO vRowCounter 
 	FROM  "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY"  where release_version=v_release_version;
 
	FOR vCounter IN 1..:vRowCounter DO
			
			update "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 
			set result='Execution in progress'
			where release_version=v_release_version and deployment_order=vCounter;
			
			call cdis2_deployment_deployer(v_release_version,vCounter,exec_log);
			select exec_log from dummy; 
			
			-- update status of execution - pass/fail
			update "CDIS_CORE"."CDIS2_DEPLOYMENT_DEPLOY" 
			set result=ifnull(exec_log,'Executed successfully')
			where release_version=v_release_version and deployment_order=vCounter;
		
	END FOR;	
		
	end if;
	
	delete from "CDIS_CORE"."CDIS2_DEPLOYMENT_DEFINITION";
	
end if;

END;