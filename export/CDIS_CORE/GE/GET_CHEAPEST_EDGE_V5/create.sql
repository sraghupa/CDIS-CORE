CREATE PROCEDURE get_cheapest_edge_v5 (
                 --IN i_tab ttype_nomatch_perma, 
                 OUT o_tab ttype_test2
)
LANGUAGE GRAPH READS SQL DATA AS
BEGIN
--  INTEGER i = :i_tab.nmkey[1L];
  GRAPH g = GRAPH("CDIS_CORE", "GRAPH_AMAT");
  GRAPH s1 = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"=='NO-MATCH');
  GRAPH g1 = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"!='NO-MATCH');
  int KEY_CHEAP_COST=9999999;
  int KEY_CHEAP=0;
  EDGE ed= EDGE(:G1,1);
  varchar PERMA_MATCH_ID1;
  varchar PERMA_MATCH_ID2;
  
  ALTER g1 ADD TEMPORARY EDGE ATTRIBUTE(VARCHAR IS_DELETED='N');
  
  FOREACH e IN EDGES(:s1){
    if (is_Reachable(:G1,VERTEX(:G1,:e.PERMA_MATCH_ID1),VERTEX(:G1,:e.PERMA_MATCH_ID2))) {
      KEY_CHEAP_COST=9999999;
      KEY_CHEAP=0;
      WeightedPath<BigInt> SP= Shortest_Path(:G1,VERTEX(:G1,:e.PERMA_MATCH_ID1),VERTEX(:G1,:e.PERMA_MATCH_ID2));
      Sequence<EDGE> S =Edges(:SP);
      FOREACH ge IN (:S) {
  	  if(:KEY_CHEAP_COST>:ge."MATCH_SCORE" or :ge.IS_DELETED=='Y'){
  	  	KEY_CHEAP = :ge."KEY";
  	  	KEY_CHEAP_COST = :ge."MATCH_SCORE";
  	  	PERMA_MATCH_ID1 = :ge."PERMA_MATCH_ID1";
  	  	PERMA_MATCH_ID2 = :ge."PERMA_MATCH_ID2";
  	  	}
      }
    --if (:KEY_CHEAP!=0) {
  	ed=EDGE(:G1,:KEY_CHEAP);
  	ed.IS_DELETED='Y';
  	--}
    }
    }
    
    o_tab = SELECT :e."KEY",:e.IS_DELETED FOREACH e IN EDGES(:g1);
  
END;