IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fxsuakh-up' AND type = 'P')
 DROP PROCEDURE [Fxsuakh-up]

GO



CREATE PROCEDURE [dbo].[Fxsuakh-up]
	@Nam udt_nam,
	@Ky int,
	@ma_cc udt_para_ma_dm,
	@ma_bpcc udt_para_ma_dm,
	@Gt_kh_ky udt_tien,
	@Gt_cl udt_tien,
	@Dien_giai udt_ten_dien_giai
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	UPDATE dbo.ctkhcc SET sua_kh = 1, 
		--tk_ts = @Tk_ts, tk_kh = @Tk_kh, tk_cp = @Tk_cp, 
		gt_kh_ky = @Gt_kh_ky, 
		gt_cl = @Gt_cl, 
		dien_giai = @Dien_giai
	WHERE nam = @Nam AND ky = @Ky 
		AND ma_cc = @ma_cc
		AND ISNULL(ma_bpcc, '') = @ma_bpcc;

END
