IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TT200GLTCTMTSCDHH' AND type = 'P')
 DROP PROCEDURE [TT200GLTCTMTSCDHH]

GO
 CREATE PROCEDURE [dbo].[TT200GLTCTMTSCDHH]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50),
	@computername VARCHAR(50)= '',
	@processid VARCHAR(50)= ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT * 
	INTO #Mau
	FROM TT200GltctmMau WHERE mau = @Mau AND page = @Page

	--SELECT * 
	--INTO #PageOld
	--FROM TT200GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 3
	
	UPDATE #Cal SET Tien_01 = 0, Tien_nt01 = 0,
					Tien_02 = 0, Tien_nt02 = 0,
					Tien_03 = 0, Tien_nt03 = 0,
					Tien_04 = 0, Tien_nt04 = 0,
					Tien_05 = 0, Tien_nt05 = 0,
					Tien_06 = 0, Tien_nt06 = 0,
					Tien_07 = 0, Tien_nt07 = 0

	CREATE TABLE #Numbers(Num INT)
	INSERT INTO #Numbers(Num) VALUES(1)
	INSERT INTO #Numbers(Num) VALUES(2)
	INSERT INTO #Numbers(Num) VALUES(3)
	INSERT INTO #Numbers(Num) VALUES(4)
	INSERT INTO #Numbers(Num) VALUES(5)
	INSERT INTO #Numbers(Num) VALUES(6)
