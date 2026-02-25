IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxTheCc-Print1' AND type = 'P')
 DROP PROCEDURE [FxTheCc-Print1]

GO


/****** Object:  StoredProcedure [dbo].[FxTheCc-Print1]    Script Date: 10/16/2017 09:04:04 ******/


 CREATE PROCEDURE [dbo].[FxTheCc-Print1] (
	 @nNam udt_nam,
	@nKy int,
	@sothecc udt_para_ma_dm)
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	declare @cKey nvarchar(100)
	set @cKey = 'ma_cc='''+@sothecc+''''

 
	--Lay cac chung tu tang, giam
	SELECT CAST(NULL as int) as tag, so_ct, ngay_ct, dien_giai,  Year(ngay_tg) as nam, Month(ngay_tg) as  ky,0 as marks,
	       sum(nguyen_gia) as nguyen_gia, MAX(gt_da_kh) as gt_hm,0 as cong_don
	INTO  #tMtemp
	FROM ctdmcc
	WHERE ma_cc = @sothecc 
	GROUP BY so_ct, ngay_ct, dien_giai, ngay_tg
	
	declare	@so_ct udt_so_ct,
			@ngay_ct udt_ngay_ct,
			 @ma_bpcc udt_ma_bp,
			 @Nam udt_nam
	-- Lay so, ngay giao nhan (Ngay mua CC)
	SELECT top 1 @so_ct=so_ct, @ngay_ct=ngay_ct
	FROM #tMtemp

	--Lay bo phan su dung sau cung
	SELECT @ma_bpcc=ma_bpcc
	FROM ctbpcc
	WHERE ma_cc = @sothecc and ngay_kh in
		( SELECT MAX(ngay_kh) FROM ctbpcc
		  WHERE ma_cc = @sothecc
		)

	declare @nguyen_gia udt_tien,
			@gt_da_kh udt_tien,
			@gt_cl udt_tien
			

    set @nguyen_gia = 0
    set @gt_da_kh = 0
    set @gt_cl = 0
    
	SELECT @nguyen_gia = nguyen_gia
	FROM Ctdmcc
	WHERE ma_cc = @sothecc

	SELECT @gt_da_kh=ISNULL(gt_da_kh,0),
		@gt_cl = ISNULL(gt_cl,0)
	FROM Ctkhcc
	WHERE nam*12+ ky = (SELECT MAX(nam*12+ ky)
	                    FROM Ctkhcc
						WHERE ma_cc= @sothecc AND nam*12+ ky<= @nNam*12+ @nKy)
	  AND ma_cc= @sothecc

	--Table Info
	select  identity(int,1,1) as stt, @so_ct as so_ct,@ngay_ct as ngayct,substring(convert(varchar,@ngay_ct,105),1,2) as ngay_ct,substring(convert(varchar,@ngay_ct,105),4,2) as thang_ct,convert(varchar,year(@ngay_ct)) as nam_ct,
			@ma_bpcc as ma_bpcc,a.ma_cc_me, @sothecc as ma_cc,a.ten_cc,a.ten_cc2, 
			substring(convert(varchar,a.ngay_mua,105),1,2) as ngay_mua,substring(convert(varchar,a.ngay_mua,105),4,2) as thang_mua,convert(varchar,year(a.ngay_mua)) as nam_mua,
			a.ngay_kh0, a.nuoc_sx,a.nam_sx,a.so_hieu_cc,a.cong_suat,a.cc_kt, a.ngay_dvsd,
			year(a.ngay_kh0) as nam_dvsd,
			case when isnull(a.ngay_dc,'')='' then '....' else substring(convert(varchar,a.ngay_dc,105),1,2) end as ngay_dc,
			case when isnull(a.ngay_dc,'')='' then '....' else substring(convert(varchar,a.ngay_dc,105),4,2) end as thang_dc,
			case when isnull(a.ngay_dc,'')='' then '.......' else convert(varchar,year(a.ngay_dc)) end as nam_dc,
			a.ly_do_dc,a.tien_cl,@nguyen_gia as nguyen_gia,@gt_da_kh as gt_da_kh,@gt_cl as gt_cl,
			case when isnull(b.ngay_giam,'')='' then '....' else substring(convert(varchar,b.ngay_giam,105),1,2) end as ngay_giam,
			case when isnull(b.ngay_giam,'')='' then '....' else substring(convert(varchar,b.ngay_giam,105),4,2) end as thang_giam,
			case when isnull(b.ngay_giam,'')='' then '.......' else convert(varchar,year(b.ngay_giam)) end as nam_giam,
			case when isnull(b.ly_do_giam,'')='' then '...............' else b.ly_do_giam end as ly_do_giam ,
			Ltrim(RTrim(b.so_ct_giam)) as so_ct_giam
	into #tmpInfo
	from dmcc a INNER JOIN ctdmcc b ON a.ma_cc_me = b.ma_cc_me
	where b.ma_cc = @sothecc
    

	--============TINH HAO MON va CONG DON==========
	
	
	SELECT DISTINCT isnull(nam,dbo.GetYearOfDate(@ngay_ct)) as nam
	INTO #namky_tmp
	FROM ctkhcc
	WHERE ma_cc = @sothecc and nam*12+ ky <= @nNam*12+ @nKy
	order by isnull(nam,dbo.GetYearOfDate(@ngay_ct))
	
	PRINT ' --------------------------- AI EM HERE --------------------------------'
	--Them cac dong moi vao neu khac nam (va trong nam nay khong co tang, giam nguon nao)
	INSERT INTO #tMtemp
	SELECT 0, null as so_ct,null as ngay_ct,N'Phân bổ chi phí năm '+convert(nvarchar(4),nam) as dien_giai, nam,1 as ky,0 as marks,
			0 as nguyen_gia, 0 as gt_hm,0 as cong_don
	FROM #namky_tmp a
	where nam not in (select nam from #tMtemp)

	
	--Lay cong cu giam that su (giam toan bo)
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
	from ctdmcc
	where ma_cc=@sothecc and dbo.GetYearOfDate(ngay_giam)* 12+ dbo.GetPeriodOfDate(ngay_giam)<= @nNam*12+ @nKy and isnull(ngay_giam,'')<>''

	if isnull(@_ngay_giam,'')<>''
	begin
		select 0 as a into #ccgiam
		delete from #ccgiam
		EXEC [dbo].[FxBcGiamCc] @_nam_giam, 1,@_ky_giam, @cKey , '#ccgiam', '1'

		select  @_nguyen_gia= -isnull(sum(nguyen_gia),0),@_gt_da_kh=isnull(sum(gt_da_kh),0)
		FROM #ccgiam

		insert into #tMtemp(tag, so_ct, ngay_ct, dien_giai, nam, ky, marks, nguyen_gia, gt_hm, cong_don)
		select 2, @_so_ct,@_ngay_giam,@_ly_do,@_nam_giam,@_ky_giam,0 as marks,@_nguyen_gia, 0, @_gt_da_kh as cong_don
	end

	--Tao bang gia tri khau hao
	SELECT 0 marks, 0 as nam, 0 as gt_hm, 0 as cong_don
	INTO #gthm_tmp
	WHERE 1 = 0

	-- Lay gia tri hao mon cua tung nam

	declare @_nam udt_nam,
			@_ky1 int,
			@_ky2 int,
			@_i int

	set @_ky1 = 1
	set @_i = 1

	
	DECLARE @reccount int
	SELECT @reccount=count(*) FROM #namky_tmp
	
	--select * from  #namky_tmp
	
	
	IF @reccount > 0
	BEGIN
		DECLARE curs CURSOR
		FOR
		SELECT nam FROM #namky_tmp
		OPEN curs
		FETCH NEXT FROM curs into @_nam
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			if @_nam = @nNam
				set @_ky2 = @nKy
			else
				set @_ky2 = 12

			select 0 as a Into #FxkhTmp
			delete from #FxkhTmp
			EXEC FxBcKhCc3  @_Nam, @_Ky1, @_ky2, @cKey, '#FxkhTmp'
print @_Nam
print @_Ky1
print @_ky2
print @cKey
			insert into  #gthm_tmp
			select 1 as marks, isnull(@_Nam,0) as nam,isnull(sum(gt_kh_ky),0) as gt_hm, isnull(sum(Gt_da_kh1),0)  as cong_don
			from #FxkhTmp
--select 1,* from #gthm_tmp	
			drop table #FxkhTmp
			set @_i = @_i+ 1
--print 'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz'
			FETCH NEXT FROM curs into @_nam
		END
		CLOSE curs
		DEALLOCATE curs
	END
	ELSE
	BEGIN
		SELECT	gt_kh_ky,gt_da_kh,gt_cl
		INTO #tmpCongDon
		FROM ctdmcc
		WHERE ma_cc = @sothecc

		INSERT  INTO #gthm_tmp(marks, nam, gt_hm, cong_don)
		SELECT 1, 0, 0, isnull(sum(Gt_da_kh),0)
		FROM #tmpCongDon

	END


					
	--select * from #tMtemp				
					
	-- Danh dau dong dau tien cua tung nam

	select identity(int,1,1) as recid,*
	into #tMtemp2
	from #tMtemp
	order by nam, ky,isnull(ngay_ct,'')
	
	select  ROW_NUMBER() OVER(PARTITION BY nam ORDER BY recid) as stt, * 
	INTO #tMtemp1
	from #tMtemp2	
	
	--select * from #tMtemp1
	--select 1,* from #gthm_tmp
	
	UPDATE #tMtemp1
	SET gt_hm=isnull(b.gt_hm,0),
	    cong_don=isnull(b.cong_don,0)
	FROM #tMtemp1 a
	left JOIN #gthm_tmp b ON a.stt= b.marks
	WHERE /*a.stt =1 and*/ a.nam = b.nam

  		   --select * from 	#gthm_tmp	
  		   

	UPDATE #tMtemp1
	SET   cong_don=0
	WHERE gt_hm=0 and nguyen_gia=0
	
	--Linh kien phu tung
	SELECT identity(int,1,1) as stt, ten_ptkt, dvt, so_luong, gia_tri
	INTO  #qrcttmp
	FROM ctctcc
	WHERE ma_cc= @sothecc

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

--select 1,* from #tMtemp1
	--Output
	select  recid,tag, so_ct,ngay_ct,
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
	order by recid




	select * from  #qrcttmp

	select * from  #tmpInfo

	select * from  #tempEmpty


END




















