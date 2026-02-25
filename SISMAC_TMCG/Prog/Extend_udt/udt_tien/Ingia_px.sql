IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Ingia_px' AND type = 'P')
 DROP PROCEDURE [Ingia_px]

GO

--exec [Ingia_px] '20120322','123','USD',10
--select * from dmvt where ma_vt like 'USD'
CREATE PROCEDURE [dbo].[Ingia_px]
	@Ngay_ct udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@So_luong udt_so_luong
AS
BEGIN
	SET NOCOUNT OFF
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	IF NOT EXISTS(SELECT * FROM options WHERE name = 'M_AP_GIA_CK' AND value = '1')
		RETURN
	
	
	IF NOT EXISTS(SELECT 1 FROM dmvt WHERE ma_vt = @Ma_vt AND gia_ton = 4)
		RETURN
		
	EXEC dbo.Ingia_px;2 @Ngay_ct, @Ma_kho, @Ma_vt, @So_luong
	
	--IF EXISTS(SELECT 1 FROM dmvt WHERE ma_vt = @Ma_vt AND gia_ton IN (1, 4))
	--	EXEC dbo.Ingia_px;2 @Ngay_ct, @Ma_kho, @Ma_vt, @So_luong
	--ELSE
	--	EXEC dbo.Ingia_px;3 @Ngay_ct, @Ma_kho, @Ma_vt, @So_luong
END
	








GO
CREATE PROCEDURE [dbo].[Ingia_px];2
	@Ngay_ct udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@So_luong udt_so_luong
