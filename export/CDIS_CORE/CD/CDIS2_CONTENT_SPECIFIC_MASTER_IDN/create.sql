CREATE PROCEDURE CDIS2_CONTENT_SPECIFIC_MASTER_IDN(IN p_CSM_LTP timestamp, IN p_CSMSliceFrom integer, IN p_CSMSliceTo integer)
LANGUAGE SQLSCRIPT
AS
BEGIN 

--declare delta timestamp= current_timestamp;

create local temporary column table #CDIS2_TT_CSM(
	 "GR_ID" DECIMAL(34,
	0) CS_FIXED,
	"CSM_CONTENT_ID" DECIMAL(34,
	0) CS_FIXED,
	 "CSM_ATTR_NAME" NVARCHAR(255),
	 "VALUE" DECIMAL(34,
	0) CS_FIXED,
	 "MANUAL" NVARCHAR(1),
	 "REVIEW" NVARCHAR(1),
	 "IN_REVIEW_SINCE" LONGDATE CS_LONGDATE,
	 "CSM_VALUE_OLD" decimal(34,0));


execute immediate
'insert into #CDIS2_TT_CSM 
    SELECT
     "GR_ID",
     "CSM_CONTENT_ID",
	 "CSM_ATTR_NAME",
	 "CSM_VALUE",
	 "MANUAL",
	 "CSM_REVIEW",
	 "CSM_IN_REVIEW_SINCE",
	 "CSM_VALUE_OLD"
	 FROM "_SYS_BIC"."bayer.cdis/CDIS2_CONTENT_SPECIFIC_MASTER_PREPARE_IMPORT_IDN"(''PLACEHOLDER'' = (''$$p_CSM_LTD$$'','''
	 ||p_CSM_LTP||'''),''PLACEHOLDER''=(''$$p_CSMSliceFrom$$'',
	 '''||p_CSMSliceFrom||'''),
	 ''PLACEHOLDER''=(''$$p_CSMSliceTo$$'',
	 '''||p_CSMSliceTo||'''
	 ));';


	 
	insert into cdis_core.tt_cdis2_delta_udm_content_specific_master_idn ("GR_ID",
    "CSM_CONTENT_ID",
    "CSM_ATTR_NAME",
	"VALUE",
	"MANUAL",
	"REVIEW",
	"IN_REVIEW_SINCE")
	select TT."GR_ID",
	TT."CSM_CONTENT_ID",
	TT."CSM_ATTR_NAME",
	TT."VALUE",
	'N',
	ifnull(TT."REVIEW",'N'),
	TT."IN_REVIEW_SINCE"
	from #CDIS2_TT_CSM TT
	left outer join cdis_core.tt_cdis2_delta_udm_content_specific_master_idn udm
	on TT.GR_ID=udm.GR_ID
	and TT.CSM_ATTR_NAME=udm.CSM_ATTR_NAME
	and TT.CSM_CONTENT_ID=udm.CSM_CONTENT_ID
	where udm.id is null
	and ifnull(TT.MANUAL,'N')<>'Y';
	
	update udm_master set 
    udm_master.VALUE=TT.VALUE,
    udm_master.REVIEW=ifnull(TT.REVIEW,'N'),
    udm_master.IN_REVIEW_SINCE=TT.IN_REVIEW_SINCE,
    udm_master.MANUAL='N'
    from cdis_core.tt_cdis2_delta_udm_content_specific_master_idn  udm_master
	inner join #CDIS2_TT_CSM TT
	on TT.GR_ID=udm_master.GR_ID
	and TT.CSM_ATTR_NAME=udm_master.CSM_ATTR_NAME
	and TT.CSM_CONTENT_ID=udm_master.CSM_CONTENT_ID
	left outer join cdis_core.tt_cdis2_delta_udm_content_specific_master_idn udm
	on TT.GR_ID=udm.GR_ID
	and TT.CSM_ATTR_NAME=udm.CSM_ATTR_NAME
	and TT.CSM_CONTENT_ID=udm.CSM_CONTENT_ID
	and ifnull(TT.value,'0')=ifnull(udm.value,'0')
	and ifnull(TT.REVIEW,'N')=udm.REVIEW
	and ifnull(TT.IN_REVIEW_SINCE,'')=ifnull(udm.IN_REVIEW_SINCE,'')
	and udm.MANUAL='N'
	where udm.id is null
	;
	 
	 
	update udm_master set 
    udm_master.VALUE=TT.VALUE,
    udm_master.REVIEW='N',
    udm_master.MANUAL='N'
    from cdis_core.tt_cdis2_delta_udm_content_specific_master_idn  udm_master
	inner join #CDIS2_TT_CSM TT_GR
	on TT_GR.GR_ID=udm_master.GR_ID
	left outer join #CDIS2_TT_CSM TT
	on TT.GR_ID=udm_master.GR_ID
	and TT.CSM_ATTR_NAME=udm_master.CSM_ATTR_NAME
	and TT.CSM_CONTENT_ID=udm_master.CSM_CONTENT_ID
	where TT.GR_ID is null
	;
	 
	 
	 truncate table dt_cdis2_delta_udm_content_specific_master_idn;
	 
	 
	 
	insert into cdis_core.dt_cdis2_delta_udm_content_specific_master_idn ("GR_ID",
	 "CSM_CONTENT_ID",
     "CSM_ATTR_NAME",
	 "VALUE",
	 "REVIEW",
	 "IN_REVIEW_SINCE")
select 
	 "GR_ID",
	 "CSM_CONTENT_ID",
     "CSM_ATTR_NAME",
	 "CSM_VALUE_OLD",
	 "REVIEW",
	 "IN_REVIEW_SINCE" FROM #CDIS2_TT_CSM where ifnull(manual,'N')='Y' and  "CSM_VALUE_OLD" is not null; 


END;