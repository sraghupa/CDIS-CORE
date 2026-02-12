CREATE PROCEDURE CDIS_CORE.CDIS2_MISSING_DATA (IN p_source_system_lk nvarchar(255),IN p_source_system nvarchar(255),IN p_cdis_entity nvarchar(30))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

declare v_search_column nvarchar(255);
declare v_search_table nvarchar(255);
declare v_execute nvarchar(500);

CREATE local temporary TABLE #data_lookup (
  step nvarchar(30),source_system_lk nvarchar(255),source_system nvarchar(255), cdis_entity nvarchar(30),search_column nvarchar(255),search_table nvarchar(255)
 );
 
 CREATE local temporary TABLE #data_results (
  step nvarchar(30),source_system nvarchar(255),search_table nvarchar(255),cdis_entity nvarchar(30),source_system_lk nvarchar(255),info nvarchar(255)
 );
 
 delete from  #data_results;
 delete from  #data_lookup;
 
 insert into #data_lookup
 select distinct step,:p_source_system_lk as source_system_lk,:p_source_system as source_system,:P_cdis_entity as cdis_entity,source_id as search_column,lookup_table as search_table 
 from cdis_core.tt_proc_data_lookup where source = :p_source_system  and CDIS_entity=:p_cdis_entity;
 
 
 -- step 1: Check in CDIS_CORE
 select search_column into v_search_column from #data_lookup where step='CDIS_CORE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 select search_table into v_search_table from #data_lookup where step='CDIS_CORE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 
 v_execute  := 'insert into #data_results select distinct tt.step,tt.source,tt.lookup_table,tt.cdis_entity,'||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||', case when search_table.'||v_search_column||' is null then ''Not available'' else ''Available'' end as info from cdis_core.tt_proc_data_lookup tt left join ' || v_search_table ||' search_table on search_table.'||v_search_column||'='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||' where tt.step=''CDIS_CORE'' and tt.source='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||:p_source_system||substring(ESCAPE_SINGLE_QUOTES(''''),1,1);
 EXEC v_execute;
 
 -- step 2: Check in CDIS_STAGE
 select search_column into v_search_column from #data_lookup where step='CDIS_STAGE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 select search_table into v_search_table from #data_lookup where step='CDIS_STAGE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 
 v_execute  := 'insert into #data_results select distinct tt.step,tt.source,tt.lookup_table,tt.cdis_entity,'||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||', case when search_table.'||v_search_column||' is null then ''Not available'' else ''Available'' end as info from cdis_core.tt_proc_data_lookup tt left join ' || v_search_table ||' search_table on search_table.'||v_search_column||'='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||' where tt.step=''CDIS_STAGE'' and tt.source='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||:p_source_system||substring(ESCAPE_SINGLE_QUOTES(''''),1,1);
 
  EXEC v_execute;
 
 -- step 3: check in source (if possible)
 select search_column into v_search_column from #data_lookup where step='PRESTAGE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 select search_table into v_search_table from #data_lookup where step='PRESTAGE' and source_system=:p_source_system and CDIS_entity=:p_cdis_entity;
 
 v_execute  := 'insert into #data_results select distinct tt.step,tt.source,tt.lookup_table,tt.cdis_entity,'||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||', case when search_table.'||v_search_column||' is null then ''Not available'' else ''Available'' end as info from cdis_core.tt_proc_data_lookup tt left join ' || v_search_table ||' search_table on search_table.'||v_search_column||'='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||p_source_system_lk||substring(ESCAPE_SINGLE_QUOTES(''''),1,1) ||' where tt.step=''PRESTAGE'' and tt.source='||substring(ESCAPE_SINGLE_QUOTES(''''),1,1)||:p_source_system||substring(ESCAPE_SINGLE_QUOTES(''''),1,1);

  EXEC v_execute;

 -- generate final results: Where is record (not) available?
 select * from #data_results order by 5,1,2;
 
END;