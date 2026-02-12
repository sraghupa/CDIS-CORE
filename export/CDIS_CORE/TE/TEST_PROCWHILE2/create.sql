CREATE PROCEDURE TEST_procWHILE2 (IN BATCH_SIZE INTEGER) LANGUAGE SQLSCRIPT
AS
BEGIN
	DECLARE v_index1 INT = 0;
	DECLARE TABLE_COUNT INT = 0;
	DECLARE offset_counter INT = 0;
	
	SELECT c into TABLE_COUNT from (select COUNT(*) as c FROM TT_ETKKB_0724_WHILETEST);
	
	WHILE :v_index1*:BATCH_SIZE < :TABLE_COUNT DO
		offset_counter=:BATCH_SIZE * :v_index1;
		insert into TT_ETKKB_0724_WHILETEST2
		select "1",:v_index1 from TT_ETKKB_0724_WHILETEST LIMIT :BATCH_SIZE offset :offset_counter;
		v_index1 = :v_index1 + 1;
	END WHILE;
	
	
END;