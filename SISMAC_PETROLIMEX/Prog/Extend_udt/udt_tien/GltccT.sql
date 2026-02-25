IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GltccT' AND type = 'P')
 DROP PROCEDURE [GltccT]

GO
 CREATE PROCEDURE [dbo].[GltccT]
	@Ngay_ct0 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Luyke BIT,
	@Mau udt_para_ma_dm,
	@Kieu_bc INT,
	@Ky_bc INT,
	@Advance VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct
	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = @Ngay_ct0
	SET @Ngay_ct2 = CASE WHEN @Kieu_bc = 1  THEN
							DATEADD(DAY, @Ky_bc * 1, @Ngay_ct0) -1
						WHEN @Kieu_bc = 2  THEN
							DATEADD(DAY, @Ky_bc * 7, @Ngay_ct0) -1
						WHEN @Kieu_bc = 3  THEN
							DATEADD(MONTH, @Ky_bc * 1, @Ngay_ct0) -1
						WHEN @Kieu_bc = 4  THEN
							DATEADD(MONTH, @Ky_bc * 3, @Ngay_ct0) -1
						WHEN @Kieu_bc = 5  THEN
							DATEADD(MONTH, @Ky_bc * 12, @Ngay_ct0) -1
						ELSE
							@Ngay_ct0
						END
						
	SELECT tk, Tk_du, Ngay_ct, 
		SUM(Ps_no) as Ps_no, SUM(Ps_no_nt) as Ps_no_nt,
		SUM(Ps_co) as Ps_co, SUM(ps_co_nt) as ps_co_nt
	INTO #Ct00Tmp
	FROM ct00
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND ma_dvcs LIKE @Ma_dvcs
	GROUP BY tk, tk_du, ngay_ct
	
	DECLARE @Tk_kqkd udt_para_ma_dm
	SELECT @Tk_kqkd = RTRIM(value)
		FROM options
		WHERE RTRIM(name) = 'M_TK_KQKD'
	IF @Tk_kqkd IS NULL
		SET @Tk_kqkd = '911'
		
	DECLARE @Cmd NVARCHAR(4000)
	
		
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, giam_tru, 
		ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt,
		CAST(0 AS INT) as Ky
	INTO #GltccT
	FROM dmmaubcct
	WHERE mau_bc = @Mau

	SELECT @Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2, @Tk_kqkd Tk_kqkd
	INTO #ListNgay

	SELECT ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt 
	INTO #Xoay
	FROM #GltccT
	WHERE 1=0
	
	DECLARE @CmdXoay NVARCHAR(MAX)
	--SET @CmdXoay = ''
	--SELECT @CmdXoay = @CmdXoay + CHAR(13) + 'EXEC [dbo].[GltccT];4 ''' + LTRIM(RTRIM(Items)) + ''',' + LTRIM(STR(@Luyke))
	--FROM dbo.Split(@Ma_dvcs, ',')
	--PRINT @CmdXoay
	--EXEC (@CmdXoay)
	
	SET @Ngay_ct2 = @Ngay_ct1 - 1
	DECLARE @Ky INT
	SET @Ky = 1
	WHILE @Ky <= @Ky_bc
	BEGIN
		SET @Ngay_ct1 = @Ngay_ct2 + 1
		SET @Ngay_ct2 = CASE WHEN @Kieu_bc = 1  THEN
							DATEADD(DAY, @Ky * 1, @Ngay_ct0) -1
						WHEN @Kieu_bc = 2  THEN
							DATEADD(DAY, @Ky * 7, @Ngay_ct0) -1
						WHEN @Kieu_bc = 3  THEN
							DATEADD(MONTH, @Ky * 1, @Ngay_ct0) -1
						WHEN @Kieu_bc = 4  THEN
							DATEADD(MONTH, @Ky * 3, @Ngay_ct0) -1
						WHEN @Kieu_bc = 5  THEN
							DATEADD(MONTH, @Ky * 12, @Ngay_ct0) -1
						ELSE
							@Ngay_ct0
						END
		-- #BRW#
		--SELECT @Ky Ky, @Ngay_ct Ngay_ct
	
		DELETE FROM #ListNgay
		INSERT INTO #ListNgay(Ngay_ct1, Ngay_ct2, Tk_kqkd)
			SELECT @Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2, @Tk_kqkd Tk_kqkd
	
		
		---- #BRW#
		--SELECT * FROM #ListNgay
		
		SELECT @CmdXoay = 'EXEC [dbo].[GltccT];4 ' + LTRIM(STR(@Ky)) + ',' + LTRIM(STR(@Luyke))
		PRINT @CmdXoay
		EXEC (@CmdXoay)
		
		SET @Ky = @Ky + 1
	END
		
	Select 0 as a Into #dvOut
	Declare @generateColumn as nvarchar(max)
	exec [CreatePivotTable] '#Xoay','#dvOut','ky','ky_nay_nt;ky_nay','A;B', @generateColumn OUTPUT,'no'

	SELECT g.bold, g.chi_tieu, g.chi_tieu2, 
		g.ma_so, g.th_minh, 
		g.stt, g.in_ck, 
		g.tk_no, g.tk_co, g.cach_tinh, 
		g.giam_tru, g.kind,
		g.ky_truoc, g.ky_nay, g.luy_ke, g.ky_truocnt, g.ky_nay_nt, g.luy_ke_nt, g.lk_kt, g.lk_kt_nt , 
		x.*
		FROM #GltccT g JOIN #dvOut x ON g.no = x.no
		
	
	--SELECT * FROM #GltccT
	--SELECT 'In' xoay, * FROM #Xoay
	--SELECT 'Out' out, * FROM #dvOut 
		
	--select * from #GltccT ORDER BY stt, ma_so
	SELECT @generateColumn generateColumn
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END

















-- ================= Tính các chỉ tiêu lấy số dư tài khoản


GO
 CREATE PROCEDURE [dbo].[GltccT];2
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Giam_tru INT,
	@Luyke BIT,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Tk_kqkd udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @ps VARCHAR(50), @Ps_nt VARCHAR(50)
	DECLARE @Key NVARCHAR(400)
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm
	DECLARE @Cmd NVARCHAR(4000), @Para NVARCHAR(4000)
	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt
	
	SET @Para = N'@Ky_truoc1 NUMERIC(16, 2), @Ky_truocnt1 NUMERIC(16, 2), ' + 
				N'@Ky_nay1 NUMERIC(16, 2), @Ky_nay_nt1 NUMERIC(16, 2), ' + 
				N'@Luy_ke1 NUMERIC(16, 2), @Luy_ke_nt1 NUMERIC(16, 2), ' + 
				N'@Lk_kt1 NUMERIC(16, 2), @Lk_kt_nt1 NUMERIC(16, 2)'
	
	SET @Tk_no = REPLACE(@Tk_no, ' ', '')
	SET @Tk_co = REPLACE(@Tk_co, ' ', '')
		
	SET @Tk = ''
	SET @Tk_du = ''


	IF RTRIM(@Tk_no) != '' --Lấy ps nợ
	BEGIN
		SET @Ps = 'ps_no'
		SET @Ps_nt = 'ps_no_nt'
		SET @Key = 'ABS(ps_no) + ABS(ps_no_nt) != 0'
		
		SET @Tk = @Tk_no
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
		IF RTRIM(@Tk_co) != ''
		BEGIN
			SET @Tk_du = @Tk_co
			SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 1'
		END
	END 
	ELSE --Lấy ps có
	BEGIN
		SET @Ps = 'ps_co'
		SET @Ps_nt = 'ps_co_nt'
		
		SET @Key = 'ABS(ps_co) + ABS(ps_co_nt) != 0'
		SET @Tk = @Tk_co
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
		IF RTRIM(@Tk_no) != ''
		BEGIN
			SET @Tk_du = @Tk_no
			SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 1'
		END
	END

	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)

	--#MSG#
	PRINT '========================[dbo].[GltccT];2 Khong Giam tru' + STR(@No) 
	PRINT @Cmd
	
	UPDATE #GltccT SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
	----------------------------------------------------------------
	--					Tính giảm trừ
	----------------------------------------------------------------
	IF NOT(@Giam_tru = 1 AND (RTRIM(@Tk_no) = '' OR RTRIM(@Tk_co) = ''))
		RETURN;
		
		
	IF RTRIM(@Tk_no) != '' --Lấy ps nợ
	BEGIN
		SET @Ps = 'ps_co'
		SET @Ps_nt = 'ps_co_nt'
		
		SET @Key = 'ABS(ps_co) + ABS(ps_co_nt) != 0'
		SET @Tk = @Tk_no
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
	END 
	ELSE --Lấy ps có
	BEGIN
		SET @Ps = 'ps_no'
		SET @Ps_nt = 'ps_no_nt'
		
		SET @Key = 'ABS(ps_no) + ABS(ps_no_nt) != 0'
		SET @Tk = @Tk_co
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
	END

	SET @Tk_du = ''
	SET @Key = @Key + ' AND (tk_du NOT LIKE ''' + @Tk_kqkd + '%'')'

	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)
	
	--#MSG#
	PRINT '------------------[dbo].[GltccT];2 Giam tru' + STR(@No) 
	PRINT @Cmd
	
	UPDATE #GltccT SET ky_truoc = ky_truoc - @Ky_truoc, 
			ky_truocnt = ky_truocnt - @Ky_truocnt,
			ky_nay = ky_nay - @Ky_nay, 
			ky_nay_nt = ky_nay_nt - @Ky_nay_nt,
			luy_ke = luy_ke - @Luy_ke, 
			luy_ke_nt = luy_ke_nt - @Luy_ke_nt,
			lk_kt = lk_kt - @Lk_kt, 
			lk_kt_nt = lk_kt_nt - @Lk_kt_nt
		WHERE No = @No
