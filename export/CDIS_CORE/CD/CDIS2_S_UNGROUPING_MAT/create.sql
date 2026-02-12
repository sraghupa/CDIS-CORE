CREATE PROCEDURE CDIS2_S_UNGROUPING_MAT (IN p_AmatFoundation NVARCHAR(255),p_CmatFoundation NVARCHAR(255),p_AmatCSFoundation NVARCHAR(255),p_CmatCSFoundation NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

truncate table CDIS_CORE.TT_UDM_MEX_EDGES_REVIEWS_MAT;

insert into TT_UDM_MEX_EDGES_REVIEWS_MAT
select job_id,gr_id,edge_id,perma_match_id1,perma_match_id2,match_score,match_level,IS_PROCESSED,a.modified_at
from UDM_MEX_EDGES_REVIEWS a inner join 
CDIS_CORE.S_GM_MAT b on
(a.perma_match_id1=b.perma_match_id or 
a.perma_match_id2=b.perma_match_id)and is_processed='N' 
INNER JOIN TT_UDM_PERMA_MAP_GMAT c on 
b.perma_match_id=c.perma_match_id and
b.acc_con_id=c.acc_con_id
inner join UDM_ACC_CON d ON
c.acc_con_id=d.id
inner join U_CDIS_UNGROUPING E ON
d.source_system=e.source_system and
d.country_code=e.country_code
and e.is_active='Y'
and ((a.JOB_ID<=p_AmatFoundation and JOB_ID like 'AMAT_PROCESSOR%')OR (a.JOB_ID<=p_CmatFoundation and JOB_ID like 'CMAT_PROCESSOR%')
OR (a.JOB_ID<=p_AmatCSFoundation and JOB_ID like 'AMAT_CS_PROCESSOR%')OR (a.JOB_ID<=p_CmatCSFoundation and JOB_ID like 'CMAT_CS_PROCESSOR%'))
;

truncate table CDIS_CORE.TT_MEX_DETAILS_EXACT_DELETIONS_MAT;

insert into TT_MEX_DETAILS_EXACT_DELETIONS_MAT 
select edge_id,perma_match_id1,perma_match_id2,match_level,best_match_id1,best_match_id2,entity,
 match_score,original_match_score,A.modified_by,a.modified_at,is_processed,deleted_at
from CDIS_CORE.MEX_DETAILS_EXACT_DELETIONS a inner join 
CDIS_CORE.S_GM_MAT  b on
(a.perma_match_id1=b.perma_match_id or 
a.perma_match_id2=b.perma_match_id)and is_processed='N'
INNER JOIN TT_UDM_PERMA_MAP_GMAT c on 
b.perma_match_id=c.perma_match_id and
b.acc_con_id=c.acc_con_id
inner join UDM_ACC_CON d ON
c.acc_con_id=d.id
inner join U_CDIS_UNGROUPING E ON
d.source_system=e.source_system and
d.country_code=e.country_code
and e.is_active='Y'; 


END;