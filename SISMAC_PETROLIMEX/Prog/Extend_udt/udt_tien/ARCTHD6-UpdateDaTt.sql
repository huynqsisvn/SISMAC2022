IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARCTHD6-UpdateDaTt' AND type = 'P')
 DROP PROCEDURE [ARCTHD6-UpdateDaTt]

GO
 CREATE PROCEDURE [dbo].[ARCTHD6-UpdateDaTt]
	@stt_rec as udt_para_ma_dm,--stt_rec cua phieu nhap,loai tien thanh toan cua phieu nay ra
	@stt_rec_hd as udt_para_ma_dm -- stt_rec cua hoa don can duoc thanh toan
AS
BEGIN 
	Declare @_t_tt_qd as udt_tien
	Select @_t_tt_qd = t_tt_qd From cttt20 Where stt_rec = @stt_rec_hd
	
	Update cttt20 Set @_t_tt_qd = @_t_tt_qd - tt_qd
	Where stt_rec_tt = @stt_rec_hd and stt_rec = @stt_rec
	
	Select @_t_tt_qd
END


