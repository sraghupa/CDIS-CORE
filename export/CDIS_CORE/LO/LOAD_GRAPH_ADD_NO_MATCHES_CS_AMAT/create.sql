CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_ADD_NO_MATCHES_CS_AMAT ()
LANGUAGE SQLSCRIPT
AS
BEGIN 

insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_AMAT.nextval, * 
       from (select distinct
       ACC_CON_ID2,ACC_CON_ID1,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_CS_AMAT DT
       inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM1 ON DT.ACC_CON_ID2=GM1.PERMA_MATCH_ID
       inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM2 ON DT.ACC_CON_ID1=GM2.PERMA_MATCH_ID
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_cs_amat) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_cs_amat)) and GM1.component=GM2.component
       );

insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_AMAT.nextval, * 
       from (select distinct
       ACC_CON_ID1,ACC_CON_ID2,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_CS_AMAT DT
       inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM1 ON DT.ACC_CON_ID2=GM1.PERMA_MATCH_ID
       inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM2 ON DT.ACC_CON_ID1=GM2.PERMA_MATCH_ID
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_cs_amat) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_cs_amat)) and GM1.component=GM2.component
       );
commit;

END;