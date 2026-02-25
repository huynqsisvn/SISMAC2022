IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glcd1200_2' AND type = 'P')
 DROP PROCEDURE [Glcd1200_2]

GO

 CREATE PROCEDURE [dbo].[Glcd1200_2] 
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@mau_bc udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Advance AS VARCHAR(8000) = '' -- Điều kiện lọc danh mục khách hàng
AS
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	select dmmaubcct.tk, dmmaubcct.ma_so, dmmaubcct.ts_nv, dmmaubcct.khong_am, ISNULL(dmmaubcct.cong_no,0) as cong_no,
			dmtk.ten_tk,dmtk.ten_tk2,dmtk.tk_sc
		INTO #dmmaubcct
	from dmmaubcct INNER JOIN dmtk ON dmmaubcct.tk = dmtk.tk
	where dmmaubcct.mau_bc like @mau_bc and ISNULL(dmmaubcct.tk,'') not like ''

	SELECT tk,ten_tk,ten_tk2,tk_cn,loai_tk,tk_sc,bac_tk,
			CAST(NULL as varchar(max)) as ma_cdkt, 
			CAST(NULL as varchar(max)) as ts_nv,
			CAST(NULL as varchar(max)) as khong_am
		INTO #dmtk
	FROM dmtk

	--Xóa tk mẹ và con và chính nó
	DELETE #dmtk
	WHERE EXISTS (SELECT 1 FROM #dmmaubcct WHERE #dmmaubcct.tk LIKE rtrim(#dmtk.tk) + '%' OR #dmtk.tk LIKE rtrim(#dmmaubcct.tk) + '%' OR #dmtk.tk LIKE rtrim(#dmmaubcct.tk))
	
	--xem là tk chi tiết, không có bậc
	INSERT INTO #dmtk(tk,ten_tk,ten_tk2,tk_cn,loai_tk,tk_sc,bac_tk)
		SELECT distinct tk,ten_tk,ten_tk2,cong_no,1,tk_sc,1
		FROM #dmmaubcct
	
	UPDATE #dmtk
	SET ma_cdkt = (SELECT ',' + rtrim(#dmmaubcct.ma_so)
						FROM #dmmaubcct 
						WHERE #dmmaubcct.tk = #dmtk.tk 
						ORDER BY #dmmaubcct.ma_so FOR XML PATH('')),
		ts_nv = (SELECT distinct ',' + rtrim(#dmmaubcct.ts_nv)
						FROM #dmmaubcct 
						WHERE #dmmaubcct.tk = #dmtk.tk 
						FOR XML PATH('')),
		khong_am = (SELECT distinct ',' + rtrim(#dmmaubcct.khong_am)
						FROM #dmmaubcct 
						WHERE #dmmaubcct.tk = #dmtk.tk 
						FOR XML PATH(''))
	
	UPDATE #dmtk
	SET ma_cdkt = SUBSTRING(ma_cdkt,2,LEN(ma_cdkt)),
		ts_nv = SUBSTRING(ts_nv,2,LEN(ts_nv)),
		khong_am = SUBSTRING(khong_am,2,LEN(khong_am))
	WHERE ISNULL(ma_cdkt,'') NOT LIKE ''
	--select * from #dmtk

	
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
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
			
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ' + @Advance
	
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
	
	SET @Cmd = N'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1,' +
		' 0, 0, 0, 0' +
		' FROM cdtk' +
		' WHERE tk != '''' AND nam = ' + STR(YEAR(@StartDate), 4) +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	print (@cmd)		
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;

	SET @Cmd = N'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT tk, 0, 0, 0, 0, ' + 
		' 0, 0, 0, 0,' +
		' ps_no, ps_co, ps_no_nt, ps_co_nt' + 
		' FROM ct00' + char(13) +
		' WHERE tk != '''' AND ngay_ct BETWEEN ''' + CONVERT(char(8), @StartDate, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	
	print (@cmd)		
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
	SET @Cmd = N'INSERT INTO #dkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_kh, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1,' +
		' 0, 0, 0, 0' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@StartDate), 4) +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
			
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;		
	
	SET @Cmd = N'INSERT INTO #dkkh(ma_kh,tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt,' + 
		' ps_no1, ps_co1, ps_no_nt1, ps_co_nt1)' +
		' SELECT ma_kh,tk, 0, 0, 0, 0, ' + 
		' 0, 0, 0, 0,' +
		' ps_no, ps_co, ps_no_nt, ps_co_nt' + 
		' FROM ct00' + char(13) +
		' WHERE tk != '''' AND ngay_ct BETWEEN ''' + CONVERT(char(8), @StartDate, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct1 - 1, 112) + '''' +
			' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	
	print (@cmd)		
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
	--select * from #dmtk where tk like '1311%';
	--select * from #dkkh where tk like '1311%';
	--select * from #dk where tk like '1311%';
	--select * from #tDetail where tk like '1311%';
	
	WITH Balance
	AS
	(
		--http://forum.fast.com.vn/showthread.php?t=9880 số 3 không quan tam ma_kh
		SELECT CASE WHEN b.tk_cn = 0 THEN '' ELSE ma_kh END AS ma_kh, 
			b.tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dkkh a JOIN #dmtk b ON a.tk LIKE rtrim(b.tk) + '%'
		WHERE b.tk_cn = 1 AND b.loai_tk = 1
		UNION ALL
		SELECT '' AS ma_kh, b.tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dk JOIN #dmtk b ON #dk.tk LIKE rtrim(b.tk) + '%'
		WHERE b.tk_cn = 0 AND b.loai_tk = 1
		UNION ALL
		SELECT CASE WHEN b.tk_cn = 0 THEN '' ELSE a.ma_kh END AS ma_kh, b.tk, 
			0, 0, 0, 0,
			0, 0, 0, 0,
			0, 0, 0, 0,
			a.ps_no as ps_no, a.ps_no_nt as ps_no_nt,
			a.ps_co as ps_co, a.ps_co_nt as ps_co_nt
		FROM #tDetail a JOIN #dmtk b ON a.tk LIKE rtrim(b.tk) + '%'
		WHERE b.loai_tk = 1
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
	INTO #Glcd1200CN
	FROM Balance
	GROUP BY ma_kh, tk

	----#BRW#
	
	
	UPDATE #Glcd1200CN
		SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	
	UPDATE #Glcd1200CN
		SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
	--SELECT * FROM #tDetail where tk like '1311%'
	--SELECT * FROM #tDetail where tk like '3311%'
	
	--SELECT a.*
	--INTO #Tonghop
	--FROM #Glcd1200CN a JOIN #dmtk b ON a.tk = b.tk 
	--WHERE b.tk_cn = 1 
	
	----#BRW#
	--SELECT '#Glcd1200CN', * FROM #Glcd1200CN WHERE tk LIKE '111%' ORDER BY ma_kh, tk
	
	SELECT (select udt_ma_kh from udt) as ma_kh, tmp.tk,
			SPACE(128) as tk0,
			MAX(ISNULL(#dmtk.loai_tk, 1)) AS loai_tk,
			MAX(#dmtk.tk_cn) AS tk_cn,
			MAX(#dmtk.tk_sc) AS tk_sc,
			MAX(#dmtk.bac_tk) AS bac_tk,
			MAX(#dmtk.ten_tk) AS ten_tk, 
			MAX(#dmtk.ten_tk2) As ten_tk2,
			MAX(#dmtk.tk_sc) AS  bold,
			MAX(#dmtk.ma_cdkt) AS  ma_cdkt,
			MAX(#dmtk.ts_nv) AS  ts_nv,
			MAX(#dmtk.khong_am) AS  khong_am,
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
	INTO #Glcd1200
	FROM #Glcd1200CN tmp LEFT JOIN #dmtk 
		ON #dmtk.tk = tmp.tk
	GROUP BY tmp.tk
	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk like '1311'  ORDER BY tk

	UPDATE #Glcd1200
		SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	WHERE tk_cn = 0

	UPDATE #Glcd1200
		SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
	WHERE tk_cn = 0
	
	--DECLARE @FieldsOut VARCHAR(4000)
	--EXEC [GetMergeFields] '#Tonghop','#Glcd1200',@FieldsOut OUTPUT
		                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         
	----Post tiền hàng
	--EXEC ('INSERT INTO #Tonghop ( ' + @FieldsOut + ')
	--SELECT ' + @FieldsOut + '
	--FROM #Glcd1200 WHERE tk_cn = 0')


	EXEC dbo.Glcd1200;2 

	-- Xóa các tk không tồn tại trong dmtk
	DELETE #Glcd1200
	WHERE NOT EXISTS (SELECT 1 FROM #dmtk WHERE #dmtk.tk = #Glcd1200.tk)
	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk LIKE '111%' ORDER BY tk
	
	EXEC dbo.Glcd1200;4 4
	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk LIKE '111%' ORDER BY tk
	--154162642
	--UPDATE #Glcd1200 SET bold = CASE WHEN loai_tk != 1 OR bac_tk = 1 THEN 1 ELSE 0 END
	
	update #Glcd1200 set no_dk = CASE WHEN no_dk = 0 THEN null ELSE no_dk END,
					   co_dk = CASE WHEN co_dk = 0 THEN null ELSE co_dk END,
					   ps_no = CASE WHEN ps_no = 0 THEN null ELSE ps_no END,
					   ps_co = CASE WHEN ps_co = 0 THEN null ELSE ps_co END,
					   no_dn = CASE WHEN no_dn = 0 THEN null ELSE no_dn END,
					   co_dn = CASE WHEN co_dn = 0 THEN null ELSE co_dn END,
					   ps_no1 = CASE WHEN ps_no1 = 0 THEN null ELSE ps_no1 END,
					   ps_co1 = CASE WHEN ps_co1 = 0 THEN null ELSE ps_co1 END,
					   lk_no = CASE WHEN lk_no = 0 THEN null ELSE lk_no END,
					   lk_co = CASE WHEN lk_co = 0 THEN null ELSE lk_co END,
					   no_ck = CASE WHEN no_ck = 0 THEN null ELSE no_ck END,
					   co_ck = CASE WHEN co_ck = 0 THEN null ELSE co_ck END,
					   no_dk_nt = CASE WHEN no_dk_nt = 0 THEN null ELSE no_dk_nt END,
					   co_dk_nt = CASE WHEN co_dk_nt = 0 THEN null ELSE co_dk_nt END,
					   ps_no_nt = CASE WHEN ps_no_nt = 0 THEN null ELSE ps_no_nt END,
					   ps_co_nt = CASE WHEN ps_co_nt = 0 THEN null ELSE ps_co_nt END,
					   no_dn_nt = CASE WHEN no_dn_nt = 0 THEN null ELSE no_dn_nt END,
					   co_dn_nt = CASE WHEN co_dn_nt = 0 THEN null ELSE co_dn_nt END,
					   ps_no_nt1 = CASE WHEN ps_no_nt1 = 0 THEN null ELSE ps_no_nt1 END,
					   ps_co_nt1 = CASE WHEN ps_co_nt1 = 0 THEN null ELSE ps_co_nt1 END,
					   lk_no_nt = CASE WHEN lk_no_nt = 0 THEN null ELSE lk_no_nt END,
					   lk_co_nt = CASE WHEN lk_co_nt = 0 THEN null ELSE lk_co_nt END,
					   no_ck_nt = CASE WHEN no_ck_nt = 0 THEN null ELSE no_ck_nt END,
					   co_ck_nt = CASE WHEN co_ck_nt = 0 THEN null ELSE co_ck_nt END
	 
	SELECT * FROM #Glcd1200
	WHERE NOT (no_dk IS NULL and no_dk_nt IS NULL and co_dk IS NULL and co_dk_nt IS NULL
		and ps_no IS NULL and ps_no_nt IS NULL and ps_co IS NULL and ps_co_nt IS NULL
		and no_ck IS NULL and no_ck_nt IS NULL and co_ck IS NULL and co_ck_nt IS NULL
		and no_dn IS NULL and no_dn_nt IS NULL and co_dn IS NULL and co_dn_nt IS NULL
		and ps_no1 IS NULL and ps_no_nt1 IS NULL and ps_co1 IS NULL and ps_co_nt1 IS NULL
		and lk_no IS NULL and lk_no_nt IS NULL and lk_co IS NULL and lk_co_nt IS NULL)
	ORDER BY tk
	
	SELECT SUM(ISNULL(no_dk,0)) as no_dk, SUM(ISNULL(no_dk_nt,0)) as no_dk_nt,
			SUM(ISNULL(co_dk,0)) as co_dk, SUM(ISNULL(co_dk_nt,0)) as co_dk_nt,
			SUM(ISNULL(ps_no,0)) as ps_no, SUM(ISNULL(ps_no_nt,0)) as ps_no_nt,
			SUM(ISNULL(ps_co,0)) as ps_co, SUM(ISNULL(ps_co_nt,0)) as ps_co_nt,
			SUM(ISNULL(no_dn,0)) as no_dn, SUM(ISNULL(no_dn_nt,0)) as no_dn_nt,
			SUM(ISNULL(co_dn,0)) as co_dn, SUM(ISNULL(co_dn_nt,0)) as co_dn_nt,
			SUM(ISNULL(ps_no1,0)) AS ps_no1, SUM(ISNULL(ps_no_nt1,0)) AS ps_no_nt1,
			SUM(ISNULL(ps_co1,0)) AS ps_co1, SUM(ISNULL(ps_co_nt1,0)) AS ps_co_nt1,
			SUM(ISNULL(lk_no,0)) AS lk_no, SUM(ISNULL(lk_no_nt,0)) AS lk_no_nt,
			SUM(ISNULL(lk_co,0)) AS lk_co, SUM(ISNULL(lk_co_nt,0)) AS lk_co_nt,
			SUM(ISNULL(no_ck,0)) as no_ck, SUM(ISNULL(no_ck_nt,0)) as no_ck_nt,
			SUM(ISNULL(co_ck,0)) as co_ck, SUM(ISNULL(co_ck_nt,0)) as co_ck_nt
	FROM #Glcd1200
	WHERE bac_tk = 1
	
	SELECT SUM(ISNULL(no_dk,0)) as no_dk, SUM(ISNULL(no_dk_nt,0)) as no_dk_nt,
			SUM(ISNULL(co_dk,0)) as co_dk, SUM(ISNULL(co_dk_nt,0)) as co_dk_nt,
			SUM(ISNULL(ps_no,0)) as ps_no, SUM(ISNULL(ps_no_nt,0)) as ps_no_nt,
			SUM(ISNULL(ps_co,0)) as ps_co, SUM(ISNULL(ps_co_nt,0)) as ps_co_nt,
			SUM(ISNULL(no_dn,0)) as no_dn, SUM(ISNULL(no_dn_nt,0)) as no_dn_nt,
			SUM(ISNULL(co_dn,0)) as co_dn, SUM(ISNULL(co_dn_nt,0)) as co_dn_nt,
			SUM(ISNULL(ps_no1,0)) AS ps_no1, SUM(ISNULL(ps_no_nt1,0)) AS ps_no_nt1,
			SUM(ISNULL(ps_co1,0)) AS ps_co1, SUM(ISNULL(ps_co_nt1,0)) AS ps_co_nt1,
			SUM(ISNULL(lk_no,0)) AS lk_no, SUM(ISNULL(lk_no_nt,0)) AS lk_no_nt,
			SUM(ISNULL(lk_co,0)) AS lk_co, SUM(ISNULL(lk_co_nt,0)) AS lk_co_nt,
			SUM(ISNULL(no_ck,0)) as no_ck, SUM(ISNULL(no_ck_nt,0)) as no_ck_nt,
			SUM(ISNULL(co_ck,0)) as co_ck, SUM(ISNULL(co_ck_nt,0)) as co_ck_nt
	FROM #Glcd1200
	WHERE tk_sc = 1
	
	
	------ Dữ liệu F5 - Chi tiết
	--SELECT #tDetail.*, dmct.ma_ct_in AS ma_ct0, dmkh.ten_kh, dmkh.ten_kh2
	--	FROM #tDetail LEFT JOIN dmct ON #tDetail.ma_ct = dmct.ma_ct
	--		LEFT JOIN dmkh ON #tDetail.ma_kh = dmkh.ma_kh
	--	WHERE #tDetail.tk LIKE '1111%'
	--	ORDER BY ngay_ct, so_ct
	
	
	--#BRW#
	SELECT @LocDk
END
