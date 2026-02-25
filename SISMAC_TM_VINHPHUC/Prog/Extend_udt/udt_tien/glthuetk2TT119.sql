IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'glthuetk2TT119' AND type = 'P')
 DROP PROCEDURE [glthuetk2TT119]

GO








 CREATE PROCEDURE [dbo].[glthuetk2TT119]
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Ma_dvcs udt_para_ma_dm,
@Advance VARCHAR(8000) = '',
@ReCall VARCHAR(8000) = '*'
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
--CREATE table Ctthuetk2tt28 CREATE column tk_co nvarchar(128)
if dbo.trim(@Advance)= '' 
	SET @Advance = '1=1'    
SET @Advance = @Advance + ' AND ma_dvcs like ''' + @Ma_dvcs + '%'''
-- EXEC [dbo].[glthuetk2TT28] 1,2013,1,2013,'CTY','','001,002,003,004,005,006,007,008,009,010,011,012'
--select * from Ctthuetk2tt28
--delete from Ctthuetk2tt119
SELECT ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, *
INTO #tmpglthuetk2TT119
FROM Ctthuetk2tt119
WHERE nam = @Year2 AND ky = @Period2
--select * from dmmaubcct WHERE mau_bc = 'GLTHUETK2TT28'
--select * from Ctthuetk2tt28
--delete Ctthuetk2tt28
IF NOT EXISTS(SELECT TOP 1 1 FROM #tmpglthuetk2TT119)
	BEGIN
		INSERT INTO #tmpglthuetk2TT119(RecNo, Form, Stt, Ma_so0, Ma_so,Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, RTRIM(LTRIM(ma_ms)) as ma_ms
		FROM dmmaubcct
		WHERE mau_bc = 'GLTHUETK2TT119'
		
		EXEC [dbo].[glthuetk2TT119];2 @Period1, @Year1, @Period2, @Year2, @Ma_dvcs,@Advance, @ReCall 
		
		INSERT INTO Ctthuetk2tt119(Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag,ma_dvcs, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Ma_dvcs, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, RTRIM(LTRIM(ma_ms)) as ma_ms
		FROM #tmpglthuetk2TT119
		EXEC [dbo].[glthuetk2TT119];2 @Period1, @Year1, @Period2, @Year2,@Ma_dvcs,@Advance, '*' 
	END
ELSE
BEGIN
		--http://forum.fast.com.vn/showthread.php?t=15367
		--IF @ReCall = ''
		--RETURN 	
		
		Delete #tmpglthuetk2TT119
		INSERT INTO #tmpglthuetk2TT119(RecNo, Form, Stt, Ma_so0, Ma_so,Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, RTRIM(LTRIM(ma_ms)) as ma_ms
		FROM dmmaubcct
		WHERE mau_bc = 'GLTHUETK2TT119'

		Update a set a.Form = b.Form, a.Stt = b.stt, a.Ma_so0 = b.Ma_so0, a.Ma_so = b.ma_so, a.Loai_ct = b.loai_ct, a.Cach_tinh0 = b.Cach_tinh0, a.Cach_tinh = b.Cach_tinh, a.Chi_tieu = b.Chi_tieu, a.Chi_tieu2 = b.Chi_tieu2, a.Type = b.Type, a.Dbf = b.Dbf, a.Ma_thue = b.Ma_thue, a.Thue_suat = b.Thue_suat, a.Tk_no = b.Tk_no, a.Tk_co = b.Tk_co,a.In_ck = b.In_ck
			, a.Bold = b.Bold, a.Ids = b.Ids, a.Iscal = b.Iscal, a.Auto = b.Auto, a.Tag = b.Tag,a.ma_dvcs = b.ma_dvcs, a.Nam = b.Nam, a.Ky = b.Ky, a.Ma_so01 = b.Ma_so01, a.Ma_so02 = b.Ma_so02, a.Script1 = b.Script1, a.Script2 = b.Script2, a.Cell01 = b.Cell01, a.Cell02 = b.Cell02, a.Type01 = b.Type01, a.Type02 = b.Type02, a.ma_ms = b.ma_ms
		from Ctthuetk2tt119 a, #tmpglthuetk2TT119 b
		where a.ma_so = b.ma_so and a.nam = b.nam and a.ky = b.ky	
		
		delete #tmpglthuetk2TT119
		INSERT INTO #tmpglthuetk2TT119(RecNo, Form, Stt, Ma_so0, Ma_so,Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, RTRIM(LTRIM(ma_ms)) as ma_ms
		FROM Ctthuetk2tt119
		WHERE nam = @Year2 AND ky = @Period2
		
		EXEC [dbo].[glthuetk2TT119];2 @Period1, @Year1, @Period2, @Year2, @Ma_dvcs,@Advance, @ReCall 

		
		
    
		
END

--update Ctthuetk2tt28 với table #tmpglthuetk2TT28 tai đây

--Update a set a.Form = b.Form, a.Stt = b.stt, a.Ma_so0 = b.Ma_so0, a.Ma_so = b.ma_so, a.Loai_ct = b.loai_ct, a.Cach_tinh0 = b.Cach_tinh0, a.Cach_tinh = b.Cach_tinh, a.Chi_tieu = b.Chi_tieu, a.Chi_tieu2 = b.Chi_tieu2, a.Type = b.Type, a.Dbf = b.Dbf, a.Ma_thue = b.Ma_thue, a.Thue_suat = b.Thue_suat, a.Tk_no = b.Tk_no, a.Tk_co = b.Tk_co, a.Ds = b.Ds, a.Thue = b.Thue, a.Ds_nt = b.Ds_nt, a.Thue_nt = b.Thue_nt, a.In_ck = b.In_ck
--		, a.Bold = b.Bold, a.Ids = b.Ids, a.Iscal = b.Iscal, a.Auto = b.Auto, a.Tag = b.Tag,a.ma_dvcs = b.ma_dvcs, a.Nam = b.Nam, a.Ky = b.Ky, a.Ma_so01 = b.Ma_so01, a.Ma_so02 = b.Ma_so02, a.Script1 = b.Script1, a.Script2 = b.Script2, a.Cell01 = b.Cell01, a.Cell02 = b.Cell02, a.Type01 = b.Type01, a.Type02 = b.Type02, a.ma_ms = b.ma_ms
--	from Ctthuetk2tt28 a, #tmpglthuetk2TT28 b
--	where a.ma_so = b.ma_so

SELECT CAST(0 AS BIT) AS tag, recno, form, stt,
loai_ct, cach_tinh0, cach_tinh, CAST(rtrim(chi_tieu) AS NVARCHAR(MAX)) as chi_tieu, rtrim(chi_tieu2) as chi_tieu2, type, dbf,
ma_thue, thue_suat, tk_no, tk_co, ds, thue, ds_nt, thue_nt,
in_ck, bold, ids, iscal, auto, nam, ky,
ma_so, ma_so0,
CASE WHEN LEN(RTRIM(ma_so01)) = 0 THEN '' ELSE '[' + RTRIM(ma_so01) + ']' END AS ma_so01,
CASE WHEN LEN(RTRIM(ma_so02)) = 0 THEN '' ELSE '[' + RTRIM(ma_so02) + ']' END AS ma_so02,
script1, script2, cell01, cell02, type01, type02, ma_ms
from #tmpglthuetk2TT119
order by stt
END







GO




 CREATE PROCEDURE [dbo].[glthuetk2TT119];2 --Calculate
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Ma_dvcs udt_para_ma_dm,
@Advance VARCHAR(8000),
@ReCall VARCHAR(8000) = ''
AS
BEGIN
	IF @ReCall = ''
	RETURN 	
---------1
print '******************************'
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	--SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
	--SET @Ngay_ct2 = CONVERT(SMALLDATETIME, LTRIM(STR(@Year2)) + REPLICATE('0', 2 - LEN(LTRIM(STR(@Period2)))) + LTRIM(STR(@Period2)) + '01')
	--SET @Ngay_ct2 =  DATEADD(day, -1, DATEADD(month, 1, @Ngay_ct2))
	--SET @Ngay_ct2 = dbo.GetEOP(@Year2, @Period2)
	SELECT @Ngay_ct1 = CAST( CAST(@Year1 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period1 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME),
			@Ngay_ct2 = DATEADD(day, -1, DATEADD(month, 1, CAST( CAST(@Year2 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period2 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME)))
	---
	print @ngay_ct1
	DECLARE @Cmd NVARCHAR(4000)

	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk,
	du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
	INTO #dk
	FROM cdtk11
	WHERE 1 = 0

	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	DECLARE @Rec INT, @Count INT
	DECLARE @Loai_ct VARCHAR(50),@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,
	@Dbf VARCHAR(50),@Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,@No VARCHAR(50),
	@Ma_thue udt_para_ma_dm,@Ma_ms udt_para_ma_dm

	DECLARE @Ds udt_tien,@Ds_nt udt_tien_nt,
	@Thue udt_tien,@Thue_nt udt_tien_nt

	SELECT @Rec = 1, @Count = MAX(RecNo) FROM #tmpglthuetk2TT119	
	WHILE @Rec <= @Count
	BEGIN
		SELECT @Loai_ct = RTRIM(loai_ct), @Tk_no = tk_no, @Tk_co = tk_co,
		@Ma_Thue = RTRIM(ma_thue), @Ma_ms = CASE LTRIM(RTRIM(ma_ms)) WHEN '' THEN null ELSE LTRIM(RTRIM(ma_ms)) END, 
		@Dbf = dbf, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
		@Ds = Ds, @Ds_nt = Ds_nt,
		@Thue = Thue, @Thue_nt = Thue_nt
		FROM #tmpglthuetk2TT119
		WHERE RecNo = @Rec



		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

		IF LEN(@Ma_so) = 0 OR LEN(@Cach_tinh) > 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE 			
		END
		              
		IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE
		END
---------2
print '******************************'
		IF @Loai_ct = 'SD'
		BEGIN

			IF LEN(@Tk_no) > 0 --Tk no	
					SELECT @Ds = SUM(no_dk - co_dk), @Ds_nt = SUM(no_dk_nt - co_dk_nt)
					FROM #dk
					WHERE dbo.InList(tk, @Tk_no, ',') = 1;	
			ELSE --Tk_co			
					SELECT @Ds = SUM(co_dk - no_dk), @Ds_nt = SUM(co_dk_nt - no_dk_nt)
					FROM #dk
					WHERE dbo.InList(tk, @Tk_co, ',') = 1;			
			SELECT @Thue = @Ds, @Thue_nt = @Ds_nt
		 END
	ELSE
		BEGIN
			IF @Dbf  = 'CT00'
				BEGIN
					SELECT @Ds = SUM(ps_no + ps_co), @Ds_nt = SUM(Ps_no_nt + ps_co_nt),
					@Thue = SUM(ps_no + ps_co), @Thue_nt = SUM(Ps_no_nt + ps_co_nt)
					FROM ct00					
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					AND (ma_dvcs LIKE @ma_dvcs + '%')
					AND (LEN(@Tk_no) = 0 OR (ps_no != 0 AND dbo.InList(tk, @Tk_no, ',') = 1))
					AND (LEN(@Tk_co) = 0 OR (ps_no != 0 AND dbo.InList(tk_du, @Tk_co, ',') = 1));
					--select * from ct00
					print @ds
				END
			ELSE
			IF @Dbf = 'CTGT20'
				BEGIN
					SELECT @Ds = SUM(t_tien2), @Ds_nt = SUM(t_tien_nt2),
					@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
					FROM ctgt20
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					 AND (ma_dvcs LIKE @ma_dvcs + '%')
					 AND  ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
					 AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_thue_co, @Tk_co, ',') = 1)
					 AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_du, @Tk_no, ',') = 1);
					 
