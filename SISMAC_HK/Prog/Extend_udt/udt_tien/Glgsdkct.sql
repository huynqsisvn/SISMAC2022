IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glgsdkct' AND type = 'P')
 DROP PROCEDURE [Glgsdkct]

GO
--Đã sửa udt
 CREATE PROCEDURE [dbo].[Glgsdkct]
@Type VARCHAR(10),
@Entries VARCHAR(8000)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
SET @Entries = REPLACE(@Entries, ',', ''',''')

IF @Type = 'CREATE'
BEGIN
EXEC dbo.Glgsdkct;8 @Entries --XoĂ¡ ctgs cÅ©
EXEC dbo.Glgsdkct;4 @Entries --Táº¡o chá»©ng tá»« ghi sá»• má»›i

--TĂ­nh láº¡i tiá»n cho cĂ¡c ctgs
EXEC dbo.Glgsdkct;5 @Entries
END
ELSE
IF @Type = 'DEL'
BEGIN
EXEC dbo.Glgsdkct;8 @Entries

--TĂ­nh láº¡i tiá»n cho cĂ¡c ctgs
EXEC dbo.Glgsdkct;5 @Entries
END
ELSE
IF @Type = 'GET'
EXEC dbo.Glgsdkct;10 @Entries
ELSE
IF @Type = 'SUM'
EXEC dbo.Glgsdkct;11 @Entries
IF @Type = 'RESUM'
EXEC dbo.Glgsdkct;5 @Entries
END




--------------------- Create (Ctrl+F4) ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];4
@Entries VARCHAR(8000)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
SELECT 00000 as No, *
INTO #CtgsTmp
FROM ctgs
WHERE 1 = 0

