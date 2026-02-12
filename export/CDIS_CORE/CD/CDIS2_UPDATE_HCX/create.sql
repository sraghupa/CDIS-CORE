CREATE PROCEDURE CDIS_CORE.CDIS2_UPDATE_HCX (IN p_ENTITY_TYPE nvarchar(30), 
                                             IN p_GR_ID bigint, 
                                             IN p_HCX_TYPE nvarchar(7))
LANGUAGE SQLSCRIPT
AS
BEGIN 

Insert into CDIS_CORE.UI_HCX_REVIEW 
values ( 
:p_GR_ID,
:p_HCX_TYPE, 
null,
'CDIS', 
current_timestamp,
'N');

/* CDIS 1:
Update CDIS_CORE.DELTA_UDM_ACC_CON AC set AC.modified_by = 'UPDATE_HCX_PROC', AC.modified_at = CURRENT_TIMESTAMP, AC.hcx_type =:p_HCX_TYPE, AC.hcx_score = 1, AC.hcx_infocode = 'UPDATE_HCX_PROC', AC.previous_hcx_type = null, AC.in_hcxcon = 'N', AC.in_hcxrvw = 'N', AC.in_hcicon = 'Y' 
from CDIS_CORE.DELTA_UDM_ACC_CON AC inner join 
	(select gr_id from CDIS_CORE.DELTA_UDM_ACC_CON where gr_id =:p_GR_ID group by gr_id having max(in_matcon) = 'N') ACC on AC.gr_id = ACC.gr_id
where AC.id =:p_GR_ID and AC.entity_type =:p_ENTITY_TYPE;
*/
END;