CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_ADD_NO_MATCHES_CS_CMAT ()
LANGUAGE SQLSCRIPT
AS
BEGIN 

insert into CDIS_CORE.GRAPH_EDGES_CS_CMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_CMAT.nextval, * 
       from (select distinct
       ACC_CON_ID2,ACC_CON_ID1,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_CS_CMAT DT
       inner join "CDIS_CORE"."GRAPH_SCC_CS_CMAT" GM1 ON DT.ACC_CON_ID2=GM1.PERMA_MATCH_ID
       inner join "CDIS_CORE"."GRAPH_SCC_CS_CMAT" GM2 ON DT.ACC_CON_ID1=GM2.PERMA_MATCH_ID
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_cs_CMAT) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_cs_CMAT)) and GM1.component=GM2.component
       );

insert into CDIS_CORE.GRAPH_EDGES_CS_CMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_CMAT.nextval, * 
       from (select distinct
       ACC_CON_ID1,ACC_CON_ID2,'NO-MATCH',100 
       from CDIS_CORE.DT_NOMATCH_CS_CMAT DT
       inner join "CDIS_CORE"."GRAPH_SCC_CS_CMAT" GM1 ON DT.ACC_CON_ID2=GM1.PERMA_MATCH_ID
       inner join "CDIS_CORE"."GRAPH_SCC_CS_CMAT" GM2 ON DT.ACC_CON_ID1=GM2.PERMA_MATCH_ID
       where (ACC_CON_ID1 in (select perma_match_id from graph_vertices_cs_CMAT) and  ACC_CON_ID2 in (select perma_match_id from graph_vertices_cs_CMAT)) and GM1.component=GM2.component
       );
commit;

END;