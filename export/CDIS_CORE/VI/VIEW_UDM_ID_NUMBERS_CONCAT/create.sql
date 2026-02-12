CREATE VIEW "CDIS_CORE"."VIEW_UDM_ID_NUMBERS_CONCAT" ( "ID", "REF_ID", "SOURCE_SYSTEM", "SOURCE_ID", "SOURCE_SYSTEM_LK", "ACC_CON_ID", "TYPE", "ID_NUMBER", "ISSUED_BY", "VALID_FROM", "VALID_TO", "IS_DELETED", "CREATED_AT", "SOURCE_MODIFIED_AT", "MODIFIED_BY", "MODIFIED_AT" ) AS (((select
	 -- 1:1 aus UDM_ID_NUMBERS
     "ID"  ,
	 "REF_ID"  ,
	 "SOURCE_SYSTEM"  ,
	 "SOURCE_ID" ,
	 "SOURCE_SYSTEM_LK"  ,
	 "ACC_CON_ID"  ,
	 "TYPE" ,
	 "ID_NUMBER" ,
	 "ISSUED_BY"  ,
	 "VALID_FROM" ,
	 "VALID_TO" ,
	 "IS_DELETED" ,
	 "CREATED_AT" ,
	 "SOURCE_MODIFIED_AT" ,
	 "MODIFIED_BY"  ,
	 "MODIFIED_AT"  
from CDIS_CORE.UDM_ID_NUMBERS) UNION (select 
null,
ref_id,
source_system,
null,
null,
A.acc_con_id,
'FOREIGN_KEY',
rtrim(ltrim(A.id_number))||rtrim(ltrim(B.id_number)),
A.issued_by_concat,
null,
null,
'N',
null,
null,
'CDIS_CONCAT',
null
from
(select issued_by_1, u1.issued_by_concat, n1.acc_con_id, n1.id_number, a.ref_id, a.source_system 
from cdis_core.udm_id_numbers n1
inner join udm_acc_con a on a.id = n1.acc_con_id
inner join cdis_core.U_EXTKEY_CONCAT u1 on 
a.SOURCE_SYSTEM = u1.SOURCE_SYSTEM and 
a.COUNTRY_CODE = u1.COUNTRY_CODE and 
n1.ISSUED_BY = u1.ISSUED_BY_1 and 
u1.IS_ACTIVE = 'Y' and
n1.is_deleted = 'N') A
inner join
(select issued_by_2, u2.issued_by_concat, n1.acc_con_id, n1.id_number
from cdis_core.udm_id_numbers n1
inner join udm_acc_con a on a.id = n1.acc_con_id
inner join cdis_core.U_EXTKEY_CONCAT u2 on 
a.SOURCE_SYSTEM = u2.SOURCE_SYSTEM and 
a.COUNTRY_CODE = u2.COUNTRY_CODE and 
n1.ISSUED_BY = u2.ISSUED_BY_2 and 
u2.IS_ACTIVE = 'Y' and
n1.is_deleted = 'N') B
on A.issued_by_concat=B.issued_by_concat
and A.acc_con_id=B.acc_con_id))) WITH READ ONLY