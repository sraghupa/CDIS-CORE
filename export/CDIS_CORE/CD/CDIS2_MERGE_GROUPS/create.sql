CREATE PROCEDURE CDIS2_MERGE_GROUPS(IN gr_persist bigint, IN gr_disappear bigint)
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

-- insert records into UI_MATCH_REVIEW table - all records are moved to gr_persist, with the exception of the gr_disappear CDIS record, which remains as is
insert into ui_match_review
select distinct :gr_persist||current_timestamp as job_id,case when acc.id<>:gr_disappear then :gr_persist else :gr_disappear end as gr_id,acc.id as acc_con_id,0,acc.entity_type,'R','CDIS',current_timestamp,'N',NULL,NULL  
from
udm_key_map km
inner join delta_udm_acc_con acc on acc.id=km.acc_con_id 
and km.gr_id is not null
and km.gr_id in (:gr_persist,:gr_disappear) ;



END