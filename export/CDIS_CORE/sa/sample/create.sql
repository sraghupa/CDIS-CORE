CREATE PROCEDURE "sample"
LANGUAGE SQLSCRIPT
--SQL SECURITY INVOKER

AS
BEGIN
 
 
  /* If you need p_JobStartedAt for auditing, you can add an UPDATE to stamp a column.
     Keeping it unused is allowed but consider removing the parameter if not needed. */
 
  -- Update IS_DELETED: 'Y' for rows with GR_ID = MAX(GR_ID), else 'N'
  UPDATE dummy1 AS KM
     SET "IS_DELETED" =
         CASE
           WHEN KM."GR_ID" NOT IN (
                 SELECT distinct (S."GR_ID")
                   FROM dummy1 AS S
               )
           THEN 'Y'
          /*WHEN KM."GR_ID" NOT IN (
                 SELECT MAX(S2."GR_ID")
                   FROM "CDIS_IQVIA"."S_CDIS_KEY_MAPPING" AS S2
         --      )*/
           ELSE 'N'
           --ELSE GR_ID
         END;
 
END;