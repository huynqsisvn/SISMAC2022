IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Ingia_ntxt' AND type = 'P')
 DROP PROCEDURE [Ingia_ntxt]

GO


--DuyDT: cdntxt lưu tồn đầu khi chạy thang 12 sẽ tự kết chuyển sang tháng 1 năm sau
--exec [Ingia_ntxt] 2015,3,3,'ANHH003%','%','%','%',1,1
CREATE PROCEDURE [dbo].[Ingia_ntxt]
	@Year udt_nam,
	@Period1 int,
	@Period2 int,
	@Ma_vt udt_para_ma_dm,
	@Nh_vt1 udt_para_ma_dm,
	@Nh_vt2 udt_para_ma_dm,
	@Nh_vt3 udt_para_ma_dm,
	@Tk_vt udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Warning int,
	@Tinh_giatb int,
	@Advance VARCHAR(MAX) = ''
AS
SET NOCOUNT OFF
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	
	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @M_MA_NT0 udt_para_ma_dm
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year, @Period1)
	SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year, @Period2)
	SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct2)
	SET @Ngay_ct2 =DATEADD(DAY, -1, @Ngay_ct2)

	SELECT @M_MA_NT0=value
	FROM options
	WHERE name ='M_MA_NT0'
	--danh sach vat tu can tinh gia ntxt
	SELECT ma_vt 
	INTO #DmvtTmp 
	FROM dmvt 
	WHERE vt_ton_kho=1 AND gia_ton = 3 AND ma_vt LIKE @Ma_vt
		AND nh_vt1 LIKE @Nh_vt1 AND nh_vt2 LIKE @Nh_vt2 AND nh_vt3 LIKE @Nh_vt3
		 AND tk_vt LIKE @Tk_vt
	
	----------------------------do so lieu danh sach vat tu se duong tinh--------------------------
	--SELECT * FROM #DmvtTmp
	-- xoa cac vat tu khong thoa
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DELETE #DmvtTmp WHERE NOT(' + @Advance + ')'
	IF @Advance != '' AND @Advance != '1=1'
		EXEC (@Cmd)
	--danh sach vat tu phat sinh theo ngay
	SELECT CAST(0 as INT) as stt, ma_vt, ten_vt, GETDATE() as ngay_ct INTO #v_dmvt FROM dmvt WHERE 1 = 0
	--cac phat sinh trong thang
	SELECT stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, 00 as stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		sl_nhap as so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien_nhap as tien, tien_nt_n as tien_nt,
		0 as px_co_gia, dien_giai, ngay_lct, status,ma_qs
	INTO #v_cttmp FROM ct70 WHERE  1 = 0
	
	--danh sach phieu xuat
	SELECT IDENTITY(int, 1, 1) as IdPx, * INTO #V_PxTmp FROM #v_cttmp
	--danh sach phieu dieu chuyen
	SELECT IDENTITY(int, 1, 1) as IdDc, * INTO #V_DcTmp FROM #v_cttmp
	--danh sach vat tu khong xuat duoc
	SELECT * INTO #Ds_Vtkxd FROM #V_cttmp 

	DECLARE @No INT, @Count INT
	DECLARE @Vt udt_para_ma_dm, @Ten udt_ten_dien_giai
	DECLARE @Ngay_ct udt_ngay_ct
	
	DECLARE @Ngay1 udt_ngay_ct, @Ngay2 udt_ngay_ct
	DECLARE @m INT
	SET @m = @Period1
	
	--#MSG#
	PRINT 'Msg1'

	SELECT stt_rec, tk,tk_du,ps_co,ps_co_nt
		INTO #ct00PXG
	FROM ct00
	WHERE 1 = 0
	
	SELECT IDENTITY(INT,1,1) AS id, stt_rec, ma_ct
		INTO #POSTLIST
	FROM ct70
	WHERE 1 = 0
	
	SELECT IDENTITY(INT,1,1) AS id, stt_rec, ma_ct
		INTO #PHLIST
	FROM ct70
	WHERE 1 = 0

	WHILE @m <= @Period2
	BEGIN
		IF @Period1 = @Period2
			SET @Ngay1 = @Ngay_ct1
		ELSE
			SET @Ngay1 = DATEADD(MONTH, @m - @Period1, @Ngay_ct1)
		SET @Ngay2 = DATEADD(MONTH, 1, @Ngay1)
		SET @Ngay2 =DATEADD(DAY, -1, @Ngay2)
		--khoi tao #v_cttmp, #V_PxTmp, #V_DcTmp, #v_dmvt
		EXEC [dbo].[Ingia_ntxt];2 @Ngay1, @Ngay2, @Ma_dvcs
		--khoi tao gia trinh bat dau tinh toan cho cdntxt
		EXEC [dbo].[Ingia_ntxt];3 @Year, @m, @Ngay1, @Ngay2, @Ma_dvcs
		
		--SELECT '#V_Dmvt', * FROM #V_Dmvt
		SELECT @Count = COUNT(1) FROM #V_Dmvt
		SET @No = 1
		WHILE @No <= @Count
		BEGIN
			SELECT @Vt = ma_vt ,
				@Ten = ten_vt,
				@Ngay_ct = ngay_ct
			FROM #V_Dmvt
			WHERE stt = @No
			--tinh gia cho phieu dieu chuyen theo ngay
			EXEC [dbo].[ingia_ntxt];4 @Year, @m, @Vt, @Ngay_ct, @M_MA_NT0 --TinhGiaPNDC
			--tinh gia cho phieu xuat theo ngay
			EXEC [dbo].[ingia_ntxt];5 @Year, @m, @Vt, @Ngay_ct,@M_MA_NT0 --TinhGiaXuat
				
			SET @No = @No + 1
		END		
		--Tinh va ap lai tien cl cuoi ky
		EXEC [dbo].[Ingia_ntxt];8 @Year,@Ngay_ct1, @Ngay_ct2, @Tinh_giatb, @M_MA_NT0, @Ma_dvcs
		--cap nhat lai ton theo thang cho cdntxt
		EXEC [dbo].[ingia_ntxt];6 @Year, @m, @Ngay1, @Ngay2
		
		SET @m = @m + 1
	END
	--Tinh_lai_tien cho ph cac phieu xuat
	EXEC [dbo].[Ingia_ntxt];7 @Ngay_ct1, @Ngay_ct2, @Tinh_giatb, @M_MA_NT0, @Ma_dvcs
			
	SELECT * FROM #Ds_Vtkxd
	
	IF @Warning = 1
	BEGIN
		--canh bao chenh lech ton kho va ton ntxt
		EXEC [dbo].[Ingia_ntxt];90 @Year, @Period2, @Ngay_ct1, @Ngay_ct2
	END
	--cap nhat lai tong tien cho cac px
	EXEC [Ingia_ntxt];91
	--cap nhat so cai cho PNG
	EXEC [Ingia_ntxt];92 @M_MA_NT0
	
	SELECT *
	FROM #POSTLIST
END





GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];2 --Tao_Ds_Ct, v_dmvt, v_dctmp, v_pxtmp
	@Ngay_ct1 udt_ngay_ct, 
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN
	
	
	--#MSG#
	PRINT 'Msg21'
	--tao danh sach cac phat sinh trong thang
	INSERT INTO #v_cttmp (stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien, tien_nt,px_co_gia,dien_giai, ngay_lct, status,ma_qs)
	SELECT 	stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, d.stt_ctntxt as stt_ntxt0,
		c.ngay_ct, c.ma_ct, c.so_ct, 
		c.ma_nt, ma_kho, ma_khon, c.ma_vt, 
		(sl_nhap + sl_xuat) as so_luong, 
		gia, gia_nt, 
		tien0, tien_nt0, cp, cp_nt, 
		(tien_nhap + tien_xuat) as tien,
		(tien_nt_n + tien_nt_x) as tien_nt,
		0,c.dien_giai, c.ngay_lct, c.status,c.ma_qs
	FROM ct70 c JOIN #DmvtTmp v ON c.ma_vt = v.ma_vt
		JOIN dmct d on c.ma_ct = d.ma_ct
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND (@Ma_dvcs = '' OR c.ma_dvcs = @Ma_dvcs)
		AND c.ma_ct != 'PXG' --Theo http://forum.fast.com.vn/showthread.php?t=16954
	
	--select * from #DmvtTmp
	--select * from #v_cttmp
	--#MSG#
	PRINT 'Msg22'
	--tao danh sach cac phieu xuat
	INSERT INTO #V_PxTmp (stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien, tien_nt,
		px_co_gia)
	SELECT stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien, tien_nt,
		0
	FROM #v_cttmp
	WHERE nxt = 2 AND ct_dc != 1
	ORDER BY px_co_gia, ma_vt, ngay_ct, ma_kho, stt_ntxt0,so_ct, stt_rec0
	
	--#MSG#
	PRINT 'Msg23'
	--tao danh sach cac phieu dieu chuyen
	INSERT INTO #V_DcTmp (stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien, tien_nt,
		px_co_gia)
	SELECT stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
		ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
		so_luong, gia, gia_nt,
		tien0, tien_nt0, cp, cp_nt, tien, tien_nt,
		0
	FROM #v_cttmp
	WHERE nxt = 2 AND ct_dc = 1
	ORDER BY px_co_gia, ma_vt, ngay_ct, ma_kho, stt_ntxt0, so_ct, stt_rec0

	
	--#MSG#
	PRINT 'Msg24'
	--danh sach vat tu phat sinh theo ngay
	INSERT INTO #V_DmVt(stt, ma_vt, ten_vt, ngay_ct)
	SELECT ROW_NUMBER() OVER(ORDER BY c.ma_vt, c.ngay_ct) as stt,
		 c.ma_vt, d.ten_vt, c.ngay_ct
	FROM #v_cttmp c JOIN dmvt d ON c.ma_vt = d.ma_vt
	WHERE nxt = 2
	GROUP BY c.ma_vt, d.ten_vt, c.ngay_ct
	ORDER BY c.ma_vt, c.ngay_ct
	
	--#MSG#
	PRINT 'Msg25'
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];3 --tinh_cdntxt
	@Year udt_nam,
	@Period int,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN
	DECLARE @Ma_ct_pncp udt_ma_ct_list
	SET @Ma_ct_pncp = 'PNC'
	--danh sach phieu nhap
	SELECT stt_rec, stt_rec0, ma_vt,
		MAX(stt_rec_pn) as stt_rec_pn, MAX(nxt) nxt, MAX(ct_dc) as ct_dc, 
		MAX(stt_ntxt0) as stt_ntxt0,MAX(ngay_ct) as ngay_ct, 
		MAX(ma_ct) as ma_ct, MAX(so_ct) as so_ct, MAX(ma_nt) as ma_nt,
		MAX(ma_kho) as ma_kho, MAX(ma_khon) as ma_khon, 
		SUM(so_luong) as so_luong, SUM(gia) as gia, SUM(gia_nt) gia_nt,
		SUM(tien0) as tien0, SUM(tien_nt0) as tien_nt0, SUM(cp) as cp, SUM(cp_nt) as cp_nt, 
		SUM(tien) as tien, SUM(tien_nt) as tien_nt,MAX(px_co_gia) as px_co_gia, 0 as pn_co_gia,
		MAX(dien_giai) dien_giai, MAX(ngay_lct) ngay_lct, 
		MAX(status) status, MAX(ma_qs) ma_qs
	INTO #V_PNTmp
	FROM #V_cttmp
	WHERE nxt = 1
	GROUP BY stt_rec,stt_rec0,ma_vt
	
	
	UPDATE #V_PNTmp SET cp = 0, cp_nt = 0
	
	--cap nhat them chi phi cho cac phieu nhap
	;WITH v_ctcp
	AS
	(
		SELECT stt_rec_pn, stt_rec0, ma_vt, sum(tien) as tien_cp, sum(tien_nt) as tien_cp_nt 
			FROM #v_pntmp 
			WHERE dbo.InList(ma_ct, @Ma_ct_pncp, ',') = 1
			GROUP BY stt_rec_pn, stt_rec0, ma_vt
	)

	UPDATE #v_pntmp SET cp = t.tien_cp, cp_nt = t.tien_cp_nt
		FROM #v_pntmp c JOIN v_ctcp t ON c.stt_rec = t.stt_rec_pn AND c.stt_rec0 = t.stt_rec0
	----------------------------do so lieu ap cp--------------------------
	--SELECT * 
	--FROM #v_pntmp 
	--danh sach phieu nhap co kem chi phi
	SELECT c.*, stt_rec as stt_rec_nt, 
			d.stt_ctntxt as stt_ct, 
			cp as tien_cp,
			cp_nt as tien_cp_nt, 
			so_luong as ton, 
			tien + cp as du, 
			tien_nt + cp_nt as du_nt
		INTO #v_pntmp1
		FROM #v_pntmp c JOIN dmct d ON c.ma_ct = d.ma_ct
		WHERE (stt_rec_pn IS NULL OR RTRIM(stt_rec_pn) = '') and so_luong != 0

	UPDATE #v_pntmp1 SET pn_co_gia = ISNULL(CASE WHEN ct_dc = 1 THEN b.pn_co_gia ELSE 1 END,1)
	FROM #v_pntmp1 c LEFT JOIN cdntxt b ON c.stt_rec = b.stt_rec_nt AND c.stt_rec0 = b.stt_rec0
	-- xoa cac vat tu khong phai ntxt trong cdntxt
	DELETE cdntxt 
	FROM cdntxt c JOIN dmvt d ON c.ma_vt = d.ma_vt
	WHERE nam = @Year AND d.gia_ton != 3
	--xoa cac cdntxt phat sinh trong ky tinh gia
	DELETE cdntxt 
	FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	WHERE c.nam = @Year AND ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND NOT (c.ma_ct IS NULL OR RTRIM(c.ma_ct) = '')

	--lay luong ton cua cdntxt theo ky	
	UPDATE cdntxt SET 
		ton_kho13 = CASE WHEN @Period = 1 THEN ton_kho01
						WHEN @Period = 2 THEN ton_kho02
						WHEN @Period = 3 THEN ton_kho03
						WHEN @Period = 4 THEN ton_kho04
						WHEN @Period = 5 THEN ton_kho05
						WHEN @Period = 6 THEN ton_kho06
						WHEN @Period = 7 THEN ton_kho07
						WHEN @Period = 8 THEN ton_kho08
						WHEN @Period = 9 THEN ton_kho09
						WHEN @Period = 10 THEN ton_kho10
						WHEN @Period = 11 THEN ton_kho11
						WHEN @Period = 12 THEN ton_kho12
						ELSE 0 END,
		so_du13 = CASE WHEN @Period = 1 THEN so_du01
						WHEN @Period = 2 THEN so_du02
						WHEN @Period = 3 THEN so_du03
						WHEN @Period = 4 THEN so_du04
						WHEN @Period = 5 THEN so_du05
						WHEN @Period = 6 THEN so_du06
						WHEN @Period = 7 THEN so_du07
						WHEN @Period = 8 THEN so_du08
						WHEN @Period = 9 THEN so_du09
						WHEN @Period = 10 THEN so_du10
						WHEN @Period = 11 THEN so_du11
						WHEN @Period = 12 THEN so_du12
						ELSE 0 END,
		so_du_nt13 = CASE WHEN @Period = 1 THEN so_du_nt01
						WHEN @Period = 2 THEN so_du_nt02
						WHEN @Period = 3 THEN so_du_nt03
						WHEN @Period = 4 THEN so_du_nt04
						WHEN @Period = 5 THEN so_du_nt05
						WHEN @Period = 6 THEN so_du_nt06
						WHEN @Period = 7 THEN so_du_nt07
						WHEN @Period = 8 THEN so_du_nt08
						WHEN @Period = 9 THEN so_du_nt09
						WHEN @Period = 10 THEN so_du_nt10
						WHEN @Period = 11 THEN so_du_nt11
						WHEN @Period = 12 THEN so_du_nt12
						ELSE 0 END						
	FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	WHERE nam = @Year
	
	--select @Period,CASE WHEN @Period = 1 THEN ton_kho01
	--					WHEN @Period = 2 THEN ton_kho02
	--					WHEN @Period = 3 THEN ton_kho03
	--					WHEN @Period = 4 THEN ton_kho04
	--					WHEN @Period = 5 THEN ton_kho05
	--					WHEN @Period = 6 THEN ton_kho06
	--					WHEN @Period = 7 THEN ton_kho07
	--					WHEN @Period = 8 THEN ton_kho08
	--					WHEN @Period = 9 THEN ton_kho09
	--					WHEN @Period = 10 THEN ton_kho10
	--					WHEN @Period = 11 THEN ton_kho11
	--					WHEN @Period = 12 THEN ton_kho12
	--					ELSE 0 END,
	--	CASE WHEN @Period = 1 THEN so_du01
	--					WHEN @Period = 2 THEN so_du02
	--					WHEN @Period = 3 THEN so_du03
	--					WHEN @Period = 4 THEN so_du04
	--					WHEN @Period = 5 THEN so_du05
	--					WHEN @Period = 6 THEN so_du06
	--					WHEN @Period = 7 THEN so_du07
	--					WHEN @Period = 8 THEN so_du08
	--					WHEN @Period = 9 THEN so_du09
	--					WHEN @Period = 10 THEN so_du10
	--					WHEN @Period = 11 THEN so_du11
	--					WHEN @Period = 12 THEN so_du12
	--					ELSE 0 END,
	--	CASE WHEN @Period = 1 THEN so_du_nt01
	--					WHEN @Period = 2 THEN so_du_nt02
	--					WHEN @Period = 3 THEN so_du_nt03
	--					WHEN @Period = 4 THEN so_du_nt04
	--					WHEN @Period = 5 THEN so_du_nt05
	--					WHEN @Period = 6 THEN so_du_nt06
	--					WHEN @Period = 7 THEN so_du_nt07
	--					WHEN @Period = 8 THEN so_du_nt08
	--					WHEN @Period = 9 THEN so_du_nt09
	--					WHEN @Period = 10 THEN so_du_nt10
	--					WHEN @Period = 11 THEN so_du_nt11
	--					WHEN @Period = 12 THEN so_du_nt12
	--					ELSE 0 END,*					
	--FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	--WHERE nam = @Year 
	
	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id udt_user_id
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	----------------------------do so lieu them pn vao cdntxt--------------------------
	--SELECT @Year, stt_rec_nt, stt_rec0, pn_co_gia, ma_ct, 
	--	ngay_ct, so_ct, ma_kho, ma_vt, so_luong, ma_nt, 
	--	tien, tien_nt, tien_cp, tien_cp_nt, 
	--	CASE WHEN @Period = 1 THEN ton ELSE 0 END, CASE WHEN @Period = 1 THEN du ELSE 0 END, CASE WHEN @Period = 1 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 2 THEN ton ELSE 0 END, CASE WHEN @Period = 2 THEN du ELSE 0 END, CASE WHEN @Period = 2 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 3 THEN ton ELSE 0 END, CASE WHEN @Period = 3 THEN du ELSE 0 END, CASE WHEN @Period = 3 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 4 THEN ton ELSE 0 END, CASE WHEN @Period = 4 THEN du ELSE 0 END, CASE WHEN @Period = 4 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 5 THEN ton ELSE 0 END, CASE WHEN @Period = 5 THEN du ELSE 0 END, CASE WHEN @Period = 5 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 6 THEN ton ELSE 0 END, CASE WHEN @Period = 6 THEN du ELSE 0 END, CASE WHEN @Period = 6 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 7 THEN ton ELSE 0 END, CASE WHEN @Period = 7 THEN du ELSE 0 END, CASE WHEN @Period = 7 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 8 THEN ton ELSE 0 END, CASE WHEN @Period = 8 THEN du ELSE 0 END, CASE WHEN @Period = 8 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 9 THEN ton ELSE 0 END, CASE WHEN @Period = 9 THEN du ELSE 0 END, CASE WHEN @Period = 9 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 10 THEN ton ELSE 0 END, CASE WHEN @Period = 10 THEN du ELSE 0 END, CASE WHEN @Period = 10 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 11 THEN ton ELSE 0 END, CASE WHEN @Period = 11 THEN du ELSE 0 END, CASE WHEN @Period = 11 THEN du_nt ELSE 0 END,
	--	CASE WHEN @Period = 12 THEN ton ELSE 0 END, CASE WHEN @Period = 12 THEN du ELSE 0 END, CASE WHEN @Period = 12 THEN du_nt ELSE 0 END,
	--	ton, du, du_nt
	-- FROM #v_pntmp1
	--them cac cdntxt phat sinh trong ky tinh gia
	INSERT INTO cdntxt(nam, stt_rec_nt, stt_rec0, pn_co_gia, ma_ct,  
		ngay_ct, so_ct, ma_kho, ma_vt, so_luong, ma_nt, 
		tien, tien_nt, tien_cp, tien_cp_nt, 
		ton_kho01, so_du01, so_du_nt01, 
		ton_kho02, so_du02, so_du_nt02, 
		ton_kho03, so_du03, so_du_nt03, 
		ton_kho04, so_du04, so_du_nt04, 
		ton_kho05, so_du05, so_du_nt05, 
		ton_kho06, so_du06, so_du_nt06, 
		ton_kho07, so_du07, so_du_nt07, 
		ton_kho08, so_du08, so_du_nt08, 
		ton_kho09, so_du09, so_du_nt09, 
		ton_kho10, so_du10, so_du_nt10, 
		ton_kho11, so_du11, so_du_nt11, 
		ton_kho12, so_du12, so_du_nt12, 
		ton_kho13, so_du13, so_du_nt13,
		dien_giai, ngay_lct, status,ma_qs)
	SELECT @Year, stt_rec_nt, stt_rec0, pn_co_gia, ma_ct, 
		ngay_ct, so_ct, ma_kho, ma_vt, so_luong, ma_nt, 
		tien, tien_nt, tien_cp, tien_cp_nt, 
		CASE WHEN @Period = 1 THEN ton ELSE 0 END, CASE WHEN @Period = 1 THEN du ELSE 0 END, CASE WHEN @Period = 1 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 2 THEN ton ELSE 0 END, CASE WHEN @Period = 2 THEN du ELSE 0 END, CASE WHEN @Period = 2 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 3 THEN ton ELSE 0 END, CASE WHEN @Period = 3 THEN du ELSE 0 END, CASE WHEN @Period = 3 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 4 THEN ton ELSE 0 END, CASE WHEN @Period = 4 THEN du ELSE 0 END, CASE WHEN @Period = 4 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 5 THEN ton ELSE 0 END, CASE WHEN @Period = 5 THEN du ELSE 0 END, CASE WHEN @Period = 5 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 6 THEN ton ELSE 0 END, CASE WHEN @Period = 6 THEN du ELSE 0 END, CASE WHEN @Period = 6 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 7 THEN ton ELSE 0 END, CASE WHEN @Period = 7 THEN du ELSE 0 END, CASE WHEN @Period = 7 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 8 THEN ton ELSE 0 END, CASE WHEN @Period = 8 THEN du ELSE 0 END, CASE WHEN @Period = 8 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 9 THEN ton ELSE 0 END, CASE WHEN @Period = 9 THEN du ELSE 0 END, CASE WHEN @Period = 9 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 10 THEN ton ELSE 0 END, CASE WHEN @Period = 10 THEN du ELSE 0 END, CASE WHEN @Period = 10 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 11 THEN ton ELSE 0 END, CASE WHEN @Period = 11 THEN du ELSE 0 END, CASE WHEN @Period = 11 THEN du_nt ELSE 0 END,
		CASE WHEN @Period = 12 THEN ton ELSE 0 END, CASE WHEN @Period = 12 THEN du ELSE 0 END, CASE WHEN @Period = 12 THEN du_nt ELSE 0 END,
		ton, du, du_nt,
		dien_giai, ngay_lct, status,ma_qs
	 FROM #v_pntmp1
	 WHERE ma_ct != 'PNG' --Theo http://forum.fast.com.vn/showthread.php?t=16954 
	 
	 ----------------------------do so lieu them cdntxt--------------------------
	 --select * from cdntxt where nam = @Year
		--date, time, user_id, date0, time0, user_id0, status, ngay_sd
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];4 --TinhGiaPNDC
	@Year udt_nam,
	@Period int,
	@Ma_vt udt_para_ma_dm,
	@Ngay_ct udt_ngay_ct,
	@M_MA_NT0 udt_ma_nt
