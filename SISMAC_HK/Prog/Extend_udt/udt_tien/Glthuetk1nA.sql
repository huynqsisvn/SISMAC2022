IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glthuetk1nA' AND type = 'P')
 DROP PROCEDURE [Glthuetk1nA]

GO
 CREATE PROCEDURE [dbo].[Glthuetk1nA]
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Advance VARCHAR(8000) = '',
@ReCall VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
SELECT ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, *
INTO #Glthuetk1nA
FROM CtThue1A
WHERE nam = @Year2 AND ky = @Period2

IF NOT EXISTS(SELECT TOP 1 1 FROM #Glthuetk1nA)
BEGIN
	INSERT INTO #Glthuetk1nA(RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02)
	SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02
	FROM dmmaubcct
	WHERE mau_bc = 'GLTHUEA'

	INSERT INTO CtThue1A(Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02)
	SELECT  Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02
	FROM #Glthuetk1nA
	EXEC [dbo].[Glthuetk1nA];2 @Period1, @Year1, @Period2, @Year2,@Advance, '*' --Calculate
END
ELSE
EXEC [dbo].[Glthuetk1nA];2 @Period1, @Year1, @Period2, @Year2,@Advance, @ReCall --Calculate

SELECT CAST(0 AS BIT) AS tag, recno, form, stt,
loai_ct, cach_tinh0, cach_tinh, chi_tieu, chi_tieu2, type, dbf,
ma_thue, thue_suat, tk_no, tk_co, ds, thue, ds_nt, thue_nt,
in_ck, bold, ids, iscal, auto, nam, ky,
ma_so, ma_so0,
CASE WHEN LEN(RTRIM(ma_so01)) = 0 THEN '' ELSE '[' + RTRIM(ma_so01) + ']' END AS ma_so01,
CASE WHEN LEN(RTRIM(ma_so02)) = 0 THEN '' ELSE '[' + RTRIM(ma_so02) + ']' END AS ma_so02,
script1, script2, cell01, cell02, type01, type02
from #glthuetk1na
order by stt
END














GO
 CREATE PROCEDURE [dbo].[Glthuetk1nA];2 --Calculate
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Advance VARCHAR(8000) = '',
@ReCall VARCHAR(8000) = ''
AS
BEGIN
IF @ReCall = ''
RETURN --No norm for calculate
PRINT 'Re call'

DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
SET @Ngay_ct2 = CONVERT(SMALLDATETIME, LTRIM(STR(@Year2)) + REPLICATE('0', 2 - LEN(LTRIM(STR(@Period2)))) + LTRIM(STR(@Period2)) + '01')
SET @Ngay_ct2 =  DATEADD(day, -1, DATEADD(month, 1, @Ngay_ct2))

DECLARE @Cmd NVARCHAR(4000)

--Láº¥y cáº¥u trÃºc cá»§a cdtk11
SELECT tk, du_no00 no_dk, du_co00 co_dk,
du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
INTO #dk
FROM cdtk11
WHERE 1 = 0

EXEC [dbo].GetSDTk 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

----#BRW#
--SELECT * FROM #dk ORDER BY tk

DECLARE @Rec INT, @Count INT
DECLARE @Loai_ct VARCHAR(50),@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,
@Dbf VARCHAR(50),@Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,@No VARCHAR(50),
@Ma_thue udt_para_ma_dm

DECLARE @Ds udt_tien,@Ds_nt udt_tien_nt,
@Thue udt_tien,@Thue_nt udt_tien_nt

SELECT @Rec = 1, @Count = MAX(RecNo) FROM #Glthuetk1nA

PRINT 'Begin call sd, ps'
WHILE @Rec <= @Count
BEGIN
SELECT @Loai_ct = RTRIM(loai_ct), @Tk_no = tk_no, @Tk_co = tk_co,
@Ma_Thue = RTRIM(ma_thue),
@Dbf = dbf, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
@Ds = Ds, @Ds_nt = Ds_nt,
@Thue = Thue, @Thue_nt = Thue_nt
FROM #Glthuetk1nA
WHERE RecNo = @Rec

SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

--PRINT '---------- Ma so:' + @Ma_so + ' / No:' + @No

IF LEN(@Ma_so) = 0 OR LEN(@Cach_tinh) > 0
BEGIN
SET @Rec = @Rec + 1
CONTINUE --TÃ­nh theo cÃ´ng thá»©c
END

PRINT '--##-- Cal ' + @No + ' OF ' + @ReCall
IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
BEGIN
SET @Rec = @Rec + 1
CONTINUE
END

IF @Loai_ct = 'SD'
BEGIN
PRINT '>>>>>>>>>SD'
PRINT N'Tk ná»£: ' + @Tk_no + N' / Tk cÃ³: ' + @Tk_co

IF LEN(@Tk_no) > 0 --Tk no
BEGIN

SELECT @Ds = SUM(no_dk - co_dk), @Ds_nt = SUM(no_dk_nt - co_dk_nt)
FROM #dk
WHERE dbo.InList(tk, @Tk_no, ',') = 1;

----#BRW#
--SELECT @Ds, @Ds_nt, @Thue, @Thue_nt
END
ELSE --Tk_co
BEGIN
SELECT @Ds = SUM(co_dk - no_dk), @Ds_nt = SUM(co_dk_nt - no_dk_nt)
FROM #dk
WHERE dbo.InList(tk, @Tk_co, ',') = 1;
END

SELECT @Thue = @Ds, @Thue_nt = @Ds_nt
END
ELSE
BEGIN
IF @Dbf  = 'CT00'
BEGIN
SELECT @Ds = SUM(ps_no + ps_co), @Ds_nt = SUM(Ps_no_nt + ps_co_nt)
FROM ct00
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND (LEN(@Tk_no) = 0 OR (ps_no != 0 AND dbo.InList(tk, @Tk_no, ',') = 1))
AND (LEN(@Tk_co) = 0 OR (ps_no != 0 AND dbo.InList(tk_du, @Tk_co, ',') = 1));
END
ELSE
IF @Dbf = 'CTGT20'
BEGIN
SELECT @Ds = SUM(t_tien2), @Ds_nt = SUM(t_tien_nt2),
@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
FROM ctgt20
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_thue_co, @Tk_co, ',') = 1)
AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_du, @Tk_no, ',') = 1);
END
ELSE
IF @Dbf = 'CTGT30'
BEGIN
SELECT @Ds = SUM(t_tien), @Ds_nt = SUM(t_tien_nt),
@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
FROM ctgt30
WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
AND ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_thue_no, @Tk_no, ',') = 1)
AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_du, @Tk_co, ',') = 1);
END
END
SELECT @Ds = ISNULL(@ds, 0), @Ds_nt = ISNULL(@ds_nt, 0),
@thue = ISNULL(@thue, 0), @thue_nt = ISNULL(@thue_nt, 0)
SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
@thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)

