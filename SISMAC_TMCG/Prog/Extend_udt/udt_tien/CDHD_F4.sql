IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CDHD_F4' AND type = 'P')
 DROP PROCEDURE [CDHD_F4]

GO
 CREATE PROCEDURE [dbo].[CDHD_F4]
	@ma_dvcs udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_hd udt_para_ma_dm,
	@du_no00 udt_tien,
	@du_no_nt00 udt_tien_nt,
	@du_co00 udt_tien,
	@du_co_nt00 udt_tien_nt,
	@nam udt_nam,
	@date0 udt_ngay_ct,
	@time0 Varchar(50),
	@user_id0 udt_user_id
	
AS
BEGIN
	Insert Into cdhd
	(ma_dvcs, tk, ma_hd, du_no00, du_no_nt00, du_co00, du_co_nt00,
	 nam, date0, time0, date, time, user_id0, user_id)
	Values
	(@ma_dvcs, @tk, @ma_hd, @du_no00, @du_no_nt00, @du_co00, @du_co_nt00,
	 @nam, @date0, @time0, @date0, @time0, @user_id0, @user_id0)
END

