IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSD1B' AND type = 'P')
 DROP PROCEDURE [GLSD1B]

GO
 CREATE PROCEDURE [dbo].[GLSD1B]
	@Ngay as udt_ngay_ct,
	@Tk as udt_para_ma_dm = '',
	@Ma_dvcs as udt_para_ma_dm = '',
	@Nt as int
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
	Declare	@Condition as varchar(8000)
	
	PRINT 'I am here'

	--Tạo table tạm cho CDKH11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #cktkkh
		FROM cdkh 
		WHERE 1 = 0
		
	--Tạo table tạm cho CDTK11
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, du_no1, du_co1, du_no_nt1, du_co_nt1
		INTO #cktktk
		FROM cdtk 
		WHERE 1 = 0
			
	--Tạo table tạm cho CDTK11
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, du_no1, du_co1, du_no_nt1, du_co_nt1
		INTO #cktk
		FROM #cktktk 
		WHERE 1 = 0


	SELECT IDENTITY(int, 1, 1) stt, udt_tk as tk, udt_tien as du_no00, udt_tien as du_co00, 
			udt_tien_nt as du_no_nt00, udt_tien_nt as du_co_nt00
		INTO #tmp1
		FROM udt
	SELECT udt_tien as du_no00, udt_tien as du_co00, 
			udt_tien_nt as du_no_nt00, udt_tien_nt as du_co_nt00
		INTO #tmp2
		FROM udt
	
	
	if @Tk <> ''
	Begin
		Select @Condition = ' 1=1 ' + ' and tk like ''' + @Tk + ''' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		EXEC dbo.GetSDKH 0, @Ngay, @Condition, 'INSERT INTO #cktkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
		
		Insert Into #cktk(tk , du_no00, du_co00, du_no_nt00, du_co_nt00 ) Select tk , sum(du_no00) as du_no00, sum(du_co00) as du_co00, sum(du_no_nt00) as du_no_nt00, sum(du_co_nt00) as du_co_nt00 
		From #cktkkh
		Group By tk

		
		--Can tru neu khong phai la tk cong no
		UPDATE #cktk
		SET du_no00 = du_no00 - du_no00,
		du_no_nt00 = du_no_nt00 - du_co_nt00
		From dmtk where #cktk.tk = dmtk.tk and dmtk.tk_cn <> 1

		UPDATE #cktk
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
		From dmtk where #cktk.tk = dmtk.tk and dmtk.tk_cn <> 1
		
		EXEC dbo.GetSDTK 0, @Ngay, @Condition, 'INSERT INTO #cktktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
		
		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk, du_no00, du_co00, du_no_nt00, du_co_nt00
					From #cktktk
					Where tk not in (Select tk From #cktk)

		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk,0,0,0,0 From dmtk Where tk not in (Select tk From #cktk) and  tk like + @Tk
		
	End 
	Else
	Begin
		Select @Condition = ' 1=1  AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
		EXEC dbo.GetSDKH 0, @Ngay, @Condition, 'INSERT INTO #cktkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk , sum(du_no00) as du_no00, sum(du_co00) as du_co00, sum(du_no_nt00) as du_no_nt00, sum(du_co_nt00) as du_co_nt00 
		From #cktkkh
		Group By tk
	
		UPDATE #cktk
		SET du_no00 = du_no00 - du_co00,
		du_no_nt00 = du_no_nt00 - du_co_nt00
		From dmtk where #cktk.tk = dmtk.tk and dmtk.tk_cn <> 1

		UPDATE #cktk
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
		From dmtk where #cktk.tk = dmtk.tk and dmtk.tk_cn <> 1
		
		
		EXEC dbo.GetSDTK 0, @Ngay, @Condition, 'INSERT INTO #cktktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
		
		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk, du_no00, du_co00, du_no_nt00, du_co_nt00
					From #cktktk
					Where tk not in (Select tk From #cktk)

		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk,0,0,0,0 From dmtk Where tk not in (Select tk From #cktk)
	End 


	Delete #cktk where tk = '' or tk is null

	Select c.*, d.bac_tk 
	Into #cktk_bactk 
	From #cktk c left join dmtk d on c.tk = d.tk 
	order by c.tk;
	
	--select '#cktk_bactk',* from #cktk_bactk order by tk;
	
	with CTE
	AS
	(	
		SELECT a.tk as tk, SUM(ISNULL(b.du_no00,0)) as du_no00,
			SUM(ISNULL(b.du_co00,0)) as du_co00,
			SUM(ISNULL(b.du_no_nt00,0)) as du_no_nt00,
			SUM(ISNULL(b.du_co_nt00,0)) as du_co_nt00
		FROM #cktk_bactk a INNER JOIN  #cktk_bactk b
			ON b.tk LIKE rtrim(a.tk) + '%'
		GROUP BY a.tk
	)
	UPDATE a
	SET du_no00 = b.du_no00,
		du_co00 = b.du_co00,
		du_no_nt00 = b.du_no_nt00,
		du_co_nt00 = b.du_co_nt00
	FROM #cktk_bactk a INNER JOIN CTE b
		ON a.tk = b.tk
	
	
	DELETE #cktk_bactk WHERE ISNULL(du_no00, 0) = 0 AND ISNULL(du_no_nt00, 0) = 0 AND ISNULL(du_co00, 0) = 0 
		AND ISNULL(du_co_nt00, 0) = 0
	
	IF @Nt = 1
	BEGIN

		DECLARE @Ma_nt0 udt_ma_nt
		
		SELECT TOP 1 @Ma_nt0 = LTRIM(Value)
			FROM options 
			WHERE RTRIM(name) = 'M_MA_NT0'	
				
		DELETE a
			FROM #cktk_bactk a JOIN dmtk b ON a.tk = b.tk 
			WHERE b.ma_nt = @Ma_nt0
	END
		
	Select Case When b.loai_tk != 1 OR b.bac_tk = 1 
		        Then 1
		        Else 0
		   End as bold
	  ,b.tk, b.ten_tk, b.ten_tk2, b.ma_nt, a.du_no00 as du_no, a.du_no_nt00 as du_no_nt, 
	  a.du_co00 as du_co, a.du_co_nt00 as du_co_nt
	From #cktk_bactk a, 
	dmtk b Where a.tk = b.tk order by a.tk
	
	Select * Into #TongCong 
	From #cktk_bactk 
	Where bac_tk = (select min(bac_tk) From #cktk_bactk)
	Order by bac_tk, tk ASC
	
	Select sum(du_no00) as du_no, sum(du_co00) as du_co, sum(du_no_nt00) as du_no_nt, sum(du_co_nt00) as du_co_nt
	From #TongCong
	
END





