IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD15GLTCTM15' AND type = 'P')
 DROP PROCEDURE [QD15GLTCTM15]

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM15]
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

	SELECT ROW_NUMBER() OVER(ORDER By ma_so) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 2
	
	UPDATE #Cal SET Tien = 0, Tien_nt = 0,
					Tien0 = 0, Tien_nt0 = 0
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2),' +
				'@Tien0 NUMERIC(16, 2), @Tien_nt0 NUMERIC(16, 2)'
	
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien = 0' +
					CHAR(13) + 'SET @Tien_nt = 0' + 
					CHAR(13) + 'SET @Tien0 = 0' +
					CHAR(13) + 'SET @Tien_nt0 = 0' +  
			CHAR(13) + CHAR(13) 
			+CASE WHEN loai = 'DKNO' THEN 
					'SELECT @Tien = SUM(no_dk - co_dk), @Tien_nt = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(no_dk - co_dk), @Tien_nt0 = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk0' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' 
			WHEN loai = 'DKCO' THEN 
					'SELECT @Tien = SUM(co_dk - no_dk), @Tien_nt = SUM(co_dk_nt - no_dk_nt) FROM #Tmdktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(co_dk - no_dk), @Tien_nt0 = SUM(co_dk_nt - no_dk_nt) FROM #Tmdktk0' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) 
			WHEN loai = 'CKNO' THEN
					'SELECT @Tien = SUM(du_no00 - du_co00), @Tien_nt = SUM(du_no_nt00 - du_co_nt00) FROM #TmCktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(du_no00 - du_co00), @Tien_nt0 = SUM(du_no_nt00 - du_co_nt00) FROM #TmCktk0' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) 
			WHEN loai = 'CKCO' THEN
					'SELECT @Tien = SUM(du_co00 - du_no00), @Tien_nt = SUM(du_co_nt00 - du_no_nt00) FROM #TmCktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(du_co00 - du_no00), @Tien_nt0 = SUM(du_co_nt00 - du_no_nt00) FROM #TmCktk0' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + CHAR(13) 
			WHEN loai = 'PSNO' THEN
					'SELECT @Tien = SUM(ps_no), @Tien_nt = SUM(ps_no_nt) FROM #TmCt00Tmp WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
						CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(ps_no), @Tien_nt0 = SUM(ps_no_nt) FROM #TmCt00Tmp0 WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
						CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END +
					CHAR(13) + CHAR(13) 
			WHEN loai = 'PSCO' THEN
					'SELECT @Tien = SUM(ps_co), @Tien_nt = SUM(ps_co_nt) FROM #TmCt00Tmp WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
						CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END +
					CHAR(13) + CHAR(13) + 
					'SELECT @Tien0 = SUM(ps_co), @Tien_nt0 = SUM(ps_co_nt) FROM #TmCt00Tmp0 WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
						CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END +
					CHAR(13) + CHAR(13) 
			ELSE
				CHAR(13) + CHAR(13) 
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

	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)
	
	DECLARE @No BIGINT, @Count BIGINT

	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1, 
					Tien = ISNULL(Tien, 0), Tien_nt = ISNULL(Tien_nt, 0),
					Tien0 = ISNULL(Tien0, 0), Tien_nt0 = ISNULL(Tien_nt0, 0)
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
		
		--PRINT '------------// ' + LTRIM(STR(@No)) + ' //---------------'
		--PRINT @Ma_so + ' = ' + @Cach_tinh
		--PRINT ''
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		SELECT @Tien = 0, @Tien_nt = 0,
			@Tien0 = 0, @Tien_nt0 = 0
		
		EXEC dbo.QD15GLTCTM15;3 @No, @Ma_so, @Cach_tinh,
			@Tien OUTPUT, @Tien_nt OUTPUT, 
			@Tien0 OUTPUT, @Tien_nt0 OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = Tien + Tien0
	
	SELECT * FROM #Cal ORDER BY ma_so

END


















-- ================= Tính các chỉ tiêu theo công thức

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM15];3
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
	
	----#BRW#
	--SELECT @Ma_so, ID, code, operator FROM #CodeList
	
	----#MSG#
	--PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	----#MSG#
	--PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	----#MSG#
	--PRINT N'Số phép toán cộng:' + STR(@Count)
	
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code), 
				@Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Tien1 = Tien, @Tien_nt1 = Tien_nt,
			@Tien01 = Tien0, @Tien_nt01 = Tien_nt0
		FROM #Cal
		WHERE ma_so = @Code
		
		--PRINT RTRIM(@Ma_so) + ISNULL(@CurrentOperator, 'NULL') + '=' + ISNULL(@Code, 'NULL')

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			--PRINT LTRIM(STR(@Tien)) + @CurrentOperator + '=' + LTRIM(STR(@Tien1))
			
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
		
		EXEC dbo.QD15GLTCTM15;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien1 OUTPUT, @Tien_nt1 OUTPUT, 
			@Tien01 OUTPUT, @Tien_nt01 OUTPUT
			
		--PRINT LTRIM(STR(@Tien)) + @CurrentOperator + '=' + LTRIM(STR(@Tien1))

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

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Tien) 

	UPDATE #Cal SET Tien = @Tien, Tien_nt = @Tien_nt,
						Tien0 = @Tien0, Tien_nt0 = @Tien_nt0
		WHERE No = @No
END 


