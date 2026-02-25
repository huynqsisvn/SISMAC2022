IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD48GLTCTM06' AND type = 'P')
 DROP PROCEDURE [QD48GLTCTM06]

GO
 CREATE PROCEDURE [dbo].[QD48GLTCTM06]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50)
AS
BEGIN
	SELECT * 
	INTO #Mau
	FROM Qd48GltctmMau WHERE mau = '' AND page = @Page

	SELECT * 
	INTO #PageOld
	FROM Qd48GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By ma_so) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 2
	
	UPDATE #Cal SET dau_ky = 0, dau_ky_nt = 0,
					ps_tang = 0, ps_tang_nt = 0,
					ps_giam = 0, ps_giam_nt = 0,
					cuoi_ky = 0, cuoi_ky_nt = 0
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Dau_ky NUMERIC(16, 2), @Dau_ky_nt NUMERIC(16, 2),'
	SET @Cmd = @Cmd + '@Cuoi_ky NUMERIC(16, 2), @Cuoi_ky_nt NUMERIC(16, 2),'
	SET @Cmd = @Cmd + '@Ps_tang NUMERIC(16, 2), @Ps_tang_nt NUMERIC(16, 2),'
	SET @Cmd = @Cmd + '@Ps_giam NUMERIC(16, 2), @Ps_giam_nt NUMERIC(16, 2)'
	
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Dau_ky = 0' +
					CHAR(13) + 'SET @Dau_ky_nt = 0' +
					CHAR(13) + 'SET @Cuoi_ky = 0' +
					CHAR(13) + 'SET @Cuoi_ky_nt = 0' +
					CHAR(13) + 'SET @Ps_tang = 0' +
					CHAR(13) + 'SET @Ps_tang_nt = 0' +
					CHAR(13) + 'SET @Ps_giam = 0' +
					CHAR(13) + 'SET @Ps_giam_nt = 0' + CHAR(13) + CHAR(13) + 
		CASE WHEN loai = 'PSNO' THEN
			'SELECT @Dau_ky = SUM(no_dk - co_dk), @Dau_ky_nt = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk' +
					' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' + CHAR(13) + 
			'SELECT @Cuoi_ky = SUM(Du_no00 - Du_co00), @Cuoi_ky_nt = SUM(Du_no_nt00 - Du_co_nt00) FROM #TmCktk' +
					' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' + CHAR(13) + 
			'SELECT @Ps_tang = SUM(ps_no), @Ps_tang_nt = SUM(ps_no_nt), @Ps_giam = SUM(ps_co), @Ps_giam_nt = SUM(ps_co_nt) FROM #TmCt00Tmp ' +
					CHAR(13) + ' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' +
					CASE WHEN tk_du = '' THEN '' ELSE
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' 
					END
		WHEN loai = 'PSCO' THEN
			'SELECT @Dau_ky = SUM(co_dk - no_dk), @Dau_ky_nt = SUM(co_dk_nt - no_dk_nt) FROM #Tmdktk' +
					' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' + CHAR(13) + 
			'SELECT @Cuoi_ky = SUM(Du_co00 - Du_no00), @Cuoi_ky_nt = SUM(Du_co_nt00 - Du_no_nt00) FROM #TmCktk' +
					' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' + CHAR(13) + 
			'SELECT @Ps_tang = SUM(ps_co), @Ps_tang_nt = SUM(ps_co_nt), @Ps_giam = SUM(ps_no), @Ps_giam_nt = SUM(ps_no_nt) FROM #TmCt00Tmp ' +
					CHAR(13) + ' WHERE tk LIKE ''' +  RTRIM(tk) + '%''' +
					CASE WHEN tk_du = '' THEN '' ELSE
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' 
					END
			ELSE
				''
			END +
			CHAR(13) + CHAR(13) + 
			'UPDATE #Cal SET dau_ky = ISNULL(@Dau_ky, 0), Dau_ky_nt = ISNULL(@Dau_ky_nt, 0),' +
						'cuoi_ky = ISNULL(@Cuoi_ky, 0), Cuoi_ky_nt = ISNULL(@Cuoi_ky_nt, 0),' +
						'ps_tang = ISNULL(@Ps_tang, 0), Ps_tang_nt = ISNULL(@Ps_tang_nt, 0),' +
						'ps_giam = ISNULL(@Ps_giam, 0), Ps_giam_nt = ISNULL(@Ps_giam_nt, 0)' +
						' WHERE ma_so = ''' + RTRIM(ma_so) + ''''
	FROM #Cal
	
	PRINT @Cmd
	EXEC(@Cmd)
	
	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 2

	DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	INSERT INTO #Cal
		SELECT 0, * FROM #PageOld

	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)
	
	DECLARE @No BIGINT, @Count BIGINT

	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal
	
			
	UPDATE #Cal SET dau_ky = ISNULL(dau_ky, 0), dau_ky_nt = ISNULL(dau_ky_nt, 0),
				ps_tang = ISNULL(ps_tang, 0), ps_tang_nt = ISNULL(ps_tang_nt, 0),
				ps_giam = ISNULL(ps_giam, 0), ps_giam_nt = ISNULL(ps_giam_nt, 0),
				cuoi_ky = ISNULL(cuoi_ky, 0), cuoi_ky_nt = ISNULL(cuoi_ky_nt, 0)
		
	--UPDATE #Cal SET dau_ky = - dau_ky, dau_ky_nt = - dau_ky_nt,
	--				cuoi_ky = - cuoi_ky, cuoi_ky_nt = - cuoi_ky_nt
	--	WHERE loai = 'PSCO'

		
	DECLARE @dau_ky udt_tien,@dau_ky_nt udt_tien_nt, 
	@ps_tang udt_tien,@ps_tang_nt udt_tien_nt, 
	@ps_giam udt_tien,@ps_giam_nt udt_tien_nt, 
	@cuoi_ky udt_tien,@cuoi_ky_nt udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@dau_ky = dau_ky, @dau_ky_nt = dau_ky_nt,
			@ps_tang = ps_tang, @ps_tang_nt = ps_tang_nt,
			@ps_giam = ps_giam, @ps_giam_nt = ps_giam_nt,
			@cuoi_ky = cuoi_ky, @cuoi_ky_nt = cuoi_ky_nt
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		SELECT @dau_ky = 0, @dau_ky_nt = 0,
			@ps_tang = 0, @ps_tang_nt = 0,
			@ps_giam = 0, @ps_giam_nt = 0,
			@cuoi_ky = 0, @cuoi_ky_nt = 0
		
		EXEC dbo.QD48GLTCTM06;3 @No, @Ma_so, @Cach_tinh,
			@dau_ky OUTPUT, @dau_ky_nt OUTPUT, 
			@ps_tang OUTPUT, @ps_tang_nt OUTPUT, 
			@ps_giam OUTPUT, @ps_giam_nt OUTPUT, 
			@cuoi_ky OUTPUT, @cuoi_ky_nt OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = dau_ky + ps_tang + ps_giam + cuoi_ky
	
	IF NOT EXISTS(SELECT noi_dung FROM #Cal WHERE kind = 3)
		INSERT INTO #Cal(page, ma_so, noi_dung, kind) VALUES('P06', 'NOIDUNG', '', 3)
	
	
	SELECT * FROM #Cal ORDER BY ma_so

END
















-- ================= Tính các chỉ tiêu theo công thức


GO
 CREATE PROCEDURE [dbo].[QD48GLTCTM06];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@dau_ky udt_tien OUTPUT,@dau_ky_nt udt_tien_nt OUTPUT, 
	@ps_tang udt_tien OUTPUT,@ps_tang_nt udt_tien_nt OUTPUT, 
	@ps_giam udt_tien OUTPUT,@ps_giam_nt udt_tien_nt OUTPUT, 
	@cuoi_ky udt_tien OUTPUT,@cuoi_ky_nt udt_tien_nt OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @dau_ky1 udt_tien,@dau_ky_nt1 udt_tien_nt, 
			@ps_tang1 udt_tien, @ps_tang_nt1 udt_tien_nt, 
			@ps_giam1 udt_tien, @ps_giam_nt1 udt_tien_nt, 
			@cuoi_ky1 udt_tien, @cuoi_ky_nt1 udt_tien_nt


	SELECT @dau_ky1 = 0, @dau_ky_nt1 = 0,
			@ps_tang1 = 0, @ps_tang_nt1 = 0,
			@ps_giam1 = 0, @ps_giam_nt1 = 0,
			@cuoi_ky1 = 0, @cuoi_ky_nt1 = 0
	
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
			@dau_ky1 = dau_ky, @dau_ky_nt1 = dau_ky_nt,
			@ps_tang1 = ps_tang, @ps_tang_nt1 = ps_tang_nt,
			@ps_giam1 = ps_giam, @ps_giam_nt1 = ps_giam_nt,
			@cuoi_ky1 = cuoi_ky, @cuoi_ky_nt1 = cuoi_ky_nt
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @dau_ky = @dau_ky + @dau_ky1, @dau_ky_nt = @dau_ky_nt + @dau_ky_nt1,
						@ps_tang = @ps_tang + @ps_tang1, @ps_tang_nt = @ps_tang_nt + @ps_tang_nt1,
						@ps_giam= @ps_giam + @ps_giam1, @ps_giam_nt = @ps_giam_nt + @ps_giam_nt1,
						@cuoi_ky = @cuoi_ky + @cuoi_ky1, @cuoi_ky_nt = @cuoi_ky_nt + @cuoi_ky_nt1
			ELSE
				SELECT @dau_ky = @dau_ky - @dau_ky1, @dau_ky_nt = @dau_ky_nt - @dau_ky_nt1,
						@ps_tang = @ps_tang - @ps_tang1, @ps_tang_nt = @ps_tang_nt - @ps_tang_nt1,
						@ps_giam= @ps_giam - @ps_giam1, @ps_giam_nt = @ps_giam_nt - @ps_giam_nt1,
						@cuoi_ky = @cuoi_ky - @cuoi_ky1, @cuoi_ky_nt = @cuoi_ky_nt - @cuoi_ky_nt1
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @dau_ky1 = 0, @dau_ky_nt1 = 0,
			@ps_tang1 = 0, @ps_tang_nt1 = 0,
			@ps_giam1 = 0, @ps_giam_nt1 = 0,
			@cuoi_ky1 = 0, @cuoi_ky_nt1 = 0
		
		EXEC dbo.QD48GLTCTM06;3 @No1, @Ma_so1, @Cong_thuc1,
			@dau_ky1 OUTPUT, @dau_ky_nt1 OUTPUT, 
			@ps_tang1 OUTPUT, @ps_tang_nt1 OUTPUT, 
			@ps_giam1 OUTPUT, @ps_giam_nt1 OUTPUT, 
			@cuoi_ky1 OUTPUT, @cuoi_ky_nt1 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @dau_ky = @dau_ky + @dau_ky1, @dau_ky_nt = @dau_ky_nt + @dau_ky_nt1,
						@ps_tang = @ps_tang + @ps_tang1, @ps_tang_nt = @ps_tang_nt + @ps_tang_nt1,
						@ps_giam= @ps_giam + @ps_giam1, @ps_giam_nt = @ps_giam_nt + @ps_giam_nt1,
						@cuoi_ky = @cuoi_ky + @cuoi_ky1, @cuoi_ky_nt = @cuoi_ky_nt + @cuoi_ky_nt1
			ELSE
				SELECT @dau_ky = @dau_ky - @dau_ky1, @dau_ky_nt = @dau_ky_nt - @dau_ky_nt1,
						@ps_tang = @ps_tang - @ps_tang1, @ps_tang_nt = @ps_tang_nt - @ps_tang_nt1,
						@ps_giam= @ps_giam - @ps_giam1, @ps_giam_nt = @ps_giam_nt - @ps_giam_nt1,
						@cuoi_ky = @cuoi_ky - @cuoi_ky1, @cuoi_ky_nt = @cuoi_ky_nt - @cuoi_ky_nt1

		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Cal SET dau_ky = @dau_ky, dau_ky_nt = @dau_ky_nt,
						ps_tang = @ps_tang, ps_tang_nt = @ps_tang_nt,
						ps_giam = @ps_giam, ps_giam_nt = @ps_giam_nt,
						cuoi_ky = @cuoi_ky, cuoi_ky_nt = @cuoi_ky_nt
		WHERE No = @No
END 