AS
BEGIN
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	DECLARE @Stt_rec_nt udt_stt_rec, @Stt_rec udt_stt_rec, @Stt_rec0 VARCHAR(50), @Stt_rec_pn udt_stt_rec
	DECLARE @Ma_ct udt_ma_ct, @Xuat_duoc INT

	DECLARE @Gia_ntxt CHAR(1)
	SELECT TOP 1 @Gia_ntxt = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_Gia_NTXT'
		
	--SELECT '#V_DcTmp', * FROM #V_DcTmp
	--SELECT 'TinhGiaXuatDC'
	DECLARE @Px_co_gia INT
	SELECT @Px_co_gia = px_co_gia 
	FROM #V_DcTmp
	WHERE ma_vt = @Ma_vt AND ngay_ct = @Ngay_ct
	
	IF @Px_co_gia IS NULL OR @Px_co_gia != 0
		RETURN
	--danh sach cac phieu dieu chuyen kho trong ngay
	SELECT DISTINCT IDENTITY(int, 1, 1) id, c.ma_kho, d.stt_ntxt as stt_kho, '1' as kho_dc
		INTO #V_khodctmp
	FROM #V_dctmp c JOIN dmkho d ON c.ma_kho = d.ma_kho
	WHERE ma_vt = @Ma_vt AND ngay_ct = @Ngay_ct 
	ORDER BY d.stt_ntxt
	
	--SELECT DISTINCT IDENTITY(int, 1, 1) id, c.ma_kho, d.stt_ntxt as stt_kho, '1' as kho_dc
	--INTO #V_khodctmp
	--FROM #V_dctmp c JOIN dmkho d ON c.ma_kho = d.ma_kho
	--WHERE ma_vt = @Ma_vt AND ngay_ct = @Ngay_ct
	
	--SELECT '#V_khodctmp', * FROM #V_khodctmp
	
	DECLARE @Ngay_ky1 udt_ngay_ct, @Ngay_ct0 udt_ngay_ct
	SELECT TOP 1 @Ngay_ky1 = ngay_ky1 FROM dmstt
	SET @Ngay_ct0 = @Ngay_ct
	IF @Gia_ntxt != '1'
		SET @Ngay_ct0 = DATEADD(MONTH, 1, @Ngay_ct - DAY(@Ngay_ct) + 1) - 1
	--danh sach ton cdntxt co the ap gia cho phieu dieu chuyen
	SELECT IDENTITY(INT, 1, 1) Idntxt, c.*, 0 as xuat_het, e.stt_ctntxt as stt_ctntxt0
	INTO #V_cdtmp
	FROM cdntxt c JOIN #V_khodctmp d ON c.ma_kho = d.ma_kho
					LEFT JOIN dmct e ON c.ma_ct = e.ma_ct
	WHERE nam = @Year AND ton_kho13 > 0
		AND ((ngay_ct BETWEEN @Ngay_ky1 AND @Ngay_ct0) OR ngay_sd = @Ngay_ky1)
	ORDER BY ngay_ct, so_ct,e.stt_ctntxt, stt_rec_nt, stt_rec0
	
	DECLARE @CountDC INT, @IdDc INT
	DECLARE @Ton_kho udt_so_luong
	DECLARE @So_luong udt_so_luong, @Tien udt_tien, @Tien_nt udt_tien_nt
	
	DECLARE @Ma_kho udt_para_ma_dm
	DECLARE @Count INT, @Id INT
	SELECT @Count = COUNT(kho_dc) FROM #V_khodctmp WHERE kho_dc = '1'
	IF @Count IS NULL
		SET @Count = 0
	SET @Id = 0
	SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
	FROM #V_khodctmp
	WHERE id > @Id
	
	WHILE @Count != 0
	BEGIN
		SELECT @CountDC = COUNT(1) 
		FROM #V_DcTmp
		WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho

		SET @IdDc = 0
		--chon 1 phieu dieu chuyen
		SELECT TOP 1 @IdDc = iddc, 
				@Stt_rec = stt_rec,
				@Stt_rec0 = stt_rec0,
				@So_luong = so_luong
			FROM #V_DcTmp
			WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
				AND iddc > @IdDc
			ORDER BY iddc
		SET @Tien = 0
		SET @Tien_nt = 0
		
		
		WHILE @CountDc != 0
		BEGIN
			PRINT '@CountDc:' + STR(@CountDc)
			--lay tong ton
			SELECT @Ton_kho = SUM(ISNULL(Ton_kho13,0))
			FROM #V_CdTmp
			WHERE xuat_het = 0 AND pn_co_gia = 1
				AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
			SELECT @Ton_kho = ISNULL(@Ton_kho,0)
			
			----------------------------do so lieu phieu dieu chuyen--------------------------
			--SELECT 'px',*
			--FROM #V_DcTmp
			--WHERE iddc = @IdDc
		
			----------------------------do so lieu cac pn co the ap cho phieu dieu chuyen--------------------------
			--SELECT 'pn',* 
			--FROM #V_CdTmp
			--WHERE xuat_het = 0 AND pn_co_gia = 1
			--	AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
				
			--SET @Ton_kho=ISNULL(@Ton_kho,0)
			-- neu so luong lon hon tong ton thi khong tinh nua
			IF @So_luong > @Ton_kho
			BEGIN
				INSERT INTO #Ds_Vtkxd(stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
							ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
							so_luong, gia, gia_nt,
							tien0, tien_nt0, cp, cp_nt, tien, tien_nt,px_co_gia)
				SELECT stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
						ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
						so_luong, gia, gia_nt,
						tien0, tien_nt0, cp, cp_nt, tien, tien_nt,px_co_gia
				FROM #V_DcTmp
				WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
					AND iddc >= @IdDc
				
				UPDATE #V_KhoDcTmp SET kho_dc = '0'
				WHERE id = @Id
				
				BREAK
			END
			
			--#MSG#
			PRINT 'sp: 40'
			--tinh tien va cap nhat lai cdntxt sau khi ap cho phieu dieu chuyen
			EXEC [dbo].[Ingia_ntxt];40 @Year, @Ma_kho, @Ma_vt, @Ngay_ct, @Iddc, @So_luong, @Tien OUTPUT, @Tien_nt OUTPUT
			--cap nhat tien va tinh gia cho phieu dieu chuyen
			UPDATE #V_DcTmp SET px_co_gia = 1,
				tien = @Tien, tien_nt = @Tien_nt,
				gia = CASE WHEN so_luong != 0 THEN ROUND(@Tien/so_luong, @Round_gia) ELSE 0 END,
				gia_nt = CASE WHEN so_luong != 0 THEN ROUND(@Tien_nt/so_luong, @Round_gia_nt) ELSE 0 END
			WHERE iddc = @IdDc

	
			SET @Stt_rec_pn = LEFT(@Stt_rec, 1) + 'PNE' + SUBSTRING(@Stt_rec, 5, LEN(@Stt_rec) - 4)			
			--cap nhat lai cdntxt truong hop da co xuat dc truoc do nen phai cong don them ve tru cho phan goc de co so ton hien tai
			UPDATE cdntxt SET 
				pn_co_gia = 1,
				ton_kho13 = ton_kho13 + @So_luong - so_luong,
				so_du13 = so_du13 + @Tien - tien, so_du_nt13 = so_du_nt13 + @Tien_nt - tien_nt
			WHERE stt_rec_nt = @Stt_rec_pn AND stt_rec0 = @Stt_rec0 and nam = @Year
			
			--select 1, ton_kho13,so_du13, *
			--from cdntxt
			--where stt_rec_nt = @Stt_rec_pn AND stt_rec0 = @Stt_rec0 and nam = @Year
			
			UPDATE #V_Cdtmp SET 
				pn_co_gia = 1,
				ton_kho13 = ton_kho13 + @So_luong - so_luong,
				so_du13 = so_du13 + @Tien - tien, so_du_nt13 = so_du_nt13 + @Tien_nt - tien_nt
			WHERE stt_rec_nt = @Stt_rec_pn AND stt_rec0 = @Stt_rec0
			
			--Cap nhat ct70
			UPDATE ct70 SET @Ma_ct = ma_ct,
				tien_xuat = @Tien, tien_nt_x = @Tien_nt,
				gia = CASE WHEN sl_xuat != 0 THEN ROUND(@Tien/sl_xuat, @Round_gia) ELSE 0 END,
				gia_nt = CASE WHEN sl_xuat != 0 THEN ROUND(@Tien_nt/sl_xuat, @Round_gia_nt) ELSE 0 END
			WHERE stt_rec = @Stt_rec AND stt_rec0 = @Stt_rec0
				AND sl_xuat != 0

			UPDATE ct70 SET 
				tien_nhap = @Tien, tien_nt_n = @Tien_nt, tien_xuat = 0, tien_nt_x = 0,
				gia = CASE WHEN sl_nhap != 0 THEN ROUND(@Tien/sl_nhap, @Round_gia) ELSE 0 END,
				gia_nt = CASE WHEN sl_nhap != 0 THEN ROUND(@Tien_nt/sl_nhap, @Round_gia_nt) ELSE 0 END
			WHERE stt_rec = @Stt_rec_pn AND stt_rec0 = @Stt_rec0
				AND sl_nhap != 0
				
			--update cho ct phieu dieu chuyen
			EXEC [dbo].[Ingia_ntxt];60 @Ma_ct, @Stt_rec, @Stt_rec0, @Tien, @Tien_nt, @Round_gia, @Round_gia_nt, @M_MA_NT0
			--dua phieu dieu chuyen vao danh sach can post
			IF NOT EXISTS (SELECT 1 FROM #PHLIST WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec)
			BEGIN
			INSERT INTO #PHLIST(stt_rec, ma_ct)
				VALUES(@Stt_rec,@Ma_ct)
			END
			--cap nhat lai tong phieu dieu chuyen hien thoi
			SELECT @CountDC = COUNT(1) 
			FROM #V_DcTmp
			WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
			-- lay phieu dieu chuyen tiep theo
			SELECT TOP 1 @IdDc = iddc, 
					@Stt_rec = stt_rec,
					@Stt_rec0 = stt_rec0,
					@So_luong = so_luong
				FROM #V_DcTmp
				WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
					AND iddc > @IdDc
				ORDER BY iddc
			SET @Tien = 0
			SET @Tien_nt = 0
		END
		--kiem tra co tinh tiep hay khong
		IF EXISTS(SELECT 1 FROM #V_DcTmp WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt)
			SET @Xuat_duoc = 0
		ELSE
		BEGIN
			SET @Xuat_duoc = 1
			UPDATE #V_KhoDcTmp SET kho_dc = '0'
				WHERE id = @Id
		END
		
		SELECT @Count = COUNT(kho_dc) FROM #V_khodctmp WHERE kho_dc = '1'
		IF @Count IS NULL OR @Count = 0
			BREAK
		
		IF @Xuat_duoc = 0
			SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
			FROM #V_khodctmp
			WHERE id = @Id + 1
		ELSE
			SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
			FROM #V_khodctmp
			WHERE id > @Id AND kho_dc = '1'
		
		IF @Id IS NULL
			RETURN
	END
END







GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];5 --TinhGiaXuat
	@Year udt_nam,
	@Period int,
	@Ma_vt udt_para_ma_dm,
	@Ngay_ct udt_ngay_ct,
	@M_MA_NT0 udt_para_ma_dm
AS
BEGIN
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	DECLARE @Stt_rec_nt udt_stt_rec, @Stt_rec udt_stt_rec, @Stt_rec0 VARCHAR(50), @Stt_rec_pn udt_stt_rec
	DECLARE @Ma_ct udt_ma_ct, @Xuat_duoc INT

	DECLARE @Gia_ntxt CHAR(1)
	SELECT TOP 1 @Gia_ntxt = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_Gia_NTXT'

	DECLARE @Px_co_gia INT
	SELECT @Px_co_gia = px_co_gia 
	FROM #V_PxTmp
	WHERE ma_vt = @Ma_vt AND ngay_ct = @Ngay_ct
	
	--#MSG#
	--SELECT 'TinhGiaXuat'
	----#BRW#
	--SELECT '#V_PxTmp', * FROm #V_PxTmp
	
	IF @Px_co_gia IS NULL OR @Px_co_gia != 0
		RETURN
	--lay danh sach phieu xuat
	SELECT DISTINCT IDENTITY(int, 1, 1) id, c.ma_kho, d.stt_ntxt as stt_kho, '1' as kho_px
	INTO #V_khotmp
	FROM #V_pxtmp c JOIN dmkho d ON c.ma_kho = d.ma_kho
	WHERE ma_vt = @Ma_vt AND ngay_ct = @Ngay_ct
	ORDER BY d.stt_ntxt
	
	DECLARE @Ngay_ky1 udt_ngay_ct, @Ngay_ct0 udt_ngay_ct
	SELECT TOP 1 @Ngay_ky1 = ngay_ky1 FROM dmstt
	SET @Ngay_ct0 = @Ngay_ct
	IF @Gia_ntxt != '1'
		SET @Ngay_ct0 = DATEADD(MONTH, 1, @Ngay_ct - DAY(@Ngay_ct) + 1) - 1
	--danh sach ton cdntxt co the ap cho phieu xuat
	SELECT IDENTITY(INT, 1, 1) Idntxt, c.*, 0 as xuat_het, e.stt_ctntxt as stt_ctntxt0
	INTO #V_cdtmp
	FROM cdntxt c JOIN #V_khotmp d ON c.ma_kho = d.ma_kho
					left join dmct e ON c.ma_ct = e.ma_ct
	WHERE nam = @Year AND ton_kho13 > 0
		AND ((ngay_ct BETWEEN @Ngay_ky1 AND @Ngay_ct0) OR ngay_sd = @Ngay_ky1)
	ORDER BY ngay_ct, so_ct, stt_rec_nt, stt_rec0
	
	----------------------------Do so lieu tong pn--------------------------
	--SELECT 1,* 
	--FROM #V_cdtmp 
		
	DECLARE @CountPx INT, @IdPx INT
	DECLARE @Ton_kho udt_so_luong
	DECLARE @So_luong udt_so_luong, @Tien udt_tien, @Tien_nt udt_tien_nt
	DECLARE @Ma_kho udt_para_ma_dm
	DECLARE @Count INT, @Id INT
	SELECT @Count = COUNT(kho_px) FROM #V_khotmp WHERE kho_px = '1'
	IF @Count IS NULL
		SET @Count = 0
	SET @Id = 0
	SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
	FROM #V_khotmp
	WHERE id > @Id	
	
	WHILE @Count != 0
	BEGIN
		--#MSG#
		PRINT '@Count: ' + STR(@Count)
		
		SELECT @CountPx = COUNT(1) 
		FROM #V_PxTmp
		WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
		--lay phieu xuat dau tien
		SET @IdPx = 0
		SELECT TOP 1 @IdPx = IdPx, 
				@Stt_rec = stt_rec,
				@Stt_rec0 = stt_rec0,
				@So_luong = so_luong
			FROM #V_PxTmp
			WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
				AND IdPx > @IdPx
			ORDER BY IdPx
		SET @Tien = 0
		SET @Tien_nt = 0

		
		WHILE @CountPx != 0
		BEGIN
			--#MSG#
			PRINT '@CountPx: ' + STR(@Count)
			
			--SELECT @CountPx CountPx
			--tong ton
			SELECT @Ton_kho = SUM(ISNULL(Ton_kho13,0))
			FROM #V_CdTmp
			WHERE xuat_het = 0 AND pn_co_gia = 1
				AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
			SELECT @Ton_kho = ISNULL(@Ton_kho,0)
					----------------------------Do so lieu px--------------------------
			--SELECT 'px',* 
			--FROM #V_PxTmp 
			--WHERE IDPX = @IdPx
		
			----------------------------Do so lieu pn co the tinh cho px--------------------------
			--SELECT 'pn',* 
			--FROM #V_CdTmp
			--WHERE xuat_het = 0 AND pn_co_gia = 1
			--	AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
			--neu so luong lon hon tong ton kho thi khong tinh nua
			IF @So_luong > @Ton_kho
			BEGIN			
				INSERT INTO #Ds_Vtkxd(stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
							ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
							so_luong, gia, gia_nt,
							tien0, tien_nt0, cp, cp_nt, tien, tien_nt,px_co_gia)
				SELECT stt_rec, stt_rec0, stt_rec_pn, nxt, ct_dc, stt_ntxt0,
						ngay_ct, ma_ct, so_ct, ma_nt, ma_kho, ma_khon, ma_vt, 
						so_luong, gia, gia_nt,
						tien0, tien_nt0, cp, cp_nt, tien, tien_nt,px_co_gia
				FROM #V_PxTmp 
				WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
				AND IdPx >= @IdPx
				
				UPDATE #V_khotmp SET kho_px = ''
				WHERE id = @Id
				
				BREAK;
			END
			--tinh tien cho phieu xuat va cap nhat cdnxt sau khi tinh tien cho phieu xuat
			EXEC [dbo].[Ingia_ntxt];40 @Year, @Ma_kho, @Ma_vt, @Ngay_ct, @IdPx, @So_luong, @Tien OUTPUT, @Tien_nt OUTPUT
			--ap tien va tinh gia cho phieu xuat
			UPDATE #V_PxTmp SET px_co_gia = 1,
				tien = @Tien, tien_nt = @Tien_nt,
				gia = CASE WHEN so_luong != 0 THEN ROUND(@Tien/so_luong, @Round_gia) ELSE 0 END,
				gia_nt = CASE WHEN so_luong != 0 THEN ROUND(@Tien_nt/so_luong, @Round_gia_nt) ELSE 0 END
			WHERE IdPx = @IdPx
			
			--SELECT @Tien tien
			
			--Cap nhat ct70

			UPDATE ct70 SET @Ma_ct = ma_ct,
				tien_xuat = @Tien, tien_nt_x = @Tien_nt,
				gia = CASE WHEN sl_xuat != 0 THEN ROUND(@Tien/sl_xuat, @Round_gia) ELSE 0 END,
				gia_nt = CASE WHEN sl_xuat != 0 THEN ROUND(@Tien_nt/sl_xuat, @Round_gia_nt) ELSE 0 END
			WHERE stt_rec = @Stt_rec AND stt_rec0 = @Stt_rec0
				AND sl_xuat != 0
			
			--Start Dvt1
			UPDATE ct70 SET gia1 = ROUND(c.gia*isnull(c.he_so1,0), @Round_gia),
				gia_nt1 = ROUND(c.gia_nt*isnull(c.he_so1,0), @Round_gia_nt)
			FROM CT70 c JOIN DMVT as b ON c.ma_vt = b.ma_vt
			WHERE c.stt_rec = @Stt_rec AND c.stt_rec0 = @Stt_rec0
				AND c.sl_xuat != 0 AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt1))
			--End Dvt1
	
			--select * 
			--from ct70
			--WHERE stt_rec = @Stt_rec AND stt_rec0 = @Stt_rec0
			
			----------------------------Do so lieu ap vao px--------------------------
			--SELECT @Ma_ct, @Stt_rec, @Stt_rec0, @Tien, @Tien_nt
			--select @Ma_ct,@Stt_rec,@Stt_rec0,@Tien,@Tien_nt,@Round_gia,@Round_gia_nt,@M_MA_NT0
			--cap nhat cho ct
			EXEC [dbo].[Ingia_ntxt];60 @Ma_ct, @Stt_rec, @Stt_rec0, @Tien, @Tien_nt, @Round_gia, @Round_gia_nt, @M_MA_NT0
			--dua phieu xuat vao danh sach can post
			IF NOT EXISTS (SELECT 1 FROM #PHLIST WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec)
			BEGIN
			INSERT INTO #PHLIST(stt_rec, ma_ct)
				VALUES(@Stt_rec,@Ma_ct)
			END
			--tong phieu xuat chua ap gia
			SELECT @CountPx = COUNT(1) 
			FROM #V_PxTmp
			WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
			--lay phieu xuat tiep theo
			SELECT TOP 1 @IdPx = IdPx, 
					@Stt_rec = stt_rec,
					@Stt_rec0 = stt_rec0,
					@So_luong = so_luong
				FROM #V_PxTmp
				WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_vt = @Ma_vt AND ma_kho = @Ma_kho
					AND IdPx > @IdPx
				ORDER BY IdPx
			SET @Tien = 0
			SET @Tien_nt = 0
		END
		--kiem tra de tiep tuc tinh tiep
		IF EXISTS(SELECT 1 FROM #V_PxTmp WHERE px_co_gia = 0 AND ngay_ct = @Ngay_ct AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt)
			SET @Xuat_duoc = 0
		ELSE
		BEGIN
			SET @Xuat_duoc = 1
			UPDATE #V_khotmp SET kho_px = ''
				WHERE id = @Id
		END
		
		SELECT @Count = COUNT(kho_px) FROM #V_khotmp WHERE kho_px = '1'
		IF @Count IS NULL OR @Count = 0
			BREAK
		IF @Xuat_duoc = 0
			SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
			FROM #V_khotmp
			WHERE id = @Id + 1
		ELSE
			SELECT TOP 1 @Id = id, @Ma_kho = ma_kho
			FROM #V_khotmp
			WHERE id > @Id AND kho_px = '1'
		
		IF @Id IS NULL
			RETURN
	END
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];6 
	@Year udt_nam,
	@Period int,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct
AS
BEGIN
	--neu parameter menu la 1 thi tu ket chuyen sang nam sau. Nguoc lai khach hang tu ket chuyet tay(akhai 20141209)
	IF @Period = 12 
		IF NOT EXISTS (SELECT 1 FROM command where menu_id like '08.01.13' and parameter LIKE '1')
			RETURN;
	
	DECLARE @Ngay udt_ngay_ct
	SET @Ngay = DATEADD(MONTH, 1, @Ngay_ct1) - 1
	
	IF @Period = 12 
	BEGIN
		SET @Period = 1;
		SET @Year = @Year + 1;
	END
	ELSE
		SET @Period = @Period + 1;
	
	--select * 
	--FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	--WHERE ngay_ct <= @Ngay AND (nam = @Year OR nam = 0)
	--neu chuyen so du sang thang 1 thi kiem tra neu chua tao dong so du nam sau se insert them vo
	IF @Period = 1 AND EXISTS(select 1 from #DmvtTmp WHERE NOT EXISTS(SELECT 1 FROM cdntxt c WHERE ngay_ct <= @Ngay AND (nam = @Year) AND #DmvtTmp.ma_vt = c.ma_vt))
	BEGIN
		INSERT INTO cdntxt(nam, stt_rec_nt, stt_rec0, pn_co_gia, ma_ct,  
			ngay_ct, so_ct, ma_kho, ma_vt, so_luong, ma_nt, 
			tien, tien_nt, tien_cp, tien_cp_nt, 
			ton_kho01, so_du01, so_du_nt01, 
			ton_kho02, so_du02, so_du_nt02, 
			ton_kho03, so_du03, so_du_nt03, 
			ton_kho04, so_du04, so_du_nt04, 
			ton_kho05, so_du05, so_du_nt05, 
			ton_kho06, so_du06, so_du_nt06, 
			ton_kho07, so_du07, so_du_nt07, 
			ton_kho08, so_du08, so_du_nt08, 
			ton_kho09, so_du09, so_du_nt09, 
			ton_kho10, so_du10, so_du_nt10, 
			ton_kho11, so_du11, so_du_nt11, 
			ton_kho12, so_du12, so_du_nt12, 
			ton_kho13, so_du13, so_du_nt13)
		SELECT @Year, a.stt_rec_nt, a.stt_rec0, a.pn_co_gia, a.ma_ct, 
			a.ngay_ct, a.so_ct, a.ma_kho, a.ma_vt, a.so_luong, a.ma_nt, 
			a.tien, a.tien_nt, a.tien_cp, a.tien_cp_nt, 
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			0, 0, 0,
			a.ton_kho13, a.so_du13, a.so_du_nt13
		 FROM cdntxt a JOIN #DmvtTmp d ON a.ma_vt = d.ma_vt
		WHERE a.ngay_ct <= @Ngay AND (a.nam = @Year - 1) AND NOT EXISTS(SELECT 1 FROM cdntxt b WHERE b.nam = @Year AND a.stt_rec_nt = b.stt_rec_nt)
	END
	
	UPDATE cdntxt SET
		ton_kho01 = CASE WHEN @Period = 1 THEN ton_kho13 ELSE ton_kho01 END,
		so_du01 = CASE WHEN @Period = 1 THEN so_du13 ELSE so_du01 END,
		so_du_nt01 = CASE WHEN @Period = 1 THEN so_du_nt13 ELSE so_du_nt01 END,
		ton_kho02 = CASE WHEN @Period = 2 THEN ton_kho13 ELSE ton_kho02 END,
		so_du02 = CASE WHEN @Period = 2 THEN so_du13 ELSE so_du02 END,
		so_du_nt02 = CASE WHEN @Period = 2 THEN so_du_nt13 ELSE so_du_nt02 END,
		ton_kho03 = CASE WHEN @Period = 3 THEN ton_kho13 ELSE ton_kho03 END,
		so_du03 = CASE WHEN @Period = 3 THEN so_du13 ELSE so_du03 END,
		so_du_nt03 = CASE WHEN @Period = 3 THEN so_du_nt13 ELSE so_du_nt03 END,
		ton_kho04 = CASE WHEN @Period = 4 THEN ton_kho13 ELSE ton_kho04 END,
		so_du04 = CASE WHEN @Period = 4 THEN so_du13 ELSE so_du04 END,
		so_du_nt04 = CASE WHEN @Period = 4 THEN so_du_nt13 ELSE so_du_nt04 END,
		ton_kho05 = CASE WHEN @Period = 5 THEN ton_kho13 ELSE ton_kho05 END,
		so_du05 = CASE WHEN @Period = 5 THEN so_du13 ELSE so_du05 END,
		so_du_nt05 = CASE WHEN @Period = 5 THEN so_du_nt13 ELSE so_du_nt05 END,
		ton_kho06 = CASE WHEN @Period = 6 THEN ton_kho13 ELSE ton_kho06 END,
		so_du06 = CASE WHEN @Period = 6 THEN so_du13 ELSE so_du06 END,
		so_du_nt06 = CASE WHEN @Period = 6 THEN so_du_nt13 ELSE so_du_nt06 END,
		ton_kho07 = CASE WHEN @Period = 7 THEN ton_kho13 ELSE ton_kho07 END,
		so_du07 = CASE WHEN @Period = 7 THEN so_du13 ELSE so_du07 END,
		so_du_nt07 = CASE WHEN @Period = 7 THEN so_du_nt13 ELSE so_du_nt07 END,
		ton_kho08 = CASE WHEN @Period = 8 THEN ton_kho13 ELSE ton_kho08 END,
		so_du08 = CASE WHEN @Period = 8 THEN so_du13 ELSE so_du08 END,
		so_du_nt08 = CASE WHEN @Period = 8 THEN so_du_nt13 ELSE so_du_nt08 END,
		ton_kho09 = CASE WHEN @Period = 9 THEN ton_kho13 ELSE ton_kho09 END,
		so_du09 = CASE WHEN @Period = 9 THEN so_du13 ELSE so_du09 END,
		so_du_nt09 = CASE WHEN @Period = 9 THEN so_du_nt13 ELSE so_du_nt09 END,
		ton_kho10 = CASE WHEN @Period = 10 THEN ton_kho13 ELSE ton_kho10 END,
		so_du10 = CASE WHEN @Period = 10 THEN so_du13 ELSE so_du10 END,
		so_du_nt10 = CASE WHEN @Period = 10 THEN so_du_nt13 ELSE so_du_nt10 END,
		ton_kho11 = CASE WHEN @Period = 11 THEN ton_kho13 ELSE ton_kho11 END,
		so_du11 = CASE WHEN @Period = 11 THEN so_du13 ELSE so_du11 END,
		so_du_nt11 = CASE WHEN @Period = 11 THEN so_du_nt13 ELSE so_du_nt11 END,
		ton_kho12 = CASE WHEN @Period = 12 THEN ton_kho13 ELSE ton_kho12 END,
		so_du12 = CASE WHEN @Period = 12 THEN so_du13 ELSE so_du12 END,
		so_du_nt12 = CASE WHEN @Period = 12 THEN so_du_nt13 ELSE so_du_nt12 END
	FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	WHERE ngay_ct <= @Ngay AND (nam = @Year OR nam = 0)
	

END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];7 
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Tinh_giatb Int,
	@M_MA_NT0 udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN
	DECLARE @No INT, @Count INT, @Stt_rec udt_stt_rec, @Ma_ct udt_ma_ct
	DECLARE @Tien udt_tien, @Tien_nt udt_tien_nt
	DECLARE @Cmd NVARCHAR(MAX)
	
	SELECT IDENTITY(INT, 1, 1) stt, c.stt_rec, c.ma_ct, 
		SUM(tien_nt_n + tien_nt_x) as t_tien_nt , 
		SUM(tien_nhap + tien_xuat) as t_tien
	INTO #k_ct70tmp
	FROM ct70 c JOIN #DmvtTmp d ON c.ma_vt LIKE d.ma_vt
	WHERE  c.ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 AND nxt = 2
		AND (@Ma_dvcs = '' OR c.ma_dvcs = @Ma_dvcs)
	GROUP BY c.stt_rec, c.ma_ct
	
	----#BRW#
	--SELECT '#k_ct70tmp', * FROM #k_ct70tmp
	
	SET @Count = @@ROWCOUNT
	SET @No = 1
	
	WHILE @No <= @Count
	BEGIN
		SELECT @Ma_ct = ma_ct, @Stt_rec = stt_rec,
			@Tien = t_tien, @Tien_nt = t_tien_nt
		FROM #k_ct70tmp
		WHERE stt = @No
		--cap nhat cho ph cac phieu xuat
		EXEC [dbo].[Ingia_ntxt];61 @Ma_ct, @Stt_rec, @Tien, @Tien_nt, @M_MA_NT0
		IF @Tinh_giatb != 1
		BEGIN
			--select @Stt_rec,@Ma_ct
			--dua vao danh sach can post
			EXEC [dbo].[Ingia_ntxt];80 @Ma_ct, @Stt_rec
		END
		SET @No = @No + 1
	END	
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];8 
	@Year int,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Tinh_giatb Int,
	@M_MA_NT0 udt_ma_nt,
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN
	DECLARE @No INT, @Count INT, @Stt_rec udt_stt_Rec, @Stt_rec0 VARCHAR(50), @Ma_ct udt_ma_ct
	DECLARE @Tien udt_tien, @Tien_nt udt_tien_nt
	DECLARE @Tien_cl udt_tien, @Tien_nt_cl udt_tien_nt
	DECLARE @ma_vt udt_para_ma_dm, @ma_kho udt_para_ma_dm
	DECLARE @Round_Gia INT, @Round_Gia_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	
	SELECT ma_kho, ma_vt,so_luong,tien,tien_nt
		INTO #TmpSdckvtcl
	FROM cdntxt
	WHERE 1=0
	
	DECLARE @dkWhere nvarchar(max)
	SET @dkWhere = 'ma_vt IN (SELECT ma_vt FROM #DmvtTmp)'
	--lay ton cuoi
	EXEC [dbo].GetSDTonKho 1, @Ngay_ct2, @dkWhere, 'INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt,so_luong,tien,tien_nt)';
	--chi lay cac ton het so luong ma van con tien
	DELETE #TmpSdckvtcl WHERE (tien = 0 AND tien_nt = 0) OR so_luong != 0
	
	;WITH cte AS
	(
	   SELECT c.stt_rec, c.stt_rec0, c.ma_ct, c.ma_vt, c.ma_kho,e.stt_ctntxt,
			 c.tien_xuat, c.tien_nt_x, f.tien,f.tien_nt,
			 ROW_NUMBER() OVER (PARTITION BY c.ma_vt,c.ma_kho ORDER BY ngay_ct DESC ,stt_ctntxt DESC) AS rn
	   FROM ct70 c JOIN #DmvtTmp d ON c.ma_vt LIKE d.ma_vt
					JOIN dmct e on c.ma_ct = e.ma_ct
					JOIN #TmpSdckvtcl f ON c.ma_vt = f.ma_vt AND c.ma_kho = f.ma_kho
	   WHERE  c.ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 AND nxt = 2
			AND (@Ma_dvcs = '' OR c.ma_dvcs = @Ma_dvcs)
	)
	--lay phieu dau tien
	SELECT IDENTITY(INT,1,1) AS id, *
		INTO #tbCL
	FROM cte
	WHERE rn = 1
	
	SELECT @Count = Count(1), @No = 1
	FROM #tbCL
	WHILE @No <= @Count
	BEGIN
		--ap tien chenh lech vao phieu dau tien
		SELECT @Stt_rec = stt_rec, @Stt_rec0 = stt_rec0,
				@Ma_ct = ma_ct, @Tien = tien_xuat + tien, @Tien_nt = tien_nt_x + tien_nt,
				@Tien_cl = tien, @Tien_nt_cl = tien_nt_x,
				@ma_vt = ma_vt, @ma_kho = ma_kho
		FROM #tbCL
		WHERE id = @No
		
		UPDATE cdntxt SET
				so_du13 = 0,
				so_du_nt13 = 0
		WHERE nam = @Year AND ma_vt LIKE @ma_vt AND ma_kho LIKE @ma_kho AND ton_kho13 = 0 AND (so_du13 != 0 OR so_du_nt13 != 0)
		
		--select  @Stt_rec, @Stt_rec0, @Tien, @Tien_nt
		--ap cho ct70
		UPDATE ct70 
		SET gia = ROUND(@Tien/sl_xuat,@Round_gia),
			gia_nt = ROUND(@Tien_nt/sl_xuat,@Round_gia_nt),
			tien_xuat = @Tien, 
			tien_nt_x = @Tien_nt
		WHERE stt_rec = @Stt_rec AND stt_rec0 = @Stt_rec0
			AND sl_xuat != 0
		
		--Start Dvt1
		UPDATE ct70 
		SET gia1 = ROUND(c.gia*isnull(c.he_so1,0),@Round_gia),
			gia_nt1 = ROUND(c.gia_nt*isnull(c.he_so1,0),@Round_gia_nt)
		FROM c70 c JOIN DMVT as b ON c.ma_vt = b.ma_vt
		WHERE c.stt_rec = @Stt_rec AND c.stt_rec0 = @Stt_rec0
			AND c.sl_xuat != 0 AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt1))
		--End Dvt1	
		--cho cho ct phieu xuat
		EXEC [dbo].[Ingia_ntxt];60 @Ma_ct, @Stt_rec, @Stt_rec0, @Tien, @Tien_nt, @Round_gia, @Round_gia_nt, @M_MA_NT0
		
		SET @No = @No + 1;
	END
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];40
	@Year udt_nam,
	@Ma_kho udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ngay_ct udt_ngay_ct,
	@IdPx INT,
	@So_luong udt_so_luong,
	@Tien udt_tien OUTPUT,
	@Tien_nt udt_tien_nt OUTPUT
