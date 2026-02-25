IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CDHDM_F3' AND type = 'P')
 DROP PROCEDURE [CDHDM_F3]

GO
 CREATE PROCEDURE [dbo].[CDHDM_F3]
	@stt udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_hdm udt_para_ma_dm,
	@du_no00 udt_tien,
	@du_no_nt00 udt_tien_nt,
	@du_co00 udt_tien,
	@du_co_nt00 udt_tien_nt,
	@date udt_ngay_ct,
	@time Varchar(50),
	@user_id udt_user_id,
	@user_name udt_user_name
	
AS
BEGIN
	UPDATE cdhdm
	SET
		tk = @tk,
		ma_hdm = @ma_hdm,
		du_no00 = @du_no00,
		du_no_nt00 = @du_no_nt00,
		du_co00 = @du_co00,
		du_co_nt00 = @du_co_nt00,
		date = @date,
		time = @time,
		user_id = @user_id,
		user_name = @user_name
	WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(ma_hdm)) = @stt
END

