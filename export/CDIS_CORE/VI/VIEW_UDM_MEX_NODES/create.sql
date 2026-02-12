CREATE VIEW "CDIS_CORE"."VIEW_UDM_MEX_NODES" ( "GR_ID", "ACC_CON_ID", "PERMA_MATCH_ID", "S_ORG_NAME", "S_PERS_NAME", "SOURCE_SYSTEM", "SOURCE_SYSTEM_LK", "ENTITY_TYPE", "ID_NUMBER", "ISSUED_BY" ) AS (((select
	 distinct ume.GR_ID,
	 uac.ID AS ACC_CON_ID,
	 ume.perma_match_id1,
	 acu.s_org_name,
	 acu.s_pers_name,
	 uac.source_system,
	 uac.source_system_lk,
	 pm.entity_type_udc,
	 uin.id_number,
	 uin.issued_by 
		from udm_mex_edges ume 
		inner join UDM_KEY_MAP_PERMA km on ume.gr_id=km.gr_id 
		inner join UDM_PERMA_MAP pm on ume.perma_match_id1 = pm.perma_match_id 
		inner join UDM_ACC_CON uac on uac.id = pm.acc_con_id 
		inner join ACC_CON_UDC acu on uac.id = acu.id 
		left outer join UDM_ID_NUMBERS uin on uac.id = uin.acc_con_id) UNION (select
	 distinct ume.GR_ID,
	 uac.ID AS ACC_CON_ID,
	 ume.perma_match_id2,
	 acu.s_org_name,
	 acu.s_pers_name,
	 uac.source_system,
	 uac.source_system_lk,
	 pm.entity_type_udc,
	 uin.id_number,
	 uin.issued_by 
		from udm_mex_edges ume 
		inner join UDM_KEY_MAP_PERMA km on ume.gr_id=km.gr_id 
		inner join UDM_PERMA_MAP pm on ume.perma_match_id2 = pm.perma_match_id 
		inner join UDM_ACC_CON uac on uac.id = pm.acc_con_id 
		inner join ACC_CON_UDC acu on uac.id = acu.id 
		left outer join UDM_ID_NUMBERS uin on uac.id = uin.acc_con_id))) WITH READ ONLY