AS
BEGIN

	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Stt_rec_nt udt_stt_rec, @Stt_rec0 VARCHAR(50)
	DECLARE @Ton_kho13 udt_so_luong, @Du13 udt_tien, @Du_nt13 udt_tien_nt
	DECLARE @Tien_ udt_tien, @Tien_nt_ udt_tien_nt
	DECLARE @Gia_ udt_gia, @Gia_nt_ udt_gia_nt
	DECLARE @IdNtxt INT, @Test INT
	
	SET @Test = NULL
	--chon 1 phieu nhap dau tien de tinh 
	SELECT TOP 1 @IdNtxt = Idntxt, @Test = 1,
		@Stt_rec_nt = stt_rec_nt, @Stt_rec0 = stt_rec0,
		@Ton_kho13 = ton_kho13, @Du13 = so_du13, @Du_nt13 = so_du_nt13
	FROM #V_Cdtmp
	WHERE xuat_het = 0 AND pn_co_gia = 1 
		AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
	ORDER BY ngay_ct, stt_ctntxt0, so_ct, stt_rec_nt, stt_rec0
	--neu khong con thi ngung khong lam
	IF @Test IS NULL
		RETURN
	--lap lai den khi so luong = 0
	WHILE @So_luong > 0
	BEGIN
		PRINT '@So_luong: ' + STR(@So_luong)
		PRINT '@Ton_kho13:' + STR(@Ton_kho13)
		--truong hop ton kho lon hon hay bang so luong
		IF @Ton_kho13 >= @So_luong
		BEGIN
			SET @Tien_ = @Du13
			SET @Gia_ =	ROUND(@Tien_/@Ton_kho13, @Round_gia)
			SET @Tien_nt_ = @Du_nt13
			SET @Gia_nt_ =	ROUND(@Tien_nt_/@Ton_kho13, @Round_gia_nt)
			--truong hop ton kho lon hon 
			IF @Ton_kho13 > @So_luong
			BEGIN
				SET @Tien = @Tien + ROUND(@Gia_ * @So_luong, @Round)
				SET @Tien_nt = @Tien_nt + ROUND(@Gia_nt_ * @So_luong, @Round_nt)
				
				UPDATE #V_CdTmp SET @Ton_kho13 = ton_kho13 = ton_kho13 - @So_luong,
					@Du13 = so_du13 = so_du13 - ROUND(@Gia_ * @So_luong, @Round),
					@Du_nt13 = so_du_nt13 = so_du_nt13 - ROUND(@Gia_nt_ * @So_luong, @Round_nt)
				WHERE idntxt = @IdNtxt
			END
			--truong hop ton kho bang thi xuat het tien khong can tinh gia
			ELSE
			BEGIN
				SET @Tien = @Tien + @Du13
				SET @Tien_nt = @Tien_nt + @Du_nt13
				
				UPDATE #V_CdTmp SET @Ton_kho13 = ton_kho13 = ton_kho13 - @So_luong,
					@Du13 = so_du13 = 0,
					@Du_nt13 = so_du_nt13 = 0
				WHERE idntxt = @IdNtxt
			END
			
			UPDATE #V_CdTmp
			SET xuat_het = 1
			WHERE idntxt = @IdNtxt AND ton_kho13 = 0
			
			PRINT 'Update cdntxt'

			SET @So_luong = 0
			--select 2,ton_kho13,so_du13
			--from cdntxt
			--WHERE stt_rec_nt = @Stt_rec_nt AND stt_rec0 = @Stt_rec0 AND nam = @Year
			UPDATE cdntxt SET --nam = @Year,
				ton_kho13 = @Ton_kho13,
				so_du13 = @Du13,
				so_du_nt13 = @Du_nt13
			WHERE stt_rec_nt = @Stt_rec_nt AND stt_rec0 = @Stt_rec0 AND nam = @Year
			
			
			BREAK
		END
		--truong hop ton khac 0 va nho hon so luong
		IF @Ton_kho13 != 0 AND @Ton_kho13 < @So_luong
		BEGIN
			SET @Tien_ = @Du13
			SET @Gia_ =	ROUND(@Tien_/@Ton_kho13, @Round_gia)
			SET @Tien_nt_ = @Du_nt13
			SET @Gia_nt_ =	ROUND(@Tien_nt_/@Ton_kho13, @Round_gia_nt)


			SET @Tien = @Tien + @Du13
			SET @Tien_nt = @Tien_nt + @Du_nt13
			SET @So_luong = @So_luong - @Ton_kho13
			--xet ton bang 0
			UPDATE #V_CdTmp SET @Ton_kho13 = ton_kho13 = 0, @Du13 = so_du13 = 0, @Du_nt13 = so_du_nt13 = 0,
				xuat_het = 1
			WHERE idntxt = @IdNtxt
			
			--select 3,ton_kho13,so_du13
			--from cdntxt
			--WHERE stt_rec_nt = @Stt_rec_nt AND stt_rec0 = @Stt_rec0 and nam = @Year
			
			UPDATE cdntxt SET 
				ton_kho13 = @Ton_kho13,
				so_du13 = @Du13,
				so_du_nt13 = @Du_nt13
			WHERE stt_rec_nt = @Stt_rec_nt AND stt_rec0 = @Stt_rec0 and nam = @Year
				
			
			IF @Ton_kho13 = @So_luong
				BREAK
			ELSE
			BEGIN
				--lay phieu ton tiep theo
				SET @Test = NULL
				SELECT TOP 1 @IdNtxt = Idntxt, @Test = 1,
					@Stt_rec_nt = stt_rec_nt, @Stt_rec0 = stt_rec0,
					@Ton_kho13 = ton_kho13, @Du13 = so_du13, @Du_nt13 = so_du_nt13
				FROM #V_Cdtmp
				WHERE xuat_het = 0 AND pn_co_gia = 1 
					AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
				ORDER BY ngay_ct, so_ct

				IF @Test IS NULL
					RETURN
			END
		END
		PRINT '@IdNtxt:' + STR(@IdNtxt)
		--SELECT * FROM #V_Cdtmp
		--truong hop ton = 0 va nho hon so luong
		IF @Ton_kho13 = 0 AND @Ton_kho13 < @So_luong
		BEGIN
			UPDATE #V_CdTmp SET @Ton_kho13 = ton_kho13 = 0, @Du13 = so_du13 = 0, @Du_nt13 = so_du_nt13 = 0,
				xuat_het = 1
			WHERE idntxt = @IdNtxt
			--lay phieu tiep theo
			SET @Test = NULL
			SELECT TOP 1 @IdNtxt = Idntxt, @Test = 1,
				@Stt_rec_nt = stt_rec_nt, @Stt_rec0 = stt_rec0,
				@Ton_kho13 = ton_kho13, @Du13 = so_du13, @Du_nt13 = so_du_nt13
			FROM #V_Cdtmp
			WHERE idntxt > @IdNtxt
				AND xuat_het = 0 AND pn_co_gia = 1 
				AND ma_kho = @Ma_kho AND ma_vt = @Ma_vt
			IF @Test IS NULL
				RETURN 
		END
		--PRINT '@IdNtxt:' + STR(@IdNtxt)
	END
