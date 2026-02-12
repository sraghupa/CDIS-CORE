CREATE PROCEDURE MST_PRIM_MATCH_LEPSI(P_JOB_ID NVARCHAR(50),P_ENTITY_TYPE NVARCHAR(30),P_CALCULATED_BY NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN


DECLARE CURRENT_GROUP_NUMBER decimal(34,0)=0;
DECLARE COUNT integer=0;
DECLARE MAX_C integer;
--delete from Result_MST_LEPSI;
delete from prim_Edges_LEPSI;
delete from prim_NODES_LEPSI;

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


select MAX_G into MAX_C from (select max(ASSOC_GROUP_NUMBER) as MAX_G 
from DELTA_MATCH_EDGES_MST_SUB_LEPSI 
where JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY);

WHILE CURRENT_GROUP_NUMBER < MAX_C
do

delete from prim_Edges_LEPSI;
delete from prim_NODES_LEPSI;

select MIN_G into CURRENT_GROUP_NUMBER from (select min(ASSOC_GROUP_NUMBER) as MIN_G from DELTA_MATCH_EDGES_MST_SUB_LEPSI 
where JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY
and ASSOC_GROUP_NUMBER > CURRENT_GROUP_NUMBER);

insert into prim_Edges_LEPSI
select distinct JOB_ID,ACC_CON_ID1,ACC_CON_ID2, MATCH_SCORE, ASSOC_GROUP_NUMBER,MATCH_LEVEL,ENTITY_TYPE,CALCULATED_BY
from DELTA_MATCH_EDGES_MST_SUB_LEPSI
where ASSOC_GROUP_NUMBER=CURRENT_GROUP_NUMBER
and JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY; 

insert into prim_NODES_LEPSI
select distinct ID,ASSOC_GROUP_NUMBER from(
select ACC_CON_ID1 as ID,ASSOC_GROUP_NUMBER from DELTA_MATCH_EDGES_MST_SUB_LEPSI
where ASSOC_GROUP_NUMBER=CURRENT_GROUP_NUMBER
and JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY
union
select ACC_CON_ID2 as ID,ASSOC_GROUP_NUMBER from DELTA_MATCH_EDGES_MST_SUB_LEPSI
where ASSOC_GROUP_NUMBER=CURRENT_GROUP_NUMBER
and JOB_ID=P_JOB_ID
and ENTITY_TYPE=P_ENTITY_TYPE
and CALCULATED_BY=P_CALCULATED_BY); 

call GET_MST_PRIM_LEPSI;
END WHILE;

--select * from Result_MST_LEPSI;

END

;