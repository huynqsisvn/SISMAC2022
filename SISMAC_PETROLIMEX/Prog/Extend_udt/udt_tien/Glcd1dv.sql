IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glcd1dv' AND type = 'P')
 DROP PROCEDURE [Glcd1dv]

GO

 CREATE PROCEDURE [dbo].[Glcd1dv]
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Ma_dvcs udt_para_ma_dm,
	@Advance AS VARCHAR(8000) = '', -- Điều kiện lọc danh mục khách hàng
	@Lang VARCHAR(50) = 'V'
AS
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	SELECT tk,ten_tk,ten_tk2,tk_cn,loai_tk,tk_sc,bac_tk,
			CAST(NULL as varchar(max)) as ma_cdkt, 
			CAST(NULL as varchar(max)) as ts_nv,
			CAST(NULL as varchar(max)) as khong_am
		INTO #dmtk
	FROM dmtk
	
	SELECT stt_rec, stt_rec0, ma_dvcs,
		ma_ct, ngay_ct, so_ct,
		dien_giai, tk, tk_du,
		ma_kh, ma_vv,
		ps_no, ps_no_nt, ps_co, ps_co_nt
	INTO #tDetail
	FROM ct00
	WHERE 1=0
	
	--IF RIGHT(@Ma_dvcs, 1) = '%'
	--	SET @Ma_dvcs = SUBSTRING(@Ma_dvcs, 1, LEN(@Ma_dvcs) - 1)
	
	DECLARE @Cmd NVARCHAR(4000), @LocDk NVARCHAR(4000)
	SET @Cmd = 'SELECT stt_rec, stt_rec0, ma_dvcs, ' +
		'ma_ct, ngay_ct, so_ct,' +
		'dien_giai, tk, tk_du,' +
		'ma_kh, ma_vv,' +
		'ps_no, ps_no_nt, ps_co, ps_co_nt' +
		' FROM ct00' + char(13) +
		' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + '''' +
			' AND dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1'
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
			
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1'
	ELSE
		SET @LocDk = 'dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1 AND ' + @Advance
	
	INSERT INTO #tDetail EXEC sp_ExecuteSql @Cmd

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt,
			(select udt_tien from udt where 1 = 0) as ps_no1, (select udt_tien_nt from udt where 1 = 0) as ps_no_nt1,
			(select udt_tien from udt where 1 = 0) as ps_co1, (select udt_tien_nt from udt where 1 = 0) as ps_co_nt1
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0

	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #dk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

	UPDATE #Dk SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0,
		ps_no1 = 0, ps_co1 = 0, ps_no_nt1 = 0, ps_co_nt1 = 0
	
	DECLARE @StartDate udt_ngay_ct
	SET @StartDate = dbo.GetStartDate(@Ngay_ct1)
	
	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #dk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_dvcs, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1,' +
		' 0, 0, 0, 0' +
		' FROM cdtk' +
		' WHERE tk != '''' AND nam = ' + STR(YEAR(@StartDate), 4) +
			' AND dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1'
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
	SET @Cmd = N'INSERT INTO #dk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_dvcs, tk, 0, 0, 0, 0, ' + 
		' 0, 0, 0, 0,' +
		' ps_no, ps_co, ps_no_nt, ps_co_nt' + 
		' FROM ct00' + char(13) +
		' WHERE tk != '''' AND ngay_ct BETWEEN ''' + CONVERT(char(8), @StartDate, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' +
			' AND dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1'
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt,
			(select udt_tien from udt where 1 = 0) as ps_no1, (select udt_tien_nt from udt where 1 = 0) as ps_no_nt1,
			(select udt_tien from udt where 1 = 0) as ps_co1, (select udt_tien_nt from udt where 1 = 0) as ps_co_nt1
		INTO #dkkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #dkkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	UPDATE #Dkkh SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0,
		ps_no1 = 0, ps_co1 = 0, ps_no_nt1 = 0, ps_co_nt1 = 0
	
	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #dkkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_dvcs, ma_kh, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1,' +
		' 0, 0, 0, 0' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@StartDate), 4) +
			' AND dbo.InList(ma_dvcs, ''' + @Ma_dvcs + ''','','') = 1'
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;

	WITH Balance
	AS
	(
		SELECT ma_dvcs, CASE WHEN b.tk_cn = 0 THEN '' ELSE ma_kh END AS ma_kh, #dkkh.tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dkkh JOIN #dmtk b ON #dkkh.tk = b.tk AND b.tk_cn = 1
		UNION ALL
		SELECT ma_dvcs, '' AS ma_kh, tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dk
			WHERE tk NOT IN (SELECT tk FROM #dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT ma_dvcs, CASE WHEN b.tk_cn = 0 THEN '' ELSE ma_kh END AS ma_kh, a.tk, 
			0, 0, 0, 0,
			0, 0, 0, 0,
			0, 0, 0, 0,
			ps_no as ps_no, ps_no_nt as ps_no_nt,
			ps_co as ps_co, ps_co_nt as ps_co_nt
		FROM #tDetail a JOIN #dmtk b ON a.tk = b.tk 
	)
	SELECT CAST(ma_dvcs AS NVARCHAR(MAX)) AS ma_dvcs, ma_kh,tk,
			SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
			SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
			SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
			SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
			SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
			SUM(ps_no + ps_no1) AS lk_no, SUM(ps_no_nt + ps_no_nt1) AS lk_no_nt,
			SUM(ps_co + ps_co1) AS lk_co, SUM(ps_co_nt + ps_co_nt1) AS lk_co_nt,
			(select udt_tien from udt) as no_ck, (select udt_tien_nt from udt) as no_ck_nt,
			(select udt_tien from udt) as co_ck, (select udt_tien_nt from udt) as co_ck_nt
	INTO #Glcd1dvCN
	FROM Balance
	GROUP BY ma_dvcs, ma_kh, tk
	
	SELECT DISTINCT ma_dvcs INTO #TmpDvTong FROM #Glcd1dvCN 
	SELECT tk,
					0 as no_dk, 0 as no_dk_nt,
					0 as co_dk, 0 as co_dk_nt,
					0 as ps_no, 0 as ps_no_nt,
					0 as ps_co, 0 as ps_co_nt,
					0 as no_dn, 0 as no_dn_nt,
					0 as co_dn, 0 as co_dn_nt,
					0 AS ps_no1, 0 AS ps_no_nt1,
					0 AS ps_co1, 0 AS ps_co_nt1,
					0 AS lk_no, 0 AS lk_no_nt,
					0 AS lk_co, 0 AS lk_co_nt,
					0 as no_ck, 0 as no_ck_nt,
					0 as co_ck, 0 as co_ck_nt
			INTO #Glcd1tkTemp
			FROM #Glcd1dvCN
			GROUP BY tk
	
	INSERT INTO #Glcd1dvCN
		SELECT b.ma_dvcs, '' as ma_kh, a.*
			FROM #Glcd1tkTemp a , #TmpDvTong b
			
	ALTER TABLE #Glcd1dvCN alter column ma_dvcs Nvarchar(100)
	
	IF (SELECT COUNT(1) FROM #TmpDvTong) > 1
		INSERT INTO #Glcd1dvCN
			SELECT CASE WHEN @Lang = 'V' THEN N'TỔNG' ELSE 'TOTAL' END as ma_dvcs, ma_kh, tk,
					SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
					SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
					SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
					SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
					SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
					SUM(ps_no + ps_no1) AS lk_no, SUM(ps_no_nt + ps_no_nt1) AS lk_no_nt,
					SUM(ps_co + ps_co1) AS lk_co, SUM(ps_co_nt + ps_co_nt1) AS lk_co_nt,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
			FROM #Glcd1dvCN
			GROUP BY ma_kh, tk
	
	UPDATE #Glcd1dvCN
		SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	UPDATE #Glcd1dvCN
		SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
		
	SELECT a.*
	INTO #Tonghop
	FROM #Glcd1dvCN a JOIN dmtk b ON a.tk = b.tk 
	WHERE b.tk_cn = 1 
	----#BRW#
	--SELECT '#Glcd1dvCN', * FROM #Glcd1dvCN WHERE tk LIKE '1111%' ORDER BY ma_kh, tk
	
	SELECT tmp.ma_dvcs, tmp.tk,
			SPACE(128) as tk0,
			MAX(ISNULL(#dmtk.loai_tk, 1)) AS loai_tk,
			MAX(#dmtk.tk_cn) AS tk_cn,
			MAX(#dmtk.tk_sc) AS tk_sc,
			MAX(#dmtk.bac_tk) AS bac_tk,
			MAX(#dmtk.ten_tk) AS ten_tk, 
			MAX(#dmtk.ten_tk2) As ten_tk2,
			MAX(#dmtk.tk_sc) AS  bold,
			SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
			SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
			SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
			SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
			SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
			SUM(ps_no + ps_no1) AS lk_no, SUM(ps_no_nt + ps_no_nt1) AS lk_no_nt,
			SUM(ps_co + ps_co1) AS lk_co, SUM(ps_co_nt + ps_co_nt1) AS lk_co_nt,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
	INTO #Glcd1dv
	FROM #Glcd1dvCN tmp LEFT JOIN #dmtk 
		ON #dmtk.tk = tmp.tk
	GROUP BY tmp.ma_dvcs, tmp.tk
	
	----#BRW#
	--SELECT '#Glcd1dv', * FROM #Glcd1dv WHERE tk LIKE '1111%' ORDER BY tk
	UPDATE #Glcd1dv
		SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	WHERE tk_cn = 0
	UPDATE #Glcd1dv
		SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
	WHERE tk_cn = 0
	
	----#BRW#
	--SELECT * FROM #Glcd1dv WHERE tk LIKE '333%' ORDER BY tk
	EXEC dbo.Glcd1dv;2
	
	INSERT INTO #Glcd1dv
		SELECT CASE WHEN @Lang = 'V' THEN N'TỔNG' ELSE 'TOTAL' END as ma_dvcs, tk,
					SPACE(128) as tk0,
					MAX(loai_tk),
					MAX(tk_cn) as tk_cn,
					MAX(tk_sc) AS tk_sc,
					MAX(bac_tk) AS bac_tk,
					MAX(ten_tk) AS ten_tk, 
					MAX(ten_tk2) As ten_tk2,
					MAX(tk_sc) AS  bold,
					SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
					SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
					SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
					SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
					SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
					SUM(ps_no + ps_no1) AS lk_no, SUM(ps_no_nt + ps_no_nt1) AS lk_no_nt,
					SUM(ps_co + ps_co1) AS lk_co, SUM(ps_co_nt + ps_co_nt1) AS lk_co_nt,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
			FROM #Glcd1dv
			where tk_sc = 1
			GROUP BY tk
			
	EXEC dbo.Glcd1dv;4 4
	
	UPDATE #Glcd1dv SET bold = CASE WHEN loai_tk != 1 OR bac_tk = 1 THEN 1 ELSE 0 END
	
	-- Select số liệu
	SELECT * FROM #Glcd1dv
	WHERE NOT (no_dk = 0 and no_dk_nt = 0 and co_dk = 0 and co_dk_nt = 0
		and ps_no = 0 and ps_no_nt = 0 and ps_co = 0 and ps_co_nt = 0
		and no_ck = 0 and no_ck_nt = 0 and co_ck = 0 and co_ck_nt = 0)
	ORDER BY tk, CASE WHEN ma_dvcs = CASE WHEN @Lang = 'V' THEN N'TỔNG' ELSE 'TOTAL' END THEN 1 ELSE 0 END, ma_dvcs
	
	SELECT ma_dvcs, SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
			SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
			SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
			SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
			SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
			SUM(lk_no) AS lk_no, SUM(lk_no_nt) AS lk_no_nt,
			SUM(lk_co) AS lk_co, SUM(lk_co_nt) AS lk_co_nt,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
	FROM #Glcd1dv
	WHERE loai_tk = 1 --LEN(RTRIM(tk)) = 3
	GROUP BY ma_dvcs
	------ Dữ liệu F5 - Chi tiết
	--SELECT #tDetail.*, dmct.ma_ct_in AS ma_ct0, dmkh.ten_kh, dmkh.ten_kh2
	--	FROM #tDetail LEFT JOIN dmct ON #tDetail.ma_ct = dmct.ma_ct
	--		LEFT JOIN dmkh ON #tDetail.ma_kh = dmkh.ma_kh
	--	WHERE #tDetail.tk LIKE '1111%'
	--	ORDER BY ngay_ct, so_ct
	
	
	--#BRW#
	SELECT @LocDk
END









 










GO

 CREATE PROCEDURE [dbo].[Glcd1dv];2 --Tính cdps của các tài khoản tổng hợp
AS
BEGIN
	DECLARE @Count int, @Num Int, @Bac_tk AS int, @Tk_cn AS int, @Tk_sc AS int
	DECLARE @Tk AS udt_para_ma_dm,@Ten_tk AS udt_ten_dien_giai,@Ten_tk2 AS udt_ten_dien_giai
	
	SELECT ROW_NUMBER() OVER(ORDER BY tk) AS stt, 
			bac_tk, tk_cn, tk_sc,
			tk, ten_tk, ten_tk2,
			tk_me
		INTO #dmtkTmp
		FROM dmtk
		WHERE loai_tk = 0 AND
		EXISTS (SELECT 1 FROM #dmtk WHERE #dmtk.tk = dmtk.tk AND ISNULL(ma_cdkt,'') LIKE '')
		ORDER BY tk
	
	SET @Count = @@ROWCOUNT + 1
	SET @Num = 1
	
	--#BRW#
	--SELECT @Count
	--SELECT * FROM #dmtkTmp
	--DROP TABLE #dmtkTmp
	
	DECLARE @dvCount int, @dvNum Int, @Ma_dvcs NVARCHAR(50)
	
	SELECT DISTINCT ma_dvcs, IDENTITY(int, 1, 1) as stt
	INTO #TmpDv
	FROM #Glcd1dv
	
	SET @dvCount = @@ROWCOUNT + 1
	SET @dvNum = 1
	
	WHILE @Num <= @Count
	BEGIN
		SELECT @Tk = tk, @Bac_tk = bac_tk, @Tk_cn = tk_cn, @Tk_sc = tk_sc,
				@Ten_tk = ten_tk, @Ten_tk2 = ten_tk2
			FROM #dmtkTmp
			WHERE stt = @Num
		SET @dvNum = 1
		WHILE @dvNum < @dvCount
		BEGIN
			SELECT @Ma_dvcs = ma_dvcs FROM #TmpDv WHERE stt = @dvNum
			
			EXEC dbo.Glcd1dv;3 @Tk, @Ten_tk, @Ten_tk2, @Bac_tk, @Tk_cn, @Tk_sc, @Ma_dvcs
			
			SET @dvNum = @dvNum + 1
		END
		
		SET @Num = @Num + 1
	END
END








 










GO

 CREATE PROCEDURE [dbo].[Glcd1dv];3 --Tính cdps của các tài khoản tổng hợp của 1 tài khoản
	@Tk udt_para_ma_dm, 
	@Ten_tk AS udt_ten_dien_giai, 
	@Ten_tk2 AS udt_ten_dien_giai,
	@Bac_tk Int,
	@Tk_cn Int,
	@Tk_sc Int,
	@Ma_dvcs NVARCHAR(100)
AS
BEGIN
	DECLARE @No_dk udt_tien,@Co_dk udt_tien,
		@Ps_no udt_tien,@Ps_co udt_tien,
		@No_ck udt_tien,@Co_ck udt_tien,
		@No_dn udt_tien, @Co_dn udt_tien,
		@Ps_no1 udt_tien, @Ps_co1 udt_tien,
		@Lk_no udt_tien, @Lk_co udt_tien
	DECLARE @No_dk_nt udt_tien_nt,@Co_dk_nt udt_tien_nt,
		@Ps_no_nt udt_tien_nt,@Ps_co_nt udt_tien_nt,
		@No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt,
		@No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt,
		@Ps_no_nt1 udt_tien_nt, @Ps_co_nt1 udt_tien_nt,
		@Lk_no_nt udt_tien_nt,@Lk_co_nt udt_tien_nt
	DECLARE @Tk1 udt_para_ma_dm
	SET @Tk1 = RTRIM(@Tk) + '%';
	
	--#MSG#
	PRINT ''
	PRINT @Tk
	PRINT 'Tk_cn' + STR(@Tk_cn)
	
	SELECT  
		SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
		SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
		SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
		SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
		SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
		SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
		SUM(ps_no1) AS ps_no1, SUM(ps_no_nt1) AS ps_no_nt1,
		SUM(ps_co1) AS ps_co1, SUM(ps_co_nt1) AS ps_co_nt1,
		SUM(lk_no) AS lk_no, SUM(lk_no_nt) AS lk_no_nt,
		SUM(lk_co) AS lk_co, SUM(lk_co_nt) AS lk_co_nt,
		SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
		SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
	INTO #TmpTHCN
	FROM #Glcd1dvCN
	WHERE tk LIKE @Tk1 AND ma_dvcs = @Ma_dvcs
		
	SELECT
		@No_dk = SUM(no_dk), @No_dk_nt = SUM(no_dk_nt), 
		@Co_dk = SUM(co_dk), @Co_dk_nt = SUM(co_dk_nt), 
		@Ps_no = SUM(ps_no), @Ps_no_nt = SUM(ps_no_nt), 
		@Ps_co = SUM(ps_co), @Ps_co_nt = SUM(ps_co_nt), 
		@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt), 
		@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt),
		@No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt), 
		@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
		@Ps_no1 = SUM(ps_no1), @Ps_no_nt1 = SUM(ps_no_nt1), 
		@Ps_co1 = SUM(ps_co1), @Ps_co_nt1 = SUM(ps_co_nt1),
		@Lk_no = SUM(lk_no), @Lk_no_nt = SUM(lk_no_nt), 
		@Lk_co = SUM(lk_co), @Lk_co_nt = SUM(lk_co_nt)
	FROM #TmpTHCN;
		
	IF EXISTS(SELECT tk FROM #Glcd1dv WHERE tk = @Tk AND ma_dvcs = @Ma_dvcs)
	BEGIN
		
		UPDATE #Glcd1dv SET tk = @Tk,
			ten_tk = @Ten_tk, ten_tk2 = @Ten_tk2, 
			bac_tk = @Bac_tk, loai_tk = 0, tk_cn = @Tk_cn, tk_sc = @Tk_sc,
			bold = 1,
			no_dk = @No_dk, no_dk_nt = @No_dk_nt, 
			co_dk = @Co_dk, co_dk_nt = @Co_dk_nt,
			ps_no = @Ps_no, ps_no_nt = @Ps_no_nt, 
			ps_co = @Ps_co, ps_co_nt = @Ps_co_nt,
			no_ck = @No_ck, no_ck_nt = @No_ck_nt, 
			co_ck = @Co_ck, co_ck_nt = @Co_ck_nt,
			no_dn = @No_dn, no_dn_nt = @No_dn_nt, 
			co_dn = @Co_dn, co_dn_nt = @Co_dn_nt,
			ps_no1 = @Ps_no1, ps_no_nt1 = @Ps_no_nt1, 
			ps_co1 = @Ps_co1,ps_co_nt1 = @Ps_co_nt1,
			lk_no = @Lk_no, lk_no_nt = @Lk_no_nt, 
			lk_co = @Lk_co, lk_co_nt = @Lk_co_nt
		WHERE tk = @Tk AND ma_dvcs = @Ma_dvcs
	END
	ELSE
		INSERT INTO #Glcd1dv(ma_dvcs, tk, ten_tk, ten_tk2, bac_tk, loai_tk, tk_cn, tk_sc, bold,
			no_dk, no_dk_nt, 
			co_dk, co_dk_nt, 
			ps_no, ps_no_nt, 
			ps_co, ps_co_nt, 
			no_ck, no_ck_nt, 
			co_ck, co_ck_nt, 
			no_dn, no_dn_nt, 
			co_dn,co_dn_nt,
			ps_no1, ps_no_nt1, 
			ps_co1, ps_co_nt1,
			lk_no, lk_no_nt, 
			lk_co, lk_co_nt)
		VALUES(@Ma_dvcs, @Tk, @Ten_tk, @Ten_tk2, @Bac_tk, 0, @Tk_cn, @Tk_sc, 1,
			@No_dk, @No_dk_nt, 
			@Co_dk, @Co_dk_nt, 
			@Ps_no, @Ps_no_nt, 
			@Ps_co, @Ps_co_nt, 
			@No_ck, @No_ck_nt, 
			@Co_ck, @Co_ck_nt,
			@No_dn, @No_dn_nt, 
			@Co_dn, @Co_dn_nt,
			@Ps_no1, @Ps_no_nt1, 
			@Ps_co1,@Ps_co_nt1,
			@Lk_no, @Lk_no_nt, 
			@Lk_co, @Lk_co_nt)
			
END








 










GO

 CREATE PROCEDURE [dbo].[Glcd1dv];4 --Tạo cây
	@Space int
AS
BEGIN
	UPDATE #Glcd1dv SET tk0 = tk --SPACE((bac_tk - 1) * @Space) + CASE WHEN loai_tk = 0 THEN '- ' ELSE '' END + LTRIM(tk)
END





