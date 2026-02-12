CREATE VIEW "CDIS_CORE"."SCC_CDIS_UNGROUP_KEEP_LARGEST" ( "PERMA_MATCH_ID", "COMPONENT", "KEEP_LARGEST" ) AS (SELECT "P"."PERMA_MATCH_ID" , "P"."COMPONENT" , case when r.component is null then 'N'
ELSE 'Y' 
END AS KEEP_LARGEST from "CDIS_CORE"."GRAPH_SCC_CDIS_UNGROUP"p
LEFT  join (
select * from(select * ,row_number()
 over (partition by gr_id order by c desc)as rn 
 from (select GR_ID,COMPONENT,count(*) as c from
  "CDIS_CORE"."GRAPH_SCC_CDIS_UNGROUP"a 
 inner join "CDIS_CORE"."TT_UDM_KEY_MAP_PERMA_GMAT" b on
 a.perma_match_id=b.perma_match_id and gr_id is not null
  group by gr_id,COMPONENT)) where rn=1 )R
 on 
p.component=r.component) WITH READ ONLY