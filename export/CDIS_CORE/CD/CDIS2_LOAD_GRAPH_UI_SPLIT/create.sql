CREATE  PROCEDURE CDIS_CORE.CDIS2_LOAD_GRAPH_UI_SPLIT	
	
LANGUAGE SQLSCRIPT	
AS	
BEGIN 	
	
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_UI_SPLIT';	
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_UI_SPLIT';	
execute immediate 'DELETE FROM CDIS_CORE.CDIS2_SPLIT_UI_COMPONENT 
                  WHERE GR_ID IN(SELECT GR_ID FROM S_MEX)';
	
	
execute immediate 	
'insert into CDIS_CORE.GRAPH_VERTICES_UI_SPLIT
       (select distinct PERMA_MATCH_ID  from TT_UDM_KEY_MAP_PERMA_MEX 
       where GR_ID in (select distinct GR_ID from S_MEX)
      )';
      	
 execute immediate     	
	'insert into CDIS_CORE.GRAPH_EDGES_UI_SPLIT
select CDIS_CORE.SEQ_GRAPH_EDGES_UI_SPLIT.nextval, * 
       from(
select PERMA_MATCH_ID2,PERMA_MATCH_ID1,''FROM'',MATCH_SCORE  from "CDIS_CORE"."UDM_MEX_DETAILS" 
where 
perma_match_id1 in(select perma_match_id from GRAPH_VERTICES_UI_SPLIT)
and perma_match_id2 in(select perma_match_id from GRAPH_VERTICES_UI_SPLIT) and is_active=''Y'')';
 
 execute immediate
'insert into CDIS_CORE.GRAPH_EDGES_UI_SPLIT
select CDIS_CORE.SEQ_GRAPH_EDGES_UI_SPLIT.nextval, * 
       from(
select PERMA_MATCH_ID1,PERMA_MATCH_ID2,''TO'',MATCH_SCORE  from "CDIS_CORE"."UDM_MEX_DETAILS" 
where 
perma_match_id1 in(select perma_match_id from GRAPH_VERTICES_UI_SPLIT)
and perma_match_id2 in(select perma_match_id from GRAPH_VERTICES_UI_SPLIT) and is_active=''Y'')';

commit;	
	
END;