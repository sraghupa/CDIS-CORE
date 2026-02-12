CREATE VIEW "CDIS_CORE"."CDIS2_METRICS_JOB_NOT_TRIGGERED" ( "MODULE", "NO_OF_RUNS", "AVG_RUNTIME", "MEDIAN_RUNTIME", "PERC_95", "LATEST_SUCCESSFUL_RUN", "ERROR_SINCE_X_RUNS" ) AS (select
	 distinct A.module,
	 count(distinct job_id) as no_of_runs,
	 avg(runtime_mins) as avg_runtime,
	 median(runtime_mins) as median_runtime,
	 min(B.PERC_95),
	 max(ENDED_AT),
	 C.FAILED_COUNT 
from ( select
	 *,
	 seconds_between(started_at,
	 ended_at)/60 as runtime_mins 
	from dt_process_events 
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
				from dt_process_events 
				where ended_at is not null 
				order by 3 desc) 
			order by 1,
	 3 desc) 
		where PERCENT_RANK>0.95) 
	where ROW_NUMBER=1 ) B ON A.MODULE=B.MODULE ------------
 
LEFT OUTER JOIN (SELECT
	 lsr.module,
	 COALESCE(fj.failed_count,
	 0) AS failed_count 
	FROM -- Subquery to find the latest successful run for each module
 (SELECT
	 module,
	 MAX(STARTED_AT) AS latest_successful_STARTED_AT 
		FROM "CDIS_CORE"."DT_PROCESS_EVENTS" 
		WHERE ENDED_AT IS NOT NULL 
		GROUP BY module) lsr 
	LEFT JOIN (SELECT
	 t.module,
	 COUNT(*) AS failed_count 
		FROM "CDIS_CORE"."DT_PROCESS_EVENTS" t -- Subquery to find the latest successful run for each module
 JOIN (SELECT
	 module,
	 MAX(STARTED_AT) AS latest_successful_STARTED_AT 
			FROM "CDIS_CORE"."DT_PROCESS_EVENTS" 
			WHERE ENDED_AT IS NOT NULL 
			GROUP BY module) lsr ON t.module = lsr.module 
		AND t.STARTED_AT > lsr.latest_successful_STARTED_AT 
		AND t.ENDED_AT IS NULL 
		LEFT JOIN (SELECT
	 module,
	 JOB_ID,
	 STARTED_AT,
	 ENDED_AT,
	 -- EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - STARTED_AT)) AS current_duration
seconds_between(started_at,
	 CURRENT_UTCTIMESTAMP)/60 AS current_duration 
			FROM "CDIS_CORE"."DT_PROCESS_EVENTS" 
			WHERE -- Subquery to find the latest job STARTED_AT for each module
 (module,
	 STARTED_AT) IN ( SELECT
	 module,
	 MAX(STARTED_AT) 
				FROM "CDIS_CORE"."DT_PROCESS_EVENTS" 
				GROUP BY module )) lj ON t.module = lj.module 
		AND t.STARTED_AT = lj.STARTED_AT 
		LEFT JOIN (SELECT
	 MODULE,
	 RUNTIME_MINS as p95_duration 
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
						from dt_process_events 
						where ended_at is not null 
						order by 3 desc) 
					order by 1,
	 3 desc) 
				where PERCENT_RANK>0.95) 
			where ROW_NUMBER=1) p95 ON t.module = p95.module 
		WHERE -- Exclude the latest job if it's still running within the 95th percentile duration
 (lj.STARTED_AT IS NULL 
			OR t.STARTED_AT <> lj.STARTED_AT 
			OR lj.current_duration > p95.p95_duration) 
		GROUP BY t.module ) fj ON lsr.module = fj.module) C ON B.module = C.module -----------
 
group by A.module,
	 C.FAILED_COUNT order by 3 desc) WITH READ ONLY