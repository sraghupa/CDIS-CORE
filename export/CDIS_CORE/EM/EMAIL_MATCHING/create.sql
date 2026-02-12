CREATE PROCEDURE EMAIL_MATCHING(IN v_name_concat varchar(255), IN v_first_name varchar(255), IN v_last_name varchar(255), IN v_email varchar(255),OUT exist int) 
LANGUAGE SQLSCRIPT
AS
BEGIN 
		delete from EMAIL_CDC_TEMP;
		insert into EMAIL_CDC_TEMP
		select v_email from dummy;				
						

		select count(*) into exist from(
		select email,score()  from  
		EMAIL_CDC_TEMP 
		where (contains(email,v_name_concat,FUZZY(0.5),WEIGHT(1))));
		
END;