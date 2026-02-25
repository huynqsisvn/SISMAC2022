IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TT133GLTCTM3' AND type = 'P')
 DROP PROCEDURE [TT133GLTCTM3]

GO


CREATE PROCEDURE [dbo].[TT133GLTCTM3]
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
	--lun lay mau trang
	SELECT * 
	INTO #Mau
	FROM TT133GltctmMau WHERE mau = '' AND page = @Page

	--SELECT * 
	--INTO #PageOld
	--FROM TT133GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, *
	INTO #Cal
	FROM #Mau	
	WHERE kind != 4

	UPDATE #Cal SET Tien_01 = 0, Tien_nt01 = 0
	
	DECLARE @No BIGINT, @Count BIGINT
	DECLARE @No1 BIGINT, @Count1 BIGINT, @tk1 udt_para_ma_dm
	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)

	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal
	SET @No = 0
	
	WHILE @No <= @Count
	BEGIN

		SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh, @Tk = tk
		FROM #Cal
		WHERE No = @No
		IF ISNULL(@Tk,'') LIKE '' OR @Tk NOT LIKE '%,%'
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END

		SELECT *
			INTO #Cal1
		FROM #Cal
		WHERE No = @No 
		
		DELETE FROM #Cal WHERE No = @No 
		--tạo dòng theo danh sách tk
		SELECT IDENTITY(INT, 1, 1) AS ID, items as tk
			INTO #dstk
		FROM dbo.split(@Tk,',')
		
		SET @No1 = 1
		SELECT @Count1 = COUNT(1) FROM #dstk
		
		WHILE @No1 <= @Count1
		BEGIN
			SELECT @tk1 = ltrim(rtrim(tk))
			FROM #dstk
			WHERE ID = @No1
			
			UPDATE #Cal1
			SET tk = @tk1
			
			INSERT INTO #Cal
				SELECT * 
				FROM #Cal1
			SET @No1 = @No1 + 1
		END
		
		DROP TABLE #dstk
		DROP TABLE #Cal1
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DECLARE @Tien NUMERIC(16, 2), @Tien_nt NUMERIC(16, 2)'
	
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
					CHAR(13) + 'SET @Tien = 0' +
					CHAR(13) + 'SET @Tien_nt = 0' + CHAR(13) + CHAR(13) + 
			CASE WHEN kind = 1 and dau_cuoi = 1 AND no_co = 1-- = 'DKNO' 
				THEN 'SELECT @Tien = ISNULL(SUM(no_dn - co_dn),0), @Tien_nt = ISNULL(SUM(no_dn_nt - co_dn_nt),0) FROM tt133tmcktk' + 
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%'''+
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' '
					--CHAR(13) + 'SET @Tien = ABS(@Tien)' +--151331086
					--CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
			WHEN kind = 1 and dau_cuoi = 1 AND no_co = 2--loai = 'DKCO' 
				THEN 'SELECT @Tien = ISNULL(SUM(co_dn - no_dn),0), @Tien_nt = ISNULL(SUM(co_dn_nt - no_dn_nt),0) FROM tt133tmcktk' +
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' '
					--CHAR(13) + 'SET @Tien = ABS(@Tien)' +--151331086
					--CHAR(13) + 'SET @Tien_nt = ABS(@Tien_nt)'
			WHEN kind = 1 and dau_cuoi = 2 AND no_co = 1--loai = 'CKNO' 
				THEN 'SELECT @Tien = ISNULL(SUM(Du_no00 - Du_co00),0), @Tien_nt = ISNULL(SUM(Du_no_nt00 - Du_co_nt00),0) FROM tt133tmCktk' +
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +--150659169
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
			WHEN kind = 1 and dau_cuoi = 2 AND no_co = 2--loai = 'CKCO' 
				THEN 'SELECT @Tien = ISNULL(SUM(Du_co00 - Du_no00),0), @Tien_nt = ISNULL(SUM(Du_co_nt00 - Du_no_nt00),0) FROM tt133tmCktk' +
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
					' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
					' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
					CHAR(13) + 'SET @Tien = (@Tien)' +--150659169
					CHAR(13) + 'SET @Tien_nt = (@Tien_nt)'
		WHEN kind = 2 AND no_co = 1--loai = 'PSNO' 
			THEN
			'SELECT @Tien = ISNULL(SUM(ps_no),0), @Tien_nt = ISNULL(SUM(ps_no_nt),0) FROM tt133tmCt00Tmp' +
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
				' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
				' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
				CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END
		WHEN kind = 2 AND no_co = 2--loai = 'PSCO' 
			THEN
			'SELECT @Tien = ISNULL(SUM(ps_co),0), @Tien_nt = ISNULL(SUM(ps_co_nt),0) FROM tt133tmCt00Tmp' +
						CASE WHEN cach_sd = 1 THEN '' ELSE '0' END +
				' WHERE tk LIKE ''' + RTRIM(tk) + '%''' +
				' AND computername = '''+@computername+''' AND processid = '''+@processid+''' ' +
				CASE WHEN tk_du = '' THEN '' ELSE ' AND dbo.Inlist(tk_du, ''' + RTRIM(tk_du) + ''', '','') = 1' END
			ELSE
				''
			END +
			CHAR(13) + CASE WHEN ISNULL(lay_am, 0) = 0 THEN '' 
				ELSE 
					'SET @Tien = - @Tien' + CHAR(13) +
					'SET @Tien_nt = - @Tien_nt'
				END +
			CHAR(13) + 'UPDATE #Cal SET tk=rtrim(tk), Tien_01 = @Tien, Tien_nt01 = @Tien_nt' +
						' WHERE No = ''' + RTRIM(No) + ''''
	FROM #Cal
	
	PRINT @Cmd
	EXEC(@Cmd)

	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 4

	--DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	--INSERT INTO #Cal
	--	SELECT 0, * FROM #PageOld
		
	--update #Cal
	--SET noi_dung = #PageOld.noi_dung
	--FROM #Cal inner join #PageOld ON #Cal.ma_so = #PageOld.ma_so
	

	--SET @No = 0
	
	--DECLARE @Tien01 udt_tien,@Tien_nt01 udt_tien_nt
	
	--SET @No = 1
	--WHILE @No <= @Count
	--BEGIN

	--	SELECT @No = No, @Ma_so = ma_so, @Cach_tinh = cach_tinh
	--	FROM #Cal
	--	WHERE No = @No
		
	--	IF RTRIM(@Cach_tinh) = ''
	--	BEGIN
	--		--Tính chỉ tiêu kế tiếp
	--		SET @No = @No + 1
	--		CONTINUE
	--	END
		
	--	SELECT @Tien01 = 0, @Tien_nt01 = 0
		
	--	EXEC dbo.TT133GLTCTM3;3 @No, @Ma_so, @Cach_tinh,
	--		@Tien01 OUTPUT, @Tien_nt01 OUTPUT
			
	--	--Tính chỉ tiêu kế tiếp
	--	SET @No = @No + 1
	--END
	
	
	--UPDATE #Cal SET tong_cong = Tien01 
	
	--SELECT '#Cal',* FROM #Cal ORDER BY ma_so
	
			
	Select 0 as a Into #dvOut
	Declare @generateColumn as nvarchar(max)
	--select * from #Cal order by ma_so0,ma_so

	exec [CreatePivotTable] '#Cal','#dvOut','tk','tien_01;tien_nt01','A;B', @generateColumn OUTPUT,'ma_so0'
	--update lai ds tk cho cach tinh
	ALTER table #dvOut add tk nvarchar(MAX)

select ROW_NUMBER() OVER(ORDER By items) AS No, * into #split from dbo.split(@generateColumn,';') 
	SELECT  distinct ma_so0, ma_so, tk
		into #tk_tmp
		FROM TT133GltctmMau 
		WHERE page = @Page AND mau = @mau
		
		

		
	Update a Set a.tk = b.tk
	From #dvOut a INNER JOIN	#tk_tmp b oN a.ma_so0 = b.ma_so0
	WHERE a.ma_so = b.ma_so
	
	
			
	

	----update lai thong tin chi tieu cho dung chuan
	DECLARE @FieldsOut VARCHAR(4000),@FieldsUpdate VARCHAR(4000)
	EXEC [GetMergeFields] '#Cal','#dvOut',@FieldsOut OUTPUT
	SELECT @FieldsUpdate = NULL
	SELECT @FieldsUpdate= COALESCE(@FieldsUpdate + ',' + ltrim(items) + ' = b.'+ ltrim(items),ltrim(items) + ' = b.'+ ltrim(items))
	FROM dbo.SPLIT(@FieldsOut,',')
	WHERE ltrim(items) NOT LIKE 'tk'
	EXEC('UPDATE #dvOut SET '+ @FieldsUpdate + ' FROM #dvOut a INNER JOIN #Cal b ON a.ma_so = b.ma_so')
	print @FieldsUpdate


update #dvOut set mau = @mau
	declare @no2 bigint 
	set @no2 = 0
	declare @count2 bigint
	select  @count2 = max(no) from #split
	declare @sql nvarchar(max)
	declare @name nvarchar(max)
	while @no2 <= @count2 
	begin
		select @name = ltrim(items) from #split where @no2 = no
		if(charindex('[',@name) >0)
			begin
				set @no2 = @no2 +1
				continue	
			end
		else
			begin
				set @sql = 'update #dvOut set [dbo].[#dvOut].[' +@name+'] = [dbo].[TT133GLTCTMMau2].[column_value]
				from #dvOut join [dbo].[TT133GLTCTMMau2] on  
				[dbo].[#dvOut].[mau] =[dbo].[TT133GLTCTMMau2].[mau] 
				 and [dbo].[#dvOut].[ma_so] = [dbo].[TT133GLTCTMMau2].[ma_so] and [dbo].[TT133GLTCTMMau2].[column_name] = '''+@name+''''
				print @name 
				print @sql
				exec(@sql)
				set @no2 = @no2 +1 
				continue
			end
	end

	SELECT * FROM #dvOut ORDER BY ma_so
END

--select distinct ma_so0, cast('' as varchar(16)) as tk from TT133GltctmMau where mau = '' and page = 'P11'

















-- ================= Tính các chỉ tiêu theo công thức





GO


CREATE PROCEDURE [dbo].[TT133GLTCTM3];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Tien01 udt_tien OUTPUT,@Tien_nt01 udt_tien_nt OUTPUT 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien011 udt_tien,@Tien_nt011 udt_tien_nt

	SELECT @Tien011 = 0, @Tien_nt011 = 0
	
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
		
		
		SELECT @No1 = MAX(No), @Ma_so1 = ma_so, @Cong_thuc1 = MAX(cach_tinh),
			@Tien011 = SUM(Tien01), @Tien_nt011 = SUM(Tien_nt01)
		FROM #Cal
		WHERE ma_so = @Code
		GROUP BY ma_so

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Tien01 = @Tien01 + @Tien011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011
			ELSE
				SELECT @Tien01 = @Tien01 - @Tien011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

	SELECT @Tien011 = 0, @Tien_nt011 = 0
		
		EXEC dbo.TT133GLTCTM3;3 @No1, @Ma_so1, @Cong_thuc1,
			@Tien011 OUTPUT, @Tien_nt011 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @Tien01 = @Tien01 + @Tien011, @Tien_nt01 = @Tien_nt01 + @Tien_nt011
			ELSE
				SELECT @Tien01 = @Tien01 - @Tien011, @Tien_nt01 = @Tien_nt01 - @Tien_nt011

		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	--PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Cal SET Tien01 = @Tien01, Tien_nt01 = @Tien_nt01
	WHERE No = @No
END