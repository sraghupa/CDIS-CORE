CREATE  PROCEDURE CDIS_CORE.LOAD_GRAPH_C360_SUBGROUP (IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_C360_SUBGROUP';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_C360_SUBGROUP';


execute immediate 
'insert into CDIS_CORE.GRAPH_VERTICES_C360_SUBGROUP(PERMA_MATCH_ID) 
     select distinct PERMA_MATCH_ID
     from(
       select distinct PERMA_MATCH_ID1 as PERMA_MATCH_ID from CDIS_CORE.DELTA_MATCH_EDGES_ALL_360_SUBGROUP WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       union
       select distinct PERMA_MATCH_ID2 as PERMA_MATCH_ID from CDIS_CORE.DELTA_MATCH_EDGES_ALL_360_SUBGROUP WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
      )
';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_C360_SUBGROUP 
       select CDIS_CORE.SEQ_GRAPH_EDGES_C360_SUBGROUP.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID1,''FROM'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_360_SUBGROUP 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_C360_SUBGROUP
       select CDIS_CORE.SEQ_GRAPH_EDGES_C360_SUBGROUP.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID2,''TO'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_360_SUBGROUP 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';
commit;

END;