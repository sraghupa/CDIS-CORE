CREATE PROCEDURE TEST_procWHILE (IN V_INDEX2 INTEGER) LANGUAGE SQLSCRIPT
AS
BEGIN
	DECLARE v_index1 INT = 0;
	WHILE :v_index1 < :V_INDEX2 DO
		insert into TT_ETKKB_0724_WHILETEST
		select :v_index1 from dummy;
		v_index1 = :v_index1 + 1;
	END WHILE;
END;