CREATE  PROCEDURE CDIS_CORE.LOAD_GRAPH_P08_PMD 
(IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_P08_PMD';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_P08_PMD';


execute immediate 
'insert into CDIS_CORE.GRAPH_VERTICES_P08_PMD(ACC_CON_ID) 
     select distinct ACC_CON_ID
     from(
       select distinct ACC_CON_ID_P08 as ACC_CON_ID from CDIS_CORE.DELTA_MATCH_EDGES_ALL_P08_PMD WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       union
       select distinct ACC_CON_ID_PMD as ACC_CON_ID from CDIS_CORE.DELTA_MATCH_EDGES_ALL_P08_PMD WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
      )
';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_P08_PMD 
       select CDIS_CORE.SEQ_GRAPH_EDGES_P08_PMD.nextval, * 
       from (select distinct
       ACC_CON_ID_PMD,ACC_CON_ID_P08,''FROM'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_P08_PMD 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_P08_PMD
       select CDIS_CORE.SEQ_GRAPH_EDGES_P08_PMD.nextval, * 
       from (select distinct
       ACC_CON_ID_P08,ACC_CON_ID_PMD,''TO'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_P08_PMD 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';
commit;

END;