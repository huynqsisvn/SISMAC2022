IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Zcglthuetk1TT156' AND type = 'P')
 DROP PROCEDURE [Zcglthuetk1TT156]

GO

CREATE PROCEDURE [dbo].[Zcglthuetk1TT156]
@Period1 int,
@Year1 int,
@Period2 int,
@Year2 int,
@Ma_dvcs udt_ma_dvcs ,
@Advance varchar(8000) = '',
@ReCall varchar(8000) = '*'
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN

--declare @startDate smalldatetime
--declare @endDate smalldatetime

--set @startDate = dbo.GetBOP(@Year1, @Period1);
--set @endDate = dbo.GetEOP(@Year2, @Period2);
       

if dbo.trim(@Advance)= '' 
	SET @Advance = '1=1'    
SET @Advance = @Advance + ' AND ma_dvcs like ''' + @Ma_dvcs + '%'''

-- EXEC [dbo].[Zcglthuetk1TT156] 8,2012,8,2012,'CTY','','0'

--delete from ZcCtthuetk1tt156
SELECT ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, *
INTO #tmpZcglthuetk1TT156
FROM ZcCtthuetk1tt156
WHERE nam = @Year2 AND ky = @Period2


IF NOT EXISTS(SELECT TOP 1 1 FROM #tmpZcglthuetk1TT156)
	BEGIN
		INSERT intO #tmpZcglthuetk1TT156(RecNo, Form, Stt, Ma_so0, Ma_so,Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, ma_thue, thue_suat, Tk_no, Tk_co, Ds, ds_05, Ds_nt, ds_nt05, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, ma_thue, thue_suat, Tk_no, Tk_co, Ds, ds_05, Ds_nt, ds_nt05, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms
		FROM dmmaubcct
		WHERE mau_bc = 'Zcglthuetk1TT156'

		INSERT intO ZcCtthuetk1tt156(Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, ma_thue, thue_suat, Tk_no, Tk_co, Ds, ds_05, Ds_nt, ds_nt05, In_ck, Bold, Ids, Iscal, Auto, Tag,ma_dvcs, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, ma_thue, thue_suat, Tk_no, Tk_co, Ds, ds_05, Ds_nt, ds_nt05, In_ck, Bold, Ids, Iscal, Auto, Tag, @Ma_dvcs, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms
		FROM #tmpZcglthuetk1TT156
		EXEC [dbo].[Zcglthuetk1TT156];2 @Period1, @Year1, @Period2, @Year2,@Ma_dvcs,@Advance, '*' 
	END
ELSE
    EXEC [dbo].[Zcglthuetk1TT156];2 @Period1, @Year1, @Period2, @Year2, @Ma_dvcs,@Advance, @ReCall 

SELECT CAST(0 AS BIT) AS tag, recno, form, stt,
loai_ct, cach_tinh0, cach_tinh, chi_tieu, chi_tieu2, type, dbf,
ma_thue, thue_suat, tk_no, tk_co, ds, ds_05, ds_nt, ds_nt05,
in_ck, bold, ids, iscal, auto, nam, ky,
ma_so, ma_so0,
CASE WHEN LEN(RTRIM(ma_so01)) = 0 THEN '' ELSE '[' + RTRIM(ma_so01) + ']' END AS ma_so01,
CASE WHEN LEN(RTRIM(ma_so02)) = 0 THEN '' ELSE '[' + RTRIM(ma_so02) + ']' END AS ma_so02,
script1, script2, cell01, cell02, type01, type02, ma_ms
from #tmpZcglthuetk1TT156
order by stt

SELECT ma_so, ds, ds_05, ds + ds_05 as TC FROM #tmpZcglthuetk1TT156
	WHERE ma_so = '3'
END








GO






CREATE PROCEDURE [dbo].[Zcglthuetk1TT156];2 --Calculate
@Period1 int,
@Year1 int,
@Period2 int,
@Year2 int,
@Ma_dvcs udt_ma_dvcs ,
@Advance varchar(8000),
@ReCall varchar(8000) = ''
AS
BEGIN
	IF @ReCall = ''
	RETURN 	

	DECLARE @Round int, @Round_nt int
	SELECT @Round = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	--SET @Ngay_ct1 = dbo.GetBOP(@Year1, @Period1); --dbo.GetStartDateOfPeriod(@Year1, @Period1)
	--SET @Ngay_ct2 = dbo.GetEOP(@Year2, @Period2); --CONVERT(smalldatetime, LTRIM(STR(@Year2)) + REPLICATE('0', 2 - LEN(LTRIM(STR(@Period2)))) + LTRIM(STR(@Period2)) + '01')
	--SET @Ngay_ct2 =  DATEADD(day, -1, DATEADD(month, 1, @Ngay_ct2))
	SELECT @Ngay_ct1 = CAST( CAST(@Year1 as varchar(4)) +
					RIGHT('0' + CAST(@Period1 as varchar(2)), 2) +
					RIGHT('0' + CAST(1 as varchar(2)), 2) 
			AS DATETIME),
			@Ngay_ct2 = DATEADD(day, -1, DATEADD(month, 1, CAST( CAST(@Year2 as varchar(4)) +
					RIGHT('0' + CAST(@Period2 as varchar(2)), 2) +
					RIGHT('0' + CAST(1 as varchar(2)), 2) 
			AS DATETIME)))
	DECLARE @Cmd nvarchar(4000)

	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk,
	du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
	INTO #dk
	FROM cdtk11
	WHERE 1 = 0


	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @Advance, 'INSERT intO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	DECLARE @Rec int, @Count int,@type int
	DECLARE @Loai_ct varchar(50), @Tk_no udt_tk, @Tk_co udt_tk,
	@Dbf varchar(50), @Ma_so varchar(50), @Cach_tinh udt_cong_thuc, @No varchar(50),
	@ma_thue varchar(50), @Ma_ms varchar(50)

	DECLARE @Ds udt_tien, @Ds_nt udt_tien_nt,
	@ds_05 udt_tien, @ds_nt05 udt_tien_nt

	SELECT @Rec = 1, @Count = MAX(RecNo) FROM #tmpZcglthuetk1TT156	

	WHILE @Rec <= @Count
	BEGIN
		SELECT @Loai_ct = RTRIM(loai_ct), @Tk_no = tk_no, @Tk_co = tk_co,
		@ma_thue = RTRIM(ma_thue), @Ma_ms = RTRIM(ma_ms), 
		@Dbf = dbf, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
		@Ds = Ds, @Ds_nt = Ds_nt, @type = [type],
		@ds_05 = ds_05, @ds_nt05 = ds_nt05
		FROM #tmpZcglthuetk1TT156
		WHERE RecNo = @Rec



		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No
		--141016928
		IF LEN(@Ma_so) = 0 OR LEN(@Cach_tinh) > 0 OR @type = 2
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE 			
		END
		              
		IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE
		END
	   

		IF @Dbf = 'CTGT20'
				BEGIN
					SELECT @Ds = SUM(CASE WHEN ma_thue = '10' THEN t_tien2 ELSE 0 END), 
						@Ds_nt = SUM(CASE WHEN ma_thue = '10' THEN t_tien_nt2 ELSE 0 END),
						@Ds_05 = SUM(CASE WHEN ma_thue = '05' THEN t_tien2 ELSE 0 END), 
						@Ds_nt05 = SUM(CASE WHEN ma_thue = '05' THEN t_tien_nt2 ELSE 0 END)
					FROM ctgt20
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					 AND (ma_dvcs LIKE @ma_dvcs + '%')
					 AND  ma_thue = CASE WHEN @ma_thue = '' THEN ma_thue ELSE @ma_thue END
					 AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_thue_co, @Tk_co, ',') = 1)
					 AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_du, @Tk_no, ',') = 1);
					 
				
				END
				
			SELECT @Ds = ISNULL(@ds, 0), @Ds_nt = ISNULL(@ds_nt, 0),
			       @ds_05 = ISNULL(@ds_05, 0), @ds_nt05 = ISNULL(@ds_nt05, 0)
			SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
			       @ds_05 = ROUND(@ds_05, @Round), @ds_nt05 = ROUND(@ds_nt05, @Round_nt)

			UPDATE #tmpZcglthuetk1TT156 SET ds = @Ds, ds_nt = @Ds_nt,
			                             ds_05 = @ds_05, ds_nt05 = @ds_nt05
			WHERE RecNo = @Rec

			SET @Rec = @Rec + 1
		END;
	    

	SELECT @Rec = 1

	--PRint 'Begin call ms'
	WHILE @Rec <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #tmpZcglthuetk1TT156
		WHERE RecNo = @Rec

		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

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

		SELECT @Ds = 0, @Ds_nt = 0, @ds_05 = 0, @ds_nt05 = 0
		EXEC dbo.Zcglthuetk1TT156;3 @Rec, @Ma_so, @Cach_tinh,
		@Ds OUTPUT, @Ds_nt OUTPUT,
		@ds_05 OUTPUT, @ds_nt05 OUTPUT,
		@ReCall

		SET @Rec = @Rec + 1
	END;




	--UPDATE #tmpZcglthuetk1TT156 SET Ds = 0, Ds_nt = 0 WHERE Type in ('1','3','4')
	--UPDATE #tmpZcglthuetk1TT156 SET ds_05 = 0, ds_nt05 = 0 WHERE Type = '0'

	UPDATE #tmpZcglthuetk1TT156 set ds_05=(case when ds_05 < 0 then 0 else ds_05 end),ds_nt05=(case when ds_nt05 < 0 then 0 else ds_nt05 end) where Type='3'
	UPDATE #tmpZcglthuetk1TT156 set ds_05=(case when ds_05 > 0 then 0 else abs(ds_05) end),ds_nt05=(case when ds_nt05 > 0 then 0 else abs(ds_nt05) end) where Type='4'

	declare @ds_05610 float, @ds_05620 float,@ds_05640 float,@ds_05641 float
	set @ds_05610 = (select sum(isnull(ds_05,0)) from #tmpZcglthuetk1TT156 where ma_so='610')
	set @ds_05620 = (select sum(isnull(ds_05,0)) from #tmpZcglthuetk1TT156 where ma_so='620')
	set @ds_05640 = (select sum(isnull(ds_05,0)) from #tmpZcglthuetk1TT156 where ma_so='640')
	set @ds_05641 = (select sum(isnull(ds_05,0)) from #tmpZcglthuetk1TT156 where ma_so='641')

	update #tmpZcglthuetk1TT156 set ds_05 = @ds_05610-@ds_05620 where ma_so='630'
	update #tmpZcglthuetk1TT156 set ds_05 = @ds_05640-@ds_05641 where ma_so='642'
	update #tmpZcglthuetk1TT156 set ds_05 = 0,ds_nt05=0,ds=0,ds_nt=0 where ma_so01='' and ma_so02=''


	UPDATE ZcCtthuetk1tt156  SET ds = t.ds, ds_nt = t.ds_nt,
	                          ds_05 = t.ds_05, ds_nt05 = t.ds_nt05
	FROM ZcCtthuetk1tt156 s LEFT  JOIN #tmpZcglthuetk1TT156 t ON s.ma_so = t.ma_so
	WHERE s.nam = @Year2 AND s.Ky = @Period2
	
	


END








GO






CREATE PROCEDURE [dbo].[Zcglthuetk1TT156];3
@Rec int, @Ma_so varchar(50),
@Cach_tinh udt_cong_thuc,
@Ds udt_tien OUTPUT,
@Ds_nt udt_tien_nt OUTPUT, 
@ds_05 udt_tien OUTPUT,
@ds_nt05 udt_tien_nt OUTPUT,
@ReCall varchar(8000) = ''

AS
BEGIN
DECLARE @Round int, @Round_nt int
SELECT @Round = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'


DECLARE @No varchar(50), @No1 varchar(50)
SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

DECLARE @Rec1 int, 
        @Ma_so1 varchar(50),
        @Cach_tinh1 varchar(255)
DECLARE @Ds1 udt_tien, 
        @Ds_nt1 udt_tien_nt, 
		@ds_051 udt_tien, 
		@ds_nt051 udt_tien_nt

SELECT @Ds1 = 0, @Ds_nt1 = 0, @ds_051 = 0, @ds_nt051 = 0

SELECT identity(int,1,1) as ID, items code, operator
INTO #CodeList
FROM dbo.formulasplit(@Cach_tinh, '+*')

DECLARE @Code varchar(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
DECLARE @ID int, @Count int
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
	@ds_051 = isnull(ds_05,0), @ds_nt051 = isnull(ds_nt05,0)
	FROM #tmpZcglthuetk1TT156
	WHERE RTRIM(ma_so) = @Code

	SET @No1 = LTRIM(STR(@Rec1))
	SET @No1 = REPLICATE('0', 3 - LEN(@No1)) + @No1
	
	IF RTRIM(@Cach_tinh1) = '' OR (@ReCall != '' AND dbo.InList(@No1, @ReCall, ',') = 0)
	BEGIN
		       
		IF @CurrentOperator = '+'
			SELECT @Ds = @Ds + @Ds1,
			@Ds_nt = @Ds_nt + @Ds_nt1,
			@ds_05 = @ds_05 + @ds_051,
			@ds_nt05 = @ds_nt05 + @ds_nt051
		ELSE	
			SELECT @Ds = @Ds * @Ds1,
			@Ds_nt = @Ds_nt * @Ds_nt1,
			@ds_05 = @ds_05 * @ds_051,
			@ds_nt05 = @ds_nt05 * @ds_nt051	
			
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
		CONTINUE
	END

	SELECT @Ds1 = 0, @Ds_nt1 = 0, @ds_051 = 0, @ds_nt051 = 0
	EXEC dbo.Zcglthuetk1TT156;3 @Rec1, @Ma_so1, @Cach_tinh1,
	                     @Ds1 OUTPUT, @Ds_nt1 OUTPUT,
	                     @ds_051 OUTPUT, @ds_nt051 OUTPUT,
	                     @ReCall

	IF @CurrentOperator = '+'
		SELECT  @Ds = @Ds + @Ds1,
				@Ds_nt = @Ds_nt + @Ds_nt1,
				@ds_05 = @ds_05 + @ds_051,
				@ds_nt05 = @ds_nt05 + @ds_nt051
	ELSE
		SELECT  @Ds = @Ds * @Ds1,
				@Ds_nt = @Ds_nt * @Ds_nt1,
				@ds_05 = @ds_05 * @ds_051,
				@ds_nt05 = @ds_nt05 * @ds_nt051
				
	SET @ID = @ID + 1
	SET @CurrentOperator = @Operator
	END

  IF @ReCall = '*' OR dbo.InList(@No, @ReCall, ',') = 1
	BEGIN
		SELECT @Ds = ROUND(@ds/100, @Round), @Ds_nt = ROUND(@ds_nt/100, @Round_nt),
		@ds_05 = ROUND(@ds_05/100, @Round), @ds_nt05 = ROUND(@ds_nt05/100, @Round_nt)

		UPDATE #tmpZcglthuetk1TT156 SET Ds = @Ds, Ds_nt = @Ds_nt,
		ds_05 = @ds_05, ds_nt05 = @ds_nt05
		WHERE RecNo = @Rec
	END
END

