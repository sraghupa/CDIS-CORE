CREATE PROCEDURE CDIS_CORE.IMPORT_CSV_INTO_TABLE ( 
     IN path NVARCHAR(200), 
     IN table_name NVARCHAR(200)) 
     LANGUAGE SQLSCRIPT 
     SQL SECURITY INVOKER 
     AS
BEGIN
/***************************** 
  This procedure import csv file
  from a given path into a given table
*****************************/

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION SELECT ::SQL_ERROR_CODE, ::SQL_ERROR_MESSAGE FROM DUMMY;
END;
execute immediate
'IMPORT FROM CSV FILE'|| :path ||'INTO' || :table_name || 'WITH RECORD
   DELIMITED BY ''\n''
   FIELD DELIMITED BY '','' ';
END;