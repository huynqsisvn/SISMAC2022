IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCIngia_tb' AND type = 'P')
 DROP PROCEDURE [ZCIngia_tb]

GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb]
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Tk_vt udt_tk,
@Nh_vt1 udt_nhom_vt,
@Nh_vt2 udt_nhom_vt,
@Nh_vt3 udt_nhom_vt,
@Dk_cl int,
@Tinh_giatb int,
@Advance VARCHAR(MAX) = ''
AS
BEGIN
SET NOCOUNT OFF
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year2, @Period2)
SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct2)
SET @Ngay_ct2 =DATEADD(DAY, -1, @Ngay_ct2)
SELECT ma_vt
INTO #DmvtTmp
FROM dmvt
WHERE vt_ton_kho=1 AND gia_ton = 1 AND ma_vt LIKE @Ma_vt
	AND tk_vt LIKE @Tk_vt 
	AND nh_vt1 LIKE @Nh_vt1 AND nh_vt2 LIKE @Nh_vt2 AND nh_vt3 LIKE @Nh_vt3
DECLARE @Cmd NVARCHAR(MAX)
SET @Cmd = 'DELETE #DmvtTmp WHERE NOT(' + @Advance + ')'
IF @Advance != '' AND @Advance != '1=1'
	EXEC (@Cmd)
	
SELECT IDENTITY(INT,1,1) AS id, stt_rec, ma_ct
	INTO #POSTLIST
FROM ct70
WHERE 1 = 0
SELECT ngay_ct, so_ct, ma_kho, ma_vt, ma_vv, (select ten_vt from dmvt where 1 = 0) as ten_vt, tk_vt, ma_nx, tien_nt_x, tien_xuat
	INTO #PXHERRORLIST
FROM ct70 
WHERE 1 = 0
SELECT ngay_ct, so_ct, ma_kho, ma_vt, ma_vv, (select ten_vt from dmvt where 1 = 0) as ten_vt, tk_vt, ma_nx, tien_nt_x, tien_xuat
	INTO #PXHLIST
FROM ct70 
WHERE 1 = 0
--Ãp giÃ¡ Ä‘Ã£ tÃ­nh vÃ o sá»• cÃ¡i
IF @Tinh_giatb = 2
BEGIN
EXEC [dbo].[ZCIngia_tb];4 @Ngay_ct1, @Ngay_ct2, @Ma_Kho, @Ma_vt, @Ma_vv, @Advance
IF @Dk_cl != 0
EXEC [dbo].[ZCIngia_tb];5 @Period1, @Year1, @Ngay_ct1, @Ngay_ct2, @Ma_Kho, @Ma_vt, @Ma_vv, @Dk_cl, @Tinh_giatb, @Advance
SELECT *
FROM #PXHERRORLIST
SELECT *
FROM #PXHLIST
SELECT *
FROM #POSTLIST
RETURN
END
DELETE CT00 WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH'
DELETE CT70 WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH'
CREATE TABLE #MaxCal (CalCount TINYINT)
INSERT INTO #MaxCal EXEC GetMaxTransfers @Ngay_ct1, @Ngay_ct2, @Ma_vt, 1
SELECT CalCount FROM #MaxCal
DECLARE @Count INT, @No INT
SELECT @Count = CalCount FROM #MaxCal
SELECT @No = 0, @Count = ISNULL(@Count, 0) + 2
WHILE @No < @Count
BEGIN
EXEC [dbo].[ZCIngia_tb];2 @Period1, @Year1, @Period2, @Year2, @Ma_Kho, @Ma_vt, @Ma_vv, @Tinh_giatb, @Advance
SET @No = @No + 1
END
IF @Dk_cl != 0
EXEC [dbo].[ZCIngia_tb];5 @Period1, @Year1, @Ngay_ct1, @Ngay_ct2, @Ma_Kho, @Ma_vt, @Ma_vv, @Dk_cl, @Tinh_giatb, @Advance
SELECT *
FROM #PXHERRORLIST
SELECT *
FROM #PXHLIST
SELECT *
FROM #POSTLIST
END

















GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb];2
@Period1 int,
@Year1 int,
@Period2 int,
@Year2 int,
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Tinh_giatb int,
@Advance VARCHAR(255) = ''
AS
BEGIN
SET NOCOUNT OFF
DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
DECLARE @Gia_Vt_Vv VARCHAR(10)
SELECT @Gia_Vt_Vv = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_VT_VV'
SET @Gia_Vt_Vv = ISNULL(@Gia_Vt_Vv, '0')
--SET @Gia_vt = '1'
--#BRW#
SELECT 'Option' [Option], @Gia_Vt_Vv Gia_vt_vv, @Round_gia Round_gia, @Round_gia_nt Round_gia_nt,
@Round Round, @Round_nt Round_nt
--Láº¥y cáº¥u trÃºc cá»§a cdvt
SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00
INTO #TmpSdckvt
FROM cdvtvv
WHERE 1=0
DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year2, @Period2) --CAST((LTRIM(STR(@Year2)) +'/' + LTRIM(STR(@Period2)) + '/' +'01') AS udt_ngay_ct)
SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct2)
SET @Ngay_ct2 =DATEADD(DAY, -1, @Ngay_ct2)
--#BRW#
SELECT N'Dk loc', @Ngay_ct1 Ngay_ct1, @Ngay_ct2 Ngay_ct2
--TÃ­nh tá»“n Ä‘áº§u ká»³
EXEC [dbo].GetSDTonKhoVV 0, @Ngay_ct1, 'ma_vt IN (SELECT ma_vt FROM #DmvtTmp)', 'INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)';
--select 'ton dau',* from #TmpSdckvt
--TÃ­nh phÃ¡t sinh nháº­p trong ká»³
--nếu là xuat dieu chuyen thì sẽ tính khi là xuất đích danh và tính giá riêng
--SELECT * FROM #TmpSdckvt
INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)
SELECT ma_kho, ma_vt, ma_vv, sl_nhap, tien_nhap, tien_nt_n
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND nxt = 1 and ((ct_dc = 1 AND @Gia_Vt_Vv = 1 AND 1 = 0) OR (ct_dc = 1 AND (@Gia_Vt_Vv = 2 OR @Gia_Vt_Vv = 3) AND 1 = 1) OR ct_dc = 0 OR pn_gia_tb = 1)
AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
--select 'ps trong ky',* 
--FROM ct70
--WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
--AND nxt = 1 and ((ct_dc = 1 AND @Gia_Vt_Vv = 1 AND 1 = 0) OR (ct_dc = 1 AND (@Gia_Vt_Vv = 2 OR @Gia_Vt_Vv = 3) AND 1 = 1) OR ct_dc = 0 OR pn_gia_tb = 1)
--AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
--TÃ­nh phÃ¡t sinh xuáº¥t Ä‘Ã­ch danh trong ká»³
INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)
SELECT ma_kho, ma_vt, ma_vv, - sl_xuat, - tien_xuat, - tien_nt_x
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND nxt = 2 AND (px_gia_dd = 1 OR ma_ct = 'PXF')
AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
--select 'ps dich danh trong ky',* 
--FROM ct70
--WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
--AND nxt = 2 AND (px_gia_dd = 1 OR ma_ct = 'PXF')
--AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
----#BRW#
--SELECT *
--		FROM ct70
--		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
--			AND nxt = 2 AND (px_gia_dd = 1 OR ma_ct = 'PXF')
--			AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
--select 'ct gia truoc khi xet gia chung hay rieng',* from #TmpSdckvt
IF @Gia_Vt_Vv = '1'
	UPDATE #TmpSdckvt SET ma_vv = '', ma_kho = ''
ELSE IF @Gia_Vt_Vv = '2'
	UPDATE #TmpSdckvt SET ma_vv = ''
UPDATE #TmpSdckvt SET ma_kho = ISNULL(ma_kho, ''), ma_vt = ISNULL(ma_vt, ''),
ma_vv = ISNULL(ma_vv, ''),
ton00 = ISNULL(ton00, 0),du00 = ISNULL(du00, 0),du_nt00 = ISNULL(du_nt00, 0)
--#BRW#
SELECT N'Chi tiết giá', * FROM #TmpSdckvt
SELECT ma_kho, ma_vt, ma_vv,
SUM(ton00) as ton00,
SUM(du00) as du00,
SUM(du_nt00) as du_nt00,
CAST(0 AS NUMERIC(15, 3)) as gia,
CAST(0 AS NUMERIC(15, 3)) as gia_nt
INTO #DmGiaTmp
FROM #TmpSdckvt
GROUP BY ma_kho, ma_vt, ma_vv
ORDER BY ma_vv,ma_kho, ma_vt
UPDATE #DmGiaTmp SET gia = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du00/ton00, @Round_Gia) END,
gia_nt = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du_nt00/ton00, @Round_Gia_nt) END;
--#BRW#
SELECT N'Gia', * FROM #DmGiaTmp ORDER BY ma_vt;
--SELECT * FROM dmgia WHERE nam = @Year2;
DELETE FROM dmgiavv WHERE nam = @Year2 and ma_vt not in (SELECT ma_vt FROM dmvt);
WITH InsItem
AS
(
SELECT ma_kho, ma_vt, ma_vv
FROM #DmGiaTmp
EXCEPT
SELECT ma_kho, ma_vt, ma_vv
FROM dmgiavv WHERE nam = @Year2
)
INSERT INTO dmgiavv(nam, ma_kho, ma_vt, ma_vv)
SELECT @Year2, ma_kho, ma_vt, ma_vv
FROM InsItem
UPDATE dmgiavv
SET gia01 = CASE WHEN 1 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia01 END,
gia_nt01 = CASE WHEN 1 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt01 END,
gia02 = CASE WHEN 2 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia02 END,
gia_nt02 = CASE WHEN 2 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt02 END,
gia03 = CASE WHEN 3 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia03 END,
gia_nt03 = CASE WHEN 3 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt03 END,
gia04 = CASE WHEN 4 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia04 END,
gia_nt04 = CASE WHEN 4 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt04 END,
gia05 = CASE WHEN 5 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia05 END,
gia_nt05 = CASE WHEN 5 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt05 END,
gia06 = CASE WHEN 6 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia06 END,
gia_nt06 = CASE WHEN 6 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt06 END,
gia07 = CASE WHEN 7 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia07 END,
gia_nt07 = CASE WHEN 7 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt07 END,
gia08 = CASE WHEN 8 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia08 END,
gia_nt08 = CASE WHEN 8 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt08 END,
gia09 = CASE WHEN 9 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia09 END,
gia_nt09 = CASE WHEN 9 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt09 END,
gia10 = CASE WHEN 10 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia10 END,
gia_nt10 = CASE WHEN 10 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt10 END,
gia11 = CASE WHEN 11 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia11 END,
gia_nt11 = CASE WHEN 11 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt11 END,
gia12 = CASE WHEN 12 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia12 END,
gia_nt12 = CASE WHEN 12 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt12 END
FROM dmgiavv d JOIN #DmGiaTmp t ON d.ma_kho = t.ma_kho AND t.ma_vt = d.ma_vt AND t.ma_vv = d.ma_vv
WHERE d.nam = @Year2
EXEC dbo.SetNullToDefaultValue 'dmgiavv'
EXEC [dbo].[ZCIngia_tb];3 @Ngay_ct1, @Ngay_ct2, @Gia_Vt_Vv, @Ma_Kho, @Ma_vt, @Ma_vv, @Tinh_giatb, @Advance
END














