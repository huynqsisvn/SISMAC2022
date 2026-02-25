IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltc3' AND type = 'P')
 DROP PROCEDURE [Gltc3]

GO
 CREATE PROCEDURE [dbo].[Gltc3]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@TkList udt_tk_list,
	@Mau udt_para_ma_dm,
	@Advance VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct,@Ngay_ky1 udt_ngay_ct
	DECLARE @Cmd NVARCHAR(4000), @LocDk NVARCHAR(4000)
	
	
	SELECT @Ngay_ky1 = ngay_ky1 FROM dmstt
	IF @Ngay_ky1 IS NULL
		SET @Ngay_ky1 = @StartDate

	SET @StartDate = dbo.GetStartDate(@Ngay_ct1);
	
	SELECT tk, Tk_du, Ngay_ct, 
		SUM(Ps_no) as Ps_no, SUM(Ps_no_nt) as Ps_no_nt,
		SUM(Ps_co) as Ps_co, SUM(ps_co_nt) as ps_co_nt
	INTO #Ct00Tmp
	FROM ct00
	WHERE (ngay_ct BETWEEN @StartDate AND @Ngay_ct2)
		AND ngay_ct >= @Ngay_ky1
		AND ma_dvcs LIKE @Ma_dvcs
	GROUP BY tk, tk_du, ngay_ct
					
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ' + @Advance

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk 0, @Ngay_ct1, @LocDk, 'INSERT INTO #dk(tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00 no_ck, du_co00 co_ck, 
		du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt
		INTO #ck 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk 1, @Ngay_ct2, @LocDk, 'INSERT INTO #ck(tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';

	----#BRW#
	--SELECT @Ma_dvcs Ma_dvcs, @Ngay0lk Ngay0lk, @Ngay_ct4 Ngay_ct4, @Ngay00 Ngay00, @Ngay_ct2 Ngay_ct2
	--SELECT '#Ct00Tmp', * FROM #Ct00Tmp
	--	WHERE ngay_ct BETWEEN @Ngay0lk AND @Ngay_ct4
	--		AND tk LIKE '911%' --ngay_ct = '20120402'
	--	ORDER BY ngay_ct, tk
	
		
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, cach_tinh0, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk, tk_du, 
		du_dau, du_dau_nt,
		ps_co, ps_co_nt, ps_no, ps_no_nt, 
		ps_co0, ps_co_nt0, ps_no0, ps_no_nt0, 
		du_cuoi, du_cuoi_nt
	INTO #Gltc3
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	
	UPDATE #Gltc3 SET du_dau = 0, du_dau_nt = 0,
		ps_no = 0, ps_no_nt = 0,
		ps_co = 0, ps_co_nt = 0,
		ps_no0 = 0, ps_no_nt0 = 0,
		ps_co0 = 0, ps_co_nt0 = 0,
		du_cuoi = 0, du_cuoi_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,
		@tk udt_para_ma_dm,@tk_du udt_para_ma_dm
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltc3
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@tk = tk, @tk_du = tk_du
		FROM #Gltc3
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@tk) = '' AND RTRIM(@tk_du) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		EXEC dbo.Gltc3;2 @No, 
			@Ngay_ky1, @StartDate, @Ngay_ct1, @Ngay_ct2, 
			@tk, @tk_du, 
			@TkList
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	DECLARE @du_dau udt_tien,@du_dau_nt udt_tien_nt, 
		@ps_no udt_tien,@ps_no_nt udt_tien_nt, 
		@ps_co udt_tien,@ps_co_nt udt_tien_nt, 
		@ps_no0 udt_tien,@ps_no_nt0 udt_tien_nt,
		@ps_co0 udt_tien,@ps_co_nt0 udt_tien_nt,
		@du_cuoi udt_tien,@du_cuoi_nt udt_tien_nt
	
	PRINT N'Tính theo công thức'
	PRINT N'Tổng số chỉ tiêu' + STR(@Count)
	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #Gltc3
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		
		SELECT @du_dau = 0, @du_dau_nt = 0, 
			@ps_no = 0, @ps_no_nt = 0,@ps_co = 0, @ps_co_nt = 0, 
			@ps_no0 = 0, @ps_no_nt0 = 0, @ps_co0 = 0, @ps_co_nt0 = 0,
			@du_cuoi = 0, @du_cuoi_nt = 0
		EXEC dbo.Gltc3;3 @No, @Ma_so, @Cach_tinh,
			@du_dau OUTPUT, @du_dau_nt OUTPUT, 
			@ps_no OUTPUT, @ps_no_nt OUTPUT,
			@ps_co OUTPUT, @ps_co_nt OUTPUT, 
			@ps_no0 OUTPUT, @ps_no_nt0 OUTPUT,
			@ps_co0 OUTPUT, @ps_co_nt0 OUTPUT,
			@du_cuoi OUTPUT, @du_cuoi_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	select * from #Gltc3 ORDER BY stt, ma_so
	
	--#BRW#
	SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END







