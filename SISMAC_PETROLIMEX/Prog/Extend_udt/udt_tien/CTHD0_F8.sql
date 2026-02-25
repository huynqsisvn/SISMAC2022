IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CTHD0_F8' AND type = 'P')
 DROP PROCEDURE [CTHD0_F8]

GO
 CREATE PROCEDURE [dbo].[CTHD0_F8]   
	@stt_rec udt_para_ma_dm,
	@t_tt_nt0 udt_tien_nt,
	@ma_kh udt_para_ma_dm,
	@ma_nt udt_para_ma_dm,
	@mua_ban CHAR(1)
AS
BEGIN
	IF(@mua_ban = 'M')
	BEGIN
		Delete From cttt30
		Where stt_rec = @stt_rec
	END
	else
	begin
		Delete From cttt20
		Where stt_rec = @stt_rec
	end
	-- Cap nhat so du khach hang
	If (@ma_nt = 'USD')
		Begin			
			Update dmkh
			Set du_nt13 = du_nt13 - @t_tt_nt0
			Where ma_kh = @ma_kh
		End
	Else
	    Begin
			Update dmkh
			Set du13 = du13 - @t_tt_nt0
			Where ma_kh = @ma_kh
		End
END

