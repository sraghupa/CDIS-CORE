CREATE PROCEDURE CLEAN_CORE_TEMP_TABLES_BKP_17082021()
LANGUAGE SQLSCRIPT
AS
BEGIN 

/***This procedure cleans up Temp Tables which are created at least 4 months before the current timestamp from CDIS_CORE.***/

DECLARE vCounter INTEGER;
DECLARE vDate VARCHAR(20);
DECLARE vDropTab VARCHAR(1000);
DECLARE vRowCounter INTEGER := 0;
DECLARE vRowFlag INTEGER;
DECLARE vTableName VARCHAR(255);


 	 
vRowFlag := 0;
SELECT COUNT(*) INTO vRowFlag FROM M_TABLES WHERE SCHEMA_NAME = 'CDIS_CORE' AND TABLE_NAME = 'TT_PROC_CLEAN_CORE_TEMP_TABLES';

IF (:vRowFlag > 0 ) THEN
 DROP TABLE "CDIS_CORE"."TT_PROC_CLEAN_CORE_TEMP_TABLES";
END IF;

 CREATE COLUMN TABLE "CDIS_CORE"."TT_PROC_CLEAN_CORE_TEMP_TABLES" AS 
 (SELECT TABLE_NAME FROM
     (SELECT TABLE_NAME FROM M_TABLES WHERE SCHEMA_NAME = 'CDIS_CORE'
 	   AND TABLE_NAME lIKE 'TT_%'
 	   AND SUBSTR(TABLE_NAME,4,5) IN ('EPIVX','EULVO','EUDBY','EPGVI','ETVHX','EUCAV','EUUXW','ETKKB','EUKPQ','EPIVV','ETMWF','EUUXW', 'ELKQL','EOAVJ')
 	   AND LENGTH(LTRIM(SUBSTRING_REGEXPR('[^_]+' IN table_name FROM 1 OCCURRENCE 3),'+-.0123456789'))= 0  
 	  )
 WHERE  LENGTH(SUBSTRING_REGEXPR('[^_]+' IN table_name FROM 1 OCCURRENCE 3)) = 4
 	    AND SUBSTR(SUBSTRING_REGEXPR('[^_]+' IN table_name FROM 1 OCCURRENCE 3),1,2) in (1,2,3,4,5,6,7,8,9,10,11,12)	  
  );
 
 -- Prepare timestamp for 4 months before current timestamp as vDate.
 vDate  := 
 case when month(ADD_MONTHS(CURRENT_TIMESTAMP, -4))>9 then cast(month(ADD_MONTHS(CURRENT_TIMESTAMP, -4)) as nvarchar) else '0'||cast(month(ADD_MONTHS(CURRENT_TIMESTAMP, -4)) as nvarchar) end||cast(substring(year(ADD_MONTHS(CURRENT_TIMESTAMP, -4)),3,2) as nvarchar);
																			  

 --Drop the TT tables with the date older than or equell to vDate.
	
 SELECT COUNT(*)
 INTO vRowCounter 
 FROM  "CDIS_CORE"."TT_PROC_CLEAN_CORE_TEMP_TABLES";
 
 FOR vCounter IN 0..:vRowCounter-1 DO
  	SELECT TABLE_NAME INTO vTableName FROM "CDIS_CORE"."TT_PROC_CLEAN_CORE_TEMP_TABLES" LIMIT 1 OFFSET :vCounter;
 --Compare the date of TT table to vDate.
   	IF  TO_DATE(SUBSTRING_REGEXPR('[^_]+' IN :vTableName FROM 1 OCCURRENCE 3), 'MMYY') <= TO_DATE(:vDate, 'MMYY')
  	THEN vDropTab := 'DROP TABLE '|| :vTableName || ' restrict';
  	EXEC vDropTab;
  	END IF;
 END FOR;


END;