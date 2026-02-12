CREATE PROCEDURE get_cheapest_edge_gmat_split (IN in_distance bigint, OUT o_tab TTYPE_KEY_DELETED)
LANGUAGE GRAPH READS SQL DATA AS
BEGIN

  GRAPH g = GRAPH("CDIS_CORE", "GRAPH_GMAT_SPLIT");
  GRAPH nm = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"=='NO-MATCH');
  GRAPH m  = Subgraph(:g , v IN EDGES(:g) WHERE :v."TYPE"!='NO-MATCH');
  
  int KEY_CHEAP_COST=9999999;
  int KEY_CHEAP=0;
  
  ALTER m ADD TEMPORARY EDGE ATTRIBUTE(VARCHAR IS_DELETED='N');
  
  FOREACH e IN EDGES(:nm){
    
    if (is_Reachable(:m,VERTEX(:m,:e.PERMA_MATCH_ID1),VERTEX(:m,:e.PERMA_MATCH_ID2))) {
      KEY_CHEAP_COST=9999999;
      KEY_CHEAP=0;
      WeightedPath<BigInt> SP= Shortest_Path(:m,VERTEX(:m,:e.PERMA_MATCH_ID1),VERTEX(:m,:e.PERMA_MATCH_ID2));
      Sequence<EDGE> S =Edges(:SP);
      
      FOREACH ge IN (:S) {
  	    if(( LENGTH(:SP) == :in_distance) 

  	    and (:KEY_CHEAP_COST>:ge."MATCH_SCORE" 
  	        or :ge.IS_DELETED=='Y')){

  	  	  KEY_CHEAP = :ge."KEY";
  	  	  KEY_CHEAP_COST = :ge."MATCH_SCORE";
  	    }
      }
      if (:KEY_CHEAP!=0) {
  	    EDGE ed=EDGE(:m,:KEY_CHEAP);
  	    ed.IS_DELETED='Y';
  	    MULTISET<EDGE> m_del=EDGES(:m,SOURCE(:ed),TARGET(:ed));
  	    MULTISET<EDGE> m_del2=EDGES(:m,TARGET(:ed),SOURCE(:ed));
  	    FOREACH edg IN (:m_del) {edg.IS_DELETED='Y';
  	    }
  	    FOREACH edg IN (:m_del2) {edg.IS_DELETED='Y';
  	    }
      }
    }
  }
    
  GRAPH del = Subgraph(:m , v IN EDGES(:m) WHERE :v."IS_DELETED"=='Y');
  o_tab = SELECT :e."KEY",:e.IS_DELETED FOREACH e IN EDGES(:del);
  
END;