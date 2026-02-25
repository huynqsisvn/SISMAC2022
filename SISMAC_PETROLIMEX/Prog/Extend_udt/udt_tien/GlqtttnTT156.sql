IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GlqtttnTT156' AND type = 'P')
 DROP PROCEDURE [GlqtttnTT156]

GO
 CREATE PROCEDURE [dbo].[GlqtttnTT156]
@Period1 udt_nam,
@Year1 int,
@Period2 udt_nam,
@Year2 int,
@Ma_dvcs udt_para_ma_dm,
@Mau udt_para_ma_dm,
@Advance VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN

	if dbo.trim(@Advance)= '' 
		SET @Advance = '1=1'    

	SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, nam, thu_tu, stt, ma_so1, ma_so, chi_tieu, chi_tieu2, tien, tien_nt, in_ck, bold, tk_no, tk_co, cach_tinh, kind, script1, script2, cell01, cell02, type01, type02 
	INTO #tmpGlqtttnTT156
	FROM dmmaubcct
	WHERE mau_bc = @Mau

	EXEC [dbo].[GlqtttnTT156];2 @Period1, @Year1, @Period2, @Year2,@Ma_dvcs,@Advance

	DECLARE @size NUMERIC(16)
	SET @size = dbo.FSize('dmmaubcct', 'thu_tu')

	SELECT CAST(0 AS BIT) AS tag, recno, nam, thu_tu, stt, ma_so1, ma_so, chi_tieu, chi_tieu2, tien, tien_nt, in_ck, bold, tk_no, tk_co, cach_tinh, kind, script1, script2, cell01, cell02, type01, type02 
	from #tmpGlqtttnTT156
	order by stt, ma_so --dbo.PadL(dbo.Trim(thu_tu), @size, ' ')
END




GO
 CREATE PROCEDURE [dbo].[GlqtttnTT156];2 --Calculate
