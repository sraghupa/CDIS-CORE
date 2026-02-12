CREATE PROCEDURE CDIS_CORE.load_graph_for_fastpath (IN P_JOB_ID NVARCHAR(255), IN P_ENTITY_TYPE NVARCHAR(30), IN P_CALCULATED_BY_SUB NVARCHAR(255), P_CALCULATED_BY_EDGES NVARCHAR(255),  P_CALCULATED_BY_RESULT NVARCHAR(255), p_Fastpath_MinMatchscore double)
LANGUAGE SQLSCRIPT
AS
BEGIN 

-- Part 1 : Help Table to exclude Data from Load  ***************************

-- 0. Delete old data 
delete from TT_FASTPATH_EXCLUDE;

-- 1. Problematische Substitutes, da mehrere unterschiedliche GR_IDs (ungleich null) vorhanden
insert into TT_FASTPATH_EXCLUDE
select distinct 'S'||sub.substitute
from DELTA_MATCH_REVIEW r 

inner join UDM_ACC_CON acc 
on r.ACC_CON_ID = acc.ID

inner join delta_match_substitutes sub
on r.JOB_ID=sub.JOB_ID and r.JOB_ID=P_JOB_ID
and r.ENTITY_TYPE=sub.ENTITY_TYPE and r.ENTITY_TYPE=P_ENTITY_TYPE
and r.PERMA_MATCH_ID=sub.PERMA_MATCH_ID
where 
    r.REVIEW_STATUS='P' and r.is_current in ('X','Y')
    and (acc.SOURCE_SYSTEM like 'C360%' 
        OR (
          (acc.SOURCE_SYSTEM like 'PMD%' or acc.SOURCE_SYSTEM like 'P08%') 
          and acc.DIVISION like '%360%' and acc.DIVISION not like '%PH%')
        )
    -- die AccCons mit unbekannter Gruppe stellen kein Problem dar und sollen hier nicht berücksichtigt werden
    and ifnull(r.GR_ID,0)<>0   
    and sub.calculated_by=P_CALCULATED_BY_SUB
    and sub.threshold=101

group by sub.substitute
having count (distinct gr_id)>1
;

commit;

-- Part 2 : Load Graph ***************************

DELETE FROM CDIS_CORE.GRAPH_VERTICES_GMAT;
DELETE FROM CDIS_CORE.GRAPH_EDGES_GMAT;

------- VERTICES --------------
insert into GRAPH_VERTICES_GMAT 
with SCOPE as (
  select distinct to_varchar(r2.PERMA_MATCH_ID) as PERMA_MATCH_ID, r2.GR_ID--km.GR_ID 
  from  DELTA_MATCH_REVIEW r1 
  inner join UDM_ACC_CON acc 
  on r1.ACC_CON_ID = acc.ID
  inner join DELTA_MATCH_REVIEW r2
  on r1.JOB_ID=r2.JOB_ID and r1.JOB_ID=P_JOB_ID
  and r1.GROUP_NUMBER=r2.GROUP_NUMBER
  and r1.ENTITY_TYPE=P_ENTITY_TYPE and r1.ENTITY_TYPE=r2.ENTITY_TYPE
  where 
    ifnull(r1.GR_ID,0)=0 
    and r1.REVIEW_STATUS='P' and r1.is_current in ('X','Y')
    and (acc.SOURCE_SYSTEM like 'C360%' 
        OR (
          (acc.SOURCE_SYSTEM like 'PMD%' or acc.SOURCE_SYSTEM like 'P08%') 
          and acc.DIVISION like '%360%' and acc.DIVISION not like '%PH%')
        )
    )
select * from SCOPE
union
--- threshold 10000
select distinct to_varchar(sub.substitute), s.GR_ID
from SCOPE s 
inner join delta_match_substitutes sub 
on s.perma_match_id=sub.perma_match_id 
and sub.job_id=P_JOB_ID
and sub.ENTITY_TYPE=P_ENTITY_TYPE
and threshold=10000 
and sub.calculated_by=P_CALCULATED_BY_SUB

union 
--- threshold 101
select distinct 
'S'||to_varchar(sub.substitute), s.GR_ID 
from SCOPE s
inner join delta_match_substitutes sub 
on s.perma_match_id=sub.perma_match_id 
and sub.job_id=P_JOB_ID 
and sub.ENTITY_TYPE=P_ENTITY_TYPE
and threshold=101 
and sub.calculated_by=P_CALCULATED_BY_SUB
--exclude
where 'S'||to_varchar(sub.substitute) not in (select substitute from TT_FASTPATH_EXCLUDE)

;

------------- EDGES ---------------

insert into GRAPH_EDGES_GMAT 
       select SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from 
         (select distinct PERMA_MATCH_ID1,PERMA_MATCH_ID2,'TO',MATCH_SCORE 
         from DELTA_MATCH_EDGES_ALL e 
         where 
         JOB_ID=P_JOB_ID  
         and ENTITY_TYPE=P_ENTITY_TYPE 
         and CALCULATED_BY=P_CALCULATED_BY_EDGES
         --only Scope
         and (PERMA_MATCH_ID2 in (select perma_match_id from GRAPH_VERTICES_GMAT where perma_match_id not like 'S%')
         and PERMA_MATCH_ID1 in (select perma_match_id from GRAPH_VERTICES_GMAT where perma_match_id not like 'S%'))
         );
insert into GRAPH_EDGES_GMAT 
       select SEQ_GRAPH_EDGES_GMAT.nextval, * 
       from 
         (select distinct PERMA_MATCH_ID2,PERMA_MATCH_ID1,'FROM',MATCH_SCORE 
         from DELTA_MATCH_EDGES_ALL e 
         where 
         JOB_ID=P_JOB_ID  
         and ENTITY_TYPE=P_ENTITY_TYPE 
         and CALCULATED_BY=P_CALCULATED_BY_EDGES
         --only Scope
         and (PERMA_MATCH_ID2 in (select perma_match_id from GRAPH_VERTICES_GMAT where perma_match_id not like 'S%')
         and PERMA_MATCH_ID1 in (select perma_match_id from GRAPH_VERTICES_GMAT where perma_match_id not like 'S%'))
         );
                 
update e set e.PERMA_MATCH_ID1='S'||s.substitute
from GRAPH_EDGES_GMAT e
inner join DELTA_MATCH_SUBSTITUTES s 
on e.PERMA_MATCH_ID1=s.PERMA_MATCH_ID 
and s.JOB_ID = P_JOB_ID
and s.entity_type=P_ENTITY_TYPE
and calculated_by=P_CALCULATED_BY_SUB
and s.threshold=101
--exclude
and 'S'||to_varchar(s.substitute) not in (select substitute from TT_FASTPATH_EXCLUDE);

update e set e.PERMA_MATCH_ID2='S'||s.substitute
from GRAPH_EDGES_GMAT e
inner join DELTA_MATCH_SUBSTITUTES s 
on e.PERMA_MATCH_ID2=s.PERMA_MATCH_ID 
and s.JOB_ID = P_JOB_ID
and s.entity_type=P_ENTITY_TYPE
and calculated_by=P_CALCULATED_BY_SUB
and s.threshold=101
--exclude
where 'S'||to_varchar(s.substitute) not in (select substitute from TT_FASTPATH_EXCLUDE);

delete from graph_edges_gmat 
where 
match_score < p_Fastpath_MinMatchscore
or perma_match_id1=perma_match_id2;

update graph_vertices_gmat set GR_ID='' where GR_ID is null;

commit;

END;