IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZcCogtxl1' AND type = 'P')
 DROP PROCEDURE [ZcCogtxl1]

GO



--exec ZcCogtxl1 '20160101','20160131','LUCLC%','VV1','ZCCOGTXL12'
CREATE PROCEDURE [dbo].[ZcCogtxl1]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm ,
	@Ma_vv udt_para_ma_dm,
	@Mau udt_para_ma_dm,
	@Advance varchar(8000) = '',
	@OutputCmd varchar(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct, @Ngay_ky1 udt_ngay_ct
	DECLARE @Ngay_dn udt_ngay_ct
	
	SELECT @Ngay_ky1 = ngay_ky1 FROM dmstt
	IF @Ngay_ky1 IS NULL
		SET @Ngay_ky1 = @StartDate

	SET @StartDate = dbo.GetStartDate(@Ngay_ct1);
	IF @Ngay_ky1 > @StartDate
		SET @Ngay_dn = @Ngay_ky1
	ELSE
		SET @Ngay_dn = @StartDate
	
	SELECT ma_vv, tk, Tk_du, Ngay_ct, 
		SUM(Ps_no) as Ps_no, SUM(Ps_no_nt) as Ps_no_nt,
		SUM(Ps_co) as Ps_co, SUM(ps_co_nt) as ps_co_nt
	INTO #Ct00Tmp
	FROM ct00
	WHERE ngay_ct BETWEEN @Ngay_dn AND @Ngay_ct2
		AND ma_dvcs LIKE @Ma_dvcs
	GROUP BY ma_vv, tk, tk_du, ngay_ct
		
	DECLARE @Cmd nvarchar(4000)
	
		
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, giam_tru, 
		ky_truoc as lk_dk,  ky_truocnt as lk_dk_nt, 
		ky_truoc as lk_ck, ky_truocnt as lk_ck_nt, 
		ky_nay, luy_ke,
		ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt, kieu_ct, kieu_sd
	INTO #ZcCogtxl1
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	
	UPDATE #ZcCogtxl1 SET lk_dk = 0, lk_dk_nt = 0,
		lk_ck = 0, lk_ck_nt = 0,
		ky_nay = 0, ky_nay_nt = 0,
		luy_ke = 0, luy_ke_nt = 0,
		lk_kt = 0, lk_kt_nt = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so varchar(50), @Cach_tinh udt_cong_thuc,
		@Tk_no udt_para_ma_dm, @Tk_co udt_para_ma_dm, @Giam_tru INT
	DECLARE @Kieu_ct INT, @Kieu_sd INT
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #ZcCogtxl1
	
	--#MSG#
	PRint N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@Tk_no = tk_no, @Tk_co = tk_co, 
			@Giam_tru = giam_tru,
			@Kieu_ct = kieu_ct, @Kieu_sd = kieu_sd
		FROM #ZcCogtxl1
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.ZcCogtxl1;2 @No, @Tk_no, @tk_co, @Giam_tru, @ma_vv,
			@Ngay_ct1, @Ngay_ct2, 
			@Ngay_dn, @Ma_dvcs, @Kieu_ct, @Kieu_sd
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	DECLARE @lk_dk udt_tien, @lk_dk_nt udt_tien_nt, 
		@lk_ck udt_tien, @lk_ck_nt udt_tien_nt, 
		@Ky_nay udt_tien, @Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien, @Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien, @Lk_kt_nt udt_tien_nt
	
	PRint N'Tính theo công thức'
	PRint N'Tổng số chỉ tiêu' + STR(@Count)
	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #ZcCogtxl1
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		
		
		SELECT @lk_dk = 0, @lk_dk_nt = 0, 
			@lk_ck = 0, @lk_ck_nt = 0, 
			@Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.ZcCogtxl1;3 @No, @Ma_so, @Cach_tinh,
			@lk_dk OUTPUT, @lk_dk_nt OUTPUT, 
			@lk_ck OUTPUT, @lk_ck_nt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	if @OutputCmd != ''
	BEGIN
		SET @OutputCmd = @OutputCmd + CHAR(13) + ' SELECT ma_so, lk_dk, lk_dk_nt, ky_nay, ky_nay_nt, lk_ck, lk_ck_nt FROM #ZcCogtxl1'
		EXEC (@OutputCmd)
	END
	ELSE
		select *
			from #ZcCogtxl1 ORDER BY stt, ma_so
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
END


-- ================= Tính các chỉ tiêu lấy số dư tài khoản
GO


CREATE PROCEDURE [dbo].[ZcCogtxl1];2
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Giam_tru INT,
	@Ma_vv udt_para_ma_dm,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_dn udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm ,
	@Kieu_ct INT,
	@Kieu_sd INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @Ngay_ky1 udt_ngay_ct
	SELECT @Ngay_ky1 = ngay_ky1 FROM dmstt

	DECLARE @ps varchar(50), @Ps_nt varchar(50)
	DECLARE @Key nvarchar(400)
	DECLARE @Tk udt_para_ma_dm, @Tk_du udt_para_ma_dm
	DECLARE @Cmd nvarchar(4000), @Para nvarchar(4000)
	DECLARE @lk_dk udt_tien, @lk_dk_nt udt_tien_nt, 
		@lk_ck udt_tien, @lk_ck_nt udt_tien_nt, 
		@Ky_nay udt_tien, @Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien, @Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien, @Lk_kt_nt udt_tien_nt,
		@Lk_vv udt_tien, @Lk_vv_nt udt_tien_nt,
		@Lk_no udt_tien, @Lk_no_nt udt_tien_nt,
		@Lk_co udt_tien, @Lk_co_nt udt_tien_nt,
		@Lk_kc udt_tien, @Lk_kc_nt udt_tien_nt
	
	SET @Para = N'@lk_dk1 udt_tien, @lk_dk_nt1 udt_tien_nt, ' + 
				N'@lk_ck1 udt_tien, @lk_ck_nt1 udt_tien_nt, ' + 
				N'@Ky_nay1 udt_tien, @Ky_nay_nt1 udt_tien_nt, ' + 
				N'@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt, ' + 
				N'@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt'
	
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
	SET @Key = @Key + ' AND ma_vv LIKE ''' + @Ma_vv + '%'''



	---------------- Calculate lk_dk, lk_dk_nt --------------------
	SET @Para = N'@Tk_in varchar(255), @Tk_du_in varchar(255)'
	SET @Para = @Para + N',@lk_dk1 udt_tien OUTPUT, @lk_dk_nt1 udt_tien_nt OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @lk_dk1 = SUM(' + @ps + '), @lk_dk_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_dn, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @lk_dk1 = @lk_dk OUTPUT, @lk_dk_nt1 = @lk_dk_nt OUTPUT
	SET @lk_dk = ISNULL(@lk_dk, 0)
	SET @lk_dk_nt = ISNULL(@lk_dk_nt, 0)
	
	SELECT @lk_dk =  @lk_dk + (lk_no1 + lk_co1),
			@lk_dk_nt =  @lk_dk_nt +(lk_no_nt1 + lk_co_nt1)
			FROM lkvv
			WHERE nam = YEAR(@Ngay_ky1) AND @Ngay_ky1 <= @Ngay_ct1
				AND ma_vv = @Ma_vv AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.InList(tk, @Tk, ',') = 1
				AND dbo.InList(tk_du, @Tk_du, ',') = 1

	---------------- Calculate lk_ck, lk_ck_nt --------------------
	SET @Para = N'@Tk_in varchar(255), @Tk_du_in varchar(255)'
	SET @Para = @Para + N',@lk_ck1 udt_tien OUTPUT, @lk_ck_nt1 udt_tien_nt OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @lk_ck1 = SUM(' + @ps + '), @lk_ck_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_dn, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @lk_ck1 = @lk_ck OUTPUT, @lk_ck_nt1 = @lk_ck_nt OUTPUT
	SET @lk_ck = ISNULL(@lk_ck, 0)
	SET @lk_ck_nt = ISNULL(@lk_ck_nt, 0)

	
	SELECT @lk_ck = @lk_ck + (lk_no1 + lk_co1),
			@lk_ck_nt =  @lk_ck_nt + (lk_no_nt1 + lk_co_nt1)
			FROM lkvv
			WHERE nam = YEAR(@Ngay_ky1) AND @Ngay_ky1 <= @Ngay_ct1
				AND ma_vv = @Ma_vv AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.InList(tk, @Tk, ',') = 1
				AND dbo.InList(tk_du, @Tk_du, ',') = 1
	
	---------- Calculate Ky_nay, Ky_nay_nt ---------------
	SET @Para = N'@Tk_in varchar(255), @Tk_du_in varchar(255)'
	SET @Para = @Para + N',@Ky_nay1 udt_tien OUTPUT, @Ky_nay_nt1 udt_tien_nt OUTPUT'

	SET @Cmd = N'SELECT'
	SET @Cmd = @Cmd + N' @Ky_nay1 = SUM(' + @ps + '), @Ky_nay_nt1 = SUM(' + @ps_nt + ')'
	SET @Cmd = @Cmd + N' FROM #Ct00Tmp'
	SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' 
		+ ' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' 
		+ ' AND ' + @Key
	
	EXEC sp_executesql @Cmd, @Para, @Tk_in = @Tk, @Tk_du_in = @Tk_du, @Ky_nay1 = @Ky_nay OUTPUT, @Ky_nay_nt1 = @Ky_nay_nt OUTPUT
	SET @Ky_nay = ISNULL(@Ky_nay, 0)
	SET @Ky_nay_nt = ISNULL(@Ky_nay_nt, 0)
	
	----#BRW#
	--SELECT 'I am here'
	
	--SELECT * FROM lkvv WHERE ma_dvcs = 'L04' AND dbo.InList0(tk, '6271', ',') = 1
	IF RTRIM(@Tk_no) != '' --Lấy ps nợ
	BEGIN
		SELECT @Lk_no = SUM(lk_no), @Lk_no_nt = SUM(lk_no_nt),
				@Lk_co = SUM(lk_co), @Lk_co_nt = SUM(lk_co_nt)
			FROM lkvv
			WHERE nam = YEAR(@Ngay_ct2) AND ma_dvcs LIKE @Ma_dvcs
				AND ma_vv LIKE (RTRIM(@Ma_vv) + '%')
				AND dbo.InList0(tk, @Tk_no, ',') = 1
				AND dbo.InList0(tk_du, @Tk_co, ',') = 1

		SELECT @Lk_vv = @Lk_no,@Lk_vv_nt = @Lk_no_nt
	END
	ELSE
	BEGIN
		SELECT @Lk_no = SUM(lk_no), @Lk_no_nt = SUM(lk_no_nt),
				@Lk_co = SUM(lk_co), @Lk_co_nt = SUM(lk_co_nt)
			FROM lkvv
			WHERE nam = YEAR(@Ngay_ct2) AND ma_dvcs LIKE @Ma_dvcs
				AND ma_vv LIKE (RTRIM(@Ma_vv) + '%')
				AND dbo.InList0(tk, @Tk_co, ',') = 1
				AND dbo.InList0(tk_du, @Tk_no, ',') = 1

		SELECT @Lk_vv = @Lk_co,@Lk_vv_nt = @Lk_co_nt
	END
	
	----#BRW#
	--SELECT @Lk_no, @Lk_co, *
	--	FROM lkvv
	--	WHERE nam = YEAR(@Ngay_ct2) AND ma_dvcs LIKE @Ma_dvcs
	--		AND ma_vv LIKE (RTRIM(@Ma_vv) + '%')
	--		AND dbo.InList0(tk, @Tk_no, ',') = 1
			
					
	

	SELECT @Luy_ke = @lk_ck + ISNULL(@Lk_vv, 0),
			@Luy_ke_nt = @lk_ck_nt + ISNULL(@Lk_vv_nt, 0)
			
	
	----#BRW#
	--SELECT 'A', @No, @Lk_no, @Lk_co, @Luy_ke, @Luy_ke_nt, @Kieu_ct, @Kieu_sd, @Tk_no
	
	--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #Tmpzcgtxl1dk
		FROM cdvv 
		WHERE 1 = 0
	
	--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #Tmpzcgtxl1ck
		FROM cdvv 
		WHERE 1 = 0
	
	SET @Key = 'ma_vv LIKE ''' + @Ma_vv + '%'' AND ma_dvcs LIKE ''' + @Ma_dvcs + 
			''' AND dbo.Inlist(tk, ''' + @Tk_no + ''', '','') = 1'
	PRint @Key
	
	IF @Kieu_ct != 1 AND @Tk_no != ''
	BEGIN
		IF @Kieu_ct = 2
		BEGIN
		
			exec GetSDTKVV 0,@Ngay_dn,@Key,'INSERT INTO #Tmpzcgtxl1dk(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
			exec GetSDTKVV 0,@Ngay_ct1,@Key,'INSERT INTO #Tmpzcgtxl1ck(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
			
			SELECT @Lk_no = SUM(du_no00 - du_co00), @Lk_no_nt = SUM(du_no_nt00 - du_co_nt00),
					@Lk_co = SUM(du_co00), @Lk_co_nt = SUM(du_co_nt00)
				FROM #Tmpzcgtxl1dk
			
			SELECT @lk_dk = @lk_no, @lk_dk_nt = @lk_no_nt
				
			SELECT @Lk_no = SUM(du_no00 - du_co00), @Lk_no_nt = SUM(du_no_nt00 - du_co_nt00),
					@Lk_co = SUM(du_co00), @Lk_co_nt = SUM(du_co_nt00)
				FROM #Tmpzcgtxl1ck
			
			SELECT @lk_ck = @lk_no, @lk_ck_nt = @lk_no_nt,
					@luy_ke = 0, @luy_ke_nt = 0
				
		END
		ELSE
		BEGIN
			DECLARE @Ngay_lui1 udt_ngay_ct
			SET @Ngay_lui1 = @Ngay_ct1 - 1
			
			exec GetSDTKVV 1,@Ngay_lui1,@Key,'INSERT INTO #Tmpzcgtxl1dk(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
			exec GetSDTKVV 1,@Ngay_ct2,@Key,'INSERT INTO #Tmpzcgtxl1ck(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
			
			SELECT @Lk_no = SUM(du_no00 - du_co00), @Lk_no_nt = SUM(du_no_nt00 - du_co_nt00),
					@Lk_co = SUM(du_co00), @Lk_co_nt = SUM(du_co_nt00)
				FROM #Tmpzcgtxl1ck

			SELECT @lk_dk = SUM(du_no00 - du_co00), @lk_dk_nt = SUM(du_no_nt00 - du_co_nt00)
				FROM #Tmpzcgtxl1dk
				
			SELECT @lk_ck = @lk_no, @lk_ck_nt = @lk_no_nt,
					@luy_ke = @lk_no, @luy_ke_nt = @lk_no_nt
		END
		
		SELECT @Lk_vv = ISNULL(@Lk_no, 0),
				@Lk_vv_nt = ISNULL(@Lk_no_nt, 0)

		
		SELECT @lk_dk = 0, @lk_dk_nt = 0
				
		SELECT  @ky_nay = @Lk_vv, @ky_nay_nt = @Lk_vv_nt
	END
	
	----#BRW#
	--SELECT 'B', @No, @Lk_no, @Lk_co, @Luy_ke, @Luy_ke_nt, @Kieu_ct, @Kieu_sd, @Tk_no
			
	--#MSG#
	PRint STR(@No)
	PRint @Cmd
	
	UPDATE #ZcCogtxl1 SET lk_dk = @lk_dk, lk_dk_nt = @lk_dk_nt,
			lk_ck = @lk_ck, lk_ck_nt = @lk_ck_nt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = ISNULL(@Luy_ke, 0), luy_ke_nt = ISNULL(@Luy_ke_nt, 0),
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No

END


-- ================= Tính các chỉ tiêu theo công thức
GO

CREATE PROCEDURE [dbo].[ZcCogtxl1];3
	@No INT, @Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@lk_dk udt_tien OUTPUT, @lk_dk_nt udt_tien_nt OUTPUT, 
	@lk_ck udt_tien OUTPUT, @lk_ck_nt udt_tien_nt OUTPUT, 
	@Ky_nay udt_tien OUTPUT, @Ky_nay_nt udt_tien_nt OUTPUT, 
	@Luy_ke udt_tien OUTPUT, @Luy_ke_nt udt_tien_nt OUTPUT, 
	@Lk_kt udt_tien OUTPUT, @Lk_kt_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @No1 INT, @Ma_so1 varchar(50),
		@Cong_thuc1 varchar(255)
	DECLARE @lk_dk1 udt_tien, @lk_dk_nt1 udt_tien_nt, 
		@lk_ck1 udt_tien, @lk_ck_nt1 udt_tien_nt, 
		@Ky_nay1 udt_tien, @Ky_nay_nt1 udt_tien_nt, 
		@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt, 
		@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt

	SELECT @lk_dk1 = 0, @lk_dk_nt1 = 0, @lk_ck1 = 0, @lk_ck_nt1 = 0, 
		@Ky_nay1 = 0, @Ky_nay_nt1 = 0,
		@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
	
	SELECT IDENTITY(int, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	DECLARE @Code varchar(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList

	--#MSG#
	PRint '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	PRint N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	PRint N'Số phép toán cộng:' + STR(@Count)
	SET @CurrentOperator = '+'
	
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code), @Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@lk_dk1 = lk_dk, @lk_dk_nt1 = lk_dk_nt, 
			@lk_ck1 = lk_ck, @lk_ck_nt1 = lk_ck_nt, 
			@Ky_nay1 = ky_nay, @Ky_nay_nt1 = ky_nay_nt,
			@Luy_ke1 = luy_ke, @Luy_ke_nt1 = luy_ke_nt, 
			@Lk_kt1 = lk_kt, @Lk_kt_nt1 = lk_kt_nt
		FROM #ZcCogtxl1
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @lk_dk = @lk_dk + @lk_dk1, 
					@lk_dk_nt = @lk_dk_nt + @lk_dk_nt1, 
					@lk_ck = @lk_ck + @lk_ck1, 
					@lk_ck_nt = @lk_ck_nt + @lk_ck_nt1, 
					@Ky_nay = @Ky_nay + @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
					@Luy_ke = @Luy_ke + @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt + @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
			ELSE
				SELECT @lk_dk = @lk_dk - @lk_dk1, 
					@lk_dk_nt = @lk_dk_nt - @lk_dk_nt1, 
					@lk_ck = @lk_ck - @lk_ck1, 
					@lk_ck_nt = @lk_ck_nt - @lk_ck_nt1, 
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

		SELECT @lk_dk1 = 0, @lk_dk_nt1 = 0, 
			@lk_ck1 = 0, @lk_ck_nt1 = 0, 
			@Ky_nay1 = 0, @Ky_nay_nt1 = 0,
			@Luy_ke1 = 0, @Luy_ke_nt1 = 0, 
			@Lk_kt1 = 0, @Lk_kt_nt1 = 0
		
		EXEC dbo.ZcCogtxl1;3 @No1, @Ma_so1, @Cong_thuc1,
			@lk_dk1 OUTPUT, @lk_dk_nt1 OUTPUT, 
			@lk_ck1 OUTPUT, @lk_ck_nt1 OUTPUT, 
			@Ky_nay1 OUTPUT, @Ky_nay_nt1 OUTPUT,
			@Luy_ke1 OUTPUT, @Luy_ke_nt1 OUTPUT, 
			@Lk_kt1 OUTPUT, @Lk_kt_nt1 OUTPUT

			IF @CurrentOperator = '+' 
				SELECT @lk_dk = @lk_dk + @lk_dk1, 
					@lk_dk_nt = @lk_dk_nt + @lk_dk_nt1, 
					@lk_ck = @lk_ck + @lk_ck1, 
					@lk_ck_nt = @lk_ck_nt + @lk_ck_nt1, 
					@Ky_nay = @Ky_nay + @Ky_nay1, 
					@Ky_nay_nt = @Ky_nay_nt + @Ky_nay_nt1,
					@Luy_ke = @Luy_ke + @Luy_ke1, 
					@Luy_ke_nt = @Luy_ke_nt + @Luy_ke_nt1, 
					@Lk_kt = @Lk_kt + @Lk_kt1, 
					@Lk_kt_nt = @Lk_kt_nt + @Lk_kt_nt1
			ELSE
				SELECT @lk_dk = @lk_dk - @lk_dk1, 
					@lk_dk_nt = @lk_dk_nt - @lk_dk_nt1, 
					@lk_ck = @lk_ck - @lk_ck1, 
					@lk_ck_nt = @lk_ck_nt - @lk_ck_nt1, 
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


	UPDATE #ZcCogtxl1 SET lk_dk = @lk_dk, lk_dk_nt = @lk_dk_nt,
			lk_ck = @lk_ck, lk_ck_nt = @lk_ck_nt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
END 