END
















-- ================= Tính các chỉ tiêu theo công thức


GO
 CREATE PROCEDURE [dbo].[GltccT];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Ky_truoc udt_tien OUTPUT,@Ky_truocnt udt_tien_nt OUTPUT, 
	@Ky_nay udt_tien OUTPUT,@Ky_nay_nt udt_tien_nt OUTPUT, 
	@Luy_ke udt_tien OUTPUT,@Luy_ke_nt udt_tien_nt OUTPUT, 
	@Lk_kt udt_tien OUTPUT,@Lk_kt_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Ky_truoc1 udt_tien,@Ky_truocnt1 udt_tien_nt, 
		@Ky_nay1 udt_tien, @Ky_nay_nt1 udt_tien_nt, 
		@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt, 
		@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt

	SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
		@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
	
	SELECT IDENTITY(int, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList

	--#MSG#
	PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	PRINT N'Số phép toán cộng:' + STR(@Count)
	SET @CurrentOperator = '+'
	
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code), @Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Ky_truoc1 = ky_truoc, @Ky_truocnt1 = ky_truocnt, 
			@Ky_nay1 = ky_nay, @Ky_nay_nt1 = ky_nay_nt,
			@Luy_ke1 = luy_ke, @Luy_ke_nt1 = luy_ke_nt, 
			@Lk_kt1 = lk_kt, @Lk_kt_nt1 = lk_kt_nt
		FROM #GltccT
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Ky_truoc = @Ky_truoc + @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt + @Ky_truocnt1, 
					@Ky_nay = @Ky_nay + @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
					@Luy_ke = @Luy_ke + @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt + @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
			ELSE
				SELECT @Ky_truoc = @Ky_truoc - @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt - @Ky_truocnt1, 
					@Ky_nay = @Ky_nay - @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt - @Ky_nay_nt1,
					@Luy_ke = @Luy_ke - @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt - @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt - @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt - @Lk_kt_nt1
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

		SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
			@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
		
		EXEC dbo.GltccT;3 @No1, @Ma_so1, @Cong_thuc1,
			@Ky_truoc1 OUTPUT, @Ky_truocnt1 OUTPUT, 
			@Ky_nay1 OUTPUT, @Ky_nay_nt1 OUTPUT,
			@Luy_ke1 OUTPUT, @Luy_ke_nt1 OUTPUT, 
			@Lk_kt1 OUTPUT, @Lk_kt_nt1 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Ky_truoc = @Ky_truoc + @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt + @Ky_truocnt1, 
					@Ky_nay = @Ky_nay + @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
					@Luy_ke = @Luy_ke + @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt + @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
			ELSE
				SELECT @Ky_truoc = @Ky_truoc - @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt - @Ky_truocnt1, 
					@Ky_nay = @Ky_nay - @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt - @Ky_nay_nt1,
					@Luy_ke = @Luy_ke - @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt - @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt - @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt - @Lk_kt_nt1
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #GltccT SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
END 







