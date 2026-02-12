CREATE VIEW "CDIS_CORE"."CDIS2_METRICS_JOB_RUNTIMES_123" ( "MODULE", "NO_OF_RUNS", "AVG_RUNTIME", "MEDIAN_RUNTIME", "PERC_95" ) AS (select
	 distinct A.module,
	 count(distinct job_id) as no_of_runs,
	 avg(runtime_mins) as avg_runtime,
	 median(runtime_mins) as median_runtime,
	 min(B.PERC_95) 
from ( select
	 *,
	 seconds_between(started_at,
	 ended_at)/60 as runtime_mins
	from "CDIS_CORE"."DT_PROCESS_EVENTS"  
	where ended_at is not null 
	order by 3 desc) A 
left outer join ( SELECT
	 MODULE,
	RUNTIME_MINS as PERC_95 
	from( SELECT
	 MODULE,
	RUNTIME_MINS,
	 ROW_NUMBER() OVER (PARTITION BY Module 
			ORDER BY Percent_Rank ASC) AS ROW_NUMBER 
		from( SELECT
	 MODULE,
	 RUNTIME_MINS,
	 PERCENT_RANK() OVER (PARTITION BY Module 
				ORDER BY RUNTIME_MINS ASC) AS Percent_Rank 
			FROM ( select
	 *,
	 seconds_between(started_at,
	 ended_at)/60 as runtime_mins 
				from "CDIS_CORE"."DT_PROCESS_EVENTS" 
				where ended_at is not null 
				order by 3 desc) 
			order by 1,
	 3 desc) 
		where PERCENT_RANK>0.95) 
	where ROW_NUMBER=1 ) B ON A.MODULE=B.MODULE 
group by A.module order by 3 desc) WITH READ ONLY