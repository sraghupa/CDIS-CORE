CREATE VIEW "CDIS_CORE"."VIEW_C360_UDC_EMAIL" ( "ACC_CON_ID", "LAST_NAME", "IS_DELETED", "EMAIL", "MODIFIED_BY", "MODIFIED_AT", "EMAIL_BREAK_KEY" ) AS (SELECT
	 B.ACC_CON_ID,
	 a.Last_name,
	 B.IS_DELETED,
	 udc.EMAIL_UDC,
	 a.MODIFIED_BY,
	 a.MODIFIED_AT,
	 upper(ifnull(replace(last_name,
	 ' ',
	 ''),
	 'null')||'_'||ifnull(udc.EMAIL_UDC,
	 'null')) as email_cleansed 
	FROM "CDIS_CORE"."UDM_ACC_CON" a 
	INNER join "CDIS_CORE"."UDM_CONTACT_DETAILS" b on a.ID = b.ACC_CON_ID 
	AND B.is_deleted='N' 
	INNER JOIN "CDIS_CORE"."CONTACT_DETAILS_UDC" udc on b.ID=UDC.CONTACT_DETAILS_ID 
	where country_code='US' 
	AND A.SOURCE_SYSTEM LIKE 'C360%' 
	and UDC.EMAIL_UDC IS NOT NULL 
	AND ENTITY_TYPE='CONTACT') WITH READ ONLY