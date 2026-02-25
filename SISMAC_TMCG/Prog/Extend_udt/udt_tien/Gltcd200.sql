IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltcd200' AND type = 'P')
 DROP PROCEDURE [Gltcd200]

GO
CREATE PROCEDURE [dbo].[Gltcd200]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay_ct5 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Luyke BIT,
	@Mau udt_para_ma_dm,
	@Tk60 VARCHAR(255) = '111,112,113',
	@Advance VARCHAR(8000) = '',
	@Loai_tien INT = -1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct,@Ngay_ky1 udt_ngay_ct
	DECLARE @Ngay00 udt_ngay_ct,@Ngay0lk udt_ngay_ct
	
	SELECT @Ngay_ky1 = ngay_ky1 FROM dmstt
	IF @Ngay_ky1 IS NULL
		SET @Ngay_ky1 = @StartDate

	SET @StartDate = dbo.GetStartDate(@Ngay_ct1);
	IF @Ngay_ky1 > @StartDate
		SET @Ngay00 = @Ngay_ky1
	ELSE
		SET @Ngay00 = @StartDate
		
	IF @Ngay_ct5 IS NOT NULL
		SET @Ngay00 = @Ngay_ct5
		
	SET @StartDate = dbo.GetStartDate(@Ngay_ct3);
	IF @Ngay_ky1 > @StartDate
		SET @Ngay0lk = @Ngay_ky1
	ELSE
		SET @Ngay0lk = @StartDate
	
	--20150616: KhanhPQ Bổ sung thêm mẫu nội bộ lấy lk đầu kỳ, trong kỳ và lk đến cuối kỳ
	DECLARE @isNoiBo int
	IF EXISTS(SELECT 1 FROM dmmaubc WHERE file_maubc LIKE @Mau AND nh_bc LIKE 'NOIBO')
		SET @isNoiBo = 1
	ELSE 
		SET @isNoiBo = 0
	
	SELECT 0 as a INTO #Ct00Tmp
	IF @isNoiBo = 0
	BEGIN
		SELECT tk, Tk_du, Ngay_ct, 
			SUM(Ps_no) as Ps_no, SUM(Ps_no_nt) as Ps_no_nt,
			SUM(Ps_co) as Ps_co, SUM(ps_co_nt) as ps_co_nt
		INTO #Ct00Tmp1
		FROM ct00
		WHERE ((ngay_ct BETWEEN @Ngay0lk AND @Ngay_ct4) OR (ngay_ct BETWEEN @Ngay00 AND @Ngay_ct2))
			AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY tk, tk_du, ngay_ct
		exec [CopyColumnFromTable] '#Ct00Tmp1', '#Ct00Tmp'
		DROP TABLE #Ct00Tmp1
	END
	ELSE
	BEGIN
		SELECT tk, Tk_du, Ngay_ct, 
			SUM(Ps_no) as Ps_no, SUM(Ps_no_nt) as Ps_no_nt,
			SUM(Ps_co) as Ps_co, SUM(ps_co_nt) as ps_co_nt
		INTO #Ct00Tmp2
		FROM ct00
		WHERE (ngay_ct BETWEEN @Ngay00 AND @Ngay_ct2)
			AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY tk, tk_du, ngay_ct
		exec [CopyColumnFromTable] '#Ct00Tmp2', '#Ct00Tmp'
		DROP TABLE #Ct00Tmp2
	END
	
	
	DECLARE @Cmd NVARCHAR(4000)
	
		
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, dau,
		ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt
	INTO #Gltcd200
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	
	Select @Tk60 = tk_no From #Gltcd200 Where ltrim(rtrim(ma_so)) = '60'
	
	UPDATE #Gltcd200 SET ky_truoc = 0, ky_truocnt = 0,
		ky_nay = 0, ky_nay_nt = 0,
		luy_ke = 0, luy_ke_nt = 0,
		lk_kt = 0, lk_kt_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,
			@Cach_tinh udt_cong_thuc,
			@Tk_no VARCHAR(MAX),
			@Tk_co VARCHAR(MAX),
			@Dau VARCHAR(255)
	
	DECLARE @No INT, 
			@Count INT
	SELECT @Count = MAX(No) FROM #Gltcd200
	
	----#MSG#
	--PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
				@Tk_no = tk_no, @Tk_co = tk_co,
				@Dau = dau
		FROM #Gltcd200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.Gltcd200;2 @No, @Tk60, @Tk_no, @tk_co, @Dau, @Luyke,
			@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, 
			@Ngay00, @Ngay0lk, @isNoiBo
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	SET @Tk_no = @Tk60
	SELECT @Tk_no = tk_no
		FROM #Gltcd200
		WHERE ltrim(rtrim(ma_so)) = '60'
	EXEC dbo.Gltcd200;60 91, '60', @Tk_no, @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Ngay00, @Ngay0lk, @Ngay_ky1, @Ma_dvcs
	
	SET @Tk_no = @Tk60
	SELECT @Tk_no = tk_no
		FROM #Gltcd200
		WHERE ltrim(rtrim(ma_so)) = '70'
	EXEC dbo.Gltcd200;70 99, '70', @Tk_no, @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Ngay00, @Ngay0lk, @Ngay_ky1, @Ma_dvcs

	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt
	
	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #Gltcd200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		SELECT @Ky_truoc = 0, @Ky_truocnt = 0, @Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.Gltcd200;3 @No, @Ma_so, @Cach_tinh,
			@Ky_truoc OUTPUT, @Ky_truocnt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	UPDATE #Gltcd200 SET ky_truoc = NULL, 
		ky_nay = NULL, 
		luy_ke = NULL, 
		ky_truocnt = NULL, 
		ky_nay_nt = NULL, 
		luy_ke_nt = NULL, 
		lk_kt = NULL, 
		lk_kt_nt = NULL
	WHERE RTRIM(ma_so) = ''

	--Lay thong tin so le
	DECLARE @Round INT
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	declare @Chia int
	set @Chia = CASE @Loai_tien	WHEN 1 THEN 1000 -- ngàn đồng
								WHEN 2 THEN 1000000 -- triệu đồng
										else 1	end			-- đồng
								
	update #Gltcd200 set ky_truoc = Round(ky_truoc / @Chia, @Round ) where ky_truoc is not null
	update #Gltcd200 set ky_nay = Round(ky_nay / @Chia, @Round ) where ky_nay is not null
	update #Gltcd200 set luy_ke = Round(luy_ke / @Chia, @Round ) where luy_ke is not null
	update #Gltcd200 set lk_kt = Round(lk_kt / @Chia, @Round ) where lk_kt is not null


	Alter Table #Gltcd200 Alter Column ma_so nvarchar(50) NULL
	Update #Gltcd200 Set ma_so = ltrim(rtrim(ma_so))
	select *, CASE WHEN dau IS NULL THEN NULL ELSE CASE WHEN dau = 1 THEN 1 ELSE 2 END END as thuchi from #Gltcd200 ORDER BY stt, ma_so
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END




