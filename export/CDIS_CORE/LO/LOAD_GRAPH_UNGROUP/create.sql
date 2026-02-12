CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_UNGROUP ()													
LANGUAGE SQLSCRIPT													
AS													
BEGIN 													
													
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_CDIS_UNGROUP';													
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_CDIS_UNGROUP';													
													
													
execute immediate 													
'insert into CDIS_CORE.GRAPH_VERTICES_CDIS_UNGROUP 													
     select distinct PERMA_MATCH_ID,GR_ID 													
     from(													
       select DISTINCT PERMA_MATCH_ID, GR_ID from CDIS_CORE.TT_UDM_KEY_MAP_PERMA_GMAT WHERE GR_ID IN(
       SELECT GR_ID FROM S_CDIS_UNGROUPING)
      )													
';													
													
execute immediate 													
'insert into CDIS_CORE.GRAPH_EDGES_CDIS_UNGROUP													
       select CDIS_CORE.SEQ_GRAPH_EDGES_CDIS_UNGROUP.nextval, * 													
       from (select distinct													
       PERMA_MATCH_ID2,PERMA_MATCH_ID1,''FROM'',MATCH_SCORE 													
       from "CDIS_CORE"."S_CDIS_UNGROUPING_GRAPH_PREP" 												
       )';													
													
execute immediate 													
'insert into CDIS_CORE.GRAPH_EDGES_CDIS_UNGROUP													
       select CDIS_CORE.SEQ_GRAPH_EDGES_CDIS_UNGROUP.nextval, * 													
       from (select distinct													
       PERMA_MATCH_ID1,PERMA_MATCH_ID2,''TO'',MATCH_SCORE 													
       from CDIS_CORE.S_CDIS_UNGROUPING_GRAPH_PREP													
       )';													
commit;													
													
END;