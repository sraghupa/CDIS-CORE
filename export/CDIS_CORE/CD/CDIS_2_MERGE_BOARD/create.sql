CREATE PROCEDURE "CDIS_CORE"."CDIS_2_MERGE_BOARD" (
  IN P_ENTITY_TYPE        NVARCHAR(255),      
  IN P_REV_GROUP_NUMBER INT
) 
LANGUAGE SQLSCRIPT
AS
BEGIN
DECLARE V_GR_IDS NVARCHAR(5000)='' ;
DECLARE EXIST INTEGER =0;
DELETE FROM DT_MERGE_BOARD;
execute immediate 
'INSERT INTO DT_MERGE_BOARD
SELECT DISTINCT GR_ID FROM UDM_KEY_MAP WHERE ACC_CON_ID IN(SELECT ACC_CON_ID FROM DELTA_MATCH_REVIEW WHERE REVIEW_STATUS=''P'' AND 
GROUP_NUMBER='''||P_REV_GROUP_NUMBER|| '''and ENTITY_TYPE='''||P_ENTITY_TYPE||''' AND JOB_ID IN (SELECT JOB_ID FROM UI_POINTER WHERE IS_CURRENT=''Y'')) AND GR_ID IS NOT NULL';
select count(*) into exist from (SELECT * FROM DT_MERGE_BOARD);
IF :exist < 1
then
execute immediate
'select mb."ACC_CON_ID",
                     mb."GR_ID",
                     mb."REVIEW_STATUS" ,
                     mb."GROUP_NUMBER",
                     ac."S_ORG_NAME",
                     ac."S_PERS_NAME",
                     ac."ENTITY_TYPE_UDC" as ENTITY_TYPE,
                     ac."IS_DELETED",
                     ac."SOURCE_SYSTEM",
                     ac."SOURCE_SYSTEM_LK",
                     ac."COUNTRY_CODE",
                     ac."PERMA_MATCH_ID",
                     ad."ID" as ADDR_ID,
                     ad."STREET",
                     ad."CITY",
                     ad."ZIPCODE",
                     ad."COUNTRY_CODE" as ADDR_COUNTRY_CODE,
                     ad."IS_DELETED" as ADDR_IS_DELETED,
                     ac."SOURCE_ID",
                     RL."NO_MATCH_ACC_CON_ID"
              FROM "CDIS_CORE"."DELTA_MATCH_REVIEW" mb
              INNER JOIN "CDIS_CORE"."VIEW_ACC_CON_UDM_UDC" ac
                     ON ac.ID = mb.ACC_CON_ID
             LEFT JOIN (select distinct acc_con_id1, string_agg(acc_con_id2||'','') as "NO_MATCH_ACC_CON_ID" from "CDIS_CORE"."UDM_RELATIONS" 
             				where "SUPER_TYPE" = ''CDIS_NO_MATCH''
							group by acc_con_id1
							union
							select distinct acc_con_id2 as acc_con_id1, string_agg(acc_con_id1||'','') as NO_MATCH_ACC_CON_ID from "CDIS_CORE"."UDM_RELATIONS"  
             				where super_type = ''CDIS_NO_MATCH''
							group by acc_con_id2 
							) RL 
					on (mb.ACC_CON_ID = RL.ACC_CON_ID1)
              LEFT JOIN "CDIS_CORE"."UDM_ADDRESSES" ad
                     ON mb.ACC_CON_ID = ad.ACC_CON_ID
              WHERE mb.JOB_ID IN(SELECT JOB_ID FROM UI_POINTER WHERE IS_CURRENT=''Y'') AND REVIEW_STATUS=''P'' AND 
                      GROUP_NUMBER='''||P_REV_GROUP_NUMBER|| '''and mb.ENTITY_TYPE='''||P_ENTITY_TYPE||'''' ;
else
SELECT A INTO V_GR_IDS FROM (SELECT top 1 STRING_AGG(''''''||GR_IDS||''''',') as A FROM DT_MERGE_BOARD);
SELECT A INTO V_GR_IDS FROM (SELECT SUBSTR(V_GR_IDS,1,LENGTH(V_GR_IDS)-1) as A FROM DUMMY);
V_GR_IDS := ''''||V_GR_IDS||'''';
execute immediate
'SELECT DISTINCT
                        mb."ACC_CON_ID",
                     mb."GR_ID",
                     mb."REVIEW_STATUS" ,
                     mb."GROUP_NUMBER",
                     ac."S_ORG_NAME",
                     ac."S_PERS_NAME",
                     ac."ENTITY_TYPE_UDC" as ENTITY_TYPE,
                     ac."IS_DELETED",
                     ac."SOURCE_SYSTEM",
                     ac."SOURCE_SYSTEM_LK",
                     ac."COUNTRY_CODE",
                     ac."PERMA_MATCH_ID",
                     ad."ID" as ADDR_ID,
                     ad."STREET",
                     ad."CITY",
                     ad."ZIPCODE",
                     ad."COUNTRY_CODE" as ADDR_COUNTRY_CODE,
                     ad."IS_DELETED" as ADDR_IS_DELETED,
                     ac."SOURCE_ID",
                     RL."NO_MATCH_ACC_CON_ID",
                     IFNULL(UI."SPLIT_COMPONENT_ID", ac.PERMA_MATCH_ID) as "SPLIT_COMPONENT_ID"
FROM "_SYS_BIC"."bayer.cdis/VIEW_CDIS2_MERGE_BOARD"(''PLACEHOLDER'' = (''$$p_GR_ID$$'',
       '||V_GR_IDS||'))mb
              INNER JOIN "CDIS_CORE"."VIEW_ACC_CON_UDM_UDC" ac
                     ON ac.ID = mb.ACC_CON_ID
              LEFT JOIN (select distinct acc_con_id1, string_agg(acc_con_id2||'','') as "NO_MATCH_ACC_CON_ID" from "CDIS_CORE"."UDM_RELATIONS" 
             				where "SUPER_TYPE" = ''CDIS_NO_MATCH''
							group by acc_con_id1
							union
							select distinct acc_con_id2 as acc_con_id1, string_agg(acc_con_id1||'','') as NO_MATCH_ACC_CON_ID from "CDIS_CORE"."UDM_RELATIONS"  
             				where super_type = ''CDIS_NO_MATCH''
							group by acc_con_id2 
							) RL 
					on (mb.ACC_CON_ID = RL.ACC_CON_ID1)
              LEFT JOIN "CDIS_CORE"."UDM_ADDRESSES" ad
                     ON mb.ACC_CON_ID = ad.ACC_CON_ID
              LEFT JOIN "CDIS2_SPLIT_UI_COMPONENT" UI
                     ON mb.GR_ID = UI.GR_ID
                   AND
                     ac.PERMA_MATCH_ID = UI.PERMA_MATCH_ID
       ';
END IF;
END