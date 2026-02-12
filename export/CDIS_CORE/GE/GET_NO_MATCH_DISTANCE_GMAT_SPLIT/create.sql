CREATE PROCEDURE GET_NO_MATCH_DISTANCE_GMAT_SPLIT (OUT o_tab TTYPE_DISTANCE)
LANGUAGE GRAPH READS SQL DATA AS
BEGIN

  GRAPH g = GRAPH("CDIS_CORE", "GRAPH_GMAT_SPLIT");
  GRAPH nm = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"=='NO-MATCH');
  GRAPH m = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"!='NO-MATCH');
  
  ALTER nm ADD TEMPORARY EDGE ATTRIBUTE(BIGINT DISTANCE) ;
  
  FOREACH e IN EDGES(:nm){
    if (is_Reachable(:m,VERTEX(:m,:e.PERMA_MATCH_ID1),VERTEX(:m,:e.PERMA_MATCH_ID2))) {
      WeightedPath<BigInt> SP= Shortest_Path(:m,VERTEX(:m,:e.PERMA_MATCH_ID1),VERTEX(:m,:e.PERMA_MATCH_ID2));
      e.distance=length(:SP);
    }
    }
    o_tab = SELECT :v."KEY",:v.PERMA_MATCH_ID1,:v.PERMA_MATCH_ID2,:v.distance FOREACH v IN EDGES(:nm);
    
END;