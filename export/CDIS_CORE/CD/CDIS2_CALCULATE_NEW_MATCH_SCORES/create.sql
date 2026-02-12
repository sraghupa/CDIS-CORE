CREATE PROCEDURE CDIS_CORE.CDIS2_CALCULATE_NEW_MATCH_SCORES (IN p_job_id NVARCHAR(255),
IN p_calculated_by NVARCHAR(255), IN p_entity_type NVARCHAR(255), IN p_MatchScoreGr Integer)
LANGUAGE SQLSCRIPT
AS
BEGIN

UPDATE CDIS_CORE.DELTA_MATCH_SUBSTITUTES set
HAS_BLOCKING_CRITERIA = case when (cry.HAS_TOV = 1 or cry.HAS_HANDOVER = 1 or cry.HAS_CONS_DISS = 1) then 'Y'
else 'N' end
from CDIS_CORE.DELTA_MATCH_SUBSTITUTES sub
inner join CDIS_CORE.TT_UDM_PERMA_MAP_GMAT udm on sub.PERMA_MATCH_ID = udm.PERMA_MATCH_ID
left join CDIS_CORE.CRY_INFO cry on udm.ACC_CON_ID = cry.ID
where threshold = p_MatchScoreGr and ENTITY_TYPE = p_entity_type and calculated_by = p_calculated_by;




END;