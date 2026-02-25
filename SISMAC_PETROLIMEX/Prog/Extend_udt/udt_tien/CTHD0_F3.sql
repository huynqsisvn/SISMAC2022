IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CTHD0_F3' AND type = 'P')
 DROP PROCEDURE [CTHD0_F3]

GO


 CREATE PROCEDURE [dbo].[CTHD0_F3]
	@mua_ban CHAR(1),
	@ma_dvcs udt_para_ma_dm,
	@stt_rec udt_para_ma_dm,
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
	@han_tt numeric(16, 2),
	@tat_toan Numeric(1,0),
	@date udt_ngay_ct,
	@time Varchar(50),
	@user_id udt_user_id
AS
BEGIN
	print '1'
	EXEC dbo.DeleteSdkh13 @stt_rec  
	SET @date = CONVERT(SMALLDATETIME,CONVERT(CHAR(10),@date,103),103);
	SET @ngay_ct = CONVERT(SMALLDATETIME,CONVERT(CHAR(10),@ngay_ct,103),103);
	IF(@mua_ban = 'M')
	BEGIN
		Update CTTT30 
		Set
			ma_dvcs = @ma_dvcs,
			ngay_ct = @ngay_ct,
			so_ct = @so_ct,
			ngay_ct0 = @ngay_ct,
			so_ct0 = @so_ct,
			ma_kh = @ma_kh,
			tk = @ma_tkcn,
			dien_giai = @dien_giai,
			ma_nt = @ma_nt,
			tien_hd0 = @tien_hd0,
			tien_dt0 = @tien_dt0,
			tien_hd = @tien_hd,
			ty_gia = @ty_gia,
			ty_giaf = @ty_gia,
			han_tt = @han_tt,
			ma_thck = @ma_thck,
			tat_toan = @tat_toan,
			date = @date,
			time = @time,
			user_id = @user_id
		Where stt_rec = @stt_rec
	END
	ELSE
	BEGIN
		Update CTTT20 
		Set
			ma_dvcs = @ma_dvcs,
			ngay_ct = @ngay_ct,
			so_ct = @so_ct,
			ma_kh = @ma_kh,
			tk = @ma_tkcn,
			dien_giai = @dien_giai,
			ma_nt = @ma_nt,
			tien_hd0 = @tien_hd0,
			tien_dt0 = @tien_dt0,
			tien_hd = @tien_hd,
			ty_gia = @ty_gia,
			ty_giaf = @ty_gia,
			ma_thck = @ma_thck,
			han_tt = @han_tt,
			tat_toan = @tat_toan,
			date = @date,
			time = @time,
			user_id = @user_id
		Where stt_rec = @stt_rec
	END
	
	EXEC dbo.UpdateSdkh13 @stt_rec  

	exec [SetNullToDefaultValue] 'cttt20', 'id'
END

