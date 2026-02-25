IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD48GLTCTM07' AND type = 'P')
 DROP PROCEDURE [QD48GLTCTM07]

GO

CREATE PROCEDURE [dbo].[QD48GLTCTM07]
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

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 2
	
	UPDATE #Cal SET Tien0 = 0, Tien_nt0 = 0,
					Tien = 0, Tien_nt = 0,
					tk = ISNULL(tk, ''), tk_du = ISNULL(tk_du, '')
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2), @Tien0 NUMERIC(16, 2), @Tien_nt0 NUMERIC(16, 2)'
	
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien = 0' +
					CHAR(13) + 'SET @Tien_nt = 0' + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien0 = 0' +
					CHAR(13) + 'SET @Tien_nt0 = 0' + CHAR(13) + CHAR(13) + 
			CASE WHEN LEFT(loai, 2) = 'DK' 
				THEN 'SELECT @Tien = SUM(no_dk - co_dk), @Tien_nt = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 
					'SELECT @Tien0 = SUM(no_dk - co_dk), @Tien_nt0 = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk0' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien = ABS(@Tien)' +
					CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'+
					CHAR(13) + 'SET @Tien0 = ABS(@Tien0)' +
					CHAR(13) + 'SET @Tien_nt0 = ABS(@Tien_nt0)'
			WHEN LEFT(loai, 2) = 'CK' 
				THEN 'SELECT @Tien = SUM(Du_no00 - Du_co00), @Tien_nt = SUM(Du_no_nt00 - Du_co_nt00) FROM #TmCktk' +
					' WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
					CHAR(13) +
					'SELECT @Tien0 = SUM(Du_no00 - Du_co00), @Tien_nt0 = SUM(Du_no_nt00 - Du_co_nt00) FROM #TmCktk0' +
					' WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien0 = ABS(@Tien0)' +
					CHAR(13) + 'SET @Tien_nt0 = ABS(@Tien_nt0)'
		WHEN loai = 'PSNO' THEN
			'SELECT @Tien = SUM(ps_no), @Tien_nt = SUM(ps_no_nt) FROM #TmCt00Tmp WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' +
			CHAR(13) +
			'SELECT @Tien0 = SUM(ps_no), @Tien_nt0 = SUM(ps_no_nt) FROM #TmCt00Tmp0 WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1'
		WHEN loai = 'PSCO' THEN
			'SELECT @Tien = SUM(ps_co), @Tien_nt = SUM(ps_co_nt) FROM #TmCt00Tmp WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' +
			CHAR(13) +
			'SELECT @Tien0 = SUM(ps_co), @Tien_nt0 = SUM(ps_co_nt) FROM #TmCt00Tmp0 WHERE tk LIKE '''  + RTRIM(tk) + '%''' +
						' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1'
			ELSE
				''
			END +
			CHAR(13) + CASE WHEN lay_am = 0 THEN '' 
				ELSE 
					'SET @Tien = - @Tien' + CHAR(13) +
					'SET @Tien_nt = - @Tien_nt' + CHAR(13) +
					'SET @Tien0 = - @Tien0' + CHAR(13) +
					'SET @Tien_nt0 = - @Tien_nt0'
				END +
			CHAR(13) + 'UPDATE #Cal SET Tien = @Tien, Tien_nt = @Tien_nt,' +
						'Tien0 = @Tien0, Tien_nt0 = @Tien_nt0' +
						' WHERE ma_so = ''' + RTRIM(ma_so) + ''''
	FROM #Cal
	
	PRINT @Cmd
	EXEC(@Cmd)
	
	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 2

	DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	INSERT INTO #Cal
		SELECT 0, * FROM #PageOld

	DECLARE @Ma_so VARCHAR(50), @Tk VARCHAR(50), @Cach_tinh VARCHAR(255)
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)
	
	DECLARE @No BIGINT, @Count BIGINT

	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal
	
	UPDATE #Cal SET Tien0 = ISNULL(Tien0, 0), Tien_nt0 = ISNULL(Tien_nt0, 0),
					Tien = ISNULL(Tien, 0), Tien_nt = ISNULL(Tien_nt, 0)
		
	DECLARE @Tien0 NUMERIC(16, 2), @Tien_nt0 NUMERIC(16, 2), 	@Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Tien0 = Tien0, @Tien_nt0 = Tien_nt0,
			@Tien = Tien, @Tien_nt = Tien_nt
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		SELECT @Tien0 = 0, @Tien_nt0 = 0,
			@Tien = 0, @Tien_nt = 0
		
		EXEC dbo.QD48GLTCTM07;3 @No, @Ma_so, @Cach_tinh,
			@Tien0 OUTPUT, @Tien_nt0 OUTPUT, 
			@Tien OUTPUT, @Tien_nt OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = Tien0 + Tien + tien_03 + tien_04 + tien_05 + tien_06 + tien_07 
		
	IF NOT EXISTS(SELECT noi_dung FROM #Cal WHERE kind = 3)
		INSERT INTO #Cal(page, ma_so, noi_dung, kind) VALUES('P07', 'NOIDUNG', '', 3)
	

	SELECT * FROM #Cal ORDER BY ma_so

END




GO
 CREATE PROCEDURE [dbo].[QD48GLTCTM07];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Tien0 udt_tien OUTPUT,@Tien_nt0 udt_tien_nt OUTPUT, 
	@Tien udt_tien OUTPUT,@Tien_nt udt_tien_nt OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien01 udt_tien,@Tien_nt01 udt_tien_nt, 
			@Tien1 udt_tien,@Tien_nt1 udt_tien_nt


	SELECT @Tien01 = 0, @Tien_nt01 = 0,
			@Tien1 = 0, @Tien_nt1 = 0
	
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
		SELECT @Code = RTRIM(code), @Operator = Operator
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Tien01 = Tien0, @Tien_nt01 = Tien_nt0,
			@Tien1 = Tien, @Tien_nt1 = Tien_nt
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Tien0 = @Tien0 + @Tien01, @Tien_nt0 = @Tien_nt0 + @Tien_nt01,
						@Tien = @Tien + @Tien1, @Tien_nt = @Tien_nt + @Tien_nt1
			ELSE
				SELECT @Tien0 = @Tien0 - @Tien01, @Tien_nt0 = @Tien_nt0 - @Tien_nt01,
						@Tien = @Tien - @Tien1, @Tien_nt = @Tien_nt - @Tien_nt1
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @Tien01 = 0, @Tien_nt01 = 0,
			@Tien1 = 0, @Tien_nt1 = 0
		
		EXEC dbo.QD48GLTCTM07;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien01 OUTPUT, @Tien_nt01 OUTPUT, 
			@Tien1 OUTPUT, @Tien_nt1 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Tien0 = @Tien0 + @Tien01, @Tien_nt0 = @Tien_nt0 + @Tien_nt01,
						@Tien = @Tien + @Tien1, @Tien_nt = @Tien_nt + @Tien_nt1
			ELSE
				SELECT @Tien0 = @Tien0 - @Tien01, @Tien_nt0 = @Tien_nt0 - @Tien_nt01,
						@Tien = @Tien - @Tien1, @Tien_nt = @Tien_nt - @Tien_nt1
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Cal SET Tien0 = @Tien0, Tien_nt0 = @Tien_nt0,
						Tien = @Tien, Tien_nt = @Tien_nt
		WHERE No = @No
END 



