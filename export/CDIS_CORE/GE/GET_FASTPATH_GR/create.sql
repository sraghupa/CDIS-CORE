CREATE PROCEDURE GET_FASTPATH_GR ( OUT o_tab TTYPE_FASTPATH)
LANGUAGE GRAPH READS SQL DATA AS

BEGIN
  GRAPH g = GRAPH("CDIS_CORE", "GRAPH_GMAT");
  GRAPH s = Subgraph(:g , v IN VERTICES(:g) WHERE :v."GR_ID" == '');  
  varchar v_GR_ID_NEW='';
  double v_calc_match_score;
  double v_best_calc_match_score;
  int v_best_hop_distance;

  ALTER g ADD TEMPORARY VERTEX ATTRIBUTE(VARCHAR(100) "GR_ID_NEW");  
  
  -- For each Vertex with GR_ID='' do 
  FOREACH v IN VERTICES(:s){
    v_best_hop_distance=99999;
    v_best_calc_match_score=0.0;
    v_calc_match_score=0.0;
    v_GR_ID_NEW='';
    VERTEX vt=VERTEX(:g, :v."PERMA_MATCH_ID");

    -- shortest path with hop distance from the start vertex to each reachable vertex (the number of edges on the path)
    graph h2 = SHORTEST_PATHS_ONE_TO_ALL(:g, :vt, "HOP_DISTANCE",
    (EDGE e) => INT{ RETURN 1; });
    
    -- shortest path from the start vertex to each reachable vertex with the Sum of Match Scores
    graph h = SHORTEST_PATHS_ONE_TO_ALL(:g, :vt, "SUM_MATCH_SCORE",
    (EDGE e) => INT{ RETURN :e."MATCH_SCORE";  });

    -- Subgraph: for each shortest path do
    FOREACH ge IN VERTICES(:h) {

      VERTEX vt2 = VERTEX(:h2, :ge."PERMA_MATCH_ID");
      
      -- Calculate average Match Score
      if(:vt2."HOP_DISTANCE"!=0  and :ge.GR_ID != '') {
        v_calc_match_score = DOUBLE(:ge.SUM_MATCH_SCORE / :vt2."HOP_DISTANCE");

        -- notice GR_ID_NEW if best_calc_match_score
        if (   :v_best_calc_match_score < :v_calc_match_score 
          or  (:v_best_calc_match_score == :v_calc_match_score) and  :vt2."HOP_DISTANCE" < :v_best_hop_distance )
        {
          v_best_calc_match_score = :v_calc_match_score;
          v_best_hop_distance = :vt2."HOP_DISTANCE";
          v_GR_ID_NEW = :ge.GR_ID;  
        }
      }
    }
    
    vt.GR_ID_NEW= :v_GR_ID_NEW;
  }
  
  o_tab = SELECT :v1.PERMA_MATCH_ID, :v1.GR_ID, :v1.GR_ID_NEW FOREACH v1 IN VERTICES(:g);
    