UPDATE #Glthuetk1nA SET ds = @Ds, ds_nt = @Ds_nt,
thue = @Thue, thue_nt = @Thue_nt
WHERE RecNo = @Rec

SET @Rec = @Rec + 1
END;
UPDATE #Glthuetk1nA SET ds = CASE WHEN ds < 0 THEN 0 ELSE ds END,
ds_nt = CASE WHEN ds_nt < 0 THEN 0 ELSE ds_nt END,
thue = CASE WHEN thue < 0 THEN 0 ELSE thue END,
thue_nt = CASE WHEN thue_nt < 0 THEN 0 ELSE thue_nt END
----#BRW#
--SELECT * FROM #Glthuetk1nA ORDER BY stt

SELECT @Rec = 1

PRINT 'Begin call ms'
WHILE @Rec <= @Count
BEGIN
SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
FROM #Glthuetk1nA
WHERE RecNo = @Rec

SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

PRINT @Ma_so + @No
IF LEN(@Cach_tinh) = 0
BEGIN
SET @Rec = @Rec + 1
CONTINUE --TÃ­nh theo sd/ps
END

PRINT '--$$-- Cal ' + @No + ' OF ' + @ReCall

IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
BEGIN
SET @Rec = @Rec + 1
CONTINUE
END

SELECT @Ds = 0, @Ds_nt = 0, @Thue = 0, @Thue_nt = 0
EXEC dbo.Glthuetk1nA;3 @Rec, @Ma_so, @Cach_tinh,
@Ds OUTPUT, @Ds_nt OUTPUT,
@Thue OUTPUT, @Thue_nt OUTPUT,
@ReCall


SET @Rec = @Rec + 1
END;

----#BRW#
--SELECT * FROM #Glthuetk1nA ORDER BY stt

UPDATE #Glthuetk1nA SET Ds = 0, Ds_nt = 0 WHERE Type = '1'
UPDATE #Glthuetk1nA SET Thue = 0, Thue_nt = 0 WHERE Type = '0'

--UPDATE #Glthuetk1nA SET Thue = 0 WHERE Thue < 0
--UPDATE #Glthuetk1nA SET Thue_nt = 0 WHERE Thue_nt < 0
UPDATE #Glthuetk1nA SET ds = CASE WHEN ds < 0 THEN 0 ELSE ds END,
ds_nt = CASE WHEN ds_nt < 0 THEN 0 ELSE ds_nt END,
thue = CASE WHEN thue < 0 THEN 0 ELSE thue END,
thue_nt = CASE WHEN thue_nt < 0 THEN 0 ELSE thue_nt END


PRINT 'Update'
UPDATE CtThue1A SET ds = t.ds, ds_nt = t.ds_nt,
thue = t.thue, thue_nt = t.thue_nt
FROM CtThue1A s JOIN #Glthuetk1nA t ON s.ma_so = t.ma_so
WHERE s.nam = @Year2 AND s.Ky = @Period2
END








-- ================= TÃ­nh cÃ¡c chá»‰ tiÃªu theo cÃ´ng thá»©c







