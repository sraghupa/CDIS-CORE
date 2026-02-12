CREATE PROCEDURE GET_MST_PRIM_PARALLEL_GMAT_ACCOUNT()																	
LANGUAGE SQLSCRIPT																	
AS																	
BEGIN																	
																	
DECLARE From_Node decimal(34,0); 																	
DECLARE CurrentEstimate double; 																	
DECLARE count int;																	
DECLARE a int=0;																	
																	
delete from PRIM_EDGES_MST_GMAT_ACCOUNT;																	
delete from TT_NODES_MST_GMAT_ACCOUNT;																	
																	
insert into PRIM_EDGES_MST_GMAT_ACCOUNT																	
select * from PRIM_EDGES_GMAT_ACCOUNT;																	
																	
insert into PRIM_EDGES_MST_GMAT_ACCOUNT																	
select  JOB_ID,ToNode as FromNode, FromNode as ToNode, Weight , ASSOC_GROUP_NUMBER, MATCH_LEVEL,ENTITY_TYPE,CALCULATED_BY																	
from PRIM_EDGES_GMAT_ACCOUNT;																	
																	
 																	
INSERT INTO TT_NODES_MST_GMAT_ACCOUNT(Id,	 Estimate,	 Predecessor,	 Done, ASSOC_GROUP_NUMBER) 														
SELECT	Id,	 -9999999.999,	 NULL,	 0,  ASSOC_GROUP_NUMBER													
FROM PRIM_NODES_GMAT_ACCOUNT; -- Set the estimate for start node to be 0. 																	
																	
UPDATE TT_NODES_MST_GMAT_ACCOUNT																	
SET Estimate = 0																	
WHERE ID IN(																	
SELECT ID FROM(																	
 SELECT ID,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY ID DESC) AS ROW_NUM from TT_NODES_MST_GMAT_ACCOUNT)																	
 WHERE ROW_NUM=1																	
); 																	
																	
WHILE 1=1 																	
do -- Reset the variable, so we can detect getting no records in the next step. 																	
     delete from TT_COUNT_MST_GMAT_ACCOUNT ;																	
     delete from TT_FROM_NODE_MST_GMAT_ACCOUNT;																	
     delete from TT_CURRENT_ESTIMATE_MST_GMAT_ACCOUNT; -- Select the Id for a node not done, with the lowest estimate. 																	
																	
   insert into TT_COUNT_MST_GMAT_ACCOUNT 																	
    (select ASSOC_GROUP_NUMBER,count(*) from TT_NODES_MST_GMAT_ACCOUNT where ID in(																	
    SELECT ID FROM(																	
    SELECT ID,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC) AS ROW_NUM from (select * from TT_NODES_MST_GMAT_ACCOUNT																	
    where done=0																	
    and estimate > -9999999.999))																	
    WHERE ROW_NUM=1																	
    )																	
    group by ASSOC_GROUP_NUMBER);																	
																	
    select c into count from (select ifnull(sum(count),0) as c from TT_COUNT_MST_GMAT_ACCOUNT);																	
																	
	IF  IFNULL(count,0) = 0 																
		THEN															
 		BREAK;															
	 -- We are now done with this node.																
		 else															
		 															
insert into TT_FROM_NODE_MST_GMAT_ACCOUNT 																	
 SELECT ASSOC_GROUP_NUMBER,ID FROM(																	
 SELECT ID,ASSOC_GROUP_NUMBER,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC, ID DESC) AS ROW_NUM from (select * from TT_NODES_MST_GMAT_ACCOUNT																	
 where done=0																	
 and estimate > -9999999.999))																	
 WHERE ROW_NUM=1;																	
	 	 															
																	
insert into TT_CURRENT_ESTIMATE_MST_GMAT_ACCOUNT 																	
 SELECT ASSOC_GROUP_NUMBER,ESTIMATE FROM(																	
 SELECT ESTIMATE,ASSOC_GROUP_NUMBER,ROW_NUMBER() OVER (PARTITION BY ASSOC_GROUP_NUMBER ORDER BY estimate DESC, ID DESC) AS ROW_NUM from (select * from TT_NODES_MST_GMAT_ACCOUNT																	
 where done=0																	
 and estimate > -9999999.999))																	
 WHERE ROW_NUM=1;  																	
-- Stop if we have no more unvisited, reachable nodes.																	
end if;																	
 																	
UPDATE TT_NODES_MST_GMAT_ACCOUNT SET Done = 1																	
WHERE Id IN (SELECT FROM_NODE FROM TT_FROM_NODE_MST_GMAT_ACCOUNT); -- Update the estimates to all neighbour nodes of this one (all the nodes 																	
 -- there are edges to from this node). Only update the estimate if the new 																	
 -- proposal (to go via the current node) is better (lower). 																	
																	
UPDATE TT_NODES_MST_GMAT_ACCOUNT																	
SET Estimate = e.Weight, Predecessor = TT.From_Node 																	
FROM TT_NODES_MST_GMAT_ACCOUNT n 																	
INNER JOIN PRIM_EDGES_MST_GMAT_ACCOUNT e																	
ON n.Id = e.ToNode 																	
INNER JOIN TT_FROM_NODE_MST_GMAT_ACCOUNT TT																	
ON e.FromNode = TT.From_Node																	
AND n.ASSOC_GROUP_NUMBER=TT.ASSOC_GROUP_NUMBER																	
WHERE n.Done = 0  																	
AND e.Weight > n.Estimate;																	
																	
a=a+1;																	
END while; -- Verify that we have enough edges to connect the whole graph. 																	
 																	
-- select the results. WHERE Predecessor IS NOT NULL filters away																	
 -- the one row with represents the starting node. 																	
insert into RESULT_MST_PARALLEL_GMAT																	
 SELECT distinct																	
 	 e.JOB_ID,																
	 n.Predecessor AS PERMA_MATCH_ID1,																
	 n.Id AS PERMA_MATCH_ID2,																
	 e.weight as MATCH_SCORE,																
	 n.ASSOC_GROUP_NUMBER as ASSOC_GROUP_NUMBER,																
	 e.MATCH_LEVEL,																
	 e.entity_type,																
	 e.calculated_by																
	 																
FROM TT_NODES_MST_GMAT_ACCOUNT n JOIN PRIM_NODES_GMAT_ACCOUNT node1 ON n.Predecessor = node1.Id and n.assoc_group_number=node1.assoc_group_number JOIN PRIM_NODES_GMAT_ACCOUNT node2 ON n.Id = node2.id and n.assoc_group_number=node2.assoc_group_number																	
left join PRIM_EDGES_MST_GMAT_ACCOUNT e on e.fromnode = node1.Id and e.tonode= node2.Id and e.assoc_group_number=node1.assoc_group_number and e.assoc_group_number=node2.assoc_group_number																	
WHERE n.Predecessor IS NOT NULL 																	
ORDER BY n.Predecessor;																	
END																	
;