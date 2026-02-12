CREATE PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_CS_AMAT()
LANGUAGE SQLSCRIPT
AS
BEGIN 

  DECLARE dist int=0;
  DECLARE maxdist int;
  DECLARE TT_NO_MATCH_DISTANCE_CS_AMAT TTYPE_DISTANCE;
  
  CREATE LOCAL TEMPORARY TABLE "#GRAPH_EDGES_CS_AMAT" ("KEY" INTEGER CS_INT NOT NULL ,
	 "PERMA_MATCH_ID1" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID2" VARCHAR(100) NOT NULL ,
	 "TYPE" VARCHAR(100),
	 "MATCH_SCORE" INTEGER CS_INT,
	 UNIQUE BTREE ("KEY"))
;

  call LOAD_GRAPH_ADD_NO_MATCHES_CS_AMAT();
  call GET_NO_MATCH_DISTANCE_CS_AMAT(:TT_AMAT_DIST);
  select c into maxdist from(select IFNULL(max(DISTANCE),0) as c FROM :TT_AMAT_DIST);
  update GRAPH_EDGES_CS_AMAT set TYPE='NO-MATCH-ON-HOLD' where TYPE='NO-MATCH';
  
  WHILE dist<maxdist
  do 
    -- Reset the variable, so we can detect getting no records in the next step. 
    select c into dist from(select IFNULL(min(DISTANCE),0) as c FROM :TT_AMAT_DIST WHERE DISTANCE>:dist);
    
    update GRAPH_EDGES_CS_AMAT set TYPE='NO-MATCH-ON-HOLD' where TYPE='NO-MATCH';
    update TT set TYPE='NO-MATCH' from GRAPH_EDGES_CS_AMAT TT
    inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM1 ON TT.PERMA_MATCH_ID1=GM1.PERMA_MATCH_ID
    inner join "CDIS_CORE"."GRAPH_SCC_CS_AMAT" GM2 ON TT.PERMA_MATCH_ID2=GM2.PERMA_MATCH_ID
    where TYPE='NO-MATCH-ON-HOLD' and "KEY" IN(select "KEY" from :TT_AMAT_DIST where DISTANCE=:dist) and GM1.component=GM2.component;

    -- Finde Kanten mit dem kleinsten MatchScore
    call GET_CHEAPEST_EDGE_CS_AMAT(:dist, :TTYPE_KEY_DELETED);    
    
    -- Selbstreferenz erzeugen, da sonst nach dem Löschen der Kanten Abbruch in der Prozedur get_cheapest_edge
    insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_AMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID1,PERMA_MATCH_ID1,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_CS_AMAT where "KEY" in (select key from :TTYPE_KEY_DELETED));

    insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT 
       select CDIS_CORE.SEQ_GRAPH_EDGES_CS_AMAT.nextval, * 
       from (select distinct
       PERMA_MATCH_ID2,PERMA_MATCH_ID2,'SELF',100 
       from CDIS_CORE.GRAPH_EDGES_CS_AMAT where "KEY" in (select key from :TTYPE_KEY_DELETED));
    
    -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)

DELETE FROM "#GRAPH_EDGES_CS_AMAT";
	INSERT INTO "#GRAPH_EDGES_CS_AMAT"
	SELECT * FROM GRAPH_EDGES_CS_AMAT;
	delete from GRAPH_EDGES_CS_AMAT where (PERMA_MATCH_ID1,PERMA_MATCH_ID2) IN (select PERMA_MATCH_ID1,PERMA_MATCH_ID2 FROM #GRAPH_EDGES_CS_AMAT WHERE "KEY" IN(select "KEY" from :TTYPE_KEY_DELETED));
	delete from GRAPH_EDGES_CS_AMAT where (PERMA_MATCH_ID2,PERMA_MATCH_ID1) IN (select PERMA_MATCH_ID1,PERMA_MATCH_ID2 FROM #GRAPH_EDGES_CS_AMAT WHERE "KEY" IN(select "KEY" from :TTYPE_KEY_DELETED));
	commit;


  END WHILE; 
  
  delete from GRAPH_EDGES_CS_AMAT where type = 'NO-MATCH';
  
END;