--	INSERT INTO #Numbers(Num) VALUES(7)
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2)'
	--không dùng abs vì sai tien dư nợ, có
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien = 0' +
					CHAR(13) + 'SET @Tien_nt = 0' + CHAR(13) + CHAR(13) + 
			CASE WHEN loai = 'DKNO' 
				THEN 'SELECT @Tien = SUM(no_dn - co_dn), @Tien_nt = SUM(no_dn_nt - co_dn_nt) FROM tt200tmcktk' +
					' WHERE tk LIKE ''' + 
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
			WHEN loai = 'DKCO' 
				THEN 'SELECT @Tien = SUM(co_dn - no_dn), @Tien_nt = SUM(co_dn_nt - no_dn_nt) FROM tt200tmcktk' +
					' WHERE tk LIKE ''' + 
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
			WHEN loai = 'CKNO' 
				THEN 'SELECT @Tien = SUM(Du_no00 - Du_co00), @Tien_nt = SUM(Du_no_nt00 - Du_co_nt00) FROM tt200tmCktk' +
					' WHERE tk LIKE ''' + 
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
		WHEN loai = 'CKCO' 
				THEN 'SELECT @Tien = SUM(Du_co00 - Du_no00), @Tien_nt = SUM(Du_co_nt00 - Du_no_nt00) FROM tt200tmCktk' +
					' WHERE tk LIKE ''' + 
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
		WHEN loai = 'PSNO' THEN
			'SELECT @Tien = SUM(ps_no), @Tien_nt = SUM(ps_no_nt) FROM tt200tmCt00Tmp WHERE tk LIKE ''' +
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
						CASE WHEN Num = 1 THEN CASE WHEN tk_du_01 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_01) + ''', '','') = 1' END
							WHEN Num = 2 THEN CASE WHEN tk_du_02 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_02) + ''', '','') = 1' END
							WHEN Num = 3 THEN CASE WHEN tk_du_03 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_03) + ''', '','') = 1' END
							WHEN Num = 4 THEN CASE WHEN tk_du_04 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_04) + ''', '','') = 1' END
							WHEN Num = 5 THEN CASE WHEN tk_du_05 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_05) + ''', '','') = 1' END
							WHEN Num = 6 THEN CASE WHEN tk_du_06 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_06) + ''', '','') = 1' END
							ELSE CASE WHEN tk_du_07 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_07) + ''', '','') = 1' END 
							END + 
						CASE WHEN tk_giam_tru NOT LIKE '' THEN ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_giam_tru) + ''', '','') = 0' 
						ELSE '' END
		WHEN loai = 'PSCO' THEN
			'SELECT @Tien = SUM(ps_co), @Tien_nt = SUM(ps_co_nt) FROM tt200tmCt00Tmp WHERE tk LIKE ''' +
						CASE WHEN Num = 1 THEN RTRIM(tk_01)
							WHEN Num = 2 THEN RTRIM(tk_02)
							WHEN Num = 3 THEN RTRIM(tk_03)
							WHEN Num = 4 THEN RTRIM(tk_04)
							WHEN Num = 5 THEN RTRIM(tk_05)
							WHEN Num = 6 THEN RTRIM(tk_06)
							ELSE RTRIM(tk_07) END +
					'%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
						CASE WHEN Num = 1 THEN CASE WHEN tk_du_01 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_01) + ''', '','') = 1' END
							WHEN Num = 2 THEN CASE WHEN tk_du_02 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_02) + ''', '','') = 1' END
							WHEN Num = 3 THEN CASE WHEN tk_du_03 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_03) + ''', '','') = 1' END
							WHEN Num = 4 THEN CASE WHEN tk_du_04 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_04) + ''', '','') = 1' END
							WHEN Num = 5 THEN CASE WHEN tk_du_05 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_05) + ''', '','') = 1' END
							WHEN Num = 6 THEN CASE WHEN tk_du_06 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_06) + ''', '','') = 1' END
							ELSE CASE WHEN tk_du_07 = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du_07) + ''', '','') = 1' END 
							END + 
						CASE WHEN tk_giam_tru NOT LIKE '' THEN ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_giam_tru) + ''', '','') = 0'
						ELSE '' END
			ELSE
				''
			END +
			CHAR(13) + CASE WHEN lay_am = 0 THEN '' 
				ELSE 
					'SET @Tien = - @Tien' + CHAR(13) +
					'SET @Tien_nt = - @Tien_nt'
				END +
			CHAR(13) + 'UPDATE #Cal SET Tien_0' + LTRIM(Num) + ' = @Tien, Tien_nt0' + LTRIM(Num) + ' = @Tien_nt' +
						' WHERE ma_so = ''' + RTRIM(ma_so) + ''''
	FROM #Cal, #Numbers
	PRINT 'Get data'
	PRINT @Cmd
	EXEC(@Cmd)
	
	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 3
		
	
	--DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	--INSERT INTO #Cal
	--	SELECT 0, * FROM #PageOld

	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)
	
	DECLARE @No BIGINT, @Count BIGINT

	SET @No = 1
	--UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal
	
	
		
	DECLARE @Tien_01 udt_tien,@Tien_nt01 udt_tien_nt, 
	@Tien_02 udt_tien,@Tien_nt02 udt_tien_nt, 
	@Tien_03 udt_tien,@Tien_nt03 udt_tien_nt, 
	@Tien_04 udt_tien,@Tien_nt04 udt_tien_nt, 
	@Tien_05 udt_tien,@Tien_nt05 udt_tien_nt, 
	@Tien_06 udt_tien,@Tien_nt06 udt_tien_nt,
	@Tien_07 udt_tien,@Tien_nt07 udt_tien_nt 
	
	UPDATE #Cal SET tien_01 = ISNULL(tien_01, 0), tien_nt01 = ISNULL(tien_nt01, 0),
					tien_02 = ISNULL(tien_02, 0), tien_nt02 = ISNULL(tien_nt02, 0),
					tien_03 = ISNULL(tien_03, 0), tien_nt03 = ISNULL(tien_nt03, 0),
					tien_04 = ISNULL(tien_04, 0), tien_nt04 = ISNULL(tien_nt04, 0),
					tien_05 = ISNULL(tien_05, 0), tien_nt05 = ISNULL(tien_nt05, 0),
					tien_06 = ISNULL(tien_06, 0), tien_nt06 = ISNULL(tien_nt06, 0),
					tien_07 = ISNULL(tien_07, 0), tien_nt07 = ISNULL(tien_nt07, 0)
					

	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Tien_01 = tien_01, @Tien_nt01 = Tien_nt01,
			@Tien_02 = tien_02, @Tien_nt02 = Tien_nt02,
			@Tien_03 = tien_03, @Tien_nt03 = Tien_nt03,
			@Tien_04 = tien_04, @Tien_nt04 = Tien_nt04,
			@Tien_05 = tien_05, @Tien_nt05 = Tien_nt05,
			@Tien_06 = tien_06, @Tien_nt06 = Tien_nt06,
			@Tien_07 = tien_07, @Tien_nt07 = Tien_nt07
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END

		SELECT @Tien_01 = 0, @Tien_nt01 = 0,
			@Tien_02 = 0, @Tien_nt02 = 0,
			@Tien_03 = 0, @Tien_nt03 = 0,
			@Tien_04 = 0, @Tien_nt04 = 0,
			@Tien_05 = 0, @Tien_nt05 = 0,
			@Tien_06 = 0, @Tien_nt06 = 0,
			@Tien_07 = 0, @Tien_nt07 = 0
		
		EXEC dbo.TT200GLTCTMTSCDHH;3 @No, @Ma_so, @Cach_tinh,
			@Tien_01 OUTPUT, @Tien_nt01 OUTPUT, 
			@Tien_02 OUTPUT, @Tien_nt02 OUTPUT, 
			@Tien_03 OUTPUT, @Tien_nt03 OUTPUT, 
			@Tien_04 OUTPUT, @Tien_nt04 OUTPUT, 
			@Tien_05 OUTPUT, @Tien_nt05 OUTPUT, 
			@Tien_06 OUTPUT, @Tien_nt06 OUTPUT,
			@Tien_07 OUTPUT, @Tien_nt07 OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = tien_01 + tien_02 + tien_03 + tien_04 + tien_05 + tien_06 + tien_07 
	
	IF NOT EXISTS(SELECT noi_dung FROM #Cal WHERE kind = 6)
		INSERT INTO #Cal(page, ma_so, noi_dung, kind) VALUES('TSCDHH', 'NOIDUNG', '', 6)
	
	SELECT * FROM #Cal ORDER BY ma_so

END



















-- ================= Tính các chỉ tiêu theo công thức
























GO
 CREATE PROCEDURE [dbo].[TT200GLTCTMTSCDHH];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Tien_01 udt_tien OUTPUT,@Tien_nt01 udt_tien_nt OUTPUT, 
	@Tien_02 udt_tien OUTPUT,@Tien_nt02 udt_tien_nt OUTPUT, 
	@Tien_03 udt_tien OUTPUT,@Tien_nt03 udt_tien_nt OUTPUT, 
	@Tien_04 udt_tien OUTPUT,@Tien_nt04 udt_tien_nt OUTPUT, 
	@Tien_05 udt_tien OUTPUT,@Tien_nt05 udt_tien_nt OUTPUT, 
	@Tien_06 udt_tien OUTPUT,@Tien_nt06 udt_tien_nt OUTPUT,
	@Tien_07 udt_tien OUTPUT,@Tien_nt07 udt_tien_nt OUTPUT 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien_011 udt_tien,@Tien_nt011 udt_tien, 
			@Tien_021 udt_tien,@Tien_nt021 udt_tien, 
			@Tien_031 udt_tien,@Tien_nt031 udt_tien, 
			@Tien_041 udt_tien,@Tien_nt041 udt_tien, 
			@Tien_051 udt_tien,@Tien_nt051 udt_tien, 
			@Tien_061 udt_tien,@Tien_nt061 udt_tien,
			@Tien_071 udt_tien,@Tien_nt071 udt_tien


	SELECT @Tien_011 = 0, @Tien_nt011 = 0,
			@Tien_021 = 0, @Tien_nt021 = 0,
			@Tien_031 = 0, @Tien_nt031 = 0,
			@Tien_041 = 0, @Tien_nt041 = 0,
			@Tien_051 = 0, @Tien_nt051 = 0,
			@Tien_061 = 0, @Tien_nt061 = 0,
			@Tien_071 = 0, @Tien_nt071 = 0
	
	SELECT IDENTITY(INT, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	
	DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList
	SET @CurrentOperator = '+'

	----#BRW#
	--SELECT * FROM #CodeList
	
	--#MSG#
	PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	PRINT N'Số phép toán cộng:' + STR(@Count)
	
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code), @Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Tien_011 = tien_01, @Tien_nt011 = Tien_nt01,
			@Tien_021 = tien_02, @Tien_nt021 = Tien_nt02,
			@Tien_031 = tien_03, @Tien_nt031 = Tien_nt03,
			@Tien_041 = tien_04, @Tien_nt041 = Tien_nt04,
			@Tien_051 = tien_05, @Tien_nt051 = Tien_nt05,
			@Tien_061 = tien_06, @Tien_nt061 = Tien_nt06,
			@Tien_071 = tien_07, @Tien_nt071 = Tien_nt07
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			--#MSG#
			PRINT STR(@Tien_01) + @CurrentOperator +  STR(ISNULL(@Tien_011, 'NULL'))
			
			IF @CurrentOperator = '+' 
				SELECT @Tien_01 = @Tien_01 + @Tien_011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011,
						@Tien_02 = @Tien_02 + @Tien_021, @Tien_nt02 = @Tien_nt02 + @Tien_nt021,
						@Tien_03= @Tien_03 + @Tien_031, @Tien_nt03 = @Tien_nt03 + @Tien_nt031,
						@Tien_04 = @Tien_04 + @Tien_041, @Tien_nt04 = @Tien_nt04 + @Tien_nt041,
						@Tien_05 = @Tien_05 + @Tien_051, @Tien_nt05 = @Tien_nt05 + @Tien_nt051,
						@Tien_06 = @Tien_06 + @Tien_061, @Tien_nt06 = @Tien_nt06 + @Tien_nt061,
						@Tien_07 = @Tien_07 + @Tien_071, @Tien_nt07 = @Tien_nt07 + @Tien_nt071
			ELSE
				SELECT @Tien_01 = @Tien_01 - @Tien_011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011,
						@Tien_02 = @Tien_02 - @Tien_021, @Tien_nt02 = @Tien_nt02 - @Tien_nt021,
						@Tien_03= @Tien_03 - @Tien_031, @Tien_nt03 = @Tien_nt03 - @Tien_nt031,
						@Tien_04 = @Tien_04 - @Tien_041, @Tien_nt04 = @Tien_nt04 - @Tien_nt041,
						@Tien_05 = @Tien_05 - @Tien_051, @Tien_nt05 = @Tien_nt05 - @Tien_nt051,
						@Tien_06 = @Tien_06 - @Tien_061, @Tien_nt06 = @Tien_nt06 - @Tien_nt061,
						@Tien_07 = @Tien_07 - @Tien_071, @Tien_nt07 = @Tien_nt07 - @Tien_nt071
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @Tien_011 = 0, @Tien_nt011 = 0,
			@Tien_021 = 0, @Tien_nt021 = 0,
			@Tien_031 = 0, @Tien_nt031 = 0,
			@Tien_041 = 0, @Tien_nt041 = 0,
			@Tien_051 = 0, @Tien_nt051 = 0,
			@Tien_061 = 0, @Tien_nt061 = 0,
			@Tien_071 = 0, @Tien_nt071 = 0
		
		EXEC dbo.TT200GLTCTMTSCDHH;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien_011 OUTPUT, @Tien_nt011 OUTPUT, 
			@Tien_021 OUTPUT, @Tien_nt021 OUTPUT, 
			@Tien_031 OUTPUT, @Tien_nt031 OUTPUT, 
			@Tien_041 OUTPUT, @Tien_nt041 OUTPUT, 
			@Tien_051 OUTPUT, @Tien_nt051 OUTPUT, 
			@Tien_061 OUTPUT, @Tien_nt061 OUTPUT,
			@Tien_071 OUTPUT, @Tien_nt071 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Tien_01 = @Tien_01 + @Tien_011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011,
						@Tien_02 = @Tien_02 + @Tien_021, @Tien_nt02 = @Tien_nt02 + @Tien_nt021,
						@Tien_03= @Tien_03 + @Tien_031, @Tien_nt03 = @Tien_nt03 + @Tien_nt031,
						@Tien_04 = @Tien_04 + @Tien_041, @Tien_nt04 = @Tien_nt04 + @Tien_nt041,
						@Tien_05 = @Tien_05 + @Tien_051, @Tien_nt05 = @Tien_nt05 + @Tien_nt051,
						@Tien_06 = @Tien_06 + @Tien_061, @Tien_nt06 = @Tien_nt06 + @Tien_nt061,
						@Tien_07 = @Tien_07 + @Tien_071, @Tien_nt07 = @Tien_nt07 + @Tien_nt071
			ELSE
				SELECT @Tien_01 = @Tien_01 - @Tien_011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011,
						@Tien_02 = @Tien_02 - @Tien_021, @Tien_nt02 = @Tien_nt02 - @Tien_nt021,
						@Tien_03= @Tien_03 - @Tien_031, @Tien_nt03 = @Tien_nt03 - @Tien_nt031,
						@Tien_04 = @Tien_04 - @Tien_041, @Tien_nt04 = @Tien_nt04 - @Tien_nt041,
						@Tien_05 = @Tien_05 - @Tien_051, @Tien_nt05 = @Tien_nt05 - @Tien_nt051,
						@Tien_06 = @Tien_06 - @Tien_061, @Tien_nt06 = @Tien_nt06 - @Tien_nt061,
						@Tien_07 = @Tien_07 - @Tien_071, @Tien_nt07 = @Tien_nt07 - @Tien_nt071

		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)
	  
	UPDATE #Cal SET Tien_01 = @Tien_01, Tien_nt01 = @Tien_nt01,
						Tien_02 = @Tien_02, Tien_nt02 = @Tien_nt02,
						Tien_03 = @Tien_03, Tien_nt03 = @Tien_nt03,
						Tien_04 = @Tien_04, Tien_nt04 = @Tien_nt04,
						Tien_05 = @Tien_05, Tien_nt05 = @Tien_nt05,
						Tien_06 = @Tien_06, Tien_nt06 = @Tien_nt06,
						Tien_07 = @Tien_07, Tien_nt07 = @Tien_nt07
		WHERE No = @No
END 


