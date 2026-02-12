CREATE VIEW "CDIS_CORE"."bayer.cdis.websc.models::EAS_REVIEW_ITEM_HDBV_2" ( "RefId", "Id", "SourceId", "FullName", "EntityType", "EntityTypeScore", "HcxType", "HcxScore", "Country", "TaxNumber", "CountryIso", "IsDeleted" ) AS (SELECT 
	AC.REF_ID AS "RefId",
	AC.ID AS "Id",
	AC.SOURCE_ID AS "SourceId",
	TRIM (AC.S_PERS_NAME || ' ' || AC.S_ORG_NAME) AS "FullName",
	AC.ENTITY_TYPE AS "EntityType",
	AC.ENTITY_TYPE_SCORE AS "EntityTypeScore",
	AC.HCX_TYPE AS "HcxType",
	AC.HCX_SCORE AS "HcxScore",
	AC.COUNTRY AS "Country",
	NUM.ID_NUMBER AS "TaxNumber",
	REF.COUNTRY_CODE AS "CountryIso",
	AC.IS_DELETED AS "IsDeleted"
FROM "CDIS_CORE"."DELTA_UDM_ACC_CON" AC
LEFT JOIN "CDIS_CORE"."DELTA_UDM_ID_NUMBERS" NUM
			ON NUM.ACC_CON_ID = AC.ID AND NUM.ISSUED_BY = 'VAT'
LEFT JOIN "CDIS_CORE"."DELTA_D_REFERENCE" REF 
			ON REF.REF_ID = AC.REF_ID   			
WHERE ENTITY_TYPE_SCORE <> 1) WITH READ ONLY