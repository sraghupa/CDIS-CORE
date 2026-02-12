CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_PERMA (IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_PERMA';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_PERMA';


execute immediate 
'insert into CDIS_CORE.GRAPH_VERTICES_PERMA 
     select distinct name
     from(
       select distinct acc_con_id1 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL_PERMA WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       union
       select distinct acc_con_id2 as name from CDIS_CORE.DELTA_MATCH_EDGES_ALL_PERMA WHERE JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
      )
';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_PERMA
       select CDIS_CORE.SEQ_GRAPH_EDGES_PERMA.nextval, * 
       from (select distinct
       acc_con_id2,acc_con_id1,''FROM'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_PERMA
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';

execute immediate 
'insert into CDIS_CORE.GRAPH_EDGES_PERMA
       select CDIS_CORE.SEQ_GRAPH_EDGES_PERMA.nextval, * 
       from (select distinct
       acc_con_id1,acc_con_id2,''TO'',MATCH_SCORE 
       from CDIS_CORE.DELTA_MATCH_EDGES_ALL_PERMA 
       where JOB_ID='''||p_job_id||''' and calculated_by='''||p_calculated_by||'''
       )';
commit;

END;