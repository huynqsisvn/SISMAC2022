IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CDHD_F3' AND type = 'P')
 DROP PROCEDURE [CDHD_F3]

GO
 CREATE PROCEDURE [dbo].[CDHD_F3]
	@stt udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_hd udt_para_ma_dm,
	@du_no00 udt_tien,
	@du_no_nt00 udt_tien_nt,
	@du_co00 udt_tien,
	@du_co_nt00 udt_tien_nt,
	@date udt_ngay_ct,
	@time Varchar(50),
	@user_id udt_user_id
	
AS
BEGIN
	Update CDHD
	Set
		tk = @tk,
		ma_hd = @ma_hd,
		du_no00 = @du_no00,
		du_no_nt00 = @du_no_nt00,
		du_co00 = @du_co00,
		du_co_nt00 = @du_co_nt00,
		date = @date,
		time = @time,
		user_id = @user_id
	Where (RTrim(str(nam,4)) + RTrim(ma_dvcs) + RTrim(tk) + RTrim(ma_hd)) = @stt
END

