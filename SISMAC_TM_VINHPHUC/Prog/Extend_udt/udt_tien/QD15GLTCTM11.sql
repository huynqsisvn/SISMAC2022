IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD15GLTCTM11' AND type = 'P')
 DROP PROCEDURE [QD15GLTCTM11]

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM11]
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
	
	UPDATE #Cal SET Tien01 = 0, Tien_nt01 = 0,
					Tien02 = 0, Tien_nt02 = 0,
					Tien03 = 0, Tien_nt03 = 0,
					Tien11 = 0, Tien_nt11 = 0,
					Tien12 = 0, Tien_nt12 = 0,
					Tien13 = 0, Tien_nt13 = 0

	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2)'
	
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien = 0' +
					CHAR(13) + 'SET @Tien_nt = 0' + CHAR(13) + CHAR(13) + 
			CASE WHEN loai = 'DKNO' 
				THEN 'SELECT @Tien = SUM(no_dk - co_dk), @Tien_nt = SUM(no_dk_nt - co_dk_nt) FROM #Tmdktk' + 
						CASE WHEN ky_bc = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien = ABS(@Tien)' +
					CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
			WHEN loai = 'DKCO' 
				THEN 'SELECT @Tien = SUM(co_dk - no_dk), @Tien_nt = SUM(co_dk_nt - no_dk_nt) FROM #Tmdktk' +
						CASE WHEN ky_bc = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien = ABS(@Tien)' +
					CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
			WHEN loai = 'CKNO' 
				THEN 'SELECT @Tien = SUM(Du_no00 - Du_co00), @Tien_nt = SUM(Du_no_nt00 - Du_co_nt00) FROM #TmCktk' +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien = ABS(@Tien)' +
					CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
			WHEN loai = 'CKCO' 
				THEN 'SELECT @Tien = SUM(Du_co00 - Du_no00), @Tien_nt = SUM(Du_co_nt00 - Du_no_nt00) FROM #TmCktk' +
						CASE WHEN ky_bc = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					CHAR(13) + 'SET @Tien = ABS(@Tien)' +
					CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
		WHEN loai = 'PSNO' THEN
			'SELECT @Tien = SUM(ps_no), @Tien_nt = SUM(ps_no_nt) FROM #TmCt00Tmp' +
						CASE WHEN ky_bc = 1 THEN '' ELSE '0' END +
				' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
				CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END
		WHEN loai = 'PSCO' THEN
			'SELECT @Tien = SUM(ps_co), @Tien_nt = SUM(ps_co_nt) FROM #TmCt00Tmp' +
						CASE WHEN ky_bc = 1 THEN '' ELSE '0' END +
				' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
				CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END
			ELSE
				''
			END +
			CHAR(13) + CASE WHEN lay_am = 0 THEN '' 
				ELSE 
					'SET @Tien = - @Tien' + CHAR(13) +
					'SET @Tien_nt = - @Tien_nt'
				END +
			CHAR(13) + 'UPDATE #Cal SET Tien_01 = @Tien, Tien_nt01 = @Tien_nt' +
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
	
	
		
	DECLARE @Tien01 udt_tien,@Tien_nt01 udt_tien_nt, 
			@Tien02 udt_tien,@Tien_nt02 udt_tien_nt, 
			@Tien03 udt_tien,@Tien_nt03 udt_tien_nt,
			@Tien11 udt_tien,@Tien_nt11 udt_tien_nt, 
			@Tien12 udt_tien,@Tien_nt12 udt_tien_nt, 
			@Tien13 udt_tien,@Tien_nt13 udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Tien01 = Tien01, @Tien_nt01 = Tien_nt01,
			@Tien02 = Tien02, @Tien_nt02 = Tien_nt02,
			@Tien03 = Tien03, @Tien_nt03 = Tien_nt03,
			@Tien11 = Tien11, @Tien_nt11 = Tien_nt11,
			@Tien12 = Tien12, @Tien_nt12 = Tien_nt12,
			@Tien13 = Tien13, @Tien_nt13 = Tien_nt13
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		SELECT @Tien01 = 0, @Tien_nt01 = 0,
			@Tien02 = 0, @Tien_nt02 = 0,
			@Tien03 = 0, @Tien_nt03 = 0,
			@Tien11 = 0, @Tien_nt11 = 0,
			@Tien12 = 0, @Tien_nt12 = 0,
			@Tien13 = 0, @Tien_nt13 = 0
		
		EXEC dbo.QD15GLTCTM11;3 @No, @Ma_so, @Cach_tinh,
			@Tien01 OUTPUT, @Tien_nt01 OUTPUT, 
			@Tien02 OUTPUT, @Tien_nt02 OUTPUT, 
			@Tien03 OUTPUT, @Tien_nt03 OUTPUT,
			@Tien11 OUTPUT, @Tien_nt11 OUTPUT, 
			@Tien12 OUTPUT, @Tien_nt12 OUTPUT, 
			@Tien13 OUTPUT, @Tien_nt13 OUTPUT
			
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	UPDATE #Cal SET tong_cong = Tien01 + Tien02 + Tien03 + Tien11 + Tien12 + Tien13
	
	--SELECT * FROM #Cal ORDER BY ma_so
	
			
	Select 0 as a Into #dvOut
	Declare @generateColumn as nvarchar(max)
	exec [CreatePivotTable] '#Cal','#dvOut','tk','Tien_01;Tien_nt01','A;B', @generateColumn OUTPUT,'ma_so0'
	
	Alter table #dvOut add tk varchar(16)
	
	SELECT  distinct ma_so0, (select udt_tk from udt) as tk
		into #tk_tmp
		FROM Qd15GltctmMau 
		WHERE page = 'P11' AND mau = @mau
	
	Update a Set a.tk = b.tk
		From #tk_tmp a LEFT JOIN Qd15GltctmMau b oN a.ma_so0 = b.ma_so0
	
	Update a Set a.tk = b.tk
		From #dvOut a LEFT JOIN	#tk_tmp b oN a.ma_so0 = b.ma_so0
		
	SELECT * FROM #dvOut
