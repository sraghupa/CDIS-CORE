create procedure cdis_core.CDIS2_CLOSE_HCX_REVIEWS_BULK_LIMIT (in p_country_code nvarchar(2))
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

DECLARE v_filled varchar(255);

delete from CDIS_CORE.TT_CLOSE_HCX_REVIEWS;


-- CONTACT

-- MED_AREA_1
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.MED_AREA_1)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX') and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'MED_AREA_1'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);
	


-- MED_AREA_2
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type 
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.MED_AREA_2)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'MED_AREA_2'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);


-- PROFESSION
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.PROFESSION)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'PROFESSION'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);

	
	-- SPECIALISATION
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.SPECIALISATION)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'SPECIALISATION'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);

	
-- TITLE
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.TITLE)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'TITLE'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);


-- ACAD_TITLE
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.ACAD_TITLE)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'CONTACT'
	and b.target_column = 'ACAD_TITLE'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);



-- ACCOUNT

	-- MAIN_FOCUS
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.MAIN_FOCUS)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'ACCOUNT'
	and b.target_column = 'MAIN_FOCUS'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);


	-- ACC_SUBTYPE
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.ACC_SUBTYPE)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'ACCOUNT'
	and b.target_column = 'ACC_SUBTYPE'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);

	
	-- ACC_COMBITYPE
	insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	UPPER(ACC_TYPE) ||' '||UPPER (ACC_SUBTYPE) = upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'ACCOUNT'
	and b.target_column = 'ACC_COMBITYPE'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);


-- ACC_TYPE
insert into CDIS_CORE.TT_CLOSE_HCX_REVIEWS
	select au.entity_type_udc,km.gr_id,b.hcx_type
	from cdis_core.udm_acc_con a 
	inner join cdis_core.acc_con_udc au on a.id=au.id
	inner join cdis_core.udm_key_map km on km.acc_con_id=a.id
    inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	inner join cdis_core.u_hcxas_ref_data b on 
	upper(a.ACC_TYPE)= upper(b.KEY_PHRASE) and a.country_code = b.country_code 
	where a.country_code = :p_country_code
	and a.source_system = 'CDIS' and b.hcx_type in ('HCO','HCP','NON-HCX')
	and au.entity_type_udc = 'ACCOUNT'
	and b.target_column = 'ACC_TYPE'
	and (v.in_hcxcon = 'Y' or v.in_hcxrvw = 'Y')
	and km.gr_id is not null and km.gr_id not in (select distinct gr_id from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);


-- now close review cases
	insert into CDIS_CORE.UI_HCX_review
	select gr_id,hcx_type,NULL,'CDIS',current_timestamp,'N' from CDIS_CORE.TT_CLOSE_HCX_REVIEWS;
	
	select count(*) into V_filled from (select *  from CDIS_CORE.TT_CLOSE_HCX_REVIEWS);
	
	select V_filled || ' groups in HCX review have now been inserted into UI_HCX_REVIEW table for country ' || :p_country_code || '. The HCX type will be updated by the next run of HCX_PROCESSOR job' as INFO from dummy;

end;