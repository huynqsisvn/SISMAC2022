IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltca200' AND type = 'P')
 DROP PROCEDURE [Gltca200]

GO

--Exec [dbo].[Gltca200] '20150101', '20151231', '', '', 'THANH01', '0', 'Gltca2004', '1=1'
 CREATE PROCEDURE [dbo].[Gltca200]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay_ct5 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Luyke BIT,
	@Mau udt_para_ma_dm,
	@Advance VARCHAR(8000) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
		
	--20150616: KhanhPQ Bổ sung thêm mẫu nội bộ lấy lk đầu kỳ, trong kỳ và lk đến cuối kỳ
	DECLARE @isNoiBo int
	IF EXISTS(SELECT 1 FROM dmmaubc WHERE file_maubc LIKE @Mau AND nh_bc LIKE 'NOIBO')
		SET @isNoiBo = 1
	ELSE 
		SET @isNoiBo = 0



	DECLARE @StartDate udt_ngay_ct,@Ngay_ky1 udt_ngay_ct
	DECLARE @Ngay00 udt_ngay_ct,@Ngay0lk udt_ngay_ct
	DECLARE @AdvanceCDPS as VARCHAR(MAX)
	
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
	
	IF @isNoiBo = 1
	BEGIN
		SET @Ngay_ct3 = @Ngay_ct1
		SET @Ngay_ct4 = @Ngay_ct2
	END
		
	SET @StartDate = dbo.GetStartDate(@Ngay_ct3);
	IF @Ngay_ky1 > @StartDate
		SET @Ngay0lk = @Ngay_ky1
	ELSE
		SET @Ngay0lk = @StartDate
	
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
	
	
	DECLARE @Cmd NVARCHAR(4000), @LocDk NVARCHAR(4000)
				
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ' + @Advance

		--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_tk0 FROM cdtk11  WHERE 1 = 0
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_tk1 FROM cdtk11  WHERE 1 = 0
	SELECT ma_dvcs, tk, du_no00 no_ck, du_co00 co_ck, du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt
		INTO #tDu_cuoi_tk0 FROM cdtk11  WHERE 1 = 0
	SELECT ma_dvcs, tk, du_no00 no_ck, du_co00 co_ck, du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt
		INTO #tDu_cuoi_tk1 FROM cdtk11  WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #tDu_dau_tk0(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #tDu_dau_tk1(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #tDu_cuoi_tk0(ma_dvcs, tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #tDu_cuoi_tk1(ma_dvcs, tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';
	
	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_kh0 FROM cdkh11 WHERE 1 = 0
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_kh1 FROM cdkh11 WHERE 1 = 0
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_ck, du_co00 co_ck, du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt
		INTO #tDu_cuoi_kh0 FROM cdkh11 WHERE 1 = 0
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_ck, du_co00 co_ck, du_no_nt00 no_ck_nt, du_co_nt00 co_ck_nt
		INTO #tDu_cuoi_kh1 FROM cdkh11 WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #tDu_dau_kh0(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #tDu_dau_kh1(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #tDu_cuoi_kh0(ma_dvcs, ma_kh, tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #tDu_cuoi_kh1(ma_dvcs, ma_kh, tk, no_ck, co_ck, no_ck_nt, co_ck_nt)';

	
	----Lay so du theo luy ke
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_tk0_lk FROM cdtk11  WHERE 1 = 0
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_tk1_lk FROM cdtk11  WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay0lk, @LocDk, 'INSERT INTO #tDu_dau_tk0_lk(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay00, @LocDk, 'INSERT INTO #tDu_dau_tk1_lk(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	
	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_kh0_lk FROM cdkh11 WHERE 1 = 0
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #tDu_dau_kh1_lk FROM cdkh11 WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay0lk, @LocDk, 'INSERT INTO #tDu_dau_kh0_lk(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay00, @LocDk, 'INSERT INTO #tDu_dau_kh1_lk(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';


	--Lay so lieu tu bang cdps
		Set @AdvanceCDPS = ''
	select @AdvanceCDPS =  @AdvanceCDPS + tk_no + ',' from dmmaubcct where mau_bc like @Mau and kind = 1
	Set @AdvanceCDPS = Substring(@Advance, 1, len(@AdvanceCDPS) - 1)
	Set @AdvanceCDPS = 'tk like ''' +  + REPLACE(@AdvanceCDPS, ',', '%'' OR tk like ''') + '%'''

	SELECT tk, 
			(select udt_tien from udt where 1 = 0) as no_dk,
			(select udt_tien_nt from udt where 1 = 0) as no_dk_nt,
			(select udt_tien from udt where 1 = 0) as co_dk,
			(select udt_tien_nt from udt where 1 = 0) as co_dk_nt,
			(select udt_tien from udt where 1 = 0) as no_ck,
			(select udt_tien_nt from udt where 1 = 0) as no_ck_nt,
			(select udt_tien from udt where 1 = 0) as co_ck,
			(select udt_tien_nt from udt where 1 = 0) as co_ck_nt
	INTO #CDPSKyNay
	FROM cdtk
	Where 1=0
	
	SELECT tk, 
			(select udt_tien from udt where 1 = 0) as no_dk,
			(select udt_tien_nt from udt where 1 = 0) as no_dk_nt,
			(select udt_tien from udt where 1 = 0) as co_dk,
			(select udt_tien_nt from udt where 1 = 0) as co_dk_nt,
			(select udt_tien from udt where 1 = 0) as no_ck,
			(select udt_tien_nt from udt where 1 = 0) as no_ck_nt,
			(select udt_tien from udt where 1 = 0) as co_ck,
			(select udt_tien_nt from udt where 1 = 0) as co_ck_nt
	INTO #CDPSKyTruoc
	FROM cdtk
	Where 1=0
	
	SELECT tk, 
			(select udt_tien from udt where 1 = 0) as no_dk,
			(select udt_tien_nt from udt where 1 = 0) as no_dk_nt,
			(select udt_tien from udt where 1 = 0) as co_dk,
			(select udt_tien_nt from udt where 1 = 0) as co_dk_nt,
			(select udt_tien from udt where 1 = 0) as no_ck,
			(select udt_tien_nt from udt where 1 = 0) as no_ck_nt,
			(select udt_tien from udt where 1 = 0) as co_ck,
			(select udt_tien_nt from udt where 1 = 0) as co_ck_nt
	INTO #CDPSKyNay_LuyKe
	FROM cdtk
	Where 1=0
	
	SELECT tk, 
			(select udt_tien from udt where 1 = 0) as no_dk,
			(select udt_tien_nt from udt where 1 = 0) as no_dk_nt,
			(select udt_tien from udt where 1 = 0) as co_dk,
			(select udt_tien_nt from udt where 1 = 0) as co_dk_nt,
			(select udt_tien from udt where 1 = 0) as no_ck,
			(select udt_tien_nt from udt where 1 = 0) as no_ck_nt,
			(select udt_tien from udt where 1 = 0) as co_ck,
			(select udt_tien_nt from udt where 1 = 0) as co_ck_nt
	INTO #CDPSKyTruoc_LuyKe
	FROM cdtk
	Where 1=0
	
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, 
		cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		th_minh, kind, tk_no, tk_co, dau,
		loai_sd, loai_cn, khong_am, no_co,
		ky_truoc, ky_nay, luy_ke, ky_truocnt, ky_nay_nt, luy_ke_nt, 
		lk_kt, lk_kt_nt
	INTO #Gltca200
	FROM dmmaubcct
	WHERE mau_bc = @Mau

	SELECT tk,ten_tk,ten_tk2,tk_cn,loai_tk,tk_sc,bac_tk,
			CAST(NULL as varchar(max)) as ma_cdkt, 
			CAST(NULL as varchar(max)) as ts_nv,
			CAST(NULL as varchar(max)) as khong_am
		INTO #dmtk
	FROM dmtk
	
	UPDATE #dmtk SET tk_cn = 0

	
	UPDATE a
	SET tk_cn = 1
	FROM #dmtk a 
	WHERE a.tk IN (SELECT c.tk FROM #dmtk c INNER JOIN #Gltca200  b ON b.tk_no LIKE '%' + SUBSTRING(rtrim(c.tk),1,3) + '%'
	WHERE b.kind = 1 AND b.loai_cn = 1) --OR (#dmtk.tk LIKE '131%')

	--SELECT '#dmtk', * FROM #dmtk 	WHERE tk LIKE '131%'
	exec Gltca200_Glcd1 @Ngay_ct1=@Ngay_ct1,@Ngay_ct2=@Ngay_ct2,@Ma_dvcs=@Ma_dvcs,
						@Advance=@AdvanceCDPS, 
						@OutputInsert = 'INSERT #CDPSKyNay(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)'
	
	exec Gltca200_Glcd1 @Ngay_ct1=@Ngay_ct3,@Ngay_ct2=@Ngay_ct4,@Ma_dvcs=@Ma_dvcs,
						@Advance=@AdvanceCDPS, 
						@OutputInsert = 'INSERT #CDPSKyTruoc(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)'

	exec Gltca200_Glcd1 @Ngay_ct1=@Ngay00,@Ngay_ct2=@Ngay_ct2,@Ma_dvcs=@Ma_dvcs,
						@Advance=@AdvanceCDPS, 
						@OutputInsert = 'INSERT #CDPSKyNay_LuyKe(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)'
	IF @isNoiBo = 0
	BEGIN
		if @Ngay_ky1 <= dbo.GetStartDate(@Ngay_ct3)
		Begin
			exec Gltca200_Glcd1 @Ngay_ct1=@Ngay0lk,@Ngay_ct2=@Ngay_ct4,@Ma_dvcs=@Ma_dvcs,
							@Advance=@AdvanceCDPS, 
							@OutputInsert = 'INSERT #CDPSKyTruoc_LuyKe(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)'
		End
	END
	ELSE
	BEGIN
		exec Gltca200_Glcd1 @Ngay_ct1=@Ngay00,@Ngay_ct2=@Ngay_ct1,@Ma_dvcs=@Ma_dvcs,
						@Advance=@AdvanceCDPS, 
						@OutputInsert = 'INSERT #CDPSKyTruoc_LuyKe(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)'
	END

	EXEC Setnulltodefaultvalueoftempdb '#CDPSKyNay_LuyKe', 'id'
	EXEC Setnulltodefaultvalueoftempdb '#CDPSKyTruoc_LuyKe', 'id'
	
	UPDATE #Gltca200 SET ky_truoc = 0, ky_truocnt = 0,
		ky_nay = 0, ky_nay_nt = 0,
		luy_ke = 0, luy_ke_nt = 0,
		lk_kt = 0, lk_kt_nt = 0

	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,
		@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,@Dau VARCHAR(MAX),
		@Loai_sd VARCHAR(50), @Loai_cn VARCHAR(50), @Khong_am INT,
		@Kind VARCHAR(50), @No_co VARCHAR(50)
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltca200
	                                                                                                                   
	----#MSG#
	--PRINT N'Số chỉ tiêu:' + STR(@Count)Z
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Cach_tinh = cach_tinh,
			@Tk_no = tk_no, @Tk_co = tk_co,
			@Dau = dau,
			@Loai_sd = RTRIM(loai_sd),
			@Loai_cn = RTRIM(loai_cn),
			@Khong_am = khong_am,
			@Kind = kind,
			@No_co = no_co
		FROM #Gltca200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != '' OR (RTRIM(@Tk_no) = '' AND RTRIM(@Tk_co) = '')
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			IF @Kind = '1' --Tinh theo so du
				EXEC dbo.Gltca200;20 @No, @Tk_no, @tk_co, @Dau, 
					@Loai_sd, @Loai_cn, @Khong_am, @No_co, 
					@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, 
					@Ngay00, @Ngay0lk, @Ngay_ky1
			ELSE -- Tinh theo so phat sinh
				EXEC dbo.Gltca200;2 @No, @Tk_no, @tk_co, @Dau, @Luyke,
					@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, 
					@Ngay00, @Ngay0lk, @No_co, @isNoiBo


		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
		@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
		@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
		@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt

	EXEC Setnulltodefaultvalueoftempdb '#Gltca200', 'id;khong_am'

	--#BRW#
	--SELECT * FROM #Gltca200 WHERE ma_so LIKE '09%'
	

	-- Tính các chỉ tiêu theo công thức
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #Gltca200
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		SELECT @Ky_truoc = 0, @Ky_truocnt = 0, @Ky_nay = 0, @Ky_nay_nt = 0,
			@Luy_ke = 0, @Luy_ke_nt = 0, @Lk_kt = 0, @Lk_kt_nt = 0
		EXEC dbo.Gltca200;3 @No, @Ma_so, @Cach_tinh,
			@Ky_truoc OUTPUT, @Ky_truocnt OUTPUT, 
			@Ky_nay OUTPUT, @Ky_nay_nt OUTPUT,
			@Luy_ke OUTPUT, @Luy_ke_nt OUTPUT, 
			@Lk_kt OUTPUT, @Lk_kt_nt OUTPUT

		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	UPDATE #Gltca200 SET ky_truoc = NULL, 
		ky_nay = NULL, 
		luy_ke = NULL, 
		ky_truocnt = NULL, 
		ky_nay_nt = NULL, 
		luy_ke_nt = NULL, 
		lk_kt = NULL, 
		lk_kt_nt = NULL
	WHERE RTRIM(ma_so) = ''
	
	select *, CASE WHEN dau IS NULL OR (dau !=1 AND dau != -1) THEN NULL ELSE CASE WHEN dau = 1 THEN 1 ELSE 2 END END as thuchi
	from #Gltca200 
	ORDER BY stt, ma_so
	
	--#BRW#
	--SELECT * FROM #Ct00Tmp ORDER BY ngay_ct
	
	----#BRW#	
	--SELECT * FROM #tDu_dau_tk1 WHERE tk LIKE '3311%' OR tk LIKE '1311%'
	--SELECT * FROM #tDu_cuoi_tk1 WHERE tk LIKE '3311%' OR tk LIKE '1311%'
	--SELECT * FROM #tDu_dau_kh1 WHERE tk LIKE '3311%' OR tk LIKE '1311%'
	--SELECT * FROM #tDu_cuoi_kh1 WHERE tk LIKE '3311%' OR tk LIKE '1311%'

END











-- ================= Tính các chỉ tiêu lấy số dư tài khoản

  

























GO

 CREATE PROCEDURE [dbo].[Gltca200];2
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Dau VARCHAR(MAX),
	@Luyke BIT,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00 udt_ngay_ct,
	@Ngay0lk udt_ngay_ct,
	@No_co	VARCHAR(50),
	@isNoiBo INT
AS
BEGIN
	DECLARE @ps VARCHAR(50), @Ps_nt VARCHAR(50)
	DECLARE @Key NVARCHAR(MAX)
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm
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
	
	IF RTRIM(@Tk_no) != '' AND @No_co = '1' --Lấy ps nợ
	BEGIN
		SET @Ps = 'ps_no'
		SET @Ps_nt = 'ps_no_nt'
		SET @Key = 'ABS(ps_no) + ABS(ps_no_nt) != 0'
		
		SET @Tk = @Tk_no
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
		--IF RTRIM(@Tk_co) != ''
		--BEGIN
			SET @Tk_du = @Tk_co
			SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 1'
		--END
	END 
	ELSE --Lấy ps có
	BEGIN
		SET @Ps = 'ps_co'
		SET @Ps_nt = 'ps_co_nt'
		
		SET @Key = 'ABS(ps_co) + ABS(ps_co_nt) != 0'
		SET @Tk = @Tk_no
		SET @Key = @Key + ' AND dbo.InList(tk, @Tk_in, '','') = 1'
		
		--IF RTRIM(@Tk_no) != ''
		--BEGIN
			SET @Tk_du = @Tk_co
			SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 1'
		--END
	END

	IF RTRIM(@Tk_no) = '#' AND @No_co = '1'
	BEGIN
		SET @Tk = @Tk_co
		SET @Tk_du = @Tk_no
		SET @Key = 'dbo.InList(tk, @Tk_in, '','') = 1'
		--SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 0'

		EXEC [dbo].[Gltca200];4 @Tk_co, 'NO', @Tk_du OUTPUT
		SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
		PRINT '================Tk_no#======================'
		PRINT @Tk_co
		PRINT @Key
		PRINT @Tk_du
	END

	IF RTRIM(@Tk_co) = '#' AND @No_co = '2'
	BEGIN
		SET @Tk = @Tk_no
		SET @Tk_du = @Tk_co
		SET @Key = 'dbo.InList(tk, @Tk_in, '','') = 1'
		--SET @Key = @Key + ' AND dbo.InList(tk_du, @Tk_du_in, '','') = 0'

		EXEC [dbo].[Gltca200];4 @Tk_no, 'CO', @Tk_du OUTPUT
			SELECT @Key = @Key + ' AND NOT(';
		
		SELECT @Key = @Key +CASE WHEN row_index = 1 THEN ' ' ELSE ' OR' END + ' tk_du LIKE '''+ltrim(rtrim(items))+'%'''
		from dbo.[Split#2](@Tk_du,',')
	
		SELECT @Key = @Key + ' )';
	END
	
	--PRINT '<' + @Tk_no + '>'
	--PRINT '-^-@Tk_du: ' + @Tk_du

	IF RTRIM(@Tk_no) != '' AND @Tk_no != '#' AND @No_co = '1'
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
	
	UPDATE #Gltca200 SET ky_truoc = CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truoc, 
			ky_truocnt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truocnt,
			ky_nay =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay, 
			ky_nay_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay_nt,
			luy_ke =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke, 
			luy_ke_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke_nt,
			lk_kt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt, 
			lk_kt_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt_nt
		WHERE No = @No

	--UPDATE #Gltca200 SET ky_truoc = CASE WHEN khong_am = 1 AND ky_truoc < 0 THEN 0 ELSE ky_truoc END,
	--	ky_truocnt = CASE WHEN khong_am = 1 AND ky_truocnt < 0 THEN 0 ELSE ky_truocnt END,
	--	ky_nay = CASE WHEN khong_am = 1 AND ky_nay < 0 THEN 0 ELSE ky_nay END,
	--	ky_nay_nt = CASE WHEN khong_am = 1 AND luy_ke < 0 THEN 0 ELSE luy_ke END,
	--	luy_ke = CASE WHEN khong_am = 1 AND ky_truoc < 0 THEN 0 ELSE ky_truoc END,
	--	luy_ke_nt = CASE WHEN khong_am = 1 AND luy_ke_nt < 0 THEN 0 ELSE luy_ke_nt END,
	--	lk_kt = CASE WHEN khong_am = 1 AND lk_kt < 0 THEN 0 ELSE lk_kt END,
	--	lk_kt_nt = CASE WHEN khong_am = 1 AND lk_kt_nt < 0 THEN 0 ELSE lk_kt_nt END
	--	WHERE No = @No
END










-- ================= Tính các chỉ tiêu theo công thức

  

























GO

 CREATE PROCEDURE [dbo].[Gltca200];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Cong_thuc udt_cong_thuc,
	@Ky_truoc udt_tien OUTPUT,@Ky_truocnt udt_tien_nt OUTPUT, 
	@Ky_nay udt_tien OUTPUT,@Ky_nay_nt udt_tien_nt OUTPUT, 
	@Luy_ke udt_tien OUTPUT,@Luy_ke_nt udt_tien_nt OUTPUT, 
	@Lk_kt udt_tien OUTPUT,@Lk_kt_nt udt_tien_nt OUTPUT
	
AS
BEGIN
	DECLARE @No1 INT,@Ma_so1 udt_ma_so,
		@Cong_thuc1 VARCHAR(MAX)
	DECLARE @Ky_truoc1 udt_tien, @Ky_truocnt1 udt_tien_nt, 
		@Ky_nay1 udt_tien, @Ky_nay_nt1 udt_tien_nt, 
		@Luy_ke1 udt_tien, @Luy_ke_nt1 udt_tien_nt, 
		@Lk_kt1 udt_tien, @Lk_kt_nt1 udt_tien_nt

	SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
		@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
	
	SELECT IDENTITY(INT, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-*/')
	
	--#BRW#
	--SELECT * FROM #CodeList
	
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
			@Ky_truoc1 = ky_truoc, @Ky_truocnt1 = ky_truocnt, 
			@Ky_nay1 = ky_nay, @Ky_nay_nt1 = ky_nay_nt,
			@Luy_ke1 = luy_ke, @Luy_ke_nt1 = luy_ke_nt, 
			@Lk_kt1 = lk_kt, @Lk_kt_nt1 = lk_kt_nt
		FROM #Gltca200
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
			ELSE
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
			ELSE
			IF @CurrentOperator = '/' 
			BEGIN
				SELECT @Ky_truoc = CASE WHEN @Ky_truoc1 = 0 THEN 0 ELSE @Ky_truoc / @Ky_truoc1 END, 
					@Ky_truocnt = CASE WHEN @Ky_truocnt1 = 0 THEN 0 ELSE @Ky_truocnt / @Ky_truocnt1 END, 
					@Ky_nay = CASE WHEN @Ky_nay1 = 0 THEN 0 ELSE @Ky_nay / @Ky_nay1 END, 
					@Ky_nay_nt = CASE WHEN @Ky_nay_nt1 = 0 THEN 0 ELSE @Ky_nay_nt / @Ky_nay_nt1 END,
					@Luy_ke = CASE WHEN @Luy_ke1 = 0 THEN 0 ELSE @Luy_ke / @Luy_ke1 END, 
					@Luy_ke_nt = CASE WHEN @Luy_ke_nt1 = 0 THEN 0 ELSE @Luy_ke_nt / @Luy_ke_nt1 END, 
					@Lk_kt = CASE WHEN @Lk_kt1 = 0 THEN 0 ELSE @Lk_kt / @Lk_kt1 END, 
					@Lk_kt_nt = CASE WHEN @Lk_kt_nt1 = 0 THEN 0 ELSE @Lk_kt_nt / @Lk_kt_nt1 END
			END
			

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END

		SELECT @Ky_truoc1 = 0, @Ky_truocnt1 = 0, @Ky_nay1 = 0, @Ky_nay_nt1 = 0,
			@Luy_ke1 = 0, @Luy_ke_nt1 = 0, @Lk_kt1 = 0, @Lk_kt_nt1 = 0
		
		EXEC dbo.Gltca200;3 @No1, @Ma_so1, @Cong_thuc1,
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
			ELSE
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
			ELSE
			IF @CurrentOperator = '/' 
			BEGIN
				SELECT @Ky_truoc = CASE WHEN @Ky_truoc1 = 0 THEN 0 ELSE @Ky_truoc / @Ky_truoc1 END, 
					@Ky_truocnt = CASE WHEN @Ky_truocnt1 = 0 THEN 0 ELSE @Ky_truocnt / @Ky_truocnt1 END, 
					@Ky_nay = CASE WHEN @Ky_nay1 = 0 THEN 0 ELSE @Ky_nay / @Ky_nay1 END, 
					@Ky_nay_nt = CASE WHEN @Ky_nay_nt1 = 0 THEN 0 ELSE @Ky_nay_nt / @Ky_nay_nt1 END,
					@Luy_ke = CASE WHEN @Luy_ke1 = 0 THEN 0 ELSE @Luy_ke / @Luy_ke1 END, 
					@Luy_ke_nt = CASE WHEN @Luy_ke_nt1 = 0 THEN 0 ELSE @Luy_ke_nt / @Luy_ke_nt1 END, 
					@Lk_kt = CASE WHEN @Lk_kt1 = 0 THEN 0 ELSE @Lk_kt / @Lk_kt1 END, 
					@Lk_kt_nt = CASE WHEN @Lk_kt_nt1 = 0 THEN 0 ELSE @Lk_kt_nt / @Lk_kt_nt1 END
			END
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Ky_truoc) + '/' + STR(@Ky_nay)

	UPDATE #Gltca200 SET ky_truoc = @Ky_truoc, ky_truocnt = @Ky_truocnt,
			ky_nay = @Ky_nay, ky_nay_nt = @Ky_nay_nt,
			luy_ke = @Luy_ke, luy_ke_nt = @Luy_ke_nt,
			lk_kt = @Lk_kt, lk_kt_nt = @Lk_kt_nt
		WHERE No = @No
	

	--UPDATE #Gltca200 SET ky_truoc = CASE WHEN khong_am = 1 AND ky_truoc < 0 THEN 0 ELSE ky_truoc END,
	--	ky_truocnt = CASE WHEN khong_am = 1 AND ky_truocnt < 0 THEN 0 ELSE ky_truocnt END,
	--	ky_nay = CASE WHEN khong_am = 1 AND ky_nay < 0 THEN 0 ELSE ky_nay END,
	--	ky_nay_nt = CASE WHEN khong_am = 1 AND luy_ke < 0 THEN 0 ELSE luy_ke END,
	--	luy_ke = CASE WHEN khong_am = 1 AND ky_truoc < 0 THEN 0 ELSE ky_truoc END,
	--	luy_ke_nt = CASE WHEN khong_am = 1 AND luy_ke_nt < 0 THEN 0 ELSE luy_ke_nt END,
	--	lk_kt = CASE WHEN khong_am = 1 AND lk_kt < 0 THEN 0 ELSE lk_kt END,
	--	lk_kt_nt = CASE WHEN khong_am = 1 AND lk_kt_nt < 0 THEN 0 ELSE lk_kt_nt END
	--	WHERE No = @No

END 






-- ================= Lấy các tài khoản khác

  

























GO

 CREATE PROCEDURE [dbo].[Gltca200];4
	@Tk udt_para_ma_dm,
	@Type CHAR(2),
	@Result VARCHAR(MAX) OUTPUT
AS
BEGIN
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
	INTO #Khac
	FROM #Gltca200
	WHERE 1 = 0

	IF @Type = 'CO'
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #Gltca200
			WHERE tk_co != '#' AND RTRIM(tk_no) != ''
	ELSE
		INSERT INTO #Khac
			SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, tk_no, tk_co
			FROM #Gltca200
			WHERE tk_no != '#' AND RTRIM(tk_co) != ''
		
	--Tính theo số dư tài khoản
	DECLARE @Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,@Tk_du udt_para_ma_dm,@Tk_khac udt_para_ma_dm,
		@Tk_out udt_para_ma_dm
	SET @Tk_out = ''
	
	DECLARE @IsCount INT, @Num INT, @NumCount INT
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltca200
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
	
	SET @Result = SUBSTRING(@Tk_out, 2, LEN(@Tk_out))
END













-- ================= Tính các chỉ tiêu lấy số dư tài khoản

  

























GO

 CREATE PROCEDURE [dbo].[Gltca200];20
	@No INT, 
	@Tk_no udt_para_ma_dm,
	@Tk_co udt_para_ma_dm,
	@Dau VARCHAR(MAX),
	@Loai_sd VARCHAR(50),
	@Loai_cn VARCHAR(50),
	@Khong_am INT,
	@No_co	VARCHAR(50),
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Ngay00 udt_ngay_ct,
	@Ngay0lk udt_ngay_ct,
	@Ngay_ky1 udt_ngay_ct
AS
BEGIN
	DECLARE @ps VARCHAR(50), @Ps_nt VARCHAR(50)
	DECLARE @Key NVARCHAR(MAX)
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm
	DECLARE @Cmd NVARCHAR(MAX), @Para NVARCHAR(MAX)
	
	DECLARE @Ky_truoc udt_tien,@Ky_truocnt udt_tien_nt, 
			@Ky_nay udt_tien,@Ky_nay_nt udt_tien_nt, 
			@Luy_ke udt_tien,@Luy_ke_nt udt_tien_nt, 
			@Lk_kt udt_tien,@Lk_kt_nt udt_tien_nt
	
	DECLARE @Tk_Tmp udt_para_ma_dm	
	
	Declare @rowcount as int, @i as int
	DECLARE @Ky_truoc_Tmp udt_tien,@Ky_truocnt_Tmp udt_tien_nt, 
			@Ky_nay_Tmp udt_tien,@Ky_nay_nt_Tmp udt_tien_nt,
			@Luy_ke_tmp udt_tien, @Luy_ke_nt_tmp udt_tien_nt, 
			@Lk_kt_tmp udt_tien, @Lk_kt_nt_tmp udt_tien_nt
			
	Set @rowcount = 0
	Set @i = 1
	Set @Tk_Tmp = ''
	
	Set @Ky_truoc = 0
	Set @Ky_truocnt = 0
	Set @Ky_nay = 0
	Set @Ky_nay_nt = 0
	
	Set @Ky_truoc_Tmp = 0
	Set @Ky_truocnt_Tmp = 0
	Set @Ky_nay_Tmp = 0
	Set @Ky_nay_nt_Tmp = 0
	
	--Tinh theo luy ke
	Set @Luy_ke = 0
	Set @Luy_ke_nt = 0
	Set @Lk_kt = 0
	Set @Lk_kt_nt = 0

	Set @Luy_ke_tmp = 0
	Set @Luy_ke_nt_tmp = 0
	Set @Lk_kt_tmp = 0
	Set @Lk_kt_nt_tmp = 0
	
	--SET @Tk = CASE WHEN @No_co = 1 THEN @Tk_no ELSE @Tk_co END
	SET @Tk = @Tk_no
	
	Select Identity(int,1,1) as id, items Into #ListTk From dbo.split(@Tk, ',') Order by items
	Select @rowcount = count(id) From #ListTk
	
	IF @Loai_sd = '1' --Sd dk
	BEGIN
		IF @Loai_cn = '1' 
		BEGIN
			SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_dk ELSE co_dk END),
				   @Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt  ELSE co_dk_nt END)
			FROM #CDPSKyTruoc
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )
			
			SELECT @Ky_nay = SUM(CASE WHEN @No_co = '1' THEN no_dk ELSE co_dk END),
				   @Ky_nay_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt  ELSE co_dk_nt END)
			FROM #CDPSKyNay
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )
			
			SELECT @Lk_kt = SUM(CASE WHEN @No_co = '1' THEN no_dk ELSE co_dk END),
				   @Lk_kt_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt  ELSE co_dk_nt END)
			FROM #CDPSKyTruoc_LuyKe
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )
			
			SELECT @Luy_ke = SUM(CASE WHEN @No_co = '1' THEN no_dk ELSE co_dk END),
				   @Luy_ke_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt  ELSE co_dk_nt END)
			FROM #CDPSKyNay_LuyKe
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )

		END
		ELSE
		BEGIN
			SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_dk - co_dk ELSE co_dk - no_dk END),
				@Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt - co_dk_nt ELSE co_dk_nt - no_dk_nt END)
				FROM #tDu_Dau_Tk0
				WHERE dbo.InList(tk, @Tk, ',') = 1
				
			SELECT @Ky_nay = SUM(CASE WHEN @No_co = '1' THEN no_dk - co_dk ELSE co_dk - no_dk END),
				@Ky_nay_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt - co_dk_nt ELSE co_dk_nt - no_dk_nt END)
				FROM #tDu_Dau_Tk1
				WHERE dbo.InList(tk, @Tk, ',') = 1
				
			--Tinh theo luy ke
			SELECT @Lk_kt = SUM(CASE WHEN @No_co = '1' THEN no_dk - co_dk ELSE co_dk - no_dk END),
					@Lk_kt_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt - co_dk_nt ELSE co_dk_nt - no_dk_nt END)
			FROM #tDu_Dau_Tk0_lk
			WHERE dbo.InList(tk, @Tk, ',') = 1
				
			SELECT @Luy_ke = SUM(CASE WHEN @No_co = '1' THEN no_dk - co_dk ELSE co_dk - no_dk END),
					@Luy_ke_nt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt - co_dk_nt ELSE co_dk_nt - no_dk_nt END)
			FROM #tDu_Dau_Tk1_lk
			WHERE dbo.InList(tk, @Tk, ',') = 1			
		
		END --End @loai_cn
		
			----tinh theo luy ke
			--Set @Luy_ke = @Ky_nay
			--Set @Luy_ke_nt = @Ky_nay_nt
			--Set @Lk_kt = @Ky_nay
			--Set @Lk_kt_nt = @Ky_nay_nt	
			
			--170906095442
			Set @Luy_ke = 0
			Set @Luy_ke_nt = 0
			Set @Lk_kt = 0
			Set @Lk_kt_nt = 0	
				
	END
	ELSE -- loai_sd <> 1
	BEGIN
		IF @Loai_cn = '1' 
		BEGIN
		
			--SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_ck ELSE co_ck END),
			--	   @Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_ck_nt  ELSE co_ck_nt END)
			--FROM #CDPSKyTruoc
			--WHERE tk in (Select * From dbo.Split(@Tk, ',') )


			--170906095442
			SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_dk ELSE co_dk END),
				   @Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt  ELSE co_dk_nt END)
			FROM #CDPSKyTruoc
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )
			
			SELECT @Ky_nay = SUM(CASE WHEN @No_co = '1' THEN no_ck ELSE co_ck END),
				   @Ky_nay_nt = SUM(CASE WHEN @No_co = '1' THEN no_ck_nt  ELSE co_ck_nt END)
			FROM #CDPSKyNay
			WHERE tk in (Select * From dbo.Split(@Tk, ',') )
			
		END
		ELSE
		BEGIN
			--SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_ck - co_ck ELSE co_ck - no_ck END),
			--	@Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_ck_nt - co_ck_nt ELSE co_ck_nt - no_ck_nt END)
			--	FROM #tDu_Cuoi_Tk0
			--	WHERE dbo.InList(tk, @Tk, ',') = 1

			--170906095442
			SELECT @Ky_truoc = SUM(CASE WHEN @No_co = '1' THEN no_dk - co_dk ELSE co_dk - no_dk END),
				@Ky_truocnt = SUM(CASE WHEN @No_co = '1' THEN no_dk_nt - co_dk_nt ELSE co_dk_nt - no_dk_nt END)
				FROM #tDu_Dau_Tk0
				WHERE dbo.InList(tk, @Tk, ',') = 1
				
			SELECT @Ky_nay = SUM(CASE WHEN @No_co = '1' THEN no_ck - co_ck ELSE co_ck - no_ck END),
				@Ky_nay_nt = SUM(CASE WHEN @No_co = '1' THEN no_ck_nt - co_ck_nt ELSE co_ck_nt - no_ck_nt END)
				FROM #tDu_Cuoi_Tk1
				WHERE dbo.InList(tk, @Tk, ',') = 1
		END --End @loai_cn
		
		--tinh theo luy ke
		Set @Luy_ke = @Ky_nay
		Set @Luy_ke_nt = @Ky_nay_nt
		Set @Lk_kt = @Ky_truoc
		Set @Lk_kt_nt = @Ky_truocnt
		
	END --End @loai_sd
	
	
	
	Select @ky_truoc = CASE WHEN @khong_am = 1 AND @ky_truoc < 0 THEN 0 ELSE @ky_truoc END,
			@ky_truocnt = CASE WHEN @khong_am = 1 AND @ky_truocnt < 0 THEN 0 ELSE @ky_truocnt END,
			@ky_nay = CASE WHEN @khong_am = 1 AND @ky_nay < 0 THEN 0 ELSE @ky_nay END,
			@ky_nay_nt = CASE WHEN @khong_am = 1 AND @ky_nay_nt < 0 THEN 0 ELSE @ky_nay_nt END,
			@luy_ke = CASE WHEN @khong_am = 1 AND @luy_ke < 0 THEN 0 ELSE @luy_ke END,
			@luy_ke_nt = CASE WHEN @khong_am = 1 AND @luy_ke_nt < 0 THEN 0 ELSE @luy_ke_nt END,
			@lk_kt = CASE WHEN @khong_am = 1 AND @lk_kt < 0 THEN 0 ELSE @lk_kt END,
			@lk_kt_nt = CASE WHEN @khong_am = 1 AND @lk_kt_nt < 0 THEN 0 ELSE @lk_kt_nt END
	
	UPDATE #Gltca200 SET ky_truoc = CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truoc, 
			ky_truocnt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_truocnt,
			ky_nay =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay, 
			ky_nay_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Ky_nay_nt,
			luy_ke =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke, 
			luy_ke_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Luy_ke_nt,
			lk_kt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt, 
			lk_kt_nt =  CASE WHEN @Dau > 0 THEN 1 ELSE -1 END * @Lk_kt_nt
		WHERE No = @No

END




















GO

/****** -----------------------Tinh cach chi tieu theo so du tk cong no dau ky------------------ ******/
CREATE PROCEDURE [dbo].[Gltca200];21                        
	@No			INT,
	@No_co		VARCHAR(50),
	@Tk			udt_para_ma_dm,
	@Number		udt_tien OUTPUT,
	@Number_nt	udt_tien_nt OUTPUT,
	@IsKyNayKyTruoc	int = 1, --0 - ky truoc, 1 - ky nay
	@IsLuyKe	int	 = 0 -- 0 - khong theo luy ke, 1 - theo luy ke
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	RETURN

END 























GO

/****** -----------------------Tinh cach chi tieu theo so du tk cong no cuoi ky------------------ ******/
CREATE PROCEDURE [dbo].[Gltca200];22                        
	@No			INT,
	@No_co		VARCHAR(50),
	@Tk			udt_para_ma_dm,
	@Number		udt_tien OUTPUT,
	@Number_nt	udt_tien_nt OUTPUT,
	@IsKyNayKyTruoc	int = 1 --0 - ky truoc, 1 - ky nay
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	RETURN

END 