-- ================= Tính các chỉ tiêu lấy số dư tài khoản

GO
 CREATE PROCEDURE [dbo].[Gltc3];2
	@No INT,
	@Ngay_ky1 udt_ngay_ct,
	@Ngay_ct0 udt_ngay_ct,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@TK udt_para_ma_dm,
	@Tk_du udt_para_ma_dm,
	@TkList udt_tk_list
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Du_dau udt_tien,@Du_dau_nt udt_tien_nt,
			@Ps_no udt_tien,@Ps_no_nt udt_tien_nt,
			@Ps_co udt_tien,@Ps_co_nt udt_tien_nt,
			@Ps_no0 udt_tien,@Ps_no_nt0 udt_tien_nt,
			@Ps_co0 udt_tien,@Ps_co_nt0 udt_tien_nt,
			@Du_cuoi udt_tien,@Du_cuoi_nt udt_tien_nt
	
	IF(@Tk_du = '')
	BEGIN
		SELECT @Du_dau = SUM(co_dk - no_dk), @Du_dau_nt = SUM(co_dk_nt - no_dk_nt)
			FROM #Dk
			WHERE tk LIKE RTRIM(@Tk) + '%'
			
		SELECT @Du_cuoi = SUM(co_ck - no_ck), @Du_cuoi_nt = SUM(co_ck_nt - no_ck_nt)
			FROM #Ck
			WHERE tk LIKE RTRIM(@Tk) + '%'
	END
	
	SELECT @Ps_co = SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_co ELSE 0 END),
			@Ps_co_nt = SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_co_nt ELSE 0 END),
			@Ps_co0 = SUM(ps_co), @Ps_co_nt0 = SUM(ps_co_nt)
		FROM #Ct00Tmp
		WHERE tk LIKE RTRIM(@Tk) + '%'
			AND tk_du LIKE RTRIM(@Tk_du) + '%'
	
	IF(@Tk_du = '')
		SELECT @Ps_no = SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_no ELSE 0 END),
				@Ps_no_nt = SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_no_nt ELSE 0 END),
				@Ps_no0 = SUM(ps_no), @Ps_no_nt0 = SUM(ps_no_nt)
			FROM #Ct00Tmp
			WHERE tk LIKE RTRIM(@Tk) + '%'
				AND dbo.InList(tk_du, @TkList, ',') = 1
		
	SELECT @Du_dau = ISNULL(@Du_dau, 0), @Du_dau_nt = ISNULL(@Du_dau_nt, 0),
			@Ps_no = ISNULL(@Ps_no, 0), @Ps_no_nt = ISNULL(@Ps_no_nt, 0),
			@Ps_co = ISNULL(@Ps_co, 0), @Ps_co_nt = ISNULL(@Ps_co_nt, 0),
			@Ps_no0 = ISNULL(@Ps_no0, 0), @Ps_no_nt0 = ISNULL(@Ps_no_nt0, 0),
			@Ps_co0 = ISNULL(@Ps_co0, 0), @Ps_co_nt0 = ISNULL(@Ps_co_nt0, 0),
			@Du_cuoi = ISNULL(@Du_cuoi, 0), @Du_cuoi_nt = ISNULL(@Du_cuoi_nt, 0)
	
	--#BRW#
	--SELECT @No, @du_dau, @du_dau_nt,
	--	@ps_co, @ps_co_nt, @ps_no, @ps_no_nt, 
	--	@ps_co0, @ps_co_nt0, @ps_no0, @ps_no_nt0, 
	--	@du_cuoi, @du_cuoi_nt
		
	UPDATE #Gltc3 SET du_dau = @du_dau, du_dau_nt = @du_dau_nt,
			ps_no = @ps_no, ps_no_nt = @ps_no_nt,
			ps_co = @ps_co, ps_co_nt = @ps_co_nt,
			ps_no0 = @ps_no0, ps_no_nt0 = @ps_no_nt0,
			ps_co0 = @ps_co0, ps_co_nt0 = @ps_co_nt0,
			du_cuoi = @du_cuoi, du_cuoi_nt = @du_cuoi_nt
		WHERE No = @No

