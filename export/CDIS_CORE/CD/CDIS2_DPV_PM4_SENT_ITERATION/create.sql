CREATE  PROCEDURE "CDIS_CORE"."CDIS2_DPV_PM4_SENT_ITERATION"(IN p_IDocLimit INTEGER)

LANGUAGE SQLSCRIPT
AS
BEGIN
 
  ----------------------------------------------------------------
  -- MAIN SEND LOOP
  ----------------------------------------------------------------
  WHILE EXISTS (
    SELECT 1
    FROM "CDIS_CORE"."S_DPV_PM4_GR_ACC_CON_ID_1"
    WHERE STATUS = 'Y'
      AND SENT   = 'N'
  )
  DO
 
    --------------------------------------------------------------
    -- PICK l_limit RECORDS (LARGE GR_ID GROUPS FIRST)
    --------------------------------------------------------------
 
-- Create temp table structure only (no rows)
CREATE LOCAL TEMPORARY COLUMN TABLE #TMP_SEND AS
  (SELECT T.GR_ID, T.ACC_CON_ID
     FROM "CDIS_CORE"."S_DPV_PM4_GR_ACC_CON_ID_1" T)
WITH NO DATA;

-- Insert rows using parameter (allowed in DML)
INSERT INTO #TMP_SEND (GR_ID, ACC_CON_ID)
SELECT
  X.GR_ID,
  X.ACC_CON_ID
FROM
(
  SELECT
    T.GR_ID,
    T.ACC_CON_ID,
    ROW_NUMBER() OVER (
      ORDER BY G.CNT DESC, T.GR_ID
    ) AS RN
  FROM "CDIS_CORE"."S_DPV_PM4_GR_ACC_CON_ID_1" T
  INNER JOIN
  (
    SELECT
      GR_ID,
      COUNT(*) AS CNT
    FROM "CDIS_CORE"."S_DPV_PM4_GR_ACC_CON_ID_1"
    WHERE STATUS = 'Y'
      AND SENT   = 'N'
    GROUP BY GR_ID
  ) G
    ON T.GR_ID = G.GR_ID
  WHERE T.STATUS = 'Y'
    AND T.SENT   = 'N'
) X
WHERE X.RN <= :p_IDocLimit;  

 
    --------------------------------------------------------------
   
    -- Source = #TMP_SEND
    --------------------------------------------------------------
 
    --------------------------------------------------------------
    -- MARK ONLY SENT RECORDS
    --------------------------------------------------------------
    UPDATE "CDIS_CORE"."S_DPV_PM4_GR_ACC_CON_ID_1" M
    SET SENT = 'Y'
    WHERE EXISTS (
      SELECT 1
      FROM #TMP_SEND S
      WHERE S.GR_ID      = M.GR_ID
        AND S.ACC_CON_ID = M.ACC_CON_ID
    );
 
    DROP TABLE #TMP_SEND;
 
  END WHILE;
 
END;