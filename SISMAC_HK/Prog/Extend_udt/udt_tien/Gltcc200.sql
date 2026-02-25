IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltcc200' AND type = 'P')
 DROP PROCEDURE [Gltcc200]

GO





CREATE PROCEDURE [dbo].[Gltcc200]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay_ct5 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Luyke BIT,
	@Mau udt_para_ma_dm,
	@Advance VARCHAR(8000) = '',
	@OutputCmd VARCHAR(8000) = ''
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
		
	IF @Advance LIKE ''
		SET @Advance = '1=1'
	
	SELECT 0 as a INTO #Ct00Tmp
	DECLARE @cmd NVARCHAR(MAX)
	IF @isNoiBo = 0
	BEGIN
		SELECT @cmd = 'SELECT tk, Tk_du, Ngay_ct, 
			SUM(ISNULL(Ps_no, 0)) as Ps_no, SUM(ISNULL(Ps_no_nt, 0)) as Ps_no_nt,
			SUM(ISNULL(Ps_co, 0)) as Ps_co, SUM(ISNULL(ps_co_nt, 0)) as ps_co_nt
		INTO #Ct00Tmp1
		FROM ct00
		WHERE ((ngay_ct BETWEEN @Ngay0lk AND @Ngay_ct4) OR (ngay_ct BETWEEN @Ngay00 AND @Ngay_ct2))
			AND ma_dvcs LIKE @Ma_dvcs AND '+@Advance+'
		GROUP BY tk, tk_du, ngay_ct
		exec [CopyColumnFromTable] ''#Ct00Tmp1'', ''#Ct00Tmp''
		DROP TABLE #Ct00Tmp1'
		
		EXECUTE sp_executesql @cmd, N'@Ngay0lk smalldatetime,@Ngay_ct4 smalldatetime, @Ngay00 smalldatetime, @Ngay_ct2 smalldatetime, @Ma_dvcs VARCHAR(500)',
			@Ngay0lk = @Ngay0lk,@Ngay_ct4 =@Ngay_ct4 , @Ngay00=@Ngay00, @Ngay_ct2=@Ngay_ct2, @Ma_dvcs = @Ma_dvcs
	END
	ELSE 
	BEGIN
		SELECT @cmd ='SELECT tk, Tk_du, Ngay_ct, 
			SUM(ISNULL(Ps_no, 0)) as Ps_no, SUM(ISNULL(Ps_no_nt, 0)) as Ps_no_nt,
			SUM(ISNULL(Ps_co, 0)) as Ps_co, SUM(ISNULL(ps_co_nt, 0)) as ps_co_nt
		INTO #Ct00Tmp2
		FROM ct00
		WHERE (ngay_ct BETWEEN @Ngay00 AND @Ngay_ct2)
			AND ma_dvcs LIKE @Ma_dvcs AND '+@Advance+'
		GROUP BY tk, tk_du, ngay_ct
		exec [CopyColumnFromTable] ''#Ct00Tmp2'', ''#Ct00Tmp''
		DROP TABLE #Ct00Tmp2'
		
		EXECUTE sp_executesql @cmd, N'@Ngay00 smalldatetime, @Ngay_ct2 smalldatetime, @Ma_dvcs VARCHAR(500)',
			@Ngay00=@Ngay00, @Ngay_ct2=@Ngay_ct2, @Ma_dvcs = @Ma_dvcs
	END
	----#BRW#
	--SELECT @Ma_dvcs Ma_dvcs, @Ngay0lk Ngay0lk, @Ngay_ct4 Ngay_ct4, @Ngay00 Ngay00, @Ngay_ct2 Ngay_ct2
	--SELECT '#Ct00Tmp', * FROM #Ct00Tmp
	--	WHERE ngay_ct BETWEEN @Ngay0lk AND @Ngay_ct4
	--		AND tk LIKE '911%' --ngay_ct = '20120402'
	--	ORDER BY ngay_ct, tk
	
	DECLARE @Tk_kqkd udt_para_ma_dm
	SELECT @Tk_kqkd = RTRIM(value)
		FROM options
		WHERE RTRIM(name) = 'M_TK_KQKD'
	IF @Tk_kqkd IS NULL
		SET @Tk_kqkd = '911'
		
	--set default
	UPDATE dmmaubc
	SET [default] = CASE WHEN file_maubc = @Mau THEN 1 ELSE 0 END
	where ma_maubc like 'GLTCC200' 
		
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, giam_tru, ISNULL(khong_am, 0) as khong_am, 
		ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt
	INTO #Gltcc200
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	
	UPDATE #Gltcc200 SET ky_truoc = 0, ky_truocnt = 0,
		ky_nay = 0, ky_nay_nt = 0,
		luy_ke = 0, luy_ke_nt = 0,
		lk_kt = 0, lk_kt_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,
		@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,@Giam_tru INT, @Khong_am INT
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltcc200
	
	--#MSG#
	--PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@Tk_no = tk_no, @Tk_co = tk_co, 
			@Giam_tru = giam_tru
		FROM #Gltcc200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.Gltcc200;2 @No, @Tk_no, @tk_co, @Giam_tru, @Luyke,
			@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, 
			@Ngay00, @Ngay0lk,
			@Tk_kqkd, @isNoiBo
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt
	
	--PRINT N'Tính theo công thức'
	--PRINT N'Tổng số chỉ tiêu' + STR(@Count)
	
	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Khong_am = khong_am
		FROM #Gltcc200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		
		SELECT @Ky_truoc = 0, @Ky_truocnt = 0, @Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.Gltcc200;3 @No, @Ma_so, @Cach_tinh,
			@Khong_am,
			@Ky_truoc OUTPUT, @Ky_truocnt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	if @OutputCmd != ''
	BEGIN
		SET @OutputCmd = @OutputCmd + CHAR(13) + ' SELECT ma_so, ky_nay, ky_truoc, ky_nay_nt, ky_truocnt FROM #Gltcc200'
		EXEC (@OutputCmd)
	END
	ELSE
		select *,CASE WHEN ky_truoc != 0 THEN ky_nay/ky_truoc ELSE 0 END as ty_le,CASE WHEN ky_truocnt != 0 THEN ky_nay_nt/ky_truocnt ELSE 0 END as ty_le_nt 
			,CASE WHEN lk_kt != 0 THEN luy_ke/lk_kt ELSE 0 END as ty_le_lk,CASE WHEN lk_kt_nt != 0 THEN luy_ke_nt/lk_kt_nt ELSE 0 END as ty_le_lk_nt
		from #Gltcc200 ORDER BY stt, ma_so
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END





