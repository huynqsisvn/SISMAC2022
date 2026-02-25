IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSD2' AND type = 'P')
 DROP PROCEDURE [GLSD2]

GO
--exec [GLSD2] '20141001','%','%'
 CREATE PROCEDURE [dbo].[GLSD2]
	@Ngay as udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Tk as udt_para_ma_dm = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
	Declare	@Condition as varchar(8000)
	
	SET @Tk = Replace(@Tk, '''', '''''')
	--Tạo table tạm cho CDKH11
	SELECT ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #cktkkh
		FROM cdkh 
		WHERE 1 = 0
		
	--Tạo table tạm cho CDTK11
	SELECT tk, du_no00, du_co00, du_no_nt00, du_co_nt00, du_no1, du_co1, du_no_nt1, du_co_nt1
		INTO #cktktk
		FROM cdtk 
		WHERE 1 = 0
			
	--Tạo table tạm cho CDTK11
	SELECT tk, du_no00, du_co00, du_no_nt00, du_co_nt00, du_no1, du_co1, du_no_nt1, du_co_nt1
		INTO #cktk
		FROM #cktktk 
		WHERE 1 = 0

	--Tao cau truc #tmp1: luu so du cua tk co bac = bac - 1
	select identity(int,1,1) as stt, udt_tk as tk,
		udt_tien as du_no00,
		udt_tien as du_co00,
		udt_tien_nt as du_no_nt00,
		udt_tien_nt as du_co_nt00
		INTO #tmp1
	FROM udt
	WHERE 1 = 0
	
	select udt_tien as du_no00,
		udt_tien as du_co00,
		udt_tien_nt as du_no_nt00,
		udt_tien_nt as du_co_nt00
		INTO #tmp2
	FROM udt
	WHERE 1 = 0
	--CREATE TABLE #tmp1(stt int identity(1,1), tk VARCHAR(50),
	--		du_no00 NUMERIC(16, 2), du_co00 NUMERIC(16, 2),
	--		du_no_nt00 NUMERIC(16, 2), du_co_nt00 NUMERIC(16, 2))
	--Tao cau truc #tmp2: luu so du cua tk co bac = bac
	--CREATE TABLE #tmp2(
	--		du_no00 NUMERIC(16, 2), du_co00 NUMERIC(16, 2), 
	--		du_no_nt00 NUMERIC(16, 2), du_co_nt00 NUMERIC(16, 2))
	
	if @Tk <> ''
	Begin
		Select @Condition = ' 1=1 ' + ' and tk like ''' + @Tk + ''' and ma_dvcs LIKE '''+@Ma_dvcs+'%'''
		--print '@Condition = '
		--print @Condition 
		--Goi store GetSDKH
		EXEC dbo.GetSDKH 1, @Ngay, @Condition, 'INSERT INTO #cktkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
		
		Insert Into #cktk(tk , du_no00, du_co00, du_no_nt00, du_co_nt00 ) Select tk , sum(du_no00) as du_no00, sum(du_co00) as du_co00, sum(du_no_nt00) as du_no_nt00, sum(du_co_nt00) as du_co_nt00 
		From #cktkkh
		Group By tk
		
		--Can tru neu khong phai la tk cong no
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
		--Goi store GetSDTK
		EXEC dbo.GetSDTK 1, @Ngay, @Condition, 'INSERT INTO #cktktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
		
		--Select * From #cktktk
		
		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk, du_no00, du_co00, du_no_nt00, du_co_nt00
					From #cktktk
					Where tk not in (Select tk From #cktk)
					
		
		--Them tk vao #cktk trong dmtk
		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk,0,0,0,0 From dmtk Where tk not in (Select tk From #cktk) and  tk like + @Tk

	End -- end tk <> ''
	Else
	Begin
		Select @Condition = ' 1=1 and tk like ''' + @Tk + ''' and ma_dvcs LIKE '''+@Ma_dvcs+'%'''
		--print '@Condition = '
		--print @Condition 
		EXEC dbo.GetSDKH 1, @Ngay, @Condition, 'INSERT INTO #cktkkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

		Insert Into #cktk(tk , du_no00, du_co00, du_no_nt00, du_co_nt00 ) Select tk , sum(du_no00) as du_no00, sum(du_co00) as du_co00, sum(du_no_nt00) as du_no_nt00, sum(du_co_nt00) as du_co_nt00 
		From #cktkkh
		Group By tk
	
		--Can tru neu khong phai la tk cong no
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
		
		--Goi store GetSDTK
		EXEC dbo.GetSDTK 1, @Ngay, @Condition, 'INSERT INTO #cktktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk, du_no00, du_co00, du_no_nt00, du_co_nt00
					From #cktktk
					Where tk not in (Select tk From #cktk)
					
		--Select * From #cktk
		--Them tk vao #cktk trong dmtk
		Insert Into #cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00) Select tk,0,0,0,0 From dmtk Where tk not in (Select tk From #cktk)
	End --end tk = ''
	
	--Xoa nhung tk null trong #cktk
	Delete #cktk where tk = '' or tk is null
	--Them vao bac tk cho #cktk va luu vao #cktk_bactk
	Select #cktk.*, dmtk.bac_tk Into #cktk_bactk From #cktk left join dmtk on #cktk.tk = dmtk.tk order by #cktk.tk
	--Dong bo so tk cua #cktk va #cktk_bactk
	Delete #cktk Where tk not in (Select tk From #cktk_bactk)

	Declare @bac_tk as int
	Declare @stt as int
	Declare @i as int
	--Lay max bac_tk
	Select Top 1 @bac_tk = bac_tk From #cktk_bactk order by bac_tk DESC

	While @bac_tk > 0
	Begin
		--print 'bac_tk = ' + Cast(@bac_tk as varchar(1000))

		--Lay danh sach tk bac 4 luu vao #tmp1
		Insert Into #tmp1 Select tk, du_no00, du_co00, du_no_nt00, du_co_nt00 From #cktk_bactk where bac_tk = @bac_tk - 1
		Select Top 1 @stt = stt From #tmp1 order by stt DESC
		set @i = 1
		--print '@stt = ' + Cast(@stt as varchar(1000))
		--select * from #tmp1
		--Duyet qua dach sach tk bac 4 de tinh sum
		While @i <= @stt
		Begin
		--print '@i = ' + Cast(@i as varchar(1000))

			--Sum so du cua tk con luu vao tk me gan nhat vao #tmp2(chi co 1 dong)
			Insert Into #tmp2 
				Select Sum(du_no00) as du_no00, Sum(du_co00) as du_co00,
					   Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00
				From #cktk_bactk where bac_tk = @bac_tk and tk like (Select rtrim(tk) From #tmp1 where stt = @i) + '%'

			--Lay tk me gan nhat
			declare @cur_tk as udt_para_ma_dm
			Select @cur_tk = tk From #tmp1 where stt = @i
			
			--select * from #tmp1 where stt = @i
					print '-----------------------'
			--Update so du neu tk me gan nhat = null
			Update #tmp2
				Set du_no00 = CASE WHEN (du_no00 is null) THEN (select du_no00 from #cktk_bactk where tk=@cur_tk) ELSE du_no00 END,
					du_co00 = CASE WHEN (du_co00 is null) THEN (select du_co00 from #cktk_bactk where tk=@cur_tk) ELSE du_co00 END,
					du_no_nt00 = CASE WHEN (du_no_nt00 is null) THEN (select du_no_nt00 from #cktk_bactk where tk=@cur_tk) ELSE du_no_nt00 END,
					du_co_nt00 = CASE WHEN (du_co_nt00 is null) THEN (select du_co_nt00 from #cktk_bactk where tk=@cur_tk) ELSE du_co_nt00 END
					print '**********************'
			--update Sum cho tk bac 4
			Update #cktk_bactk set du_no00 = #tmp2.du_no00, du_co00 = #tmp2.du_co00,
								   du_no_nt00 = #tmp2.du_no_nt00, du_co_nt00 = #tmp2.du_co_nt00
				   From #tmp2
				   Where #cktk_bactk.tk = (Select tk From #tmp1 where stt = @i)
			
			Delete #tmp2
			Set @i = @i + 1
		End --End while @i

		DELETE #tmp1
		--Reset lai stt(identity) trong #tmp1
		--DBCC CHECKIDENT (#tmp1, reseed, 0)
		set @bac_tk = @bac_tk - 1
	End --End while @bac_tk

	UPDATE #cktk_bactk
	SET du_no00 = du_no00 - du_co00,
	du_no_nt00 = du_no_nt00 - du_co_nt00
	
	Delete #cktk_bactk Where du_no00 = 0

	Select Case When b.loai_tk != 1 OR b.bac_tk = 1 
		        Then 1
		        Else 0
		   End as bold
	  ,b.tk,  b.ten_tk, b.ten_tk2, a.du_no00 as du_no, a.du_no_nt00 as du_no_nt
	From #cktk_bactk a, dmtk b Where a.tk = b.tk order by a.tk
	
	Select * Into #TongCong 
	From #cktk_bactk 
	Where bac_tk = (select min(bac_tk) From #cktk_bactk)
	Order by bac_tk, tk ASC
	
	Select sum(du_no00) as du_no, sum(du_no_nt00) as du_no_nt
	From #TongCong

END


