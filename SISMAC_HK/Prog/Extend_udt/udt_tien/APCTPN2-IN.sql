IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'APCTPN2-IN' AND type = 'P')
 DROP PROCEDURE [APCTPN2-IN]

GO


 CREATE PROCEDURE [dbo].[APCTPN2-IN]
	@Stt_rec udt_para_ma_dm,
	@LangID varchar(50) = 'V',
	@ma_dvcs udt_para_ma_dm = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	-- Get voucher info
	DECLARE @Ma_nx udt_para_ma_dm,@Ma_kh udt_para_ma_dm
	DECLARE @So_ct udt_para_ma_dm,@Ma_ct udt_para_ma_dm
	DECLARE @Ngay_ct udt_ngay_ct,@Ngay_ct0 udt_ngay_ct,@Last_Date udt_ngay_ct
	DECLARE @Ngay_ks udt_ngay_ct,@Ky_ks Int
	DECLARE @Advance AS VARCHAR(8000)

	SELECT
		@Ma_nx = ma_nx,
		@Ma_kh = ma_kh,
		@Ma_ct = ma_ct,
		@Ngay_ct = ngay_ct,
		@So_ct = so_ct
	FROM PH32
	WHERE stt_rec = @Stt_rec;
	
	SET @Ngay_ct0 = dbo.GetStartDate(@Ngay_ct);

	DECLARE @Gc16 NVARCHAR(MAX), @Stt INT, @Stt0 INT
	
	SELECT @Gc16 = gc16 
		FROM phIn 
		WHERE stt_rec = @stt_rec
	SELECT IDENTITY(int, 1, 1) stt, items as stt_rec 
		INTO #list 
		FROM dbo.Split(ISNULL(@Gc16, ''), ';')
	
	SELECT @Stt = stt FROM #list WHERE stt_rec = @Stt_rec
	SET @Stt = ISNULL(@Stt, 1)
	
	SELECT @Stt0 = MAX(stt)
		FROM ct00 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
		WHERE ngay_ct = @Ngay_ct AND ma_ct = @Ma_ct AND a.stt_rec != @Stt_rec
			AND (ps_co != 0 OR ps_co_nt != 0)
			AND tk = @Ma_nx AND ma_kh = @Ma_kh and ma_dvcs = @ma_dvcs
			AND ISNULL(b.stt, 0) < @Stt
	
	SET @Stt0 = ISNULL(@Stt0, -1)
		
	-- Lấy ngày thanh toán cuối cùng
	--phiếu thanh toán tạm ứng
	SELECT @Last_Date = MAX(ngay_ct)
		FROM PH32 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
		WHERE ma_nx = @Ma_nx AND ma_kh = @Ma_kh and ma_dvcs = @ma_dvcs
			AND ngay_ct >= @Ngay_ct0
			AND (ngay_ct < @Ngay_ct OR (ngay_ct = @Ngay_ct AND ISNULL(b.stt, 0) BETWEEN @Stt0 AND @Stt))
			AND a.stt_rec != @Stt_rec;
	-- Lấy ngày đầu năm nếu chưa thanh toán ngày nào	
	IF @Last_Date IS NULL
		SET @Last_Date = dbo.GetStartDate(@Ngay_ct)
	IF @Ngay_ct < @Last_Date
		SET @Ngay_ct = @Last_Date
	
	--#BRW#
	--select @Ngay_ct, @Last_Date
	-- Tạo bảng chứa dữ liệu in
	select cast('' as CHAR(1)) as tag,
		cast(0 as tinyint) as bold,
		(select udt_ten_dien_giai from udt) as dien_giai,
		(select udt_ten_dien_giai from udt) as dien_giai_eng,
		(select udt_tien from udt) as tien,
		(select udt_tien_nt from udt) as tien_nt
		into #Print
	where 1 = 0
	


	
	----Lấy số dư cuối kỳ
	--CREATE TABLE #Sodu(
	--	ma_kh char(8),
	--	tk char(16),
	--	no_ck numeric(16, 2), 
	--	co_ck numeric(16, 2),
	--	no_ck_nt numeric(16, 2), 
	--	co_ck_nt numeric(16, 2))
	
	--Lấy cấu trúc của CDKH11
	SELECT ma_kh, tk, 
			du_no00 no_ck, du_co00 co_ck, 
			du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt 
		INTO #Sodu
		FROM cdkh11 
		WHERE 1 = 0
		

	--	INSERT INTO #Sodu EXEC [dbo].[Du_dauky_cuoiky_KH] @Ma_nx, @Ma_kh, @Ngay_ct, @Ngay_ct
	SET @Advance ='ma_kh = ''' + @Ma_kh + ''' AND tk = ''' + @Ma_nx + ''' AND ma_dvcs = ''' + @ma_dvcs + '''';
	PRINT @Advance

	DECLARE @balance INT
	SET @balance = 1
	IF @Last_date = @Ngay_ct OR @Ngay_ct0 = @Last_date
	SET @balance = 0
	
	EXEC [dbo].[GetSDKH] @balance,@Last_Date,@Advance,'INSERT INTO #Sodu(ma_kh, tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';
	
	-- Số tiền tạm ứng đợt trước chưa chi hết
	DECLARE @Du udt_tien,@du_nt udt_tien_nt
	SELECT @Du = (no_ck - co_ck), @Du_nt = (no_ck_nt - co_ck_nt) FROM #SoDu
	SELECT @Du = ISNULL(@Du, 0), @Du_nt = ISNULL(@Du_nt, 0)

	------#BRW#
	--SELECT '' dk, @Stt stt, @Last_Date Last_Date, @Du_nt Du_nt, @Du Du

	IF @Last_date = @Ngay_ct
		SELECT @Du = @Du + ps_no - ps_co, @Du_nt = @Du_nt + ps_no_nt - ps_co_nt
		FROM ct00 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
		WHERE ngay_ct = @Last_Date
			AND a.stt_rec != @Stt_rec
			--AND ma_ct != @Ma_ct
			AND tk = @Ma_nx AND ma_kh = @Ma_kh AND ma_dvcs = @ma_dvcs
			AND ISNULL(b.stt, 0) <= @Stt0
			
	----#BRW#
	--SELECT '' Kq, @Du_nt Du_nt, @Du Du

	--///////////////////////////////////////////////////////////////
	--------------- I. Số tiền tạm ứng ------------------------------
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('0', 1, N'I. Số tiền tạm ứng:',N'I. Advanced amount', @Du, @Du_nt)
	
	--1. Số tiền tạm ứng đợt trước chưa chi hết
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('1', 0,N'1. Số tạm ứng các kỳ trước chưa chi hết:', N'1. Last period advanced amount need settle', @Du, @Du_nt)

	--Các chứng từ tạm ứng kỳ này	
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		SELECT '3', 0, (N'1. Chứng từ ' + ma_ct + N' số ' + LTRIM(RTRIM(so_ct)) + 
			N' ngày ' + CONVERT(CHAR(10), ngay_ct, 103)) as dien_giai,	
			(N'1. Voucher ' + ma_ct + N' no ' + LTRIM(RTRIM(so_ct)) + 
			N' date ' + CONVERT(CHAR(10), ngay_ct, 103)) as dien_giai_eng,	ps_no as tien, ps_no_nt as tien_nt
		FROM ct00 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
		WHERE ngay_ct >= CASE WHEN @Last_Date < @Ngay_ct THEN CASE WHEN @Last_Date = @Ngay_ct0 THEN @Last_Date ELSE @Last_Date + 1 END ELSE @Last_Date END
			AND ngay_ct <= @Ngay_ct
			AND (ps_no != 0 OR ps_no_nt != 0)
			AND tk = @Ma_nx AND ma_kh = @Ma_kh and ma_dvcs = @ma_dvcs
			AND ISNULL(b.stt, 0) <= @Stt
		ORDER BY a.stt_rec, nh_dk
		
		
	--Số tạm ứng kỳ này
	SELECT @Du = SUM(tien), 
			@Du_nt = SUM(tien_nt)
		FROM #Print
		WHERE tag = '3'
		
	SELECT @Du = ISNULL(@Du, 0), @Du_nt = ISNULL(@Du_nt, 0)


	print '********001************'
	print @Last_Date
	print @Ngay_ct
	print @Ngay_ct0
	print @ma_nx
	print @ma_kh
	print @stt


	--2. Số tạm ứng kỳ này
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('2', 0, 
						(N'2. Số tạm ứng kỳ này (' + 
						CONVERT(CHAR(10), CASE WHEN @Last_Date < @Ngay_ct THEN CASE WHEN @Last_Date = @Ngay_ct0 THEN @Last_Date ELSE @Last_Date + 1 END ELSE @Last_Date END, 103) +
						N' đến ' +
						CONVERT(CHAR(10), @Ngay_ct, 103) + ')'),
						(N'2. Current period advanced amount (' +
						CONVERT(CHAR(10), @Last_Date, 103) +
						N' to ' +
						CONVERT(CHAR(10), @Ngay_ct, 103) + ')'),
						@Du, @Du_nt)

	--CASE WHEN @Du = 0 THEN NULL ELSE @Du END, CASE WHEN @Du_nt = 0 THEN NULL ELSE @Du_nt END

	--Cộng thêm số tiền tạm ứng đợt này
	UPDATE  #Print SET tien = tien + @Du, tien_nt = tien_nt + @Du_nt
		WHERE tag = '0'
	--///////////////////////////////////////////////////////////////
	--------------- II. Số tiền đã chi ------------------------------
--	--#BRW#
--	SELECT @Last_Date as Last_Date,
--		@Ngay_ct AS ngay_ct,
--		@Ma_nx As Ma_nx,
--		@Ma_kh as Ma_kh,
--		@Stt_rec AS Stt_rec
		
	----#BRW#
	--SELECT '5', 0, stt_rec, ngay_ct, so_ct, ma_ct, ma_kh,
	--		CASE 
	--			WHEN @LangID = 'V' --Giao diện tiếng Việt
	--			THEN
	--				N'- Chứng từ ' + ma_ct + N' số ' + LTRIM(RTRIM(so_ct)) + N' ngày ' + CONVERT(CHAR(10), ngay_ct, 103) + dien_giai0
	--			ELSE --Giao diện tiếng Anh
	--				N'- Voucher ' + ma_ct + N' no ' + LTRIM(RTRIM(so_ct)) + N' date ' + CONVERT(CHAR(10), ngay_ct, 103) + dien_giai0
	--		END AS dien_giai,
	--		ps_co as tien, ps_co_nt as tien_nt
	--	FROM ct00
	--	WHERE ngay_ct > @Last_Date AND ngay_ct <= @Ngay_ct
	--		AND (ps_co != 0 OR ps_co_nt != 0)
	--		AND tk = @Ma_nx AND ma_kh = @Ma_kh

			
	--Các chứng từ đã chi	
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		SELECT '5', 0,
			(N'1. Chứng từ ' + MAX(ISNULL(ma_ct,'')) + N' số ' + LTRIM(RTRIM(MAX(ISNULL(so_ct,'')))) + N' ngày ' + CONVERT(CHAR(10), MAX(ngay_ct), 103) +  (CASE WHEN MAX(ISNULL(dien_giai0,'')) = '' THEN '' ELSE ' ('+ MAX(ISNULL(dien_giai0,'')) + ')' END)),
			(N'1. Voucher ' + MAX(ISNULL(ma_ct,'')) + N' no ' + LTRIM(RTRIM(MAX(ISNULL(so_ct,'')))) + N' date ' + CONVERT(CHAR(10), MAX(ngay_ct), 103) + (CASE WHEN MAX(ISNULL(dien_giai0,'')) = '' THEN '' ELSE ' ('+ MAX(ISNULL(dien_giai0,'')) + ')' END)),
			SUM(isnull(ps_co, 0)) as tien, SUM(isnull(ps_co_nt, 0)) as tien_nt
		FROM ct00 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
		WHERE (a.stt_rec = @Stt_rec OR ((ngay_ct >= CASE WHEN @Last_Date < @Ngay_ct THEN CASE WHEN @Last_Date = @Ngay_ct0 THEN @Last_Date ELSE @Last_Date + 1 END ELSE @Last_Date END AND ngay_ct <= @Ngay_ct AND ma_ct != @Ma_ct))
			AND (ps_co != 0 OR ps_co_nt != 0)
			AND tk = @Ma_nx AND ma_kh = @Ma_kh and ma_dvcs = @ma_dvcs
			AND ISNULL(b.stt, 0) BETWEEN ISNULL(@Stt0, 0) AND ISNULL(@Stt, 0)
			)
		GROUP BY a.stt_rec
			
		
	--Số tạm ứng kỳ này
	SELECT @Du = SUM(tien), 
			@Du_nt = SUM(tien_nt)
		FROM #Print
		WHERE tag = '5'
		
	SELECT @Du = ISNULL(@Du, 0), @Du_nt = ISNULL(@Du_nt, 0)

	--II. Số tiền đã chi
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('4', 1, N'II. Số tiền đã chi:', N'II. Amount disbursed:', @Du, @Du_nt)

	--Tính tiền chênh lệch
	SELECT @Du = SUM(CASE WHEN tag = '4' THEN -tien ELSE tien END), 
			@Du_nt = SUM(CASE WHEN tag = '4' THEN -tien_nt ELSE tien_nt END)
		FROM #Print
		WHERE tag = '0' OR tag = '4'
		
	SELECT @Du = ISNULL(@Du, 0), @Du_nt = ISNULL(@Du_nt, 0)

	--///////////////////////////////////////////////////////////////
	--------------- III. Chênh lệch ------------------------------
	--2. Số tạm ứng kỳ này
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('6', 1, N'III. Chênh lệch:', N'III. Difference:', NULL, NULL)
			
	--1. Số tạm ứng chi chưa hết (I - II)
	INSERT INTO #Print (tag, bold, dien_giai,dien_giai_eng, tien, tien_nt)
		VALUES('7', 0, N'1. Số tạm ứng không chi hết (I - II)', 
					N'1. Remaining advanced amount (I-II)', 
					CASE WHEN @Du > 0 THEN @Du ELSE 0 END, 
					CASE WHEN @Du_nt > 0 THEN @Du_nt ELSE 0 END)
			
	--2. Chi quá số tạm ứng (II - I)
	INSERT INTO #Print (tag, bold, dien_giai, dien_giai_eng, tien, tien_nt)
		VALUES('8', 0, N'2. Chi quá số tạm ứng (II - I)', N'2. Disbursement over advanced amount (II-I)', 
			CASE WHEN @Du < 0 THEN -@Du ELSE 0 END, 
			CASE WHEN @Du_nt < 0 THEN -@Du_nt ELSE 0 END)
	
	SELECT * FROM #Print ORDER BY tag
	
	
	---- #BRW#
	--SELECT DISTINCT a.stt_rec, a.ma_ct, a.ngay_ct, a.so_ct, b.stt
	--	FROM ct00 a LEFT JOIN #list b ON a.stt_rec = b.stt_rec
	--	WHERE ngay_ct = @Ngay_ct
	--	ORDER BY b.stt
	
	---- #BRW#
	--SELECT @Stt0 Stt0, @Stt Stt, @Ngay_ct0 Ngay_ct0, @Last_Date Last_Date, @Ngay_ct Ngay_ct

END

