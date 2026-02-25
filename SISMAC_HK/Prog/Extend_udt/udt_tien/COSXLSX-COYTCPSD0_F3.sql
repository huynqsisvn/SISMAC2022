IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COYTCPSD0_F3' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COYTCPSD0_F3]

GO

-- =============================================
-- Author:		<LINHPT>
-- Create date: <18/11/2011>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[COSXLSX-COYTCPSD0_F3]
	@ma_dvcs udt_ma_dvcs,
	@Nam udt_nam,
	@thang numeric(2,0),
	@ma_bpht udt_ma_bp,
	@so_lsx udt_so_lsx,
	@ma_sp udt_ma_vt,
	@ma_ytcp udt_ma_ytcp,
	@tien_dd udt_tien,
	@tien_dd_nt udt_tien_nt,
	@user_id udt_user_id,
	@moi_sua CHAR(1),
	@stt VARCHAR(300)
AS
BEGIN
	IF(@moi_sua = 'M')
	BEGIN
		INSERT INTO [cosxlsx-cdspytcp](ma_dvcs,nam,thang,ma_bpht,so_lsx,ma_sp,ma_ytcp,tien_dd,tien_dd_nt,date0,
				time0,
				user_id0,
				date,
				time,
				user_id)
		VALUES(@ma_dvcs,@nam,@thang,@ma_bpht,@so_lsx,@ma_sp,@ma_ytcp,@tien_dd,@tien_dd_nt,
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id,
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id)
	END
	ELSE
	BEGIN
		UPDATE [cosxlsx-cdspytcp]
		SET
			nam = @nam,
			thang = @thang,
			ma_bpht = @ma_bpht,
			so_lsx = @so_lsx,
			ma_sp = @ma_sp,
			ma_ytcp = @ma_ytcp,
			tien_dd = @tien_dd,
			tien_dd_nt = @tien_dd_nt,
			date = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
			time = CONVERT(Char(10), GetDate(), 108),
			user_id = @user_id
		WHERE (CAST(nam AS CHAR(4)) + CAST(thang AS VARCHAR(2)) + RTRIM(ma_bpht) + RTRIM(so_lsx) + RTRIM(ma_sp) + RTRIM(ma_ytcp)) = @stt AND ma_dvcs = @ma_dvcs; 
	END
END


