CREATE PROCEDURE "CDIS_CORE"."bayer.cdis.concur.models::GOLDEN_RECORD_SEARCH" (
  IN P_HCXTYPE 		NVARCHAR(30),	--ACC_CON HCX_TYPE
  IN P_ID 			DECIMAL,		--ACC_CON ID
  IN P_PERSNAME 	NVARCHAR(255),
  IN P_FIRSTNAME 	NVARCHAR(255),
  IN P_ORGNAME 		NVARCHAR(255),
  IN P_TITLE 		NVARCHAR(255),
  IN P_STREET 		NVARCHAR(255),
  IN P_CITY 		NVARCHAR(255),
  IN P_COUNTRYCODE 	NVARCHAR(2),
  IN P_ZIPCODE 		NVARCHAR(32),
  IN P_MIDDLENAME 	NVARCHAR(255),
  IN P_PROFESSION 	NVARCHAR(255),
  IN P_SOURCEID	 	NVARCHAR(255),
  IN P_EXTERNALKEY 	NVARCHAR(255),
  IN P_ONLYHCP 		NVARCHAR(10)
 ) 
	LANGUAGE SQLSCRIPT
	SQL SECURITY INVOKER AS
	--DEFAULT SCHEMA <default_schema_name>
	--READS SQL DATA AS
BEGIN

  DECLARE accConQuery 		NVARCHAR(5000);
  DECLARE resolverQuery		NVARCHAR(5000);
  DECLARE grIDs				NVARCHAR(1000);
  CREATE LOCAL TEMPORARY TABLE #queryResults (
  	CONTENT_ID 			INTEGER,
  	ACC_CON_ID 			DECIMAL(34,0),
  	GR_ID				DECIMAL(34,0),
  	SOURCE_SYSTEM_LK	NVARCHAR(255),
  	TITLE				NVARCHAR(255),
  	S_ORG_NAME			NVARCHAR(255),
  	S_PERS_NAME			NVARCHAR(255),
  	STREET				NVARCHAR(255),
  	ZIPCODE				NVARCHAR(255),
  	CITY				NVARCHAR(255),
  	COUNTRY				NVARCHAR(255),
  	COUNTRY_CODE		NVARCHAR(255),
  	IS_TO_BE_FORGOTTEN	NVARCHAR(255),
  	SOURCE_SYSTEM		NVARCHAR(255),
  	SOURCE_ID			NVARCHAR(255),
  	PROFESSION			NVARCHAR(255),
  	HCX_TYPE			NVARCHAR(255),
  	ENTITY_TYPE			NVARCHAR(255),
  	SPECIALISATION		NVARCHAR(255),
  	ACC_TYPE			NVARCHAR(255),
  	FIRST_NAME			NVARCHAR(255),
  	MIDDLE_NAME			NVARCHAR(255),
  	LAST_NAME			NVARCHAR(255),
  	ID_NUMBER			NVARCHAR(255),
  	IS_DELETED			NVARCHAR(255),
  	ISSUED_BY			NVARCHAR(255),
  	ADDR_ID 			DECIMAL(34,0)
  );
  
  accConQuery := 'INSERT INTO #queryResults
   ';
  accConQuery := accConQuery || ' SELECT * FROM "_SYS_BIC"."bayer.cdis.concur.models/GOLDEN_RECORD_DELTA_CV" WHERE ';
  
  IF P_HCXTYPE = ''
  THEN
  	accConQuery := accConQuery || 'HCX_TYPE = ''HCP'' ';
  ELSE
  	accConQuery := accConQuery || 'HCX_TYPE = ''' || P_HCXTYPE || ''' ';
  END IF;

  IF P_ID != 0
  THEN
  	accConQuery := accConQuery || 'AND ACC_CON_ID = '|| P_ID || ' ';
  END IF;
  
  IF P_PERSNAME != '' --S_PERS_NAME, S_ORG_NAME
  THEN
    accConQuery := accConQuery || 'AND ( CONTAINS( S_PERS_NAME, ''' || P_PERSNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
    accConQuery := accConQuery || 'AND CONTAINS( S_ORG_NAME, ''' || P_PERSNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ) ';
  END IF;
  
  IF P_FIRSTNAME != ''
  THEN
    accConQuery := accConQuery || 'AND CONTAINS( FIRST_NAME, ''' || P_FIRSTNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
  END IF;
  
  IF P_ORGNAME != ''
  THEN
    accConQuery := accConQuery || 'AND CONTAINS( S_ORG_NAME, ''' || P_ORGNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
  END IF;
  
  IF P_TITLE != ''
  THEN
  	accConQuery := accConQuery || 'AND TITLE = '''|| P_TITLE || ''' ';
  END IF;
  
  IF P_STREET != ''
  THEN
    accConQuery := accConQuery || 'AND CONTAINS( STREET, ''' || P_STREET || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
  END IF;
  
  IF P_CITY != ''
  THEN
    accConQuery := accConQuery || 'AND CONTAINS( CITY, ''' || P_CITY || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
  END IF;
  
  IF P_COUNTRYCODE != ''
  THEN
  	accConQuery := accConQuery || 'AND COUNTRY_CODE = '''|| P_COUNTRYCODE || ''' ';
  END IF;
  
  IF P_ZIPCODE != ''
  THEN
  	accConQuery := accConQuery || 'AND ZIPCODE = '''|| P_ZIPCODE || ''' ';
  END IF;
  
  IF P_MIDDLENAME != ''
  THEN
  	accConQuery := accConQuery || 'AND MIDDLE_NAME = '''|| P_MIDDLENAME || ''' ';
  END IF;
  
  IF P_PROFESSION != ''
  THEN
    accConQuery := accConQuery || 'AND CONTAINS( PROFESSION, ''' || P_PROFESSION || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
  END IF;
  
  IF P_SOURCEID != ''
  THEN
  	accConQuery := accConQuery || 'AND SOURCE_ID = '''|| P_SOURCEID || ''' ';
  END IF;
  
  IF P_EXTERNALKEY != ''
  THEN
  	accConQuery := accConQuery || 'AND ID_NUMBER = '''|| P_EXTERNALKEY || ''' ';
  END IF;
 
  EXECUTE IMMEDIATE accConQuery;
  
  SELECT COUNT(DISTINCT GR_ID)as DISTINCTCOUNT, ACC_CON_ID, ISSUED_BY AS CountGrId FROM #queryResults GROUP BY ISSUED_BY, ACC_CON_ID;
  SELECT COUNT(DISTINCT ACC_CON_ID)as DISTINCTCOUNT, ISSUED_BY FROM #queryResults GROUP BY ISSUED_BY;
 
  SELECT GR_IDs INTO grIDs FROM (
	  SELECT 1, STRING_AGG("GR_ID", ',') as GR_IDs FROM (
	  	SELECT DISTINCT "GR_ID" FROM #queryResults
	  ) GROUP BY 1
  );
   
  SELECT * FROM #queryResults;
 
  DROP TABLE #queryResults;
  
END;
