CREATE PROCEDURE CDIS_CORE.LOAD_GRAPH_CONTRACT (IN p_GR_ID DECIMAL(34,0), IN p_THRESHOLD INTEGER)																				
LANGUAGE SQLSCRIPT																				
AS																				
BEGIN 																				
																				
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_CONTRACT';																				
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_CONTRACT';																				
																				
																				
																			
insert into CDIS_CORE.GRAPH_VERTICES_CONTRACT 																				
     select distinct name, ''																				
     from(																				
       select distinct PERMA_MATCH_ID1 as name from CDIS_CORE.UDM_MEX_EDGES WHERE GR_ID =p_GR_ID																		
       union																				
       select distinct PERMA_MATCH_ID2 as name from CDIS_CORE.UDM_MEX_EDGES WHERE GR_ID =p_GR_ID																				
      )																		
;																				
																			
insert into CDIS_CORE.GRAPH_EDGES_CONTRACT 																				
       select CDIS_CORE.SEQ_GRAPH_EDGES_CONTRACT.nextval, * 																				
       from (select distinct																				
       PERMA_MATCH_ID2,PERMA_MATCH_ID1,'FROM',MATCH_SCORE 																				
       from CDIS_CORE.UDM_MEX_EDGES 																				
       WHERE GR_ID =p_GR_ID AND MATCH_SCORE>=p_THRESHOLD													
       );																				
																				
																			
insert into CDIS_CORE.GRAPH_EDGES_CONTRACT 																				
       select CDIS_CORE.SEQ_GRAPH_EDGES_CONTRACT.nextval, * 																				
       from (select distinct																				
       PERMA_MATCH_ID1,PERMA_MATCH_ID2,'TO',MATCH_SCORE 																				
       from CDIS_CORE.UDM_MEX_EDGES 																			
       WHERE GR_ID =p_GR_ID AND MATCH_SCORE>=p_THRESHOLD		);																																							
																				
END;