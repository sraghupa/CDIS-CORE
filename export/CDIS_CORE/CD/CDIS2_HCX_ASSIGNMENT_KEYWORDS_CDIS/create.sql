create procedure cdis_core.CDIS2_HCX_ASSIGNMENT_KEYWORDS_CDIS (in p_country_code nvarchar(2), in p_limit int)
LANGUAGE SQLSCRIPT
AS
BEGIN 

-- check for unconfigured keywords on CDIS records => i.e. records with the highest trust score
-- could be useful in particular to reduce HCX reviews as much as possible while configuring as few HCX keywords as possible
delete from "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS";

-- CONTACT


	-- MED_AREA_1
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'MED_AREA_1' as target_column, UPPER (MED_AREA_1) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.med_area_1) and acc.country_code=ref.country_code and ref.target_column = 'MED_AREA_1' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and med_area_1 is not null and ltrim(rtrim(med_area_1))<>'' 
	and ref.key_phrase is null and entity_type_udc='CONTACT' and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(MED_AREA_1) having count(*) > :p_limit order by count (distinct acc.id)  desc;
	
	-- MED_AREA_2
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS" 
	select distinct 'MED_AREA_2' as target_column, UPPER (MED_AREA_2) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.med_area_2) and acc.country_code=ref.country_code and ref.target_column = 'MED_AREA_2' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and med_area_2 is not null and ltrim(rtrim(med_area_2))<>'' and ref.key_phrase is null and au.entity_type_udc='CONTACT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(MED_AREA_2) having count(*) > :p_limit order by count (distinct acc.id)  desc;
	
	
	-- PROFESSION
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'PROFESSION' as target_column, UPPER (PROFESSION) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.profession) and acc.country_code=ref.country_code and ref.target_column = 'PROFESSION' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and profession is not null and ltrim(rtrim(profession))<>'' and ref.key_phrase is null and au.entity_type_udc='CONTACT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(PROFESSION) having count(*) > :p_limit order by count (distinct acc.id)  desc;
	
	
	-- SPECIALISATION
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'SPECIALISATION' as target_column, UPPER (SPECIALISATION) as key_phrase, 'CDIS',count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.specialisation) and acc.country_code=ref.country_code and ref.target_column = 'SPECIALISATION' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and SPECIALISATION is not null and ltrim(rtrim(SPECIALISATION))<>'' and ref.key_phrase is null and au.entity_type_udc='CONTACT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(SPECIALISATION) having count(*) > :p_limit order by count (distinct acc.id)  desc;
	
	
	-- TITLE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'TITLE' as target_column, UPPER (TITLE) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.title) and acc.country_code=ref.country_code and ref.target_column = 'TITLE' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and TITLE is not null and ltrim(rtrim(TITLE))<>'' and ref.key_phrase is null and au.entity_type_udc='CONTACT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(TITLE) having count(*) > :p_limit order by count (distinct acc.id)  desc;

	-- ACAD_TITLE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'ACAD_TITLE' as target_column, UPPER (ACAD_TITLE) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.acad_title) and acc.country_code=ref.country_code and ref.target_column = 'ACAD_TITLE' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and ACAD_TITLE is not null and ltrim(rtrim(ACAD_TITLE))<>'' and ref.key_phrase is null and au.entity_type_udc='CONTACT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(ACAD_TITLE) having count(*) > :p_limit order by count (distinct acc.id)  desc;




-- ACCOUNT

	-- MAIN_FOCUS
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'MAIN_FOCUS' as target_column, UPPER (MAIN_FOCUS) as key_phrase, 'CDIS',count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.main_focus) and acc.country_code=ref.country_code and ref.target_column = 'MAIN_FOCUS' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and MAIN_FOCUS is not null and ltrim(rtrim(MAIN_FOCUS))<>'' and ref.key_phrase is null and au.entity_type_udc='ACCOUNT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(MAIN_FOCUS) having count(*) > :p_limit order by count (distinct acc.id)  desc;

	-- ACC_SUBTYPE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'ACC_SUBTYPE' as target_column, UPPER (ACC_SUBTYPE) as key_phrase, 'CDIS',count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.ACC_SUBTYPE) and acc.country_code=ref.country_code and ref.target_column = 'ACC_SUBTYPE' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and ACC_SUBTYPE is not null and ltrim(rtrim(ACC_SUBTYPE))<>'' and ref.key_phrase is null and au.entity_type_udc='ACCOUNT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(ACC_SUBTYPE) having count(*) > :p_limit order by count (distinct acc.id)  desc;

	
	-- ACC_COMBITYPE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'ACC_COMBITYPE' as target_column, UPPER(ACC_TYPE) ||' '||UPPER (ACC_SUBTYPE) as key_phrase,'CDIS', count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=UPPER(ACC_TYPE) ||' '||UPPER (ACC_SUBTYPE) and acc.country_code=ref.country_code and ref.target_column = 'ACC_COMBITYPE' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and ACC_SUBTYPE is not null and ltrim(rtrim(ACC_SUBTYPE))<>'' and ACC_TYPE is not null and ltrim(rtrim(ACC_TYPE))<>''  and ref.key_phrase is null and au.entity_type_udc='ACCOUNT'
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(ACC_SUBTYPE), UPPER(ACC_TYPE) having count(*) > :p_limit order by count (distinct acc.id)  desc;

	

-- ACC_TYPE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS"
	select distinct 'ACC_TYPE' as target_column, UPPER (ACC_TYPE) as key_phrase, 'CDIS',count (distinct acc.id) from CDIS_CORE.UDM_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.acc_type) and acc.country_code=ref.country_code and ref.target_column = 'ACC_TYPE' 
	inner join CDIS_CORE.ACC_CON_UDC au on acc.ID=au.ID
	inner join CDIS_CORE.UDM_KEY_MAP km on km.ACC_CON_ID = acc.ID
	inner join "_SYS_BIC"."bayer.cdis/VIEW_CDIS_PROCESS_FLAGS_CDIS_GROUP"('PLACEHOLDER' = ('$$p_timestamp$$','''01.01.3000''')) v on km.GR_ID = v.ID
	where acc.country_code = :p_country_code  and ifnull(acc.division,'') <> 'CS' and ACC_TYPE is not null and ltrim(rtrim(ACC_TYPE))<>'' and ref.key_phrase is null
	and acc.source_system='CDIS' and in_hcxrvw='Y'
	group by UPPER(ACC_TYPE) having count(*) > :p_limit order by count (distinct acc.id)  desc;


select * from "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_CDIS";

end;