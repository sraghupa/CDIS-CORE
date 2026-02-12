CREATE VIEW "CDIS_CORE"."CDIS2_CRYSTAL_BR_MINAS_GERAIS" ( "GR_ID", "ENTITY_TYPE", "MG" ) AS (select
	 distinct gr_id,
	entity_type,
	min(MG) as MG 
from ( select
	 distinct acc.gr_id,
	acc.entity_type,
	acc.id,
	acc.source_system,
	MG 
	from ( -- HCPs
-- For HCPs, the doctor's license is the relevant field. 'VEEVA_AC1_BR_HCP_NationalId' – does it begin with MG or not?
 select
	 acc.id,
	case when substring(id_number,
	1,
	2)='MG' 
		then 'MG' 
		else 'Not MG' 
		end as MG 
		from udm_acc_con acc 
		left join udm_id_numbers idn on acc.id=idn.acc_con_id 
		and idn.issued_by='VEEVA_AC1_BR_HCP_NationalId' 
		where acc.country_code='BR' 
		and acc.source_system='VEEVA_AC1' 
		and acc.entity_type='CONTACT' 
		union -- HCOs
-- the Range of ZIP Code for Minas Gerais is: 30000-000 to 39999-999. We can use it to get HCOs from MG as we don’t have the State (Region) for accounts
 select
	 id,
	case when length(zipcode_cleansed)=8 
		and zipcode_cleansed like '3%' 
		then 'MG' 
		else 'Not MG' 
		end as MG 
		from ( -- harmonize zipcode
 select
	 distinct acc.id,
	zipcode,
	 case when zipcode is null 
			or zipcode='' 
			or length(zipcode)>10 
			or upper(zipcode) LIKE '%[A-Z]%' 
			then '0' 
			else replace(replace(replace(replace(ifnull(zipcode,
	''),
	'.',
	''),
	'-',
	''),
	' ',
	''),
	'_',
	'') 
			end as zipcode_cleansed 
			from udm_acc_con acc 
			left join udm_addresses add on acc.id=add.acc_con_id 
			where acc.country_code='BR' 
			and acc.division like '%PH%' ) ) scope 
	inner join delta_udm_acc_con acc on acc.id=scope.id 
	and acc.gr_id is not null 
) 
group by gr_id,
	entity_type order by 2) WITH READ ONLY