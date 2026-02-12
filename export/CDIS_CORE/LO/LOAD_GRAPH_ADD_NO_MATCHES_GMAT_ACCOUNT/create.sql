CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_ADD_NO_MATCHES_GMAT_ACCOUNT ()
LANGUAGE SQLSCRIPT
AS
BEGIN 

insert into CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       ACC_CON_ID2,ACC_CON_ID1,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_GMAT 
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_gmat_account) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_gmat_account))
       );

insert into CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       ACC_CON_ID1,ACC_CON_ID2,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_GMAT 
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_gmat_account) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_gmat_account))
       );
commit;

END;