-- ================= Tính các chỉ tiêu lấy số dư tài khoản
 





















GO

 CREATE PROCEDURE [dbo].[Gltcd200];2
	@No INT, 
	@Tk60 VARCHAR(255),
	@Tk_no VARCHAR(MAX),
	@Tk_co VARCHAR(MAX),
	@Dau VARCHAR(255),
	@Luyke BIT,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00 udt_ngay_ct,
	@Ngay0lk udt_ngay_ct,
	@isNoiBo INT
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

		EXEC [dbo].[Gltcd200];4 @Tk60, @Tk_co, 'NO', @Tk_du OUTPUT
		SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
		
		PRINT '================Tk_no#======================'
		PRINT 'Type NO'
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

		EXEC [dbo].[Gltcd200];4 @Tk60, @Tk_no, 'CO', @Tk_du OUTPUT
		SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
		PRINT '================Tk_co#======================'
		PRINT 'Type CO'
		PRINT @Tk_co
		PRINT @Key
		PRINT @Tk_du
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
	
		
	
	---------------- Calculate Lk_kt, Lk_kt_nt --------------------
	IF @isNoiBo = 1
	BEGIN
		SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, 
			@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
			
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	ELSE
	BEGIN
		SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay0lk, 112) + '''' 
			+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, 
			@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
			
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	---------------- Calculate Luy_ke, Luy_ke_nt --------------------
	SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
	SET @Para = @Para + N',@Luy_ke1 NUMERIC(16, 2) OUTPUT, @Luy_ke_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Luy_ke1 = SUM(' + @ps + '), @Luy_ke_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, 
		@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Luy_ke1 = @Luy_ke OUTPUT, @Luy_ke_nt1 = @Luy_ke_nt OUTPUT
		
	SET @Luy_ke = ISNULL(@Luy_ke, 0)
	SET @Luy_ke_nt = ISNULL(@Luy_ke_nt, 0)

			
	---------- Calculate Ky_truoc, Ky_truocnt ---------------
	SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
	SET @Para = @Para + N',@Ky_truoc1 NUMERIC(16, 2) OUTPUT, @Ky_truocnt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_truoc1 = SUM(' + @ps + '), @Ky_truocnt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct3, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, 
		@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_truoc1 = @Ky_truoc OUTPUT, @Ky_truocnt1 = @Ky_truocnt OUTPUT
	SET @Ky_truoc = ISNULL(@Ky_truoc, 0)
	SET @Ky_truocnt = ISNULL(@Ky_truocnt, 0)
	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(MAX), @Tk_du_in VARCHAR(MAX)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	--PRINT @Cmd
	EXEC sp_executesql @Cmd, @Para, 
		@Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)

	----#MSG#
	--PRINT STR(@No)
	--PRINT @Cmd
	
	UPDATE #Gltcd200 SET ky_truoc = CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truoc, 
			ky_truocnt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truocnt,
			ky_nay =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay, 
			ky_nay_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay_nt,
			luy_ke =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke, 
			luy_ke_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke_nt,
			lk_kt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt, 
			lk_kt_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt_nt
		WHERE No = @No

END




-- ================= Tính các chỉ tiêu theo công thức
 





















GO

 CREATE PROCEDURE [dbo].[Gltcd200];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Ky_truoc udt_tien OUTPUT,@Ky_truocnt udt_tien_nt OUTPUT, 
	@Ky_nay udt_tien OUTPUT,@Ky_nay_nt udt_tien_nt OUTPUT, 
	@Luy_ke udt_tien OUTPUT,@Luy_ke_nt udt_tien_nt OUTPUT, 
	@Lk_kt udt_tien OUTPUT,@Lk_kt_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_ma_so,
		@Cong_thuc1 VARCHAR(255)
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
		FROM #Gltcd200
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
		
		EXEC dbo.Gltcd200;3 @No1, @Ma_so1, @Cong_thuc1,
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

	UPDATE #Gltcd200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
END 




-- ================= Lấy các tài khoản khác
 





















GO

 CREATE PROCEDURE [dbo].[Gltcd200];4
	@Tk60 VARCHAR(MAX), 
	@Tk VARCHAR(MAX),
	@Type CHAR(2),
	@Result VARCHAR(MAX) OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
	INTO #Khac
	FROM #Gltcd200
	WHERE 1 = 0

	IF @Type = 'CO'
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #Gltcd200
			WHERE tk_co != '#' AND RTRIM(tk_no) != '' and kind = '2'
	ELSE
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #Gltcd200
			WHERE tk_no != '#' AND RTRIM(tk_co) != '' and kind = '2'
		
	--Tính theo số dư tài khoản
	DECLARE @Tk_no VARCHAR(MAX),@Tk_co VARCHAR(MAX),@Tk_du VARCHAR(MAX),@Tk_khac VARCHAR(MAX),
		@Tk_out VARCHAR(MAX)
	SET @Tk_out = ''
	
	DECLARE @IsCount INT, @Num INT, @NumCount INT
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltcd200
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
	
	SET @Result = RTRIM(@Tk60) + @Tk + @Tk_out --SUBSTRING(@Tk_out, 2, LEN(@Tk_out))
END




-- ================= Tính các chỉ tiêu lấy số dư tài khoản
 





















GO

 CREATE PROCEDURE [dbo].[Gltcd200];60
	@Stt INT, 
	@Ma_so udt_para_ma_dm,
	@Tk_no VARCHAR(255),
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00	  udt_ngay_ct,
	@Ngay0lk  udt_ngay_ct,
	@Ngay_ky1 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @Cmd NVARCHAR(4000), @Advance VARCHAR(8000)
	
	DECLARE @Ky_truoc udt_tien,
			@Ky_truocnt udt_tien_nt, 
			@Ky_nay udt_tien,
			@Ky_nay_nt udt_tien_nt
			
	DECLARE @lk_kt udt_tien,
			@lk_kt_nt udt_tien_nt, 
			@luy_ke udt_tien,
			@luy_ke_nt udt_tien_nt

	
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
	
	SET @Advance = 'dbo.InList(tk, ' + '''' + @Tk_no + '''' + ', '','') = 1'
	SET @Advance = @Advance + ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	PRINT @Advance

	--Kỳ này	
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	SELECT @Ky_nay = isnull((SUM(no_dk - co_dk)),0),
			@Ky_nay_nt = isnull(SUM(no_dk_nt - co_dk_nt),0)
	FROM #dk

	DELETE FROM #dk
	
	--Kỳ trước
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct3, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	SELECT @Ky_truoc = isnull((SUM(no_dk - co_dk)),0),
			@Ky_truocnt = isnull(SUM(no_dk_nt - co_dk_nt),0)
	FROM #dk
		
	DELETE FROM #dk
	
	--Luy ke ky nay
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay00, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	SELECT @luy_ke = isnull((SUM(no_dk - co_dk)),0),
			@luy_ke_nt = isnull(SUM(no_dk_nt - co_dk_nt),0)
	FROM #dk
	DELETE FROM #dk
	
	--Luy ke ky truoc
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay0lk, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	--select 'Sum_nt',SUM(no_dk_nt - co_dk_nt) from #dk
	SELECT @lk_kt = isnull((SUM(no_dk - co_dk)),0),
			@lk_kt_nt = isnull(SUM(no_dk_nt - co_dk_nt),0)
	FROM #dk

	DELETE FROM #dk
	
	--sua theo ma loi 151984658

	if @ngay_ky1 > dbo.GetStartDate(@Ngay_ct3)
	Begin
		Set @lk_kt = 0
		Set @lk_kt_nt = 0
	End
		

	IF EXISTS(SELECT 1 FROM #Gltcd200 WHERE ma_so = '60')
	BEGIN
		UPDATE #Gltcd200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @luy_ke, luy_ke_nt = @luy_ke_nt,
			lk_kt = @lk_kt, lk_kt_nt = @lk_kt_nt
			WHERE ma_so = '60'
	END
	ELSE
	BEGIN
		INSERT INTO #Gltcd200 (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, 
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(@Stt, 1, 1, @Ma_so, N'Tiền và tương đương tiền đầu kỳ', 'Cash on hand and beginning amount',
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt,
			@luy_ke, @luy_ke_nt, @lk_kt, @lk_kt_nt)
	END
END




-- ================= Tính các chỉ tiêu lấy số dư tài khoản
 





















GO

 CREATE PROCEDURE [dbo].[Gltcd200];70
	@Stt INT, 
	@Ma_so udt_para_ma_dm,
	@Tk_no VARCHAR(255),
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00	  udt_ngay_ct,
	@Ngay0lk  udt_ngay_ct,
	@Ngay_ky1 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @Cmd NVARCHAR(4000), @Advance VARCHAR(8000)
	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt
	
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
	
	SET @Advance = 'dbo.InList(tk, ' + '''' + @Tk_no + '''' + ', '','') = 1'
	SET @Advance = @Advance + ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	PRINT @Advance

	--Kỳ này	
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	SELECT @Ky_nay = SUM(no_dk - co_dk),
			@Ky_nay_nt = SUM(no_dk_nt - co_dk_nt)
	FROM #dk
	DELETE FROM #dk
	--Kỳ trước
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct4, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	SELECT @Ky_truoc = SUM(no_dk - co_dk),
			@Ky_truocnt = SUM(no_dk_nt - co_dk_nt)
		FROM #dk

	IF EXISTS(SELECT 1 FROM #Gltcd200 WHERE ma_so = '70')
	BEGIN
		UPDATE #Gltcd200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Ky_nay, luy_ke_nt = @Ky_nay_nt,
			lk_kt = @Ky_truoc, lk_kt_nt = @Ky_truocnt
			WHERE ma_so = '70'
	END
	ELSE
	BEGIN
		INSERT INTO #Gltcd200 (stt, bold, in_ck, ma_so, chi_tieu, chi_tieu2, th_minh,
				ky_truoc, ky_truocnt, ky_nay, ky_nay_nt,
				lk_kt, lk_kt_nt, luy_ke, luy_ke_nt)
		VALUES(@Stt, 1, 1, @Ma_so, N'Tiền và tương đương tiền cuối kỳ (70=50+60+61)', 'Cash on hand and closing amount (70=50+60+61)', 'VII.34',
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt,
			@ky_truoc, @ky_truocnt, @ky_nay, @ky_nay_nt)
	END
END

