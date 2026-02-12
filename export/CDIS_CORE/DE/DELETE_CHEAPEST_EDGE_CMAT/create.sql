CREATE PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_CMAT()
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE dist int=0;
  DECLARE maxdist int;
  DECLARE TT_NO_MATCH_DISTANCE_CMAT TTYPE_DISTANCE;

  call LOAD_GRAPH_ADD_NO_MATCHES_CMAT();
  call GET_NO_MATCH_DISTANCE_CMAT(:TT_CMAT_DIST);
  select c into maxdist from(select IFNULL(max(DISTANCE),0) as c FROM :TT_CMAT_DIST);
 
  
  WHILE dist<maxdist
  do 
    -- Reset the variable, so we can detect getting no records in the next step. 
    select c into dist from(select IFNULL(min(DISTANCE),0) as c FROM :TT_CMAT_DIST WHERE DISTANCE>:dist);

    -- Finde Kanten mit dem kleinsten MatchScore
    call GET_CHEAPEST_EDGE_CMAT(:dist, :TTYPE_KEY_DELETED);    
    
    -- Selbstreferenz erzeugen, da sonst nach dem Löschen der Kanten Abbruch in der Prozedur get_cheapest_edge
    insert into CDIS_CORE.GRAPH_EDGES_CMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID1,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_CMAT where "KEY" in (select key from :TTYPE_KEY_DELETED));

    insert into CDIS_CORE.GRAPH_EDGES_CMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID2,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_CMAT where "KEY" in (select key from :TTYPE_KEY_DELETED));
    
    -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)
	delete from CDIS_CORE.GRAPH_EDGES_CMAT where "KEY" in (select key from :TTYPE_KEY_DELETED);
	commit;

  END WHILE; 
  
  delete from GRAPH_EDGES_CMAT where type = 'NO-MATCH';
  
END;