GO




-- ================= Tính các chỉ tiêu lấy số dư tài khoản
CREATE PROCEDURE [dbo].[Gltcc200];2
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Giam_tru INT,
	@Luyke BIT,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00 udt_ngay_ct,
	@Ngay0lk udt_ngay_ct,
	@Tk_kqkd udt_para_ma_dm,
	@isNoiBo INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @ps VARCHAR(50),@Ps_nt VARCHAR(50)
	DECLARE @Key udt_ten_dien_giai
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm
	DECLARE @Cmd NVARCHAR(4000), @Para NVARCHAR(4000)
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
		SET @Key = 'ABS(ISNULL(ps_no, 0)) + ABS(ISNULL(ps_no_nt, 0)) != 0'
		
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
		
		SET @Key = 'ABS(ISNULL(ps_co, 0)) + ABS(ISNULL(ps_co_nt, 0)) != 0'
		SET @Tk = @Tk_co
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
		IF RTRIM(@Tk_no) != ''
		BEGIN
			SET @Tk_du = @Tk_no
			SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 1'
		END
	END


	---------------- Calculate Lk_kt, Lk_kt_nt --------------------
	IF @isNoiBo = 1
	BEGIN
		SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct >= ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
			+ ' AND ngay_ct <''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	ELSE
	BEGIN		
		SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay0lk, 112) + '''' 
			+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	
	---------------- Calculate Luy_ke, Luy_ke_nt --------------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Luy_ke1 NUMERIC(16, 2) OUTPUT, @Luy_ke_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Luy_ke1 = SUM(' + @ps + '), @Luy_ke_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Luy_ke1 = @Luy_ke OUTPUT, @Luy_ke_nt1 = @Luy_ke_nt OUTPUT
	SET @Luy_ke = ISNULL(@Luy_ke, 0)
	SET @Luy_ke_nt = ISNULL(@Luy_ke_nt, 0)

			
	---------- Calculate Ky_truoc, Ky_truocnt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_truoc1 NUMERIC(16, 2) OUTPUT, @Ky_truocnt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_truoc1 = SUM(' + @ps + '), @Ky_truocnt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct3, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_truoc1 = @Ky_truoc OUTPUT, @Ky_truocnt1 = @Ky_truocnt OUTPUT
	SET @Ky_truoc = ISNULL(@Ky_truoc, 0)
	SET @Ky_truocnt = ISNULL(@Ky_truocnt, 0)
	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)

	--#MSG#
	--PRINT STR(@No)
	--PRINT @Cmd
	
	UPDATE #Gltcc200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
	----------------------------------------------------------------
	--					Tính giảm trừ
	----------------------------------------------------------------
	IF NOT(@Giam_tru = 1 AND (RTRIM(@Tk_no) = '' OR RTRIM(@Tk_co) = ''))
		RETURN;
		
	IF RTRIM(@Tk_no) != '' --Lấy ps nợ
	BEGIN
		SET @Ps = 'ps_co'
		SET @Ps_nt = 'ps_co_nt'
		
		SET @Key = 'ABS(ISNULL(ps_co, 0)) + ABS(ISNULL(ps_co_nt, 0)) != 0'
		SET @Tk = @Tk_no
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
	END 
	ELSE --Lấy ps có
	BEGIN
		SET @Ps = 'ps_no'
		SET @Ps_nt = 'ps_no_nt'
		
		SET @Key = 'ABS(ISNULL(ps_no, 0)) + ABS(ISNULL(ps_no_nt, 0)) != 0'
		SET @Tk = @Tk_co
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
	END

	SET @Tk_du = ''
	SET @Key = @Key + ' AND (tk_du NOT LIKE ''' + @Tk_kqkd + '%'')'

	---------------- Calculate Lk_kt, Lk_kt_nt --------------------
	IF @isNoiBo = 1
	BEGIN
		SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
			+ ' AND ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	ELSE
	BEGIN
		SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
		SET @Para = @Para + N',@Lk_kt1 NUMERIC(16, 2) OUTPUT, @Lk_kt_nt1 NUMERIC(16, 2) OUTPUT'

		SET @Cmd = N'SELECT'
		SET @Cmd = @Cmd + N' @Lk_kt1 = SUM(' + @ps + '), @Lk_kt_nt1 = SUM(' + @ps_nt + ')'
		SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay0lk, 112) + '''' 
			+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
			+ ' AND ' + @Key
		
		EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Lk_kt1 = @Lk_kt OUTPUT, @Lk_kt_nt1 = @Lk_kt_nt OUTPUT
		SET @Lk_kt = ISNULL(@Lk_kt, 0)
		SET @Lk_kt_nt = ISNULL(@Lk_kt_nt, 0)
	END
	---------------- Calculate Luy_ke, Luy_ke_nt --------------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Luy_ke1 NUMERIC(16, 2) OUTPUT, @Luy_ke_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Luy_ke1 = SUM(' + @ps + '), @Luy_ke_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay00, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Luy_ke1 = @Luy_ke OUTPUT, @Luy_ke_nt1 = @Luy_ke_nt OUTPUT
	SET @Luy_ke = ISNULL(@Luy_ke, 0)
	SET @Luy_ke_nt = ISNULL(@Luy_ke_nt, 0)

			
	---------- Calculate Ky_truoc, Ky_truocnt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_truoc1 NUMERIC(16, 2) OUTPUT, @Ky_truocnt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_truoc1 = SUM(' + @ps + '), @Ky_truocnt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct3, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct4, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_truoc1 = @Ky_truoc OUTPUT, @Ky_truocnt1 = @Ky_truocnt OUTPUT
	SET @Ky_truoc = ISNULL(@Ky_truoc, 0)
	SET @Ky_truocnt = ISNULL(@Ky_truocnt, 0)
	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in VARCHAR(255), @Tk_du_in VARCHAR(255)'
	SET @Para = @Para + N',@Ky_nay1 NUMERIC(16, 2) OUTPUT, @Ky_nay_nt1 NUMERIC(16, 2) OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)
	
	--#MSG#
	--PRINT STR(@No)
	--PRINT @Cmd
	
	UPDATE #Gltcc200 SET ky_truoc = ky_truoc - @Ky_truoc, 
			ky_truocnt = ky_truocnt - @Ky_truocnt,
			ky_nay = ky_nay - @Ky_nay, 
			ky_nay_nt = ky_nay_nt - @Ky_nay_nt,
			luy_ke = luy_ke - @Luy_ke, 
			luy_ke_nt = luy_ke_nt - @Luy_ke_nt,
			lk_kt = lk_kt - @Lk_kt, 
			lk_kt_nt = lk_kt_nt - @Lk_kt_nt
		WHERE No = @No
END





GO





-- ================= Tính các chỉ tiêu theo công thức
CREATE PROCEDURE [dbo].[Gltcc200];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Khong_am INT,
	@Ky_truoc udt_tien OUTPUT,@Ky_truocnt udt_tien_nt OUTPUT, 
	@Ky_nay udt_tien OUTPUT,@Ky_nay_nt udt_tien_nt OUTPUT, 
	@Luy_ke udt_tien OUTPUT,@Luy_ke_nt udt_tien_nt OUTPUT, 
	@Lk_kt udt_tien OUTPUT,@Lk_kt_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Cong_thuc1 VARCHAR(255),
		@Khong_am1 INT
		
	DECLARE @Ky_truoc1 udt_tien, @Ky_truocnt1 udt_tien_nt, 
		@Ky_nay1 udt_tien,@Ky_nay_nt1 udt_tien_nt,
		@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt,
		@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt

	SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
		@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
	
	SELECT IDENTITY(int, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-*/')
	
	DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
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
			@Khong_am1 = khong_am,
			@Ky_truoc1 = ky_truoc, @Ky_truocnt1 = ky_truocnt, 
			@Ky_nay1 = ky_nay, @Ky_nay_nt1 = ky_nay_nt,
			@Luy_ke1 = luy_ke, @Luy_ke_nt1 = luy_ke_nt, 
			@Lk_kt1 = lk_kt, @Lk_kt_nt1 = lk_kt_nt
		FROM #Gltcc200
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
			BEGIN
				SELECT @Ky_truoc = @Ky_truoc + @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt + @Ky_truocnt1, 
					@Ky_nay = @Ky_nay + @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
					@Luy_ke = @Luy_ke + @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt + @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
			END
			ELSE
			IF @CurrentOperator = '-' 
			BEGIN
				SELECT @Ky_truoc = @Ky_truoc - @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt - @Ky_truocnt1, 
					@Ky_nay = @Ky_nay - @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt - @Ky_nay_nt1,
					@Luy_ke = @Luy_ke - @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt - @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt - @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt - @Lk_kt_nt1
			END
			IF @CurrentOperator = '*' 
			BEGIN
				SELECT @Ky_truoc = @Ky_truoc * @Ky_truoc1, 
					@Ky_truocnt = @Ky_truocnt * @Ky_truocnt1, 
					@Ky_nay = @Ky_nay * @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt * @Ky_nay_nt1,
					@Luy_ke = @Luy_ke * @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt * @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt * @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt * @Lk_kt_nt1
			END
			IF @CurrentOperator = '/' 
			BEGIN
				SELECT @Ky_truoc = CASE WHEN @Ky_truoc1 = 0 THEN 0 ELSE @Ky_truoc * @Ky_truoc1 END, 
					@Ky_truocnt = CASE WHEN @Ky_truocnt1 = 0 THEN 0 ELSE @Ky_truocnt * @Ky_truocnt1 END, 
					@Ky_nay = CASE WHEN @Ky_nay1 = 0 THEN 0 ELSE @Ky_nay * @Ky_nay1 END, 
					@Ky_nay_nt = CASE WHEN @Ky_nay_nt1 = 0 THEN 0 ELSE @Ky_nay_nt * @Ky_nay_nt1 END,
					@Luy_ke = CASE WHEN @Luy_ke1 = 0 THEN 0 ELSE @Luy_ke * @Luy_ke1 END, 
					@Luy_ke_nt = CASE WHEN @Luy_ke_nt1 = 0 THEN 0 ELSE @Luy_ke_nt * @Luy_ke_nt1 END, 
					@Lk_kt = CASE WHEN @Lk_kt1 = 0 THEN 0 ELSE @Lk_kt * @Lk_kt1 END, 
					@Lk_kt_nt = CASE WHEN @Lk_kt_nt1 = 0 THEN 0 ELSE @Lk_kt_nt * @Lk_kt_nt1 END
			END		
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

		SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
			@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
		
		EXEC dbo.Gltcc200;3 @No1, @Ma_so1, @Cong_thuc1,
			@Khong_am1,
			@Ky_truoc1 OUTPUT, @Ky_truocnt1 OUTPUT, 
			@Ky_nay1 OUTPUT, @Ky_nay_nt1 OUTPUT,
			@Luy_ke1 OUTPUT, @Luy_ke_nt1 OUTPUT, 
			@Lk_kt1 OUTPUT, @Lk_kt_nt1 OUTPUT

		IF @CurrentOperator = '+' 
		BEGIN
			SELECT @Ky_truoc = @Ky_truoc + @Ky_truoc1, 
				@Ky_truocnt = @Ky_truocnt + @Ky_truocnt1, 
				@Ky_nay = @Ky_nay + @Ky_nay1, 
				@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
				@Luy_ke = @Luy_ke + @Luy_ke1, 
				@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
				@Lk_kt = @Lk_kt + @Lk_kt1, 
				@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
		END
		ELSE
		IF @CurrentOperator = '-' 
		BEGIN
			SELECT @Ky_truoc = @Ky_truoc - @Ky_truoc1, 
				@Ky_truocnt = @Ky_truocnt - @Ky_truocnt1, 
				@Ky_nay = @Ky_nay - @Ky_nay1, 
				@Ky_nay_nt = @Ky_nay_nt - @Ky_nay_nt1,
				@Luy_ke = @Luy_ke - @Luy_ke1, 
				@Luy_ke_nt = @Luy_ke_nt - @Luy_ke_nt1, 
				@Lk_kt = @Lk_kt - @Lk_kt1, 
				@Lk_kt_nt = @Lk_kt_nt - @Lk_kt_nt1
		END
		IF @CurrentOperator = '*' 
		BEGIN
			SELECT @Ky_truoc = @Ky_truoc * @Ky_truoc1, 
				@Ky_truocnt = @Ky_truocnt * @Ky_truocnt1, 
				@Ky_nay = @Ky_nay * @Ky_nay1, 
				@Ky_nay_nt = @Ky_nay_nt * @Ky_nay_nt1,
				@Luy_ke = @Luy_ke * @Luy_ke1, 
				@Luy_ke_nt = @Luy_ke_nt * @Luy_ke_nt1, 
				@Lk_kt = @Lk_kt * @Lk_kt1, 
				@Lk_kt_nt = @Lk_kt_nt * @Lk_kt_nt1
		END
		IF @CurrentOperator = '/' 
		BEGIN
			SELECT @Ky_truoc = CASE WHEN @Ky_truoc1 = 0 THEN 0 ELSE @Ky_truoc * @Ky_truoc1 END, 
				@Ky_truocnt = CASE WHEN @Ky_truocnt1 = 0 THEN 0 ELSE @Ky_truocnt * @Ky_truocnt1 END, 
				@Ky_nay = CASE WHEN @Ky_nay1 = 0 THEN 0 ELSE @Ky_nay * @Ky_nay1 END, 
				@Ky_nay_nt = CASE WHEN @Ky_nay_nt1 = 0 THEN 0 ELSE @Ky_nay_nt * @Ky_nay_nt1 END,
				@Luy_ke = CASE WHEN @Luy_ke1 = 0 THEN 0 ELSE @Luy_ke * @Luy_ke1 END, 
				@Luy_ke_nt = CASE WHEN @Luy_ke_nt1 = 0 THEN 0 ELSE @Luy_ke_nt * @Luy_ke_nt1 END, 
				@Lk_kt = CASE WHEN @Lk_kt1 = 0 THEN 0 ELSE @Lk_kt * @Lk_kt1 END, 
				@Lk_kt_nt = CASE WHEN @Lk_kt_nt1 = 0 THEN 0 ELSE @Lk_kt_nt * @Lk_kt_nt1 END
		END		
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)
						
	Select @Ky_truoc = Case When @khong_am = 1 and  @Ky_truoc < 0 Then 0 Else @Ky_truoc End
	Select @Ky_truocnt = Case When @khong_am = 1 and @Ky_truocnt < 0 Then 0 ELse @Ky_truocnt End
	Select @Ky_nay = Case When @khong_am = 1 and @Ky_nay < 0 Then 0 Else @Ky_nay End
	Select @Ky_nay_nt = Case When @khong_am = 1 and @Ky_nay_nt < 0 Then 0 Else @Ky_nay_nt End


	UPDATE #Gltcc200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
END

