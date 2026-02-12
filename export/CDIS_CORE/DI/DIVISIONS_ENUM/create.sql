CREATE VIEW "CDIS_CORE"."DIVISIONS_ENUM" ( "DIVISION" ) AS (select
	 distinct ifnull(division,
	 'Unassigned') 
from cdis_core.delta_udm_acc_con) WITH READ ONLY