END





GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];60
	@Ma_ct udt_para_ma_dm,
	@Stt_rec udt_stt_rec,
	@Stt_rec0 VARCHAR(50),
	@Tien udt_tien,
	@Tien_nt udt_tien_nt,
	@Round_Gia INT, @Round_Gia_nt INT, @M_MA_NT0 udt_para_ma_dm
AS
BEGIN
	IF @Ma_ct IS NULL OR RTRIM(@Ma_ct) = ''
		RETURN
		
	DECLARE @Cmd NVARCHAR(MAX), @Ph VARCHAR(50), @Ct VARCHAR(50), @Para NVARCHAR(MAX)
	
	SELECT @Ph = RTRIM(m_phdbf), @Ct = RTRIM(m_ctdbf) FROM dmct WHERE ma_ct = @Ma_ct
	if @Ct NOT LIKE '' 
	BEGIN
		SET @Para = '@Stt_rec1 udt_stt_rec, @Stt_rec01 VARCHAR(50),'+
				' @Tien1 udt_tien, @Tien_nt1 udt_tien_nt,' + 
				' @Round_gia1 INT, @Round_gia_nt1 INT, @M_MA_NT0 udt_ma_nt'
				
		SET @Cmd = 'UPDATE ' + @Ct + ' SET tien = @Tien1,' + CHAR(13) +
					' tien_nt = CASE WHEN ISNULL(p.ma_nt,'''') = '''' OR p.ma_nt = @M_MA_NT0 THEN @Tien1 ELSE @Tien_nt1 END,' + CHAR(13) +
					' gia = CASE WHEN so_luong != 0 THEN ROUND(@Tien1/so_luong, @Round_gia1) ELSE 0 END,' + CHAR(13) +
					' gia_nt = CASE WHEN so_luong != 0 THEN ' +  CHAR(13) +
					' CASE WHEN ISNULL(p.ma_nt,'''') = '''' OR p.ma_nt = @M_MA_NT0 THEN ROUND(@Tien1/so_luong, @Round_gia1)' + CHAR(13) +
					' ELSE ROUND(@Tien_nt1/so_luong, @Round_gia_nt1) END' + CHAR(13) +
					' ELSE 0 END'
		SET @Cmd = @Cmd + CHAR(13) + 'FROM ' + @Ct + ' c JOIN '+ @Ph + ' p ON c.stt_rec = p.stt_rec'
		SET @Cmd = @Cmd + CHAR(13) + 'WHERE so_luong != 0 AND c.stt_rec = @Stt_rec1 AND c.stt_rec0 = @Stt_rec01;'
		print @Stt_rec
		PRINT @Cmd
		EXEC sp_ExecuteSql @Cmd, @Para, @Stt_rec1 = @Stt_rec, @Stt_rec01 = @Stt_rec0, 
										@Tien1 = @Tien, @Tien_nt1 = @Tien_nt, 
										@Round_gia1 = @Round_gia, @Round_gia_nt1 = @Round_gia_nt, @M_MA_NT0=@M_MA_NT0
		
		----Start Dvt1
		--SET @Para = '@Stt_rec1 udt_stt_rec, @Stt_rec01 VARCHAR(50),'+
		--		' @Round_gia1 INT, @Round_gia_nt1 INT'
				
		--SET @Cmd = 'UPDATE ' + @Ct + ' SET gia = ROUND(c.gia/isnull(c.he_so1,0), @Round_gia1)' + CHAR(13) +
		--			', gia_nt = ROUND(c.gia_nt/isnull(c.he_so1,0), @Round_gia_nt1)'
		--SET @Cmd = @Cmd + CHAR(13) + 'FROM ' + @Ct + ' c JOIN '+ @Ph + ' p ON c.stt_rec = p.stt_rec'
		--SET @Cmd = @Cmd + CHAR(13) + ' JOIN dmvt b ON c.ma_vt = b.ma_vt'
		--SET @Cmd = @Cmd + CHAR(13) + 'WHERE c.so_luong != 0 AND c.stt_rec = @Stt_rec1 AND c.stt_rec0 = @Stt_rec01'
		--SET @Cmd = @Cmd + CHAR(13) + ' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt1)) AND isnull(c.he_so1,0) <> 0;'
		
		--EXEC sp_ExecuteSql @Cmd, @Para, @Stt_rec1 = @Stt_rec, @Stt_rec01 = @Stt_rec0, 
		--								@Round_gia1 = @Round_gia, @Round_gia_nt1 = @Round_gia_nt
										
		----End Dvt1
	END
	
	IF @Ma_ct LIKE 'PXG'
	BEGIN
		SET @Para = '@Stt_rec1 udt_stt_rec, @Stt_rec01 VARCHAR(50),'+
				' @Tien1 udt_tien, @Tien_nt1 udt_tien_nt' 
				
		SET @Cmd = 'INSERT INTO #ct00PXG(stt_rec, tk,tk_du,ps_co,ps_co_nt)' + CHAR(13) +
		'SELECT @Stt_rec1, p.tk_vt, p.tk_nvl,@Tien1,@Tien_nt1'
		SET @Cmd = @Cmd + CHAR(13) + 'FROM ct77 p'
		SET @Cmd = @Cmd + CHAR(13) + 'WHERE stt_rec = REPLACE(@Stt_rec1,''PXG'',''PNG'') AND stt_rec0 = @Stt_rec01;;'
		print @Stt_rec
		PRINT @Cmd
		EXEC sp_ExecuteSql @Cmd, @Para, @Stt_rec1 = @Stt_rec, @Stt_rec01 = @Stt_rec0, 
										@Tien1 = @Tien, @Tien_nt1 = @Tien_nt
	END
