Create Procedure tt_etvhx_test (
 in p_vbeln int,
 out et_items CDIS_CORE.tt_etvhx_udm
)
Language SQLScript
reads sql data
as
Begin
 et_items = select * from CDIS_CORE.UDM_ACC_CON where id = :p_vbeln;
End;