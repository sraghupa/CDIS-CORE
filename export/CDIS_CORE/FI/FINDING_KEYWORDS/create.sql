CREATE PROCEDURE FINDING_KEYWORDS(
 		 IN	parse_length INT,
 		 IN ref_id NVARCHAR(20),
         OUT output_table cdis_core."TT_ETMWF_EMAIL_PARSE_RESULT")
     LANGUAGE SQLSCRIPT
     SQL SECURITY INVOKER
     AS
 /*********BEGIN PROCEDURE SCRIPT ************/
 BEGIN
 
     DECLARE p_parse_length INT:= parse_length;
     DECLARE p_ref_id NVARCHAR(20):= ref_id;
     DECLARE count INT := 0;   
     DECLARE ind   INT := 1 ;
   	 DECLARE  i    INT;
     DECLARE  j    INT;
     DECLARE p_keyword NVARCHAR(200) := '';
     DECLARE p_row_count INT;
     DECLARE p_email NVARCHAR(200) ;
     DECLARE p_email_array NVARCHAR(200) ARRAY;
  
  
  --delete from cdis_core."TT_ETMWF_UNNEST";   
     
SELECT COUNT(*)
INTO p_row_count
FROM  (select top 100000 * from "CDIS_CORE"."DELTA_UDM_CONTACT_DETAILS" where email_udc is not null and ref_id= :p_ref_id );
FOR i IN 0 .. :p_row_count-1 DO
  
    SELECT SUBSTR_REGEXPR('[^@]*' in email_udc)
    INTO p_email
    FROM (select top 100000 * from "CDIS_CORE"."DELTA_UDM_CONTACT_DETAILS" where email_udc is not null and ref_id= :p_ref_id)
    where email_udc is not null
    LIMIT 1 OFFSET :i; -- notice OFFSET indexes at 0, not 1

			FOR j in 1.. length(p_email)-:p_parse_length+1 DO
			 p_email_array[:ind] := substr(:p_email, :j,:p_parse_length) ; 
			 p_keyword := :p_email_array[:ind];
			 insert into "CDIS_CORE"."TT_ETMWF_KEYWORDS" values (:p_keyword) ;
			 ind = :ind+1;	
            END FOR;  
          
END FOR;
     
     output_table = UNNEST(:p_email_array)
         AS ("PARSE_RESULT");     
 END;