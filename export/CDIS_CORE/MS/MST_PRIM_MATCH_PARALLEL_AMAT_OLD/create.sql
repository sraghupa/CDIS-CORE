CREATE PROCEDURE MST_PRIM_MATCH_PARALLEL_AMAT_OLD(P_JOB_ID NVARCHAR(50),P_ENTITY_TYPE NVARCHAR(30),P_CALCULATED_BY NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN


delete from Result_MST_Parallel_AMAT;
delete from prim_Edges_AMAT;
delete from prim_NODES_AMAT;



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


delete from prim_Edges_AMAT;
delete from prim_NODES_AMAT;

insert into prim_Edges_AMAT
select distinct JOB_ID,PERMA_MATCH_ID1,PERMA_MATCH_ID2, MATCH_SCORE, ASSOC_GROUP_NUMBER,MATCH_LEVEL,ENTITY_TYPE,CALCULATED_BY
from DELTA_MATCH_EDGES_MST_SUB
where JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY; 

insert into prim_NODES_AMAT
select distinct ID,ASSOC_GROUP_NUMBER from(
select PERMA_MATCH_ID1 as ID,ASSOC_GROUP_NUMBER from DELTA_MATCH_EDGES_MST_SUB
where JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY
union
select PERMA_MATCH_ID2 as ID,ASSOC_GROUP_NUMBER from DELTA_MATCH_EDGES_MST_SUB
where JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY); 

call GET_MST_PRIM_PARALLEL_AMAT;

--select * from Result_MST_PARALLEL_AMAT;

END

;