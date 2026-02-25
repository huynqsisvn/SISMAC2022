IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INSO1T' AND type = 'P')
 DROP PROCEDURE [INSO1T]

GO




--exec [INSO1T] '20130101','20130831','1=1 and ma_kho like ''kho1'' '

CREATE proc [dbo].[INSO1T]
(
	@Kieu_in CHAR(1),
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Condition nvarchar(max)
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
if @StartDate<>'' and @EndDate<>''
begin
	DECLARE @M_MA_NT0 udt_ma_nt;
	SELECT @M_MA_NT0 = value
	FROM Options
	WHERE name LIKE 'M_MA_NT0';
	
	--select ma_ct0 from v_INSO1T where ma_vt like 'kt'
	--Tạo bảng các phát sinh trong kỳ
	SELECT		id = IDENTITY(int, 1, 1), CAST(9 as INT) as fsort,
				CAST(0 as int) as tag,CAST(0 as INT) as stt1,CAST(0 as INT) as stt2,
				ma_vt,ten_vt,ten_vt2,dvt, tk_vt,
				ma_ct0 ,stt_ct_nkc ,ngay_ct, so_ct, ma_kh, ten_kh ,ten_kh2 ,
				ma_vv, ma_nx, ten_nx ,ten_nx2 ,tk_gv,
				ma_kho, ngay_lct, ma_qs, ma_gd, ma_dvcs, nxt,
				sl_nhap,sl_xuat, gia,tien_nhap,tien_xuat, 			
				ma_nt, ty_gia,gia_nt,
				tien_nt_n,tien_nt_x,
				sl_nhap as ton, tien_nhap as du, tien_nt_n as du_nt,
				dien_giai, stt_rec, stt_rec0,ma_ct
		INTO #tDetail
	FROM v_INSO1T
	WHERE 1 = 0;
	
	EXEC('INSERT INTO #tDetail(
				fsort, tag,ma_vt,ten_vt,ten_vt2,dvt, tk_vt,ma_ct0 ,stt_ct_nkc ,
				ngay_ct, so_ct, ma_kh, ten_kh ,ten_kh2 ,ma_vv, ma_nx,ten_nx ,ten_nx2 ,tk_gv,
				ma_kho, ngay_lct, ma_qs, ma_gd, ma_dvcs,nxt,
				sl_nhap,sl_xuat, gia,tien_nhap,tien_xuat, 			
				ma_nt, ty_gia,gia_nt,tien_nt_n,tien_nt_x,dien_giai, stt_rec, stt_rec0,ma_ct)
			SELECT 9, 1, dbo.TRIM(ma_vt),ten_vt,ten_vt2,dvt, tk_vt,ma_ct0 ,stt_ct_nkc ,
				ngay_ct, so_ct, ma_kh, ten_kh ,ten_kh2 ,ma_vv, 
				CASE WHEN LEN(dbo.TRIM(tk_gv)) = 0 OR tk_gv IS NULL THEN ma_nx ELSE tk_gv END,	
				ten_nx ,ten_nx2 ,tk_gv,
				ma_kho, ngay_lct, ma_qs, ma_gd, ma_dvcs,nxt,
				sl_nhap,sl_xuat, gia,tien_nhap,tien_xuat, ma_nt, ty_gia,
				gia_nt,tien_nt_n,tien_nt_x,dien_giai, stt_rec, stt_rec0,ma_ct
			FROM v_INSO1T
			WHERE ngay_ct between '''+ @StartDate +''' and  '''+ @EndDate +''' AND ' + @Condition+'
			ORDER BY ma_vt, ngay_ct,stt_ct_nkc,so_ct, stt_rec, stt_rec0')
	
	--Thêm số dư đầu kỳ
	SELECT ma_kho, ma_vt, ton00 as ton_dau, du00 as du_dau, du_nt00 as du_dau_nt
		INTO #tDUDAU 
	FROM cdvt 
	WHERE 1 = 0;
	
	EXEC [dbo].[GetSDTonKho] 0, @StartDate, @Condition, 'INSERT INTO #tDUDAU(ma_kho, ma_vt, ton_dau, du_dau, du_dau_nt)';
	
	

	--Thêm số dư cuối kỳ
	SELECT ma_kho, ma_vt, ton00 as ton_cuoi, du00 as du_cuoi, du_nt00 as du_cuoi_nt
		INTO #tDUCUOI
	FROM cdvt 
	WHERE 1 = 0;
	
	EXEC [dbo].[GetSDTonKho] 1, @EndDate, @Condition, 'INSERT INTO #tDUCUOI(ma_kho, ma_vt, ton_cuoi, du_cuoi, du_cuoi_nt)';
	
	

	-- exec [dbo].[INSO1T] '20120101','20120416','1=1  AND ma_kho LIKE ''123%''  AND ma_vt LIKE ''CPA%'' and ma_kho IN ( SELECT ma_kho FROM dmkho where ma_dvcs like  ''CTY%'')'		
	
	SELECT isnull(a.ma_vt,b.ma_vt) as ma_vt, isnull(a.ton_dau,0) as ton_dau, isnull(a.du_dau,0) as du_dau, isnull(a.du_dau_nt,0) as du_dau_nt, 
	       isnull(b.ton_cuoi,0) as ton_cuoi, isnull(b.du_cuoi,0) as du_cuoi, isnull(b.du_cuoi_nt,0) as du_cuoi_nt
	into #tTon_dau_vt
	FROM #tDUDAU a FULL  JOIN #tDUCUOI b ON a.ma_vt = b.ma_vt
		
	
	SELECT ROW_NUMBER() OVER(ORDER BY a.ma_vt) as stt, 
			MIN(id) as id1, MAX(id) as id2,
			ISNULL(a.ma_vt,b.ma_vt) as ma_vt,
			c.ten_vt,c.ten_vt2,c.dvt,MAX(c.nh_vt1) as nh_vt1,MAX(c.nh_vt2) as nh_vt2,MAX(c.nh_vt3) as nh_vt3,
			MAX(ngay_ct) AS ngay_ct, MAX(so_ct) AS so_ct, 
			MAX(ma_kh) AS ma_kh, MAX(ten_kh) AS  ten_kh,MAX(ten_kh2) AS  ten_kh2,
			MAX(dien_giai) AS dien_giai, MAX(ma_nx) AS ma_nx,MAX(ISNULL(a.tk_vt,c.tk_vt)) AS tk_vt,
			MAX(ISNULL(ton_dau,0)) AS ton_dau,(select ps_no from ct00 where 1 = 0) as gia_dau,
			MAX(ISNULL(du_dau,0)) AS du_dau,(select ps_no from ct00 where 1 = 0) as gia_dau_nt,
			MAX(ISNULL(du_dau_nt,0)) AS du_dau_nt,SUM(ISNULL(sl_nhap,0)) AS sl_nhap, 
			SUM(ISNULL(sl_xuat,0)) AS sl_xuat, SUM(ISNULL(tien_nhap,0)) AS tien_nhap, 
			SUM(ISNULL(tien_xuat,0)) AS tien_xuat, SUM(ISNULL(tien_nt_n,0)) AS tien_nt_n, 
			SUM(ISNULL(tien_nt_x,0)) AS tien_nt_x,MAX(ISNULL(ton_cuoi,0)) AS ton_cuoi,
			(select ps_no from ct00 where 1 = 0) as gia_cuoi,MAX(ISNULL(du_cuoi,0)) AS du_cuoi,
			(select ps_no from ct00 where 1 = 0) as gia_cuoi_nt,MAX(ISNULL(du_cuoi_nt,0)) AS du_cuoi_nt
		INTO #tPhat_sinh
	FROM #tDetail a FULL OUTER JOIN #tTon_dau_vt b ON a.ma_vt = b.ma_vt
			left join dmvt c on a.ma_vt = c.ma_vt OR b.ma_vt = c.ma_vt
	WHERE b.ma_vt IS NOT NULL
	GROUP BY a.ma_vt,b.ma_vt,c.ten_vt,c.ten_vt2,c.dvt
	ORDER BY a.ma_vt
	
	UPDATE #tPhat_sinh
	SET gia_dau = case when ton_dau =0 then 0 else du_dau / ton_dau end,
		gia_dau_nt = case when ton_dau =0 then 0 else du_dau_nt / ton_dau end,
		ton_cuoi = ton_dau + sl_nhap - sl_xuat,
		du_cuoi = du_dau + tien_nhap - tien_xuat,
		du_cuoi_nt = du_dau_nt + tien_nt_n - tien_nt_x,
		gia_cuoi = case when ton_cuoi =0 then 0 else du_cuoi / ton_cuoi end,
		gia_cuoi_nt = case when ton_cuoi =0 then 0 else du_cuoi_nt / ton_cuoi end
	
	;WITH CTE
	AS
	(
		Select ROW_NUMBER() OVER(ORDER BY ma_vt) as stt0, *
		From  #tPhat_sinh 
	)
	UPDATE CTE SET stt = stt0
	
	--Kết quả
	SELECT CAST(0 as BIT) as tag,*
		FROM #tPhat_sinh 
		order by ma_vt

	IF @Kieu_in = 1
		RETURN
		
	
	;WITH CTE
	AS
	(
		Select DISTINCT ma_vt, fsort, ngay_ct, stt_ct_nkc, so_ct, stt_rec
		From  #tDetail 
	)
	Select ROW_NUMBER() OVER(PARTITION BY ma_vt 
			ORDER BY ma_vt, fsort, ngay_ct, stt_ct_nkc, so_ct, stt_rec) as stt, ma_vt, stt_rec
	INTO #NoTmp
	From  CTE
	
	;WITH CTE
	AS
	(
		Select ROW_NUMBER() OVER(PARTITION BY ma_vt, fsort, ngay_ct, stt_ct_nkc, so_ct, stt_rec 
			ORDER BY ma_vt, fsort, ngay_ct, stt_ct_nkc, so_ct, stt_rec, stt_rec0) as stt0, *
		From  #tDetail 
	)
	UPDATE a SET stt2 = CASE WHEN a.stt0 = 1 THEN b.stt ELSE NULL END
		FROM CTE a JOIN #NoTmp b ON a.ma_vt = b.ma_vt AND a.stt_rec = b.stt_rec
		
	DECLARE @Count INT, @No INT, @MinId INT, @Maxid INT, @Id INT
	DECLARE @Ma_vt udt_ma_vt, @Ton udt_so_luong, @Du udt_tien, @Du_nt udt_tien_nt
	SET @No = 1
	SELECT @Count = COUNT(1) FROM #tPhat_sinh
	
	WHILE @No <= @Count
	BEGIN
		SELECT @Minid = id1, @Maxid = id2, @Ma_vt = ma_vt, @Ton = ton_dau,
				@du = du_dau, @Du_nt = du_dau_nt
			FROM #tPhat_sinh
			WHERE stt = @No
		SET @Id = @Minid
		
		WHILE @Id <= @Maxid
		BEGIN
			UPDATE #tDetail SET @Ton = @Ton + sl_nhap - sl_xuat,
								@Du = @Du + tien_nhap - tien_xuat,
							ton = @Ton, du = @Du
				WHERE id = @Id
			
			SET @Id = @Id + 1
		END
		
		SET @No = @No + 1
	END
	SELECT DISTINCT a.ma_vt 
		INTO #Tmp01
		FROM #tPhat_sinh a
		WHERE NOT EXISTS(SELECT 1 FROM #tDetail b WHERE a.ma_vt = b.ma_vt)
		
	INSERT INTO #tDetail(tag, fsort, stt1, ma_vt, ten_vt, ten_vt2, 
			ten_kh, 
			ten_kh2,
			sl_nhap, tien_nhap, tien_nt_n,
			sl_xuat, tien_xuat, tien_nt_x)
		SELECT 0, 1, stt, ma_vt,ten_vt, ten_vt2,  
			(N'Vật tư: ' + RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt) + ', dvt: ' + RTRIM(dvt) + ', Tk:' + RTRIM(tk_vt)) as ten_kh, 
			(N'Item: ' + RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt2) + ', dvt: ' + RTRIM(dvt) + ', Tk:' + RTRIM(tk_vt)) as ten_kh2, 
			CASE WHEN ton_dau <= 0 THEN 0 ELSE ton_dau END,
			CASE WHEN du_dau <= 0 THEN 0 ELSE du_dau END,
			CASE WHEN du_dau_nt <= 0 THEN 0 ELSE du_dau_nt END,
			CASE WHEN ton_dau >= 0 THEN 0 ELSE ABS(ton_dau) END,
			CASE WHEN du_dau >= 0 THEN 0 ELSE ABS(du_dau) END,
			CASE WHEN du_dau_nt >= 0 THEN 0 ELSE ABS(du_dau_nt) END
			FROM #tPhat_sinh
			
	INSERT INTO #tDetail(tag, fsort, ma_vt, ten_vt, ten_vt2, ten_kh, ten_kh2,
			sl_nhap, tien_nhap, tien_nt_n,
			sl_xuat, tien_xuat, tien_nt_x)
		SELECT 0, 2,  ma_vt,ten_vt, ten_vt2,  N'Tồn đầu kỳ', 'Opening stock',
			CASE WHEN ton_dau <= 0 THEN 0 ELSE ton_dau END,
			CASE WHEN du_dau <= 0 THEN 0 ELSE du_dau END,
			CASE WHEN du_dau_nt <= 0 THEN 0 ELSE du_dau_nt END,
			CASE WHEN ton_dau >= 0 THEN 0 ELSE ABS(ton_dau) END,
			CASE WHEN du_dau >= 0 THEN 0 ELSE ABS(du_dau) END,
			CASE WHEN du_dau_nt >= 0 THEN 0 ELSE ABS(du_dau_nt) END
			FROM #tPhat_sinh
	
	INSERT INTO #tDetail(tag, fsort, ma_vt, ten_vt, ten_vt2, ten_kh, ten_kh2,
			sl_nhap, tien_nhap, tien_nt_n,
			sl_xuat, tien_xuat, tien_nt_x)
		SELECT 0, 3, ma_vt, ten_vt, ten_vt2, N'Nhập trong kỳ', 'Receipt in period',
			sl_nhap, tien_nhap, tien_nt_n, 0, 0, 0
			FROM #tPhat_sinh

	INSERT INTO #tDetail(tag, fsort, ma_vt, ten_vt, ten_vt2, ten_kh, ten_kh2,
			sl_nhap, tien_nhap, tien_nt_n,
			sl_xuat, tien_xuat, tien_nt_x)
		SELECT 0, 4, ma_vt, ten_vt, ten_vt2, N'Xuất trong kỳ', 'Issue in period',
			0, 0, 0, sl_xuat, tien_xuat, tien_nt_x
			FROM #tPhat_sinh	
	
	INSERT INTO #tDetail(tag, fsort, ma_vt, ten_vt, ten_vt2, ten_kh, ten_kh2,
			sl_nhap, tien_nhap, tien_nt_n,
			sl_xuat, tien_xuat, tien_nt_x)
		SELECT 0, 5, ma_vt, ten_vt, ten_vt2, N'Tồn cuối kỳ', 'Closing stock',
			CASE WHEN ton_cuoi <= 0 THEN 0 ELSE ton_cuoi END,
			CASE WHEN du_cuoi <= 0 THEN 0 ELSE du_cuoi END,
			CASE WHEN du_cuoi_nt <= 0 THEN 0 ELSE du_cuoi_nt END,
			CASE WHEN ton_cuoi >= 0 THEN 0 ELSE ABS(ton_cuoi) END,
			CASE WHEN du_cuoi >= 0 THEN 0 ELSE ABS(du_cuoi) END,
			CASE WHEN du_cuoi_nt >= 0 THEN 0 ELSE ABS(du_cuoi_nt) END
			FROM #tPhat_sinh
			
	INSERT INTO #tDetail(tag, fsort, ma_vt)
		SELECT 0, 8, ma_vt
			FROM #Tmp01
			
	SELECT  case when nxt = 1 then ltrim(so_ct) else '' end as so_ct_nhap,
			case when nxt = 2 then ltrim(so_ct) else '' end as so_ct_xuat,	
			*
		FROM #tDetail
		ORDER BY ma_vt, fsort, ngay_ct, stt_ct_nkc, so_ct, stt_rec, stt_rec0	

END
