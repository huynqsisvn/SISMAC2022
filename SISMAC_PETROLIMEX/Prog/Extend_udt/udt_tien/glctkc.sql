IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'glctkc' AND type = 'P')
 DROP PROCEDURE [glctkc]

GO
CREATE PROCEDURE [dbo].[glctkc]
@Type AS VARCHAR(8),
@Year AS udt_nam,
@Period1 AS INT,
@Period2 AS INT,
@NumList VARCHAR(MAX),
@Ma_qs nvarchar(16),
@Ma_dvcs udt_para_ma_dm = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
--SET NOCOUNT ON
BEGIN
	SELECT items as stt_kc INTO #List FROM dbo.Split(@NumList, ',')
	
	--Cap nhat ma_dvcs
	UPDATE a SET ma_dvcs = @Ma_dvcs
		FROM dmkc a JOIN dbo.Split(@NumList, ',') b ON a.stt_kc = b.items
		WHERE nam = @Year
	--170814110133 Cập nhật mã QS
		UPDATE a SET ma_qs = @Ma_qs
		FROM dmkc a JOIN dbo.Split(@NumList, ',') b ON a.stt_kc = b.items
		WHERE nam = @Year
--Tao bang tam luu cac but toan
SELECT ROW_NUMBER() OVER(ORDER BY a.stt) AS No, a.*
INTO #DmkcTmp
FROM dmkc a
WHERE nam = @Year AND EXISTS(SELECT 1 FROM #List b WHERE a.stt_kc = b.stt_kc)

--Tao cau sql dong lay but toan ket chuyen
DECLARE @Cmd NVARCHAR(4000)

--SELECT '#DmkcTmp', * FROM #DmkcTmp
--Kiem tra loai xu ly
IF @Type = 'New'
BEGIN
	--Xoa cac but toan da duoc tao truoc do
	EXEC dbo.Glctkc;3 @Year, @Period1, @Period2
	--Tao moi but toan
	EXEC dbo.Glctkc;2 @Year, @Period1, @Period2, @Ma_dvcs
END
ELSE
IF @Type = 'DEL' 
	--Xoa cac but toan
	EXEC dbo.Glctkc;3 @Year, @Period1, @Period2
ELSE 
IF @Type = 'PRINT'
	--Lay but toan can in
	EXEC dbo.Glctkc;4 @Year, @Period1, @Period2
ELSE 
	--Kiem tra but toan
	EXEC dbo.Glctkc;30 @Year, @Period1, @Period2, @Ma_dvcs
END
 




GO






CREATE PROCEDURE [dbo].[glctkc];2 
@Year AS udt_nam,
@Period1 AS INT,
@Period2 AS INT,
@Ma_dvcs udt_para_ma_dm = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Xoa but toan da duoc phan bo truoc do
	EXEC dbo.Glctkc;3 @Year, @Period1, @Period2
	
	--Khoi tao bien luu ngay hien tai
	DECLARE @Ngay_ct1 AS udt_ngay_ct,@Ngay_ct2 AS udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year, @Period1)
	SET @Ngay_ct2 = DATEADD(DAY, -1, DATEADD(MONTH, @Period2 - @Period1 + 1, @Ngay_ct1))
	
	--Tao bang tam luu danh sach tai khoan
	SELECT tk, loai_tk
		INTO #DsTkKc
		FROM dmtk
		WHERE 1 = 0
		
	--Ket chuyen
	EXEC dbo.Glctkc;12 

	--Luu but toan
	EXEC dbo.Glctkc;20 @Year, @Period1, @Period2, @Ngay_ct2
END

------------------------------
--Store procedure xoa cac but toan da duoc tao truoc do




GO






CREATE PROCEDURE [dbo].[glctkc];3 
@Year AS udt_nam,
@Period1 AS INT,
@Period2 AS INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Tao bang tam luu but toan
SELECT CAST(0 AS NUMERIC(5)) AS stt, stt_rec01 stt_rec, ma_dvcs
INTO #Tmp
FROM dmkc
WHERE 1=0
--Khoi tao bien
DECLARE @Period INT, @cmd NVARCHAR(400)
SET @Period = @Period1
--Liet ke stt_rec
WHILE @Period <= @Period2
BEGIN
SET @cmd = N'INSERT INTO #Tmp(stt_rec, ma_dvcs) ' +
N' SELECT stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ', ma_dvcs' + 
N' FROM #DmkcTmp WHERE nam = ' + LTRIM(STR(@Year)) +
' AND RTRIM(stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ') != '''''
EXEC sp_ExecuteSql @cmd
SET @Period = @Period + 1
END
	--Xoa but toan
	DELETE c FROM ct00 c JOIN #Tmp t ON c.stt_rec = t.stt_rec AND (t.ma_dvcs = '' OR c.ma_dvcs = t.ma_dvcs)
		WHERE c.ma_ct = 'PK3'
END




GO





--Store procedure liet ke du lieu cac but toan can in
CREATE PROCEDURE [dbo].[glctkc];4
@Year AS udt_nam,
@Period1 AS INT,
@Period2 AS INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Tao bang tam luu stt_rec
SELECT CAST(0 AS INT) AS stt, 
		CAST(0 AS INT) AS nam, 
		CAST(0 AS INT) AS ky, 
		stt_rec01 stt_rec, ma_dvcs
INTO #Tmp
FROM dmkc
WHERE 1=0
--Khoi tao bien
DECLARE @Period INT, @cmd NVARCHAR(400)
SET @Period = @Period1
--Liet ke stt_rec trong ky
WHILE @Period <= @Period2
BEGIN
SET @cmd = N'INSERT INTO #Tmp(stt, nam, ky, stt_rec, ma_dvcs) ' +
N' SELECT stt, @Nam, @Ky, stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ', ma_dvcs' +
N' FROM #DmkcTmp WHERE nam = ' + LTRIM(STR(@Year)) +
' AND RTRIM(stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ') != ''''' +
' AND stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ' IS NOT NULL'
--Thuc hien lay stt_rec
EXEC sp_ExecuteSql @cmd, N'@Nam INT, @Ky INT', @Nam = @Year, @Ky = @Period
--Tang ky len 1
SET @Period = @Period + 1
END
--Lay so lieu da ket chuyen
SELECT IDENTITY(int, 1,1) new_id, id, ROW_NUMBER() OVER(ORDER BY t.nam, t.ky, t.stt, ngay_ct, so_ct, nh_dk, nh_dkc, c.stt_rec, CASE WHEN ABS(ps_no) > 0 THEN 0 ELSE 1 END) as stt,
	t.nam, t.ky, c.stt_rec, stt_rec0, nh_dk, nh_dkc, ngay_ct, so_ct, tk, tk_du, dien_giai,
	ps_no, ps_co, ps_no_nt, ps_co_nt,
	ma_vv, ma_bpht, ma_td, ma_td2, ma_td3, ma_px,
	CASE WHEN ABS(ps_no) > 0 THEN 0 ELSE 1 END fsort
