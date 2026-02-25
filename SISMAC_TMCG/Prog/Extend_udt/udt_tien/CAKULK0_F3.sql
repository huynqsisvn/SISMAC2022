IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CAKULK0_F3' AND type = 'P')
 DROP PROCEDURE [CAKULK0_F3]

GO
 CREATE PROCEDURE [dbo].[CAKULK0_F3]
	@stt VARCHAR(300),
	@nam udt_nam,
	@ma_dvcs udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_ku udt_para_ma_dm,
	@ten_ku udt_ten_dien_giai,
	@ma_hd udt_para_ma_dm,
	@ma_vv udt_para_ma_dm,
	@ma_nt udt_para_ma_dm,
	@lk_no udt_tien,
	@lk_no_nt udt_tien_nt,
	@lk_co udt_tien,
	@lk_co_nt udt_tien_nt,
	@lk_no1 udt_tien,
	@lk_no_nt1 udt_tien_nt,
	@lk_co1 udt_tien,
	@lk_co_nt1 udt_tien_nt,
	@user_id udt_user_id,
	@user_name udt_user_name,
	@moi_sua CHAR(1)
AS
BEGIN
	IF(@moi_sua = 'M')
		BEGIN
			INSERT INTO lkku
			(nam,ma_dvcs,tk,ma_ku,ten_ku,ma_hd,ma_vv,ma_nt,
			lk_no,lk_no_nt,lk_co,lk_co_nt,lk_no1,lk_no_nt1,lk_co1,lk_co_nt1,
			date,time,user_id,user_name,date0,time0,user_id0,user_name0)
			VALUES
			(@nam,@ma_dvcs,@tk,@ma_ku,@ten_ku,@ma_hd,@ma_vv,@ma_nt,
			@lk_no,@lk_no_nt,@lk_co,@lk_co_nt,@lk_no1,@lk_no_nt1,@lk_co,@lk_co_nt1,
			GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,@user_name,GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,@user_name)
		END
	ELSE
		BEGIN
			UPDATE lkku
			SET
				nam = @nam,
				ma_dvcs = @ma_dvcs,
				tk = @tk,
				ma_ku = @ma_ku,
				ten_ku = @ten_ku,
				ma_hd = @ma_hd,
				ma_vv = @ma_vv,
				ma_nt = @ma_nt,
				lk_no = @lk_no,
				lk_no_nt = @lk_no_nt,
				lk_co = @lk_co,
				lk_co_nt = @lk_co_nt,
				lk_no1 = @lk_no1,
				lk_no_nt1 = @lk_no_nt1,
				lk_co1 = @lk_co1,
				lk_co_nt1 = @lk_co_nt1,
				date = GETDATE(),
				time = CONVERT(VARCHAR(8),GETDATE(),108),
				user_id = @user_id,
				user_name = @user_name
			WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(ma_ku)) = @stt;
		END
END

