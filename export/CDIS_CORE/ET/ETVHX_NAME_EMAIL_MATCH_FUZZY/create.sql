Create procedure ETVHX_NAME_EMAIL_MATCH_FUZZY ()
LANGUAGE SQLSCRIPT
AS
BEGIN
	
	declare v_first_name varchar(200) = 'Viviane';
	declare v_last_name varchar(200) = 'Moreira';
	

select a.id as acc_con_id,b.id as adr_id, score()
			    from "CDIS_CORE".delta_udm_acc_con a
			inner join "CDIS_CORE".delta_udm_contact_details b on a.id = b.acc_con_id
			where a.entity_type = 'CONTACT'
			and b.email = 'viviane.moreira@bayer.com'
			and b.mqi in (6,7) and b.is_deleted='N' and a.is_deleted='N'
			and contains(a.first_name_UDC,v_first_name,FUZZY(0.8))
			and contains(a.last_name_UDC,v_last_name,FUZZY(0.8));

END;