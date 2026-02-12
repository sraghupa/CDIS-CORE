CREATE VIEW "CDIS_CORE"."VIEW_UDM_ADDRESSES_INHERITED" ( "ID", "REF_ID", "SOURCE_SYSTEM", "SOURCE_ID", "SOURCE_SYSTEM_LK", "ACC_CON_ID", "TYPE", "STREET", "ZIPCODE", "CITY", "REGION", "REGION_CODE", "COUNTRY", "COUNTRY_CODE", "LATITUDE", "LONGTITUDE", "IS_DELETED", "CREATED_AT", "SOURCE_MODIFIED_AT", "MODIFIED_BY", "MODIFIED_AT", "ACC_CON_ID_ACCOUNT", "RELATION_ROLE" ) AS (((select
	 -- Adressen aus UDM_ADDRESSES 1:1 ohne Vererbung
ID,
	 REF_ID,
	 SOURCE_SYSTEM,
	 SOURCE_ID,
	 SOURCE_SYSTEM_LK,
	 ACC_CON_ID,
	 TYPE,
	 STREET,
	 ZIPCODE,
	 CITY,
	 REGION,
	 REGION_CODE,
	 COUNTRY,
	 COUNTRY_CODE,
	 LATITUDE,
	 LONGTITUDE,
	 IS_DELETED,
	 CREATED_AT,
	 SOURCE_MODIFIED_AT,
	 MODIFIED_BY,
	 MODIFIED_AT,
	 null,
	 null 
		from CDIS_CORE.UDM_ADDRESSES) UNION (select
	 -- vererbte Adressen:
ad_acc.ID,
	 ad_acc.REF_ID,
	 ad_acc.SOURCE_SYSTEM,
	 ad_acc.SOURCE_ID,
	 ad_acc.SOURCE_SYSTEM_LK,
	 r.acc_con_id2,
	 ad_acc.TYPE,
	 ad_acc.STREET,
	 ad_acc.ZIPCODE,
	 ad_acc.CITY,
	 ad_acc.REGION,
	 ad_acc.REGION_CODE,
	 ad_acc.COUNTRY,
	 ad_acc.COUNTRY_CODE,
	 ad_acc.LATITUDE,
	 ad_acc.LONGTITUDE,
	 ad_acc.IS_DELETED,
	 ad_acc.CREATED_AT,
	 ad_acc.SOURCE_MODIFIED_AT,
	 ad_acc.MODIFIED_BY,
	 ad_acc.MODIFIED_AT,
	 r.acc_con_id1,
	 r.role 
		from CDIS_CORE.UDM_ADDRESSES ad_acc 
		inner join CDIS_CORE.UDM_RELATIONS r on ad_acc.acc_con_id = r.acc_con_id1 
		inner join CDIS_CORE.U_ADDRESS_INH u on r.source_system = u.source_system 
		and ad_acc.country_code = u.country_code 
		and (r.role = u.role 
			or (r.role is null 
				and u.role is null) 
			or u.role = 'ALL') 
		where r.SUPER_TYPE = 'CONTACT_ACCOUNT' 
		and r.IS_DELETED = 'N' 
		and u.IS_ACTIVE= 'Y'
		and -- vererben nur wenn der Kontakt nicht schon eine eigene Adresse hat
        r.acc_con_id2 not in (select ACC_CON_ID from CDIS_CORE.UDM_ADDRESSES)))) WITH READ ONLY