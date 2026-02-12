CREATE PROCEDURE CDIS2_MERGE_GROUPS_BULK 
LANGUAGE SQLSCRIPT
SQL Security invoker
AS
BEGIN 

DECLARE v_count INT = 1;
declare v_limit int=0;
declare v_index int;

DECLARE gr_id_persist decimal;
DECLARE gr_id_drop decimal;


select count(*) into v_limit from tt_etvhx_0522_veeva_rematch;

insert into tt_etvhx_0522_log values (v_limit);

    FOR v_index IN 1 .. v_limit DO
    
    select gr_id into gr_id_persist from tt_etvhx_0522_veeva_rematch
    where rn=v_index;
    
    select gr_id_b into gr_id_drop from tt_etvhx_0522_veeva_rematch
    where rn=v_index;
    
    insert into tt_etvhx_0522_log values (v_index);
    insert into tt_etvhx_0522_log values (gr_id_persist||','||gr_id_drop );
    call CDIS2_MERGE_GROUPS(gr_id_persist,gr_id_drop);
    
     v_index = v_index + 1;     
    END FOR;
    
    
END