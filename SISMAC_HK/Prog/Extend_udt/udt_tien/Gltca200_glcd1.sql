IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltca200_glcd1' AND type = 'P')
 DROP PROCEDURE [Gltca200_glcd1]

GO



 CREATE PROCEDURE [dbo].[Gltca200_glcd1] 
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Ma_dvcs udt_para_ma_dm,
	@Advance AS VARCHAR(8000) = '', -- Điều kiện lọc danh mục khách hàng
	@OutputInsert AS VARCHAR(8000) = ''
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


	WITH Balance
	AS
	(
		--http://forum.fast.com.vn/showthread.php?t=9880 số 3 không quan tam ma_kh
		SELECT b.tk_cn, CASE WHEN b.tk_cn != 1 THEN '' ELSE ma_kh END AS ma_kh, 
			a.tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dkkh a JOIN #dmtk b ON a.tk = b.tk AND b.tk_cn = 1
			--WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT 0, '' AS ma_kh, tk, 
			du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			no_dn, co_dn, no_dn_nt, co_dn_nt,
			ps_no1, ps_co1, ps_no_nt1, ps_co_nt1,
			(select udt_tien from udt) as ps_no, (select udt_tien_nt from udt) as ps_no_nt,
			(select udt_tien from udt) as ps_co, (select udt_tien_nt from udt) as ps_co_nt
		FROM #dk
			WHERE tk NOT IN (SELECT tk FROM #dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT  b.tk_cn,CASE WHEN b.tk_cn = 0 THEN '' ELSE a.ma_kh END AS ma_kh, a.tk, 
			0, 0, 0, 0,
			0, 0, 0, 0,
			0, 0, 0, 0,
			a.ps_no as ps_no, a.ps_no_nt as ps_no_nt,
			a.ps_co as ps_co, a.ps_co_nt as ps_co_nt
		FROM #tDetail a JOIN #dmtk b ON a.tk = b.tk 
	)
	SELECT tk_cn, ma_kh,tk,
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
	GROUP BY tk_cn, ma_kh, tk

	----#BRW#
	--SELECT '#Glcd1200CN' as '#Glcd1200CN', * FROM #Glcd1200CN
	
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
	--SELECT '#Glcd1200', * FROM #Glcd1200  ORDER BY tk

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

	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk LIKE '111%' ORDER BY tk
	
	EXEC dbo.Gltca200_glcd1;2
	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk LIKE '111%' ORDER BY tk
	
	EXEC dbo.Gltca200_glcd1;4 4
	
	----#BRW#
	--SELECT '#Glcd1200', * FROM #Glcd1200 WHERE tk LIKE '111%' ORDER BY tk
	
	UPDATE #Glcd1200 SET bold = CASE WHEN loai_tk != 1 OR bac_tk = 1 THEN 1 ELSE 0 END
	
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
	 
	SELECT * Into #Glcd1_Return
	FROM #Glcd1200	
	WHERE NOT (no_dk IS NULL and no_dk_nt IS NULL and co_dk IS NULL and co_dk_nt IS NULL
		and ps_no IS NULL and ps_no_nt IS NULL and ps_co IS NULL and ps_co_nt IS NULL
		and no_ck IS NULL and no_ck_nt IS NULL and co_ck IS NULL and co_ck_nt IS NULL
		and no_dn IS NULL and no_dn_nt IS NULL and co_dn IS NULL and co_dn_nt IS NULL)
	ORDER BY tk
		
	IF @OutputInsert = ''
		SELECT * FROM #Glcd1_Return ORDER BY tk
	ELSE
		IF @OutputInsert != '' AND @OutputInsert LIKE '%INSERT%'
			BEGIN
				DECLARE @OutCmd NVARCHAR(4000)
				SET @OutCmd = @OutputInsert +
					N' SELECT tk, no_dk, no_dk_nt, co_dk, co_dk_nt, no_ck, no_ck_nt, co_ck, co_ck_nt FROM #Glcd1_Return ORDER BY tk';
				
				EXEC sp_ExecuteSql @OutCmd
			END
END














 

















GO


CREATE PROCEDURE [dbo].[Gltca200_glcd1];2 --Tính cdps của các tài khoản tổng hợp 
AS
BEGIN
	DECLARE @Count int, @Num Int, @Bac_tk AS int, @Tk_cn AS int, @Tk_sc AS int
	DECLARE @Tk AS udt_para_ma_dm,@Ten_tk AS udt_ten_dien_giai,@Ten_tk2 AS udt_ten_dien_giai,@Tk_me udt_para_ma_dm
	
	SELECT ROW_NUMBER() OVER(ORDER BY tk) AS stt, 
			bac_tk, tk_cn, tk_sc,
			tk, ten_tk, ten_tk2,
			tk_me
		INTO #dmtkTmp
		FROM dmtk
		WHERE loai_tk = 0 AND
		EXISTS (SELECT 1 FROM #dmtk WHERE #dmtk.tk = dmtk.tk)
		ORDER BY tk
	
	SET @Count = @@ROWCOUNT + 1
	SET @Num = 1
	
	--SELECT @Count
	--SELECT * FROM #dmtkTmp
	--DROP TABLE #dmtkTmp
	
	WHILE @Num <= @Count
	BEGIN
		SELECT @Tk = tk, @Bac_tk = bac_tk, @Tk_cn = tk_cn, @Tk_sc = tk_sc,
				@Ten_tk = ten_tk, @Ten_tk2 = ten_tk2,
				@Tk_me = ISNULL(Tk_me, '')
			FROM #dmtkTmp
			WHERE stt = @Num
		--153035549
		EXEC dbo.Gltca200_glcd1;3 @Tk, @Ten_tk, @Ten_tk2, @Bac_tk, @Tk_cn, @Tk_sc, @Tk_me
		
		SET @Num = @Num + 1
	END
END














 

















GO


 CREATE PROCEDURE [dbo].[Gltca200_glcd1];3 --Tính cdps của các tài khoản tổng hợp của 1 tài khoản 
	@Tk udt_para_ma_dm, 
	@Ten_tk AS udt_ten_dien_giai, 
	@Ten_tk2 AS udt_ten_dien_giai,
	@Bac_tk Int,
	@Tk_cn Int,
	@Tk_sc Int,
	@Tk_me udt_para_ma_dm
AS
BEGIN
	DECLARE @No_dk udt_tien, @Co_dk udt_tien,
		@Ps_no udt_tien, @Ps_co udt_tien,
		@No_ck udt_tien, @Co_ck udt_tien,
		@No_dn udt_tien, @Co_dn udt_tien,
		@Ps_no1 udt_tien, @Ps_co1 udt_tien,
		@Lk_no udt_tien, @Lk_co udt_tien

	DECLARE @No_dk_nt udt_tien_nt, @Co_dk_nt udt_tien_nt,
		@Ps_no_nt udt_tien_nt, @Ps_co_nt udt_tien_nt,
		@No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt,
		@No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt,
		@Ps_no_nt1 udt_tien_nt, @Ps_co_nt1 udt_tien_nt,
		@Lk_no_nt udt_tien_nt, @Lk_co_nt udt_tien_nt

	DECLARE @Tk1 udt_para_ma_dm
	SET @Tk1 = RTRIM(@Tk) + '%';
	
	--#MSG#
	PRINT ''
	PRINT @Tk
	PRINT 'Tk_cn' + STR(@Tk_cn)
	--Yeu cau akhanh là tk tong hop thì sum len ko bù trừ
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
		INTO #TmpTHCN
	FROM #Glcd1200CN
	WHERE tk LIKE @Tk1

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
		
	IF EXISTS(SELECT tk FROM #Glcd1200 WHERE tk = @Tk)
	BEGIN
		
		UPDATE #Glcd1200 SET tk = @Tk,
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
		WHERE tk = @Tk
	END
	ELSE
		INSERT INTO #Glcd1200(tk, ten_tk, ten_tk2, bac_tk, loai_tk, tk_cn, tk_sc, bold,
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
		VALUES(@Tk, @Ten_tk, @Ten_tk2, @Bac_tk, 0, @Tk_cn, @Tk_sc, 1,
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


 CREATE PROCEDURE [dbo].[Gltca200_glcd1];4 --Tạo cây 
	@Space int
AS
BEGIN
	UPDATE #Glcd1200 SET tk0 = tk --SPACE((bac_tk - 1) * @Space) + CASE WHEN loai_tk = 0 THEN '- ' ELSE '' END + LTRIM(tk)
END
