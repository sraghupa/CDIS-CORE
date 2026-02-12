CREATE PROCEDURE GET_MST_PRIM_LEPSI()
LANGUAGE SQLSCRIPT
AS
BEGIN

DECLARE From_Node decimal(34,0); 
DECLARE CurrentEstimate double; 
DECLARE count int;

IF 2<1 
THEN

CREATE local temporary TABLE #prim_edges (
    JOB_ID NVARCHAR(50),
	FromNode decimal(34,0) NOT NULL,  
    ToNode decimal(34,0) NOT NULL,  
    Weight decimal (10, 3) NULL,
    ASSOC_GROUP_NUMBER int,
    MATCH_LEVEL Nvarchar(255),
    ENTITY_TYPE NVARCHAR(30),
    CALCULATED_BY NVARCHAR(255)
 );



 -- Create a temporary table for storing the estimates as the algorithm runs 
 CREATE local temporary TABLE #TT_Nodes ( Id decimal(34,0) NOT NULL,
	 -- The Node Id 
 Estimate decimal(10,
	 3) NOT NULL,
	 -- What is the distance to this node, so far? 
 Predecessor decimal(34,0) NULL,
	 -- The node we came from to get to this node with this distance. 
 Done int NOT NULL, -- Are we done with this node yet (is the estimate the final distance)? 
 ASSOC_GROUP_NUMBER int
 ); -- Fill the temporary table with initial data
END IF;



delete from #prim_edges;
delete from #TT_Nodes;

insert into #prim_edges
select * from prim_edges_LEPSI;

insert into #prim_edges
select  JOB_ID,ToNode as FromNode, FromNode as ToNode, Weight , ASSOC_GROUP_NUMBER, MATCH_LEVEL,ENTITY_TYPE,CALCULATED_BY
from prim_edges_LEPSI;

 
INSERT INTO #TT_Nodes (Id,	 Estimate,	 Predecessor,	 Done, ASSOC_GROUP_NUMBER) 
SELECT	Id,	 -9999999.999,	 NULL,	 0,  ASSOC_GROUP_NUMBER
FROM prim_nodes_LEPSI; -- Set the estimate for start node to be 0. 

UPDATE TOP 1 #TT_Nodes 
SET Estimate = 0; 

WHILE 1 = 1 
do -- Reset the variable, so we can detect getting no records in the next step. 
     From_Node := NULL; -- Select the Id for a node not done, with the lowest estimate. 

	select count(*) into count from (select TOP 1 Id from #TT_Nodes where done=0
	 and estimate > -9999999.999 order by estimate desc);
	
	IF  count = 0 
		THEN
 		BREAK;
	 -- We are now done with this node.
		 else
		 select id into From_Node from (select top 1 id from #TT_Nodes where done=0
	 	and estimate > -9999999.999 order by estimate desc);
	 
	 	select Estimate into CurrentEstimate from (select TOP 1 Estimate from #TT_Nodes where done=0
		 and estimate > -9999999.999 order by estimate desc);  
-- Stop if we have no more unvisited, reachable nodes. 
end if;
 
UPDATE #TT_Nodes 
SET Done = 1 
WHERE Id = From_Node; -- Update the estimates to all neighbour nodes of this one (all the nodes 
 -- there are edges to from this node). Only update the estimate if the new 
 -- proposal (to go via the current node) is better (lower). 

 UPDATE #TT_Nodes 
SET Estimate = e.Weight,
	 Predecessor = From_Node 
FROM #TT_Nodes n 
INNER JOIN #prim_edges e ON n.Id = e.ToNode 
WHERE n.Done = 0 
AND e.FromNode = From_Node 
AND e.Weight > n.Estimate; 

END while; -- Verify that we have enough edges to connect the whole graph. 
 
-- Select the results. WHERE Predecessor IS NOT NULL filters away 
 -- the one row with represents the starting node. 
insert into Result_MST_LEPSI
 SELECT
 	 e.JOB_ID,
	 n.Predecessor AS ACC_CON_ID,
	 n.Id AS ACC_CON_ID_2,
	 e.weight as MATCH_SCORE,
	 n.ASSOC_GROUP_NUMBER as ASSOC_GROUP_NUMBER,
	 e.MATCH_LEVEL,
	 e.entity_type,
	 e.calculated_by
	 
FROM #TT_Nodes n JOIN prim_nodes_LEPSI node1 ON n.Predecessor = node1.Id JOIN prim_nodes_LEPSI node2 ON n.Id = node2.id 
left join #prim_edges e on e.fromnode = node1.Id and e.tonode= node2.Id
WHERE n.Predecessor IS NOT NULL 
ORDER BY n.Predecessor;
END
;