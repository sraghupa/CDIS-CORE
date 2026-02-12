CREATE PROCEDURE GET_SEQ_VALUE(IN seq_number int,OUT seq_value int) 
LANGUAGE SQLSCRIPT
AS
BEGIN 

delete from GET_SEQ_VALUE_TABLE;
execute immediate
'insert into GET_SEQ_VALUE_TABLE values ("CDIS_CORE"."_SYS_SEQUENCE_'||seq_number||'_#0_#".nextval)';

select seq into seq_value from (select top 1 seq_value as seq from GET_SEQ_VALUE_TABLE);
END;