CREATE PROCEDURE "CDIS_CORE"."CDIS_2_LAKEHOUSE_SCE" LANGUAGE SQLSCRIPT AS
        BEGIN
        DECLARE CUSTOMCONDITION CONDITION FOR SQL_ERROR_CODE 10001;
        DECLARE v_num_checkpoint         INTEGER;
        DECLARE v_max_num_checkpoint     INTEGER;
        UPDATE "CDIS_CORE"."CDIS_2_LAKEHOUSE_SHA"
        SET LOAD_STATUS=1
        WHERE LOAD_STATUS=0;
        UPDATE "CDIS_CORE"."CDIS_2_LAKEHOUSE_CHK"
        SET EXTRACTION_TIME = CURRENT_UTCTIMESTAMP;
        COMMIT;
        SELECT NUM_BATCHES_SCAN, MAX_NUM_BATCHES_SCAN INTO v_num_checkpoint, v_max_num_checkpoint  FROM "CDIS_CORE"."CDIS_2_LAKEHOUSE_CHK";
        IF :v_num_checkpoint >= :v_max_num_checkpoint AND :v_max_num_checkpoint > 0 THEN SIGNAL CUSTOMCONDITION SET message_text = 'reached end of delta'; END IF;
        END;