DECLARE @Cmd NVARCHAR(4000)
SET @Cmd = N'INSERT INTO #CtgsTmp SELECT ROW_NUMBER() OVER(ORDER By uu_tien), * FROM ctgs WHERE stt_ctgs IN (''' + @Entries + ''') ORDER BY uu_tien'
PRINT @Cmd
EXEC sp_executesql @Cmd

DECLARE @Ngay_lo udt_ngay_ct,@So_lo udt_para_ma_dm,
@Dien_giai udt_ten_dien_giai,@Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm,
@No_co udt_para_ma_dm,
@Tien udt_tien,@Tien_nt udt_tien_nt,
@Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct,
@Stt udt_para_ma_dm, @Stt_ctgs udt_para_ma_dm,
@Ma_ct_gs udt_para_ma_dm,@Loai udt_para_ma_dm,
@Ngay_ctgs1 udt_ngay_ct,@Ngay_ctgs2 udt_ngay_ct,
@Uu_tien NUMERIC(3),@So_tu_dong NUMERIC(1),
@Ma_bpht udt_para_ma_dm,@Ma_vv udt_para_ma_dm,@Ma_dvcs udt_para_ma_dm,
@Loc udt_para_ma_dm

DECLARE @No INT, @Count INT
SELECT @Count = MAX(No) FROM #CtgsTmp

PRINT STR(@Count)

SET @No = 1
WHILE @No <= @Count
BEGIN

SELECT @Stt_ctgs = RTRIM(stt_ctgs),
@Ngay_lo = ngay_lo, @So_lo = so_lo,
@Ngay_ct1 = ngay_ct1, @Ngay_ct2 = ngay_ct2,
@Ma_ct_gs = RTRIM(ma_ct_gs),
@Tk = RTRIM(tk), @Tk_du = RTRIM(tk_du),
@Ma_vv = RTRIM(ma_vv), @Ma_bpht = RTRIM(ma_bpht),
@Ma_dvcs = RTRIM(ma_dvcs),
@No_co = no_co,
@Loc = loc
FROM #CtgsTmp
WHERE No = @No

SET @Cmd = N'UPDATE ct00 SET stt_ctgs=''' + @Stt_ctgs + '''' +
', ngay_lo = ''' + CONVERT(char(8), @Ngay_lo, 112) + '''' +
', so_lo=''' + @So_lo + ''''
SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
IF RTRIM(@Tk) != ''
SET @Cmd = @Cmd + N' AND tk LIKE ''' + @Tk + '%'''
IF RTRIM(@Tk_du) != ''
SET @Cmd = @Cmd + N' AND (tk_du LIKE ''' + REPLACE(REPLACE(@Tk_du, ' ', ''), ',', '%'' OR tk_du LIKE ''') + '%'')'
IF RTRIM(@Ma_ct_gs) != ''
SET @Cmd = @Cmd + N' AND ma_ct IN (''' + REPLACE(REPLACE(@Ma_ct_gs, ' ', ''), ',', ''',''') + ''')'

IF RTRIM(@Ma_bpht) != ''
SET @Cmd = @Cmd + N' AND ma_bpht = ''' + @Ma_bpht + ''''
IF RTRIM(@Ma_vv) != ''
SET @Cmd = @Cmd + N' AND ma_vv = ''' + @Ma_vv + ''''
IF RTRIM(@Ma_dvcs) != ''
SET @Cmd = @Cmd + N' AND ma_dvcs = ''' + @Ma_dvcs + ''''

IF RTRIM(@Loc) = '2'
SET @Cmd = @Cmd + N' AND (stt_ctgs = '''' OR stt_ctgs IS NULL)'
ELSE
IF RTRIM(@Loc) = '3'
SET @Cmd = @Cmd + N' AND stt_ctgs != '''''

IF RTRIM(@No_co) = '1'
SET @Cmd = @Cmd + N' AND ABS(ps_no) + ABS(ps_no_nt) > 0'
ELSE
IF RTRIM(@No_co) = '2'
SET @Cmd = @Cmd + N' AND ABS(ps_co) + ABS(ps_co_nt) > 0'
PRINT @Cmd
EXEC sp_executesql @Cmd

--Update Ä‘á»‹nh khoáº£n Ä‘áº£o
SET @Cmd = N'UPDATE ct00 SET stt_ctgs=''' + @Stt_ctgs + '''' +
', ngay_lo = ''' + CONVERT(char(8), @Ngay_lo, 112) + '''' +
', so_lo=''' + @So_lo + ''''
SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
IF RTRIM(@Tk) != ''
SET @Cmd = @Cmd + N' AND tk_du LIKE ''' + @Tk + '%'''
IF RTRIM(@Tk_du) != ''
SET @Cmd = @Cmd + N' AND (tk LIKE ''' + REPLACE(REPLACE(@Tk_du, ' ', ''), ',', '%'' OR tk LIKE ''') + '%'')'
IF RTRIM(@Ma_ct_gs) != ''
SET @Cmd = @Cmd + N' AND ma_ct IN (''' + REPLACE(REPLACE(@Ma_ct_gs, ' ', ''), ',', ''',''') + ''')'

IF RTRIM(@Ma_bpht) != ''
SET @Cmd = @Cmd + N' AND ma_bpht = ''' + @Ma_bpht + ''''
IF RTRIM(@Ma_vv) != ''
SET @Cmd = @Cmd + N' AND ma_vv = ''' + @Ma_vv + ''''
IF RTRIM(@Ma_dvcs) != ''
SET @Cmd = @Cmd + N' AND ma_dvcs = ''' + @Ma_dvcs + ''''

IF RTRIM(@Loc) = '2'
SET @Cmd = @Cmd + N' AND (stt_ctgs = '''' OR stt_ctgs IS NULL)'
ELSE
IF RTRIM(@Loc) = '3'
SET @Cmd = @Cmd + N' AND stt_ctgs != '''''

IF RTRIM(@No_co) = '1'
SET @Cmd = @Cmd + N' AND ABS(ps_co) + ABS(ps_co_nt) > 0'
ELSE
IF RTRIM(@No_co) = '2'
SET @Cmd = @Cmd + N' AND ABS(ps_no) + ABS(ps_no_nt) > 0'
PRINT @Cmd
EXEC sp_executesql @Cmd

--TĂ­nh chá»‰ tiĂªu káº¿ tiáº¿p
SET @No = @No + 1
END
SELECT * FROM #CtgsTmp
END





--------------------- Update amount ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];5
@Entries VARCHAR(8000)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
DECLARE @Cmd NVARCHAR(4000)

SET @Cmd = N'WITH Total' + CHAR(13) +
'	AS' + CHAR(13) +
'	(' + CHAR(13) +
'		SELECT stt_ctgs, SUM(ps_no + ps_co)/2 tien, SUM(ps_no_nt + ps_co_nt)/2 tien_nt' + CHAR(13) +
'		FROM ct00' + CHAR(13) +
--'		WHERE stt_ctgs IN (''' + @Entries + ''')' + CHAR(13) +
'		GROUP BY stt_ctgs' + CHAR(13) +
'	)' + CHAR(13) +
'	UPDATE ctgs SET tien = ISNULL(b.tien, 0),' + CHAR(13) +
'		tien_nt = ISNULL(b.tien_nt, 0)' + CHAR(13) +
'		FROM ctgs a LEFT JOIN Total b ON a.stt_ctgs = b.stt_ctgs' + CHAR(13)
PRINT @Cmd
EXEC sp_executesql @Cmd
END







--------------------- Delete (Ctrl+F8) ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];8
@Entries VARCHAR(8000)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
DECLARE @Cmd NVARCHAR(4000)
SET @Cmd = N'UPDATE ct00 SET ngay_lo = NULL, so_lo = '''', stt_ctgs = '''' WHERE stt_ctgs IN (''' + @Entries + ''')'
PRINT @Cmd
EXEC sp_executesql @Cmd

SET @Cmd = N'UPDATE ctgs SET tien = 0, tien_nt = 0 WHERE stt_ctgs IN (''' + @Entries + ''')'

EXEC sp_executesql @Cmd
END



















--------------------- Get data for create ctgs ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];10
@Entries VARCHAR(8000)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
DECLARE @Dien_giai udt_ten_dien_giai,@Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm,
@No_co udt_para_ma_dm,
@Tien udt_tien,@Tien_nt udt_tien_nt,
@Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct,
@Stt udt_para_ma_dm, @Stt_ctgs udt_para_ma_dm,
@Ma_ct_gs udt_para_ma_dm,@Loai udt_para_ma_dm,
@Ngay_ctgs1 udt_ngay_ct,@Ngay_ctgs2 udt_ngay_ct,
@Uu_tien NUMERIC(3), @So_tu_dong NUMERIC(1),
@Ma_bpht udt_para_ma_dm,@Ma_vv udt_para_ma_dm,@Ma_dvcs udt_para_ma_dm,
@Loc udt_para_ma_dm

DECLARE @Cmd NVARCHAR(4000)
DECLARE @Ma_nt0 udt_ma_nt
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
SELECT @Stt_ctgs = RTRIM(stt_ctgs),
@Ngay_ct1 = ngay_ct1, @Ngay_ct2 = ngay_ct2,
@Ma_ct_gs = RTRIM(ma_ct_gs),
@Tk = RTRIM(tk), @Tk_du = RTRIM(tk_du),
@Ma_vv = RTRIM(ma_vv), @Ma_dvcs = RTRIM(ma_dvcs), @Ma_bpht = RTRIM(ma_bpht),
@No_co = no_co,
@Loc = loc
FROM ctgs
WHERE stt_ctgs = @Entries


SET @Cmd = N'SELECT CAST(0 AS BIT) tag, id,' +
'	stt_rec, stt_rec0, ngay_ct, ngay_lo, so_lo,' +
'	ct00.so_ct, ct00.ma_ct,' +
'   CASE WHEN RTRIM(ct00.ma_nt) = ''' + @Ma_nt0+ ''' THEN '''' ELSE ct00.ma_nt END AS ma_nt,' +
'	ma_kh, ma_vv, ma_dvcs, ma_bpht, tk, tk_du,' +
'	dien_giai, nh_dk, ma_phi,' +
'   CASE WHEN RTRIM(ct00.ma_nt) = ''' + @Ma_nt0 + ''' THEN null ELSE ty_gia END AS ty_gia,' +
'	ps_no, ps_co, ps_no_nt, ps_co_nt, ' +
'	dmct.ma_ct_in AS ma_ct0' +
' FROM ct00  LEFT JOIN dmct ON ct00.ma_ct = dmct.ma_ct'
SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
IF RTRIM(@Tk) != ''
SET @Cmd = @Cmd + N' AND tk LIKE ''' + @Tk + '%'''
IF RTRIM(@Tk_du) != ''
SET @Cmd = @Cmd + N' AND (tk_du LIKE ''' + REPLACE(REPLACE(@Tk_du, ' ', ''), ',', '%'' OR tk_du LIKE ''') + '%'')'
IF RTRIM(@Ma_ct_gs) != ''
SET @Cmd = @Cmd + N' AND ct00.ma_ct IN (''' + REPLACE(REPLACE(@Ma_ct_gs, ' ', ''), ',', ''',''') + ''')'

IF RTRIM(@Ma_bpht) != ''
SET @Cmd = @Cmd + N' AND ma_bpht = ''' + @Ma_bpht + ''''
IF RTRIM(@Ma_vv) != ''
SET @Cmd = @Cmd + N' AND ma_vv = ''' + @Ma_vv + ''''
IF RTRIM(@Ma_dvcs) != ''
SET @Cmd = @Cmd + N' AND ma_dvcs = ''' + @Ma_dvcs + ''''

IF RTRIM(@Loc) = '1'
SET @Cmd = @Cmd + N' AND (stt_ctgs = '''' OR stt_ctgs IS NULL)'
ELSE
IF RTRIM(@Loc) = '2'
SET @Cmd = @Cmd + N' AND stt_ctgs != '''''

IF RTRIM(@No_co) = '1'
SET @Cmd = @Cmd + N' AND ABS(ps_no) + ABS(ps_no_nt) > 0'
ELSE
IF RTRIM(@No_co) = '2'
SET @Cmd = @Cmd + N' AND ABS(ps_co) + ABS(ps_co_nt) > 0'
SET @Cmd = @Cmd + N' ORDER BY ngay_ct, so_ct, nh_dk, ABS(ps_co)'

PRINT @Cmd
EXEC sp_executesql @Cmd
END








--------------------- Get total amount from ct00 ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];11
@Entries VARCHAR(8000)

AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
SELECT SUM(ps_no + ps_co)/2 tien, SUM(ps_no_nt + ps_co_nt)/2 tien_nt
FROM ct00
WHERE stt_ctgs = @Entries

END







--------------------- Update total amount to ctgs ---------------------------










GO
 CREATE PROCEDURE [dbo].[Glgsdkct];12
@Entries VARCHAR(8000)

AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
DECLARE @Tien udt_tien,@Tien_nt udt_tien_nt

SELECT ps_no AS tien, ps_no_nt AS tien_nt
INTO #tmp
FROM ct00 WHERE 1=0


INSERT INTO #tmp
SELECT SUM(ps_no + ps_co)/2, SUM(ps_no_nt + ps_co_nt)/2
FROM ct00
WHERE stt_ctgs = @Entries

SELECT @Tien = ISNULL(tien,0), @Tien_nt = ISNULL(tien_nt,0) FROM #tmp

--SET @Tien = ISNULL(@Tien, 0)
--SET @Tien_nt = ISNULL(@Tien_nt, 0)

UPDATE ctgs SET tien = @Tien, tien_nt = @Tien_nt
WHERE stt_ctgs = @Entries
END
