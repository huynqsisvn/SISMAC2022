IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaTheTs-Print1' AND type = 'P')
 DROP PROCEDURE [FaTheTs-Print1]

GO


 CREATE PROCEDURE [dbo].[FaTheTs-Print1] (
	 @nNam udt_nam,
	
	@sothets udt_para_ma_dm)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
    
    declare @nKy int
    SET @nKy = 12
	declare @cKey nvarchar(100)
	set @cKey = 'so_the_ts = '''+@sothets+''''
    --set @nNam =  year(dbo.GetBOP(@nNam, @nKy))
    --set @nKy =  month(dbo.GetBOP(@nNam, @nKy))
	--DECLARE @Ngay_ct1 SMALLDATETIME--, @Ngay_ct2 SMALLDATETIME
	--SET @Ngay_ct1 = dbo.GetBOP(@nNam, @nKy); --dbo.GetStartDateOfPeriod(@Year1, @Period1)
	--SET @Ngay_ct2 = dbo.GetEOP(@nNam, @nKy); --CONVERT(SMALLDATETIME, LTRIM(STR(@Year2)) + REPLICATE('0', 2 - LEN(LTRIM(STR(@Period2)))) + LTRIM(STR(@Period2)) + '01')


	--Lay cac chung tu tang, giam
	SELECT CAST(NULL as int) as tag, so_ct, ngay_ct, dien_giai, Year(ngay_tg) as nam, Month(ngay_tg) as  ky,0 as marks,
		   sum((case when tang_giam=1 then 1 else -1 end)* nguyen_gia) as nguyen_gia, MAX(ISNULL(gt_da_kh, 0)) as gt_hm,
			(select udt_tien from udt) as cong_don
	INTO  #tMtemp
	FROM ctdmts
	WHERE so_the_ts = @sothets and Ngay_tg <= dbo.GetEOP(@nNam, @nKy)
	GROUP BY so_ct, ngay_ct, dien_giai, ngay_tg

	--select * from ctdmts where so_the_ts like 'phuc03'
	declare		@so_ct udt_so_ct,
				@ngay_ct udt_ngay_ct,
				 @ma_bpts udt_ma_bp,
				 @Nam udt_nam
	-- Lay so, ngay giao nhan (Ngay mua TS)
	SELECT TOP 1 @so_ct=so_ct, @ngay_ct=ngay_ct
	FROM #tMtemp
	Order by ngay_ct, so_ct

	--Lay bo phan su dung sau cung
	SELECT @ma_bpts=ma_bpts
	FROM ctbpts
	WHERE so_the_ts = @sothets and nam*12 + ky in
	(   SELECT MAX(nam*12 + ky) FROM ctbpts
		WHERE so_the_ts = @sothets and  ngay_kh <= dbo.GetEOP(@nNam, @nKy)
		GROUP BY nam,ky
	)

	declare @nguyen_gia udt_tien,
			@gt_da_kh udt_tien,
			@gt_cl udt_tien
			
	SELECT @gt_da_kh=SUM(ISNULL(gt_da_kh,0)+ isnull(gt_kh_ky,0)), @gt_cl=SUM(isnull(gt_cl,0))
	FROM Ctkhts
	WHERE nam*12+ ky = (SELECT MAX(nam*12+ ky) 
						FROM Ctkhts
						WHERE so_the_ts= @sothets AND nam*12+ ky<= @nNam*12+ @nKy)
	  AND so_the_ts= @sothets

	SELECT @nguyen_gia = isnull(  SUM(case when tang_giam=1 then 1 else -1 end* nguyen_gia),0)
	FROM Ctdmts
	WHERE so_the_ts = @sothets AND nam*12+ ky<= @nNam*12+ @nKy
	
	--Table Info
	select identity(int,1,1) as stt, ten_bpts, so_bbbg, @so_ct as so_ct,@ngay_ct as ngayct, substring(convert(varchar,@ngay_ct,105),1,2) as ngay_ct,substring(convert(varchar,@ngay_ct,105),4,2) as thang_ct,convert(varchar,year(@ngay_ct)) as nam_ct,
			dmts.ma_bpts,dbo.trim(so_the_ts) as so_the_ts,ten_ts,ten_ts2, ngay_mua as ngaymua,
			substring(convert(varchar,ngay_mua,105),1,2) as ngay_mua,substring(convert(varchar,ngay_mua,105),4,2) as thang_mua,convert(varchar,year(ngay_mua)) as nam_mua,
			ngay_kh0, nuoc_sx,nam_sx,so_hieu_ts,cong_suat,ts_kt, ngay_dvsd,year(ngay_kh0) as nam_dvsd,
			case when isnull(ngay_dc,'')='' then '....' else substring(convert(varchar,ngay_dc,105),1,2) end as ngay_dc,
			case when isnull(ngay_dc,'')='' then '....' else substring(convert(varchar,ngay_dc,105),4,2) end as thang_dc,
			case when isnull(ngay_dc,'')='' then '.......' else convert(varchar,year(ngay_dc)) end as nam_dc,
			ly_do_dc,tien_cl,@nguyen_gia as nguyen_gia,@gt_da_kh as gt_da_kh,@gt_cl as gt_cl,
			case when isnull(ngay_giam,'')='' then '....' else substring(convert(varchar,ngay_giam,105),1,2) end as ngay_giam,
			case when isnull(ngay_giam,'')='' then '....' else substring(convert(varchar,ngay_giam,105),4,2) end as thang_giam,
			case when isnull(ngay_giam,'')='' then '.......' else convert(varchar,year(ngay_giam)) end as nam_giam,
			
			case when isnull(ngay_mua,'')='' then '....' else substring(convert(varchar,ngay_mua,105),1,2) end as ngay_tang,
			case when isnull(ngay_mua,'')='' then '....' else substring(convert(varchar,ngay_mua,105),4,2) end as thang_tang,
			case when isnull(ngay_mua,'')='' then '.......' else convert(varchar,year(ngay_mua)) end as nam_tang,
			
			case when isnull(ly_do_giam,'')='' then '...............' else ly_do_giam end as ly_do_giam ,Ltrim(RTrim(so_ct)) as so_ct_giam
	into #tmpInfo
	from dmts, dmbpts
	where so_the_ts = @sothets and dmts.ma_bpts = dmbpts.ma_bpts


	--============TINH HAO MON va CONG DON==========

	--Lay cac nam co the tinh khau hao
	SELECT DISTINCT /*isnull(YEAR(dbo.GetBOP(nam, ky)),dbo.GetYearOfDate(@ngay_ct)) as nam,*/ isnull(nam,dbo.GetYearOfDate(@ngay_ct)) as nam
	INTO #namky_tmp
	FROM ctkhts
	WHERE so_the_ts = @sothets and nam*12+ ky <= @nNam*12+ @nKy
	order by isnull(nam,dbo.GetYearOfDate(@ngay_ct))
	
	
	--select * from ctkhts where so_the_ts like 'phuc03%'
	--delete ctkhts where so_the_ts like 'phuc01' 
	--select * from ctdmts where so_the_ts like 'phuc02%'

	



	--Them cac dong moi vao neu khac nam (va trong nam nay khong co tang, giam nguon nao)
	INSERT INTO #tMtemp
	SELECT 0, null as so_ct,null as ngay_ct,N'Khấu hao năm '+convert(nvarchar(4),nam) as dien_giai, nam,1 as ky,0 as marks,
			0 as nguyen_gia, 0 as gt_hm,0 as cong_don
	FROM #namky_tmp a
	where nam not in (select nam from #tMtemp)

	
	--Lay tai san giam that su (giam toan bo)
	declare @_ngay_giam udt_ngay_ct,
			@_so_ct udt_so_ct,
			@_nam_giam udt_nam,
			@_ky_giam int,
			@_ly_do udt_ten_dien_giai,
			@_nguyen_gia udt_tien,
			@_gt_da_kh udt_tien

	select  @_ngay_giam=ngay_giam,
			@_so_ct=so_ct,
			@_nam_giam=dbo.GetYearOfDate(ngay_giam),
			@_ky_giam=dbo.GetPeriodOfDate(ngay_giam),
			@_ly_do=ly_do_giam
	from dmts
	where so_the_ts=@sothets and dbo.GetYearOfDate(ngay_giam)* 12+ dbo.GetPeriodOfDate(ngay_giam)<= @nNam*12+ @nKy and isnull(ngay_giam,'')<>''

--select '@_ngay_giam',@_ngay_giam
	if isnull(@_ngay_giam,'')<>''
	begin
		select 0 as a Into #tsgiam
		delete from #tsgiam
		EXEC [dbo].[FaBcGiamTs] @_nam_giam, 1,@_ky_giam, @cKey , '#tsgiam', '1'

		select  @_nguyen_gia= -sum(nguyen_gia) ,@_gt_da_kh=sum(gt_da_kh)
		FROM #tsgiam

		insert into #tMtemp
		select 2, @_so_ct,@_ngay_giam,@_ly_do,@_nam_giam,@_ky_giam,0 as marks,isnull(@_nguyen_gia,0),isnull(@_gt_da_kh,0),
			0 as cong_don

	end

	--Tao bang gia tri khau hao
	SELECT 0 marks, 0 as nam, (select udt_tien from udt) as gt_hm, (select udt_tien from udt) as cong_don
	INTO #gthm_tmp
	where 1 =0
 
 
	-- Lay gia tri hao mon cua tung nam

	declare @_nam udt_nam,--,@_nNam int,
			@_ky1 int,
			@_ky2 int,
			@_i int	

	set @_ky1 = 1
	set @_i = 1

	DECLARE @reccount int
	SELECT @reccount=count(*) FROM #namky_tmp
	
	
	--select * from #namky_tmp
	IF @reccount > 0
	BEGIN
		--Select '#####namky_tmp',* From #namky_tmp
		DECLARE curs CURSOR
		FOR
		SELECT nam FROM #namky_tmp
		OPEN curs
		FETCH NEXT FROM curs into @_Nam--,@_nNam
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			if @_Nam = @nNam
				set @_ky2 = @nKy
			else
				set @_ky2 = 12

			select 0 as a Into #FakhTmp
			delete from #FakhTmp
			EXEC FaBcKhTs  @_Nam, @_Ky1, @_ky2, @cKey, '#FakhTmp'
			
			
			insert into  #gthm_tmp
			select @_i as marks, isnull(@_Nam,0) as nam,isnull(sum(gt_kh_ky),0) as gt_hm, 
				isnull(sum(Gt_da_kh1),0)  as cong_don			
			from #FakhTmp
			
			drop table #FakhTmp
			set @_i = @_i+ 1

			FETCH NEXT FROM curs into @_nam--,@_nNam
		END
		CLOSE curs
		DEALLOCATE curs
		
		--select * from #gthm_tmp
	END
	ELSE
	BEGIN
		SELECT	gt_kh_ky,gt_da_kh,gt_cl
		INTO #tmpCongDon
		FROM ctdmts
		WHERE so_the_ts = @sothets

		INSERT  INTO #gthm_tmp(marks, nam, gt_hm, cong_don)
		SELECT 1, 0, 0, isnull(sum(Gt_da_kh),0)
		FROM #tmpCongDon
	END
	
	
	--insert into #gthm_tmp(marks,nam,gt_hm,cong_don)
	--select '1',nam, gt_da_kh,gt_da_kh from ctdmts where gt_da_kh<>0

	
	select identity(int,1,1) as stt,*
	into #tMtemp1
	from #tMtemp
	order by nam, ky,isnull(ngay_ct,'')

	--select  ROW_NUMBER() OVER(PARTITION BY nam ORDER BY recid) as stt, * 
	--INTO #tMtemp1
	--from #tMtemp2
	
--select * from #tMtemp1
--select * from #gthm_tmp

	
	print '$$$$$$$$$$$$$$$$$$$$$$$'
	UPDATE #tMtemp1
	SET gt_hm = a.gt_hm + isnull(b.gt_hm,0),
	    cong_don = isnull(b.cong_don,0),
	    marks = isnull(b.marks, 0)
	FROM #tMtemp1 a
	   Right JOIN #gthm_tmp b ON a.nam = b.nam
	--WHERE stt = 1



	UPDATE #tMtemp1
	SET  cong_don=0
	WHERE gt_hm=0 and nguyen_gia=0
	
	--Linh kien phu tung
	SELECT identity(int,1,1) as stt, ten_ptkt, dvt, so_luong, gia_tri
	INTO  #qrcttmp
	FROM ctctts
	WHERE so_the_ts= @sothets
	
	--Them cac dong trang  Print4

	select '' as nothing
	into #tempEmpty
	delete from  #tempEmpty
	set @_i = 1
	
	while @_i<=10
	begin
		insert into #tempEmpty values('')
		set @_i = @_i+ 1
	end
	print '$$$$$$$$$$$$$$$$$$$$$$$'
	UPDATE #tMtemp1 SET gt_hm = 0 WHERE tag = 2
	--Output
	select stt as recid,tag, so_ct,ngay_ct,
	case when isnull(ngay_ct,'')='' then '' else
	substring(convert(varchar,ngay_ct,105),1,2) end as ngayct,
	case when isnull(ngay_ct,'')='' then '' else
	substring(convert(varchar,ngay_ct,105),4,2) end as thangct,
	case when isnull(ngay_ct,'')='' then '' else
	convert(varchar,year(ngay_ct)) end as namct,
	dien_giai,nam,ky,marks,
	case when nguyen_gia=0 then null else nguyen_gia end as nguyen_gia,
	case when gt_hm=0 then null else gt_hm end as gt_hm,
	case when cong_don=0 then null else cong_don end as cong_don
	from  #tMtemp1 
	order by stt

	select * from  #qrcttmp

	select * from  #tmpInfo

	select * from  #tempEmpty
END



















