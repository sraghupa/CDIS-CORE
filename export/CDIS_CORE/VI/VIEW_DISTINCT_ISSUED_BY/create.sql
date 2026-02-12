CREATE VIEW "CDIS_CORE"."VIEW_DISTINCT_ISSUED_BY" ( "ISSUED_BY" ) AS (SELECT
	 distinct issued_by 
from cdis_core.udm_id_numbers) WITH READ ONLY