END





GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];61
	@Ma_ct udt_para_ma_dm,
	@Stt_rec udt_stt_rec,
	@Tien udt_tien,
	@Tien_nt udt_tien_nt, @M_MA_NT0 udt_para_ma_dm
AS
BEGIN
	IF @Ma_ct IS NULL OR RTRIM(@Ma_ct) = ''
		RETURN
		
	DECLARE @Cmd NVARCHAR(MAX), @Ph VARCHAR(50), @Ct VARCHAR(50), @Para NVARCHAR(MAX)
	SET @Para = '@Stt_rec1 udt_stt_rec,'+
				' @Tien1 udt_tien, @Tien_nt1 udt_tien_nt, @M_MA_NT0 udt_para_ma_dm' 
				
	SELECT @Ph = RTRIM(m_phdbf), @Ct = RTRIM(m_ctdbf) FROM dmct WHERE ma_ct = @Ma_ct
	IF @Ph NOT LIKE ''
	BEGIN
		SET @Cmd = 'UPDATE ' + @Ph + ' SET t_tien = @Tien1,' + CHAR(13) +
					' t_tien_nt = CASE WHEN ISNULL(ma_nt,'''') = '''' OR ma_nt = @M_MA_NT0 THEN @Tien1 ELSE @Tien_nt1 END ' 
		
		SET @Cmd = @Cmd + CHAR(13) + 'WHERE stt_rec = @Stt_rec1'
		
		PRINT @Cmd
		---------------Dò số liệu: tổng tiền---------------------------
		--SELECT @Ma_ct as ma_ct,@Stt_rec as stt_rec,@Tien as tien,@Tien_nt as tien_nt
		
		EXEC sp_ExecuteSql @Cmd, @Para, @Stt_rec1 = @Stt_rec, 
										@Tien1 = @Tien, @Tien_nt1 = @Tien_nt, @M_MA_NT0=@M_MA_NT0
	END
