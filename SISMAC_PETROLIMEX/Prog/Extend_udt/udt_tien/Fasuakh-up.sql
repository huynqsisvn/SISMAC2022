IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fasuakh-up' AND type = 'P')
 DROP PROCEDURE [Fasuakh-up]

GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[Fasuakh-up]
	@Nam udt_nam,
	@Ky int,
	@So_the_ts udt_para_ma_dm,
	@ma_bpts udt_para_ma_dm,
	@id_ma_nv int,
	@Gt_kh_ky udt_tien,
	@Gt_cl udt_tien,
	--@Tk_ts udt_para_ma_dm,
	--@Tk_kh udt_para_ma_dm,
	--@Tk_cp udt_para_ma_dm,
	@Dien_giai udt_ten_dien_giai
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	UPDATE dbo.ctkhts SET sua_kh = 1, 		--tk_ts = @Tk_ts, tk_kh = @Tk_kh, tk_cp = @Tk_cp, 		gt_kh_ky = @Gt_kh_ky, 		gt_cl = @Gt_cl, 		dien_giai = @Dien_giai	WHERE nam = @Nam AND ky = @Ky 
		AND so_the_ts = @So_the_ts
		AND ma_bpts = @ma_bpts
		AND id_ma_nv = @id_ma_nv;

END
