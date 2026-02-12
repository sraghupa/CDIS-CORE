CREATE PROCEDURE CLEAN_CDIS2_CORE_TEMP_TABLES()
LANGUAGE SQLSCRIPT
AS
BEGIN 

/***This procedure cleans up Temp Tables lIKE 'DT\_\_%' which are created at least 4 months
 before the current timestamp from CDIS_CORE.***/

DECLARE vCounter INTEGER;
DECLARE vDate VARCHAR(20);
DECLARE vDropTab VARCHAR(1000);
DECLARE vRowCounter INTEGER := 0;
DECLARE vRowFlag INTEGER;
DECLARE vTableName VARCHAR(255);


 	 
vRowFlag := 0;
SELECT COUNT(*) INTO vRowFlag FROM M_TABLES WHERE SCHEMA_NAME = 'CDIS_CORE' AND TABLE_NAME = 'TT_CDIS2_CLEAN_CORE_TEMP_TABLES';

DROP TABLE "CDIS_CORE"."TT_CDIS2_CLEAN_CORE_TEMP_TABLES";

 CREATE COLUMN TABLE "CDIS_CORE"."TT_CDIS2_CLEAN_CORE_TEMP_TABLES" AS 
 (SELECT TABLE_NAME FROM
     (SELECT TABLE_NAME FROM M_TABLES WHERE SCHEMA_NAME = 'CDIS_CORE'
 	   AND TABLE_NAME lIKE 'DT\_\_%' ESCAPE '\'
 	   
 	  )
 
  );
 																		  

 --Drop the TT tables with the date older than or equal to vDate.
	
 SELECT COUNT(*)
 INTO vRowCounter 
 FROM  "CDIS_CORE"."TT_CDIS2_CLEAN_CORE_TEMP_TABLES";
 
 FOR vCounter IN 0..:vRowCounter-1 DO
  	SELECT TABLE_NAME INTO vTableName FROM "CDIS_CORE"."TT_CDIS2_CLEAN_CORE_TEMP_TABLES" LIMIT 1 OFFSET :vCounter;
 --Compare the date of TT table to vDate.
   	
  	 vDropTab := 'DROP TABLE '|| :vTableName || ' restrict';
  	EXEC vDropTab;

 END FOR;

	select 'Following tables have been dropped.' from dummy;
  	select  * from "CDIS_CORE"."TT_CDIS2_CLEAN_CORE_TEMP_TABLES";
  	
END;