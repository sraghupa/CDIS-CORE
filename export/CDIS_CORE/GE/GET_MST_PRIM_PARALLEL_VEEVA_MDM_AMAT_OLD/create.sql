CREATE PROCEDURE GET_MST_PRIM_PARALLEL_VEEVA_MDM_AMAT_OLD()
LANGUAGE SQLSCRIPT
AS
BEGIN

DECLARE From_Node decimal(34,0); 
DECLARE CurrentEstimate double; 
DECLARE count int;
DECLARE a int=0;

IF 2<1 
THEN

CREATE local temporary TABLE #Prim_Edges (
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

CREATE local temporary TABLE #TT_COUNT ( ASSOC_GROUP_NUMBER int, COUNT int);
CREATE local temporary TABLE #TT_FROM_NODE (ASSOC_GROUP_NUMBER int,FROM_NODE decimal(34,0)); 
CREATE local temporary TABLE #TT_CURRENT_ESTIMATE (ASSOC_GROUP_NUMBER int,CURRENT_ESTIMATE double);  



delete from #Prim_Edges;
delete from #TT_Nodes;

insert into #Prim_Edges
select * from PRIM_EDGES_VEEVA_MDM_AMAT;

insert into #Prim_Edges
select  JOB_ID,ToNode as FromNode, FromNode as ToNode, Weight , ASSOC_GROUP_NUMBER, MATCH_LEVEL,ENTITY_TYPE,CALCULATED_BY
from PRIM_EDGES_VEEVA_MDM_AMAT;

 
INSERT INTO #TT_Nodes (Id,	 Estimate,	 Predecessor,	 Done, ASSOC_GROUP_NUMBER) 
SELECT	Id,	 -9999999.999,	 NULL,	 0,  ASSOC_GROUP_NUMBER
FROM PRIM_NODES_VEEVA_MDM_AMAT; -- Set the estimate for start node to be 0. 

UPDATE #TT_Nodes 
SET Estimate = 0
WHERE ID IN(
SELECT ID FROM(
 SELECT ID,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY ID DESC) AS ROW_NUM from #TT_Nodes)
 WHERE ROW_NUM=1
); 

WHILE 1=1 
do -- Reset the variable, so we can detect getting no records in the next step. 
     delete from #TT_COUNT ;
     delete from #TT_FROM_NODE ;
     delete from #TT_CURRENT_ESTIMATE; -- Select the Id for a node not done, with the lowest estimate. 

   insert into #TT_COUNT 
    (select ASSOC_GROUP_NUMBER,count(*) from #TT_Nodes where ID in(
    SELECT ID FROM(
    SELECT ID,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC) AS ROW_NUM from (select * from #TT_Nodes
    where done=0
    and estimate > -9999999.999))
    WHERE ROW_NUM=1
    )
    group by ASSOC_GROUP_NUMBER);

    select c into count from (select ifnull(sum(count),0) as c from #TT_COUNT);
	
	IF  IFNULL(count,0) = 0 
		THEN
 		BREAK;
	 -- We are now done with this node.
		 else
		 
insert into #TT_FROM_NODE 
 SELECT ASSOC_GROUP_NUMBER,ID FROM(
 SELECT ID,ASSOC_GROUP_NUMBER,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC, ID DESC) AS ROW_NUM from (select * from #TT_Nodes
 where done=0
 and estimate > -9999999.999))
 WHERE ROW_NUM=1;
	 	 

insert into #TT_CURRENT_ESTIMATE 
 SELECT ASSOC_GROUP_NUMBER,ESTIMATE FROM(
 SELECT ESTIMATE,ASSOC_GROUP_NUMBER,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC, ID DESC) AS ROW_NUM from (select * from #TT_Nodes
 where done=0
 and estimate > -9999999.999))
 WHERE ROW_NUM=1;  
-- Stop if we have no more unvisited, reachable nodes. 
end if;
 
UPDATE #TT_Nodes SET Done = 1
WHERE Id IN (SELECT FROM_NODE FROM #TT_FROM_NODE); -- Update the estimates to all neighbour nodes of this one (all the nodes 
 -- there are edges to from this node). Only update the estimate if the new 
 -- proposal (to go via the current node) is better (lower). 

UPDATE #TT_Nodes 
SET Estimate = e.Weight, Predecessor = TT.From_Node 
FROM #TT_Nodes n 
INNER JOIN #Prim_Edges e
ON n.Id = e.ToNode 
INNER JOIN #TT_FROM_NODE TT
ON e.FromNode = TT.From_Node
AND n.ASSOC_GROUP_NUMBER=TT.ASSOC_GROUP_NUMBER
WHERE n.Done = 0  
AND e.Weight > n.Estimate;

a=a+1;
END while; -- Verify that we have enough edges to connect the whole graph. 
 
-- Select the results. WHERE Predecessor IS NOT NULL filters away 
 -- the one row with represents the starting node. 
insert into RESULT_MST_PARALLEL_VEEVA_MDM_AMAT
 SELECT distinct
 	 e.JOB_ID,
	 n.Predecessor AS PERMA_MATCH_ID1,
	 n.Id AS PERMA_MATCH_ID2,
	 e.weight as MATCH_SCORE,
	 n.ASSOC_GROUP_NUMBER as ASSOC_GROUP_NUMBER,
	 e.MATCH_LEVEL,
	 e.entity_type,
	 e.calculated_by
	 
FROM #TT_Nodes n JOIN PRIM_NODES_VEEVA_MDM_AMAT node1 ON n.Predecessor = node1.Id and n.assoc_group_number=node1.assoc_group_number JOIN PRIM_NODES_VEEVA_MDM_AMAT node2 ON n.Id = node2.id and n.assoc_group_number=node2.assoc_group_number
left join #Prim_Edges e on e.fromnode = node1.Id and e.tonode= node2.Id and e.assoc_group_number=node1.assoc_group_number and e.assoc_group_number=node2.assoc_group_number
WHERE n.Predecessor IS NOT NULL 
ORDER BY n.Predecessor;
END
;