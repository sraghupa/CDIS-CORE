CREATE    PROCEDURE "CDIS_CORE"."GOLDEN_RECORD_SEARCH" (
  IN P_HCXTYPE 		NVARCHAR(30),	--ACC_CON HCX_TYPE
  IN P_ACC_CON_ID	DECIMAL,		--ACC_CON ID
  IN P_ADDR_ID		DECIMAL,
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
  IN P_EXTERNALKEY 	NVARCHAR(255)
 ) 
	LANGUAGE SQLSCRIPT
	AS
BEGIN
  DECLARE no_data_found		CONDITION FOR SQL_ERROR_CODE 1299;
  
  DECLARE accConQuery 		NVARCHAR(5000);
  DECLARE resolverQuery		NVARCHAR(5000);
  DECLARE grIDs				NVARCHAR(9999);
  DECLARE itemCount			INTEGER;
  DECLARE loops				INTEGER;
  DECLARE loop_GR			DECIMAL(34,0);
  DECLARE EXIT HANDLER FOR no_data_found BEGIN
   SELECT -1299 FROM DUMMY;
   DROP TABLE #queryResults;
   DROP TABLE #temp1;
  END;
  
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
  	ADDR_ID 			DECIMAL(34,0),
  	RANK_ACC_CON		INTEGER,
  	RANK_ADDRESS		INTEGER,
  	SCORE				DECIMAL(34,5)				
  );
  
  CREATE LOCAL TEMPORARY TABLE #temp1 (
 	 "GR_ID" DECIMAL(34) CS_FIXED NOT NULL,
	 "CSM_VALUE_C" DECIMAL(34) CS_FIXED,
	 "Rank_Column" INT CS_INT 
  );
  accConQuery := 'INSERT INTO #queryResults
   ';
  IF (P_PERSNAME != '')  OR (P_ORGNAME != '') OR (P_STREET != '') OR (P_CITY != '')
  THEN
  accConQuery := accConQuery || ' SELECT TOP 5 *,0,0,SCORE() FROM "_SYS_BIC"."bayer.cdis.concur.models/GOLDEN_RECORD_DELTA_CV"  WHERE SOURCE_SYSTEM NOT IN (''CDIS'',''VEEVA_BR'') AND  ';
  ELSE
  accConQuery := accConQuery || ' SELECT  TOP 5 *,0,0,1 FROM "_SYS_BIC"."bayer.cdis.concur.models/GOLDEN_RECORD_DELTA_CV"  WHERE SOURCE_SYSTEM NOT IN(''CDIS'',''VEEVA_BR'') AND  ';
  END IF;
  
  IF P_HCXTYPE = '' OR P_HCXTYPE = 'Y'
  THEN
  	accConQuery := accConQuery || 'HCX_TYPE = ''HCP'' ';
  ELSE
  	accConQuery := accConQuery || '(HCX_TYPE = ''HCP'' OR HCX_TYPE = ''HCO'' OR HCX_TYPE = ''NON-HCX'' OR HCX_TYPE = ''UNASSIGNED'')';
  END IF;

  IF P_ACC_CON_ID != 0
  THEN
  	accConQuery := accConQuery || 'AND ACC_CON_ID = '|| P_ACC_CON_ID || ' ';
  END IF;
  
  IF P_ADDR_ID != 0
  THEN
  	accConQuery := accConQuery || 'AND ADDR_ID = '|| P_ADDR_ID || ' ';
  END IF;
  
  IF P_PERSNAME != '' --S_PERS_NAME, S_ORG_NAME
  THEN
    accConQuery := accConQuery || 'AND (( CONTAINS( S_PERS_NAME, ''' || P_PERSNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) ';
    accConQuery := accConQuery || 'OR CONTAINS( S_ORG_NAME, ''' || P_PERSNAME || ''', fuzzy( 0.9, ''ts=compare'' ), weight(1) ) )) ';
  END IF;
  
  IF P_FIRSTNAME != ''  
  THEN

       accConQuery := accConQuery || 'AND FIRST_NAME LIKE ''%' || P_FIRSTNAME || '%''';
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
    accConQuery := accConQuery || 'AND PROFESSION LIKE ''%' || P_PROFESSION || '%''';
  END IF;
  
  IF P_SOURCEID != ''
  THEN
  	accConQuery := accConQuery || 'AND SOURCE_SYSTEM_LK = '''|| P_SOURCEID || ''' ';
  END IF;
  
  IF P_EXTERNALKEY != ''
  THEN
  	accConQuery := accConQuery || 'AND ID_NUMBER = '''|| P_EXTERNALKEY || ''' ';
  END IF;
 
  EXECUTE IMMEDIATE accConQuery;
 
  update #queryResults set RANK_ACC_CON=1 where GR_ID IN(
  select GR_ID from #queryResults
  group by GR_ID
  having count(ACC_CON_ID)=1
  );
  
  update #queryResults set RANK_ADDRESS=1 where (GR_ID,ACC_CON_ID) IN(
  select GR_ID,ACC_CON_ID from #queryResults
  group by GR_ID,ACC_CON_ID
  having count(distinct ADDR_ID)=1
  );
  
select coun into itemCount from (  SELECT COUNT(*) as coun FROM #queryResults
	  	WHERE RANK_ACC_CON=0 AND GR_ID IS not null);
	  	
  IF itemCount <> 0 THEN
  
  SELECT GR_IDs INTO grIDs FROM (
	  SELECT 1, STRING_AGG("GR_ID", ',') as GR_IDs FROM (
	  	SELECT TOP 100 "GR_ID",MAX(SCORE) FROM #queryResults
	  	WHERE RANK_ACC_CON=0 AND GR_ID IS not null
	  	GROUP BY GR_ID
	  	ORDER BY MAX(SCORE) desc
	  ) GROUP BY 1
  );
  
  
  EXECUTE IMMEDIATE 
  'INSERT INTO #temp1 
  	SELECT
   "GR_ID",
   "CSM_VALUE_C",
   "Rank_Column" 
	FROM "_SYS_BIC"."bayer.cdisv2.websc.models/CDIS2_CONTENT_SPECIFIC_MASTER_CONCUR"(''PLACEHOLDER'' = (''$$p_CSM_LTD$$'',
	''01.01.2000''), ''PLACEHOLDER'' = (''$$p_GR_ID$$'',
	 '''|| grIDs ||''')) WHERE (("CSM_ATTR_ID" = (''20'')))';
  
  execute immediate
  'UPDATE TT set TT.RANK_ACC_CON=IFNULL(CSM."Rank_Column",900000) from
   #queryResults TT left outer join 
   	#temp1 CSM
	on CSM.CSM_VALUE_C=TT.ACC_CON_ID
	where TT.GR_ID in ('|| grIDs ||')';

  TRUNCATE TABLE #temp1;
  
  EXECUTE IMMEDIATE 
  'INSERT INTO #temp1
  SELECT
   "GR_ID",
   "CSM_VALUE_C",
   "Rank_Column" 
	FROM "_SYS_BIC"."bayer.cdisv2.websc.models/CDIS2_CONTENT_SPECIFIC_MASTER_CONCUR"(''PLACEHOLDER'' = (''$$p_CSM_LTD$$'',
	''01.01.2000'') , ''PLACEHOLDER'' = (''$$p_GR_ID$$'',
	 '''|| grIDs ||''')) WHERE (("CSM_ATTR_ID" = (''21'')))';
  
  execute immediate
  'UPDATE TT set TT.RANK_ADDRESS=IFNULL(CSM."Rank_Column",900000) from
   #queryResults TT left outer join
    #temp1 CSM
	on CSM.CSM_VALUE_C=TT.ADDR_ID
	where TT.GR_ID in ('|| grIDs ||')';
	
	END IF;
	

  
  	select TOP 100 * from(
  	select res.* from #queryResults res
	inner join
	(SELECT GR_ID, MIN(RANK_ACC_CON) as MINRANK FROM #queryResults 
	GROUP BY GR_ID) MIN_RANK
	on MIN_RANK.GR_ID=res.gr_id and res.RANK_ACC_CON=MIN_RANK.MINRANK
	inner join 
	(SELECT GR_ID, ACC_CON_ID, MIN(RANK_ADDRESS) as MINRANK FROM #queryResults 
	GROUP BY GR_ID,ACC_CON_ID) MIN_RANK_ADD
	on MIN_RANK_ADD.GR_ID=res.gr_id and 
	MIN_RANK_ADD.ACC_CON_ID=res.ACC_CON_ID and
	res.RANK_ADDRESS=MIN_RANK_ADD.MINRANK)
	ORDER BY SCORE desc,GR_ID asc;
	
	DROP TABLE #queryResults;
	DROP TABLE #temp1;
  
END;