--********************************* ggf. OBSOLET: alternative Lösung in 3 Schritten ********************************  
/*
 --================================================= 
 -- Step 1:
 -- Look for best neighbour with matchscore > 100.
 -- Notice its PERMA_MATCH_ID and Match Score
 --=================================================  
  varchar v_GR_ID_NEW='';
  double  v_calc_match_score;
  double  v_best_calc_match_score;
  int     v_best_hop_distance;
  varchar v_PERMA_ID_NEIGHBOUR;
  double  v_MATCHSCORE_NEIGHBOUR;
  varchar v_PERMA_ID_TARGET;
  double  v_MATCHSCORE_TARGET;
  
  GRAPH g1 = GRAPH("CDIS_CORE", "GRAPH_GMAT");
  GRAPH g3 = Subgraph(:g1 , g3_e IN EDGES(:g1) WHERE :g3_e."MATCH_SCORE">100 ); 

  ALTER g1 ADD TEMPORARY VERTEX ATTRIBUTE(VARCHAR(100) "GR_ID_NEW");  
  ALTER g1 ADD TEMPORARY VERTEX ATTRIBUTE(VARCHAR(100) "PERMA_ID_NEIGHBOUR");  
  ALTER g3 ADD TEMPORARY VERTEX ATTRIBUTE(VARCHAR(100) "PERMA_ID_NEIGHBOUR"); 
  ALTER g1 ADD TEMPORARY VERTEX ATTRIBUTE(DOUBLE "MATCHSCORE_NEIGHBOUR");  
  ALTER g3 ADD TEMPORARY VERTEX ATTRIBUTE(DOUBLE "MATCHSCORE_NEIGHBOUR"); 
  ALTER g1 ADD TEMPORARY VERTEX ATTRIBUTE(VARCHAR(100) "PERMA_ID_TARGET");
  ALTER g1 ADD TEMPORARY VERTEX ATTRIBUTE(DOUBLE "MATCHSCORE_TARGET");  
  FOREACH g3_v IN VERTICES(:g3){
  
  if (:g3_v."GR_ID" == '') {
  
    v_best_hop_distance=99999;
    v_best_calc_match_score=0.0;
    v_calc_match_score=0.0;
    v_PERMA_ID_NEIGHBOUR='';
    v_MATCHSCORE_NEIGHBOUR=0.0;
    
    -- shortest path with hop distance from the start vertex to each reachable vertex (the number of edges on the path)
    graph g3_sd = SHORTEST_PATHS_ONE_TO_ALL(:g3, :g3_v, "HOP_DISTANCE",
    (EDGE e) => INT{ RETURN 1; });
    
    -- shortest path from the start vertex to each reachable vertex with the Sum of Match Scores
    graph g3_sm = SHORTEST_PATHS_ONE_TO_ALL(:g3, :g3_v, "SUM_MATCH_SCORE",
    (EDGE e) => INT{ RETURN :e."MATCH_SCORE";  });

    -- Subgraph: for each shortest path do
    FOREACH g3_smv IN VERTICES(:g3_sm) {

      VERTEX g3_sdv = VERTEX(:g3_sd, :g3_smv."PERMA_MATCH_ID");
      
      -- Calculate average Match Score
      if(:g3_sdv."HOP_DISTANCE"!=0  
      --and (:g3_smv.GR_ID != '' or :g3_smv.GR_ID_NEW != '') 
      )  
      {
        v_calc_match_score = DOUBLE(:g3_smv."SUM_MATCH_SCORE" / :g3_sdv."HOP_DISTANCE");

        -- notice if best_calc_match_score
        if (   :v_best_calc_match_score < :v_calc_match_score 
          or  (:v_best_calc_match_score == :v_calc_match_score) and  :g3_sdv."HOP_DISTANCE" < :v_best_hop_distance )
        {
          v_best_calc_match_score = :v_calc_match_score;
          v_best_hop_distance = :g3_sdv."HOP_DISTANCE"; 
          
          v_PERMA_ID_NEIGHBOUR = :g3_smv.PERMA_MATCH_ID; 
          v_MATCHSCORE_NEIGHBOUR = :v_calc_match_score;
        }
      }
    }
    g3_v.PERMA_ID_NEIGHBOUR = :v_PERMA_ID_NEIGHBOUR;
    g3_v.MATCHSCORE_NEIGHBOUR = :v_MATCHSCORE_NEIGHBOUR;
    
    VERTEX g1_v = VERTEX(:g1, :g3_v."PERMA_MATCH_ID");
      
    g1_v.PERMA_ID_NEIGHBOUR = :g3_v.PERMA_ID_NEIGHBOUR;
    g1_v.MATCHSCORE_NEIGHBOUR = :g3_v.MATCHSCORE_NEIGHBOUR;
    
  }  
  }

 --================================================= 
 -- Step 2:
 -- Look for best way to a vertices wih known GR_ID
 -- Notice the PERMA_MATCH_ID and Match Score of the best vertices
 --================================================= 
  GRAPH g2 = Subgraph(:g1 , g2_v IN VERTICES(:g1) WHERE :g2_v."GR_ID" == '' );  
  
  -- For each Vertex with GR_ID='' do 
  FOREACH g2_v IN VERTICES(:g2){
    
    v_best_hop_distance=99999;
    v_best_calc_match_score=0.0;
    v_calc_match_score=0.0;
    v_PERMA_ID_TARGET='';
    v_MATCHSCORE_TARGET=0.0;
    
    VERTEX g1_v = VERTEX(:g1, :g2_v."PERMA_MATCH_ID");

    -- shortest path with hop distance from the start vertex to each reachable vertex (the number of edges on the path)
    graph g1_sd = SHORTEST_PATHS_ONE_TO_ALL(:g1, :g1_v, "HOP_DISTANCE",
    (EDGE e) => INT{ RETURN 1; });
    
    -- shortest path from the start vertex to each reachable vertex with the Sum of Match Scores
    graph g1_sm = SHORTEST_PATHS_ONE_TO_ALL(:g1, :g1_v, "SUM_MATCH_SCORE",
    (EDGE e) => INT{ RETURN :e."MATCH_SCORE";  });

    -- Subgraph: for each shortest path do
    FOREACH g1_smv IN VERTICES(:g1_sm) {

      VERTEX g1_sdv = VERTEX(:g1_sd, :g1_smv."PERMA_MATCH_ID");
      
      -- Calculate average Match Score
      if(:g1_sdv."HOP_DISTANCE"!=0  
      and (:g1_smv.GR_ID != '' 
      --or :g1_smv.GR_ID_NEW != ''
      ))  
      {
        v_calc_match_score = DOUBLE(:g1_smv."SUM_MATCH_SCORE" / :g1_sdv."HOP_DISTANCE");

        -- notice GR_ID_NEW if best_calc_match_score
        if (   :v_best_calc_match_score < :v_calc_match_score 
          or  (:v_best_calc_match_score == :v_calc_match_score) and  :g1_sdv."HOP_DISTANCE" < :v_best_hop_distance )
        {
          v_best_calc_match_score = :v_calc_match_score;
          v_best_hop_distance = :g1_sdv."HOP_DISTANCE"; 
          
          v_PERMA_ID_TARGET = :g1_sdv.PERMA_MATCH_ID;
          v_MATCHSCORE_TARGET = :v_best_calc_match_score;
        }
      }
    }
    --g1_v.GR_ID_NEW= :v_GR_ID_NEW;
    g1_v.PERMA_ID_TARGET= :v_PERMA_ID_TARGET;
    g1_v.MATCHSCORE_TARGET= :v_MATCHSCORE_TARGET;
  }

 --================================================= 
 -- Set GR_ID_NEW depending on the results og steps 1 and 2

-- TODO 
 --================================================= 

  o_tab = SELECT :g1_v1.PERMA_MATCH_ID, :g1_v1.GR_ID, :g1_v1.PERMA_ID_NEIGHBOUR, :g1_v1.MATCHSCORE_NEIGHBOUR, :g1_v1.PERMA_ID_TARGET, :g1_v1.MATCHSCORE_TARGET, :g1_v1.GR_ID_NEW FOREACH g1_v1 IN VERTICES(:g1);
*/    
END;