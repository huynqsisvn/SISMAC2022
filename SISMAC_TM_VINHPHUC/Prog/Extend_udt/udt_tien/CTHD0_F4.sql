IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CTHD0_F4' AND type = 'P')
 DROP PROCEDURE [CTHD0_F4]

GO


 CREATE PROCEDURE [dbo].[CTHD0_F4]
	@mua_ban CHAR(1),
	@ma_ct udt_para_ma_dm,
	@ma_tt NUMERIC(1,0),
	@ma_dvcs udt_para_ma_dm,
	@ngay_ct udt_ngay_ct,
	@so_ct udt_para_ma_dm,
	@ma_kh udt_para_ma_dm,
	@ma_tkcn udt_para_ma_dm,
	@dien_giai udt_ten_dien_giai,
	@ma_nt udt_para_ma_dm,
	@tien_hd0 udt_tien_nt,
	@tien_dt0 udt_tien_nt,
	@tien_hd udt_tien_nt,
	@ty_gia udt_ty_gia,
	@ma_thck udt_ma_thck,
	@han_tt NUMERIC(3,0),
	@tat_toan NUMERIC(1,0),
	@date0 udt_ngay_ct,
	@time0 VARCHAR(50),
	@user_id0 udt_user_id,
	@user_id udt_user_id,
	@ma_gd udt_para_ma_dm
	
AS
-- exec cthd0_f4 'M', 'PN0', 0, 'cty', '20120101', '123', '118', '331111NCC300', 'y5y', 'VND', 0,0,0,0,0,0,0,0,0,0,0, '20120101', '02:02:02','4','4', 0
BEGIN
	DECLARE @stt_rec udt_para_ma_dm
	
	IF(@mua_ban = 'M')
	BEGIN
		SET @stt_rec = dbo.GetStt_rec_tt(@ma_ct,30)
		INSERT INTO CTTT30 
			(ma_thck,ma_dvcs,ma_tt, stt_rec, ngay_ct, so_ct, ngay_ct0, so_ct0, ma_ct, ma_kh, tk, dien_giai, ma_nt, 
			tien_hd0, tien_dt0, tien_hd, ty_gia, ty_giaf, han_tt, tat_toan, date0, time0, [date], [time], user_id0, [user_id], ma_gd)
		VALUES
			(@ma_thck,@ma_dvcs,@ma_tt, @stt_rec, @ngay_ct, @so_ct, @ngay_ct, @so_ct, @ma_ct, @ma_kh, @ma_tkcn, @dien_giai, @ma_nt,
			@tien_hd0, @tien_dt0, @tien_hd, @ty_gia, @ty_gia, @han_tt, @tat_toan, @date0, @time0, @date0, @time0, @user_id0, @user_id ,@ma_gd)
			
	END
	
	ELSE
	BEGIN
		SET @stt_rec = dbo.GetStt_rec_tt(@ma_ct,20)

		INSERT INTO CTTT20 
		(ma_thck,ma_dvcs,ma_tt, ngay_ct, stt_rec, so_ct, ma_ct, ma_kh, tk, dien_giai, ma_nt,
		tien_hd0, tien_dt0, tien_hd, ty_gia, ty_giaf, han_tt, tat_toan, date0, time0, date, time, user_id0, user_id, ma_gd)
		VALUES
		(@ma_thck,@ma_dvcs,@ma_tt, @ngay_ct, @stt_rec, @so_ct, @ma_ct, @ma_kh, @ma_tkcn, @dien_giai, @ma_nt,
		@tien_hd0, @tien_dt0, @tien_hd, @ty_gia, @ty_gia, @han_tt, @tat_toan, @date0, @time0, @date0, @time0, @user_id0, @user_id ,@ma_gd)
	END
	
	EXEC dbo.UpdateSdkh13 @stt_rec  
	-- Return stt_rec
	Select @stt_rec AS stt_rec
END