-- Ãp giÃ¡ váº­t tÆ°












































GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb];3
@Ngay_ct1 udt_ngay_ct,
@Ngay_ct2 udt_ngay_ct,
@Gia_Vt_Vv varchar(10),
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Tinh_giatb int,
@Advance VARCHAR(MAX) = ''
AS
BEGIN

DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
DECLARE @Gia_tb_nt VARCHAR(10), @Ma_nt0 udt_ma_nt
SELECT @Gia_tb_nt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_TB_NT'
SET @Gia_tb_nt = ISNULL(@Gia_tb_nt, '0')
SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_MA_NT0'
SET @Ma_nt0 = ISNULL(@Ma_nt0, 'VND')
--SET @Gia_tb_nt = '0'
SELECT CAST(ROW_NUMBER() OVER(ORDER BY ngay_ct, so_ct) AS INT) recno, stt_rec, stt_rec0, ma_vt, ma_vv, ma_kho, ma_khon, ma_nt, ma_ct, ngay_ct, so_ct, nxt, ct_dc,
gia * 0 as gia, gia_nt * 0 as gia_nt, sl_xuat, sl_nhap, tien_nhap, tien_nt_n, tien_xuat, tien_nt_x, ma_nx
INTO #Ct70TmpOutputList0001
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ((nxt = 2 AND px_gia_dd != 1) OR (nxt = 1 AND pn_gia_tb = 1))
AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt
AND ma_vv LIKE @Ma_vv
AND ma_ct != 'PNE' AND ma_ct != 'PNV' AND ma_vt IN (SELECT ma_vt FROM #DmvtTmp)
--#BRW#
--SELECT * FROM #Ct70TmpOutputList0001 ORDER BY recno
--SELECT '#DmGiaTmp', * FROM #DmGiaTmp
UPDATE #Ct70TmpOutputList0001
SET gia_nt = CASE WHEN ma_nt = @Ma_nt0 THEN d.gia
WHEN ma_nt != @Ma_nt0 AND @Gia_tb_nt = '1' THEN d.gia_nt ELSE 0 END,
gia = d.gia
FROM #Ct70TmpOutputList0001 c JOIN #DmGiaTmp d
ON c.ma_vt = d.ma_vt AND c.ma_kho = CASE WHEN @Gia_Vt_Vv = 2 or @Gia_Vt_Vv = 3 THEN d.ma_kho ELSE c.ma_kho END
AND c.ma_vv = CASE WHEN @Gia_Vt_Vv = 3 THEN d.ma_vv ELSE c.ma_vv END
INSERT INTO #Ct70TmpOutputList0001 (stt_rec, stt_rec0, ma_vt, ma_vv, ma_kho, ma_khon, ma_nt, ma_ct, ngay_ct, so_ct, nxt, ct_dc,
gia, gia_nt, sl_xuat, sl_nhap, tien_nhap, tien_nt_n, tien_xuat, tien_nt_x)
SELECT c.stt_rec, c.stt_rec0, c.ma_vt, c.ma_vv, c.ma_kho, c.ma_khon,
c.ma_nt, c.ma_ct, c.ngay_ct, c.so_ct, c.nxt, c.ct_dc,
t.gia, t.gia_nt, c.sl_xuat, c.sl_nhap, c.tien_nhap, c.tien_nt_n, c.tien_xuat, c.tien_nt_x
FROM ct70 c JOIN #Ct70TmpOutputList0001 t ON c.stt_rec_px = t.stt_rec AND c.stt_rec0px = t.stt_rec0
WHERE c.ma_ct = 'PNE' OR c.ma_ct = 'PNV'
UPDATE CT70 SET gia_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, gia = t.gia,
tien_nt_n = ROUND(c.sl_nhap * CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, @Round_nt), tien_nhap = ROUND(c.sl_nhap * t.gia, @Round),
tien_nt_x = ROUND(c.sl_xuat * CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, @Round_nt), tien_xuat = ROUND(c.sl_xuat * t.gia, @Round)
FROM Ct70 c JOIN #Ct70TmpOutputList0001 t
ON c.stt_rec = t.stt_rec AND c.stt_rec0 = t.stt_rec0
AND c.ma_ct = t.ma_ct
AND c.ma_vt = t.ma_vt AND c.ma_kho = t.ma_kho AND c.ma_vv = t.ma_vv
DELETE #Ct70TmpOutputList0001 WHERE ma_ct = 'PNE' OR ma_ct = 'PNV'
--#BRW#
--SELECT @Ngay_ct1 ngay_ct1,  @Ngay_ct2 ngay_ct2, @Gia_tb_nt Gia_tb_nt
--SELECT 'ct ap gia', * FROM #Ct70TmpOutputList0001 ORDER BY recno
INSERT INTO #POSTLIST(stt_rec, ma_ct)
	SELECT stt_rec, MAX(Ma_ct)
	FROM #Ct70TmpOutputList0001
	WHERE ma_ct NOT LIKE 'PXG'
	GROUP BY stt_rec
	HAVING NOT EXISTS (SELECT 1 FROM #POSTLIST WHERE #POSTLIST.stt_rec = #Ct70TmpOutputList0001.stt_rec)
IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'HDA')
BEGIN
UPDATE CT81 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round) ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT81 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH81 p ON c.stt_rec = p.stt_rec
WHERE t.ma_ct LIKE 'HDA';

