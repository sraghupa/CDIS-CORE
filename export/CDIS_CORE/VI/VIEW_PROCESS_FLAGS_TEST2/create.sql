CREATE VIEW "CDIS_CORE"."VIEW_PROCESS_FLAGS_TEST2" ( "ID", "IN_TBFCON", "IN_UDCCON", "IN_EASCON", "IN_MATCON", "IN_SUBCON" ) AS (select
	 BA.ID,
	IFNULL(DEL.IN_TBFCON,
	BA.IN_TBFCON),
	IFNULL(DEL.IN_UDCCON,
	BA.IN_UDCCON),
	IFNULL(DEL.IN_EASCON,
	BA.IN_EASCON),
	IFNULL(DEL.IN_MATCON,
	BA.IN_MATCON),
	IFNULL(DEL.IN_SUBCON,
	BA.IN_SUBCON) 
from(( select
	ACC_CON_ID as ID,
	IN_TBFCON,
	IN_UDCCON,
	IN_EASCON,
	IN_MATCON,
	IN_SUBCON 
		from PROCESS_FLAGS_MBATCH) BA 
	LEFT OUTER JOIN (select
	 ID,
	 MAX(IN_TBFCON) as IN_TBFCON,
	 MAX(IN_UDCCON) as IN_UDCCON,
	 MAX(IN_EASCON) as IN_EASCON,
	 MAX(IN_MATCON) as IN_MATCON,
	 MAX(IN_SUBCON) as IN_SUBCON 
		from ( select
	 ID,
	IN_TBFCON,
	null as IN_UDCCON,
	null as IN_EASCON,
	null as IN_MATCON,
	null as IN_SUBCON 
			from( select
	 ROW_NUMBER() OVER (PARTITION BY ID 
					order by MODIFIED_AT desc,
	 STATUS desc) as RD,
	ID,
	IFNULL(STATUS,
	'N') as IN_TBFCON 
				from( select
	 FL.ID,
	FL.STATUS,
	case when FL.STATUS='Y' 
					then EV.ENDED_AT 
					else EV.STARTED_AT 
					end as MODIFIED_AT 
					FROM DT_PROCESS_FLAGS FL 
					inner join DT_PROCESS_EVENTS EV on FL.JOB_ID=EV.JOB_ID 
					and FL.ENTITY='ACC_CON' 
					and FL.FLAG='IN_TBFCON' --where (EV.ENDED_AT is not null and EV.ENDED_AT<v_timestamp and FL.STATUS='Y') or (FL.STATUS='N' and EV.STARTED_AT < v_timestamp)  

					order by MODIFIED_AT desc,
	 STATUS desc) ) 
			where RD=1 
			UNION select
	 ID,
	null as IN_TBFCON,
	IN_UDCCON,
	null as IN_EASCON,
	null as IN_MATCON,
	null as IN_SUBCON 
			from( select
	 ROW_NUMBER() OVER (PARTITION BY ID 
					order by MODIFIED_AT desc,
	 STATUS desc) as RD,
	ID,
	IFNULL(STATUS,
	'N') as IN_UDCCON 
				from( select
	 FL.ID,
	FL.STATUS,
	case when FL.STATUS='Y' 
					then EV.ENDED_AT 
					else EV.STARTED_AT 
					end as MODIFIED_AT 
					FROM DT_PROCESS_FLAGS FL 
					inner join DT_PROCESS_EVENTS EV on FL.JOB_ID=EV.JOB_ID 
					and FL.ENTITY='ACC_CON' 
					and FL.FLAG='IN_UDCCON' --where (EV.ENDED_AT is not null and EV.ENDED_AT<v_timestamp and FL.STATUS='Y') or (FL.STATUS='N' and EV.STARTED_AT < v_timestamp)  

					order by MODIFIED_AT desc,
	 STATUS desc) ) 
			where RD=1 
			UNION select
	 ID,
	null as IN_TBFCON,
	null as IN_UDCCON,
	IN_EASCON,
	null as IN_MATCON,
	null as IN_SUBCON 
			from( select
	 ROW_NUMBER() OVER (PARTITION BY ID 
					order by MODIFIED_AT desc,
	 STATUS desc) as RD,
	ID,
	IFNULL(STATUS,
	'N') as IN_EASCON 
				from( select
	 FL.ID,
	FL.STATUS,
	case when FL.STATUS='Y' 
					then EV.ENDED_AT 
					else EV.STARTED_AT 
					end as MODIFIED_AT 
					FROM DT_PROCESS_FLAGS FL 
					inner join DT_PROCESS_EVENTS EV on FL.JOB_ID=EV.JOB_ID 
					and FL.ENTITY='ACC_CON' 
					and FL.FLAG='IN_EASCON' --where (EV.ENDED_AT is not null and EV.ENDED_AT<v_timestamp and FL.STATUS='Y') or (FL.STATUS='N' and EV.STARTED_AT < v_timestamp)  

					order by MODIFIED_AT desc,
	 STATUS desc) ) 
			where RD=1 
			UNION select
	 ID,
	null as IN_TBFCON,
	null as IN_UDCCON,
	null as IN_EASCON,
	IN_MATCON,
	null as IN_SUBCON 
			from( select
	 ROW_NUMBER() OVER (PARTITION BY ID 
					order by MODIFIED_AT desc,
	 STATUS desc) as RD,
	ID,
	IFNULL(STATUS,
	'N') as IN_MATCON 
				from( select
	 FL.ID,
	FL.STATUS,
	case when FL.STATUS='Y' 
					then EV.ENDED_AT 
					else EV.STARTED_AT 
					end as MODIFIED_AT 
					FROM DT_PROCESS_FLAGS FL 
					inner join DT_PROCESS_EVENTS EV on FL.JOB_ID=EV.JOB_ID 
					and FL.ENTITY='ACC_CON' 
					and FL.FLAG='IN_MATCON' --where (EV.ENDED_AT is not null and EV.ENDED_AT<v_timestamp and FL.STATUS='Y') or (FL.STATUS='N' and EV.STARTED_AT < v_timestamp)  

					order by MODIFIED_AT desc,
	 STATUS desc) ) 
			where RD=1 
			UNION select
	ID,
	null as IN_TBFCON,
	null as IN_UDCCON,
	null as IN_EASCON,
	null as IN_MATCON,
	IN_SUBCON 
			from( select
	 ROW_NUMBER() OVER (PARTITION BY ID 
					order by MODIFIED_AT desc,
	 STATUS desc) as RD,
	ID,
	IFNULL(STATUS,
	'N') as IN_SUBCON 
				from( select
	 FL.ID,
	FL.STATUS,
	case when FL.STATUS='Y' 
					then EV.ENDED_AT 
					else EV.STARTED_AT 
					end as MODIFIED_AT 
					FROM DT_PROCESS_FLAGS FL 
					inner join DT_PROCESS_EVENTS EV on FL.JOB_ID=EV.JOB_ID 
					and FL.ENTITY='ACC_CON' 
					and FL.FLAG='IN_SUBCON' --where (EV.ENDED_AT is not null and EV.ENDED_AT<v_timestamp and FL.STATUS='Y') or (FL.STATUS='N' and EV.STARTED_AT < v_timestamp)  

					order by MODIFIED_AT desc,
	 STATUS desc) ) 
			where RD=1 ) 
		GROUP BY ID) DEL ON BA.ID=DEL.ID )) WITH READ ONLY