CREATE PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_GMAT_ACCOUNT(IN p_match_score DECIMAL(10,2))
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE dist int=0;
  DECLARE maxdist int;
  DECLARE TT_NO_MATCH_DISTANCE_GMAT TTYPE_DISTANCE;

  call LOAD_GRAPH_ADD_NO_MATCHES_GMAT_ACCOUNT();

  call GET_NO_MATCH_DISTANCE_GMAT_ACCOUNT(:TT_GMAT_DIST);
  select c into maxdist from(select IFNULL(max(DISTANCE),0) as c FROM :TT_GMAT_DIST);
 
  
  WHILE dist<maxdist
  do 
    -- Reset the variable, so we can detect getting no records in the next step. 
    select c into dist from(select IFNULL(min(DISTANCE),0) as c FROM :TT_GMAT_DIST WHERE DISTANCE>:dist);

    -- Finde Kanten mit dem kleinsten MatchScore
    call GET_CHEAPEST_EDGE_GMAT_ACCOUNT(:dist, :TTYPE_KEY_DELETED);    
    
    -- Selbstreferenz erzeugen, da sonst nach dem Löschen der Kanten Abbruch in der Prozedur get_cheapest_edge
    insert into CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID1,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT where "KEY" in (select key from :TTYPE_KEY_DELETED));

    insert into CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID2,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT where "KEY" in (select key from :TTYPE_KEY_DELETED));
    
    -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)
	delete from CDIS_CORE.GRAPH_EDGES_GMAT_ACCOUNT where "KEY" in (select key from :TTYPE_KEY_DELETED) and MATCH_SCORE <:p_match_score;
	commit;

  END WHILE; 
  
  delete from GRAPH_EDGES_GMAT_ACCOUNT where type = 'NO-MATCH';
  
END;