---------3
print '******************************'			
				END
			ELSE
			   IF @Dbf = 'CTGT30'
				BEGIN
				PRINT '=========' + @Ma_ms  + '======'
					SELECT @Ds = SUM(t_tien), @Ds_nt = SUM(t_tien_nt),
					@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
					FROM v_ctgt30tt119
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					AND (ma_dvcs LIKE @ma_dvcs + '%')
					AND ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
					AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_thue_no, @Tk_no, ',') = 1)
					AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_du, @Tk_co, ',') = 1)
					AND (LEN(@Ma_ms) = 0 OR ((LEFT(@Ma_ms, 1) = '#' AND dbo.InList(LTRIM(RTRIM(ISNULL(ma_ms, ''))), SUBSTRING(@Ma_ms, 2, LEN(@Ma_ms) -1), ',') = 0))
					OR (LEFT(@Ma_ms, 1) != '#' AND dbo.InList(LTRIM(RTRIM(ISNULL(ma_ms, ''))),@Ma_ms, ',') = 1));
				END
			END
			SELECT @Ds = ISNULL(@ds, 0), @Ds_nt = ISNULL(@ds_nt, 0),
			       @thue = ISNULL(@thue, 0), @thue_nt = ISNULL(@thue_nt, 0)
			SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
			       @thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)
			
			UPDATE #tmpglthuetk2TT119 SET ds = @Ds, ds_nt = @Ds_nt,
			                             thue = @Thue, thue_nt = @Thue_nt
			--select '***********',* from 		#tmpglthuetk2TT28	                             
			WHERE RecNo = @Rec

			SET @Rec = @Rec + 1
		END;

		--UPDATE #tmpglthuetk2TT28 
		--SET ds = CASE WHEN ds < 0 THEN 0 ELSE ds END,
		--	ds_nt = CASE WHEN ds_nt < 0 THEN 0 ELSE ds_nt END,
		--	thue = CASE WHEN thue < 0 THEN 0 ELSE thue END,
		--	thue_nt = CASE WHEN thue_nt < 0 THEN 0 ELSE thue_nt END

	SELECT @Rec = 1

	--PRINT 'Begin call ms'
	WHILE @Rec <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #tmpglthuetk2TT119
		WHERE RecNo = @Rec

		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No
		
		--http://forum.fast.com.vn/showthread.php?t=15367
		--IF @No LIKE '001'
		--BEGIN
		--	DECLARE @thueKytruoc udt_tien,
		--		@thue_ntKytruoc udt_tien_nt
				
		--	SELECT @thueKytruoc = thue,
		--			@thue_ntKytruoc = thue_nt
		--	FROM Ctthuetk2tt119
		--	WHERE nam = CASE WHEN @Period1 = 1 THEN @Year1 - 1 ELSE @Year1 END  
		--		AND Ky = CASE WHEN @Period1 = 1 THEN 12 ELSE @Period1 - 1 END
		--		AND ma_so = '8' AND ma_dvcs = @Ma_dvcs
			
		--	update #tmpglthuetk2TT119 
		--	set thue = @thueKytruoc,
		--		thue_nt=@thue_ntKytruoc,
		--		ds=0,
		--		ds_nt=0 
		--	FROM #tmpglthuetk2TT119 a
		--	where ma_so='1'
		--END
		
		IF LEN(@Cach_tinh) = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE --TÃ­nh theo sd/ps
		END

		IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE
		END

		SELECT @Ds = 0, @Ds_nt = 0, @Thue = 0, @Thue_nt = 0
		EXEC dbo.glthuetk2TT119;3 @Rec, @Ma_so, @Cach_tinh,
		@Ds OUTPUT, @Ds_nt OUTPUT,
		@Thue OUTPUT, @Thue_nt OUTPUT,
		@ReCall

		SET @Rec = @Rec + 1
	END;

