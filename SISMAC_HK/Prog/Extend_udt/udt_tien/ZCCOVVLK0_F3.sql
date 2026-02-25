IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOVVLK0_F3' AND type = 'P')
 DROP PROCEDURE [ZCCOVVLK0_F3]

GO
-- =============================================
-- Author:		<LINHPT>
-- Create date: <12/01/2011>
-- Description:	<..,,>
-- =============================================
--exec COVVLK0_F3 @stt='',@nam=2012,@ma_dvcs='CTY',@tk='6211',@ma_vv='DA_MAN01',@ten_vv=N'Du an Man 01',@ma_nt='VND',@lk_no=0,@lk_no_nt=0,@lk_co=0,@lk_co_nt=0,@lk_no1=100000,@lk_no_nt1=0,@lk_co1=0,@lk_co_nt1=0,@user_id=18,@moi_sua='M'

CREATE PROCEDURE [dbo].[ZCCOVVLK0_F3]
	@stt varchar(300),
	@Nam udt_nam,
	@Ma_dvcs udt_ma_dvcs ,
	@Tk udt_tk,
	@Tk_du udt_tk,
	@no_co int,	
	@ma_vv udt_ma_vv,

	@Lk udt_tien,
	@Lk1 udt_tien,

	@user_id udt_user_id,
	@user_name udt_user_name,
	@moi_sua CHAR(1)
AS
BEGIN
	IF(@moi_sua = 'M')
		BEGIN
			INSERT INTO lkvv
			(nam,ma_dvcs,tk,tk_du,ma_vv,
			lk_no,lk_no_nt,lk_co,lk_co_nt,lk_no1,lk_no_nt1,lk_co1,lk_co_nt1,
			date,time,user_id,date0,time0,user_id0,user_name,user_name0)
			VALUES
			(@nam,@ma_dvcs,@tk,@Tk_du,@ma_vv,
			CASE WHEN @no_co = 1 THEN @lk ELSE 0 END,0,CASE WHEN @no_co = 2 THEN @lk ELSE 0 END,0,CASE WHEN @no_co = 1 THEN @lk1 ELSE 0 END,0,CASE WHEN @no_co = 2 THEN @lk1 ELSE 0 END,0,
			GETDATE(),CONVERT(varchar(8),GETDATE(),108),@user_id,GETDATE(),CONVERT(varchar(8),GETDATE(),108),@user_id,@user_name,@user_name)
		END
	ELSE
		BEGIN
			UPDATE lkvv
			SET
				nam = @nam,
				ma_dvcs = @ma_dvcs,
				tk = @tk,
				tk_du = @Tk_du,
				ma_vv = @ma_vv,
				lk_no = CASE WHEN @no_co = 1 THEN @lk ELSE 0 END,
				lk_co = CASE WHEN @no_co = 2 THEN @lk ELSE 0 END,
				lk_no1 = CASE WHEN @no_co = 1 THEN @lk1 ELSE 0 END,
				lk_co1 = CASE WHEN @no_co = 2 THEN @lk1 ELSE 0 END,
				date = GETDATE(),
				time = CONVERT(varchar(8),GETDATE(),108),
				user_id = @user_id,
				user_name = @user_name
			WHERE (RTRIM(STR(nam,4)) + RTRIM(ma_dvcs) + RTRIM(tk) + RTRIM(tk_du) + RTRIM(ma_vv)) = @stt;
		END
END

