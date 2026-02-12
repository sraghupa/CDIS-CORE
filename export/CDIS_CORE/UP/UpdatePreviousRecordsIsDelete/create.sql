CREATE PROCEDURE "UpdatePreviousRecordsIsDelete"
LANGUAGE SQLSCRIPT
AS
BEGIN
    -- Mark all but the latest JOB_ID per ID as deleted
    MERGE INTO "CDIS_IQVIA"."S_CDIS_KEY_MAPPING" AS T
    USING (
        SELECT ID, JOB_ID
        FROM (
            SELECT
                ID,
                JOB_ID,
                ROW_NUMBER() OVER (PARTITION BY ID ORDER BY JOB_ID DESC) AS RN
            FROM "CDIS_IQVIA"."S_CDIS_KEY_MAPPING"
        ) R
        WHERE R.RN > 1
    ) AS S
        ON (T.ID = S.ID AND T.JOB_ID = S.JOB_ID)
    WHEN MATCHED THEN
        UPDATE SET T.IS_DELETED = 'Y';

END;