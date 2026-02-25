IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Zcdtc03' AND type = 'P')
 DROP PROCEDURE [Zcdtc03]

GO
--Exec [dbo].[Zcdtc03] '20130101','20130831', '', '', 'Zcdtc032'
		
CREATE PROCEDURE [dbo].[Zcdtc03]
	@Ngay_ct char(8),
	@Ngay_ct2 char(8),
	@Ma_dvcs udt_para_ma_dm,
	@ma_vv udt_para_ma_dm,
	@Mau udt_para_ma_dm--,
	--@condition varchar(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct
	SET @StartDate = dbo.GetStartDate(@Ngay_ct)
	
	set @ma_vv = @ma_vv + '%';
	
	DECLARE @Cmd nvarchar(MAX)--, @LocDk nvarchar(4000)
	Select ma_vv,
	tk,
	tk_du,
	ma_ct,
	ma_phi,
	ngay_ct,
	ma_dvcs,
	SUM(isnull(ps_no,0)) as ps_no,
	SUM(isnull(ps_co,0)) as ps_co,
	SUM(isnull(ps_no_nt,0)) as ps_no_nt,
	SUM(isnull(ps_co_nt,0)) as ps_co_nt
	Into #pstk
	From v_ct00
	WHERE (ngay_ct Between @ngay_ct AND @Ngay_ct2) AND ma_ct not in ('PK3','PK4') AND ma_vv Like @ma_vv
	Group By ma_vv,tk,tk_du,ma_ct,ma_phi,ngay_ct,ma_dvcs

	select * into #rkqt from dmmaubcct where mau_bc = @Mau order by stt
	
	--Xóa cột id là identiyt
	alter table #rkqt drop column id
	
	Select IDENTITY(int,1,1) as id,*, 
			isnull(tien0,0) as kh_nam,
			isnull(tien_nt0,0) as kh_nam_nt,
			(select ps_co from ct00 where 1=0) as tien_dn,
			(select ps_co from ct00 where 1=0) as tien_ps,
			(select ps_co from ct00 where 1=0) as lk_kcth,
			(select ps_co_nt from ct00 where 1=0) as tien_dn_nt,
			(select ps_co_nt from ct00 where 1=0) as tien_ps_nt,
			(select ps_co_nt from ct00 where 1=0) as lk_kcth_nt,
			CAST('' as char(8)) as fsort,
			cast(0 as int) as bac,
			ISNULL((select ma_phi from dmphi where 1=0),'') as ma_phi
		Into #tkqt
		From #rkqt
		order by ma_so,ma_phi	
		
	update #tkqt set tien_dn = 0 where tien_dn is null
	update #tkqt set tien_ps = 0 where tien_ps is null
	update #tkqt set lk_kcth = 0 where lk_kcth is null
	update #tkqt set tien_dn_nt = 0 where tien_dn_nt is null
	update #tkqt set tien_ps_nt = 0 where tien_ps_nt is null
	update #tkqt set lk_kcth_nt = 0 where lk_kcth_nt is null
	update #tKqt set kh_nam = 0, kh_nam_nt = 0
	update a set a.kh_nam = isnull(b.tien0,0), a.kh_nam_nt = isnull(b.tien_nt0,0)
	from #tKqt a join dmmaubckq b on a.mau_bc = b.mau_bc and a.ma_so = b.ma_so
	where a.mau_bc = @Mau and b.date0 = @Ngay_ct and b.[date] = @Ngay_ct2 and b.kind = '0'
	
	Select ma_so, kh_nam, kh_nam_nt, tien_dn, tien_ps, lk_kcth, tien_dn_nt, tien_ps_nt, lk_kcth_nt, fsort, bac, ma_phi
	Into #kqvv From #tkqt where 1=0
	
	--Tính các chỉ tiêu theo số dư tài khoản
	Declare @cach_tinh udt_cong_thuc, @ma_so udt_para_ma_dm, @bold bit, @tk_co udt_tk, @tk_no udt_tk, @ma_phis varchar(2000),
			@giam_tru bit, @key nvarchar(MAX), @key_ma_phi nvarchar(MAX), @keyNo nvarchar(MAX), @keylkkh nvarchar(MAX), @key_gt nvarchar(MAX)
	Declare @nTien_dn udt_tien, @nTien_ps udt_tien, @nLk_kcth udt_tien
	Declare @nTien_dn_nt udt_tien_nt, @nTien_ps_nt udt_tien_nt, @nLk_kcth_nt udt_tien_nt
		
	Set @key_gt = ' 1=1 ';		
	Set @key = ' 1=1 ';	
	Set @key_ma_phi = ' 1=1 ';
	Set @keyNo = ' ma_dvcs LIKE ''' + @ma_dvcs + '%''';
	Set @keylkkh = 'ma_dvcs LIKE ''' + @ma_dvcs + '%''';
	
	Declare @count int, @stt int	
	select @count = COUNT(*) from #rkqt
	select @stt = 1
	
	--Khai báo san table
	select 0 as a into #psvv_lk
	select 0 as a into #psvv
	select 0 as a into #giam_tru
	select 0 as a into #lkvvkc
	
	While @stt <= @count 
	Begin
		
		Set @key_gt = ' 1=1 ';		
		Set @key = ' 1=1 ';	
		Set @key_ma_phi = ' 1=1 ';
		Set @keyNo = ' ma_dvcs LIKE ''' + @ma_dvcs + '%''';
		Set @keylkkh = 'ma_dvcs LIKE ''' + @ma_dvcs + '%''';
		
		select @cach_tinh = cach_tinh, @ma_so = ma_so, @bold = bold, @tk_co = Ltrim(Rtrim(tk_co)), @tk_no = LTrim(Rtrim(tk_no)),@ma_phis = Ltrim(Rtrim(ma_phis	)),
				@giam_tru = giam_tru
			From #rkqt Where stt = @stt
		If(@cach_tinh = '' AND (@tk_no <> '' OR @tk_co <> ''))	
		BEGIN
			If(@ma_phis is not null and @ma_phis <> '')
				Set @key_ma_phi = @key_ma_phi + ' AND (ma_phi LIKE ''' + replace(@ma_phis,';','%'' OR ma_phi LIKE ''') + '%'')';
				
			If(@tk_co is not null and @tk_co <> '')
				Set @key = @key + ' AND (tk_du LIKE ''' + REPLACE(@tk_co,',','%'' OR tk_du LIKE ''') + '%'')';
			If(@tk_no is not null and @tk_no <> '')
				Set @keyNo = @keyNo + ' AND (tk LIKE ''' + REPLACE(@tk_no,',','%'' OR tk LIKE ''') + '%'')';

			Set @key = @key + ' AND ' + @keyNo + ' AND ' + @Key_ma_phi						
			Set @key_gt = @keyNo + ' AND ' + @key_ma_phi;
			
			--Lấy kế hoạch năm, số dư đầu kỳ cho cột TK chỉ có 1 tài khoản
			
			Set @Cmd = '				
			Select ''' + cast(@ma_so as varchar(5))  + ''' as ma_so, ma_phi, isnull(SUM(lk_no - lk_co),0) as tien_dn,
				isnull(SUM(lk_no_nt - lk_co_nt),0) as tien_dn_nt, 1 as bac
				Into #psvv_lk_tmp
				From v_lkvv
				Where nam = ' + cast(YEAR(@ngay_ct2) as char(4)) + ' AND ' + @key_gt + ' AND ma_vv is not null and ma_vv <> '''' AND ma_phi is not null and ma_phi <> '''' and ma_vv Like ''' + @ma_vv + '%''
				Group by ma_phi
				Order by ma_phi;
			exec CopyColumnFromTable ''#psvv_lk_tmp'', ''#psvv_lk'' ;drop table #psvv_lk_tmp;';
			
			print (@cmd)
			Exec (@Cmd)
			--Lấy phát sinh trong kỳ
			
			Set @Cmd = '				
			Select ''' + cast(@ma_so as varchar(5))  + '''  as ma_so, ma_phi, isnull(SUM(ps_no),0) as tien_ps,
				isnull(SUM(ps_no_nt),0) as tien_ps_nt, 1 as bac
				Into #psvv_tmp
				From #pstk
				Where ngay_ct Between ''' + @ngay_ct + ''' AND ''' + @ngay_ct2 + ''' AND ' + @key + ' AND ma_vv is not null and ma_vv <> '''' AND  ma_phi is not null and ma_phi <> ''''
				Group by ma_phi				
				Order by ma_phi;
			exec CopyColumnFromTable ''#psvv_tmp'', ''#psvv'' ;drop table #psvv_tmp;'; 
			
			print (@cmd)
			Exec (@cmd)

			print (@cmd)
			Exec (@Cmd)
			--Nếu có giảm trừ
			If(@giam_tru = 1)
			Begin
				
				Set @cmd = '
				Select identity(int,1,1) as id, Sum(ps_co) as ps_co, Sum(ps_co_nt) as ps_co_nt, ma_phi
					Into #Giam_tru_tmp
					From #pstk	
					Where ngay_ct Between ''' + @ngay_ct + ''' AND ''' + @ngay_ct2 + ''' AND ' + @key_gt + ' AND  ma_phi is not null and ma_phi <> ''''				
					Group by ma_phi;
					exec CopyColumnFromTable ''#Giam_tru_tmp'', ''#Giam_tru'' ;drop table #Giam_tru_tmp;';
				
				print (@cmd)
				Exec (@Cmd)

				declare @tien_ps udt_tien,@tien_ps_nt udt_tien_nt,@ma_phi udt_ma_phi,@ps_co udt_tien,@ps_co_nt udt_tien_nt
				declare @i int, @n int
				Select @n = COUNT(*) from #giam_tru
				Set @i = 1
				While @i <= @n
				Begin
					Select @ma_phi = ma_phi,@ps_co = ps_co,@ps_co_nt = ps_co_nt
						From #giam_tru
						Where id = @i
					
					If(Exists(select * 
								From #psvv
									Where ma_phi = @ma_phi))
						Update #psvv SET tien_ps = isnull(tien_ps - @ps_co,0), tien_ps_nt = isnull(tien_ps_nt - @ps_co_nt,0)
					ELSE
						insert into #psvv(ma_phi,tien_ps,tien_ps_nt,bac) values (@ma_phi, -@ps_co,-@ps_co_nt,0)
					Set @i = @i + 1
				End
				
			End	
			---Lấy lũy kế từ đầu năm
			
			Set @cmd = '
			Select ''' + cast(@ma_so as varchar(5))  + '''  as ma_so,ma_phi,isnull(SUM(ps_no),0) as lk_kcth, 
				isnull(SUM(ps_no_nt),0) as lk_kcth_nt,1 as bac			
				Into #lkvvkc_tmp
				From #pstk						
				Where ngay_ct Between ''' + @ngay_ct + ''' AND ''' + @ngay_ct2 + ''' AND ' + @key + ' AND ma_vv is not null AND ma_vv <> '''' AND  ma_phi is not null and ma_phi <> ''''
				Group By ma_phi
				Order by ma_phi;
				exec CopyColumnFromTable ''#lkvvkc_tmp'', ''#lkvvkc'' ;drop table #lkvvkc_tmp;';
				
			Print (@cmd)
			Exec (@cmd)
			
			If(@giam_tru = 1)
			Begin			
				Set @cmd = '
				Select identity(int,1,1) as id, isnull(Sum(ps_co),0) as ps_co, isnull(Sum(ps_co_nt),0) as ps_co_nt, ma_phi
					Into #Giam_tru_tmp
					From #pstk	
					Where ngay_ct Between ''' + @ngay_ct + ''' AND ''' + @ngay_ct2 + ''' AND ' + @key_gt + ' AND  ma_phi is not null and ma_phi <> ''''
					Group by ma_phi;
					exec CopyColumnFromTable ''#Giam_tru_tmp'', ''#Giam_tru'' ;drop table #Giam_tru_tmp;';
				
				print (@cmd)
				Exec (@Cmd)
				--declare @tien_ps udt_tien,@ma_phi udt_ma_phi,@ps_co udt_tien
				--declare @i int, @n int
				Select @n = COUNT(*) from #giam_tru
				Set @i = 1
				While @i <= @n
				Begin
					Select @ma_phi = ma_phi,@ps_co = ps_co,@ps_co_nt = ps_co_nt
						From #giam_tru
						Where id = @i
					
					If(Exists(select * 
								From #lkvvkc
									Where ma_phi = @ma_phi))
						Update #lkvvkc SET lk_kcth = isnull(lk_kcth - @ps_co,0),lk_kcth_nt = isnull(lk_kcth_nt - @ps_co_nt,0)
					ELSE
						insert into #lkvvkc(ma_phi,lk_kcth,lk_kcth_nt,bac) values (@ma_phi, -@ps_co,-@ps_co_nt,0)
					Set @i = @i + 1
				End
				
			End	--END IF Giam_tru			


			Insert into #kqvv (ma_so,ma_phi,kh_nam,kh_nam_nt,tien_dn,tien_ps,lk_kcth,tien_dn_nt,tien_ps_nt,lk_kcth_nt,bac) 
				select @ma_so,ma_phi,0,0,0,0,lk_kcth,0,0,lk_kcth_nt,1 From #lkvvkc
			Insert into #kqvv (ma_so,ma_phi,kh_nam,kh_nam_nt,tien_dn,tien_ps,lk_kcth,tien_dn_nt,tien_ps_nt,lk_kcth_nt,bac) 
				select @ma_so,ma_phi,0,0,0,tien_ps,0,0,tien_ps_nt,0,1 From #psvv
			Insert into #kqvv (ma_so,ma_phi,kh_nam,kh_nam_nt,tien_dn,tien_ps,lk_kcth,tien_dn_nt,tien_ps_nt,lk_kcth_nt,bac) 
				select @ma_so,ma_phi,0,0,isnull(tien_dn,0),0,0,isnull(tien_dn_nt,0),0,0,1 From #psvv_lk

			select @ntien_dn = Isnull(SUM(tien_dn),0),@ntien_ps = isnull(SUM(tien_ps),0),@nlk_kcth = isnull(SUM(lk_kcth),0),
				@ntien_dn_nt = Isnull(SUM(tien_dn_nt),0),@ntien_ps_nt = isnull(SUM(tien_ps_nt),0),@nlk_kcth_nt = isnull(SUM(lk_kcth_nt),0)
			From #kqvv where ma_so = @ma_so
			
			Print '****************************************'
			Update #tkqt Set tien_dn = @nTien_dn, tien_ps = @nTien_ps, lk_kcth = @nLk_kcth,
					tien_dn_nt = @nTien_dn_nt, tien_ps_nt = @nTien_ps_nt, lk_kcth_nt = @nLk_kcth_nt
			Where ma_so = @ma_so	
		END -- end IF
		set @stt = @stt + 1
	End	--END WHILE
	
	Select ma_so,MAX(kh_nam) as kh_nam,MAX(kh_nam_nt) as kh_nam_nt,SUM(tien_dn) as tien_dn, SUM(tien_ps) as tien_ps, SUM(lk_kcth) as lk_kcth, 
		SUM(tien_dn_nt) as tien_dn_nt, SUM(tien_ps_nt) as tien_ps_nt, SUM(lk_kcth_nt) as lk_kcth_nt, MAX(bac) as bac, ma_phi		
		into #kqvvTmp
		From #kqvv
		Group by ma_so,ma_phi

	Update #kqvvTmp Set lk_kcth = isnull(lk_kcth + tien_dn,0), lk_kcth_nt = isnull(lk_kcth_nt + tien_dn_nt,0)
	
	select @ntien_dn = SUM(tien_dn),@ntien_ps = SUM(tien_ps),@nlk_kcth = SUM(lk_kcth),
		@ntien_dn_nt = SUM(tien_dn_nt),@ntien_ps_nt = SUM(tien_ps_nt),@nlk_kcth_nt = SUM(lk_kcth_nt)
			From #kqvvTmp 
	
	Insert into #tkqt(ma_so,ma_phi,kh_nam,kh_nam_nt,tien_dn,tien_ps,lk_kcth,tien_dn_nt,tien_ps_nt,lk_kcth_nt,bac,mau_bc) 
	select ma_so,ma_phi,kh_nam,kh_nam_nt,tien_dn,tien_ps,lk_kcth,tien_dn_nt,tien_ps_nt,lk_kcth_nt,bac,@mau From #kqvvTmp
	
	
	Update #tkqt Set lk_kcth = lk_kcth + tien_dn, lk_kcth_nt = lk_kcth_nt + tien_dn_nt where bold = 1
	
	Update #tkqt set tien_dn = @ntien_dn, tien_ps = @ntien_ps, lk_kcth = @nLk_kcth,
		tien_dn_nt = @ntien_dn_nt, tien_ps_nt = @ntien_ps_nt, lk_kcth_nt = @nLk_kcth_nt
		where ma_so = @ma_so
	--- Select Kết Quả
	Update #tkqt set bold = 0 where bold is null
	Update a set a.chi_tieu = '    ' + b.ten_phi, a.chi_tieu2 = '    ' + b.ten_phi2
		From #tkqt a, dmphi b
		Where a.ma_phi = b.ma_phi AND bold = 0
		--select * from dmphi
		
	update a set kh_nam = isnull(b.tien0,0), kh_nam_nt = isnull(b.tien_nt0 ,0)
	from #tKqt a join dmmaubckq b on a.mau_bc = b.mau_bc and a.ma_so = b.ma_so 
		and a.ma_phi = b.cell01 and b.date0 = @Ngay_ct and b.[date] = @Ngay_ct2 and b.kind = '1'
		
	Select * from #tkqt order by ma_so, bac, ma_phi
END	
