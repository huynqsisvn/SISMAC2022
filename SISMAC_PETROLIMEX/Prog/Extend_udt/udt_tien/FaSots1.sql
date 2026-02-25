IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaSots1' AND type = 'P')
 DROP PROCEDURE [FaSots1]

GO


CREATE PROCEDURE [dbo].[FaSots1]
	@Nam INT,
	@Ky INT,
	@Ngay_giam_ts udt_ngay_ct = null,
	@Ma_bpts udt_para_ma_dm,
	@Advance NVARCHAR(4000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	
	
	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Nam, @Ky)
	--SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Nam + 1, @Ky)
	--SET @Ngay_ct2 = DATEADD(DAY, -1, @Ngay_ct2)
set @Ngay_ct2 = @Ngay_ct1
	--;WITH CTE0
	--AS
	--(
	--	SELECT ROW_NUMBER() OVER(PARTITION BY so_the_ts ORDER BY so_the_ts, nam, ky DESC) stt,  so_the_ts, nam, ky
	--	FROM ctbpts
	--	WHERE nam * 12 + ky <= @Nam * 12 + @Ky
	--		AND ma_bpts LIKE @Ma_bpts
	--)
	--SELECT so_the_ts
	--INTO #bpts
	--FROM CTE0
	--WHERE stt = 1
	
	SELECT IDENTITY(INT, 1,1) id,
		CAST(NULL AS CHAR(1)) AS fsort, 
		CAST(NULL AS int) AS stt, 
		CAST(NULL AS int) AS id_ma_nv, 
		(select udt_para_ma_dm from udt) AS so_ct, 
		(select udt_ngay_ct from udt) AS ngay_ct, 
		CAST(NULL AS NUMERIC(1)) as ts0, 
		so_the_ts, ten_ts, ten_ts2, nuoc_sx, ngay_mua, so_hieu_ts, 
		(select udt_tien from udt) as nguyen_gia, 
		so_ky_kh, ly_do_giam, ma_giam_ts,
		CASE WHEN so_ky_kh = 0 THEN 000.00 ELSE round((12*100)/so_ky_kh, 2) END as tl_kh, 
		(select udt_tien from udt) as muc_kh, 
		(select udt_tien from udt) as gt_da_kh, 
		(select udt_para_ma_dm from udt) as so_ct_giam, 
		CASE WHEN ngay_giam <= @Ngay_ct2 THEN ngay_giam ELSE (select udt_ngay_ct from udt) END as ngay_giam, 
		(select udt_dvt from udt) as dvt, 
		(select udt_so_luong from udt) as so_luong, 
		(select udt_tien from udt) as tien, 
		(select udt_so_luong from udt) as sl_giam, 
		(select udt_tien from udt) as tien_giam, 
		(select udt_ghi_chu from udt) as ghi_chu,
		ma_dvcs,
		ma_bpts,
		nh_ts,
		tk_kh,
		tk_cp,
		nh_ts1,
		nh_ts2,
		nh_ts3,
		loai_ts
	INTO #FaSots1
	FROM Dmts
	WHERE 1 = 0
	
	DECLARE @Cmd NVARCHAR(4000), @Para NVARCHAR(4000)
	SET @Para = N'@Ngay_gts SmallDateTime, @Ngay2 SmallDateTime'
	
	SET @Cmd = 'INSERT INTO #FaSots1(fsort, stt,id_ma_nv, so_ct, ngay_ct, ts0, ' + CHAR(13) + 
			'nguyen_gia, muc_kh, gt_da_kh, dvt, so_luong, tien, sl_giam, tien_giam, ghi_chu, ' + CHAR(13) + 
			'so_the_ts, ten_ts, ten_ts2, nuoc_sx, ngay_mua, so_hieu_ts, ' + CHAR(13) +
			'so_ky_kh, ly_do_giam, ma_giam_ts,' + CHAR(13) +
			'tl_kh,' + CHAR(13) +
			'so_ct_giam, ' + CHAR(13) +
			'ngay_giam, ma_dvcs,
			ma_bpts,
			nh_ts,
			tk_kh,
			tk_cp,
			nh_ts1,
			nh_ts2,
			nh_ts3,
			loai_ts) ' + CHAR(13) +
		'SELECT ts0, '''',b.id, b.so_ct, b.ngay_ct, ts0,' + CHAR(13) +
			'CASE WHEN b.tang_giam = 1 THEN 1 ELSE -1 END * b.nguyen_gia, b.gt_kh_ky, 0, '''', 1, 0, 1, 0, d.ghi_chu,' + CHAR(13) +
			'd.so_the_ts, d.ten_ts, d.ten_ts2, d.nuoc_sx, d.ngay_mua, d.so_hieu_ts, ' + CHAR(13) +
			'CASE WHEN ts0 = 1 THEN d.so_ky_kh ELSE b.so_ky END, d.ly_do_giam, d.ma_giam_ts,' + CHAR(13) +
			'0,' + CHAR(13) +
			'rtrim(d.so_ct) as so_ct_giam, ' + CHAR(13) +
			'CASE WHEN d.ngay_giam <= @Ngay2 THEN d.ngay_giam ELSE (select udt_ngay_ct from udt) END as ngay_giam, d.ma_dvcs,
			' + 'd.ma_bpts,d.nh_ts,d.tk_kh,d.tk_cp,d.nh_ts1,d.nh_ts2,d.nh_ts3,d.loai_ts ' + CHAR(13) +
			'FROM Dmts d INNER JOIN ctdmts b ON d.so_the_ts = b.so_the_ts' + CHAR(13) +
			'WHERE d.ngay_mua <= @Ngay2' + CHAR(13) +
				' AND (dbo.[IsDateNull](d.ngay_giam) = 1 OR dbo.[IsDateNull](@Ngay_gts) = 1 OR d.ngay_giam > @Ngay_gts)
					AND ngay_tg <= @Ngay2'
	
	SET @Advance = REPLACE(@Advance, 'so_the_ts', 'd.so_the_ts')
	IF @Advance != '' AND @Advance != '1=0'
		SET @Cmd = @Cmd + ' AND ' + @Advance
			
	SELECT 1 AS A INTO #Ts_Bp WHERE 1 = 0
	EXEC [GetDstsofBp] @Nam, @Ky, @Ma_bpts, '#Ts_Bp',2

	IF @ma_bpts NOT LIKE ''
	BEGIN		
		SET @Cmd = @Cmd + ' AND (d.so_the_ts in (SELECT so_the_ts from #Ts_Bp))'
	END
	print @Cmd
	EXECUTE sp_executeSql @Cmd, @Para, @Ngay_gts = @Ngay_giam_ts, @Ngay2 = @Ngay_ct2


	UPDATE #FaSots1 SET so_ct_giam = '', ly_do_giam = '', sl_giam = 0 WHERE ngay_giam IS NULL

	UPDATE #FaSots1
	SET tl_kh = CASE WHEN so_ky_kh = 0 THEN 000.00 ELSE round((1/so_ky_kh)*100, 2) END

	UPDATE #FaSots1
	SET tien = so_luong * nguyen_gia
	--EXEC dbo.FaSots1;2 @Ngay_ct2 --Tinh nguyen gia

	IF (select count(1) from #Ts_Bp) > 0
	BEGIN
		UPDATE #FaSots1
		SET ma_bpts = #Ts_Bp.ma_bpts
		FROM #FaSots1 INNER JOIN #Ts_Bp ON #FaSots1.so_the_ts = #Ts_Bp.so_the_ts
	END
	
	EXEC dbo.FaSots1;3 @Nam, @Ky --Tinh gia tri da khau hao

	EXEC dbo.FaSots1;4 --Bo sung thong tin

	EXEC dbo.FaSots1;5 --Tinh stt

	--Output
	Update #FaSots1 Set so_ky_kh = 0 Where so_ky_kh is null
	Update #FaSots1 Set tl_kh = 0 Where tl_kh is null
	Update #FaSots1 Set muc_kh = 0 Where muc_kh is null
	Update #FaSots1 Set gt_da_kh = 0 Where gt_da_kh is null
	Update #FaSots1 Set so_ct = LTRIM(RTRIM(so_ct))
	
	SELECT 'output', * FROM #FaSots1 ORDER BY so_the_ts,loai_ts, ngay_mua, ngay_ct, so_ct, fsort
	--SELECT @Ngay_ct1 ngay_ct1, @Ngay_ct2 ngay_ct2, @Ma_bpts Ma_bpts
	--SELECT '#Ts_Bp', * FROM #Ts_Bp
END
	
	






















--Tinh nguyen gia





















GO



 CREATE PROCEDURE [dbo].[FaSots1];2
	@ngay2 as udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	;WITH CTE0
	AS
	(
		SELECT c.so_the_ts, 
			MAX(c.ngay_ct) as ngay_ct, 
			MAX(c.so_ct) AS so_ct, 
			SUM(c.nguyen_gia) as nguyen_gia
		FROM ctdmts c JOIN #FaSots1 t ON c.so_the_ts = t.so_the_ts
		WHERE c.ts0 = 1
		GROUP BY c.so_the_ts
	)
	UPDATE #FaSots1 SET ngay_ct = e.ngay_ct,
		so_ct = e.so_ct,
		nguyen_gia = e.nguyen_gia,
		tien= e.nguyen_gia,
		muc_kh = e.nguyen_gia * t.tl_kh/ 100
	FROM #FaSots1 t JOIN CTE0 e ON t.so_the_ts = e.so_the_ts
	
	--Lay cac thong tin dieu chinh giam
	INSERT INTO #FaSots1(fsort, ts0, so_the_ts, ten_ts, ten_ts2, 
		ngay_ct, so_ct, so_luong, tien, nguyen_gia,ma_dvcs,
			ma_bpts,
			tk_ts,
			tk_kh,
			tk_cp,
			nh_ts1,
			nh_ts2,
			nh_ts3,
			loai_ts,
			ngay_mua,
			so_ky_kh,
			tl_kh,
			muc_kh)
	SELECT '5', c.ts0, c.so_the_ts, 
		d.ten_ts AS ten_ts, d.ten_ts2 as ten_ts2,
		c.ngay_ct, c.so_ct, 1,
		CASE WHEN tang_giam = 2 THEN -1 * c.nguyen_gia ELSE c.nguyen_gia END,
		CASE WHEN tang_giam = 2 THEN -1 * c.nguyen_gia ELSE c.nguyen_gia END,ma_dvcs,
			d.ma_bpts,
			d.tk_ts,
			d.tk_kh,
			d.tk_cp,
			d.nh_ts1,
			d.nh_ts2,
			d.nh_ts3,
			d.loai_ts,
			d.ngay_mua,
			c.so_ky,
			CASE WHEN c.so_ky = 0 THEN 000.00 ELSE round((12*100)/c.so_ky, 2) END as tl_kh,
			(CASE WHEN tang_giam = 2 THEN -1 * c.nguyen_gia ELSE c.nguyen_gia END) * (CASE WHEN c.so_ky = 0 THEN 000.00 ELSE round((12*100)/c.so_ky, 2) END)/ 100
	FROM ctdmts c JOIN dmts d ON c.so_the_ts = d.so_the_ts
	WHERE c.so_the_ts IN (SELECT so_the_ts FROM #FaSots1) AND c.ts0 = 0
	and ngay_tg <= @ngay2
	
	--;WITH CTE0
	--AS
	--(
	--	SELECT c.so_the_ts, 
	--		MAX(c.ngay_ct) as ngay_ct, 
	--		MAX(c.so_ct) AS so_ct, 
	--		SUM(c.nguyen_gia) as nguyen_gia
	--	FROM ctdmts c JOIN #FaSots1 t ON c.so_the_ts = t.so_the_ts
	--	--160308083047--WHERE c.ts0 = 1
	--	GROUP BY c.so_the_ts
	--)
	--UPDATE #FaSots1 SET ngay_ct = e.ngay_ct,
	--	so_ct = e.so_ct,
	--	nguyen_gia = e.nguyen_gia,
	--	tien= e.nguyen_gia,
	--	muc_kh = e.nguyen_gia * t.tl_kh/ 100
	--FROM #FaSots1 t JOIN CTE0 e ON t.so_the_ts = e.so_the_ts
END

	






















--Tinh gia tri da khau hao






















GO



 CREATE PROCEDURE [dbo].[FaSots1];3
	@Nam udt_nam,
	@Ky INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--;WITH CTE0
	--AS
	--(
	--	SELECT so_the_ts, MAX(nam * 12 + ky) as ky
	--	FROM ctkhts
	--	WHERE nam * 12 + ky <= @Nam * 12 + @Ky
	--	GROUP BY so_the_ts
	--)
	
	--SELECT c.so_the_ts, SUM(/*ISNULL(c.gt_da_kh,0) + */isnull(c.Gt_kh_ky,0)) as gt_da_kh
	--INTO #Tmp
	--FROM ctkhts c JOIN CTE0 e ON c.nam * 12 + c.ky = e.ky and c.so_the_ts = e.so_the_ts
	--GROUP BY c.so_the_ts
	SELECT c.so_the_ts,c.id_ma_nv, SUM(ISNULL(d.gt_da_kh,0) + isnull(c.Gt_kh_ky,0)) as gt_da_kh
	INTO #Tmp
	FROM ctkhts c INNER JOIN ctdmts d ON c.id_ma_nv = d.id
	WHERE c.nam * 12 + c.ky <= @Nam * 12 + @Ky
	GROUP BY c.so_the_ts,c.id_ma_nv

	UPDATE #FaSots1 SET gt_da_kh = isnull(b.gt_da_kh,0)
	FROM #FaSots1 a JOIN #Tmp b ON a.so_the_ts = b.so_the_ts AND a.id_ma_nv = b.id_ma_nv
	WHERE a.ngay_giam IS NOT NULL
	
END





















--Bo sung thong tin






















GO



 CREATE PROCEDURE [dbo].[FaSots1];4
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	;WITH CTE0
	AS
	(
		SELECT so_the_ts, 
			SUM(nguyen_gia) as tien_giam
		FROM #FaSots1
		GROUP BY so_the_ts
	)
	UPDATE #FaSots1 SET	tien_giam = c.tien_giam
	FROM #FaSots1 t JOIN CTE0 c ON t.so_the_ts = c.so_the_ts
	WHERE ngay_giam IS NOT NULL AND ts0 = 1
	
END
























--Tinh stt






















GO



 CREATE PROCEDURE [dbo].[FaSots1];5
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	;WITH CTE0
	AS
	(
		SELECT ROW_NUMBER() OVER(ORDER BY loai_ts, ngay_mua, so_the_ts, ngay_ct, so_ct, fsort) stt, id, so_the_ts
		FROM #FaSots1
	)
	UPDATE #FaSots1 SET stt = STR(c.stt, 5)
	FROM #FaSots1 t JOIN CTE0 c ON t.id = c.id
	
END

