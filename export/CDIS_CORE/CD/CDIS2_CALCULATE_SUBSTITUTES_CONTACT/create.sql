CREATE PROCEDURE CDIS_CORE.CDIS2_CALCULATE_SUBSTITUTES_CONTACT (IN p_job_id NVARCHAR(255), IN p_calculated_by NVARCHAR(255), IN p_entity_type NVARCHAR(255), IN p_Match_Score Integer)
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 
'delete from GRAPH_EDGES_GMAT_CONTACT where MATCH_SCORE < '''||p_Match_Score|| '''';

execute immediate 
'insert into delta_match_substitutes select '''||p_job_id||''', perma_match_id, component, '''||p_entity_type||''', '''||p_calculated_by||''', '''||p_Match_Score||''' from GRAPH_SCC_GMAT_CONTACT
where component in(select component from GRAPH_SCC_GMAT_CONTACT group by component having count(*)>1)';

END;