AS
BEGIN
	SET NOCOUNT OFF
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	DECLARE @Gia_Vt VARCHAR(10)
	SELECT @Gia_vt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_Gia_Vt'
	SET @Gia_vt = ISNULL(@Gia_vt, '0')

	SELECT ma_kho, ma_vt, ton00, du00, du_nt00
	INTO #TmpSdckvt
	FROM cdvt
	WHERE 1=0
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'Ma_vt = ''' + @Ma_vt + ''''
	EXEC [dbo].GetSDTonKho 0, @Ngay_ct, @Cmd, 'INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ton00, du00, du_nt00)';

	INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ton00, du00, du_nt00)
	SELECT ma_kho, ma_vt, sl_nhap, tien_nhap, tien_nt_n
	FROM ct70
	WHERE ngay_ct = @Ngay_ct
		AND nxt = 1 
		AND ma_vt = @Ma_vt --AND ma_kho = @Ma_kho

	IF @Gia_vt = '1' 
		UPDATE #TmpSdckvt SET ma_kho = ''

	UPDATE #TmpSdckvt SET ma_kho = ISNULL(ma_kho, ''), ma_vt = ISNULL(ma_vt, ''),
		ton00 = ISNULL(ton00, 0),du00 = ISNULL(du00, 0),du_nt00 = ISNULL(du_nt00, 0)

	----#BRW#
	--SELECT N'Chi tiết giá', * FROM #TmpSdckvt

	SELECT ma_kho, ma_vt,
		SUM(ton00) as ton00,
		SUM(du00) as du00,
		SUM(du_nt00) as du_nt00,
		ISNULL((select udt_gia from udt where 1 = 0),0) as gia,
		ISNULL((select udt_gia_nt from udt where 1 = 0),0) as gia_nt
	INTO #DmGiaTmp
	FROM #TmpSdckvt
	GROUP BY ma_kho, ma_vt
	ORDER BY ma_kho, ma_vt

	UPDATE #DmGiaTmp SET gia = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du00/ton00, @Round_Gia) END,
		gia_nt = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du_nt00/ton00, @Round_Gia_nt) END;

	--#BRW#
	--SELECT N'Gia', * 
	--FROM #DmGiaTmp 
	--WHERE @Gia_vt = '1' OR ma_kho = @Ma_kho
	--ORDER BY ma_vt;
	
	SELECT ma_kho, ma_vt, ton00 as so_luong, ROUND(@So_luong * gia, @Round) as tien, ROUND(@So_luong * gia_nt, @Round_nt) tien_nt, gia, gia_nt
	FROM #DmGiaTmp 
	WHERE @Gia_vt = '1' OR ma_kho = @Ma_kho
	ORDER BY ma_vt;
END
	
		








GO
CREATE PROCEDURE [dbo].[Ingia_px];3
	@Ngay_ct udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,	
	@So_luong udt_so_luong
AS
BEGIN
	SET NOCOUNT OFF
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	IF @So_luong = 0
		RETURN
	
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Year udt_nam, @Period INT
	SET @Year = dbo.GetYearOfDate(@Ngay_ct)
	SET @Period = dbo.GetPeriodOfDate(@Ngay_ct)
	DECLARE @Sl_xuat udt_so_luong
	
	DECLARE @Gia udt_gia, @Gia_nt udt_gia_nt, @Tien udt_tien, @Tien_nt udt_tien_nt
	
	SELECT @Sl_xuat = SUM(sl_xuat)
	FROM ct70
	WHERE YEAR(ngay_ct) * 12 + MONTH(ngay_ct) = YEAR(@Ngay_ct) * 12 + MONTH(@Ngay_ct)
		AND ngay_ct < @Ngay_ct
		AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
	IF @Sl_xuat IS NULL 
		SET @Sl_xuat = 0

	SELECT ma_kho, ma_vt, ngay_ct,
		CASE WHEN @Period = 1 THEN ton_kho01
			WHEN @Period = 2 THEN ton_kho02
			WHEN @Period = 3 THEN ton_kho03
			WHEN @Period = 4 THEN ton_kho04
			WHEN @Period = 5 THEN ton_kho05
			WHEN @Period = 6 THEN ton_kho06
			WHEN @Period = 7 THEN ton_kho07
			WHEN @Period = 8 THEN ton_kho08
			WHEN @Period = 9 THEN ton_kho09
			WHEN @Period = 10 THEN ton_kho10
			WHEN @Period = 11 THEN ton_kho11
			WHEN @Period = 12 THEN ton_kho12
			ELSE 0 END as ton_kho,
		CASE WHEN @Period = 1 THEN so_du01
			WHEN @Period = 2 THEN so_du02
			WHEN @Period = 3 THEN so_du03
			WHEN @Period = 4 THEN so_du04
			WHEN @Period = 5 THEN so_du05
			WHEN @Period = 6 THEN so_du06
			WHEN @Period = 7 THEN so_du07
			WHEN @Period = 8 THEN so_du08
			WHEN @Period = 9 THEN so_du09
			WHEN @Period = 10 THEN so_du10
			WHEN @Period = 11 THEN so_du11
			WHEN @Period = 12 THEN so_du12
			ELSE 0 END as so_du,
		CASE WHEN @Period = 1 THEN so_du_nt01
			WHEN @Period = 2 THEN so_du_nt02
			WHEN @Period = 3 THEN so_du_nt03
			WHEN @Period = 4 THEN so_du_nt04
			WHEN @Period = 5 THEN so_du_nt05
			WHEN @Period = 6 THEN so_du_nt06
			WHEN @Period = 7 THEN so_du_nt07
			WHEN @Period = 8 THEN so_du_nt08
			WHEN @Period = 9 THEN so_du_nt09
			WHEN @Period = 10 THEN so_du_nt10
			WHEN @Period = 11 THEN so_du_nt11
			WHEN @Period = 12 THEN so_du_nt12
			ELSE 0 END as so_du_nt,
			(SELECT ISNULL(gia, 0) FROM ct70 WHERE 1=0) as gia,
			(SELECT ISNULL(gia, 0) FROM ct70 WHERE 1=0) as gia_nt
	INTO #CtntxtTmp
	FROM cdntxt c 
	WHERE nam = @Year
		AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
	ORDER BY ngay_ct
	
	UPDATE #CtntxtTmp SET ton_kho = CASE WHEN @Sl_xuat > ton_kho THEN 0 ELSE ton_kho - @Sl_xuat END,
							@Sl_xuat = CASE WHEN @Sl_xuat > ton_kho THEN @Sl_xuat - ton_kho ELSE 0 END
		WHERE ton_kho > 0 AND @Sl_xuat > 0 
	DELETE #CtntxtTmp WHERE ton_kho <= 0
	
	UPDATE #CtntxtTmp SET gia = ROUND(so_du/ton_kho, @Round_Gia),
		gia_nt = ROUND(so_du_nt/ton_kho, @Round_Gia_nt);

	
	SELECT @Sl_xuat = @So_luong, @Tien = 0, @Tien_nt = 0
	UPDATE #CtntxtTmp SET @Tien = @Tien + CASE WHEN @Sl_xuat > ton_kho THEN ton_kho * gia ELSE @Sl_xuat * gia END,
							@Tien_nt = @Tien_nt + CASE WHEN @Sl_xuat > ton_kho THEN ton_kho * gia_nt ELSE @Sl_xuat * gia_nt END,
							ton_kho = CASE WHEN @So_luong > ton_kho THEN 0 ELSE ton_kho - @Sl_xuat END,
							@Sl_xuat = CASE WHEN @Sl_xuat > ton_kho THEN @Sl_xuat - ton_kho ELSE 0 END
		WHERE ton_kho > 0 AND @Sl_xuat > 0 

	--#BRW#
	--SELECT @Sl_xuat sl_xuat
	SELECT @So_luong so_luong, @Tien tien, @Tien_nt tien_nt, 
		ROUND(@Tien/@So_luong, @Round_Gia) gia, ROUND(@Tien_nt/@So_luong, @Round_Gia_nt) gia_nt
	--SELECT * FROM #CtntxtTmp
	
END
	