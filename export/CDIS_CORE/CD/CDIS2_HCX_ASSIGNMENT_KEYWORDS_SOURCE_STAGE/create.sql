create procedure cdis_core.CDIS2_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE (in p_country_code nvarchar(2), in p_source nvarchar(255),in p_limit int)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

delete from "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE";

-- CONTACT


	-- MED_AREA_1
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'MED_AREA_1' as target_column, UPPER (MED_AREA_1) as key_phrase,:p_source, count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.med_area_1) and acc.sys_country_code=ref.country_code and ref.target_column = 'MED_AREA_1' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and med_area_1 is not null and ltrim(rtrim(med_area_1))<>'' 
	and ref.key_phrase is null and acc.entity_type='CONTACT' and acc.source=:p_source
	group by UPPER(MED_AREA_1) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;
	
	-- MED_AREA_2
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE" 
	select distinct 'MED_AREA_2' as target_column, UPPER (MED_AREA_2) as key_phrase,:p_source, count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.med_area_2) and acc.sys_country_code=ref.country_code and ref.target_column = 'MED_AREA_2' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and med_area_2 is not null and ltrim(rtrim(med_area_2))<>'' and ref.key_phrase is null and acc.entity_type='CONTACT'
	and acc.source=:p_source
	group by UPPER(MED_AREA_2) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;
	
	
	-- PROFESSION
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'PROFESSION' as target_column, UPPER (PROFESSION) as key_phrase,:p_source, count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.profession) and acc.sys_country_code=ref.country_code and ref.target_column = 'PROFESSION' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and profession is not null and ltrim(rtrim(profession))<>'' and ref.key_phrase is null and acc.entity_type='CONTACT'
	and acc.source=:p_source
	group by UPPER(PROFESSION) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;
	
	
	-- SPECIALISATION
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'SPECIALISATION' as target_column, UPPER (SPECIALISATION) as key_phrase, :p_source,count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.specialisation) and acc.sys_country_code=ref.country_code and ref.target_column = 'SPECIALISATION' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and SPECIALISATION is not null and ltrim(rtrim(SPECIALISATION))<>'' and ref.key_phrase is null and acc.entity_type='CONTACT'
	and acc.source=:p_source
	group by UPPER(SPECIALISATION) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;
	
	
	-- TITLE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'TITLE' as target_column, UPPER (TITLE) as key_phrase,:p_source, count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.title) and acc.sys_country_code=ref.country_code and ref.target_column = 'TITLE' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and TITLE is not null and ltrim(rtrim(TITLE))<>'' and ref.key_phrase is null and acc.entity_type='CONTACT'
	and acc.source=:p_source
	group by UPPER(TITLE) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;

	-- ACAD_TITLE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'ACAD_TITLE' as target_column, UPPER (ACAD_TITLE) as key_phrase,:p_source, count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.acad_title) and acc.sys_country_code=ref.country_code and ref.target_column = 'ACAD_TITLE' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and ACAD_TITLE is not null and ltrim(rtrim(ACAD_TITLE))<>'' and ref.key_phrase is null and acc.entity_type='CONTACT'
	and acc.source=:p_source
	group by UPPER(ACAD_TITLE) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;




-- ACCOUNT

	-- MAIN_FOCUS
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'MAIN_FOCUS' as target_column, UPPER (MAIN_FOCUS) as key_phrase, :p_source,count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.main_focus) and acc.sys_country_code=ref.country_code and ref.target_column = 'MAIN_FOCUS' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and MAIN_FOCUS is not null and ltrim(rtrim(MAIN_FOCUS))<>'' and ref.key_phrase is null and acc.entity_type='ACCOUNT'
	and acc.source=:p_source
	group by UPPER(MAIN_FOCUS) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;

	-- SUBTYPE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'SUBTYPE' as target_column, UPPER (SUBTYPE) as key_phrase, :p_source,count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.SUBTYPE) and acc.sys_country_code=ref.country_code and ref.target_column = 'SUBTYPE' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and SUBTYPE is not null and ltrim(rtrim(SUBTYPE))<>'' and ref.key_phrase is null and acc.entity_type='ACCOUNT'
	and acc.source=:p_source
	group by UPPER(SUBTYPE) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;



-- TYPE
insert into "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE"
	select distinct 'TYPE' as target_column, UPPER (TYPE) as key_phrase, :p_source,count (distinct acc.source_key) from CDIS_STAGE.DELTA_DAC_ACC_CON acc
	left join cdis_core.u_hcxas_ref_data ref on upper(ref.key_phrase)=upper(acc.type) and acc.sys_country_code=ref.country_code and ref.target_column = 'TYPE' 
	where acc.sys_country_code = :p_country_code and acc.source not in ('CDIS','GUMS')  and TYPE is not null and ltrim(rtrim(TYPE))<>'' and ref.key_phrase is null
	and acc.source=:p_source
	group by UPPER(TYPE) having count(*) > :p_limit order by count (distinct acc.source_key)  desc;

select * from "CDIS_CORE"."TT_HCX_ASSIGNMENT_KEYWORDS_SOURCE_STAGE";
	
end;