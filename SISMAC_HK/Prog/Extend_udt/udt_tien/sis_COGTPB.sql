IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'sis_COGTPB' AND type = 'P')
 DROP PROCEDURE [sis_COGTPB]

GO
--Exec [sis_COGTPB] 2020, 12, 12, '20201201', '20201231', '', '154'
CREATE PROCEDURE [dbo].[sis_COGTPB]
	@nam		udt_nam,
	@thang		int,
	@thang2		int,
	@ngay_ct1	smalldatetime,
	@ngay_ct2	smalldatetime,
	@ma_px		udt_ma_px,
	@tk			udt_tk,
	@ma_ct_list	udt_para_ma_dm,
	@tp	char(1) = '*'
AS
BEGIN
	IF(@ma_px IS NULL or LTRIM(RTRIM(@ma_px))='')
	BEGIN
		SET @ma_px = '%'
	END
	SET @tk = LTRIM(RTRIM(@tk)) + '%'
	
	DECLARE @M_ROUND_GIA as int, @M_ROUND_GIA_NT as int
	DECLARE @M_ROUND as int, @M_ROUND_NT as int
	SELECT TOP 1 @M_ROUND_GIA = value FROM sysvar WHERE name = 'M_ROUND_GIA'
	SELECT TOP 1 @M_ROUND_GIA_NT = value FROM sysvar WHERE name = 'M_ROUND_GIA_NT'
	SELECT TOP 1 @M_ROUND = value FROM sysvar WHERE name = 'M_ROUND'
	SELECT TOP 1 @M_ROUND_NT = value FROM sysvar WHERE name = 'M_ROUND_NT'
	
	--Lấy danh sách phân xưởng
	SELECT ma_px, ten_px, ten_px2, tk_dd 
	INTO #TMPdmpx
	FROM dmpx
	WHERE ma_px LIKE RTRIM(@ma_px) AND status = '1' and loai_gt = '1'
	
	--Lay cpdd cuoi ky
	SELECT ma_px, tk, sum(tien) as dd_ck, sum(tien_nt) as dd_ck_nt
		INTO #DDCK
		FROM cdddpx
		WHERE ngay = @ngay_ct2 AND ma_px in (SELECT ma_px FROM #TMPdmpx) AND tk LIKE LTRIM(RTRIM(@tk))
		GROUP BY ma_px, tk
		
	--Lấy bang so du dau ky
	SELECT ma_px, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #DDDK
		FROM CDPX where 1=0
	DECLARE @filter NVARCHAR(400)
	SET @filter = 'ma_px IN (select ma_px FROM #TMPdmpx) AND tk like ' + '''' + LTRIM(RTRIM(@tk)) + '''' 
	EXEC dbo.GetSDPX 0, @ngay_ct1, @filter, 'INSERT INTO #DDDK(ma_px, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	
	--Tinh phat sinh
	--1.
	SELECT a.tk, a.ma_px, max(b.ten_px) as ten_px, max(b.ten_px2) as ten_px2,
		sum(a.ps_no*0) as no_dk, sum(a.ps_co*0) as co_dk,
		sum(a.ps_no_nt*0) as no_dk_nt, sum(a.ps_co_nt*0) as co_dk_nt,
		sum(a.ps_no*0) as ps_no, sum(a.ps_co*0) as ps_co,
		sum(a.ps_no_nt*0) as ps_no_nt, sum(a.ps_co_nt*0) as ps_co_nt
		INTO #Tong_hopTmp
		FROM ct00 as a, dmpx as b
		WHERE tk like RTRIM(@tk) and a.ngay_ct < @ngay_ct1
			AND a.ma_px = b.ma_px
			AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
			GROUP BY a.ma_px, a.tk
		UNION ALL
		SELECT a.tk, a.ma_px, max(b.ten_px) as ten_px, max(b.ten_px2) as ten_px2,
		sum(a.ps_no*0) as no_dk, sum(a.ps_co*0) as co_dk,
		sum(a.ps_no_nt*0) as no_dk_nt, sum(a.ps_co_nt*0) as co_dk_nt,
		sum(a.ps_no) as ps_no, sum(a.ps_co) as ps_co,
		sum(a.ps_no_nt) as ps_no_nt, sum(a.ps_co_nt) as ps_co_nt
		FROM ct00 as a, dmpx as b
		WHERE tk like RTRIM(@tk) and (a.ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
			AND a.ma_px = b.ma_px
			AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
			GROUP BY a.ma_px, a.tk
			ORDER BY a.tk, a.ma_px
	--2.
		SELECT tk, ma_px, max(ten_px) as ten_px, max(ten_px2) as ten_px2,
			sum(no_dk) as no_dk, sum(co_dk) as co_dk,
			sum(no_dk_nt) as no_dk_nt, sum(co_dk_nt) as co_dk_nt,
			sum(ps_no) as ps_no, sum(ps_co) as ps_co,
			sum(ps_no_nt) as ps_no_nt, sum(ps_co_nt) as ps_co_nt,
			sum(no_dk*0) as no_ck, sum(co_dk*0) as co_ck,
			sum(no_dk_nt*0) as no_ck_nt, sum(co_dk_nt*0) as co_ck_nt,
			sum(no_dk*0) as no_vt, sum(co_dk*0) as co_vt,
			sum(no_dk_nt*0) as no_vt_nt, sum(co_dk_nt*0) as co_vt_nt,
			sum(no_dk*0) as dd_ck, 
			sum(no_dk_nt*0) as dd_ck_nt,
			isnull((Select udt_he_so_vt From udt where 1=0),0) as he_so
			INTO #Tong_hop
			FROM #Tong_hopTmp
			GROUP BY tk, ma_px
			ORDER BY tk, ma_px
		UPDATE #Tong_hop SET no_dk = 0, co_dk = 0, no_dk_nt = 0, co_dk_nt = 0
		
	--3.Tinh phat sinh loai bo phieu nhap
		SELECT   
			a.tk, tk_du, a.ma_px, max(b.ten_tk) as ten_tk_du, max(b.ten_tk2) as ten_tk_du2,
			sum(a.ps_no) as ps_no, sum(a.ps_co) as ps_co,
			sum(a.ps_no_nt) as ps_no_nt, sum(a.ps_co_nt) as ps_co_nt
			INTO #Chi_tiet
			FROM CT00 as a join dmtk as b ON a.tk_du = b.tk
			WHERE a.tk like RTRIM(@tk) AND (a.ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
				AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
				AND (a.ma_ct = '' OR (a.ma_ct NOT IN (@ma_ct_list)))
			GROUP BY a.tk, tk_du, a.ma_px
			ORDER BY a.tk, tk_du, a.ma_px
	--4.Tinh so vat tu nhap tu tai khoan	
		SELECT a.ma_nx as tk, a.tk_vt as tk_du, a.ma_px, a.ma_vt,
			max(d.ten_vt) as ten_vt, max(d.ten_vt2) as ten_vt2, max(d.dvt) as dvt,
			isnull((Select udt_he_so_vt From udt where 1=0),0) as he_so, 
			isnull((Select udt_he_so_vt From udt where 1=0),0) as he_soth,
			sum(sl_nhap) as so_luong,
			max(gia) as gia, max(gia_nt) as gia_nt,
			sum(tien_nhap) as ps_co, sum(tien_xuat) as ps_no,
			sum(tien_nt_n) as ps_co_nt, sum(tien_nt_x) as ps_no_nt,
			sum(tien_nhap*0) as dd_dk, sum(tien_nt_n*0) as dd_dk_nt,
			sum(tien_nhap*0) as dd_ck, sum(tien_nt_n*0) as dd_ck_nt
		INTO #Chi_tietVt1
		FROM CT70 a JOIN dmtk b ON a.tk_vt = b.tk JOIN dmpx c ON a.ma_px = c.ma_px JOIN dmvt d ON a.ma_vt = d.ma_vt
		WHERE a.ma_nx like RTRIM(@tk) AND (a.ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
			AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
			AND a.ma_ct IN (@ma_ct_list)
		GROUP BY a.ma_nx, a.ma_px, a.tk_vt, a.ma_vt
		ORDER BY a.ma_nx, a.ma_px, a.tk_vt, a.ma_vt
		
		SELECT IDENTITY(INT,1,1) AS id, *
			INTO #Chi_tietVt
			FROM #Chi_tietVt1
			ORDER BY tk, ma_px, tk_du, ma_vt
		
		UPDATE #Chi_tietVt SET gia = CASE WHEN so_luong <> 0  THEN ROUND((ps_co-ps_no)/so_luong,@M_ROUND_GIA) ELSE 0 END,
			gia_nt = CASE WHEN so_luong <> 0 THEN ROUND((ps_co_nt-ps_no_nt)/so_luong,@M_ROUND_GIA_NT) ELSE 0 END
		
		--Lấy hệ số quy đổi
		DECLARE @strsql1 NVARCHAR(4000)
		SET @strsql1 = 'SELECT * INTO #TMP FROM [cosxlt-dmhssp] WHERE nam = '+ LTRIM(RTRIM(@nam)) + ' AND isnull(he_so' + RIGHT('00' + LTRIM(RTRIM(@thang2)),2) + ',0)<> 0;'
		SET @strsql1 = RTRIM(@strsql1) + ' UPDATE a SET a.he_so = b.he_so' + RIGHT('00' + LTRIM(RTRIM(@thang2)),2) 
		SET @strsql1 = RTRIM(@strsql1) + ' FROM #Chi_tietVt a JOIN #TMP b ON LTRIM(RTRIM(a.ma_vt)) = LTRIM(RTRIM(b.ma_sp));'
		EXEC sp_executesql @strsql1
		
		UPDATE #Chi_tietVt SET he_so = 1 WHERE (he_so IS NULL OR he_so = 0)
		--UPDATE #Chi_tietVt SET he_so = CASE WHEN ROUND(Gia,0)=0 THEN 1 ELSE ROUND(Gia,0) END
		
		SELECT tk, ma_px, SUM(he_so*so_luong) as he_so 
			INTO #TongHs
			FROM #Chi_tietVt
			GROUP BY tk, ma_px
		
		UPDATE a SET a.he_soth = b.he_so
			FROM #Chi_tietVt a JOIN #TongHs b ON a.ma_px = b.ma_px AND a.tk = b.tk
			
		SELECT ma_px, tk, 
			sum(ps_no) as ps_no, sum(ps_co) as ps_co,
			sum(ps_no_nt) as ps_no_nt, sum(ps_co_nt) as ps_co_nt
			INTO #TongVt
			FROM #Chi_tietVt
			GROUP BY ma_px, tk
	--5. 
		UPDATE a SET a.no_dk = b.du_no00, a.co_dk = b.du_co00,
					a.no_dk_nt = b.du_no_nt00, a.co_dk_nt = b.du_co_nt00
					FROM #Tong_hop a JOIN #DDDK b ON a.ma_px = b.ma_px AND a.tk = b.tk
		
		UPDATE a SET a.dd_ck = b.dd_ck,
					a.dd_ck_nt = b.dd_ck_nt
					FROM #Tong_hop a JOIN #DDCK b ON a.ma_px = b.ma_px AND a.tk = b.tk
		
		UPDATE a SET a.no_vt = b.ps_no, a.co_vt = b.ps_co,
					a.no_vt_nt = b.ps_no_nt, a.co_vt_nt = b.ps_co_nt
					FROM #Tong_hop a JOIN #TongVt b ON a.ma_px = b.ma_px AND a.tk = b.tk		
		
		UPDATE #Tong_hop SET dd_ck = 0, dd_ck_nt = 0 WHERE ma_px NOT IN (SELECT ma_px FROM #DDCK)
		
		
	--6.Tinh gia thanh
		UPDATE #Tong_hop SET No_ck = CASE WHEN dd_ck > 0 THEN dd_ck ELSE 0 END, 
					Co_ck = CASE WHEN dd_ck > 0 THEN 0 ELSE ABS(dd_ck) END,
					No_ck_nt = CASE WHEN dd_ck_nt > 0 THEN dd_ck_nt ELSE 0 END, 
					Co_ck_nt = CASE WHEN dd_ck_nt > 0 THEN 0 ELSE ABS(dd_ck_nt) END
					
		UPDATE #Tong_hop SET Ps_co = Ps_no+No_dk-Co_dk-dd_ck,
					Ps_co_nt = Ps_no_nt+No_dk_nt-Co_dk_nt-dd_ck_nt
					
		UPDATE a SET a.co_vt = a.ps_co-b.ps_co, 
					a.co_vt_nt = a.ps_co_nt-b.ps_co_nt
					FROM #Tong_hop a JOIN #Chi_tiet b ON a.ma_px = b.ma_px AND a.tk = b.tk
					
		UPDATE a SET a.he_so = b.he_so 
			FROM #Tong_hop a JOIN #TongHs b ON a.ma_px = b.ma_px AND a.tk = b.tk
		
		UPDATE a SET ps_no = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*b.no_vt/b.he_so,@M_ROUND) END,
			ps_no_nt = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*b.no_vt_nt/b.He_so,@M_ROUND_NT) END,
			ps_co = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*b.co_vt/b.he_so,@M_ROUND) END,
			ps_co_nt = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*b.co_vt_nt/b.he_so,@M_ROUND_NT) END,
			dd_dk = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*(b.no_dk-b.co_dk)/b.he_so,@M_ROUND) END,
			dd_dk_nt = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*(b.no_dk_nt-b.co_dk_nt)/b.he_so,@M_ROUND_NT) END,
			dd_ck = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*(b.dd_ck)/b.he_so,@M_ROUND) END,
			dd_ck_nt = CASE WHEN b.he_so = 0 THEN 0 ELSE ROUND(a.he_so*a.so_luong*(b.dd_ck_nt)/b.he_so,@M_ROUND_NT) END
			FROM #Chi_tietVt a JOIN #Tong_hop b ON a.ma_px = b.ma_px AND a.tk = b.tk
		
		UPDATE #Chi_tietVt SET gia = CASE WHEN so_luong = 0 THEN 0 ELSE ROUND(ps_co/so_luong,@M_ROUND_GIA) END,
			gia_nt = CASE WHEN so_luong = 0 THEN 0 ELSE ROUND(ps_co_nt/so_luong,@M_ROUND_GIA_NT) END
		
	
	--7.Post_the_gt
	DECLARE @count INT, @row INT
	DECLARE @hesoth udt_he_so_vt, @heso udt_he_so_vt, @sl_tp udt_so_luong
	DECLARE @ma_pxtmp udt_ma_px, @ma_vttmp udt_ma_vt, @tktmp udt_tk, @tk_dutmp udt_tk
	
	DECLARE @rowct INT, @countct INT, @ps_tk udt_tien, @ps_tk_nt udt_tien_nt, @Tps_tk udt_tien, @Tps_tk_nt udt_tien_nt
	SELECT @rowct = 1, @countct = 0, @ps_tk = 0, @ps_tk_nt = 0, @Tps_tk = 0, @Tps_tk_nt = 0
	
	
	DELETE FROM THE_GT WHERE nam = @nam AND thang =  @thang AND thang2 =  @thang2
			AND ngay_ct1 =  @ngay_ct1 AND ngay_ct2 = @ngay_ct2  
			AND ma_px like RTRIM(@ma_px)
			AND tk like RTRIM(@tk)
			
	SET @row = 1
	SELECT @count = COUNT(1) FROM #Chi_tietVt
	WHILE(@row <= @count)
	BEGIN
		SELECT @hesoth = 0, @heso = 0, @sl_tp = 0, @ma_pxtmp = '', @ma_vttmp = '', @tktmp = '', @tk_dutmp = ''
		SELECT @Tps_tk = 0, @Tps_tk_nt = 0
		
		SELECT @hesoth = he_soth, @heso = he_so, @sl_tp = so_luong, @ma_pxtmp = ma_px, 
			@ma_vttmp = ma_vt, @tktmp = tk, @tk_dutmp = tk_du
		FROM #Chi_tietVt WHERE id = @row
		
		
		--DELETE FROM THE_GT WHERE nam = @nam AND thang =  @thang AND thang2 =  @thang2
		--	AND ngay_ct1 =  @ngay_ct1 AND ngay_ct2 = @ngay_ct2  
		--	AND ma_px like @ma_pxtmp
		--	AND ma_vt = @ma_vttmp AND tk like @tktmp
		
		--Chi phi phat sinh 
		SELECT @rowct = 1, @countct = 0, @ps_tk = 0, @ps_tk_nt = 0
		SELECT IDENTITY(INT,1,1) AS id,* INTO #Chi_tietPS FROM #Chi_tiet
			WHERE ma_px = RTRIM(@ma_pxtmp) AND tk = RTRIM(@tktmp)
			
		SELECT @rowct = 1, @countct = count(1) FROM #Chi_tietPS
		
		WHILE(@rowct <= @countct)
		BEGIN
			SELECT @ps_tk = CASE WHEN @hesoth <>0 THEN ROUND(@heso*@sl_tp*(ps_no-ps_co)/@hesoth,@M_ROUND) ELSE 0 END,
				@ps_tk_nt = CASE WHEN @hesoth <>0 THEN ROUND(@heso*@sl_tp*(ps_no_nt-ps_co_nt)/@hesoth,@M_ROUND_NT) ELSE 0 END
				FROM #Chi_tietPS 
				WHERE id = @rowct
				
			SET @Tps_tk = @Tps_tk + @ps_tk
			SET @Tps_tk_nt = @Tps_tk_nt + @ps_tk_nt
			
			INSERT INTO THE_GT(nam, thang, tp, stt, chi_tieu, chi_tieu2, tk_du, tk, ma_px, ma_vt, 
			dd_dk, dd_dk_nt, ps_tk, ps_tk_nt, dd_ck, dd_ck_nt, gt_tk, gt_tk_nt, so_luong, gt_dv, gt_dv_nt,
			he_so, he_soth, thang2, ngay_ct1, ngay_ct2)
			SELECT @nam, @thang, 2 as tp, RIGHT('0000' + LTRIM(str(@rowct)),4) as stt,
				'   - '+ LTRIM(RTRIM(ten_tk_du)) as chi_tieu, 
				'   - '+ LTRIM(RTRIM(ten_tk_du2)) as chi_tieu2,
				tk_du as tk_du, 
				tk as tk, 
				ma_px as ma_px, 
				@ma_vttmp as ma_vt, 
				0 as dd_dk, 
				0 as dd_dk_nt,
				CASE WHEN @hesoth <>0 THEN ROUND(@heso*@sl_tp*(ps_no-ps_co)/@hesoth,@M_ROUND) ELSE 0 END as ps_tk, 
				CASE WHEN @hesoth <>0 THEN ROUND(@heso*@sl_tp*(ps_no_nt-ps_co_nt)/@hesoth,@M_ROUND_NT) ELSE 0 END as ps_tk_nt,
				0 as dd_ck, 
				0 as dd_ck_nt, 
				0 as gt_tk, 
				0 as gt_tk_nt, 
				0 as so_luong, 
				0 as gt_dv, 
				0 as gt_dv_nt,
				0 as he_so, 0 as he_soth, @thang2 as thang2, @ngay_ct1 as ngay_ct1, @ngay_ct2 as ngay_ct2
			FROM #Chi_tietPS 
			WHERE id = @rowct
			
			SET @rowct =  @rowct +  1
		END
		DROP TABLE #Chi_tietPS
		
		INSERT INTO THE_GT(nam, thang, tp, stt, chi_tieu, chi_tieu2, tk_du, tk, ma_px, ma_vt, 
			dd_dk, dd_dk_nt, ps_tk, ps_tk_nt, dd_ck, dd_ck_nt, gt_tk, gt_tk_nt, so_luong, gt_dv, gt_dv_nt,
			he_so, he_soth, thang2, ngay_ct1, ngay_ct2)
		SELECT @nam as nam, @thang as thang, 1 as tp, '' as stt,
				ten_vt as chi_tieu, ten_vt2 as chi_tieu2,
				'' as tk_du, tk, ma_px, ma_vt, 
				dd_dk, dd_dk_nt,
				@Tps_tk as ps_tk, 
				@Tps_tk_nt as ps_tk_nt, 
				dd_ck, dd_ck_nt,
				ps_co-ps_no as gt_tk, 
				ps_co_nt-ps_no_nt as gt_tk_nt, 
				so_luong as so_luong,
				gia as gt_dv, 
				gia_nt as gt_dv_nt,
				he_so, he_soth, @thang2, @ngay_ct1, @ngay_ct2
			FROM #Chi_tietVt 
			WHERE id = @row
			
		SET @row = @row + 1
	END
	
	IF(@tp <> '*')
	BEGIN
		SELECT * FROM THE_GT 
			WHERE nam = @nam AND thang = @thang AND thang2 = @thang2
				AND ngay_ct1 = @ngay_ct1 AND ngay_ct2 = @ngay_ct2
				AND tp = @tp
				AND tk like RTRIM(@tk) AND ma_px IN (SELECT ma_px FROM #TMPdmpx)
			ORDER BY tk, ma_px, ma_vt, tp, stt
	END
	ELSE
	BEGIN
		SELECT * FROM THE_GT 
			WHERE nam = @nam AND thang = @thang AND thang2 = @thang2
				AND ngay_ct1 = @ngay_ct1 AND ngay_ct2 = @ngay_ct2
				AND tk like RTRIM(@tk) AND ma_px IN (SELECT ma_px FROM #TMPdmpx)
			ORDER BY tk, ma_px, ma_vt, tp, stt
	END
END

