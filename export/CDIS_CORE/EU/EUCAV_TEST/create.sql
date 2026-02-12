CREATE PROCEDURE EUCAV_TEST(in extKey nvarchar(255), out qry nvarchar(5000))
LANGUAGE SQLSCRIPT
AS
BEGIN 

select a into qry from(select extkey as a from dummy );
/*select * into qry from (
select 'SELECT
       "GR_ID"
     , "CSM_COUNTRY_CODE"
     , "USE_PRIMARY_REF"
     , "TRUST_SCORE"
     , "CSM_IS_DELETED"
     , "CSM_SOURCE_SYSTEM"
     , "CSM_TYPE"
     , "IS_PR_AD"
     , "CSM_IS_TO_BE_FORGOTTEN"
     , "CSM_QI"
     , "CSM_IS_SUITABLE"
     , "CSM_VALUE_C"
     , "CSM_IS_PRIMARY"
     , "CSM_ATTR_ID"
     , "SOURCE_SYSTEM"
     , "Rank_Column"
FROM
       "_SYS_BIC"."bayer.cdis/CDIS_CONTENT_SPECIFIC_MASTER_CONCUR"(''PLACEHOLDER'' = (''$$p_CSM_LTD$$'', ''01.01.2000''))
WHERE
       "GR_ID" IN
       ('|| GR_ID || '
              
       );'
from (
                            SELECT *
                            FROM
                                   "_SYS_BIC"."bayer.cdis.concur.models/GOLDEN_RECORD_DELTA_CV"('PLACEHOLDER' = ('$$EXTERNAL_KEY$$', '1043712'))
                     )
                     );
execute immediate qry;*/
END;