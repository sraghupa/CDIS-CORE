create PROCEDURE CDIS_CORE.DELETE_CHEAPEST_EDGE_GMAT_OLD(IN p_match_score DECIMAL(10,2))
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
  create local temporary table #TT_GMAT("PERMA_MATCH_ID" VARCHAR(255));
  create local temporary table #TT_LOOP("KEY" VARCHAR(255),
	 "MATCH_LEVEL" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID1" VARCHAR(100) NOT NULL ,
	 "PERMA_MATCH_ID2" VARCHAR(100) NOT NULL ,
	 UNIQUE ("KEY"));
  
  
  
  WHILE 1=1 
do -- Reset the variable, so we can detect getting no records in the next step. 
	delete from #TT_LOOP;
	
	insert into #TT_LOOP
	select top 1 * from(
	select nm.key, nm.match_level, nm.acc_con_id1 as PERMA_MATCH_ID1, nm.acc_con_id2 as PERMA_MATCH_ID2  
	from "CDIS_CORE"."DT_NOMATCH_GMAT" nm
    inner join GRAPH_SCC_GMAT c on nm.acc_con_id1 = c.PERMA_MATCH_ID 
    inner join GRAPH_SCC_GMAT c2 on nm.acc_con_id2 = c2.PERMA_MATCH_ID
    left outer join TT_UDM_KEY_MAP_GMAT  GM1 on  nm.acc_con_id1=gm1.acc_con_id
    left outer join TT_UDM_KEY_MAP_GMAT GM2 on  nm.acc_con_id2=gm2.acc_con_id
    where c.component=c2.component
    and ifnull(GM1.GR_ID,0)<>ifnull(GM2.GR_ID,1)
    order by nm.acc_con_id1, nm.acc_con_id2);
    
    select co into count from (
    select distinct count(*) as co from #TT_LOOP
    );
	
	IF  IFNULL(count,0) = 0 
		THEN
 		BREAK;
	 -- We are now done with this node.
		 else
           
    anz=0;
    
    select PERMA_MATCH_ID1 into PERMA_MATCH_ID1 from #TT_LOOP;
    select PERMA_MATCH_ID2 into PERMA_MATCH_ID2 from #TT_LOOP;
    
    delete from #TT_GMAT;
    insert into #TT_GMAT 
    select PERMA_MATCH_ID1 from #TT_LOOP;
    insert into #TT_GMAT 
    select PERMA_MATCH_ID2 from #TT_LOOP;
    
    select count(*) into anz from (select * from CDIS_CORE.GRAPH_VERTICES_GMAT where PERMA_MATCH_ID in (select PERMA_MATCH_ID from #TT_GMAT) ) ;
    
    if anz=2 then
    
     -- Suche Kante mit dem kleinsten MatchScore
     call GET_CHEAPEST_EDGE_GMAT(:PERMA_MATCH_ID1,:PERMA_MATCH_ID2 ,:m, :a1, :a2);
    
     -- Lösche die Kante mit kleinstem MatchScore (TO and FROM)
	 if length(:m)>0 then
     	execute immediate 
      	'delete from CDIS_CORE.GRAPH_EDGES_GMAT where  (MATCH_SCORE <'|| p_match_score ||')
      	and ((PERMA_MATCH_ID1 = '''|| :a1 || ''' and PERMA_MATCH_ID2 = '''|| :a2 || ''') or (PERMA_MATCH_ID1 = '''|| :a2 || ''' and PERMA_MATCH_ID2 = '''|| :a1 || '''));';
      END IF;
    END IF;
    END IF;
    DELETE FROM DT_NOMATCH_GMAT WHERE KEY IN(SELECT KEY from #TT_LOOP);
  END WHILE;
END;