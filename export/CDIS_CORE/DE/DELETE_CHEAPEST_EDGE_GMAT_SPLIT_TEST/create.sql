CREATE PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_GMAT_SPLIT_TEST()
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE dist int=0;
  DECLARE maxdist int;
  DECLARE TT_NO_MATCH_DISTANCE_GMAT TTYPE_DISTANCE;
 
 CREATE LOCAL TEMPORARY TABLE "#GRAPH_EDGES_GMAT_SPLIT" ("KEY" INTEGER CS_INT NOT NULL ,
	 "PERMA_MATCH_ID1" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID2" VARCHAR(100) NOT NULL ,
	 "TYPE" VARCHAR(100),
	 "MATCH_SCORE" INTEGER CS_INT,
	 UNIQUE BTREE ("KEY"))
;
  

  call LOAD_GRAPH_ADD_NO_MATCHES_GMAT_SPLIT();

  call GET_NO_MATCH_DISTANCE_GMAT_SPLIT(:TT_GMAT_DIST);
  select c into maxdist from(select IFNULL(max(DISTANCE),0) as c FROM :TT_GMAT_DIST);
 
  
  --WHILE dist<maxdist
  --do 
    -- Reset the variable, so we can detect getting no records in the next step. 
    --select c into dist from(select IFNULL(min(DISTANCE),0) as c FROM :TT_GMAT_DIST WHERE DISTANCE>:dist);

    -- Finde Kanten mit dem kleinsten MatchScore
    --call GET_CHEAPEST_EDGE_GMAT_SPLIT(:dist, :TTYPE_KEY_DELETED);    
    
    -- Selbstreferenz erzeugen, da sonst nach dem Löschen der Kanten Abbruch in der Prozedur get_cheapest_edge
    --insert into CDIS_CORE.GRAPH_EDGES_GMAT_SPLIT 
    --  select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT_SPLIT.nextval, * 
     --  from (select distinct
    --   PERMA_MATCH_ID1,PERMA_MATCH_ID1,'SELF',100 
     --  from CDIS_CORE.GRAPH_EDGES_GMAT_SPLIT where "KEY" in (select key from :TTYPE_KEY_DELETED));

  --  insert into CDIS_CORE.GRAPH_EDGES_GMAT_SPLIT 
    --   select CDIS_CORE.SEQ_GRAPH_EDGES_GMAT_SPLIT.nextval, * 
    --   from (select distinct
    --   PERMA_MATCH_ID2,PERMA_MATCH_ID2,'SELF',100 
    --  from CDIS_CORE.GRAPH_EDGES_GMAT_SPLIT where "KEY" in (select key from :TTYPE_KEY_DELETED));
    
    -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)
--	DELETE FROM "#GRAPH_EDGES_GMAT_SPLIT";
--	INSERT INTO "#GRAPH_EDGES_GMAT_SPLIT"
--	SELECT * FROM GRAPH_EDGES_GMAT_SPLIT;
--	delete from GRAPH_EDGES_GMAT_SPLIT where (PERMA_MATCH_ID1,PERMA_MATCH_ID2) IN (select PERMA_MATCH_ID1,PERMA_MATCH_ID2 FROM #GRAPH_EDGES_GMAT_SPLIT WHERE "KEY" IN(select "KEY" from :TTYPE_KEY_DELETED)) ;
--	delete from GRAPH_EDGES_GMAT_SPLIT where (PERMA_MATCH_ID2,PERMA_MATCH_ID1) IN (select PERMA_MATCH_ID1,PERMA_MATCH_ID2 FROM #GRAPH_EDGES_GMAT_SPLIT WHERE "KEY" IN(select "KEY" from :TTYPE_KEY_DELETED)) ;
	commit;

--  END WHILE; 
  
 -- delete from GRAPH_EDGES_GMAT_SPLIT where type = 'NO-MATCH';
  
END;