INTO #ResultTemp
FROM ct00 c JOIN #Tmp t ON c.stt_rec = t.stt_rec AND (t.ma_dvcs = '' OR c.ma_dvcs = t.ma_dvcs)
ORDER BY t.nam, t.ky, t.stt, ngay_ct, so_ct, nh_dk, nh_dkc, c.stt_rec, fsort



	--;WITH CTE
	--AS
	--(
	--	Select DISTINCT nam, ky, ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec
	--	From  #ResultTemp 
	--)
	--Select ROW_NUMBER() OVER(ORDER BY nam, ky, ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec) as stt, nam, ky, ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec
	--INTO #NoTmp
	--From  CTE
	
	--;WITH CTE
	--AS
	--(
	--	Select ROW_NUMBER() OVER(PARTITION BY nam, ky,  ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec ORDER BY nam, ky,  ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec, CASE WHEN ABS(ps_no) > 0 THEN 0 ELSE 1 END) as stt1, *
	--	From  #ResultTemp 
	--)
	--UPDATE a SET stt = CASE WHEN a.stt1 = 1 THEN b.stt ELSE NULL END
	--	FROM CTE a JOIN #NoTmp b ON a.stt_rec = b.stt_rec
	--			AND a.nam = b.nam AND a.ky = b.ky 
	--			AND a.ngay_ct = b.ngay_ct AND a.so_ct = b.so_ct
	--			AND a.nh_dk = b.nh_dk
			
	SELECT * FROM #ResultTemp ORDER BY new_id
END





GO





CREATE PROCEDURE [dbo].[glctkc];11 
@Year AS udt_nam,
@Period AS INT,
@Stt_rec AS udt_stt_rec OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Lay Ws_d
DECLARE @Ws_id CHAR(1)
SELECT @Ws_id = SUBSTRING(value, 1, 1)
FROM Options
WHERE RTRIM(name) = 'M_WS_ID'
IF @Ws_id IS NULL
SET @Ws_id = 'A'
--Khoi tao bien
DECLARE @Max INT, @Cmd NVARCHAR(4000)
--Tao cau sql dong lay gia tri lon nhat cua stt_rec
SET @Cmd =N'SELECT @MaxOut = MAX(CAST(SUBSTRING(stt_rec' + REPLACE(STR(@Period, 2), ' ', '0') + ', 6, 3) AS INT))' +
' FROM dmkc' +
' WHERE ' + REPLACE(STR(@Period, 2), ' ', '0') + ' IS NOT NULL AND nam = ' + LTRIM(STR(@Year))
PRINT @Cmd
--Thuc thi lenh sql dong
EXEC sp_ExecuteSql @Cmd, N'@MaxOut INT OUTPUT', @MaxOut = @Max OUTPUT
SET @Max = ISNULL(@Max, 0) + 1
--Gan stt_rec
SET @Stt_rec = @Ws_id + RIGHT(STR(@Year,4), 2) +
REPLACE(STR(@Period, 2), ' ', '0') +
REPLACE(STR(@Max, 3), ' ', '0') +
'PK3'
END

--Store procedure liet ke danh dach ket chuyen





GO





CREATE PROCEDURE [dbo].[glctkc];12 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Tao danh sach tai khoan ket chuyen
WITH dsTk
AS
(
SELECT tk_no AS tk FROM #DmkcTmp
UNION
SELECT tk_co FROM #DmkcTmp
)
SELECT DISTINCT CAST(0 AS INT) AS stt, tk
INTO #DsTkTmp
FROM DsTk
--Khoi tao bien
DECLARE @Stt INT,@Count INT,@Tk udt_para_ma_dm
SET @Stt = 0
UPDATE #DsTkTmp SET @Stt = @Stt + 1, stt = @Stt
--Khoi tao gia tri
SET @Count = @Stt
SET @Stt = 1
--Quet tung but toan
WHILE @Stt <= @Count
BEGIN
SELECT @Tk = RTRIM(tk) + '%' FROM #DsTkTmp WHERE stt = @Stt
--Them tai khoan
INSERT INTO #DsTkKc (tk, loai_tk)
SELECT tk, loai_tk FROM dmtk d
WHERE tk LIKE @Tk
--Tang stt len 1
SET @Stt = @Stt + 1
END
END





GO






