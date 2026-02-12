CREATE PROCEDURE CDIS_CORE.GET_FASTPATH_GR_TAB(IN P_JOB_ID NVARCHAR(255), IN P_ENTITY_TYPE NVARCHAR(30), IN P_CALCULATED_BY_SUB NVARCHAR(255))
LANGUAGE SQLSCRIPT
AS
BEGIN 

  -- Call Graph Procedure
  call GET_FASTPATH_GR(:TAB);
  
  -- Save results in the table TT_FASTPATH
  delete from TT_FASTPATH;
  insert into TT_FASTPATH select * from :TAB;
  
  -- Update TT_FASTPATH: All PERMA_MATCH_IDs that belong to a substitutes get the GR_ID_NEW of this substitute
  update fp
  set gr_id_new=help.gr_id_new
  from tt_fastpath fp
  inner join (
    select f2.perma_match_id, f1.gr_id_new
    from tt_fastpath f1
    inner join
      (select f.perma_match_id, f.gr_id, f.gr_id_new, sub.substitute 
      from tt_fastpath f
      left outer join (select * from delta_match_substitutes where job_id=P_JOB_ID and calculated_by=P_CALCULATED_BY_SUB and ENTITY_TYPE=P_ENTITY_TYPE) sub
      on f.perma_match_id=to_varchar(sub.perma_match_id)
    ) f2 on f1.perma_match_id='S'||f2.substitute
  ) help on fp.perma_match_id=help.perma_match_id 
  where fp.gr_id_new='' and help.gr_id_new<>'';
  
  commit;
END;