GO
 CREATE PROCEDURE [dbo].[GltccT];4
	@Ky INT,
	@Luyke INT
AS
BEGIN
	
	DECLARE @Ngay_ct1 as udt_ngay_ct,@Ngay_ct2 as udt_ngay_ct,
			@Tk_kqkd as udt_para_ma_dm
	
	SELECT @Ngay_ct1 = Ngay_ct1, @Ngay_ct2 = Ngay_ct2,
			@Tk_kqkd = Tk_kqkd
		FROM #ListNgay
	
	UPDATE #GltccT SET ky_truoc = 0, ky_truocnt = 0,
		ky_nay = 0, ky_nay_nt = 0,
		luy_ke = 0, luy_ke_nt = 0,
		lk_kt = 0, lk_kt_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,
		@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,@Giam_tru INT
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #GltccT
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@Tk_no = tk_no, @Tk_co = tk_co, 
			@Giam_tru = giam_tru
		FROM #GltccT
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.GltccT;2 @No, @Tk_no, @tk_co, @Giam_tru, @Luyke,
			@Ngay_ct1, @Ngay_ct2,
			@Tk_kqkd
			
		----#BRW#
		--SELECT * FROM #GltccT
		--SELECT @No No, @Tk_no Tk_no, @tk_co tk_co, @Giam_tru Giam_tru, @Luyke Luyke,
		--	@Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2,
		--	@Tk_kqkd Tk_kqkd
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt
	
	PRINT N'Tính theo công thức'
	PRINT N'Tổng số chỉ tiêu' + STR(@Count)
	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #GltccT
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		
		SELECT @Ky_truoc = 0, @Ky_truocnt = 0, @Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.GltccT;3 @No, @Ma_so, @Cach_tinh,
			@Ky_truoc OUTPUT, @Ky_truocnt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	INSERT INTO #Xoay(ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt )
		SELECT @Ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt 
			FROM #GltccT
END
