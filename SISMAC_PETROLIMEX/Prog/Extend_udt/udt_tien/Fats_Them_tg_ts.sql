IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fats_Them_tg_ts' AND type = 'P')
 DROP PROCEDURE [Fats_Them_tg_ts]

GO
CREATE PROCEDURE [dbo].[Fats_Them_tg_ts]
	@Tang_giam CHAR(50),
	@so_the_ts udt_para_ma_dm,
	@Ma_tg_ts udt_para_ma_dm,
	@Ngay_tg SmallDateTime,
	@Ngay_ct SmallDateTime,
	@So_ct udt_so_ct,
	@Dien_giai udt_ten_dien_giai,
	@Nguyen_gia udt_tien,
	@Gt_da_kh udt_tien,
	@Gt_cl udt_tien,
	@Gt_kh_ky udt_tien,
	@So_ky int,
	@Ngay_kh SmallDateTime,
	@Ngay_thoi_kh SmallDateTime,
	@Ma_nv udt_para_ma_dm,
	@User_id udt_user_id
AS
BEGIN
	
	DECLARE @User_name NVARCHAR(128), @Date SmallDateTime, @Time NVARCHAR(50)
	SELECT @User_name = user_name FROM userinfo WHERE user_id = @User_id
	SELECT @Date = CONVERT(SmallDateTime, CONVERT(VARCHAR(10), Getdate(), 103), 103)
	SELECT @Time = CONVERT(VARCHAR(10), Getdate(), 108)
	
	DECLARE @TbTmp TABLE(id INT)
	
	SET @Nguyen_gia = ISNULL(@Nguyen_gia, 0)
	SET @Gt_da_kh  = ISNULL(@Gt_da_kh, 0)
	SET @Gt_cl  = ISNULL(@Gt_cl, 0)
	SET @Gt_kh_ky  = ISNULL(@Gt_kh_ky, 0)
	
	--SELECT * FROM ctdmts
	--SELECT * FROM v_ctdmts
	IF @Tang_giam = 'TANG'
		INSERT INTO ctdmts(ts0, so_the_ts, ma_tg_ts, ngay_tg, ngay_ct, so_ct, dien_giai, 
				nguyen_gia, gt_da_kh, gt_cl, gt_kh_ky, so_ky,ngay_kh, ngay_thoi_kh, ma_nv,
				tang_giam,
				date_tang, time_tang, user_id_tang, date_tang0, time_tang0, user_id_tang0)
			OUTPUT INSERTED.id INTO @TbTmp
			SELECT 0, @so_the_ts, @ma_tg_ts, @ngay_tg, @ngay_ct, @so_ct, @dien_giai, 
				@nguyen_gia, @gt_da_kh, @gt_cl, @gt_kh_ky, @so_ky,@ngay_kh, @ngay_thoi_kh, @ma_nv,
				1,
				@Date, @Time, @User_id, @Date, @Time, @User_id
	ELSE --Giam
		INSERT INTO ctdmts(ts0, so_the_ts, ma_tg_ts, ngay_tg, ngay_ct, so_ct, dien_giai, 
				nguyen_gia, gt_da_kh, gt_cl, gt_kh_ky, so_ky,ngay_kh, ngay_thoi_kh, ma_nv,
				tang_giam,
				date_giam, time_giam, user_id_giam, date_giam0, time_giam0, user_id_giam0)
			OUTPUT INSERTED.id INTO @TbTmp
			SELECT 0, @so_the_ts, @ma_tg_ts, @ngay_tg, @ngay_ct, @so_ct, @dien_giai, 
				@nguyen_gia, @gt_da_kh, @gt_cl, @gt_kh_ky, @so_ky,@ngay_kh, @ngay_thoi_kh, @ma_nv,
				2,
				@Date, @Time, @User_id, @Date, @Time, @User_id
			
	SELECT a.* FROM v_ctdmts a JOIN @TbTmp b ON a.id = b.id
END
