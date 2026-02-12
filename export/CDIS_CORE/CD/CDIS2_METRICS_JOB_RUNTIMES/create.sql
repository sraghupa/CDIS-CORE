CREATE VIEW "CDIS_CORE"."CDIS2_METRICS_JOB_RUNTIMES" ( "MODULE", "NO_OF_RUNS", "AVG_RUNTIME", "UPDATED_AT" ) AS (select distinct module, count(distinct job_id) as no_of_runs,avg(runtime_mins) as avg_runtime,current_timestamp as updated_at from (
select *,seconds_between(started_at,ended_at)/60 as runtime_mins from dt_process_events where ended_at is not null
order by 3 desc)
group by module order by 3 desc) WITH READ ONLY