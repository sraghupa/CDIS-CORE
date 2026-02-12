CREATE PROCEDURE GET_NO_MATCH_DISTANCE (
                 --IN i_tab ttype_nomatch_perma, 
                 OUT o_tab ttype_test_DIST
)
LANGUAGE GRAPH READS SQL DATA AS
BEGIN
--  INTEGER i = :i_tab.nmkey[1L];
  GRAPH g = GRAPH("CDIS_CORE", "GRAPH_AMAT");
  GRAPH s1 = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"=='NO-MATCH');
  GRAPH g1 = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"!='NO-MATCH');
  ALTER s1 ADD TEMPORARY EDGE ATTRIBUTE(BIGINT DISTANCE) ;
  
  --ALTER g ADD TEMPORARY VERTEX ATTRIBUTE(INTEGER ATTR = :i);
  FOREACH e IN EDGES(:s1){
    if (is_Reachable(:G1,VERTEX(:G1,:e.PERMA_MATCH_ID1),VERTEX(:G1,:e.PERMA_MATCH_ID2))) {
      WeightedPath<BigInt> SP= Shortest_Path(:G1,VERTEX(:G1,:e.PERMA_MATCH_ID1),VERTEX(:G1,:e.PERMA_MATCH_ID2));
      e.distance=length(:SP);
    }
    }
    o_tab = SELECT :v."KEY",:v.PERMA_MATCH_ID1,:v.PERMA_MATCH_ID2,:v.distance FOREACH v IN EDGES(:s1);
    
END;