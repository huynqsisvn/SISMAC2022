IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltctm133' AND type = 'P')
 DROP PROCEDURE [Gltctm133]

GO


CREATE PROCEDURE [dbo].[Gltctm133]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50) = '',
	@computername VARCHAR(50)= '',
	@processid VARCHAR(50)= ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	--SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @Cmd NVARCHAR(MAX), @Para NVARCHAR(MAX)
	DECLARE @LocDk NVARCHAR(4000)
				
	SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''

		 
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #TmCktk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #TmCktk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #TmCktk(ma_dvcs, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';
	--UPDATE #TmCktk SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd =  N'INSERT INTO #TmCktk(ma_dvcs, tk,' + 
									' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
									' SELECT ma_dvcs,tk,' + 
									' du_no1, du_co1, du_no_nt1, du_co_nt1' +
									' FROM cdtk' +
				' WHERE nam = ' + STR(YEAR(@Ngay_ct1), 4) +
                ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCktk'

	DELETE FROM TT133TmCktk WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCktk(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCktk

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ISNULL((SELECT ma_kh FROM cdkh WHERE 1 = 0), NULL) ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #TmCktk0 
		FROM cdtk11 
		WHERE 1 = 0
	
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #TmCktk0(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #TmCktk0(ma_dvcs, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';
	
	--Tính dư đầu năm
	
	SET @Cmd =  N'INSERT INTO #TmCktk0(ma_dvcs, tk, ' + 
									' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
									' SELECT ma_dvcs, tk, ' + 
									' du_no1, du_co1, du_no_nt1, du_co_nt1' +
									' FROM cdtk' +
				' WHERE nam = ' + STR(YEAR(@Ngay_ct3), 4) +
                ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCktk0'

--UPDATE #TmCktk0 SET no_dn = ISNULL(no_dn,0), co_dn = ISNULL(co_dn,0), no_dn_nt = ISNULL(no_dn_nt,0), co_dn_nt = ISNULL(co_dn_nt,0),du_no00= ISNULL(du_no00,0), du_co00= ISNULL(du_co00,0), du_no_nt00= ISNULL(du_no_nt00,0), du_co_nt00= ISNULL(du_co_nt00,0)

DELETE FROM TT133TmCktk0 WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCktk0(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCktk0
		  
	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #TmCkkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #TmCkkh(ma_dvcs, ma_kh, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';
	--UPDATE #TmCkkh SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	----Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #TmCkkh(ma_dvcs, ma_kh, tk, ' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_dvcs, ma_kh, tk, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@Ngay_ct1), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCkkh'
	
	DELETE FROM TT133TmCkkh WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCkkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCkkh

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkkh0
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #TmCkkh0(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDkh_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #TmCkkh0(ma_dvcs, ma_kh, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';

	--UPDATE #TmCkkh0 SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	SET @Cmd = N'INSERT INTO #TmCkkh0(ma_dvcs, ma_kh, tk, ' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_dvcs, ma_kh, tk, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@Ngay_ct3), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCkkh0'
	
	DELETE FROM TT133TmCkkh0 WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCkkh0(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCkkh0
	
	--cdvv
	--Lấy cấu trúc của cdvv11
	SELECT ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkvv
		FROM cdvv11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDvv_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #TmCkvv(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDvv_dvcs 0, @Ngay_ct1, @LocDk, 'INSERT INTO #TmCkvv(ma_dvcs, ma_kh, ma_vv, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';
	--UPDATE #TmCkvv SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	----Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #TmCkvv(ma_dvcs, ma_kh, ma_vv, tk, ' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_dvcs, ma_kh, ma_vv, tk, ' + 
		' du_no00, du_co00, du_no_nt00, du_co_nt00' +
		' FROM cdvv' +
		' WHERE nam = ' + STR(YEAR(@Ngay_ct1), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCkvv'
	
	DELETE FROM TT133TmCkvv WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCkvv(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCkvv
		 
	--select @Cmd
	--Lấy cấu trúc của cdvv11
	SELECT ma_dvcs, ma_vv, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #TmCkvv0
		FROM cdvv11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDvv_dvcs 1, @Ngay_ct4, @LocDk, 'INSERT INTO #TmCkvv0(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	--EXEC [dbo].GetSDvv_dvcs 0, @Ngay_ct3, @LocDk, 'INSERT INTO #TmCkvv0(ma_dvcs, ma_kh, ma_vv, tk, no_dn, co_dn, no_dn_nt, co_dn_nt)';
	
	--UPDATE #TmCkkh0 SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0

	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #TmCkvv0(ma_dvcs, ma_kh, ma_vv, tk, ' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_dvcs, ma_kh, ma_vv, tk, ' + 
		' du_no00, du_co00, du_no_nt00, du_co_nt00' +
		' FROM cdvv' +
		' WHERE nam = ' + STR(YEAR(@Ngay_ct3), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	EXEC sp_ExecuteSQL @Cmd;
	
	exec [SetNullToDefaultValueOfTempDb] '#TmCkvv0'
	
	DELETE FROM TT133TmCkvv0 WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCkvv0(ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, computername , processid)
		 SELECT ma_dvcs, ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			no_dn, no_dn_nt,
			co_dn, co_dn_nt, @computername , @processid
		 FROM #TmCkvv0
	
	DELETE FROM TT133TmpSoDu WHERE computername = @computername AND processid = @processid
	
	;WITH Sodu
	AS
	(
		select * from tt133tmCkkh
			WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1) AND computername = @computername AND processid = @processid
		UNION ALL
		SELECT * FROM tt133tmCktk
			WHERE tk NOT IN (SELECT tk FROM dmtk WHERE tk_cn = 1) AND computername = @computername AND processid = @processid
	)
	INSERT INTO TT133TmpSoDu(ma_kh, tk, no_ck, no_ck_nt,
			co_ck,
			co_ck_nt,
			no_dn,
			no_dn_nt,
			co_dn,
			co_dn_nt, computername , processid)
	SELECT ma_kh, tk,
			SUM(du_no00) as no_ck, SUM(du_no_nt00) as no_ck_nt,
			SUM(du_co00) as co_ck, SUM(du_co_nt00) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
			@computername , @processid
	FROM Sodu
	GROUP BY ma_kh, tk
	

	DELETE FROM TT133TmpSoDu0 WHERE computername = @computername AND processid = @processid
	
	;WITH Sodu0
	AS
	(
		select * from tt133tmCkkh0
			WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1) AND computername = @computername AND processid = @processid
		UNION ALL
		SELECT * FROM tt133tmCktk0
			WHERE tk NOT IN (SELECT tk FROM dmtk WHERE tk_cn = 1) AND computername = @computername AND processid = @processid
	)
	
	INSERT INTO TT133TmpSoDu0(ma_kh, tk, no_ck, no_ck_nt,
			co_ck,
			co_ck_nt,
			no_dn,
			no_dn_nt,
			co_dn,
			co_dn_nt, computername , processid)
	SELECT ma_kh, tk,
			SUM(du_no00) as no_ck, SUM(du_no_nt00) as no_ck_nt,
			SUM(du_co00) as co_ck, SUM(du_co_nt00) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
			@computername , @processid
	FROM Sodu0
	GROUP BY ma_kh, tk
		 
	---
	SELECT ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			SUM(ps_no) as ps_no,
			SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co,
			SUM(ps_co_nt) as ps_co_nt
		INTO #TmCt00Tmp
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi
			
	DELETE FROM TT133TmCt00Tmp WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCt00Tmp(ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			ps_no,
			ps_no_nt,
			ps_co,
			ps_co_nt, computername , processid)
		 SELECT ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			ps_no,
			ps_no_nt,
			ps_co,
			ps_co_nt, @computername , @processid
		 FROM #TmCt00Tmp
	
	SELECT ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			SUM(ps_no) as ps_no,
			SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co,
			SUM(ps_co_nt) as ps_co_nt
		INTO #TmCt00Tmp0
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct3 AND @Ngay_ct4
				AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi
		
	DELETE FROM TT133TmCt00Tmp0 WHERE computername = @computername AND processid = @processid
	INSERT INTO TT133TmCt00Tmp0(ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			ps_no,
			ps_no_nt,
			ps_co,
			ps_co_nt, computername , processid)
		 SELECT ngay_ct, tk, tk_du, ma_kh,ma_vv,ma_phi,
			ps_no,
			ps_no_nt,
			ps_co,
			ps_co_nt, @computername , @processid
		 FROM #TmCt00Tmp0

	UPDATE #TmCktk SET ma_kh = ''
	UPDATE #TmCktk0 SET ma_kh = ''
		
	--#OUTPUT#
	SELECT DISTINCT tk, ten_tk, ten_tk2 
		INTO #tk_tmp
	FROM dmtk b
	ORDER BY tk
	
	insert into #tk_tmp(tk,ten_tk,ten_tk2) values ('T_A',N'Cộng','Total')
	--insert into #tk_tmp(tk,ten_tk,ten_tk2) values ('T_B',N'Tổng cộng','Total')
	
	SELECT tk, ten_tk, ten_tk2 
		FROM #tk_tmp
		ORDER BY tk
	
	--SET @Cmd = ''
	--SET @Para = '@Ngay_ct1 SmallDateTime,
	--		@Ngay_ct2 udt_ngay_ct,
	--		@Ngay_ct3 udt_ngay_ct,
	--		@Ngay_ct4 udt_ngay_ct,
	--		@Mau udt_para_ma_dm,
	--		@Ma_dvcs udt_para_ma_dm,
	--		@Bu_tru BIT,
	--		@Page VARCHAR(50),
	--		@computername VARCHAR(50),
	--		@processid VARCHAR(50)'

	--EXEC SetNullToDefaultValue 'TT133GltctmMau', 'id'
			
	--SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
	--	'EXEC sp_ExecuteSql N''EXEC [' + RTRIM([procedure]) + '] @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, @Page,@computername,@processid'', N''' + @Para + ''',' +
	--		'@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, ''' + RTRIM(page) + ''',@computername,@processid;'
	--FROM TT133gltctm
	----WHERE page != 'VONCSH' AND (@Page = '' OR page = @Page)

			
	----SELECT @Cmd = @Cmd + CHAR(13) + CHAR(13) + 
	----	'PRINT ''Cal: ' + RTRIM([procedure]) + '''' +
	----	'EXEC sp_ExecuteSql N''EXEC [' + RTRIM([procedure]) + '] @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, @Page'', N''' + @Para + ''',' +
	----		'@Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, ''' + RTRIM(page) + ''';'
	----FROM TT133gltctm
	----WHERE page = 'VONCSH' AND (@Page = '' OR page = @Page)
	
	--PRINT @Cmd

	--EXEC sp_executeSql @cmd, @Para, @Ngay_ct1, @Ngay_ct2, @Ngay_ct3, @Ngay_ct4, @Mau, @Ma_dvcs, @Bu_tru, N'',@computername,@processid

	--SELECT * FROM TT133GltctmMau WHERE mau = @Mau
	
	----#BRW#
	--SELECT '#Tmdktk', * FROM #Tmdktk
	--SELECT '#Tmdkkh', * FROM #Tmdkkh
	--SELECT '#Tmdktk0', * FROM #Tmdktk0
	--SELECT '#Tmdkkh0', * FROM #Tmdkkh0
	--SELECT '#TmCktk', * FROM #TmCktk
	--SELECT '#TmCkkh', * FROM #TmCkkh
	--SELECT '#TmCktk0', * FROM #TmCktk0
	--SELECT '#TmCkkh0', * FROM #TmCkkh0
	--SELECT '#TmCt00Tmp', * FROM #TmCt00Tmp
	--SELECT '#TmCt00Tmp0', * FROM #TmCt00Tmp0
	
	--SELECT * FROM TT133GltctmMau WHERE mau = '' AND page = @Page

	
END
