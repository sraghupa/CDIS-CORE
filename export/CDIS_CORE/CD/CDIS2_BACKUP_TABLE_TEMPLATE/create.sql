CREATE PROCEDURE CDIS_CORE.CDIS2_BACKUP_TABLE_TEMPLATE (IN p_temp_table NVARCHAR(255), IN p_main_table NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN

IF p_temp_table LIKE 'TT%' THEN

execute immediate 
'Drop table '||p_temp_table|| ' ';

execute immediate  
'CREATE COLUMN TABLE '||p_temp_table|| ' LIKE ' ||p_main_table||  ' WITH DATA';

END IF;

END;