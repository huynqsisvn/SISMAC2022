IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'fk_AccBalance' AND type = 'P')
 DROP PROCEDURE [fk_AccBalance]

GO
 CREATE PROCEDURE [dbo].[fk_AccBalance]
	-- Add the parameters for the stored procedure here
	@sTk as udt_para_ma_dm = '', 
	@dNgay_ct1 as udt_ngay_ct = '20100101', 
	@dNgay_ct2 as udt_ngay_ct = '20100331'
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @nTien udt_tien
	
	SET @sTk = @sTk + '%'
	SET @nTien = 0

	-- Test
    -- Insert statements for procedure here
	SELECT a.Tk as Tk, 
		SUM(No_dk) AS No_dk, SUM(No_dk_nt) AS No_dk_nt, 
		SUM(Co_dk) AS Co_dk, SUM(Co_dk_nt) AS Co_dk_nt,
		SUM(Ps_no) AS Ps_no, SUM(Ps_no_nt) AS Ps_no_nt, 
		SUM(Ps_co) AS Ps_co, SUM(Ps_co_nt) AS Ps_co_nt,
		SUM(No_dk + Ps_No - Ps_co) AS No_ck,
		SUM(No_dk_nt + Ps_No_nt - Ps_co_nt) AS No_ck_nt,
		@nTien AS Co_ck,
		@nTien AS Co_ck_nt
	INTO #tblTmp
	FROM
	(SELECT Tk, Du_no00 as No_dk, Du_no_nt00 as No_dk_nt, Du_co00 as Co_dk, Du_co_nt00 as Co_dk_nt,
		@nTien as Ps_no, @nTien as Ps_no_nt, @nTien as Ps_co, @nTien as Ps_co_nt
	FROM Cdtk 
	WHERE Nam = DatePart(year, @dNgay_ct1)
		AND Tk Like @sTk
	UNION ALL
	(
		SELECT Tk, Ps_no as No_dk, Ps_no_nt as No_dk_nt, Ps_co as Co_dk, Ps_co_nt as Co_dk_nt,
			@nTien as Ps_no, @nTien as Ps_no_nt, @nTien as Ps_co, @nTien as Ps_co_nt 
		FROM Ct00 
		WHERE Ngay_ct < @dNgay_ct1
			AND Tk Like @sTk
	)
	UNION ALL
	(
		SELECT Tk, @nTien as No_dk, @nTien as No_dk_nt, @nTien as Co_dk, @nTien as Co_dk_nt,
			Ps_no, Ps_no_nt, Ps_co, Ps_co_nt 
		FROM Ct00 
		WHERE Ngay_ct BETWEEN @dNgay_ct1 AND @dNgay_ct2
			AND Tk Like @sTk
	)) a
	Group by a.Tk

	UPDATE #tblTmp SET Co_ck = ABS(No_ck) WHERE No_ck < 0
	UPDATE #tblTmp SET Co_ck_nt = ABS(No_ck_nt) WHERE No_ck_nt < 0

	UPDATE #tblTmp SET No_ck = 0 WHERE No_ck < 0
	UPDATE #tblTmp SET No_ck_nt = 0 WHERE No_ck_nt < 0
	
	SELECT * FROM #tblTmp

END




