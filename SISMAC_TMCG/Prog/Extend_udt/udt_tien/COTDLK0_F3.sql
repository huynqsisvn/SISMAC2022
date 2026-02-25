IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDLK0_F3' AND type = 'P')
 DROP PROCEDURE [COTDLK0_F3]

GO

-- =============================================
--exec COVVLK0_F3 @stt='',@nam=2012,@ma_dvcs='CTY',@tk='6211',@ma_vv='DA_MAN01',@ten_vv=N'Du an Man 01',@ma_nt='VND',@lk_no=0,@lk_no_nt=0,@lk_co=0,@lk_co_nt=0,@lk_no1=100000,@lk_no_nt1=0,@lk_co1=0,@lk_co_nt1=0,@user_id=18,@moi_sua='M'
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[COTDLK0_F3]
	@stt VARCHAR(300),
	@Nam udt_nam,
	@ma_dvcs udt_ma_dvcs,
	@tk udt_tk,
	@ma_td udt_ma_td,
	@ten_td udt_ten_dien_giai,
	@ma_nt udt_ma_nt,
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
	@cTd char(1),
	@moi_sua CHAR(1)
AS
BEGIN
	IF @cTd LIKE ''
	BEGIN
		IF(@moi_sua = 'M')
			BEGIN
				INSERT INTO lktd
				(nam,ma_dvcs,tk,ma_td,ten_td,ma_nt,
				lk_no,lk_no_nt,lk_co,lk_co_nt,lk_no1,lk_no_nt1,lk_co1,lk_co_nt1,
				date,time,[user_id],date0,time0,user_id0,user_name0,[user_name])
				VALUES
				(@nam,@ma_dvcs,@tk,@ma_td,@ten_td,@ma_nt,
				@lk_no,@lk_no_nt,@lk_co,@lk_co_nt,@lk_no1,@lk_no_nt1,@lk_co,@lk_co_nt1,
				GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,@user_name,@user_name)
			END
		ELSE
			BEGIN
				UPDATE lktd
				SET
					nam = @nam,
					ma_dvcs = @ma_dvcs,
					tk = @tk,
					ma_td = @ma_td,
					ten_td = @ten_td,
					ma_nt = @ma_nt,
					lk_no = @lk_no,
					lk_no_nt = @lk_no_nt,
					lk_co = @lk_co,
					lk_co_nt = @lk_co_nt,
					lk_no1 = @lk_no1,
					lk_no_nt1 = @lk_no_nt1,
					lk_co1 = @lk_co1,
					lk_co_nt1 = @lk_co_nt1,
					[user_name] = @user_name,
					date = GETDATE(),
					time = CONVERT(VARCHAR(8),GETDATE(),108),
					user_id = @user_id
				WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(ma_td)) = @stt;
			END
	END
	ELSE IF @cTd LIKE '2'
	BEGIN
		IF(@moi_sua = 'M')
			BEGIN
				INSERT INTO lktd2
				(nam,ma_dvcs,tk,ma_td,ten_td,ma_nt,
				lk_no,lk_no_nt,lk_co,lk_co_nt,lk_no1,lk_no_nt1,lk_co1,lk_co_nt1,
				date,time,user_id,date0,time0,user_id0,user_name0,[user_name])
				VALUES
				(@nam,@ma_dvcs,@tk,@ma_td,@ten_td,@ma_nt,
				@lk_no,@lk_no_nt,@lk_co,@lk_co_nt,@lk_no1,@lk_no_nt1,@lk_co,@lk_co_nt1,
				GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,@user_name,@user_name)
			END
		ELSE
			BEGIN
				UPDATE lktd2
				SET
					nam = @nam,
					ma_dvcs = @ma_dvcs,
					tk = @tk,
					ma_td = @ma_td,
					ten_td = @ten_td,
					ma_nt = @ma_nt,
					lk_no = @lk_no,
					lk_no_nt = @lk_no_nt,
					lk_co = @lk_co,
					lk_co_nt = @lk_co_nt,
					lk_no1 = @lk_no1,
					lk_no_nt1 = @lk_no_nt1,
					lk_co1 = @lk_co1,
					lk_co_nt1 = @lk_co_nt1,
					[user_name] = @user_name,
					date = GETDATE(),
					time = CONVERT(VARCHAR(8),GETDATE(),108),
					user_id = @user_id
				WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(ma_td)) = @stt;
			END
	END
	ELSE IF @cTd LIKE '3'
	BEGIN
		IF(@moi_sua = 'M')
			BEGIN
				INSERT INTO lktd3
				(nam,ma_dvcs,tk,ma_td,ten_td,ma_nt,
				lk_no,lk_no_nt,lk_co,lk_co_nt,lk_no1,lk_no_nt1,lk_co1,lk_co_nt1,
				date,time,user_id,date0,time0,user_id0,user_name0,[user_name])
				VALUES
				(@nam,@ma_dvcs,@tk,@ma_td,@ten_td,@ma_nt,
				@lk_no,@lk_no_nt,@lk_co,@lk_co_nt,@lk_no1,@lk_no_nt1,@lk_co,@lk_co_nt1,
				GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,GETDATE(),CONVERT(VARCHAR(8),GETDATE(),108),@user_id,@user_name,@user_name)
			END
		ELSE
			BEGIN
				UPDATE lktd3
				SET
					nam = @nam,
					ma_dvcs = @ma_dvcs,
					tk = @tk,
					ma_td = @ma_td,
					ten_td = @ten_td,
					ma_nt = @ma_nt,
					lk_no = @lk_no,
					lk_no_nt = @lk_no_nt,
					lk_co = @lk_co,
					lk_co_nt = @lk_co_nt,
					lk_no1 = @lk_no1,
					lk_no_nt1 = @lk_no_nt1,
					lk_co1 = @lk_co1,
					lk_co_nt1 = @lk_co_nt1,
					[user_name] = @user_name,
					date = GETDATE(),
					time = CONVERT(VARCHAR(8),GETDATE(),108),
					user_id = @user_id
				WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(ma_td)) = @stt;
			END
	END
END
