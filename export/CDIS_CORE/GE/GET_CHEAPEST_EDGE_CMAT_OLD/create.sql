CREATE PROCEDURE cdis_core.GET_CHEAPEST_EDGE_CMAT_OLD (IN SRC_KEY varchar(100),TRG_KEY varchar(100),OUT KEY_CHEAP int, OUT PERMA_MATCH_ID1 varchar(100), OUT PERMA_MATCH_ID2 varchar(100))
LANGUAGE GRAPH READS SQL DATA AS
BEGIN
  Graph G= Graph("CDIS_CORE","GRAPH_CMAT");
  int KEY_CHEAP_COST=9999999;
  KEY_CHEAP=0;
  PERMA_MATCH_ID1='';
  PERMA_MATCH_ID2='';

    Vertex SRC = Vertex(:G,:SRC_KEY);
    Vertex TRG = Vertex(:G,:TRG_KEY);
    
    if (is_Reachable(:G,:SRC,:TRG) ) {
      WeightedPath<BigInt> SP= Shortest_Path(:G,:SRC,:TRG);
      Sequence<EDGE> S =Edges(:SP);
      FOREACH ge IN (:S) {
  	  if(:KEY_CHEAP_COST>:ge."MATCH_SCORE"){
  	  	KEY_CHEAP = :ge."KEY";
  	  	KEY_CHEAP_COST = :ge."MATCH_SCORE";
  	  	PERMA_MATCH_ID1 = :ge."PERMA_MATCH_ID1";
  	  	PERMA_MATCH_ID2 = :ge."PERMA_MATCH_ID2";
  	  	}
      }
    }
END;