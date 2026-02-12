CREATE PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_AMAT_V5()
LANGUAGE SQLSCRIPT
AS
BEGIN 
  DECLARE v_query VARCHAR(1000);
  DECLARE PERMA_MATCH_ID1 varchar(255);
  DECLARE PERMA_MATCH_ID2 varchar(255);
  DECLARE m int=0;
  DECLARE a1 varchar(100)='';
  DECLARE a2 varchar(100)='';
  DECLARE anz int;
  DECLARE count int;
  DECLARE dist int=0;
  DECLARE maxdist int;
  DECLARE TT_AMAT_DIST ttype_test_DIST;
  create local temporary table #TT_AMAT("PERMA_MATCH_ID" VARCHAR(255));
  create local temporary table #TT_LOOP("KEY" VARCHAR(255),
	 "MATCH_LEVEL" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID1" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID2" VARCHAR(100) NOT NULL ,
	 UNIQUE ("KEY"));

  
  call GET_NO_MATCH_DISTANCE(:TT_AMAT_DIST);
  
  select * from :TT_AMAT_DIST;
 
  select c into maxdist from(select IFNULL(max(DISTANCE),0) as c FROM :TT_AMAT_DIST);
  
  select :maxdist,'MAXDIST' from dummy;
  WHILE dist<maxdist
  do -- Reset the variable, so we can detect getting no records in the next step. 
	
     select c into dist from(select IFNULL(min(DISTANCE),0) as c FROM :TT_AMAT_DIST WHERE DISTANCE>:dist);
    
    
    select :dist,'DIST' from dummy;
     -- Suche Kante mit dem kleinsten MatchScore
     --call GET_CHEAPEST_EDGE_AMAT(:PERMA_MATCH_ID1,:PERMA_MATCH_ID2 ,:m, :a1, :a2);
    
    /*
     -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)
	 if length(:m)>0 then
     	execute immediate 
      	'delete from CDIS_CORE.GRAPH_EDGES_AMAT where (PERMA_MATCH_ID1 = '''|| :a1 || ''' and PERMA_MATCH_ID2 = '''|| :a2 || ''') or (PERMA_MATCH_ID1 = '''|| :a2 || ''' and PERMA_MATCH_ID2 = '''|| :a1 || ''');';
      END IF;
    END IF;
    END IF;
*/
  END WHILE; 
END;