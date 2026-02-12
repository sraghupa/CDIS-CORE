CREATE  PROCEDURE CDIS_CORE.LOAD_GRAPH_AMAT_CS_HR 
LANGUAGE SQLSCRIPT
AS
BEGIN 

execute immediate 'DELETE FROM CDIS_CORE.GRAPH_VERTICES_CS_AMAT_HR';
execute immediate 'DELETE FROM CDIS_CORE.GRAPH_EDGES_CS_AMAT_HR';



insert into CDIS_CORE.GRAPH_VERTICES_CS_AMAT_HR(PERMA_MATCH_ID) 
     select distinct PERMA_MATCH_ID
     from(
       select distinct ACC_CON_ID1 as PERMA_MATCH_ID from "CDIS_CORE"."DT_AMAT_CS_HR_MATCH"  
       union
       select distinct ACC_CON_ID2 as PERMA_MATCH_ID from "CDIS_CORE"."DT_AMAT_CS_HR_MATCH" 
      )
;


insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT_HR 
       select CDIS_CORE.SEQ_GRAPH_EDGES_AMAT_HR_CS.nextval, * 
       from (select distinct
       ACC_CON_ID2,ACC_CON_ID1,'FROM','100' 
       from CDIS_CORE.DT_AMAT_CS_HR_MATCH 
       );


insert into CDIS_CORE.GRAPH_EDGES_CS_AMAT_HR
       select CDIS_CORE.SEQ_GRAPH_EDGES_AMAT_HR_CS.nextval, * 
       from (select distinct
       ACC_CON_ID1,ACC_CON_ID2,'TO','100' 
       from CDIS_CORE.DT_AMAT_CS_HR_MATCH 
       );
commit;

END;