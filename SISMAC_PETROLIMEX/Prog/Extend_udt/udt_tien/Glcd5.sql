IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glcd5' AND type = 'P')
 DROP PROCEDURE [Glcd5]

GO


 CREATE PROCEDURE [dbo].[Glcd5]
	@Ma_vv udt_para_ma_dm,
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Ma_dvcs udt_para_ma_dm,
	@Advance AS VARCHAR(8000) = '' -- Điều kiện lọc danh mục khách hàng
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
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
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + '''' +
			' AND ma_vv LIKE ''' + @Ma_vv + ''''
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
			
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ma_vv LIKE ''' + @Ma_vv + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + '''  AND ma_vv LIKE ''' + @Ma_vv + ''' AND ' + @Advance
	
	PRINT @Cmd + CHAR(13)
	INSERT INTO #tDetail EXEC sp_ExecuteSql @Cmd
	

	--Lấy cấu trúc của cdvv11
	SELECT ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt,
			(select udt_tien from udt where 1 = 0) as ps_no1, (select udt_tien_nt from udt where 1 = 0) as ps_no_nt1,
			(select udt_tien from udt where 1 = 0) as ps_co1, (select udt_tien_nt from udt where 1 = 0) as ps_co_nt1
		INTO #dk 
		FROM cdvv11 
		WHERE 1 = 0
	
	EXEC [dbo].[GetSDVV_DVCS] 0, @Ngay_ct1, @LocDk, 'INSERT INTO #dk(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

	UPDATE #Dk SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0,
		ps_no1 = 0, ps_co1 = 0, ps_no_nt1 = 0, ps_co_nt1 = 0
	
	DECLARE @StartDate udt_ngay_ct
	SET @StartDate = dbo.GetStartDate(@Ngay_ct1)
	
	--Tính dư đầu năm
	
	SET @Cmd = N'INSERT INTO #dk(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_dvcs, ma_kh, ma_vv, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1,' +
		' 0, 0, 0, 0' +
		' FROM cdvv' +
		' WHERE tk != '''' AND nam = ' + STR(YEAR(@StartDate), 4) +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	print (@cmd)		
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
	
	SET @Cmd = N'INSERT INTO #dk(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_dvcs, ma_kh, ma_vv, tk, 0, 0, 0, 0, ' + 
		' 0, 0, 0, 0,' +
		' ps_no, ps_co, ps_no_nt, ps_co_nt' + 
		' FROM ct00' + char(13) +
		' WHERE tk != '''' AND ngay_ct BETWEEN ''' + CONVERT(char(8), @StartDate, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + '''' +
			' AND ma_vv LIKE ''' + @Ma_vv + ''''
	
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	print (@cmd)
	EXEC sp_ExecuteSQL @Cmd;	
	
	DELETE a
		FROM #dk a 
		WHERE NOT EXISTS(SELECT 1 FROM dmtkvv b WHERE a.tk LIKE (LTRIM(RTRIM(b.tk)) + '%'))
	
	IF EXISTS(SELECT 1 FROM dmvv WHERE ma_vv = @Ma_vv AND du_kh_yn = 1)
	BEGIN
		UPDATE #dk SET ma_kh = ''
		UPDATE #tDetail SET ma_kh = ''
	END
	
	;WITH Balance
	AS
	(
		SELECT ma_kh, tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dk
			--WHERE tk NOT IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT ma_kh, tk, 
			0, 0, 0, 0,
			0, 0, 0, 0,
			0, 0, 0, 0,
			ps_no as ps_no, ps_no_nt as ps_no_nt,
			ps_co as ps_co, ps_co_nt as ps_co_nt
		FROM #tDetail
	)
	SELECT ma_kh,tk,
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
	INTO #Glcd1CN
	FROM Balance
	GROUP BY ma_kh, tk
	
	UPDATE #Glcd1CN
		SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt

	UPDATE #Glcd1CN
		SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END


		
	DELETE #Glcd1CN WHERE no_dk = 0 AND no_dk_nt = 0 AND co_dk = 0 AND co_dk_nt = 0 
					AND ps_no = 0 AND ps_no_nt = 0 AND ps_co = 0 AND ps_co_nt = 0
					AND no_dn = 0 AND no_dn_nt = 0 AND co_dn = 0 AND co_dn_nt = 0 
					AND no_ck = 0 AND no_ck_nt = 0 AND co_ck = 0 AND co_ck_nt = 0 

	;WITH CTE
	AS
	(
		SELECT a.ma_kh,a.tk,
					no_dk, no_dk_nt, co_dk, co_dk_nt,
					ps_no, ps_no_nt, ps_co, ps_co_nt,
					no_dn, no_dn_nt, co_dn, co_dn_nt,
					ps_no1, ps_no_nt1, ps_co1, ps_co_nt1,
					lk_no, lk_no_nt, lk_co, lk_co_nt,
					no_ck, no_ck_nt, co_ck, co_ck_nt
				FROM #Glcd1CN a LEFT JOIN dmtk b ON a.tk = b.tk 
				WHERE ISNULL(b.loai_tk, 1) = 1
		UNION ALL
		SELECT a.ma_kh,b.tk_me,
					no_dk, no_dk_nt, co_dk, co_dk_nt,
					ps_no, ps_no_nt, ps_co, ps_co_nt,
					no_dn, no_dn_nt, co_dn, co_dn_nt,
					ps_no1, ps_no_nt1, ps_co1, ps_co_nt1,
					lk_no, lk_no_nt, lk_co, lk_co_nt,
					no_ck, no_ck_nt, co_ck, co_ck_nt
				FROM CTE a JOIN dmtk b ON a.tk = b.tk
				WHERE ISNULL(b.tk_me, '') != ''
	)
	SELECT ma_kh,tk,
					no_dk, no_dk_nt, co_dk, co_dk_nt,
					ps_no, ps_no_nt, ps_co, ps_co_nt,
					no_dn, no_dn_nt, co_dn, co_dn_nt,
					ps_no1, ps_no_nt1, ps_co1, ps_co_nt1,
					lk_no, lk_no_nt, lk_co, lk_co_nt,
					no_ck, no_ck_nt, co_ck, co_ck_nt
				INTO #Th
				FROM CTE
	
	INSERT INTO #Th(ma_kh,tk,
					no_dk, no_dk_nt, co_dk, co_dk_nt,
					ps_no, ps_no_nt, ps_co, ps_co_nt,
					no_dn, no_dn_nt, co_dn, co_dn_nt,
					ps_no1, ps_no_nt1, ps_co1, ps_co_nt1,
					lk_no, lk_no_nt, lk_co, lk_co_nt,
					no_ck, no_ck_nt, co_ck, co_ck_nt)
	SELECT a.ma_kh,a.tk,
					no_dk, no_dk_nt, co_dk, co_dk_nt,
					ps_no, ps_no_nt, ps_co, ps_co_nt,
					no_dn, no_dn_nt, co_dn, co_dn_nt,
					ps_no1, ps_no_nt1, ps_co1, ps_co_nt1,
					lk_no, lk_no_nt, lk_co, lk_co_nt,
					no_ck, no_ck_nt, co_ck, co_ck_nt
				FROM #Glcd1CN a JOIN dmtk b ON a.tk = b.tk 
				WHERE b.loai_tk != 1
	
	SELECT (select udt_ma_kh from udt) as ma_kh, tmp.tk,
			tmp.tk as tk0,
			MAX(ISNULL(dmtk.loai_tk, 1)) AS loai_tk,
			MAX(dmtk.tk_cn) AS tk_cn,
			MAX(dmtk.tk_sc) AS tk_sc,
			MAX(dmtk.bac_tk) AS bac_tk,
			MAX(dmtk.ten_tk) AS ten_tk, 
			MAX(dmtk.ten_tk2) As ten_tk2,
			MAX(dmtk.tk_sc) AS  bold,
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
	INTO #Glcd1
	FROM #Th tmp LEFT JOIN dmtk 
		ON dmtk.tk = tmp.tk
	GROUP BY tmp.tk
	
	
	UPDATE #Glcd1 SET bold = CASE WHEN loai_tk != 1 OR bac_tk = 1 THEN 1 ELSE 0 END
	
	SELECT * FROM #Glcd1
		ORDER BY tk
	
	SELECT SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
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
	FROM #Glcd1CN
	--WHERE loai_tk = 1 --LEN(RTRIM(tk)) = 3
END