END






GO




CREATE PROCEDURE  [dbo].[Ingia_ntxt];80
	@Ma_ct udt_para_ma_dm,
	@Stt_rec udt_stt_Rec
AS
BEGIN
	IF @Ma_ct IS NULL OR RTRIM(@Ma_ct) = ''
		RETURN

	PRINT 'Post:' + @Stt_rec
	--dua vao danh sach can post
	IF NOT EXISTS (SELECT 1 FROM #POSTLIST WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec)
	BEGIN
		INSERT INTO #POSTLIST(stt_rec, ma_ct)
		VALUES(@Stt_rec,@Ma_ct)
	END
	
	--IF @Ma_ct = 'HDA'
	--	EXEC [dbo].[SOCTHDA-Post] @Stt_rec, 1

	--IF @Ma_ct = 'HDX'
	--	EXEC [dbo].[SOCTHDB-Post] @Stt_rec, 1

	--IF @Ma_ct = 'PXD'
	--	EXEC [dbo].[INCTPXD-Post] @Stt_rec, 1

	--IF @Ma_ct = 'PXE'
	--	EXEC [dbo].[INCTPXE-Post] @Stt_rec, 1

	--IF @Ma_ct = 'PNF'
	--	EXEC [dbo].[SOCTPNF-Post] @Stt_rec, 1
END






GO




CREATE PROCEDURE [dbo].[Ingia_ntxt];90
	@Year udt_nam,
	@Period int,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm = ''
AS
BEGIN
	SELECT nam, ma_kho, ma_vt, ton00, du00, du_nt00
		INTO #TmpSdkc
		FROM cdvt 
		WHERE 1 = 0
	--lay so du cuoi ky ton kho
	EXEC [dbo].GetSDTonKho 1, @Ngay_ct2, 'ma_vt IN (SELECT ma_vt FROM #DmvtTmp)', 'INSERT INTO #TmpSdkc(ma_kho, ma_vt, ton00, du00, du_nt00)';

	--lùi 1 tháng do ton kho lay dau kỳ
	--SELECT ma_kho, c.ma_vt, 
	--	SUM(CASE WHEN @Period = 1 THEN ton_kho02
	--		WHEN @Period = 2 THEN ton_kho03
	--		WHEN @Period = 3 THEN ton_kho04
	--		WHEN @Period = 4 THEN ton_kho05
	--		WHEN @Period = 5 THEN ton_kho06
	--		WHEN @Period = 6 THEN ton_kho07
	--		WHEN @Period = 7 THEN ton_kho08
	--		WHEN @Period = 8 THEN ton_kho09
	--		WHEN @Period = 9 THEN ton_kho10
	--		WHEN @Period = 10 THEN ton_kho11
	--		WHEN @Period = 11 THEN ton_kho12
	--		WHEN @Period = 12 THEN ton_kho01
	--		ELSE 0
	--		END) ton_ntxt,
	--	SUM(CASE WHEN @Period = 1 THEN so_du02
	--		WHEN @Period = 2 THEN so_du03
	--		WHEN @Period = 3 THEN so_du04
	--		WHEN @Period = 4 THEN so_du05
	--		WHEN @Period = 5 THEN so_du06
	--		WHEN @Period = 6 THEN so_du07
	--		WHEN @Period = 7 THEN so_du08
	--		WHEN @Period = 8 THEN so_du09
	--		WHEN @Period = 9 THEN so_du10
	--		WHEN @Period = 10 THEN so_du11
	--		WHEN @Period = 11 THEN so_du12
	--		WHEN @Period = 12 THEN so_du01
	--		ELSE 0
	--		END) du_ntxt
	--INTO #K_CdNtxt
	--FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	--WHERE ((@Period = 12 AND nam = @Year + 1)OR (@Period != 12 AND nam = @Year)) AND ngay_ct <= @Ngay_ct2 and c.ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
	--GROUP BY ma_kho, c.ma_vt
	--lấy tồn dau thang sau ctntxt
	SELECT ma_kho, c.ma_vt, 
		SUM(CASE WHEN @Period = 1 THEN ton_kho02
			WHEN @Period = 2 THEN ton_kho03
			WHEN @Period = 3 THEN ton_kho04
			WHEN @Period = 4 THEN ton_kho05
			WHEN @Period = 5 THEN ton_kho06
			WHEN @Period = 6 THEN ton_kho07
			WHEN @Period = 7 THEN ton_kho08
			WHEN @Period = 8 THEN ton_kho09
			WHEN @Period = 9 THEN ton_kho10
			WHEN @Period = 10 THEN ton_kho11
			WHEN @Period = 11 THEN ton_kho12
			WHEN @Period = 12 THEN ton_kho13
			ELSE 0
			END) ton_ntxt,
		SUM(CASE WHEN @Period = 1 THEN so_du02
			WHEN @Period = 2 THEN so_du03
			WHEN @Period = 3 THEN so_du04
			WHEN @Period = 4 THEN so_du05
			WHEN @Period = 5 THEN so_du06
			WHEN @Period = 6 THEN so_du07
			WHEN @Period = 7 THEN so_du08
			WHEN @Period = 8 THEN so_du09
			WHEN @Period = 9 THEN so_du10
			WHEN @Period = 10 THEN so_du11
			WHEN @Period = 11 THEN so_du12
			WHEN @Period = 12 THEN so_du13
			ELSE 0
			END) du_ntxt
	INTO #K_CdNtxt
	FROM cdntxt c JOIN #DmvtTmp d ON c.ma_vt = d.ma_vt
	WHERE ((nam = @Year)) AND ngay_ct <= @Ngay_ct2 and c.ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
	GROUP BY ma_kho, c.ma_vt;

	;WITH CTE
	AS
	(
		SELECT ma_kho, ma_vt, 
			ton00 as ton_dau, du00 as du_dau, 
			ISNULL((select udt_so_luong from udt where 1 = 0),0) as ton_ntxt, ISNULL((select udt_tien from udt where 1 = 0),0) du_ntxt
		FROM #TmpSdkc
		UNION ALL
		SELECT ma_kho, ma_vt,
			0, 0,
			ton_ntxt, du_ntxt
		FROM #K_CdNtxt
	)
	SELECT c.ma_kho, c.ma_vt, 
		SUM(ton_dau) as ton_dau, SUM(du_dau) as du_dau,
		SUM(ton_ntxt) as ton_ntxt, SUM(du_ntxt) as du_ntxt,
		SUM(ton_dau - ton_ntxt) as cl_ton, SUM(du_dau - du_ntxt) as cl_du,
		CAST(RTRIM(d.ma_vt) + ' - ' + d.ten_vt as NVARCHAR(MAX)) as ten_vt,
		CAST(RTRIM(d.ma_vt) + ' - ' + d.ten_vt2 as NVARCHAR(MAX)) as ten_vt2
	INTO #Ton
	FROM CTE c JOIN dmvt d ON c.ma_vt = d.ma_vt
			JOIN dmkho k ON c.ma_kho = k.ma_kho
	WHERE k.ma_dvcs = CASE WHEN @Ma_dvcs = '' THEN k.ma_dvcs ELSE @Ma_dvcs END
	GROUP BY c.ma_kho, c.ma_vt, d.ma_vt, d.ten_vt, d.ten_vt2
	--xoa cac dong khong chenh lech
	DELETE #Ton WHERE cl_ton = 0 AND cl_du = 0
	
	INSERT INTO #Ton(ma_kho, ten_vt, ten_vt2)
		SELECT DISTINCT c.ma_kho, 
			RTRIM(d.ma_kho) + ' - ' + d.ten_kho as ten_vt,
			RTRIM(d.ma_kho) + ' - ' + d.ten_kho2 as ten_vt2
		FROM #Ton c JOIN dmkho d ON c.ma_kho = d.ma_kho
		
	
	SELECT * FROM #Ton ORDER BY ma_kho, ma_vt 

END






































GO




CREATE PROCEDURE [dbo].[Ingia_ntxt];91
AS
BEGIN
DECLARE @Count INT , @RecNo INT
DECLARE @Stt_rec udt_stt_rec, @Ma_ct udt_para_ma_dm
DECLARE @M_MA_NT0 udt_para_ma_dm

SELECT @M_MA_NT0=value
FROM options
WHERE name ='M_MA_NT0'
	
DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

SELECT @Count = COUNT(1) 
FROM #PHLIST
SET @RecNo = 1
WHILE @RecNo < = @Count
BEGIN
	SELECT @Stt_rec = stt_rec, @Ma_ct = ma_ct
	FROM #PHLIST
	WHERE id = @RecNo
	
	SET @RecNo = @RecNo + 1;	
	
	IF @Ma_ct = 'HDA'
	BEGIN
		WITH Tmp81
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct81
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph81 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph81 p INNER JOIN Tmp81 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[SOCTHDA-Post] @Stt_rec, 1
		CONTINUE
	END
	IF @Ma_ct = 'HDX'
	BEGIN
		WITH Tmp82
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct82
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph82 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph82 p INNER JOIN Tmp82 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[SOCTHDB-Post] @Stt_rec, 1
	CONTINUE
	END
	IF @Ma_ct = 'PXD'
	BEGIN
		WITH Tmp84
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct84
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph84 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph84 p INNER JOIN Tmp84 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[INCTPXD-Post] @Stt_rec, 1
		CONTINUE
	END
	IF @Ma_ct = 'PND'
	BEGIN
		WITH Tmp74
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct74
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph74 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph74 p INNER JOIN Tmp74 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[INCTPXD-Post] @Stt_rec, 1
		CONTINUE
	END
	IF @Ma_ct = 'PXE'
	BEGIN
		WITH Tmp85
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct85
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph85 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph85 p INNER JOIN Tmp85 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[INCTPXE-Post] @Stt_rec, 1
		CONTINUE
	END
	
	IF @Ma_ct = 'PNF'
	BEGIN
		WITH Tmp76
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct76
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec
		)
		UPDATE ph76 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph76 p INNER JOIN Tmp76 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec

		--IF @Tinh_giatb = 1
		--EXEC [dbo].[SOCTPNF-Post] @Stt_rec, 1
		CONTINUE
	END
	
	IF @Ma_ct = 'PXF'
	BEGIN
		UPDATE ct86
		SET thue = ROUND(t.tien*p.thue_suat/100,@Round),
			thue_nt = CASE WHEN p.ma_nt NOT LIKE @M_MA_NT0 
							THEN ROUND(t.tien_nt*thue_suat/100,@Round_nt) 
					ELSE ROUND(t.tien_nt*thue_suat/100,@Round) END
		FROM ph86 p INNER JOIN ct86 t ON p.stt_rec = t.stt_rec
		WHERE t.stt_rec = @Stt_rec
		
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien,
				SUM(thue) thue, SUM(thue_nt) thue_nt, MIN(stt_rec0) stt_rec0
			INTO #Tmp86
		FROM ct86
		WHERE stt_rec = @Stt_rec
		GROUP BY stt_rec

		UPDATE ph86 SET t_tien_nt = t.tien_nt, t_tien = t.tien,
		t_thue_nt = CASE WHEN p.ma_nt NOT LIKE @M_MA_NT0 
						THEN ROUND(t.tien_nt*thue_suat/100,@Round_nt)
					ELSE ROUND(t.tien_nt*thue_suat/100,@Round) END,
		t_thue = ROUND(t.tien*thue_suat/100,@Round),
		t_tt_nt = CASE WHEN p.ma_nt NOT LIKE @M_MA_NT0
						THEN ROUND(t.tien_nt + ROUND(t.tien_nt*thue_suat/100,@Round_nt),@Round_nt)
					ELSE ROUND(t.tien_nt + ROUND(t.tien_nt*thue_suat/100,@Round),@Round) END, 
		t_tt = ROUND(t.tien + ROUND(t.tien*thue_suat/100,@Round),@Round)
		FROM ph86 p INNER JOIN #Tmp86 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec
		
		--can bang tien thue
		DECLARE @thue_cl_nt udt_tien_nt, @thue_cl udt_tien, @stt_rec0 VARCHAR(50)
		SELECT @thue_cl_nt = p.t_thue_nt - t.thue_nt,
				@thue_cl = p.t_thue - t.thue,
				@stt_rec0 = t.stt_rec0
		FROM ph86 p INNER JOIN #Tmp86 t ON p.stt_rec = t.stt_rec
		WHERE p.stt_rec = @Stt_rec
		
		UPDATE ct86
		SET thue = ROUND(thue + @thue_cl,@Round),
			thue_nt = CASE WHEN p.ma_nt NOT LIKE @M_MA_NT0 
							THEN ROUND(thue_nt + @thue_cl_nt,@Round_nt)
					ELSE ROUND(thue_nt + @thue_cl_nt,@Round) END
		FROM ph86 p INNER JOIN ct86 t ON p.stt_rec = t.stt_rec
		WHERE t.stt_rec = @Stt_rec AND t.stt_rec0 = @stt_rec0 
		
		DROP TABLE #Tmp86
		--IF @Tinh_giatb = 1
		--EXEC [dbo].[SOCTPNF-Post] @Stt_rec, 1
		CONTINUE
	END
