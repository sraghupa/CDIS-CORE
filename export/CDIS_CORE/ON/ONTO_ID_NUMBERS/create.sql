CREATE VIEW "CDIS_CORE"."ONTO_ID_NUMBERS" ( "ACC_CON_LK", "ID", "SOURCE_SYSTEM", "ACC_CON_ID", "TYPE", "ID_NUMBER", "ISSUED_BY", "VALID_FROM", "VALID_TO", "IS_DELETED" ) AS (select
acc."SOURCE_SYSTEM_LK" as ACC_CON_LK,
idn."ID",
idn."SOURCE_SYSTEM",
idn."ACC_CON_ID",
idn."TYPE",
idn."ID_NUMBER",
idn."ISSUED_BY",
idn."VALID_FROM",
idn."VALID_TO",
idn."IS_DELETED"
from "CDIS_CORE"."DELTA_UDM_ACC_CON" acc
inner join "CDIS_CORE"."DELTA_UDM_ID_NUMBERS" idn on acc.id = idn.acc_con_id
where acc.gr_id is not null) WITH READ ONLY