GO
 CREATE PROCEDURE [dbo].[Glthuetk1nA];3
@Rec INT,@Ma_so udt_para_ma_dm,
@Cach_tinh udt_cong_thuc,
@Ds udt_tien OUTPUT,@Ds_nt udt_tien_nt OUTPUT, 
	@Thue udt_tien OUTPUT,@Thue_nt udt_tien_nt OUTPUT,
@ReCall VARCHAR(8000) = ''

AS
BEGIN

DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

DECLARE @No VARCHAR(50), @No1 VARCHAR(50)
SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

DECLARE @Rec1 INT,@Ma_so1 udt_para_ma_dm,
@Cach_tinh1 udt_cong_thuc
	DECLARE @Ds1 udt_tien,@Ds_nt1 udt_tien_nt, 
		@Thue1 udt_tien,@Thue_nt1 udt_tien_nt

SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0
SELECT IDENTITY(int ,1 ,1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cach_tinh, '+-')

DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
DECLARE @ID INT, @Count INT
SELECT @Count = MAX(ID) FROM #CodeList

--#MSG#
PRINT '==================== ' + RTRIM(@Cach_tinh) + ' ==========================='
--#MSG#
PRINT N'Chá»‰ tiÃªu:' + 'No: ' + STR(@Rec) + '/' + @Ma_so + ': '

--#MSG#
PRINT N'Sá»‘ phÃ©p toÃ¡n cá»™ng:' + STR(@Count)
SET @CurrentOperator = '+'

SET @ID = 1
WHILE @ID <= @Count
BEGIN
SELECT @Code = RTRIM(code), @Operator = operator
FROM #CodeList
WHERE ID = @ID


SELECT @Rec1 = RecNo, @Ma_so1 = ma_so, @Cach_tinh1 = cach_tinh,
@Ds1 = Ds, @Ds_nt1 = Ds_nt,
@Thue1 = Thue, @Thue_nt1 = Thue_nt
FROM #Glthuetk1nA
WHERE RTRIM(ma_so) = @Code
PRINT '*!*' + @Code + ': ' + STR(@Ds1) + '/' + STR(@Thue1)
--IF @Code = '111'
--	SELECT * FROM #Glthuetk1nA WHERE  ma_so = '111'

SET @No1 = LTRIM(STR(@Rec1))
SET @No1 = REPLICATE('0', 3 - LEN(@No1)) + @No1

IF RTRIM(@Cach_tinh1) = '' OR (@ReCall != '' AND dbo.InList(@No1, @ReCall, ',') = 0)
BEGIN
IF @CurrentOperator = '+'
SELECT @Ds = @Ds + @Ds1,
@Ds_nt = @Ds_nt + @Ds_nt1,
@Thue = @Thue + @Thue1,
@Thue_nt = @Thue_nt + @Thue_nt1
ELSE
SELECT @Ds = @Ds - @Ds1,
@Ds_nt = @Ds_nt - @Ds_nt1,
@Thue = @Thue - @Thue1,
@Thue_nt = @Thue_nt - @Thue_nt1

PRINT '$' + @Code + ': ' + STR(@Ds) + '/' + STR(@Thue)

--TÃ­nh chá»‰ tiÃªu káº¿ tiáº¿p
SET @ID = @ID + 1
SET @CurrentOperator = @Operator
CONTINUE
END

SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0

EXEC dbo.Glthuetk1nA;3 @Rec1, @Ma_so1, @Cach_tinh1,
@Ds1 OUTPUT, @Ds_nt1 OUTPUT,
@Thue1 OUTPUT, @Thue_nt1 OUTPUT,
@ReCall

IF @CurrentOperator = '+'
SELECT @Ds = @Ds + @Ds1,
@Ds_nt = @Ds_nt + @Ds_nt1,
@Thue = @Thue + @Thue1,
@Thue_nt = @Thue_nt + @Thue_nt1
ELSE
SELECT @Ds = @Ds - @Ds1,
@Ds_nt = @Ds_nt - @Ds_nt1,
@Thue = @Thue - @Thue1,
@Thue_nt = @Thue_nt - @Thue_nt1

PRINT '#' + @Code + ': ' + STR(@Ds1) + '/' + STR(@Thue1)

--TÃ­nh chá»‰ tiÃªu káº¿ tiáº¿p
SET @ID = @ID + 1
SET @CurrentOperator = @Operator
END

IF @Thue_nt < 0
SET @Thue_nt = 0
IF @Thue < 0
SET @Thue = 0

IF @ReCall = '*' OR dbo.InList(@No, @ReCall, ',') = 1
BEGIN
PRINT '---------------Update No/Ms_so: ' + @No + '/' + @Ma_so + ': ' + STR(@Ds) + '/' + STR(@Thue)
SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
@thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)

UPDATE #Glthuetk1nA SET Ds = @Ds, Ds_nt = @Ds_nt,
Thue = @Thue, Thue_nt = @Thue_nt
WHERE RecNo = @Rec
END
END

