IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD15GLTCTM17' AND type = 'P')
 DROP PROCEDURE [QD15GLTCTM17]

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM17]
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
	FROM Qd15GltctmMau WHERE mau = '' AND page = @Page

	SELECT * 
	INTO #PageOld
	FROM Qd15GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 2
	
	UPDATE #Cal SET Tien = 0, Tien_nt = 0,
					Tien0 = 0, Tien_nt0 = 0
	

	SELECT ma_so, nam_nay, nam_truoc, nam_nay as nam_nay_nt, nam_truoc as nam_truoc_nt  
	INTO #TmGltcc
	FROM Qd15GltctmMau
	WHERE 1 = 0
	
	EXEC dbo.Gltcc @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Ma_dvcs, 0, 'GLTCC', '', 'INSERT INTO #TmGltcc(ma_so, nam_nay, nam_truoc, nam_nay_nt, nam_truoc_nt)'
	
	
	SELECT ma_so, tien0, tien, tien_nt0, tien_nt 
	INTO #TmGltcb
	FROM Qd15GltctmMau
	WHERE 1 = 0;

	SELECT ma_so, tien0, tien, tien_nt0, tien_nt 
	INTO #TmGltcb0
	FROM Qd15GltctmMau
	WHERE 1 = 0;
	
	Exec [dbo].[Gltcb] @Ngay_ct2, @Ma_dvcs, 0, 'GLTCB', '', 'INSERT INTO #TmGltcb(ma_so, tien0, tien, tien_nt0, tien_nt)';
	Exec [dbo].[Gltcb] @Ngay_ct4, @Ma_dvcs, 0, 'GLTCB', '', 'INSERT INTO #TmGltcb0(ma_so, tien0, tien, tien_nt0, tien_nt)'

	UPDATE #Cal SET tien_cdkt1 = b.tien
		FROM #Cal a JOIN #TmGltcb b ON a.ma_cdkt1 = b.ma_so
	UPDATE #Cal SET tien_cdkt2 = b.tien
		FROM #Cal a JOIN #TmGltcb b ON a.ma_cdkt2 = b.ma_so

	UPDATE #Cal SET tien_kqkd1 = b.nam_nay
		FROM #Cal a JOIN #TmGltcc b ON a.ma_kqkd1 = b.ma_so
	UPDATE #Cal SET tien_kqkd2 = b.nam_nay
		FROM #Cal a JOIN #TmGltcc b ON a.ma_kqkd2 = b.ma_so
	
	
		
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = ''
	SELECT @Cmd = @Cmd + CHAR(13) +
			' UPDATE #Cal SET nam_nay = ' + RTRIM(cach_tinh) + 
			' WHERE ma_so = ''' + RTRIM(ma_so) + '''' +
			' AND ' + dbo.GetWordNum(cach_tinh, 2, '/') + ' != 0'
	FROM #Cal 
	WHERE Cach_tinh != ''
	
	PRINT @Cmd
	EXEC (@Cmd)
	
	UPDATE #Cal SET tien_cdkt1 = b.tien
		FROM #Cal a JOIN #TmGltcb0 b ON a.ma_cdkt1 = b.ma_so
	UPDATE #Cal SET tien_cdkt2 = b.tien
		FROM #Cal a JOIN #TmGltcb0 b ON a.ma_cdkt2 = b.ma_so

	UPDATE #Cal SET tien_kqkd1 = b.nam_truoc
		FROM #Cal a JOIN #TmGltcc b ON a.ma_kqkd1 = b.ma_so
	UPDATE #Cal SET tien_kqkd2 = b.nam_truoc
		FROM #Cal a JOIN #TmGltcc b ON a.ma_kqkd2 = b.ma_so
	
	
		
	SET @Cmd = ''
	SELECT @Cmd = @Cmd + CHAR(13) +
			' UPDATE #Cal SET nam_truoc = ' + RTRIM(cach_tinh) + 
			' WHERE ma_so = ''' + RTRIM(ma_so) + '''' +
			' AND ' + dbo.GetWordNum(cach_tinh, 2, '/') + ' != 0'
	FROM #Cal 
	WHERE Cach_tinh != ''
	
	PRINT @Cmd
	EXEC (@Cmd)
	
	
	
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
	
	
		
	DECLARE @Tien udt_tien,@Tien_nt udt_tien_nt, 
			@Tien0 udt_tien,@Tien_nt0 udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Tien = Tien, @Tien_nt = Tien_nt,
			@Tien0 = Tien0, @Tien_nt0 = Tien_nt0
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		SELECT @Tien = 0, @Tien_nt = 0,
			@Tien0 = 0, @Tien_nt0 = 0
		
		EXEC dbo.QD15GLTCTM17;3 @No, @Ma_so, @Cach_tinh,
			@Tien OUTPUT, @Tien_nt OUTPUT, 
			@Tien0 OUTPUT, @Tien_nt0 OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = Tien + Tien0
	
	IF NOT EXISTS(SELECT noi_dung FROM #Cal WHERE kind = 3)
		INSERT INTO #Cal(page, ma_so, noi_dung, kind) VALUES('P17', 'NOIDUNG', '', 3)
	
	
	SELECT * FROM #Cal ORDER BY ma_so

END








GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM17];2
	@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc
AS
BEGIN
	IF @Cong_thuc = ''
		RETURN
	IF dbo.GetWordCount(@Cong_thuc, '/') < 2
		RETURN
		
	DECLARE @Ma1 NVARCHAR(50), @Ma2 NVARCHAR(50)
	DECLARE @Tien1 udt_tien,@Tien2 udt_tien
	
	SET @Ma1 = dbo.GetWordNum(@Cong_thuc, 1, '/')
	SET @Ma2 = dbo.GetWordNum(@Cong_thuc, 2, '/')
	
	
END











-- ================= Tính các chỉ tiêu theo công thức

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM17];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Tien udt_tien OUTPUT,@Tien_nt udt_tien_nt OUTPUT, 
	@Tien0 udt_tien OUTPUT,@Tien_nt0 udt_tien_nt OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien1 udt_tien,@Tien_nt1 udt_tien_nt, 
			@Tien01 udt_tien,@Tien_nt01 udt_tien_nt


	SELECT @Tien1 = 0, @Tien_nt1 = 0,
			@Tien01 = 0, @Tien_nt01 = 0
	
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
		SELECT @Code = RTRIM(code)
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Tien1 = Tien, @Tien_nt1 = Tien_nt,
			@Tien01 = Tien0, @Tien_nt01 = Tien_nt0
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Tien = @Tien + @Tien1, @Tien_nt = @Tien_nt + @Tien_nt1,
						@Tien0 = @Tien0 + @Tien01, @Tien_nt0 = @Tien_nt0 + @Tien_nt01
			ELSE
				SELECT @Tien = @Tien - @Tien1, @Tien_nt = @Tien_nt - @Tien_nt1,
						@Tien0 = @Tien0 - @Tien01, @Tien_nt0 = @Tien_nt0 - @Tien_nt01
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @Tien1 = 0, @Tien_nt1 = 0,
			@Tien01 = 0, @Tien_nt01 = 0
		
		EXEC dbo.QD15GLTCTM17;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien1 OUTPUT, @Tien_nt1 OUTPUT, 
			@Tien01 OUTPUT, @Tien_nt01 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Tien = @Tien + @Tien1, @Tien_nt = @Tien_nt + @Tien_nt1,
						@Tien0 = @Tien0 + @Tien01, @Tien_nt0 = @Tien_nt0 + @Tien_nt01
			ELSE
				SELECT @Tien = @Tien - @Tien1, @Tien_nt = @Tien_nt - @Tien_nt1,
						@Tien0 = @Tien0 - @Tien01, @Tien_nt0 = @Tien_nt0 - @Tien_nt01

		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Cal SET Tien = @Tien, Tien_nt = @Tien_nt,
						Tien0 = @Tien0, Tien_nt0 = @Tien_nt0
		WHERE No = @No
END 


