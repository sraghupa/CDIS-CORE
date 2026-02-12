CREATE PROCEDURE CONTENT_SPECIFIC_MASTER(IN p_CSM_LTP timestamp, IN p_CSMSliceFrom integer, IN p_CSMSliceTo integer)
LANGUAGE SQLSCRIPT
AS
BEGIN 

declare delta timestamp= current_timestamp;

create local temporary column table #TT_CSM(
	 "GR_ID" DECIMAL(34,
	0) CS_FIXED,
	 "CSM_ATTR_ID" INTEGER CS_INT,
	 "VALUE" DECIMAL(34,
	0) CS_FIXED,
	 "IS_SUITABLE" NVARCHAR(1),
	 "MANUAL" NVARCHAR(1),
	 "REVIEW" NVARCHAR(1),
	 "IN_REVIEW_SINCE" LONGDATE CS_LONGDATE,
	 "CSM_VALUE_OLD" decimal(34,0),
	 "CSM_IS_SUITABLE_OLD" NVARCHAR(1));


execute immediate
'insert into #TT_CSM 
     SELECT
     "GR_ID",
	 "CSM_ATTR_ID",
	 "CSM_VALUE",
	 "CSM_IS_SUITABLE",
	 "MANUAL",
	 "CSM_REVIEW",
	 "CSM_IN_REVIEW_SINCE",
	 "CSM_VALUE_OLD",
	 "CSM_IS_SUITABLE_OLD" 
FROM "_SYS_BIC"."bayer.cdis/CDIS_CONTENT_SPECIFIC_MASTER_PREPARE_IMPORT"(''PLACEHOLDER'' = (''$$p_CSM_LTD$$'','''
	 ||p_CSM_LTP||'''),''PLACEHOLDER''=(''$$p_CSMSliceFrom$$'',
	 '''||p_CSMSliceFrom||'''),
	 ''PLACEHOLDER''=(''$$p_CSMSliceTo$$'',
	 '''||p_CSMSliceTo||'''
	 ));';
	 
	 
	insert into cdis_core.delta_udm_content_specific_master ("GR_ID",
    "CSM_ATTR_ID",
	"VALUE",
	"IS_SUITABLE",
	"MANUAL",
	"REVIEW",
	"IN_REVIEW_SINCE")
	select TT."GR_ID",
	TT."CSM_ATTR_ID",
	TT."VALUE",
	TT."IS_SUITABLE",
	'N',
	ifnull(TT."REVIEW",'N'),
	TT."IN_REVIEW_SINCE"
	from #TT_CSM TT
	left outer join cdis_core.delta_udm_content_specific_master udm
	on TT.GR_ID=udm.GR_ID
	and TT.CSM_ATTR_ID=udm.CSM_ATTR_ID
	where udm.id is null
	and ifnull(TT.MANUAL,'N')<>'Y';
	 
	 
	insert into cdis_core.delta_udm_content_specific_master ("GR_ID",
    "CSM_ATTR_ID",
	"VALUE",
	"IS_SUITABLE",
	"MANUAL",
	"REVIEW",
	"IN_REVIEW_SINCE")
	select distinct TT."GR_ID",
	ATTR."CSM_ATTR_ID",
	0,
	'Y',
	'N',
	'N',
	null
	from #TT_CSM TT
	inner join (select distinct csm_attr_id from cdis_core.delta_udm_content_specific_master udm_master) ATTR
	on 1=1
	left outer join cdis_core.delta_udm_content_specific_master udm
	on TT.GR_ID=udm.GR_ID
	and ATTR.CSM_ATTR_ID=udm.CSM_ATTR_ID
	where udm.id is null
	and ifnull(TT.MANUAL,'N')<>'Y'
	and ATTR.CSM_ATTR_ID not in(select distinct ID from cdis_core.u_content_specific_attr_config where set_manual_only<>'N')
	; 
	 
	 
	
	update udm_master set 
    udm_master.VALUE=TT.VALUE,
    udm_master.IS_SUITABLE=ifnull(TT.IS_SUITABLE,udm_master.IS_SUITABLE),
    udm_master.REVIEW=ifnull(TT.REVIEW,'N'),
    udm_master.IN_REVIEW_SINCE=TT.IN_REVIEW_SINCE,
    udm_master.MANUAL='N'
    from cdis_core.delta_udm_content_specific_master udm_master
	inner join #TT_CSM TT
	on TT.GR_ID=udm_master.GR_ID
	and TT.CSM_ATTR_ID=udm_master.CSM_ATTR_ID
	left outer join cdis_core.delta_udm_content_specific_master udm
	on TT.GR_ID=udm.GR_ID
	and TT.CSM_ATTR_ID=udm.CSM_ATTR_ID
	and ifnull(TT.value,'0')=ifnull(udm.value,'0')
	and ifnull(TT.IS_SUITABLE,udm.IS_SUITABLE)=udm.IS_SUITABLE
	and ifnull(TT.REVIEW,'N')=udm.REVIEW
	and ifnull(TT.IN_REVIEW_SINCE,'')=ifnull(udm.IN_REVIEW_SINCE,'')
	and udm.MANUAL='N'
	where udm.id is null
	and udm_master.CSM_ATTR_ID not in(select distinct ID from cdis_core.u_content_specific_attr_config where set_manual_only<>'N') 
	;
	 
	 
	update udm_master set 
    udm_master.VALUE=TT.VALUE,
    udm_master.IS_SUITABLE='Y',
    udm_master.REVIEW='N',
    udm_master.MANUAL='N'
    from cdis_core.delta_udm_content_specific_master udm_master
	inner join #TT_CSM TT_GR
	on TT_GR.GR_ID=udm_master.GR_ID
	left outer join #TT_CSM TT
	on TT.GR_ID=udm_master.GR_ID
	and TT.CSM_ATTR_ID=udm_master.CSM_ATTR_ID
	where TT.GR_ID is null
	and udm_master.CSM_ATTR_ID not in(select distinct ID from cdis_core.u_content_specific_attr_config where set_manual_only<>'N') 
	;
	 
	 
	 
	 
	 truncate table dt_delta_udm_content_specific_master;
	 
	 
insert into cdis_core.dt_delta_udm_content_specific_master ("GR_ID",
     "CSM_ATTR_ID",
	 "VALUE",
	 "IS_SUITABLE",
	 "REVIEW",
	 "IN_REVIEW_SINCE")
select 
	 "GR_ID",
     "CSM_ATTR_ID",
	 "CSM_VALUE_OLD",
	 "CSM_IS_SUITABLE_OLD",
	 "REVIEW",
	 "IN_REVIEW_SINCE" FROM #TT_CSM where ifnull(manual,'N')='Y' and  "CSM_VALUE_OLD" is not null; 



END;