---------4
--SELECT '###########',* FROM #tmpglthuetk2TT28
	UPDATE #tmpglthuetk2TT119 SET Ds = 0, Ds_nt = 0 WHERE Type in ('1','3','4')
	UPDATE #tmpglthuetk2TT119 SET Thue = 0, Thue_nt = 0 WHERE Type = '0'

	UPDATE #tmpglthuetk2TT119 set thue=(case when Thue < 0 then 0 else thue end),thue_nt=(case when Thue_nt < 0 then 0 else thue_nt end) where Type='3'
	UPDATE #tmpglthuetk2TT119 set thue=(case when Thue > 0 then 0 else abs(thue) end),thue_nt=(case when Thue_nt > 0 then 0 else abs(thue_nt) end) where Type='4'

	--declare @thue610 float, @thue620 float,@thue640 float,@thue641 float
	--set @thue610 = (select sum(isnull(thue,0)) from #tmpglthuetk2TT28 where ma_so='610')
	--set @thue620 = (select sum(isnull(thue,0)) from #tmpglthuetk2TT28 where ma_so='620')
	--set @thue640 = (select sum(isnull(thue,0)) from #tmpglthuetk2TT28 where ma_so='640')
	--set @thue641 = (select sum(isnull(thue,0)) from #tmpglthuetk2TT28 where ma_so='641')

	--update #tmpglthuetk2TT28 set thue = @thue610-@thue620 where ma_so='630'
	--update #tmpglthuetk2TT28 set thue = @thue640-@thue641 where ma_so='642'
	update #tmpglthuetk2TT119 set thue = 0,thue_nt=0,ds=0,ds_nt=0 where ma_so01='' and ma_so02=''

	--select '##############',* from Ctthuetk2tt28
	UPDATE Ctthuetk2tt119  SET ds = t.ds, ds_nt = t.ds_nt,
	                          thue = t.thue, thue_nt = t.thue_nt
	FROM Ctthuetk2tt119 s LEFT  JOIN #tmpglthuetk2TT119 t ON s.ma_so = t.ma_so
	WHERE s.nam = @Year2 AND s.Ky = @Period2 and s.loai_ct <> '' and s.cach_tinh <> '' and s.dbf <> ''
	--select '##############',* from Ctthuetk2tt28

---------5
--SELECT '###########',* FROM #tmpglthuetk2TT28
END







GO




 CREATE PROCEDURE [dbo].[glthuetk2TT119];3
@Rec INT,@Ma_so udt_para_ma_dm,
@Cach_tinh udt_cong_thuc,
@Ds udt_tien OUTPUT,
@Ds_nt udt_tien_nt OUTPUT, 
@Thue udt_tien OUTPUT,
@Thue_nt udt_tien_nt OUTPUT,
@ReCall VARCHAR(8000) = ''

AS
BEGIN
DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'


DECLARE @No VARCHAR(50), @No1 VARCHAR(50)
SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

DECLARE @Rec1 INT, 
        @Ma_so1 udt_para_ma_dm,
        @Cach_tinh1 udt_cong_thuc
DECLARE @Ds1 udt_tien, 
        @Ds_nt1 udt_tien_nt, 
		@Thue1 udt_tien, 
		@Thue_nt1 udt_tien_nt

SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0

SELECT identity(int,1,1) as ID, items code, operator
INTO #CodeList
FROM dbo.formulasplit(@Cach_tinh, '+-')

DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
DECLARE @ID INT, @Count INT
SELECT @Count = MAX(ID) FROM #CodeList

SET @CurrentOperator = '+'

SET @ID = 1
WHILE @ID <= @Count    --Duyet toan tu va toan hang
BEGIN 
	SELECT @Code = LTRIM(RTRIM(code)), @Operator = LTRIM(RTRIM(operator))
	FROM #CodeList
	WHERE ID = @ID

	SELECT @Rec1 = RecNo, @Ma_so1 = ma_so, @Cach_tinh1 = cach_tinh,
	@Ds1 = isnull(Ds,0), @Ds_nt1 = isnull(Ds_nt,0),
	@Thue1 = isnull(Thue,0), @Thue_nt1 = isnull(Thue_nt,0)
	FROM #tmpglthuetk2TT119
	WHERE RTRIM(ma_so) = @Code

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
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
		CONTINUE
	END

	SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0
	EXEC dbo.glthuetk2TT119;3 @Rec1, @Ma_so1, @Cach_tinh1,
	                     @Ds1 OUTPUT, @Ds_nt1 OUTPUT,
	                     @Thue1 OUTPUT, @Thue_nt1 OUTPUT,
	                     @ReCall

	IF @CurrentOperator = '+'
		SELECT  @Ds = @Ds + @Ds1,
				@Ds_nt = @Ds_nt + @Ds_nt1,
				@Thue = @Thue + @Thue1,
				@Thue_nt = @Thue_nt + @Thue_nt1
	ELSE
		SELECT  @Ds = @Ds - @Ds1,
				@Ds_nt = @Ds_nt - @Ds_nt1,
				@Thue = @Thue - @Thue1,
				@Thue_nt = @Thue_nt - @Thue_nt1
	SET @ID = @ID + 1
	SET @CurrentOperator = @Operator
END

  IF @ReCall = '*' OR dbo.InList(@No, @ReCall, ',') = 1
	BEGIN
		SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
		@thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)

		UPDATE #tmpglthuetk2TT119 SET Ds = @Ds, Ds_nt = @Ds_nt,
		Thue = @Thue, Thue_nt = @Thue_nt
		WHERE RecNo = @Rec
	END
END