WITH Tmp81
AS
(
	SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
	FROM ct81
	WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct81.stt_rec)
	GROUP BY stt_rec
)
UPDATE ph81 SET t_tien_nt = t.tien_nt, t_tien = t.tien
FROM ph81 p INNER JOIN Tmp81 t ON p.stt_rec = t.stt_rec

END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'HDX')
BEGIN
UPDATE CT82 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round) ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT82 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH82 p ON c.stt_rec = p.stt_rec
WHERE t.ma_ct LIKE 'HDX';

WITH Tmp82
AS
(
	SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
	FROM ct82
	WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct82.stt_rec)
	GROUP BY stt_rec
)
UPDATE ph82 SET t_tien_nt = t.tien_nt, t_tien = t.tien
FROM ph82 p INNER JOIN Tmp82 t ON p.stt_rec = t.stt_rec

END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXD')
BEGIN
UPDATE CT84 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT84 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH84 p ON c.stt_rec = p.stt_rec 
WHERE t.ma_ct LIKE 'PXD';

WITH Tmp84
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct84
		WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct84.stt_rec)
		GROUP BY stt_rec
		)
		UPDATE ph84 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph84 p INNER JOIN Tmp84 t ON p.stt_rec = t.stt_rec
		
END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PND')
BEGIN
UPDATE CT74 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT74 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH74 p ON c.stt_rec = p.stt_rec 
WHERE t.ma_ct LIKE 'PND';

WITH Tmp74
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct74
		WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct74.stt_rec)
		GROUP BY stt_rec
		)
		UPDATE ph74 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph74 p INNER JOIN Tmp74 t ON p.stt_rec = t.stt_rec		
END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXE')
BEGIN
UPDATE CT85 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT85 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH85 p ON c.stt_rec = p.stt_rec  
WHERE t.ma_ct LIKE 'PXE';

WITH Tmp85
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct85
		WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct85.stt_rec)
		GROUP BY stt_rec
		)
		UPDATE ph85 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph85 p INNER JOIN Tmp85 t ON p.stt_rec = t.stt_rec
END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXV')
BEGIN
UPDATE CT95 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT95 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH95 p ON c.stt_rec = p.stt_rec  
WHERE t.ma_ct LIKE 'PXV';

WITH Tmp95
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct95
		WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct95.stt_rec)
		GROUP BY stt_rec
		)
		UPDATE ph95 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph95 p INNER JOIN Tmp95 t ON p.stt_rec = t.stt_rec
		
END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PNF')
BEGIN
UPDATE CT76 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
FROM #Ct70TmpOutputList0001 t JOIN CT76 c ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
		JOIN PH76 p ON p.pn_gia_tb = 1 AND c.stt_rec = p.stt_rec
WHERE t.ma_ct LIKE 'PNF';

WITH Tmp76
		AS
		(
		SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
		FROM ct76
		WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct76.stt_rec)
		GROUP BY stt_rec
		)
		UPDATE ph76 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph76 p INNER JOIN Tmp76 t ON p.stt_rec = t.stt_rec
END

IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXG')
BEGIN
	UPDATE CT00 SET ps_no_nt = CASE WHEN c.tk = p.ma_nx THEN ROUND(p.sl_xuat * CASE WHEN p.ma_nt = @Ma_nt0 THEN 0 ELSE p.Gia_nt END, @Round_nt) ELSE 0 END,	
					ps_co_nt = CASE WHEN c.tk_du = p.ma_nx THEN ROUND(p.sl_xuat * CASE WHEN p.ma_nt = @Ma_nt0 THEN 0 ELSE p.Gia_nt END, @Round_nt) ELSE 0 END,
					ps_no = CASE WHEN c.tk = p.ma_nx THEN ROUND(p.sl_xuat * p.Gia, @Round) ELSE 0 END,
					ps_co = CASE WHEN c.tk_du = p.ma_nx THEN ROUND(p.sl_xuat * p.Gia, @Round) ELSE 0 END
	output inserted.*					
	FROM CT00 c JOIN #Ct70TmpOutputList0001 p ON c.stt_rec = p.stt_rec AND c.stt_rec0 = p.stt_rec0 
	WHERE c.ma_ct LIKE 'PXG' 
END
END






-- Ãp giÃ¡ váº­t tÆ°












































GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb];4
@Ngay_ct1 udt_ngay_ct,
@Ngay_ct2 udt_ngay_ct,
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Advance VARCHAR(MAX) = ''
AS
BEGIN
SELECT stt_rec, ma_ct
INTO #Ct70
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ((nxt = 2 AND px_gia_dd != 1) OR (nxt = 1 AND pn_gia_tb = 1))
AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt AND ma_vv LIKE @Ma_vv
AND ma_ct != 'PNE' AND ma_ct != 'PNV'
SELECT DISTINCT IDENTITY(INT,1,1) AS recno , stt_rec, ma_ct
	INTO #Ct70TmpOutputList0002
