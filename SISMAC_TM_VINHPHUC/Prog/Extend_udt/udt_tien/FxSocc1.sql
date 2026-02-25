IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxSocc1' AND type = 'P')
 DROP PROCEDURE [FxSocc1]

GO



CREATE PROCEDURE [dbo].[FxSocc1]
	@Nam udt_nam,
	@Ky INT,
	@Ngay_giam_ts udt_ngay_ct = null,
	@Ma_bpcc udt_para_ma_dm,
	@Advance NVARCHAR(4000) = '',
	@group int = 1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Nam, @Ky)
set @Ngay_ct2 = @Ngay_ct1

	
	SELECT IDENTITY(INT, 1,1) id,
		CAST(NULL AS int) AS stt, 
		(select udt_para_ma_dm from udt) AS so_ct, 
		(select udt_ngay_ct from udt) AS ngay_ct, 
		ma_cc_me, ten_cc, ten_cc2, 
		(select udt_para_ma_dm from udt) AS ma_cc, 
		nuoc_sx, ngay_mua, so_hieu_cc, 
		(select udt_tien from udt) as nguyen_gia, 
		so_ky_kh, 
		(select udt_ten_dien_giai from udt) as ly_do_giam, 
		(select udt_ma_tg_ts_cc from udt) as ma_giam_cc, 
		(select udt_ten_dien_giai from udt) as ten_giam,		
		(select udt_ten_dien_giai from udt) as ten_giam2,		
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
		nh_cc,
		ma_dvcs,
		ma_bpcc,
		tk_cc,
		tk_kh,
		tk_cp,
		nh_cc1,
		nh_cc2,
		nh_cc3,
		loai_cc
	INTO #FxSocc1
	FROM Dmcc
	WHERE 1 = 0
	
	SELECT 1 AS A INTO #Ts_Bp WHERE 1 = 0
	EXEC [GetDsccofBp] @Nam, @Ky, @Ma_bpcc, '#Ts_Bp'
	SELECT ROW_NUMBER() OVER(PARTITION BY ma_cc ORDER BY ngay_kh DESC) rn,*
		INTO #Cc_Bp1
	FROM #Ts_Bp
	
	DELETE #Cc_Bp1 WHERE rn > 1
	
	DECLARE @Cmd NVARCHAR(4000), @Para NVARCHAR(4000)
	SET @Para = N'@Ngay_gts SmallDateTime, @Ngay2 SmallDateTime'
	
	SET @Cmd = 'INSERT INTO #FxSocc1(stt, nh_cc,so_ct, ngay_ct, ' + CHAR(13) + 
			'nguyen_gia, muc_kh, gt_da_kh, dvt, so_luong, tien, sl_giam, tien_giam, ghi_chu, ' + CHAR(13) + 
			'ma_cc_me, ten_cc, ten_cc2, ma_cc, nuoc_sx, ngay_mua, so_hieu_cc, ' + CHAR(13) +
			'so_ky_kh, ly_do_giam, ma_giam_cc,' + CHAR(13) +
			'tl_kh,' + CHAR(13) +
			'so_ct_giam, ' + CHAR(13) +
			'ngay_giam, ma_dvcs,
			ma_bpcc,
			tk_cc,
			tk_kh,
			tk_cp,
			nh_cc1,
			nh_cc2,
			nh_cc3,
			loai_cc) ' + CHAR(13) +
		'SELECT '''', d.nh_cc,b.so_ct, b.ngay_ct,' + CHAR(13) +
			'b.nguyen_gia, b.gt_kh_ky, b.gt_da_kh, d.dvt, b.sl_cc, 0, 1, 0, d.ghi_chu,' + CHAR(13) +
			'd.ma_cc_me, d.ten_cc, d.ten_cc2, rtrim(b.ma_cc), d.nuoc_sx, d.ngay_mua, d.so_hieu_cc, ' + CHAR(13) +
			'd.so_ky_kh, b.ly_do_giam, b.ma_giam_cc,' + CHAR(13) +
			'0,' + CHAR(13) +
			'rtrim(b.so_ct_giam) as so_ct_giam, ' + CHAR(13) +
			'CASE WHEN (CASE WHEN b.ngay_giam IS NOT NULL THEN b.ngay_giam ELSE b.ngay_hong END) <= @Ngay2 THEN (CASE WHEN b.ngay_giam IS NOT NULL THEN b.ngay_giam ELSE b.ngay_hong END) ELSE (select udt_ngay_ct from udt) END as ngay_giam, d.ma_dvcs,
			' + 'c.ma_bpcc,d.tk_cc,d.tk_kh,c.tk_cp,d.nh_cc1,d.nh_cc2,d.nh_cc3,d.loai_cc ' + CHAR(13) +
			'FROM Dmcc d INNER JOIN ctdmcc b ON d.ma_cc_me = b.ma_cc_me' + CHAR(13) +
			' INNER JOIN #Cc_Bp1 c ON b.ma_cc = c.ma_cc' + CHAR(13) +
			'WHERE d.ngay_mua <= @Ngay2' + CHAR(13) +
				' AND (dbo.[IsDateNull](b.ngay_giam) = 1 OR dbo.[IsDateNull](@Ngay_gts) = 1 OR b.ngay_giam > @Ngay_gts)
					AND (dbo.[IsDateNull](b.ngay_hong) = 1 OR dbo.[IsDateNull](@Ngay_gts) = 1 OR b.ngay_hong > @Ngay_gts)'
	
	SET @Advance = REPLACE(@Advance, 'ma_cc_me', 'd.ma_cc_me')
	SET @Advance = REPLACE(@Advance, 'loai_cc', 'd.loai_cc')
	SET @Advance = REPLACE(@Advance, 'nh_cc', 'd.nh_cc')
	SET @Advance = REPLACE(@Advance, 'tk_cp', 'd.tk_cp')
	SET @Advance = REPLACE(@Advance, 'tk_cc', 'd.tk_cc')
	IF @Advance != '' AND @Advance != '1=0'
		SET @Cmd = @Cmd + ' AND ' + @Advance
			
	print @Cmd
	EXECUTE sp_executeSql @Cmd, @Para, @Ngay_gts = @Ngay_giam_ts, @Ngay2 = @Ngay_ct2


	UPDATE #FxSocc1 SET so_ct_giam = '', ly_do_giam = '', sl_giam = 0 WHERE ngay_giam IS NULL
	--VANNT:Làm theo FF không sửa cho ts
	UPDATE #FxSocc1
	SET tl_kh = CASE WHEN so_ky_kh = 0 THEN 000.00 ELSE round((1/so_ky_kh)*100, 2) END

	UPDATE #FxSocc1
	SET tien = nguyen_gia
	--EXEC dbo.FaSots1;2 @Ngay_ct2 --Tinh nguyen gia
	
	EXEC dbo.[FxSocc1];3 @Nam, @Ky --Tinh gia tri da khau hao

	EXEC dbo.[FxSocc1];4 --Bo sung thong tin

	EXEC dbo.[FxSocc1];5 --Tinh stt

	--Output
	Update #FxSocc1 Set so_ky_kh = 0 Where so_ky_kh is null
	Update #FxSocc1 Set tl_kh = 0 Where tl_kh is null
	Update #FxSocc1 Set muc_kh = 0 Where muc_kh is null
	Update #FxSocc1 Set gt_da_kh = 0 Where gt_da_kh is null
	Update #FxSocc1 Set so_ct = LTRIM(RTRIM(so_ct))
	
	if @group = 1
		SELECT 'output', * FROM #FxSocc1 ORDER BY loai_cc, ngay_mua, ma_cc_me, ngay_ct, so_ct,ma_cc
	ELSE
		SELECT ROW_NUMBER() OVER(ORDER BY ma_cc_me) stt, ma_cc_me, MAX(ten_cc) as ten_cc, MAX(ten_cc2) as ten_cc2,
			MAX(dvt) as dvt, SUM(so_luong) as so_luong, SUM(nguyen_gia) as nguyen_gia,
			SUM(tien) as tien, SUM(sl_giam) as sl_giam, SUM(tien_giam) as tien_giam,
			MAX(ghi_chu) as ghi_chu
		FROM #FxSocc1
		GROUP BY ma_cc_me
		ORDER BY ma_cc_me
	--SELECT @Ngay_ct1 ngay_ct1, @Ngay_ct2 ngay_ct2, @Ma_bpts Ma_bpts
	--SELECT '#Ts_Bp', * FROM #Ts_Bp
END


GO



CREATE PROCEDURE [dbo].[FxSocc1];3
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
	SELECT c.ma_cc, SUM(isnull(c.Gt_kh_ky,0)) as gt_da_kh
	INTO #Tmp
	FROM ctkhcc c
	WHERE c.nam * 12 + c.ky <= @Nam * 12 + @Ky
	GROUP BY c.ma_cc
	

	UPDATE #FxSocc1 SET gt_da_kh = isnull(b.gt_da_kh,0) + isnull(a.gt_da_kh,0)
	FROM #FxSocc1 a JOIN #Tmp b ON a.ma_cc = b.ma_cc
	WHERE a.ngay_giam IS NOT NULL
	
END

GO



CREATE PROCEDURE [dbo].[FxSocc1];4
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	;WITH CTE0
	AS
	(
		SELECT ma_cc, 
			SUM(nguyen_gia) as tien_giam
		FROM #FxSocc1
		GROUP BY ma_cc
	)
	UPDATE #FxSocc1 SET	tien_giam = c.tien_giam,
		ten_giam = d.ten_tg_ts,
		ten_giam2 = d.ten_tg_ts2
	FROM #FxSocc1 t JOIN CTE0 c ON t.ma_cc = c.ma_cc
		JOIN dmtgts d ON t.ma_giam_cc = d.ma_tg_ts
	WHERE ngay_giam IS NOT NULL
	
END

--Tinh stt

GO



CREATE PROCEDURE [dbo].[FxSocc1];5
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	;WITH CTE0
	AS
	(
		SELECT ROW_NUMBER() OVER(ORDER BY loai_cc, ngay_mua, ma_cc_me, ngay_ct, so_ct,ma_cc) stt, id
		FROM #FxSocc1
	)
	UPDATE #FxSocc1 SET stt = STR(c.stt, 5)
	FROM #FxSocc1 t JOIN CTE0 c ON t.id = c.id
	
END
