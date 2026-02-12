CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_VEEVA_MDM_AMAT (IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VEEVA_MDM_VERTICES_AMAT';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VEEVA_MDM_EDGES_AMAT';


execute immediate 
'insert into CDIS_CORE.GRAPH_VEEVA_MDM_VERTICES_AMAT 
     select distinct name
     from(
       select distinct PERMA_MATCH_ID1 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       union
       select distinct PERMA_MATCH_ID2 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
      )
';

execute immediate 
'insert into CDIS_CORE.GRAPH_VEEVA_MDM_EDGES_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_VEEVA_MDM_AMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID1,''FROM'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';

execute immediate 
'insert into CDIS_CORE.GRAPH_VEEVA_MDM_EDGES_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_VEEVA_MDM_AMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID2,''TO'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';
commit;

END;