CREATE PROCEDURE [dbo].[glctkc];20
@Year udt_nam,
@Period1 AS INT,
@Period2 INT,
@Ngay_ct2 udt_ngay_ct
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	--Khoi tao bien
	DECLARE @CmdPs NVARCHAR(4000), @CmdBt NVARCHAR(4000)
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec, @Stt_kc udt_stt_rec, @Ten_bt AS udt_ten_dien_giai, @So_ct udt_para_ma_dm, @Ma_qs udt_para_ma_dm
	DECLARE @Nh_dk udt_nh_dk
	DECLARE @Field_Stt_rec VARCHAR(50), @Field_So_ct VARCHAR(50)
	DECLARE @Tk_loc udt_para_ma_dm,@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm
	DECLARE @Stt INT, @Loai_kc INT, @Th_kc INT, @Kc_vv INT, @Kc_bpht INT, @Kc_hd INT, @SttDk INT
	DECLARE @Kc_phi INT, @Kc_hdm INT, @Kc_sp INT, @Kc_lsx INT
	DECLARE @Kc_td INT, @Kc_td2 INT, @Kc_td3 INT, @Kc_px INT
	DECLARE @NoBt INT, @CountBt INT, @NoTk INT, @CountTk INT
		
	--Khoi tao bien
	DECLARE @Stt_rec0 udt_stt_rec0
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm,@TkLeaf VARCHAR(50)
	DECLARE @Ma_nt udt_para_ma_dm,@Dien_giai udt_ten_dien_giai,@Dien_giai0 udt_ten_dien_giai
	DECLARE @Ma_dvcs udt_para_ma_dm, @Ma_vv udt_para_ma_dm, @Ma_bpht udt_para_ma_dm, @Ma_hd udt_para_ma_dm
	DECLARE @Ma_phi udt_para_ma_dm, @Ma_hdm udt_para_ma_dm, @Ma_sp udt_para_ma_dm, @So_lsx udt_para_ma_dm
	DECLARE @Ma_td udt_para_ma_dm, @Ma_td2 udt_para_ma_dm, @Ma_td3 udt_para_ma_dm, @Ma_px udt_para_ma_dm

	DECLARE @TkLen INT
	DECLARE @Ps_no udt_tien,@Ps_no_nt udt_tien_nt
	DECLARE @Ps_co udt_tien,@Ps_co_nt udt_tien_nt
		
	--Khoi tao bien
	DECLARE @Loai_tk INT
	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id INT
		
	--Gan ngay, gio hien tai
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	SET @SttDk = 0
		
	--Lay ngay bat dau nam tai chinh
	DECLARE @Ngay_ct1 AS udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year, @Period1)
	
	--Lay do rong truong so_ct
	DECLARE @size INT
	SET @size = dbo.FSize('ct00', 'so_ct')
	
	--#BRW#
	--SELECT @Date, @Time, @User_id
	--Tao bang tam luu stt_rec
	SELECT *, stt_rec01 AS stt_rec, so_ct01 AS so_ct
	INTO #DmkcTmp1
	FROM #DmkcTmp
	WHERE 1 = 0
		
	--Tao bang tam luu phat sinh
	SELECT CAST(0 AS INT) AS stt,
		tk, ma_dvcs, ma_vv, ma_bpht, ma_hd,
		ma_phi, ma_hdm, ma_sp, so_lsx, ma_td, ma_td2, ma_td3, ma_px,
		ps_no, ps_co,
		ps_no_nt, ps_co_nt
	INTO #PsTmp1
	FROM ct00
	WHERE 1 = 0
		
	--Tao bang tam ct00
	SELECT *
	INTO #Ct00Tmp
	FROM ct00
	WHERE 1= 0
		
	--Gan bien
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period2, 2), ' ', '0')
	SET @Field_So_ct = 'so_ct' +  REPLACE(STR(@Period2, 2), ' ', '0')

	--Khoi tao bien
	SELECT @CountBt = MAX(No) FROM #DmkcTmp
	SET @NoBt = 1

	--Quet tung but toan
	WHILE @NoBt <= @CountBt
	BEGIN
		--Tao sql dong
		SET @CmdBt = N'INSERT INTO #DmkcTmp1 SELECT *' +
			', ' + @Field_Stt_rec + ' AS stt_rec' +
			', ' + @Field_So_ct + ' AS so_ct' +
			' FROM #DmkcTmp' +
			' WHERE No = ' + LTRIM(STR(@NoBt))

		PRINT @CmdBt
		--Thuc hien sql dong lay stt_rec
		EXEC sp_ExecuteSql @CmdBt

		--Gan bien
		SELECT @Stt_kc = stt_kc, @Stt_rec = stt_rec,
			@Stt = stt, @So_ct = so_ct, @Ten_bt = ten_bt,
			@Ma_qs = ma_qs,
			@Tk_no = tk_no, @Tk_co = tk_co,
			@Loai_kc = loai_kc, @Th_kc = th_kc,
			@Kc_vv = ISNULL(kc_ma_vv, 0),
			@Kc_bpht = ISNULL(kc_ma_bpht,0), @Kc_hd = isnull(kc_ma_hd,0), @Ma_dvcs = isnull(ma_dvcs,0),
			@Kc_phi = isnull(kc_ma_phi,0), @Kc_hdm = isnull(kc_ma_hdm,0), 
			@Kc_sp = isnull(kc_ma_sp,0), @Kc_lsx = isnull(kc_so_lsx,0), 
			@Kc_td = isnull(kc_ma_td,0), @Kc_td2 = isnull(kc_ma_td2,0), @Kc_td3 = isnull(kc_ma_td3,0),
			@Kc_px = isnull(kc_ma_px,0)
		FROM #DmkcTmp1

		--Kiem tra stt_rec va rong
		IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
		BEGIN
			--Tao stt_rec moi
			EXEC [dbo].[glctkc];11 @Year, @Period2, @Stt_rec OUT
			SET @CmdUpdate = N'UPDATE dmkc SET ' +
				@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
				' WHERE stt = ' + LTRIM(STR(@Stt)) +
				' AND nam = ' + LTRIM(STR(@Year))
				
			BEGIN TRANSACTION
			--SELECT @Stt_rec Stt_rec, @CmdUpdate Cmd
			--PRINT @CmdUpdate
			EXEC sp_ExecuteSql @CmdUpdate
			COMMIT
			
			----#MSG#
			--PRINT 'CmdUpdate'
			--PRINT @CmdUpdate
		END
		
		--Xet loai ket chuyen la 1
		SET @Tk_loc = RTRIM(@Tk_no) + '%';
		
		--Start THAILH 1. thêm dữ liệu số dư cuối kỳ
		--Lay số dư thoa dieu kien
		SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #dktk
		FROM cdtk 
		WHERE 1 = 0
		Declare @ConditionSd as varchar(200)
		SET @ConditionSd = '1=1 and tk LIKE ' + '''' + @Tk_loc + ''' AND tk IN (SELECT tk FROM #DsTkKc)'
		SET @ConditionSd += ' AND (' + '''' + RTRIM(@Ma_dvcs)  + '''= '''' OR ma_dvcs = '+  + '''' + RTRIM(@Ma_dvcs) + '''' + ')'
		IF @Th_kc = '3'
		BEGIN
			EXEC dbo.GetSDTK_dvcs 1, @Ngay_ct2, @ConditionSd, 'INSERT INTO #dktk(ma_dvcs,tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
		END;
		--End THAILH 1. thêm dữ liệu số dư cuối kỳ
			
		--Lay phat sinh thoa dieu kien
		WITH Ps_Kc
		AS
		(
			SELECT tk, tk_du, ma_dvcs, ma_vv, ma_bpht, ma_hd, 
							ma_phi, ma_hdm, ma_sp, so_lsx, ma_td, ma_td2, ma_td3, ma_px,
							ps_no, ps_co, ps_no_nt, ps_co_nt
			FROM ct00
			WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND (RTRIM(@Ma_dvcs) = '' OR ma_dvcs = @Ma_dvcs)
				AND tk LIKE @Tk_loc AND tk IN (SELECT tk FROM #DsTkKc)
				--Them ket chuyen so du
				AND 1 = CASE @Th_kc WHEN '3' THEN 0 ELSE 1 END 
		)
		
		SELECT *
			INTO #Pstk_kc
			FROM Ps_Kc
		
		--Start THAILH 2. thêm dữ liệu số dư cuối kỳ
		IF @Th_kc = '3'
		BEGIN
			INSERT INTO #Pstk_kc(tk, tk_du, ma_dvcs, ma_vv, ma_bpht, ma_hd, 
							ma_phi, ma_hdm, ma_sp, so_lsx, ma_td, ma_td2, ma_td3, ma_px,
							ps_no, ps_co, ps_no_nt, ps_co_nt)
				SELECT tk, '' as tk_du, ma_dvcs, '' as ma_vv, '' as ma_bpht, '' as ma_hd, 
							'' as ma_phi, '' as ma_hdm, '' as ma_sp, '' as so_lsx, 
							'' as ma_td, '' as ma_td2, '' as ma_td3, '' as ma_px,
							du_no00 as ps_no, du_co00 as ps_co, du_no_nt00 as ps_no_nt, du_co_nt00 as ps_co_nt
				FROM #dktk
		END
		DROP TABLE #dktk;
		--End THAILH 2. thêm dữ liệu số dư cuối kỳ
		
		----#BRW#
		--SELECT * FROM #Pstk_kc
		--SELECT tk, ma_dvcs, '',ma_bpht,'','','','','','','','', 
		--	SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt) 
		--FROM #Pstk_kc 
		--WHERE 1=1 AND RTRIM(ISNULL(ma_bpht, '')) != '' 
		--GROUP BY tk, ma_dvcs, ma_bpht
		
		--Lay phat sinh theo tuy chon ket chuyen
		--select ma_vv, * from #Pstk_kc
		SET @CmdPs = N'INSERT INTO #PsTmp1(tk, ma_dvcs, ma_vv, ma_bpht, ma_hd, 
							ma_phi, ma_hdm, ma_sp, so_lsx, ma_td, ma_td2, ma_td3, ma_px,
							ps_no, ps_co, ps_no_nt, ps_co_nt)' +
			N' SELECT tk, ma_dvcs, ' +
			CASE WHEN @Kc_vv = '0' THEN ''''',' ELSE 'ma_vv,' END +
			CASE WHEN @Kc_bpht = '0' THEN ''''',' ELSE 'ma_bpht,' END +
			CASE WHEN @Kc_hd = '0' THEN ''''',' ELSE 'ma_hd,' END +
			CASE WHEN @Kc_phi = '0' THEN ''''',' ELSE 'ma_phi,' END +
			CASE WHEN @Kc_hdm = '0' THEN ''''',' ELSE 'ma_hdm,' END +
			CASE WHEN @Kc_sp = '0' THEN ''''',' ELSE 'ma_sp,' END +
			CASE WHEN @Kc_lsx = '0' THEN ''''',' ELSE 'so_lsx,' END +
			CASE WHEN @Kc_td = '0' THEN ''''',' ELSE 'ma_td,' END +
			CASE WHEN @Kc_td2 = '0' THEN ''''',' ELSE 'ma_td2,' END +
			CASE WHEN @Kc_td3 = '0' THEN ''''',' ELSE 'ma_td3,' END +
			CASE WHEN @Kc_px = '0' THEN ''''',' ELSE 'ma_px,' END +
			N' SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt)' +
			N' FROM #Pstk_kc' +
			N' WHERE 1=1'
			
		print @CmdPs	
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_vv != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_vv, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_bpht != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_bpht, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_hd != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_hd, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_phi != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_phi, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_hdm != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_hdm, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_sp != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_sp, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_lsx != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(so_lsx, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_td != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_td, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_td2 != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_td2, '''')) != '''''
			
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_td3 != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_td3, '''')) != '''''
		
		--Xet truong hop chi thuc hien kc co ps
		IF @Th_kc = '1' AND @Kc_px != '0'
			SET @CmdPs = @CmdPs + ' AND RTRIM(ISNULL(ma_px, '''')) != '''''
			
		--Them group by
		SET @CmdPs = @CmdPs + ' GROUP BY tk, ma_dvcs'
		IF @Kc_vv != '0'
			SET @CmdPs = @CmdPs + ', ma_vv'
		IF @Kc_bpht != '0'
			SET @CmdPs = @CmdPs + ', ma_bpht'
		IF @Kc_hd != '0'
			SET @CmdPs = @CmdPs + ', ma_hd'
		IF @Kc_phi != '0'
			SET @CmdPs = @CmdPs + ', ma_phi'
		IF @Kc_hdm != '0'
			SET @CmdPs = @CmdPs + ', ma_hdm'
		IF @Kc_sp != '0'
			SET @CmdPs = @CmdPs + ', ma_sp'
		IF @Kc_lsx != '0'
			SET @CmdPs = @CmdPs + ', so_lsx'
		IF @Kc_td != '0'
			SET @CmdPs = @CmdPs + ', ma_td'
		IF @Kc_td2 != '0'
			SET @CmdPs = @CmdPs + ', ma_td2'
		IF @Kc_td3 != '0'
			SET @CmdPs = @CmdPs + ', ma_td3'
		IF @Kc_px != '0'
			SET @CmdPs = @CmdPs + ', ma_px'
			
		PRINT '-------------------- Sum ps -------------------------'
		PRINT @CmdPs
		EXEC sp_ExecuteSql @CmdPs
		
		--Xoa bang phat sinh trong ky khong con dung toi
		DROP TABLE #Pstk_kc
		SET @Stt = 0
		UPDATE #PsTmp1 SET @Stt = @Stt + 1, stt = @Stt
		
		SET @Tk_loc = RTRIM(@Tk_co)

		--Lay lai tai khoan
		SELECT @Loai_tk = Loai_tk
			FROM dmtk
			WHERE tk = @Tk_loc

		SELECT TOP 1 @Loai_tk = (@Loai_tk + 1) + ((Loai_tk + 1) * 4)
			FROM dmtk
			WHERE tk = CASE WHEN @Loai_kc = 1 THEN RTRIM(@Tk_co) ELSE RTRIM(@Tk_no) END

		SET @SttDk = 0 
		--Lay so luong tai khoan phat sinh
		SELECT @CountTk = MAX(stt) FROM #PsTmp1
		SET @NoTk = 1
				
		WHILE @NoTk <= @CountTk 
		BEGIN
			--Lay thong tin ket chuyen
			SELECT @Tk = tk, @Ma_dvcs = ma_dvcs, 
				@Ma_vv = ma_vv, @Ma_bpht = ma_bpht, @Ma_hd = ma_hd,
				@Ma_phi = ma_phi, @Ma_hdm = ma_hdm, @Ma_sp = ma_sp, @So_lsx = so_lsx,
				@Ma_td = ma_td, @Ma_td2= ma_td2, @Ma_td3 = ma_td3, @Ma_px = ma_px,
				@Ps_no = ps_co - ps_no,
				@Ps_no_nt = ps_co_nt - ps_no_nt,
				@Ps_co = ps_no - ps_co,
				@Ps_co_nt = ps_no_nt - ps_co_nt
			FROM #PsTmp1
			WHERE stt = @NoTk
			
			--Tang so len 1
			SET @SttDk = @SttDk + 1
			SET @Nh_dk = replace(STR(@SttDk, 3), ' ', '0')
			SET @Stt_rec0 = @Nh_dk
			
			--Tao tai doi ung dung cho loc
			SET @Tk_du = RTRIM(@Tk_loc)
			SET @TkLen = LEN(CASE WHEN @Loai_kc = 1 THEN RTRIM(@Tk_co) ELSE RTRIM(@Tk_no) END)

			--Gan tai khoan doi ung theo loai tai khoan
			SET @Tk_du = RTRIM(@Tk_du) + CASE WHEN @Loai_tk = 5 OR @Loai_tk = 9 THEN RIGHT(RTRIM(@Tk), LEN(RTRIM(@Tk)) - @TkLen) ELSE '' END
			--Gan dien giai
			SET @Dien_giai0 = RTRIM(@Ten_bt)
			SET @Dien_giai = RTRIM(@Ten_bt) --+ ' ' + RTRIM(@TK) + '->' + RTRIM(@Tk_du)


			--Xet phat sinh 
			IF (ABS(@Ps_no) + ABS(@Ps_no_nt) + ABS(@Ps_co) + ABS(@Ps_co_nt)) = 0
			OR NOT EXISTS(SELECT tk FROM dmtk WHERE tk = @Tk_du AND loai_tk = 1)
			BEGIN
				--Tang so len 1
				SET @NoTk = @NoTk + 1
				CONTINUE
			END

			SET @Ma_nt = CASE WHEN @Ps_no_nt + @Ps_co_nt = 0 THEN '' ELSE '' END

			--Xet loai ket chuyen
			IF @Loai_kc = 1
			BEGIN
				SELECT @Ps_no = 0, @Ps_no_nt = 0
			END
			ELSE
					--Truong hop loai ket chuyen 2
					IF @Loai_kc = 2 
					BEGIN
						SELECT @Ps_co = 0, @Ps_co_nt = 0
					END
					ELSE
						--Trong truong hop loai ket chuyen loai 3
						IF @Loai_kc = 3 
						BEGIN
							--Xu ly truong hop phat sinh am
							IF @Ps_no < 0
							BEGIN
								--SELECT @Ps_co = ABS(@Ps_no), @Ps_co_nt = ABS(@Ps_no_nt)
								SELECT @Ps_no = 0, @Ps_no_nt = 0
							END
							ELSE
								--Truong hop nguoc lai
								BEGIN
									SELECT @Ps_co = 0, @Ps_co_nt = 0
								END
						END

			SET @Ma_nt = ''
			--Luu vao ct00 tam
			INSERT INTO #Ct00Tmp (stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,ma_qs,
				dien_giai, dien_giai0, nh_dk, nh_dkc,tk, tk_du,
				ma_dvcs, ma_vv, ma_bpht, ma_hd,ma_nt,
				ma_phi, ma_hdm, ma_sp, so_lsx,
				ma_td, ma_td2, ma_td3, ma_px,
				ps_no, ps_co, ps_no_nt, ps_co_nt)
			VALUES(@Stt_rec, @Stt_rec0, @Ngay_ct2, @Ngay_ct2, @So_ct, @Ma_qs,
				@Dien_giai, @Dien_giai0, @Nh_dk, @Nh_dk,@Tk, @Tk_du,
				@ma_dvcs, @Ma_vv, @Ma_bpht, @Ma_hd,@Ma_nt,
				@Ma_phi, @ma_hdm, @Ma_sp, @So_lsx, 
				@ma_td, @Ma_td2, @Ma_td3, @Ma_px,
				@Ps_no, @Ps_co, @Ps_no_nt, @Ps_co_nt)

			--Luu vao ct00 tam
			INSERT INTO #Ct00Tmp (stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,ma_qs,
				dien_giai, dien_giai0, nh_dk, nh_dkc,tk, tk_du,
				ma_dvcs, ma_vv, ma_bpht, ma_hd,ma_nt,
				ma_phi, ma_hdm, ma_sp, so_lsx,
				ma_td, ma_td2, ma_td3, ma_px,
				ps_no, ps_co, ps_no_nt, ps_co_nt)
			VALUES(@Stt_rec, @Stt_rec0, @Ngay_ct2, @Ngay_ct2, @So_ct,@Ma_qs,
				@Dien_giai, @Dien_giai0, @Nh_dk, @Nh_dk,@Tk_du, @Tk,
				@ma_dvcs, @Ma_vv, @Ma_bpht, @Ma_hd,@Ma_nt,
				@Ma_phi, @ma_hdm, @Ma_sp, @So_lsx, 
				@ma_td, @Ma_td2, @Ma_td3, @Ma_px,
				@Ps_co, @Ps_no, @Ps_co_nt, @Ps_no_nt)

			--Cap nhat so_ct
			UPDATE #Ct00Tmp SET so_ct = dbo.PadL(RTRIM(so_ct), @size, ' ')

			--Luu vao ct00
			INSERT INTO ct00 (stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,ma_qs,
				ma_ct, ma_kh,dien_giai, dien_giai0, nh_dk, nh_dkc,
				tk, tk_du,ma_dvcs, ma_vv, ma_bpht, ma_hd,ma_nt,
				ma_phi, ma_hdm, ma_sp, so_lsx,
				ma_td, ma_td2, ma_td3, ma_px,
				ps_no, ps_co, ps_no_nt, ps_co_nt,
				date, time, [user_id], date0, time0, [user_id0])
			SELECT stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,ma_qs,
				'PK3', '',dien_giai, dien_giai0, nh_dk, nh_dkc,
				tk, tk_du,ma_dvcs, ma_vv, ma_bpht, ma_hd,ma_nt,
				ma_phi, ma_hdm, ma_sp, so_lsx,
				ma_td, ma_td2, ma_td3, ma_px,
				ps_no, ps_co, ps_no_nt, ps_co_nt,
				@Date, @Time, @User_id, @Date, @Time, @User_id
			FROM #Ct00Tmp
			WHERE ps_no != 0 OR ps_co != 0
				
			--Xoa bang tam ct00Tmp khong dung toi nua
			DELETE #Ct00Tmp

			--Tang so len 1
			SET @NoTk = @NoTk + 1
		END 
		
	------------------------
	--Tang but toan len 1
	SET @NoBt = @NoBt + 1
	
	--xoa cac bang tam khong can toi
	DELETE FROM #PsTmp1
	DELETE FROM #DmkcTmp1
	END 
	----#BRW#
	--SELECT * FROM #Ct00Tmp
