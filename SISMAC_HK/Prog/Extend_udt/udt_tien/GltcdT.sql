IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GltcdT' AND type = 'P')
 DROP PROCEDURE [GltcdT]

GO
 CREATE PROCEDURE [dbo].[GltcdT]
	@Ngay_ct0 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Luyke BIT,
	@Mau udt_para_ma_dm,
	@Tk60 VARCHAR(255) = '111,112,113',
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
							DATEADD(MONTH, @Ky_bc * 6, @Ngay_ct0) -1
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

	DECLARE @Cmd NVARCHAR(4000)
	
		
	SELECT CAST(ROW_NUMBER() OVER(ORDER By stt) AS INT) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, dau,
		ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt,
		CAST(0 AS INT) as Ky
	INTO #GltcdT
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	

		
	IF NOT EXISTS(SELECT 1 FROM #GltcdT WHERE ma_so = '60')
	BEGIN
		INSERT INTO #GltcdT (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, th_minh,
				cach_tinh, Tk_no, Tk_co, 
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(91, 1, 1, '60', N'Tiền và tương đương tiền đầu kỳ', 'Cash on hand and beginning amount', '',
			'', '111,112,113', '111,112,113',
			0, 0, 0, 0,
			0, 0, 0, 0)
	END

	IF NOT EXISTS(SELECT 1 FROM #GltcdT WHERE ma_so = '70')
	BEGIN
		INSERT INTO #GltcdT (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, th_minh,
				cach_tinh, Tk_no, Tk_co, 
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(99, 1, 1, '70', N'Tiền và tương đương tiền cuối kỳ (70=50+60+61)', 'Cash on hand and closing amount (70=50+60+61)', 'VII.34',
			'50+60+61', '', '',
			0, 0, 0, 0,
			0, 0, 0, 0)
	END
	DECLARE @No INT
	SET @No = 0
	UPDATE #GltcdT SET @No = No = @No + 1
	
	
	SELECT @Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2, @Tk60 Tk60, @Ma_dvcs Ma_dvcs
	INTO #ListNgay

	SELECT ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt 
	INTO #Xoay
	FROM #GltcdT
	WHERE 1=0
	
	DECLARE @CmdXoay NVARCHAR(MAX)
	--SET @CmdXoay = ''
	--SELECT @CmdXoay = @CmdXoay + CHAR(13) + 'EXEC [dbo].[GltcdT];4 ''' + LTRIM(RTRIM(Items)) + ''',' + LTRIM(STR(@Luyke))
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
							DATEADD(MONTH, @Ky * 6, @Ngay_ct0) -1
						ELSE
							@Ngay_ct0
						END
		-- #BRW#
		--SELECT @Ky Ky, @Ngay_ct Ngay_ct
	
		--DELETE FROM #ListNgay
		--INSERT INTO #ListNgay(Ngay_ct1, Ngay_ct2)
		--	SELECT @Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2
		
		UPDATE #ListNgay SET Ngay_ct1 = @Ngay_ct1, Ngay_ct2 = @Ngay_ct2
	
		--SELECT * FROM #ListNgay
		
		SELECT @CmdXoay = 'EXEC [dbo].[GltcdT];4 ' + LTRIM(STR(@Ky)) + ',' + LTRIM(STR(@Luyke))
		PRINT @CmdXoay
		EXEC (@CmdXoay)
		
		SET @Ky = @Ky + 1
	END
	
	----#BRW#
	--SELECT * FROM #Xoay WHERE No < 3
	
	Select 0 as a Into #dvOut
	Declare @generateColumn as nvarchar(max)

	exec [CreatePivotTable] '#Xoay','#dvOut','ky','ky_nay_nt;ky_nay','A;B', @generateColumn OUTPUT,'no'
	--UPDATE #GltcdT SET tk_no = '', tk_co = ''
	--	WHERE ma_so = '60'
	--làm theo fa10 dòng 60 update lai từ lũy kế
	UPDATE #dvOut
	set [T_A] = g.luy_ke_nt,
		[T_B] = g.luy_ke
	FROM #GltcdT g JOIN #dvOut x ON g.no = x.no
	WHERE g.ma_so = '60'
	
	SELECT SUM([T_A]) as [T_A], SUM([T_B]) as [T_B]
		INTO #sum70
	FROM #dvOut
	WHERE EXISTS (SELECT 1 FROM #GltcdT WHERE (ma_so = '50' OR ma_so = '60' OR ma_so = '61') AND #GltcdT.no = #dvOut.no)
	
	
	UPDATE #dvOut
	set [T_A] = #sum70.[T_A],
		[T_B] = #sum70.[T_B]
	FROM #dvOut, #sum70
	WHERE EXISTS (SELECT 1 FROM #GltcdT WHERE ma_so = '70' AND #GltcdT.no = #dvOut.no)
	
	SELECT g.bold, g.chi_tieu, g.chi_tieu2, 
		g.ma_so, g.th_minh, 
		g.stt, g.in_ck, 
		g.tk_no, g.tk_co, g.cach_tinh, 
		g.kind,g.stt,
		g.ky_truoc, g.ky_nay, g.luy_ke, g.ky_truocnt, g.ky_nay_nt, g.luy_ke_nt, g.lk_kt, g.lk_kt_nt , 
		x.*, CASE WHEN g.dau IS NULL THEN NULL ELSE CASE WHEN g.dau = 1 THEN 1 ELSE 2 END END as thuchi
		FROM #GltcdT g JOIN #dvOut x ON g.no = x.no
		ORDER BY g.stt
		
	
	--SELECT * FROM #GltcdT
	--SELECT 'In' xoay, * FROM #Xoay
	--SELECT 'Out' out, * FROM #dvOut 
		
	--select * from #GltcdT ORDER BY stt, ma_so
	SELECT @generateColumn generateColumn
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END





-- ================= Tính các chỉ tiêu lấy số dư tài khoản


  











GO
 CREATE PROCEDURE [dbo].[GltcdT];2
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Dau VARCHAR(255),
	@Luyke BIT,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @ps VARCHAR(50), @Ps_nt VARCHAR(50)
	DECLARE @Key NVARCHAR(MAX)
	DECLARE @Tk VARCHAR(MAX),@Tk_du VARCHAR(MAX)
	DECLARE @Cmd NVARCHAR(MAX), @Para NVARCHAR(MAX)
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

	IF RTRIM(@Tk_no) = '#'
	BEGIN
		SET @Tk = @Tk_co
		SET @Tk_du = @Tk_no
		SET @Key = 'dbo.InList(tk, @Tk_in, '','') = 1'
		--SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 0'

		EXEC [dbo].[GltcdT];90 @Tk_co, 'NO', @Tk_du OUTPUT
		SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
		PRINT '================Tk_no#======================'
		PRINT @Tk_co
		PRINT @Key
		PRINT @Tk_du
	END

	IF RTRIM(@Tk_co) = '#'
	BEGIN
		SET @Tk = @Tk_no
		SET @Tk_du = @Tk_co
		SET @Key = 'dbo.InList(tk, @Tk_in, '','') = 1'
		--SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 0'

		EXEC [dbo].[GltcdT];90 @Tk_no, 'CO', @Tk_du OUTPUT
		
		SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
	END
	
	--PRINT '<' + @Tk_no + '>'
	--PRINT '-^-@Tk_du: ' + @Tk_du

	IF RTRIM(@Tk_no) != '' AND @Tk_no != '#'
	BEGIN
		SET @Ps = 'ps_no'
		SET @Ps_nt = 'ps_no_nt'
	END
	ELSE
	BEGIN
		SET @Ps = 'ps_co'
		SET @Ps_nt = 'ps_co_nt'
	END
	
		
	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
		
	PRINT @Cmd
	print @Tk
	print @Tk_du
	
	EXEC sp_executesql @Cmd, @Para, 
		@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)

	----#MSG#
	--PRINT STR(@No)
	--PRINT @Cmd
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	UPDATE #GltcdT SET ky_truoc = ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truoc,@Round), 
			ky_truocnt =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truocnt,@Round_nt),
			ky_nay = ROUND( CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay,@Round), 
			ky_nay_nt =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay_nt,@Round_nt)--,
			--luy_ke =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke,@Round), 
			--luy_ke_nt =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke_nt,@Round_nt),
			--lk_kt =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt,@Round), 
			--lk_kt_nt =  ROUND(CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt_nt,@Round_nt)
		WHERE No = @No

END






-- ================= Tính các chỉ tiêu theo công thức


  











GO
 CREATE PROCEDURE [dbo].[GltcdT];3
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
	DECLARE @Ky_truoc1 udt_tien, @Ky_truocnt1 udt_tien_nt, 
		@Ky_nay1 udt_tien, @Ky_nay_nt1 udt_tien_nt, 
		@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt, 
		@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt

	SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
		@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
	
	SELECT IDENTITY(INT, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList
	SET @CurrentOperator = '+'

	--#MSG#
	--PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	--PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	--PRINT N'Số phép toán cộng:' + STR(@Count)
	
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
		FROM #GltcdT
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
		
		EXEC dbo.GltcdT;3 @No1, @Ma_so1, @Cong_thuc1,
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

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	UPDATE #GltcdT SET ky_truoc = ROUND(@Ky_truoc,@Round), ky_truocnt = ROUND(@Ky_truocnt,@Round_nt),
			ky_nay = ROUND(@Ky_nay,@Round), ky_nay_nt = ROUND(@Ky_nay_nt,@Round_nt)--,
			--luy_ke = ROUND(@Luy_ke,@Round), luy_ke_nt = ROUND(@Luy_ke_nt,@Round_nt),
			--lk_kt = ROUND(@Lk_kt,@Round), lk_kt_nt = ROUND(@Lk_kt_nt,@Round_nt)
		WHERE No = @No
END 







  











GO
 CREATE PROCEDURE [dbo].[GltcdT];4
	@Ky INT,
	@Luyke INT
AS
BEGIN
	DECLARE @Ngay_ct1 as udt_ngay_ct, @Ngay_ct2 as udt_ngay_ct
	
	SELECT @Ngay_ct1 = Ngay_ct1, @Ngay_ct2 = Ngay_ct2
		FROM #ListNgay
	
	UPDATE #GltcdT SET ky_truoc = 0, ky_truocnt = 0,
		ky_nay = 0, ky_nay_nt = 0--,
		--luy_ke = 0, luy_ke_nt = 0,
		--lk_kt = 0, lk_kt_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,
		@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,@Dau VARCHAR(255)
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #GltcdT
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@Tk_no = tk_no, @Tk_co = tk_co,
			@Dau = dau
		FROM #GltcdT
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		PRINT N'Chỉ tiêu' + STR(@No)
		--SELECT @No No, @Cach_tinh Cach_tinh, @Tk_no Tk_no, @Tk_co Tk_co
		EXEC dbo.GltcdT;2 @No, @Tk_no, @tk_co, @Dau, @Luyke,
			@Ngay_ct1, @Ngay_ct2
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	EXEC dbo.GltcdT;60 60, '60',@Ky
	--EXEC dbo.GltcdT;70 99, '70'
	
	----#BRW#
	--SELECT * FROM #GltcdT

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
		FROM #GltcdT
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		
		SELECT @Ky_truoc = 0, @Ky_truocnt = 0, @Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.GltcdT;3 @No, @Ma_so, @Cach_tinh,
			@Ky_truoc OUTPUT, @Ky_truocnt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	UPDATE #GltcdT SET ky_truoc = NULL, 
		ky_nay = NULL, 
		luy_ke = NULL, 
		ky_truocnt = NULL, 
		ky_nay_nt = NULL, 
		luy_ke_nt = NULL, 
		lk_kt = NULL, 
		lk_kt_nt = NULL
	WHERE RTRIM(ma_so) = ''

	INSERT INTO #Xoay(ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt )
		SELECT @Ky, No, ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, lk_kt, lk_kt_nt 
			FROM #GltcdT
END

-- ================= Tính các chỉ tiêu lấy số dư tài khoản


  











GO
 CREATE PROCEDURE [dbo].[GltcdT];60
	@Stt INT, 
	@Ma_so udt_para_ma_dm,
	@Ky INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Ngay_ct1 as udt_ngay_ct, @Ngay_ct2 as udt_ngay_ct,
		@Tk60 VARCHAR(255),@Ma_dvcs udt_para_ma_dm
	
	SELECT @Ngay_ct1 = Ngay_ct1, @Ngay_ct2 = Ngay_ct2,
			@Tk60 = Tk60, @Ma_dvcs = Ma_dvcs
		FROM #ListNgay

	
	DECLARE @Cmd NVARCHAR(4000), @Advance VARCHAR(8000)
	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt
	
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
	
	SET @Advance = 'dbo.InList(tk, ' + '''' + @Tk60 + '''' + ', '','') = 1'
	SET @Advance = @Advance + ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	PRINT @Advance

	--Kỳ này	
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	SELECT @Ky_nay = ROUND(SUM(no_dk - co_dk),@Round),
			@Ky_nay_nt = ROUND(SUM(no_dk_nt - co_dk_nt),@Round_nt)
	FROM #dk

	DELETE FROM #dk

	IF EXISTS(SELECT 1 FROM #GltcdT WHERE ma_so = '60')
	BEGIN
		--154741792 yêu cầu update tổng cộng giống cột đầu tiên
		UPDATE #GltcdT SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = CASE WHEN @Ky = 1 THEN @Ky_nay ELSE luy_ke END, luy_ke_nt = CASE WHEN @Ky = 1 THEN  @Ky_nay_nt ELSE luy_ke_nt END,
			lk_kt = CASE WHEN @Ky = 1 THEN @Ky_truoc ELSE lk_kt END, lk_kt_nt = CASE WHEN @Ky = 1 THEN @Ky_truocnt ELSE lk_kt_nt END
			WHERE ma_so = '60'
		--select * from #GltcdT WHERE ma_so = '60'
	END
	ELSE
	BEGIN
		INSERT INTO #GltcdT (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, 
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(@Stt, 1, 1, @Ma_so, N'Tiền và tương đương tiền đầu kỳ', '',
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt,
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt)
	END

END





-- ================= Tính các chỉ tiêu lấy số dư tài khoản


  











GO
 CREATE PROCEDURE [dbo].[GltcdT];70
	@Stt INT, 
	@Ma_so udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Ngay_ct1 as udt_ngay_ct, @Ngay_ct2 as udt_ngay_ct,
		@Tk60 VARCHAR(255),@Ma_dvcs udt_para_ma_dm
	
	SELECT @Ngay_ct1 = Ngay_ct1, @Ngay_ct2 = Ngay_ct2,
			@Tk60 = Tk60, @Ma_dvcs = Ma_dvcs
		FROM #ListNgay
	
	----#BRW#
	--SELECT * FROM #ListNgay
	
	DECLARE @Cmd NVARCHAR(4000), @Advance VARCHAR(8000)
	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt
	
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
	
	SET @Advance = 'dbo.InList(tk, ' + '''' + @Tk60 + '''' + ', '','') = 1'
	SET @Advance = @Advance + ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	PRINT @Advance

	--Kỳ này	
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	SELECT @Ky_nay = SUM(no_dk - co_dk),
			@Ky_nay_nt = SUM(no_dk_nt - co_dk_nt)
	FROM #dk

	----#BRW#
	--SELECT @Ky_nay, @Ky_nay_nt
	--FROM #dk

	DELETE FROM #dk

	IF EXISTS(SELECT 1 FROM #GltcdT WHERE ma_so = '70')
	BEGIN
		UPDATE #GltcdT SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Ky_nay, luy_ke_nt = @Ky_nay_nt,
			lk_kt = @Ky_truoc, lk_kt_nt = @Ky_truocnt
			WHERE ma_so = '70'
	END
	ELSE
	BEGIN
		INSERT INTO #GltcdT (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, th_minh,
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(@Stt, 1, 1, @Ma_so, N'Tiền và tương đương tiền cuối kỳ (70=50+60+61)', '', 'VII.34',
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt,
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt)
	END
END



-- ================= Lấy các tài khoản khác


  











GO
 CREATE PROCEDURE [dbo].[GltcdT];90
	@Tk VARCHAR(MAX),
	@Type CHAR(2),
	@Result VARCHAR(MAX) OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
	INTO #Khac
	FROM #GltcdT
	WHERE 1 = 0

	IF @Type = 'CO'
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #GltcdT
			WHERE tk_co != '#' AND RTRIM(tk_no) != '' and kind = '2'
	ELSE
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #GltcdT
			WHERE tk_no != '#' AND RTRIM(tk_co) != '' and kind = '2'
		
	--Tính theo số dư tài khoản
	DECLARE @Tk_no VARCHAR(MAX),@Tk_co VARCHAR(MAX),@Tk_du VARCHAR(MAX),@Tk_khac VARCHAR(MAX),
		@Tk_out VARCHAR(MAX)
	SET @Tk_out = ''
	
	DECLARE @IsCount INT, @Num INT, @NumCount INT
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #GltcdT
	SET @Count = ISNULL(@Count, 0)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN
		SELECT @Tk_no = tk_no, @Tk_co = tk_co
		FROM #Khac
		WHERE No = @No
		
		SET @IsCount = 0
		IF @Type = 'CO'
		BEGIN
			SET @Tk_du = @Tk_no
			SET @Tk_khac = @Tk_co
		END
		ELSE
		BEGIN
			SET @Tk_du = @Tk_co
			SET @Tk_khac = @Tk_no
		END
	
		SET @NumCount = dbo.GetWordCount(@Tk, ',')
		SET @Num = 1
		WHILE @Num <= @NumCount
		BEGIN
			IF dbo.InList(dbo.GetWordNum(@Tk, @Num, ','), @Tk_du, ',') = 1
				SET @IsCount = @IsCount + 1
			
			SET @Num = @Num + 1
		END
		
		IF @IsCount = @NumCount
			SET @Tk_out = @Tk_out + ',' + @Tk_khac
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	SET @Result =  @Tk + @Tk_out --SUBSTRING(@Tk_out, 2, LEN(@Tk_out))
END





