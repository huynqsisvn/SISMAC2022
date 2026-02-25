IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COYTCPSD0_F3' AND type = 'P')
 DROP PROCEDURE [COSXLT-COYTCPSD0_F3]

GO
-- =============================================
-- Author:		<LINHPT>
-- Create date: <18/11/2011>
-- Description:	<Description,,>
-- =============================================
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[COSXLT-COYTCPSD0_F3]
	@nam		udt_nam,
	@thang		numeric(2,0),
	@ma_px		udt_ma_px,
	@ma_sp		udt_ma_vt,
	@ma_ytcp	udt_ma_ytcp,
	@tien_dd	udt_tien,
	@tien_dd_nt udt_tien_nt,
	@moi_sua	CHAR(1),
	@stt		VARCHAR(300)
AS
BEGIN
	IF(@moi_sua = 'M')
	BEGIN
		INSERT INTO [cosxlt-cdspytcp](nam,thang,ma_px,ma_sp,ma_ytcp,tien_dd,tien_dd_nt)
		VALUES(@nam,@thang,@ma_px,@ma_sp,@ma_ytcp,@tien_dd,@tien_dd_nt)
	END
	ELSE
	BEGIN
		UPDATE [cosxlt-cdspytcp]
		SET
			nam = @nam,
			thang = @thang,
			ma_px = @ma_px,
			ma_sp = @ma_sp,
			ma_ytcp = @ma_ytcp,
			tien_dd = @tien_dd,
			tien_dd_nt = @tien_dd_nt
		WHERE (CAST(nam AS CHAR(4)) + CAST(thang AS VARCHAR(2)) + RTRIM(ma_px) + RTRIM(ma_sp) + RTRIM(ma_ytcp)) = @stt;
	END
END