@Period1 udt_nam,
@Year1 int,
@Period2 udt_nam,
@Year2 int,
@Ma_dvcs udt_para_ma_dm,
@Advance VARCHAR(8000)
AS
BEGIN

     --insert into b values(@Code,@CurrentOperator,@tien,@Thue)

	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	--SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
	--SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year2, @Period2)
	--SET @Ngay_ct2 =  DATEADD(day, -1, DATEADD(month, 1, @Ngay_ct2))
	SELECT @Ngay_ct1 = CAST( CAST(@Year1 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period1 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME),
			@Ngay_ct2 = DATEADD(day, -1, DATEADD(month, 1, CAST( CAST(@Year2 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period2 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME)))
			
			
	DECLARE @Cmd NVARCHAR(4000)

	DECLARE @Rec INT, @Count INT
	DECLARE @Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,
		@Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,@No udt_para_ma_dm

	DECLARE @tien udt_tien,@tien_nt udt_tien_nt

	SELECT @Rec = 1, @Count = MAX(RecNo) FROM #tmpGlqtttnTT156

	--PRINT 'Begin call sd, ps'
	
	WHILE @Rec <= @Count
	BEGIN
		SELECT @Tk_no = dbo.trim(tk_no), @Tk_co = dbo.trim(tk_co),
			@Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@tien = tien, @tien_nt = tien_nt
		FROM #tmpGlqtttnTT156
		WHERE RecNo = @Rec



		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

		IF LEN(@Ma_so) = 0 OR LEN(@Cach_tinh) > 0 OR (@Tk_no = '' AND @Tk_co = '')
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE --TÃ­nh theo cÃ´ng thá»©c
		END
		
		SELECT @Tien = 0, @Tien_nt = 0
		
		SELECT @tien = SUM(ps_no + ps_co), @tien_nt = SUM(Ps_no_nt + ps_co_nt)
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND (ma_dvcs LIKE @ma_dvcs + '%')
		AND (LEN(@Tk_no) = 0 OR (ps_no != 0 AND dbo.InList(tk, @Tk_no, ',') = 1))
		AND (LEN(@Tk_co) = 0 OR (ps_no != 0 AND dbo.InList(tk_du, @Tk_co, ',') = 1));
		
		----#BRW#
		--SELECT @ngay_ct1 ngay_ct1, @Ngay_ct2 ngay_ct2, @Ma_dvcs ma_dvcs, @Tk_no tk_no, @Tk_co tk_co
		
		
		UPDATE #tmpGlqtttnTT156 SET tien = @Tien, tien_nt = @Tien_nt
			WHERE RecNo = @Rec	
			
		SET @Rec = @Rec + 1
	END
	UPDATE #tmpGlqtttnTT156 SET tien = ISNULL(tien, 0), tien_nt = ISNULL(tien_nt, 0)


	SELECT @Rec = 1

	--PRINT 'Begin call ms'
	--select * from #tmpGlqtttnTT156
	WHILE @Rec <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #tmpGlqtttnTT156
		WHERE RecNo = @Rec

		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

		IF LEN(@Cach_tinh) = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE --TÃ­nh theo sd/ps
		END

		SELECT @tien = 0, @tien_nt = 0
		print @Rec
		EXEC dbo.GlqtttnTT156;3 @Rec, @Ma_so, @Cach_tinh,
		@tien OUTPUT, @tien_nt OUTPUT
		print 'end'
		SET @Rec = @Rec + 1
	END;


END




GO
 CREATE PROCEDURE [dbo].[GlqtttnTT156];3
@Rec INT,@Ma_so udt_para_ma_dm,
@Cach_tinh udt_cong_thuc,
@tien udt_tien OUTPUT,
@tien_nt udt_tien_nt OUTPUT

AS
BEGIN
DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'


DECLARE @No udt_para_ma_dm,@No1 udt_para_ma_dm
SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

DECLARE @Rec1 INT, 
        @Ma_so1 udt_para_ma_dm,
        @Cach_tinh1 udt_cong_thuc
DECLARE @tien1 udt_tien, 
        @tien_nt1 udt_tien_nt

SELECT @tien1 = 0, @tien_nt1 = 0

SELECT identity(int,1,1) as ID, items code, operator
INTO #CodeList
FROM dbo.formulasplit(@Cach_tinh, '+-')

DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
DECLARE @ID INT, @Count INT
SELECT @Count = MAX(ID) FROM #CodeList

DECLARE @IDmultiplication INT, @Countmultiplication INT, @Itemsmultiplication nvarchar(4000)
DECLARE @Tien1multiplication NUMERIC(16, 2), @Tien_nt1multiplication NUMERIC(16, 2)

SET @CurrentOperator = '+'

SET @ID = 1
WHILE @ID <= @Count    --Duyet toan tu va toan hang
BEGIN 
	SELECT @Code = LTRIM(RTRIM(code)), @Operator = LTRIM(RTRIM(operator))
	FROM #CodeList
	WHERE ID = @ID
	
	IF @Code LIKE '%*%'
	BEGIN
		SELECT * into #multiplication
		FROM dbo.SPLIT#2(@Code,'*')
		SELECT @Countmultiplication = COUNT(1),
				@IDmultiplication = 1
		FROM #multiplication
		SELECT @tien_nt1 = 1, @tien1 = 1
		WHILE @IDmultiplication <= @Countmultiplication
		BEGIN
			SELECT @Itemsmultiplication = REPLACE(REPLACE(items,'(',''),')','')
			FROM #multiplication
			WHERE row_index = @IDmultiplication
			
			SET @Ma_so1 = NULL
			SELECT @Ma_so1 = ma_so,
				@Tien1multiplication = isnull(tien,0), @Tien_nt1multiplication = isnull(tien_nt,0)
			FROM #tmpGlqtttnTT156
			WHERE RTRIM(ma_so) = @Itemsmultiplication

			IF @Ma_so1 IS NULL
			BEGIN
				SET @tien_nt1 = @tien_nt1 * CONVERT (decimal(16,2),@Itemsmultiplication) 
				SET @tien1 = @tien1 * CONVERT (decimal(16,2),@Itemsmultiplication)
			END
			ELSE
			BEGIN
				SET @tien_nt1 = @tien_nt1 * @Tien_nt1multiplication
				SET @tien1 = @tien1 * @Tien1multiplication
			END

			SET @IDmultiplication = @IDmultiplication + 1;
		END
		SET @Cach_tinh1 = ''
		DROP TABLE #multiplication
	END
	ELSE
	BEGIN
		SELECT @Rec1 = RecNo, @Ma_so1 = ma_so, @Cach_tinh1 = cach_tinh,
		@tien1 = isnull(tien,0), @tien_nt1 = isnull(tien_nt,0)
		FROM #tmpGlqtttnTT156
		WHERE RTRIM(ma_so) = @Code

		SET @No1 = LTRIM(STR(@Rec1))
		SET @No1 = REPLICATE('0', 3 - LEN(@No1)) + @No1
	END
	IF RTRIM(@Cach_tinh1) = ''
	BEGIN
		       
		IF @CurrentOperator = '+'
			SELECT @tien = @tien + @tien1,
			@tien_nt = @tien_nt + @tien_nt1
		ELSE	
			SELECT @tien = @tien - @tien1,
			@tien_nt = @tien_nt - @tien_nt1
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
		CONTINUE
	END

	SELECT @tien1 = 0, @tien_nt1 = 0
	EXEC dbo.GlqtttnTT156;3 @Rec1, @Ma_so1, @Cach_tinh1,
	                     @tien1 OUTPUT, @tien_nt1 OUTPUT

	IF @CurrentOperator = '+'
		SELECT @tien = @tien + @tien1,
		@tien_nt = @tien_nt + @tien_nt1
	ELSE
		SELECT @tien = @tien - @tien1,
		@tien_nt = @tien_nt - @tien_nt1
	SET @ID = @ID + 1
	SET @CurrentOperator = @Operator
END

SELECT @tien = ROUND(@tien, @Round), @tien_nt = ROUND(@tien_nt, @Round_nt)

UPDATE #tmpGlqtttnTT156 SET tien = ISNULL(@tien, 0), tien_nt = ISNULL(@tien_nt, 0)
WHERE RecNo = @Rec

END