END
END









GO




CREATE PROCEDURE [dbo].[Ingia_ntxt];92
	@M_MA_NT0 udt_para_ma_dm
AS
BEGIN	
	IF EXISTS(SELECT 1 FROM #ct00PXG)
	BEGIN
		SELECT stt_rec,tk,tk_du,sum(ps_co) as ps_co, sum(ps_co_nt) as ps_co_nt
			INTO #group
		FROM #ct00PXG
		GROUP BY stt_rec,tk,tk_du
	
		UPDATE ct00
		SET	ps_co = CASE WHEN a.tk = b.tk AND a.tk_du = b.tk_du THEN b.ps_co ELSE a.ps_co END,
			ps_co_nt = CASE WHEN a.tk = b.tk AND a.tk_du = b.tk_du AND a.ma_nt != @m_ma_nt0 THEN b.ps_co_nt ELSE a.ps_co_nt END,
			ps_no = CASE WHEN a.tk = b.tk_du AND a.tk_du = b.tk THEN b.ps_co ELSE a.ps_no END,
			ps_no_nt = CASE WHEN a.tk = b.tk_du AND a.tk_du = b.tk AND a.ma_nt != @m_ma_nt0 THEN b.ps_co_nt ELSE a.ps_no_nt END
		FROM ct00 a INNER JOIN #group b ON a.stt_rec = b.stt_rec
	END
END


