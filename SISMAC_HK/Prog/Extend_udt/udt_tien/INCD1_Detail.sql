IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INCD1_Detail' AND type = 'P')
 DROP PROCEDURE [INCD1_Detail]

GO


--Đã sửa udt_para_ma_dm
--EXEC [INCD1_Detail] '20140101','20140131',1,'ma_vt like ''ntxt123'''
CREATE proc [dbo].[INCD1_Detail]
(
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Tinh_dc int,
	@Condition nvarchar(max)
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
-- Lay cau truc table temp
BEGIN

	DECLARE @M_MA_NT0 udt_para_ma_dm
	SELECT @M_MA_NT0 = value
	FROM Options
	WHERE name LIKE 'M_MA_NT0';
	--Lấy số dư đầu kỳ
	--Tạo cấu trúc bảng
	DECLARE @Ton udt_so_luong, @Tien udt_tien, @Tien_nt udt_tien_nt;
	SET @Ton = 0;
	SET @Tien = 0;
	SET @Tien_nt = 0;
	
	SELECT  ma_vt, ton00 AS tondk, du00 AS dudk, du_nt00 AS du_ntdk, ton00 AS tonck, du00 AS duck, du_nt00 AS du_ntck
		INTO #SODUVT
	FROM cdvt 
	WHERE 1 = 0;
	
	SELECT ma_kho, ma_vt, ton00, du00, du_nt00 
		INTO #dk 
	FROM cdvt 
	WHERE 1 = 0;
	--Thêm số dư đầu kỳ
	EXEC [dbo].[GetSDTonKho] 0, @StartDate, @Condition, 'INSERT INTO #dk(ma_kho, ma_vt, ton00, du00, du_nt00)';
	
	INSERT INTO #SODUVT
	SELECT dbo.TRIM(ma_vt),SUM(ton00),SUM(du00),SUM(du_nt00),0,0,0
	FROM #dk
	GROUP BY ma_vt;
	/*
		Ma loi 150133888, 150133874
		Yeu cau them ma_dvcs
	*/
	--Tính phát sinh trong kỳ
	SELECT		id = IDENTITY(int, 1, 1),
				stt_rec,stt_rec_pn, stt_rec_px, stt_rec as stt_rec_sort,
				ma_vt,ma_ct0 ,stt_ct_nkc ,ngay_ct,ngay_lct,so_ct,
				ma_dvcs,ma_kh,nxt,ten_kh ,ten_kh2 ,ma_vv,
				ma_kho, tk_vt, ma_qs, ma_gd,
				ma_nx,ten_nx ,ten_nx2 ,tk_gv,sl_nhap,sl_xuat,gia,tien_nhap,tien_xuat,				
				ma_nt,ty_gia,gia_nt,tien_nt_n,tien_nt_x,dien_giai,
				sl_nhap as sl_ton ,tien_nhap AS ton,tien_nt_n AS ton_nt,
				ma_ct, pn_gia_tb, px_gia_dd
		INTO #PSTK
	FROM v_INSO1
	WHERE 1 = 0;
	print 'aaaaaaa'
	/*
		Ma loi 150133888, 150133874
		Yeu cau them ma_dvcs
	*/
	
	DECLARE @Condition_dc as NVARCHAR(MAX)
	SET @Condition_dc = ''
	if @Tinh_dc <> 1
		SET @Condition_dc = ' AND ct_dc = 0 '

	EXEC('INSERT INTO #PSTK(stt_rec,
				stt_rec_pn,stt_rec_px,stt_rec_sort,
				ma_vt,ma_ct0 ,stt_ct_nkc ,ngay_ct,ngay_lct,so_ct,
				ma_dvcs,ma_kh,nxt,ten_kh ,ten_kh2 ,ma_vv,
				ma_kho, tk_vt, ma_qs, ma_gd,
				ma_nx,ten_nx ,ten_nx2 ,tk_gv,sl_nhap,sl_xuat,gia,tien_nhap,tien_xuat,
				ma_nt,ty_gia,gia_nt,tien_nt_n,tien_nt_x,dien_giai,
				sl_ton ,ton,ton_nt,ma_ct, pn_gia_tb, px_gia_dd)
			SELECT stt_rec,stt_rec_pn,stt_rec_px,
				CASE WHEN ma_ct IN (''PNE'',''PNV'') THEN stt_rec_px
					ELSE CASE WHEN ma_ct IN (''PXG'',''DC2'') THEN stt_rec_pn ELSE stt_rec END END stt_rec_sort,
				dbo.TRIM(ma_vt),ma_ct0 ,stt_ct_nkc ,ngay_ct,ngay_lct,so_ct,
				ma_dvcs,ma_kh,nxt,ten_kh ,ten_kh2 ,ma_vv,
				ma_kho, tk_vt, ma_qs, ma_gd,
				ma_nx,ten_nx ,ten_nx2 ,tk_gv,sl_nhap,sl_xuat,gia,tien_nhap,tien_xuat,				
				ma_nt,ty_gia,gia_nt,tien_nt_n,tien_nt_x,dien_giai,
				0,0,0,
				ma_ct, pn_gia_tb, px_gia_dd
			FROM v_Incd1
			WHERE ngay_ct between '''+ @StartDate +''' and  '''+ @EndDate +''' AND ' + @Condition +
					@Condition_dc +
			' ORDER BY ngay_ct, stt_ct_nkc,CASE WHEN ma_ct IN (''PNE'',''PNV'') THEN stt_rec_px
					ELSE CASE WHEN ma_ct IN (''PXG'',''DC2'') THEN stt_rec_pn ELSE stt_rec END END, so_ct')
	
	UPDATE #PSTK
	--SET ma_nt ='',ty_gia = null
	SET TY_GIA = 1
	WHERE ma_nt = @M_MA_NT0;
	
	UPDATE a SET ten_nx = b.ten_tk, ten_nx2 = b.ten_tk2
		FROM #PSTK a JOIN dmtk b ON a.ma_nx = b.tk
	
	print 'tính ps trong ky'
	--Gán tồn
	
	DECLARE @ma_vt udt_para_ma_dm,@current_ma_vt udt_para_ma_dm
	SET @ma_vt = ''
	
	DECLARE @i int,@iMax int;
	SET @i = 1;
	
	SELECT @iMax = COUNT(*)
	FROM #PSTK;
	
	WHILE @i <= @iMax
	BEGIN
		SELECT TOP 1 @current_ma_vt = ma_vt
		FROM #PSTK
		WHERE id = @i;
		
		IF @ma_vt != @current_ma_vt
		SELECT @Ton = 0, @Tien = 0, @Tien_nt = 0
		
		IF ((SELECT COUNT(*) FROM #dk) > 0 AND @ma_vt != @current_ma_vt)
		BEGIN
			SELECT @Ton = tondk, @Tien = dudk, @Tien_nt = du_ntdk
			FROM #SODUVT
			WHERE ma_vt like @current_ma_vt
		END
		
		UPDATE #PSTK
		SET sl_ton = @Ton + sl_nhap - sl_xuat,
			ton = @Tien + tien_nhap - tien_xuat,
			ton_nt = @Tien_nt + tien_nt_n - tien_nt_x
		WHERE id = @i;
		
		SELECT @Ton = sl_ton, @Tien = ton, @Tien_nt = ton_nt
		FROM #PSTK	
		WHERE id = @i;	
		
		SET @i = @i + 1;
		SET @ma_vt = @current_ma_vt;
	END
	--Thêm số dư cuối kỳ
	DELETE FROM #dk
	EXEC [dbo].[GetSDTonKho] 1, @EndDate, @Condition, 'INSERT INTO #dk(ma_kho, ma_vt, ton00, du00, du_nt00)';
	
	INSERT INTO #SODUVT
	SELECT ma_vt,0,0,0,SUM(ton00),SUM(du00),SUM(du_nt00)
	FROM #dk
	GROUP BY ma_vt;
	
	IF (SELECT COUNT(*) FROM #SODUVT) = 0
	BEGIN
		INSERT INTO #SODUVT
		SELECT '',0,0,0,0,0,0
	END
	/*
		Ma loi 150133888, 150133874
		Yeu cau them ma_dvcs
	*/

	--Kết quả
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec_sort ORDER BY ngay_ct,stt_ct_nkc,stt_rec_sort,so_ct) rn,
			stt_rec,stt_rec_sort,stt_rec_pn,stt_rec_px,
			ma_vt,ma_ct0 ,stt_ct_nkc ,ngay_ct,ngay_lct,so_ct,
			CASE WHEN nxt = 1 THEN so_ct ELSE '' END as so_ct_nhap,
			CASE WHEN nxt = 2 THEN so_ct ELSE '' END as so_ct_xuat,
			ma_dvcs,ma_kh,nxt,ten_kh ,ten_kh2 ,ma_vv,
			ma_kho, tk_vt, ma_qs, ma_gd,
			ma_nx,ten_nx ,ten_nx2 ,tk_gv,sl_nhap,sl_xuat,gia,tien_nhap,tien_xuat,				
			ma_nt,ty_gia,gia_nt,tien_nt_n,tien_nt_x,dien_giai,
			sl_ton ,ton,ton_nt,
			ma_ct, pn_gia_tb, px_gia_dd
			INTO #tmp 
	FROM #PSTK
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct,stt_ct_nkc,stt_rec_sort,so_ct) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	UPDATE #result SET stt_rec_pn = CASE WHEN ma_ct IN ('PXE') THEN '' ELSE stt_rec_pn END
		
	SELECT * FROM #result ORDER BY ngay_ct,stt_ct_nkc,stt_rec_sort,so_ct, rn;
	
	SELECT ma_vt,SUM(tondk) AS tondk,SUM(dudk) AS dudk,SUM(du_ntdk) AS du_ntdk,SUM(tonck) AS tonck,SUM(duck) AS duck,SUM(du_ntck) AS du_ntck
	FROM #SODUVT
	GROUP BY ma_vt;

	
END