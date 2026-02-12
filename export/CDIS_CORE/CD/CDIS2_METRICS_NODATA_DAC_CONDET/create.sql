CREATE VIEW "CDIS_CORE"."CDIS2_METRICS_NODATA_DAC_CONDET" ( "SOURCE", "SYS_CHANGED" ) AS (SELECT "SOURCE" , "SYS_CHANGED" from 
(select distinct source,max(sys_changed) as sys_changed from "CDIS_STAGE"."DELTA_DAC_CONTACT_DETAIL" 
where (source,sys_country_code) in (select distinct source_system,country_code from CDIS_CORE.u_dac_system_config where delta=1) group by source)
where sys_changed < (ADD_DAYS (TO_DATE (cast(current_timestamp as varchar(10)) , 'YYYY-MM-DD'), -14))) WITH READ ONLY