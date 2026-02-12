CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_GMAT_CONTACT (IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255), IN P_ENTITY_TYPE NVARCHAR(30) )
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_GMAT_CONTACT';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_GMAT_CONTACT';


execute immediate 
'insert into CDIS_CORE.GRAPH_VERTICES_GMAT_CONTACT
     select distinct name, ''''
     from(
       select distinct PERMA_MATCH_ID1 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||''' and entity_type='''||P_ENTITY_TYPE||'''
       union
       select distinct PERMA_MATCH_ID2 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||''' and entity_type='''||P_ENTITY_TYPE||'''
      )
';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_GMAT_CONTACT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID1,''FROM'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||''' and entity_type='''||P_ENTITY_TYPE||'''
       )';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_GMAT_CONTACT
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID2,''TO'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||''' and entity_type='''||P_ENTITY_TYPE||'''
       )';
commit;

END;