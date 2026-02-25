IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'APCTPN6-UpdateDaTt' AND type = 'P')
 DROP PROCEDURE [APCTPN6-UpdateDaTt]

GO
 CREATE PROCEDURE [dbo].[APCTPN6-UpdateDaTt]
	@stt_rec as udt_para_ma_dm,--stt_rec cua phieu nhap,loai tien thanh toan cua phieu nay ra
	@stt_rec_hd as udt_para_ma_dm -- stt_rec cua hoa don can duoc thanh toan
AS
BEGIN 
	Declare @_t_tt_qd as udt_tien
	Select @_t_tt_qd = t_tt_qd From cttt30 Where stt_rec = @stt_rec_hd
	
	Update cttt30 Set @_t_tt_qd = @_t_tt_qd - tt_qd
	Where stt_rec_tt = @stt_rec_hd and stt_rec = @stt_rec
	
	Select @_t_tt_qd
END