END





-- ================= Tính các chỉ tiêu theo công thức

GO
 CREATE PROCEDURE [dbo].[Gltc3];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@du_dau udt_tien OUTPUT,@du_dau_nt udt_tien_nt OUTPUT, 
	@ps_no udt_tien OUTPUT,@ps_no_nt udt_tien_nt OUTPUT, 
	@ps_co udt_tien OUTPUT,@ps_co_nt udt_tien_nt OUTPUT, 
	@ps_no0 udt_tien OUTPUT,@ps_no_nt0 udt_tien_nt OUTPUT,
	@ps_co0 udt_tien OUTPUT,@ps_co_nt0 udt_tien_nt OUTPUT,
	@du_cuoi udt_tien OUTPUT,@du_cuoi_nt udt_tien_nt OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @du_dau1 udt_tien,@du_dau_nt1 udt_tien_nt, 
		@ps_no1 udt_tien,@ps_no_nt1 udt_tien_nt, 
		@ps_co1 udt_tien,@ps_co_nt1 udt_tien_nt, 
		@ps_no01 udt_tien,@ps_no_nt01 udt_tien_nt,
		@ps_co01 udt_tien,@ps_co_nt01 udt_tien_nt,
		@du_cuoi1 udt_tien,@du_cuoi_nt1 udt_tien_nt 

	SELECT @du_dau1 = 0, @du_dau_nt1 = 0, 
		@ps_no1 = 0, @ps_no_nt1 = 0,
		@ps_co1 = 0, @ps_co_nt1 = 0, 
		@ps_no01 = 0, @ps_no_nt01 = 0,
		@ps_co01 = 0, @ps_co_nt01 = 0,
		@du_cuoi1 = 0, @du_cuoi_nt1 = 0
	
	SELECT ROW_NUMBER() OVER(ORDER By items) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	DECLARE @Code udt_para_ma_dm, @Operator CHAR(1), @CurrentOperator CHAR(1)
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
			@du_dau1 = du_dau, @du_dau_nt1 = du_dau_nt, 
			@ps_no1 = ps_no, @ps_no_nt1 = ps_no_nt,
			@ps_co1 = ps_co, @ps_co_nt1 = ps_co_nt, 
			@ps_no01 = ps_no0, @ps_no_nt01 = ps_no_nt0,
			@ps_co01 = ps_co0, @ps_co_nt01 = ps_co_nt0,
			@du_cuoi1 = du_cuoi, @du_cuoi_nt1 = du_cuoi_nt
		FROM #Gltc3
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @du_dau = @du_dau + @du_dau1, 
					@du_dau_nt = @du_dau_nt + @du_dau_nt1, 
					@ps_no = @ps_no + @ps_no1, 
					@ps_no_nt = @ps_no_nt + @ps_no_nt1,
					@ps_co = @ps_co + @ps_co1, 
					@ps_co_nt = @ps_co_nt + @ps_co_nt1, 
					@ps_no0 = @ps_no0 + @ps_no01, 
					@ps_no_nt0 = @ps_no_nt0 + @ps_no_nt01,
					@ps_co0 = @ps_co0 + @ps_co01, 
					@ps_co_nt0 = @ps_co_nt0 + @ps_co_nt01,
					@du_cuoi = @du_cuoi + @du_cuoi1, 
					@du_cuoi_nt = @du_cuoi_nt + @du_cuoi_nt1
			ELSE
				SELECT @du_dau = @du_dau - @du_dau1, 
					@du_dau_nt = @du_dau_nt - @du_dau_nt1, 
					@ps_no = @ps_no - @ps_no1, 
					@ps_no_nt = @ps_no_nt - @ps_no_nt1,
					@ps_co = @ps_co - @ps_co1, 
					@ps_co_nt = @ps_co_nt - @ps_co_nt1, 
					@ps_no0 = @ps_no0 - @ps_no01, 
					@ps_no_nt0 = @ps_no_nt0 - @ps_no_nt01, 
					@ps_co0 = @ps_co0 - @ps_co01, 
					@ps_co_nt0 = @ps_co_nt0 - @ps_co_nt01,
					@du_cuoi = @du_cuoi - @du_cuoi1, 
					@du_cuoi_nt = @du_cuoi_nt - @du_cuoi_nt1
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

		SELECT @du_dau1 = 0, @du_dau_nt1 = 0, 
			@ps_no1 = 0, @ps_no_nt1 = 0,
			@ps_co1 = 0, @ps_co_nt1 = 0, 
			@ps_no01 = 0, @ps_no_nt01 = 0,
			@ps_co01 = 0, @ps_co_nt01 = 0,
			@du_cuoi1 = 0, @du_cuoi_nt1 = 0
		
		EXEC dbo.Gltc3;3 @No1, @Ma_so1, @Cong_thuc1,
			@du_dau1 OUTPUT, @du_dau_nt1 OUTPUT, 
			@ps_no1 OUTPUT, @ps_no_nt1 OUTPUT,
			@ps_co1 OUTPUT, @ps_co_nt1 OUTPUT, 
			@ps_no01 OUTPUT, @ps_no_nt01 OUTPUT,
			@ps_co01 OUTPUT, @ps_co_nt01 OUTPUT,
			@du_cuoi1 OUTPUT, @du_cuoi_nt1 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @du_dau = @du_dau + @du_dau1, 
					@du_dau_nt = @du_dau_nt + @du_dau_nt1, 
					@ps_no = @ps_no + @ps_no1, 
					@ps_no_nt = @ps_no_nt + @ps_no_nt1,
					@ps_co = @ps_co + @ps_co1, 
					@ps_co_nt = @ps_co_nt + @ps_co_nt1, 
					@ps_no0 = @ps_no0 + @ps_no01, 
					@ps_no_nt0 = @ps_no_nt0 + @ps_no_nt01,
					@ps_co0 = @ps_co0 + @ps_co01, 
					@ps_co_nt0 = @ps_co_nt0 + @ps_co_nt01,
					@du_cuoi = @du_cuoi + @du_cuoi1, 
					@du_cuoi_nt = @du_cuoi_nt + @du_cuoi_nt1
			ELSE
				SELECT @du_dau = @du_dau - @du_dau1, 
					@du_dau_nt = @du_dau_nt - @du_dau_nt1, 
					@ps_no = @ps_no - @ps_no1, 
					@ps_no_nt = @ps_no_nt - @ps_no_nt1,
					@ps_co = @ps_co - @ps_co1, 
					@ps_co_nt = @ps_co_nt - @ps_co_nt1, 
					@ps_no0 = @ps_no0 - @ps_no01, 
					@ps_no_nt0 = @ps_no_nt0 - @ps_no_nt01,
					@ps_co0 = @ps_co0 - @ps_co01, 
					@ps_co_nt0 = @ps_co_nt0 - @ps_co_nt01,
					@du_cuoi = @du_cuoi - @du_cuoi1, 
					@du_cuoi_nt = @du_cuoi_nt - @du_cuoi_nt1 
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@du_dau) + '/' + STR(@ps_no)

	UPDATE #Gltc3 SET du_dau = @du_dau, du_dau_nt = @du_dau_nt,
			ps_no = @ps_no, ps_no_nt = @ps_no_nt,
			ps_co = @ps_co, ps_co_nt = @ps_co_nt,
			ps_no0 = @ps_no0, ps_no_nt0 = @ps_no_nt0,
			ps_co0 = @ps_co0, ps_co_nt0 = @ps_co_nt0,
			du_cuoi = @du_cuoi, du_cuoi_nt = @du_cuoi_nt
		WHERE No = @No
END