END





GO





CREATE PROCEDURE [dbo].[glctkc];30
@Year AS udt_nam,
@Period1 AS INT,
@Period2 AS INT,
@Ma_dvcs AS udt_para_ma_dm
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
--Tao bang tam luu stt_rec
SELECT CAST(0 AS NUMERIC(5)) AS stt, stt_rec01 stt_rec
INTO #Tmp
FROM dmkc
WHERE 1=0
--Khoi tao bien
DECLARE @Period INT, @cmd NVARCHAR(400)
SET @Period = @Period1
--Xet tung ky ket chuyen
WHILE @Period <= @Period2
BEGIN
SET @cmd = N'INSERT INTO #Tmp(stt_rec) ' +
N' SELECT stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') +
N' FROM #DmkcTmp WHERE nam = ' + LTRIM(STR(@Year)) +
' AND RTRIM(stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ') != '''''
--Thuc hien lenh lay stt_rec
EXEC sp_ExecuteSql @cmd
--Tang ky len 1
SET @Period = @Period + 1
END
--Xet ct00 ton tai stt_rec chi dinh
IF EXISTS(SELECT 1 FROM ct00 WHERE ma_dvcs = @Ma_dvcs AND stt_rec IN (SELECT stt_rec FROM #Tmp))
SELECT 1 EXIST
ELSE
SELECT 0 EXIST
END


--Store procedure ket chuyen






GO





CREATE PROCEDURE [dbo].[glctkc];40
	@Year AS udt_nam,
	@Period INT,
	@Ngay_ct2 udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Lay thong tin ket chuyen
	SELECT stt, stt_rec as stt_pb, (select udt_stt_rec0 from udt) as stt_rec0, ten_bt, tk, tien_nt, tien, ma_dvcs, tien_nt as tonghs, 
	--Gan stt_rec
		CASE WHEN @Period = 1 THEN stt_rec01
			WHEN @Period = 2 THEN stt_rec02
			WHEN @Period = 3 THEN stt_rec03
			WHEN @Period = 4 THEN stt_rec04
			WHEN @Period = 5 THEN stt_rec05
			WHEN @Period = 6 THEN stt_rec06
			WHEN @Period = 7 THEN stt_rec07
			WHEN @Period = 8 THEN stt_rec08
			WHEN @Period = 9 THEN stt_rec09
			WHEN @Period = 10 THEN stt_rec10
			WHEN @Period = 11 THEN stt_rec11
			WHEN @Period = 12 THEN stt_rec12
			ELSE stt_rec01 END as stt_rec,
			--Gan so_ct
		CASE WHEN @Period = 1 THEN so_ct01
			WHEN @Period = 2 THEN so_ct02
			WHEN @Period = 3 THEN so_ct03
			WHEN @Period = 4 THEN so_ct04
			WHEN @Period = 5 THEN so_ct05
			WHEN @Period = 6 THEN so_ct06
			WHEN @Period = 7 THEN so_ct07
			WHEN @Period = 8 THEN so_ct08
			WHEN @Period = 9 THEN so_ct09
			WHEN @Period = 10 THEN so_ct10
			WHEN @Period = 11 THEN so_ct11
			WHEN @Period = 12 THEN so_ct12
			ELSE so_ct01 END as so_ct
	INTO #phTmp1
	FROM #DmpbTmp WHERE tien != 0
	
	--Khong tiep tuc xu ly neu khong co dong nao
	IF @@ROWCOUNT = 0
		RETURN --Khong tiep tuc xu ly nua
	
	--Lay thong tin chi tiet but toan
	SELECT p.stt_rec as stt_pb, p.tien, p.tien_nt,
		tk, ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		CASE WHEN @Period = 1 THEN heso01
			WHEN @Period = 2 THEN heso02
			WHEN @Period = 3 THEN heso03
			WHEN @Period = 4 THEN heso04
			WHEN @Period = 5 THEN heso05
			WHEN @Period = 6 THEN heso06
			WHEN @Period = 7 THEN heso07
			WHEN @Period = 8 THEN heso08
			WHEN @Period = 9 THEN heso09
			WHEN @Period = 10 THEN heso10
			WHEN @Period = 11 THEN heso11
			WHEN @Period = 12 THEN heso12
			ELSE heso01 END as hehs
	INTO #CtTmp1
	FROM #Dmpb1Tmp c JOIN #DmpbTmp p ON c.stt_rec = p.stt_pb
	
	--Khoi tao bien
	DECLARE @Stt INT
	SET @Stt = 0
	
	--Cap nhat stt
	UPDATE #phTmp1 SET @Stt = @Stt + 1, stt = @Stt, stt_rec0 = replace(STR(@Stt + 1, 3), ' ', '0')
--Lay dong tien hach toan
	DECLARE @Ma_nt0 udt_para_ma_dm
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	--Khoi tao bien
	
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec, @Stt_pb udt_stt_rec
	DECLARE @Field_Stt_rec VARCHAR(50)
	DECLARE @Count INT
	DECLARE @Pb_vv_yn CHAR(1)
	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id INT
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	--Gan stt_rec theo ky
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0')
	
	--Quet tung but toan
	SELECT @Count = MAX(stt) FROM #phTmp1
	SET @Stt = 1
	WHILE @Stt <= @Count
	BEGIN
		--Lay stt_rec
		SELECT
			@Stt_pb = stt_rec,
			@Stt_rec = hehs
		FROM #phTmp1
		--Kiem tra stt_rec
		IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
		BEGIN
			--Tao stt_rec moi
			EXEC [dbo].[glctkc];11 @Year, @Period, @Stt_rec OUT
			SET @CmdUpdate = N'UPDATE dmpb SET ' +
				@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
				' WHERE stt_rec = ''' + @Stt_pb + ''''
		END
	END
	
	--Ting tong
	;WITH CTE
	AS
	(
		SELECT stt_pb, 
			SUM(hehs) as tonghs
		FROM #ctTmp1
		GROUP BY so_ct
	)
	UPDATE #phTmp1 SET tonghs = c.tonghs
	FROM #phTmp1 p JOIN CTE c ON p.stt_pb = c.stt_pb
	
	--Tinh tien
	UPDATE #ctTmp1 SET tien = p.tien * (CASE WHEN p.tonghs = 0 THEN 0 ELSE c.hehs END)
	FROM #ctTmp1 c JOIN #phTmp1 p ON c.stt_pb = p.stt_pb
	--Luu vao ct00
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		c.tk, p.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, NULL,
		p.ten_bt, RTRIM(p.ten_bt), -- + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, c.tien, 0, 0,
		c.ma_vv, c.ma_bpht, c.ma_phi, c.ma_sp, c.ma_px, c.ma_td, c.ma_td2, c.ma_td3,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb
--Luu vao ct00
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		p.tk, c.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, NULL,
		p.ten_bt, RTRIM(p.ten_bt), -- + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, 0, 0, c.tien, 
		c.ma_vv, c.ma_bpht, c.ma_phi, c.ma_sp, c.ma_px, c.ma_td2, c.ma_td2, c.ma_td3,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb
		
END





GO





CREATE PROCEDURE [dbo].[glctkc];41
	@Year AS udt_nam,
	@Period INT,
	@Ngay_ct2 udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Tao bang tam luu stt_rec cua cac but toan
	SELECT stt, stt_rec as stt_pb, (select udt_stt_rec0 from udt) as stt_rec0, ten_bt, tk, tien_nt, tien, ma_dvcs, tien_nt as tonghs, 
		CASE WHEN @Period = 1 THEN stt_rec01
			WHEN @Period = 2 THEN stt_rec02
			WHEN @Period = 3 THEN stt_rec03
			WHEN @Period = 4 THEN stt_rec04
			WHEN @Period = 5 THEN stt_rec05
			WHEN @Period = 6 THEN stt_rec06
			WHEN @Period = 7 THEN stt_rec07
			WHEN @Period = 8 THEN stt_rec08
			WHEN @Period = 9 THEN stt_rec09
			WHEN @Period = 10 THEN stt_rec10
			WHEN @Period = 11 THEN stt_rec11
			WHEN @Period = 12 THEN stt_rec12
			ELSE stt_rec01 END as stt_rec,
		CASE WHEN @Period = 1 THEN so_ct01
			WHEN @Period = 2 THEN so_ct02
			WHEN @Period = 3 THEN so_ct03
			WHEN @Period = 4 THEN so_ct04
			WHEN @Period = 5 THEN so_ct05
			WHEN @Period = 6 THEN so_ct06
			WHEN @Period = 7 THEN so_ct07
			WHEN @Period = 8 THEN so_ct08
			WHEN @Period = 9 THEN so_ct09
			WHEN @Period = 10 THEN so_ct10
			WHEN @Period = 11 THEN so_ct11
			WHEN @Period = 12 THEN so_ct12
			ELSE so_ct01 END as so_ct
	INTO #phTmp1
	FROM #DmpbTmp WHERE tien != 0
	
	--Khong xu ly tiep neu khong co dong nao
	IF @@ROWCOUNT = 0
		RETURN -- Khong tiep tuc xu ly nua
		
		--Lay thong tin chi tiet cua tung but toan
	SELECT p.stt_rec as stt_pb, p.tien, p.tien_nt,
		tk, ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		CASE WHEN @Period = 1 THEN heso01
			WHEN @Period = 2 THEN heso02
			WHEN @Period = 3 THEN heso03
			WHEN @Period = 4 THEN heso04
			WHEN @Period = 5 THEN heso05
			WHEN @Period = 6 THEN heso06
			WHEN @Period = 7 THEN heso07
			WHEN @Period = 8 THEN heso08
			WHEN @Period = 9 THEN heso09
			WHEN @Period = 10 THEN heso10
			WHEN @Period = 11 THEN heso11
			WHEN @Period = 12 THEN heso12
			ELSE heso01 END as hehs
	INTO #CtTmp1
	FROM #Dmpb1Tmp c JOIN #DmpbTmp p ON c.stt_rec = p.stt_pb
	
	--Khoi tao bien
	DECLARE @Stt INT
	SET @Stt = 0
	
	--Gan stt
	UPDATE #phTmp1 SET @Stt = @Stt + 1, stt = @Stt, stt_rec0 = replace(STR(@Stt + 1, 3), ' ', '0')
--	Lay dong tien hach toan
	DECLARE @Ma_nt0 udt_para_ma_dm
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
--Khoi tao bien
	
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec,@Stt_pb udt_stt_rec
	DECLARE @Field_Stt_rec VARCHAR(50)
	DECLARE @Count INT
	DECLARE @Pb_vv_yn CHAR(1)
	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id INT
	--Gan ngay hien tai
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0')
--Tao bang tam ct00
	SELECT *
	INTO #Ct00Tmp
	FROM ct00
	WHERE 1= 0
	
	SELECT @Count = MAX(stt) FROM #phTmp1
	SET @Stt = 1
	
	--Duyet tung but toan
	WHILE @Stt <= @Count
	BEGIN
		--Lay stt_rec
		SELECT
			@Stt_pb = stt_rec,
			@Stt_rec = stt_rec
		FROM #phTmp1
		--Kiem tra stt_rec null hay rong
		IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
		BEGIN
			--Tao stt_rec moi
			EXEC [dbo].[glctkc];11 @Year, @Period, @Stt_rec OUT
			SET @CmdUpdate = N'UPDATE dmpb SET ' +
				@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
				' WHERE stt_rec = ''' + @Stt_pb + ''''
		END
	END
	
	--Cap nhat tien
	UPDATE #ctTmp1 SET tien = p.tien * (CASE WHEN p.tonghs = 0 THEN 0 ELSE c.hehs END)
	FROM #ctTmp1 c JOIN #phTmp1 p ON c.stt_pb = p.stt_pb
	--Luu vao ct00
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		c.tk, p.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt), -- + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, c.tien, 0, 0,
		c.ma_vv, c.ma_bpht, c.ma_phi, c.ma_sp, c.ma_px, c.ma_td, c.ma_td2, c.ma_td3,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb

	--Luu vao ct00
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, ma_sp, ma_px, ma_td, ma_td2, ma_td3,
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		p.tk, c.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt), -- + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, 0, 0, c.tien, 
		c.ma_vv, c.ma_bpht, c.ma_phi, c.ma_sp, c.ma_px, c.ma_td, c.ma_td2, c.ma_td3,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb
		
END