END

--select distinct ma_so0, cast('' as varchar(16)) as tk from Qd15GltctmMau where mau = '' and page = 'P11'

















-- ================= Tính các chỉ tiêu theo công thức





GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM11];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Tien01 udt_tien OUTPUT,@Tien_nt01 udt_tien_nt OUTPUT, 
	@Tien02 udt_tien OUTPUT,@Tien_nt02 udt_tien_nt OUTPUT, 
	@Tien03 udt_tien OUTPUT,@Tien_nt03 udt_tien_nt OUTPUT,
	@Tien11 udt_tien OUTPUT,@Tien_nt11 udt_tien_nt OUTPUT, 
	@Tien12 udt_tien OUTPUT,@Tien_nt12 udt_tien_nt OUTPUT, 
	@Tien13 udt_tien OUTPUT,@Tien_nt13 udt_tien_nt OUTPUT  
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien011 udt_tien,@Tien_nt011 udt_tien_nt, 
			@Tien021 udt_tien, @Tien_nt021 udt_tien_nt, 
			@Tien031 udt_tien, @Tien_nt031 udt_tien_nt,
			@Tien111 udt_tien, @Tien_nt111 udt_tien_nt, 
			@Tien121 udt_tien, @Tien_nt121 udt_tien_nt, 
			@Tien131 udt_tien, @Tien_nt131 udt_tien_nt


	SELECT @Tien011 = 0, @Tien_nt011 = 0,
			@Tien021 = 0, @Tien_nt021 = 0,
			@Tien031 = 0, @Tien_nt031 = 0,
			@Tien111 = 0, @Tien_nt111 = 0,
			@Tien121 = 0, @Tien_nt121 = 0,
			@Tien131 = 0, @Tien_nt131 = 0
	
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
			@Tien011 = Tien01, @Tien_nt011 = Tien_nt01,
			@Tien021 = Tien02, @Tien_nt021 = Tien_nt02,
			@Tien031 = Tien03, @Tien_nt031 = Tien_nt03,
			@Tien111 = Tien11, @Tien_nt111 = Tien_nt11,
			@Tien121 = Tien12, @Tien_nt121 = Tien_nt12,
			@Tien131 = Tien13, @Tien_nt131 = Tien_nt13
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Tien01 = @Tien01 + @Tien011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011,
						@Tien02 = @Tien02 + @Tien021, @Tien_nt02 = @Tien_nt02 + @Tien_nt021,
						@Tien03= @Tien03 + @Tien031, @Tien_nt03 = @Tien_nt03 + @Tien_nt031,
						@Tien11 = @Tien11 + @Tien111, @Tien_nt11 = @Tien_nt11 + @Tien_nt111,
						@Tien12 = @Tien12 + @Tien121, @Tien_nt12 = @Tien_nt12 + @Tien_nt121,
						@Tien13= @Tien13 + @Tien131, @Tien_nt13 = @Tien_nt13 + @Tien_nt131
			ELSE
				SELECT @Tien01 = @Tien01 - @Tien011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011,
						@Tien02 = @Tien02 - @Tien021, @Tien_nt02 = @Tien_nt02 - @Tien_nt021,
						@Tien03= @Tien03 - @Tien031, @Tien_nt03 = @Tien_nt03 - @Tien_nt031,
						@Tien11 = @Tien11 - @Tien111, @Tien_nt11 = @Tien_nt11 - @Tien_nt111,
						@Tien12 = @Tien12 - @Tien121, @Tien_nt12 = @Tien_nt12 - @Tien_nt121,
						@Tien13= @Tien13 - @Tien131, @Tien_nt13 = @Tien_nt13 - @Tien_nt131
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @Tien011 = 0, @Tien_nt011 = 0,
			@Tien021 = 0, @Tien_nt021 = 0,
			@Tien031 = 0, @Tien_nt031 = 0,
			@Tien111 = 0, @Tien_nt111 = 0,
			@Tien121 = 0, @Tien_nt121 = 0,
			@Tien131 = 0, @Tien_nt131 = 0
		
		EXEC dbo.QD15GLTCTM11;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien011 OUTPUT, @Tien_nt011 OUTPUT, 
			@Tien021 OUTPUT, @Tien_nt021 OUTPUT, 
			@Tien031 OUTPUT, @Tien_nt031 OUTPUT,
			@Tien111 OUTPUT, @Tien_nt111 OUTPUT, 
			@Tien121 OUTPUT, @Tien_nt121 OUTPUT, 
			@Tien131 OUTPUT, @Tien_nt131 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Tien01 = @Tien01 + @Tien011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011,
						@Tien02 = @Tien02 + @Tien021, @Tien_nt02 = @Tien_nt02 + @Tien_nt021,
						@Tien03= @Tien03 + @Tien031, @Tien_nt03 = @Tien_nt03 + @Tien_nt031,
						@Tien11 = @Tien11 + @Tien111, @Tien_nt11 = @Tien_nt11 + @Tien_nt111,
						@Tien12 = @Tien12 + @Tien121, @Tien_nt12 = @Tien_nt12 + @Tien_nt121,
						@Tien13= @Tien13 + @Tien131, @Tien_nt13 = @Tien_nt13 + @Tien_nt131
			ELSE
				SELECT @Tien01 = @Tien01 - @Tien011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011,
						@Tien02 = @Tien02 - @Tien021, @Tien_nt02 = @Tien_nt02 - @Tien_nt021,
						@Tien03= @Tien03 - @Tien031, @Tien_nt03 = @Tien_nt03 - @Tien_nt031,
						@Tien11 = @Tien01 - @Tien111, @Tien_nt11 = @Tien_nt11 - @Tien_nt111,
						@Tien12 = @Tien12 - @Tien121, @Tien_nt12 = @Tien_nt12 - @Tien_nt121,
						@Tien13= @Tien13 - @Tien131, @Tien_nt13 = @Tien_nt13 - @Tien_nt131

		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Cal SET Tien01 = @Tien01, Tien_nt01 = @Tien_nt01,
						Tien02 = @Tien02, Tien_nt02 = @Tien_nt02,
						Tien03 = @Tien03, Tien_nt03 = @Tien_nt03,
						Tien11 = @Tien11, Tien_nt11 = @Tien_nt11,
						Tien12 = @Tien12, Tien_nt12 = @Tien_nt12,
						Tien13 = @Tien13, Tien_nt13 = @Tien_nt13
		WHERE No = @No
END 