FROM #Ct70
DECLARE @Stt_rec udt_stt_rec, @Stt_rec0 VARCHAR(50), @Ma_ct udt_ma_ct
DECLARE @RecNo INT, @Count INT
SELECT @Count = MAX(recno) FROM #Ct70TmpOutputList0002
SET @Count = ISNULL(@Count, 0)
SET @RecNo = 0
UPDATE #Ct70TmpOutputList0002 SET @RecNo = recno = @RecNo + 1
PRINT 'Ap gia'
SET @RecNo = 1
WHILE @RecNo <= @Count
BEGIN
SELECT @Stt_rec = stt_rec, @Ma_ct = ma_ct
FROM #Ct70TmpOutputList0002
WHERE recno = @RecNo
SET @RecNo = @RecNo + 1
IF NOT EXISTS (SELECT 1 FROM #POSTLIST WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec)
BEGIN
	INSERT INTO #POSTLIST(stt_rec, ma_ct)
	VALUES(@Stt_rec,@Ma_ct)
END
--IF @Ma_ct = 'HDA'
--BEGIN
--EXEC [dbo].[SOCTHDA-Post] @Stt_rec, 1
--CONTINUE
--END
--IF @Ma_ct = 'HDX'
--BEGIN
--EXEC [dbo].[SOCTHDB-Post] @Stt_rec, 1
--CONTINUE
--END
--IF @Ma_ct = 'PXD'
--BEGIN
--EXEC [dbo].[INCTPXD-Post] @Stt_rec, 1
--CONTINUE
--END
--IF @Ma_ct = 'PND'
--BEGIN
--EXEC [dbo].[INCTPND-Post] @Stt_rec, 1
--CONTINUE
--END
--IF @Ma_ct = 'PXE'
--BEGIN
--EXEC [dbo].[INCTPXE-Post] @Stt_rec, 1
--CONTINUE
--END
----IF @Ma_ct = 'PXF'
----BEGIN
----	EXEC [dbo].[POCTPXF-Post] @Stt_rec
----	CONTINUE
----END
--IF @Ma_ct = 'PNF'
--BEGIN
--EXEC [dbo].[SOCTPNF-Post] @Stt_rec, 1
--CONTINUE
--END
END
END







-- Táº¡o chÃªnh lá»‡ch












































GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb];5
@Period1 int,
@Year1 int,
@Ngay_ct1 udt_ngay_ct,
@Ngay_ct2 udt_ngay_ct,
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Dk_cl int,
@Tinh_giatb INT,
@Advance VARCHAR(255) = ''
AS
BEGIN
DECLARE @Ws_id VARCHAR(10)
SELECT @Ws_id = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_WS_ID'
SET @Ws_id = ISNULL(@Ws_id, 'A')
DECLARE @Gia_Vt_Vv VARCHAR(10) 
SELECT @Gia_Vt_Vv = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_VT_VV'
SET @Gia_Vt_Vv = ISNULL(@Gia_Vt_Vv, '0')
DECLARE @Gia_tb_nt VARCHAR(10)
SELECT @Gia_tb_nt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_TB_NT'
SET @Gia_tb_nt = ISNULL(@Gia_tb_nt, '0')
DECLARE @Ap_px_ct VARCHAR(10)
SELECT @Ap_px_ct = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_AP_PX_CT'
SET @Ap_px_ct = ISNULL(@Ap_px_ct, '');
DECLARE @Ap_px VARCHAR(10)
SELECT @Ap_px = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_AP_PX'
SET @Ap_px = ISNULL(@Ap_px, '1');
DECLARE @Ma_nt0 VARCHAR(10)
SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_MA_NT0'
SET @Ma_nt0 = ISNULL(@Ma_nt0, 'VND')
SELECT ma_kho, ma_vt, ma_vv,
CASE WHEN @Period1 = 1 THEN gia01
WHEN @Period1 = 2 THEN gia02
WHEN @Period1 = 3 THEN gia03
WHEN @Period1 = 4 THEN gia04
WHEN @Period1 = 5 THEN gia05
WHEN @Period1 = 6 THEN gia06
WHEN @Period1 = 7 THEN gia07
WHEN @Period1 = 8 THEN gia08
WHEN @Period1 = 9 THEN gia09
WHEN @Period1 = 10 THEN gia10
WHEN @Period1 = 11 THEN gia11
WHEN @Period1 = 12 THEN gia12
ELSE 0 END AS gia,
CASE WHEN @Period1 = 1 THEN gia_nt01
WHEN @Period1 = 2 THEN gia_nt02
WHEN @Period1 = 3 THEN gia_nt03
WHEN @Period1 = 4 THEN gia_nt04
WHEN @Period1 = 5 THEN gia_nt05
WHEN @Period1 = 6 THEN gia_nt06
WHEN @Period1 = 7 THEN gia_nt07
WHEN @Period1 = 8 THEN gia_nt08
WHEN @Period1 = 9 THEN gia_nt09
WHEN @Period1 = 10 THEN gia_nt10
WHEN @Period1 = 11 THEN gia_nt11
WHEN @Period1 = 12 THEN gia_nt12
ELSE 0 END AS gia_nt
INTO #DmGiaCL
FROM dmgiavv
WHERE nam = @Year1
AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt AND ma_vv LIKE @Ma_vv
--Láº¥y cáº¥u trÃºc cá»§a cdvt
SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, 0 * du00 as tien_cl, 0 * du_nt00 as tien_cl_nt,
CAST(0 AS numeric(16, 4)) AS gia, CAST(0 AS numeric(16, 4)) AS gia_nt,
CAST ('' AS CHAR(11)) AS stt_rec, CAST(0 AS INT) AS recno
INTO #TmpSdckvtcl
FROM cdvtvv
WHERE 1=0
--TÃ­nh tá»“n Ä‘áº§u ká»³
DECLARE @dkWhere nvarchar(max)
SET @dkWhere = 'ma_vt IN (SELECT ma_vt FROM #DmvtTmp) AND ma_kho LIKE '''+@Ma_kho+''' AND ma_vv LIKE '''+@Ma_vv+''''
EXEC [dbo].GetSDTonKhoVV 1, @Ngay_ct2, @dkWhere, 'INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)';
DELETE #TmpSdckvtcl WHERE ton00 = 0 AND du00 = 0
AND du_nt00 = CASE WHEN @Gia_tb_nt = '0' THEN du_nt00 ELSE 0 END
UPDATE #TmpSdckvtcl SET gia = g.gia, gia_nt = g.gia_nt
FROM #TmpSdckvtcl t JOIN #DmGiaCL g ON t.ma_vt = g.ma_vt
AND t.ma_kho = CASE WHEN @Gia_Vt_Vv = '2' OR @Gia_Vt_Vv = '3' THEN g.ma_kho ELSE t.ma_kho END
AND t.ma_vv = CASE WHEN @Gia_Vt_Vv = '3' THEN g.ma_vv ELSE t.ma_vv END
IF @Dk_cl = 1
BEGIN
--Xóa các dòng còn dư
DELETE #TmpSdckvtcl WHERE ton00 != 0
UPDATE #TmpSdckvtcl SET tien_cl = du00, tien_cl_nt = du_nt00
END
ELSE
UPDATE #TmpSdckvtcl SET tien_cl = du00 - (ton00 * gia), tien_cl_nt = du_nt00 - (ton00 * gia_nt)
DELETE #TmpSdckvtcl WHERE tien_cl = 0
AND tien_cl_nt = CASE WHEN @Gia_tb_nt = '0' THEN tien_cl_nt ELSE 0 END
--Táº¡o stt_rec
DECLARE @Num INT, @Count INT, @s VARCHAR(50)
SET @s = SUBSTRING(LTRIM(STR(YEAR(@Ngay_ct2))), 3, 2) + REPLICATE('0', 2 - LEN(LTRIM(STR(MONTH(@Ngay_ct2))))) + LTRIM(STR(MONTH(@Ngay_ct2)))
SET @num = 0
UPDATE #TmpSdckvtcl
SET @num = recno = @num + 1,
stt_rec = LTRIM(STR(@Num))
UPDATE #TmpSdckvtcl
SET stt_rec = @Ws_id + 'PXH' + @s + REPLICATE('0', 11 - 4 - LEN(@s) - LEN(RTRIM(stt_rec))) + RTRIM(stt_rec)
--#BRW#
SELECT 'Chenh lech',* FROM #TmpSdckvtcl
DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id udt_user_id
SET @Date = CONVERT(SmallDateTime, CONVERT(CHAR(10), GETDATE(), 112), 103)
SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
SET @User_id = 1
DECLARE @Tk_vt udt_tk, @Tk_cl_vt udt_tk, @Dien_giai udt_ten_dien_giai
DECLARE @Stt_rec udt_stt_rec, @ma_dvcs udt_ma_dvcs
DECLARE @Tien_cl udt_tien, @Tien_cl_nt udt_tien_nt, @Ok INT
DECLARE @So_ct udt_so_ct
SET @So_ct = LTRIM(STR(MONTH(@Ngay_ct2)))
SET @So_ct = REPLICATE('0', 2 - LEN(@So_ct)) + @So_ct
SET @So_ct = REPLICATE(' ', 12 - 6) + 'PXCL' + @So_ct
--Táº¡o phiáº¿u xuáº¥t chÃªnh lá»‡ch
SELECT @Count = MAX(recno) FROM #TmpSdckvtcl
SET @num = 1
WHILE @Num <= @Count
BEGIN
SELECT @Stt_rec = stt_rec, @Tien_cl = tien_cl, @Tien_cl_nt = tien_cl_nt,
@Ma_kho = ma_kho, @Ma_vt = ma_vt, @Ma_vv = ma_vv
FROM #TmpSdckvtcl
WHERE recno = @Num
IF @Tien_cl = 0 AND @Tien_cl_nt = 0
BEGIN
SET @Num = @Num + 1
CONTINUE
END
SET @OK = 0
IF @Ap_px != '1'
EXEC [dbo].[ZCIngia_tb];6 @Ngay_ct1, @Ngay_ct2, @Ma_kho, @Ma_vt, @Ma_vv, @Stt_rec, @Tien_cl, @Tien_cl_nt,
@Ma_nt0, @Ap_px_ct, @Ap_px, @OK OUTPUT
SET @Num = @Num + 1
IF @OK = 1
CONTINUE
SELECT @Tk_vt = tk_vt,
@Tk_cl_vt = tk_cl_vt,
@Dien_giai = N'Chênh lệch NX: ' + RTRIM(@Ma_vt) + ' - ' + ten_vt
FROM dmvt
WHERE ma_vt = @Ma_vt
SELECT @Tk_vt = CASE WHEN dbo.TRIM(ISNULL(tk_dl, '')) != '' THEN tk_dl ELSE @Tk_vt END, 
		@ma_dvcs = ma_dvcs
FROM dmkho 
WHERE ma_kho = @Ma_kho
IF ISNULL(@Tk_vt, '') = '' OR ISNULL(@Tk_cl_vt, '') = ''
BEGIN
	INSERT INTO #PXHERRORLIST
	SELECT @Ngay_ct2, @So_ct, @Ma_kho, @Ma_vt, @Ma_vv, ten_vt, @Tk_vt, @Tk_cl_vt, @Tien_cl_nt, @Tien_cl
	FROM dmvt
	WHERE ma_vt = @Ma_vt
	CONTINUE
END
	
--Post ct70
SELECT @Stt_rec, 'Post PXH'
INSERT INTO ct70(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct, sl_xuat, tien_xuat, tien_nt_x,
ma_kho, ma_vt, ma_vv, tk_vt, ma_nx, dien_giai,
ma_nt, ty_gia, [status],
date, time, [user_id], date0, time0, [user_id0], ma_dvcs, nxt)
VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct, 0, @Tien_cl, @Tien_cl_nt,
@Ma_kho, @Ma_vt, @Ma_vv, @Tk_vt, @Tk_cl_vt, @Dien_giai,
@Ma_nt0, 0, '2',
@Date, @Time, @User_id, @Date, @Time, @User_id, @ma_dvcs, 2)
INSERT INTO #PXHLIST
	SELECT a.ngay_ct, a.so_ct, a.ma_kho, a.ma_vt, a.ma_vv, b.ten_vt, a.tk_vt, a.ma_nx, a.tien_nt_x, tien_xuat
	FROM ct70 a left join dmvt b on a.ma_vt =b.ma_vt
	WHERE stt_rec LIKE @Stt_rec
--Post ct00
IF @Tinh_giatb != 0
BEGIN
INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
ps_no, ps_no_nt, ps_co, ps_co_nt,
tk, tk_du, dien_giai,
ma_nt, ty_gia, [status],
nh_dk, nh_dkc,
date, time, [user_id], date0, time0, [user_id0], ma_dvcs, ma_vv)
VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
@Tien_cl, @Tien_cl_nt, 0, 0,
@Tk_cl_vt, @Tk_vt, @Dien_giai,
@Ma_nt0, 0, '2',
'001', '001',
@Date, @Time, @User_id, @Date, @Time, @User_id, @ma_dvcs, @Ma_vv)
INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
ps_no, ps_no_nt, ps_co, ps_co_nt,
tk, tk_du, dien_giai,
ma_nt, ty_gia, [status],
nh_dk, nh_dkc,
date, time, [user_id], date0, time0, [user_id0],ma_dvcs, ma_vv)
VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
0, 0, @Tien_cl, @Tien_cl_nt,
@Tk_vt, @Tk_cl_vt, @Dien_giai,
@Ma_nt0, 0, '2',
'001', '001',
@Date, @Time, @User_id, @Date, @Time, @User_id,@ma_dvcs, @Ma_vv)
END
END
END






-- Ãp giÃ¡ váº­t tÆ°












































GO
 CREATE PROCEDURE [dbo].[ZCIngia_tb];6
@Ngay_ct1 udt_ngay_ct,
@Ngay_ct2 udt_ngay_ct,
@Ma_kho udt_ma_kho,
@Ma_vt udt_ma_vt,
@Ma_vv udt_ma_vv,
@Stt_rec udt_stt_rec,
@Tien_cl udt_tien,
@Tien_cl_nt udt_tien_nt,
@Ma_nt0 udt_ma_nt,
@Ap_px_ct VARCHAR(10),
@Ap_px VARCHAR(10),
@Ok INT OUTPUT
AS
BEGIN
DECLARE @Stt_rec_px udt_stt_rec, @Stt_rec0_px VARCHAR(50);
DECLARE @Ma_ct udt_ma_ct, @Ma_nx udt_tk, @Ma_nt udt_ma_nt, @Tk_vt udt_tk
SET @Ok = 0
--SELECT @Stt_rec, @Ap_px_ct, @Ap_px
IF @Ap_px = '2' --Ãp phiáº¿u Ä‘áº§u
SELECT TOP 1 @Stt_rec_px = stt_rec, @Stt_rec0_px = stt_rec0,
@Ma_ct = ma_ct, @Ma_nx = ma_nx, @Ma_nt = ma_nt,
@Tk_vt = tk_vt
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt AND ma_vv LIKE @Ma_vv
--AND px_gia_dd = 0 --Theo FA10 áp lun cho phieu dich danh
AND nxt = 2 AND dbo.InList(ma_ct, @Ap_px_ct, ',') = 1
ORDER BY [status], ngay_ct
ELSE
IF @Ap_px = '3' --Ãp phiáº¿u cuá»‘i
SELECT TOP 1 @Stt_rec_px = stt_rec, @Stt_rec0_px = stt_rec0,
@Ma_ct = ma_ct, @Ma_nx = ma_nx, @Ma_nt = ma_nt,
@Tk_vt = tk_vt
FROM ct70
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt AND ma_vv LIKE @Ma_vv
--AND px_gia_dd = 0 --Theo FA10 áp lun cho phieu dich danh
AND nxt = 2 AND dbo.InList(ma_ct, @Ap_px_ct, ',') = 1
ORDER BY [status], ngay_ct DESC
ELSE
RETURN
SELECT @Stt_rec Stt_rec, @Stt_rec_px Stt_rec_px, @Stt_rec0_px Stt_rec0_px,@Tien_cl Tien_cl, @Tien_cl_nt Tien_cl_nt
IF @Stt_rec_px IS NULL OR @Tien_cl_nt IS NULL OR @Tien_cl IS NULL
RETURN
IF @Tien_cl_nt = 0 AND @Tien_cl = 0
RETURN
DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
UPDATE ct70 SET Tien_Xuat = ROUND(Tien_xuat + @Tien_cl,@Round), Tien_nt_x = ROUND(Tien_nt_x + @Tien_cl_nt,@Round_nt),
Tien_tb = ROUND(@Tien_cl,@Round), Tien_tb_nt = ROUND(@Tien_cl_nt,@Round_nt),
Px_gia_dd = '1'
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px AND ma_ct = @Ma_ct
AND ma_nx = @Ma_nx AND tk_vt = @Tk_vt
--Cáº­p nháº­t vÃ o PH, ct
IF @Ma_ct = 'HDA'
BEGIN
UPDATE CT81 SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
UPDATE PH81 SET sua_tien = 1, Px_gia_dd = '1' WHERE stt_rec = @Stt_rec_px
END
ELSE
IF @Ma_ct = 'HDX'
BEGIN
UPDATE CT82 SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
UPDATE PH82 SET sua_tien = 1, Px_gia_dd = '1' WHERE stt_rec = @Stt_rec_px
END
ELSE
IF @Ma_ct = 'PXD'
BEGIN
UPDATE CT84 SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
UPDATE PH84 SET sua_tien = 1, Px_gia_dd = 1 WHERE stt_rec = @Stt_rec_px
END
--Cáº­p nháº­t vÃ o CT00
IF @Ma_nt = @Ma_nt0
SET @Tien_cl_nt = 0
UPDATE ct00 SET ps_co = ROUND(ps_co + @tien_cl,@Round), ps_co_nt = ROUND(ps_co_nt + @tien_cl_nt,@Round_nt)
WHERE stt_rec = @Stt_rec_px
AND tk = @Tk_vt AND tk_du = @Ma_nx
UPDATE ct00 SET ps_no = ROUND(ps_no + @tien_cl,@Round), ps_no_nt = ROUND(ps_no_nt + @tien_cl_nt,@Round_nt)
WHERE stt_rec = @Stt_rec_px
AND tk = @Ma_nx AND tk_du = @Tk_vt
SET @Ok = 1
RETURN
END

