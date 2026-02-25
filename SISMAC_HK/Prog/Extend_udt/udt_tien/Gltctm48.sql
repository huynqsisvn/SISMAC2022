IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltctm48' AND type = 'P')
 DROP PROCEDURE [Gltctm48]

GO
 CREATE PROCEDURE [dbo].[Gltctm48]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50) = ''
AS
BEGIN
	DECLARE @Cmd NVARCHAR(MAX), @Para NVARCHAR(MAX)
	DECLARE @LocDk NVARCHAR(4000)
				
	SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''

		--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #Tmdktk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #Tmdktk(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

		--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #Tmdktk0 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #Tmdktk0(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #TmCktk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #TmCktk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	----#BRW#
	--SELECT @Ngay_ct2 Ngay_ct, * FROM #TmCktk WHERE tk LIKE '112%'

	UPDATE #TmCktk SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd =  N'INSERT INTO #TmCktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
									' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
									' SELECT tk, 0, 0, 0, 0, ' + 
									' du_no1, du_co1, du_no_nt1, du_co_nt1' +
									' FROM cdtk' +
				' WHERE nam = ' + STR(YEAR(@Ngay_ct1), 4) +
                ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;


	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #TmCktk0 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #TmCktk0(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

	----#BRW#
	--SELECT @Ngay_ct4 Ngay_ct, * FROM #TmCktk0 WHERE tk LIKE '112%'
		
	UPDATE #TmCktk0 SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd =  N'INSERT INTO #TmCktk0(tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
									' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
									' SELECT tk, 0, 0, 0, 0, ' + 
									' du_no1, du_co1, du_no_nt1, du_co_nt1' +
									' FROM cdtk' +
				' WHERE nam = ' + STR(YEAR(@Ngay_ct3), 4) +
                ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;

	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #Tmdkkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #Tmdkkh(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #Tmdkkh0
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #Tmdkkh0(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #TmCkkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	UPDATE #TmCkkh SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #TmCkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_kh, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@Ngay_ct1), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkkh0
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #TmCkkh0(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	UPDATE #TmCkkh0 SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #TmCkkh0(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
				' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
				' SELECT ma_kh, tk, 0, 0, 0, 0, ' + 
				' du_no1, du_co1, du_no_nt1, du_co_nt1' +
				' FROM cdkh' +
				' WHERE nam = ' + STR(YEAR(@Ngay_ct3), 4) +
						' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	
	
	SELECT  ngay_ct, tk, tk_du, ma_kh,
			SUM(ps_no) as ps_no,
			SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co,
			SUM(ps_co_nt) as ps_co_nt
		INTO #TmCt00Tmp
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY ngay_ct, tk, tk_du, ma_kh
			
	
	SELECT ngay_ct, tk, tk_du, ma_kh,
			SUM(ps_no) as ps_no,
			SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co,
			SUM(ps_co_nt) as ps_co_nt
		INTO #TmCt00Tmp0
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct3 AND @Ngay_ct4
				AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY ngay_ct, tk, tk_du, ma_kh
		
	UPDATE #Tmdktk SET ma_kh = ''
	UPDATE #Tmdktk0 SET ma_kh = ''
	UPDATE #TmCktk SET ma_kh = ''
	UPDATE #TmCktk0 SET ma_kh = ''

	EXEC SetNullToDefaultValue 'Qd48GltctmMau', 'id'
	
	SET @Cmd = ''
	SET @Para = '@Ngay_ct1 SmallDateTime,
			@Ngay_ct2 udt_ngay_ct,
			@Ngay_ct3 udt_ngay_ct,
			@Ngay_ct4 udt_ngay_ct,
			@Mau udt_para_ma_dm,
			@Ma_dvcs udt_para_ma_dm,
			@Bu_tru BIT,
			@Page VARCHAR(50)'
			
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
		'EXEC sp_ExecuteSql N''EXEC [' + RTRIM([procedure]) + '] @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, @Page'', N''' + @Para + ''',' +
			'@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, ''' + RTRIM(page) + ''';'
	FROM Qd48gltctm
	WHERE page != 'P11' AND (@Page = '' OR page = @Page)

	print '#############################################3'		
	SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
		'PRINT ''Cal: ' + RTRIM([procedure]) + '''' +
		'EXEC sp_ExecuteSql N''EXEC [' + RTRIM([procedure]) + '] @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, @Page'', N''' + @Para + ''',' +
			'@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, ''' + RTRIM(page) + ''';'
	FROM Qd48gltctm
	WHERE page = 'P11' AND (@Page = '' OR page = @Page)
	
	PRINT @Cmd
	
	EXEC sp_executeSql @cmd, @Para, @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, N''
	
	--SELECT * FROM Qd48GltctmMau WHERE mau = @Mau
	
	----#BRW#
	--SELECT '#Tmdktk', * FROM #Tmdktk
	--SELECT '#Tmdkkh', * FROM #Tmdkkh
	--SELECT '#Tmdktk0', * FROM #Tmdktk0
	--SELECT '#Tmdkkh0', * FROM #Tmdkkh0
	--SELECT '#TmCktk', * FROM #TmCktk WHERE tk LIKE '112%'
	--SELECT '#TmCkkh', * FROM #TmCkkh
	--SELECT '#TmCktk0', * FROM #TmCktk0 WHERE tk LIKE '112%'
	--SELECT '#TmCkkh0', * FROM #TmCkkh0
	--SELECT '#TmCt00Tmp', * FROM #TmCt00Tmp
	--SELECT '#TmCt00Tmp0', * FROM #TmCt00Tmp0
	
	--#OUTPUT#
	SELECT DISTINCT a.tk, b.ten_tk, b.ten_tk2 
		FROM Qd48GltctmMau a LEFT JOIN dmtk b ON a.tk = b.tk
		WHERE a.page = 'P11'
		ORDER BY a.tk
END

