IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Proc_ZCARSO1NCC' AND type = 'P')
 DROP PROCEDURE [Proc_ZCARSO1NCC]

GO
 CREATE PROCEDURE [dbo].[Proc_ZCARSO1NCC]
(
	@Tk_cn udt_para_ma_dm,
	@Ma_kh udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Detail int,
	@Ma_dvcs udt_para_ma_dm,
	@Condition nvarchar(Max) = ''
)
as
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @M_MA_NT0 udt_ma_nt;
	Declare @tk udt_para_ma_dm
	Declare @cmd nvarchar(MAX)
	
	if(ltrim(rtrim(@Ma_dvcs)) <> '')
	Begin
		 Set @Condition = @Condition + ' and ma_dvcs LIKE ''' + @Ma_dvcs + '%'' '
	End
	Set @tk = @tk_cn
	
	SELECT @M_MA_NT0 = value
	FROM Options
	WHERE name LIKE 'M_MA_NT0';
	
	declare @nTkPs_No_tk udt_tien, @nTkPs_co_tk udt_tien, @nTkPs_no_nt_tk udt_tien_nt, @nTkPs_co_nt_tk udt_tien_nt
	Declare @nTkPs_no udt_tien, @nTkPs_co udt_tien, @nTkPs_no_nt udt_tien_nt, @nTkPs_co_nt udt_tien_nt
	Declare @nTotal_ps_no udt_tien, @nTotal_ps_co udt_tien, @nTotal_ps_no_nt udt_tien_nt, @nTotal_ps_co_nt udt_tien_nt
	Declare @nTKPs_no_dk udt_tien, @nTkPs_co_dk udt_tien, @nTkPs_no_nt_dk udt_tien_nt, @nTkPs_co_nt_dk udt_tien_nt
	declare @nTkPs_no_ck udt_tien, @nTkPs_co_ck udt_tien, @nTkPs_no_nt_ck udt_tien_nt, @nTkPs_co_nt_ck udt_tien_nt
	Declare @nDu_cuoi_ky_co udt_tien, @nDu_cuoi_ky_no udt_tien, @nDu_Cuoi_ky_nt_no udt_tien_nt, @nDu_cuoi_ky_nt_co udt_tien_nt
			
	--------------------------------------------------
	--- SỔ CHI TIẾT CÔNG NỢ VỤ VIỆC THEO KHÁCH HÀNG
	--------------------------------------------------
	IF(@Detail = 2)
	BEGIN
		set @Condition = @condition + ' and tk like ''' + @tk + '%'' and ma_kh like ''' + @ma_kh + '%'' and ma_kh != '''' and ma_vv like ''' + @ma_vv + '%'' and ma_vv != ''''';
		--Lấy cấu trúc của cdvv
		SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
			INTO #tDauKyVv 
			FROM cdvv 
			WHERE 1 = 0	

		
		print (@condition)
		--Lấy số dư đầu kỳ		
		Exec [dbo].[GetSDTK_VV] 0, @StartDate,@EndDate, @condition, 'Insert Into #tDauKyVv(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  

		--Lấy cấu trúc của cdvv
		SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
			INTO #tCuoiKyVv 
			FROM cdvv 
			WHERE 1 = 0	
		
		--Lấy số dư cuối kỳ
		Exec [dbo].[GetSDTK_VV] 1, @EndDate,@EndDate, @condition, 'Insert Into #tCuoiKyVv(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
		
		--select '########',* from #tCuoiKyVv
		--select * from cdtk where tk like '331%' and ma_dvcs like '%L04%'
		Select ma_vv into #tDauKyVvNot
			From #tCuoiKyVv
			Where ma_vv not in (Select ma_vv From #tDauKyVv)
						
		Select ma_vv into #tCuoiKyVvNot
			From #tDauKyVv
			Where ma_vv not in (Select ma_vv From #tCuoiKyVv)
		
		insert into #tDauKyVv (ma_vv) select ma_vv from #tDauKyVvNot
		
		insert into #tCuoiKyVv (ma_vv) select ma_vv from #tCuoiKyVvNot
		--select '#######tDauKyVv',* from #tDauKyVv
		--select '########tCuoiKyVv',* from #tCuoiKyVv
		SELECT 0 as a INTO #tPhatSinh
		Set @cmd = '
		Select ma_vv,
				MAx(ma_kh) as ma_kh,
				''2'' as fsort,
				isnull((select tk from dmtk where 1=0),'''') as tk,
				isnull((select tk from dmtk where 1=0),'''') as tk_du,
				Sum(isnull(ps_no,0)) as du_no,
				Sum(isnull(ps_co,0)) as du_co,
				Sum(isnull(ps_co_nt,0)) as du_co_nt,
				Sum(isnull(ps_no_nt,0)) as du_no_nt,
				isnull((select dien_giai from ct00 where 1=0),'''') as dien_giai,
				isnull((select dien_giai from ct00 where 1=0),'''') as dien_giai2
			Into #tPhatSinh_tmp
			From v_ct00
			WHERE (ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + ''') AND ' + @condition + 
			' Group by ma_vv;' +		
			'exec CopyColumnFromTable ''#tPhatSinh_tmp'', ''#tPhatSinh'' ;drop table #tPhatSinh_tmp;'
			
		print (@cmd)
		Exec (@cmd)
		
		Select ma_vv
			Into #tDauKyVvNotPs
			From #tPhatSinh
			Where ma_vv not in (Select ma_vv From #tDauKyVv)
					
		Select ma_vv
			Into #tCuoiKyVvNotPs
			From #tPhatSinh
			Where ma_vv not in (Select ma_vv From #tCuoiKyVv)	

		insert into #tDauKyVv(ma_vv) Select ma_vv From #tDauKyVvNotPs
		insert into #tCuoiKyVv(ma_vv) Select ma_vv From #tCuoiKyVvNotPs	
			
		Select  ma_vv, '2' as fsort
			Into #tPhatSinhNotDk
			From #tDauKyVv
			Where ma_vv not in (Select ma_vv From #tPhatSinh)		
			
		Insert into #tPhatSinh(ma_vv,fsort) Select ma_vv,fsort From #tPhatSinhNotDk
		
		Select ma_vv, '2' as fsort
			Into #tPhatSinhNotCk
			From #tCuoiKyVv
			Where ma_vv not in (Select ma_vv From #tPhatSinh)
	
		Insert into #tPhatSinh(ma_vv,fsort) select ma_vv,fsort From #tPhatSinhNotCk
		
		
		--Thêm cột vào table DauKy
		Alter Table #tDauKyVv Add dien_giai nvarchar(254)
		Alter Table #tDauKyVv Add dien_giai2 nvarchar(254)
		Alter Table #tDauKyVv Add fSort char(5)
		Update #tDauKyVv Set fsort = '1'	
		Update #tDauKyVv Set dien_giai = N'        Số dư đầu kỳ:'
		Update #tDauKyVv Set dien_giai2 = '        Opening balance:'
		
		--Thêm cột vào table DauKy
		Alter Table #tCuoiKyVv Add dien_giai nvarchar(254)
		Alter Table #tCuoiKyVv Add dien_giai2 nvarchar(254)
		Alter Table #tCuoiKyVv Add fSort char(5)
		Update #tCuoiKyVv Set fsort = '3'	
		Update #tCuoiKyVv Set dien_giai = N'        Số dư cuối kỳ:'
		Update #tCuoiKyVv Set dien_giai2 = '        Closing balance:'
		
		Update #tPhatSinh Set dien_giai = N'        Tổng ps trong kỳ:'
		Update #tPhatSinh Set dien_giai2 = N'        Total arising amount:'
		
		
		--Lấy tổng phát sinh nợ và có trong kỳ
--		declare @nTkPs_No_tk decimal(16,4), @nTkPs_co_tk decimal(16,4), @nTkPs_no_nt_tk decimal(16,4), @nTkPs_co_nt_tk decimal(16,4)
		
		Insert into #tPhatSinh(ma_vv,du_no,du_co,du_no_nt,du_co_nt,fsort,dien_giai,dien_giai2) 
			select ma_vv,isnull(du_no00,0), isnull(du_co00,0), isnull(du_no_nt00,0), isnull(du_co_nt00,0),fsort,dien_giai,dien_giai2
				From #tDauKyVv --where ma_vv not in (select ma_vv from #tPhatSinh)
				

		Insert into #tPhatSinh(ma_vv,du_no,du_co,du_no_nt,du_co_nt,fsort,dien_giai,dien_giai2)
			select ma_vv,isnull(du_no00,0), isnull(du_co00,0), isnull(du_no_nt00,0), isnull(du_co_nt00,0),fsort,dien_giai,dien_giai2
				From #tCuoiKyVv --where ma_vv not in (select ma_vv from #tPhatSinh)

		Select @nTkPs_No_tk = Sum(du_no), @nTkPs_co_tk = Sum(du_co), @nTkPs_no_nt_tk = Sum(du_no_nt), @nTkPs_co_nt_tk = Sum(du_co_nt)
			From #tPhatSinh where fsort = 2
		
		--select '################',* from #tPhatSinh
		Select ma_vv,
				isnull((select ma_kh from dmkh where 1=0),'') as ma_kh,					
				isnull((Select tk from dmtk where 1=0),'') as tk,
				isnull((Select tk from dmtk where 1=0),'') as tk_du,
				isnull((select du_no from #tPhatSinh where 1=0),0) as du_no,
				isnull((select du_co from #tPhatSinh where 1=0),0) as du_co,
				isnull((select du_no_nt from #tPhatSinh where 1=0),0) as du_no_nt,
				isnull((select du_co_nt from #tPhatSinh where 1=0),0) as du_co_nt,
				isnull((select dien_giai from #tPhatSinh where 1=0),'') as dien_giai,
				isnull((select dien_giai2 from #tPhatSinh where 1=0),'') as dien_giai2,
				'0' as fsort
			Into #tDmListVv
			From #tPhatSinh
			Group by ma_vv
		
		Update a Set a.dien_giai = RTRIM(b.ma_vv) + ' - ' +  b.ten_vv, a.dien_giai2 = RTRIM(b.ma_vv) + ' - ' + b.ten_vv2
			From #tDmListVv a, dmvv b
			Where a.ma_vv = b.ma_vv
			
		Insert into #tPhatSinh (ma_vv,ma_kh,tk,tk_du,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2,fsort)
			select ma_vv,ma_kh,tk,tk_du,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2,fsort
				From #tDmListVv

		--Tính Tổng ps trong kỳ
		select 0 as a into #glNkcsc
		
		set @cmd ='
		Select CAST(NULL as int) as stt, stt_rec,
				stt_rec0,
				stt_rec + stt_rec0 as rec_id,
				isnull((select dien_giai from v_ct00 where 1=0),'''') as ffilter,
				''5'' as fsort,
				isnull((select ma_ct_in from dmct where 1=0),'''') as ma_ct0,
				isnull((select stt_ct_nkc from dmct where 1=0),0) as stt_ct_nkc,
				ngay_ct0,
				ngay_lct,
				so_ct0,
				ngay_ct,
				so_ct,
				ma_dvcs,
				ma_vv,
				ma_kh,
				isnull((select ten_kh from dmkh where 1=0),'''') as ten_kh,
				isnull((select ten_kh2 from dmkh where 1=0),'''') as ten_kh2,
				tk_du,
				isnull(ps_no,0) as du_no,
				isnull(ps_co,0) as du_co,
				ma_nt,
				ty_gia,
				isnull(ps_no_nt,0) as du_no_nt,
				isnull(ps_co_nt,0) as du_co_nt,
				dien_giai,
				dien_giai as dien_giai2,
				ong_ba,
				ma_ct,
				ma_qs,
				isnull((select so_luong from ct71 where 1=0),0) as so_luong,
				isnull((select gia_nt from ct71 where 1=0),0) as gia_nt,
				isnull((select gia from ct70 where 1=0),0) as gia,
				isnull((select tien_nt from ct71 where 1=0),0) as tien_nt,
				isnull((select tien from ct71 where 1=0),0) as tien,
				tk,
				ct_nxt
			Into #glNkcsc_tmp
			From v_ct00
			WHERE (ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + ''') AND ' + @condition + 				
			';exec CopyColumnFromTable ''#glNkcsc_tmp'', ''#glNkcsc'' ;drop table #glNkcsc_tmp;'	

			print (@cmd)
			Exec (@cmd)
			
			Update a Set a.ma_ct0 = b.ma_ct_in, a.stt_ct_nkc = b.stt_ct_nkc
				From #glNkcsc a, dmct b
				Where a.ma_ct = b.ma_ct
				
			Update a Set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
				From #glNkcsc a INNER JOIN dmkh b
				ON a.ma_kh = b.ma_kh
							

			Select @nTkPs_no = Sum(du_no), @nTkPs_co = Sum(du_co), @nTkPs_no_nt = Sum(du_no_nt), @nTkPs_co_nt = Sum(du_co_nt)
				From #glNkcsc
			
			
			Set @nTotal_ps_no = @nTkPs_No_tk
			Set @nTotal_ps_no_nt = @nTkPs_No_nt_tk
			Set @nTotal_ps_co = @nTkPs_Co_tk
			Set @nTotal_ps_co_nt = @nTkPs_Co_nt_tk
			

			--Gán tên
			--Update a Set a.ma_ct0 = b.ma_ct_in, a.stt_ct_nkc = b.stt_ct_nkc
			--	From #glNkcsc a, dmct b
			--	Where a.ma_ct  = b.ma_ct
			
			--Update a Set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
			--	From #glNkcsc a, dmkh b
			--	Where a.ma_kh = b.ma_kh
				
			--Thêm các bản ghi dư đầu và dư cuối
			
			
			Insert into #glNkcsc (ma_vv,ma_kh,tk,tk_du,fsort,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2)
			select ma_vv,ma_kh,tk,tk_du,fsort,isnull(du_no,0),isnull(du_co,0),isnull(du_no_nt,0),isnull(du_co_nt,0),dien_giai,dien_giai2	
				From #tPhatSinh
				
			--Select @nTKPs_no_dk = SUM(isnull(du_no00,0)), @nTkPs_co_dk = SUM(isnull(du_co00,0)), @nTkPs_no_nt_dk = SUM(isnull(du_no_nt00,0)), @nTkPs_co_nt_dk = SUM(isnull(du_co_nt00,0))
			--	From #tDauKyVv
			--Select @nTkPs_no_ck = SUM(isnull(du_no00,0)), @nTkPs_co_ck = SUM(isnull(du_co00,0)), @nTkPs_no_nt_ck = SUM(isnull(du_no_nt00,0)), @nTkPs_co_nt_ck = SUM(isnull(du_co_nt00,0))
			--	From #tCuoiKyVv
			
			select @nTKPs_no_dk = isnull(SUM(du_no), 0), 
					@nTkPs_no_nt_dk = isnull(SUM(du_no_nt),0), 
					@nTkPs_co_dk = isnull(SUM(du_co),0), 
					@nTkPs_co_nt_dk = isnull(SUM(du_co_nt),0) 
					--tien = (select isnull(SUM(tien),0) from #glNkcscKh where fsort = 1), 
					--tien_nt = (select isnull(SUM(tien_nt),0) from #glNkcscKh where fsort = 1)
					from #glNkcsc where fsort = 1				
					
			select @nTkPs_no_ck = isnull(SUM(du_no), 0), 
					@nTkPs_no_nt_ck = isnull(SUM(du_no_nt),0), 
					@nTkPs_co_ck = isnull(SUM(du_co),0), 
					@nTkPs_co_nt_ck = isnull(SUM(du_co_nt),0)
					--tien = (select isnull(SUM(tien),0) from #glNkcscKh where fsort = 3), 
					--tien_nt = (select isnull(SUM(tien_nt),0) from #glNkcscKh where fsort = 3)
				from #glNkcsc where fsort = 2
				
			--Nếu Có khách hàng công nợ đầu kỳ và cuối kỳ phải được bù trừ cho nhau, ngược lại thì không
			
			--Đầu kỳ
			If  @nTkPs_no_dk - @nTkPs_co_dk > 0
			Begin
				Set @nTkPs_no_dk =  @nTkPs_no_dk - @nTkPs_co_dk
				Set @nTkPs_co_dk  = 0
			End
			Else
			Begin
				Set @nTkPs_co_dk =  @nTkPs_co_dk - @nTkPs_no_dk
				Set @nTkPs_no_dk = 0	
			End
			
			IF  @nTkPs_no_nt_dk - @nTkPs_co_nt_dk > 0
			Begin
				Set @nTkPs_no_nt_dk = @nTkPs_no_nt_dk - @nTkPs_co_nt_dk
				Set @nTkPs_co_nt_dk = 0
			End
			Else
			Begin
				Set @nTkPs_co_nt_dk = @nTkPs_co_nt_dk - @nTkPs_no_nt_dk
				Set @nTkPs_no_nt_dk = 0	
			End								
				
			-- Cuối kỳ
			
			If  @nTkPs_no_ck - @nTkPs_co_ck > 0
			Begin
				Set @nTkPs_no_ck =  @nTkPs_no_ck - @nTkPs_co_ck
				Set @nTkPs_co_ck  = 0
			End
			Else
			Begin
				Set @nTkPs_co_ck =  @nTkPs_co_ck - @nTkPs_no_ck
				Set @nTkPs_no_ck = 0	
			End
			
			If  @nTkPs_no_nt_ck - @nTkPs_co_nt_ck > 0
			Begin
				Set @nTkPs_no_nt_ck = @nTkPs_no_nt_ck - @nTkPs_co_nt_ck
				Set @nTkPs_co_nt_ck = 0
			End
			Else
			Begin
				Set @nTkPs_co_nt_ck = @nTkPs_co_nt_ck - @nTkPs_no_nt_ck
				Set @nTkPs_no_nt_ck = 0	
			End	
			
			Insert into #glNkcsc (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Số dư đầu kỳ:','        Opening balance:', isnull(ABS(@nTkPs_no_dk),0), isnull(ABS(@nTkPs_co_dk),0), isnull(ABS(@nTkPs_no_nt_dk),0), isnull(ABS(@nTkPs_co_nt_dk),0),-1,'0')
			
			Insert into #glNkcsc (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Tổng ps trong kỳ:','        Total arising amount:', isnull(ABS(@nTkPs_no_tk),0), isnull(ABS(@nTkPs_co_tk),0), isnull(ABS(@nTkPs_no_nt_tk),0), isnull(ABS(@nTkPs_co_nt_tk),0),-2,'0')				
							
			Set @nDu_cuoi_ky_co = (isnull(@nTkPs_co_dk,0) + isnull(@nTkPs_co_tk,0)) - (isnull(@nTkPs_no_dk,0) + isnull(@nTkPs_no_tk,0))
			Set @nDu_cuoi_ky_no = (isnull(@nTkPs_no_dk,0) + isnull(@nTkPs_no_tk,0)) - (isnull(@nTkPs_co_dk,0) + isnull(@nTkPs_co_tk,0))
			Set @nDu_cuoi_ky_nt_no	= (isnull(@nTkPs_no_nt_dk,0) + isnull(@nTkPs_no_nt_tk,0)) - (isnull(@nTkPs_co_nt_dk,0) + isnull(@nTkPs_co_nt_tk,0))
			Set @nDu_cuoi_ky_nt_co	= (isnull(@nTkPs_co_nt_dk,0) + isnull(@nTkPs_co_nt_tk,0)) - (isnull(@nTkPs_no_nt_dk,0) + isnull(@nTkPs_no_nt_tk,0))
								
			Set @nDu_cuoi_ky_co = CASE WHEN @nDu_cuoi_ky_co < 0 THEN 0 ELSE @nDu_cuoi_ky_co END
			Set @nDu_cuoi_ky_no = CASE WHEN @nDu_cuoi_ky_no < 0 THEN 0 ELSE @nDu_cuoi_ky_no END
			Set @nDu_cuoi_ky_nt_no	= CASE WHEN @nDu_cuoi_ky_nt_no < 0 THEN 0 ELSE @nDu_cuoi_ky_nt_no END
			Set @nDu_cuoi_ky_nt_co	= CASE WHEN @nDu_cuoi_ky_nt_co < 0 THEN 0 ELSE @nDu_cuoi_ky_nt_co END
			
			Insert into #glNkcsc (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Số dư cuối kỳ:','        Closing Balance:', isnull(ABS(@nDu_cuoi_ky_no),0), isnull(ABS(@nDu_cuoi_ky_co),0), isnull(ABS(@nDu_cuoi_ky_nt_no),0), isnull(ABS(@nDu_cuoi_ky_nt_co),0),-3,'0')							
		
		;WITH CTE
		AS
		(
			Select DISTINCT ma_vv,fsort,ngay_ct, so_ct, stt_rec
			From  #glNkcsc 
			WHERE stt_rec IS NOT NULL
		)
		Select ROW_NUMBER() OVER(PARTITION BY ma_vv ORDER BY ma_vv,fsort,ngay_ct, so_ct, stt_rec) as stt, 
			ma_vv, stt_rec
		INTO #NoTmp
		From  CTE
		
		
		;WITH CTE
		AS
		(
			Select ROW_NUMBER() OVER(PARTITION BY ma_vv,fsort,ngay_ct, so_ct, stt_rec 
				ORDER BY ma_vv,fsort,ngay_ct, so_ct, stt_rec, stt_rec0) as stt0, *
			From  #glNkcsc 
			WHERE stt_rec IS NOT NULL
		)
		UPDATE a SET stt = CASE WHEN a.stt0 = 1 THEN b.stt ELSE NULL END
			FROM CTE a JOIN #NoTmp b ON a.ma_vv = b.ma_vv AND a.stt_rec = b.stt_rec
			
		Select * from #glNkcsc			
			where (stt_ct_nkc <> -1 and stt_ct_nkc <> -2 and stt_ct_nkc <> -3) or stt_ct_nkc is null
			Order by ma_vv,fsort,ngay_ct, so_ct, stt_rec, stt_rec0
			
					
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcsc			
			where stt_ct_nkc = -1 
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcsc		
			where stt_ct_nkc = -2 
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcsc			
			where stt_ct_nkc = -3
			
	END
	ELSE
	
	
	
	
	
	
	
	--------------------------------------------------
	--- SỔ CHI TIẾT CÔNG NỢ KHÁCH HÀNG THEO VỤ VIỆC
	--------------------------------------------------
	BEGIN
		set @Condition = @condition + ' and tk like ''' + @tk + '%'' and ma_kh like ''' + @ma_kh + '%'' and ma_kh != '''' and ma_vv like ''' + @ma_vv + '%'' and ma_vv != ''''';
		--Lấy cấu trúc của cdvv
		SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
			INTO #tDauKykh 
			FROM cdvv 
			WHERE 1 = 0	

		
		print (@condition)
		--Lấy số dư đầu kỳ		
		Exec [dbo].[GetSDTK_KH] 0, @StartDate,@EndDate, @condition, 'Insert Into #tDauKykh(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  

		--Lấy cấu trúc của cdvv
		SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
			INTO #tCuoiKykh 
			FROM cdvv 
			WHERE 1 = 0	
		
		--Lấy số dư cuối kỳ
		Exec [dbo].[GetSDTK_KH] 1, @EndDate,@EndDate, @condition, 'Insert Into #tCuoiKykh(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
		
		Select ma_kh into #tDauKykhNot
			From #tCuoiKykh
			Where ma_kh not in (Select ma_kh From #tDauKykh)
			
		Select ma_kh into #tCuoiKykhNot
			From #tDauKykh
			Where ma_kh not in (Select ma_kh From #tCuoiKykh)
		
		insert into #tDauKykh (ma_kh) select ma_kh from #tDauKykhNot
		
		insert into #tCuoiKykh (ma_kh) select ma_kh from #tCuoiKykhNot
		
		SELECT 0 as a INTO #tPhatSinhKh
		Set @cmd = '
		Select ma_kh,
				MAx(ma_vv) as ma_vv,
				''2'' as fsort,
				isnull((select udt_tk from udt where 1=0),'''') as tk,
				isnull((select udt_tk from udt where 1=0),'''') as tk_du,
				Sum(isnull(ps_no,0)) as du_no,
				Sum(isnull(ps_co,0)) as du_co,
				Sum(isnull(ps_co_nt,0)) as du_co_nt,
				Sum(isnull(ps_no_nt,0)) as du_no_nt,
				isnull((select udt_ten_dien_giai from udt where 1=0),'''') as dien_giai,
				isnull((select udt_ten_dien_giai from udt where 1=0),'''') as dien_giai2
			Into #tPhatSinhKh_tmp
			From v_ct00
			WHERE (ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + ''') AND ' + @condition + 
			' Group by ma_kh;' +		
			'exec CopyColumnFromTable ''#tPhatSinhKh_tmp'', ''#tPhatSinhKh'' ;drop table #tPhatSinhKh_tmp;'
			
		print (@cmd)
		Exec (@cmd)
		
		Select ma_kh
			Into #tDauKykhNotPs
			From #tPhatSinhKh
			Where ma_kh not in (Select ma_kh From #tDauKykh)
					
		Select ma_kh
			Into #tCuoiKykhNotPs
			From #tPhatSinhKh
			Where ma_kh not in (Select ma_kh From #tCuoiKykh)	

		insert into #tDauKykh(ma_kh) Select ma_kh From #tDauKykhNotPs
		insert into #tCuoiKykh(ma_kh) Select ma_kh From #tCuoiKykhNotPs	
			
		Select  ma_kh, '2' as fsort
			Into #tPhatSinhKhNotDk
			From #tDauKykh
			Where ma_kh not in (Select ma_kh From #tPhatSinhKh)		
			
		Insert into #tPhatSinhKh(ma_kh,fsort) Select ma_kh,fsort From #tPhatSinhKhNotDk
		
		Select ma_kh, '2' as fsort
			Into #tPhatSinhKhNotCk
			From #tCuoiKykh
			Where ma_kh not in (Select ma_kh From #tPhatSinhKh)
	
		Insert into #tPhatSinhKh(ma_kh,fsort) select ma_kh,fsort From #tPhatSinhKhNotCk
		
			
		--Thêm cột vào table DauKy
		Alter Table #tDauKykh Add dien_giai nvarchar(254)
		Alter Table #tDauKykh Add dien_giai2 nvarchar(254)
		Alter Table #tDauKykh Add fSort char(5)
		Update #tDauKykh Set fsort = '1'	
		Update #tDauKykh Set dien_giai = N'        Số dư đầu kỳ:'
		Update #tDauKykh Set dien_giai2 = '        Opening balance:'
		
		--Thêm cột vào table DauKy
		Alter Table #tCuoiKykh Add dien_giai nvarchar(254)
		Alter Table #tCuoiKykh Add dien_giai2 nvarchar(254)
		Alter Table #tCuoiKykh Add fSort char(5)
		Update #tCuoiKykh Set fsort = '3'	
		Update #tCuoiKykh Set dien_giai = N'        Số dư cuối kỳ:'
		Update #tCuoiKykh Set dien_giai2 = '        Closing balance:'
		
		Update #tPhatSinhKh Set dien_giai = N'        Tổng ps trong kỳ:'
		Update #tPhatSinhKh Set dien_giai2 = N'        Total arising amount:'
		
		
		--Lấy tổng phát sinh nợ và có trong kỳ
--		declare @nTkPs_No_tk decimal(16,4), @nTkPs_co_tk decimal(16,4), @nTkPs_no_nt_tk decimal(16,4), @nTkPs_co_nt_tk decimal(16,4)
		
		Insert into #tPhatSinhKh(ma_kh,du_no,du_co,du_no_nt,du_co_nt,fsort,dien_giai,dien_giai2) 
			select ma_kh,isnull(du_no00,0), isnull(du_co00,0), isnull(du_no_nt00,0), isnull(du_co_nt00,0),fsort,dien_giai,dien_giai2
				From #tDauKykh --where ma_kh not in (select ma_kh from #tPhatSinhKh)
				

		Insert into #tPhatSinhKh(ma_kh,du_no,du_co,du_no_nt,du_co_nt,fsort,dien_giai,dien_giai2)
			select ma_kh,isnull(du_no00,0), isnull(du_co00,0), isnull(du_no_nt00,0), isnull(du_co_nt00,0),fsort,dien_giai,dien_giai2
				From #tCuoiKykh --where ma_kh not in (select ma_kh from #tPhatSinhKh)

		Select @nTkPs_No_tk = Sum(du_no), @nTkPs_co_tk = Sum(du_co), @nTkPs_no_nt_tk = Sum(du_no_nt), @nTkPs_co_nt_tk = Sum(du_co_nt)
			From #tPhatSinhKh where fsort = '2'

		--print'##########################'	
		Select ma_kh,
				isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv,					
				isnull((Select udt_tk from udt where 1=0),'') as tk,
				isnull((Select udt_tk from udt where 1=0),'') as tk_du,
				isnull((select du_no from #tPhatSinhKh where 1=0),0) as du_no,
				isnull((select du_co from #tPhatSinhKh where 1=0),0) as du_co,
				isnull((select du_no_nt from #tPhatSinhKh where 1=0),0) as du_no_nt,
				isnull((select du_co_nt from #tPhatSinhKh where 1=0),0) as du_co_nt,
				isnull((select dien_giai from #tPhatSinhKh where 1=0),'') as dien_giai,
				isnull((select dien_giai2 from #tPhatSinhKh where 1=0),'') as dien_giai2,
				'0' as fsort
			Into #tDmListkh
			From #tPhatSinhKh
			Group by ma_kh
		
		Update a Set a.dien_giai = RTRIM(b.ma_kh) + ' - ' +  b.ten_kh, a.dien_giai2 = RTRIM(b.ma_kh) + ' - ' + b.ten_kh2
			From #tDmListkh a, dmkh b
			Where a.ma_kh = b.ma_kh
			
		Insert into #tPhatSinhKh (ma_kh,ma_vv,tk,tk_du,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2,fsort)
			select ma_kh,ma_vv,tk,tk_du,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2,fsort
				From #tDmListkh

		--Tính Tổng ps trong kỳ
		select 0 as a into #glNkcscKh
		
		set @cmd ='
		Select CAST(NULL as int) as stt, stt_rec,
				stt_rec0,
				stt_rec + stt_rec0 as rec_id,
				isnull((select dien_giai from v_ct00 where 1=0),'''') as ffilter,
				''5'' as fsort,
				isnull((select udt_ma_ct from udt where 1=0),'''') as ma_ct0,
				isnull((select stt_ct_nkc from dmct where 1=0),0) as stt_ct_nkc,
				ngay_ct0,
				ngay_lct,
				so_ct0,
				ngay_ct,
				so_ct,
				ma_dvcs,
				ma_vv,
				ma_kh,
				isnull((select udt_ten_dien_giai from udt where 1=0),'''') as ten_vv,
				isnull((select udt_ten_dien_giai from udt where 1=0),'''') as ten_vv2,
				tk_du,
				isnull(ps_no,0) as du_no,
				isnull(ps_co,0) as du_co,
				ma_nt,
				ty_gia,
				isnull(ps_no_nt,0) as du_no_nt,
				isnull(ps_co_nt,0) as du_co_nt,
				dien_giai,
				dien_giai as dien_giai2,
				ong_ba,
				ma_ct,
				ma_qs,
				isnull((select udt_so_luong from udt where 1=0),0) as so_luong,
				isnull((select udt_gia_nt from udt where 1=0),0) as gia_nt,
				isnull((select udt_gia from udt where 1=0),0) as gia,
				isnull((select udt_tien_nt from udt where 1=0),0) as tien_nt,
				isnull((select udt_tien from udt where 1=0),0) as tien,
				tk,
				ct_nxt
			Into #glNkcscKh_tmp
			From v_ct00
			WHERE (ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + ''') AND ' + @condition + 				
			';exec CopyColumnFromTable ''#glNkcscKh_tmp'', ''#glNkcscKh'' ;drop table #glNkcscKh_tmp;'	

			print (@cmd)
			Exec (@cmd)
			
			--Update a Set a.ma_ct0 = b.ma_ct_in, a.stt_ct_nkc = b.stt_ct_nkc
			--	From #glNkcscKh a, dmct b
			--	Where a.ma_ct = b.ma_ct
				
			--Update a Set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
			--	From #glNkcscKh a, dmvv b
			--	Where a.ma_vv = b.ma_vv
							

			Select @nTkPs_no = Sum(du_no), @nTkPs_co = Sum(du_co), @nTkPs_no_nt = Sum(du_no_nt), @nTkPs_co_nt = Sum(du_co_nt)
				From #glNkcscKh
			
			Set @nTotal_ps_no = @nTkPs_No_tk
			Set @nTotal_ps_no_nt = @nTkPs_No_nt_tk
			Set @nTotal_ps_co = @nTkPs_Co_tk
			Set @nTotal_ps_co_nt = @nTkPs_Co_nt_tk
			

			--Gán tên
			Update a Set a.ma_ct0 = b.ma_ct_in, a.stt_ct_nkc = b.stt_ct_nkc
				From #glNkcscKh a, dmct b
				Where a.ma_ct  = b.ma_ct
			
			Update a Set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
				From #glNkcscKh a, dmvv b
				Where a.ma_vv = b.ma_vv
				
			--Thêm các bản ghi dư đầu và dư cuối
			Insert into #glNkcscKh (ma_vv,ma_kh,tk,tk_du,fsort,du_no,du_co,du_no_nt,du_co_nt,dien_giai,dien_giai2)
			select ma_vv,ma_kh,tk,tk_du,fsort,isnull(du_no,0),isnull(du_co,0),isnull(du_no_nt,0),isnull(du_co_nt,0),dien_giai,dien_giai2	
				From #tPhatSinhKh
			
			
			--Select @nTKPs_no_dk = isnull(du_no00,0), @nTkPs_co_dk = isnull(du_co00,0), @nTkPs_no_nt_dk = isnull(du_no_nt00,0), @nTkPs_co_nt_dk = isnull(du_co_nt00,0)
			--	From #tDauKykh
			--Select @nTkPs_no_ck = isnull(du_no00,0), @nTkPs_co_ck = isnull(du_co00,0), @nTkPs_no_nt_ck = isnull(du_no_nt00,0), @nTkPs_co_nt_ck = isnull(du_co_nt00,0)
			--	From #tCuoiKykh
			 
			 select @nTKPs_no_dk = isnull(SUM(du_no), 0), 
					@nTkPs_no_nt_dk = isnull(SUM(du_no_nt),0), 
					@nTkPs_co_dk = isnull(SUM(du_co),0), 
					@nTkPs_co_nt_dk = isnull(SUM(du_co_nt),0) 
					--tien = (select isnull(SUM(tien),0) from #glNkcscKh where fsort = 1), 
					--tien_nt = (select isnull(SUM(tien_nt),0) from #glNkcscKh where fsort = 1)
					from #glNkcscKh where fsort = 1				
					
			select @nTkPs_no_ck = isnull(SUM(du_no), 0), 
					@nTkPs_no_nt_ck = isnull(SUM(du_no_nt),0), 
					@nTkPs_co_ck = isnull(SUM(du_co),0), 
					@nTkPs_co_nt_ck = isnull(SUM(du_co_nt),0)
					--tien = (select isnull(SUM(tien),0) from #glNkcscKh where fsort = 3), 
					--tien_nt = (select isnull(SUM(tien_nt),0) from #glNkcscKh where fsort = 3)
				from #glNkcscKh where fsort = 3
		
			--Nếu Có khách hàng công nợ đầu kỳ và cuối kỳ phải được bù trừ cho nhau, ngược lại thì không
			
			--Đầu kỳ
			-- Cuối kỳ
			
			If  @nTkPs_no_dk - @nTkPs_co_dk > 0
			Begin
				Set @nTkPs_no_dk =  @nTkPs_no_dk - @nTkPs_co_dk
				Set @nTkPs_co_dk  = 0
			End
			Else
			Begin
				Set @nTkPs_co_dk =  @nTkPs_co_dk - @nTkPs_no_dk
				Set @nTkPs_no_dk = 0	
			End
			
			IF  @nTkPs_no_nt_dk - @nTkPs_co_nt_dk > 0
			Begin
				Set @nTkPs_no_nt_dk = @nTkPs_no_nt_dk - @nTkPs_co_nt_dk
				Set @nTkPs_co_nt_dk = 0
			End
			Else
			Begin
				Set @nTkPs_co_nt_dk = @nTkPs_co_nt_dk - @nTkPs_no_nt_dk
				Set @nTkPs_no_nt_dk = 0	
			End								
				
			-- Cuối kỳ
			
			If  @nTkPs_no_ck - @nTkPs_co_ck > 0
			Begin
				Set @nTkPs_no_ck =  @nTkPs_no_ck - @nTkPs_co_ck
				Set @nTkPs_co_ck  = 0
			End
			Else
			Begin
				Set @nTkPs_co_ck =  @nTkPs_co_ck - @nTkPs_no_ck
				Set @nTkPs_no_ck = 0	
			End
			
			If  @nTkPs_no_nt_ck - @nTkPs_co_nt_ck > 0
			Begin
				Set @nTkPs_no_nt_ck = @nTkPs_no_nt_ck - @nTkPs_co_nt_ck
				Set @nTkPs_co_nt_ck = 0
			End
			Else
			Begin
				Set @nTkPs_co_nt_ck = @nTkPs_co_nt_ck - @nTkPs_no_nt_ck
				Set @nTkPs_no_nt_ck = 0	
			End	
			
			---------
			
			
			Insert into #glNkcscKh (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Số dư đầu kỳ:','        Opening balance:', ABS(@nTkPs_no_dk), ABS(@nTkPs_co_dk), ABS(@nTkPs_no_nt_dk), ABS(@nTkPs_co_nt_dk),-1,'0')
			
			Insert into #glNkcscKh (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Tổng ps trong kỳ:','        Total arising amount:', ABS(@nTkPs_no_tk), ABS(@nTkPs_co_tk), ABS(@nTkPs_no_nt_tk), ABS(@nTkPs_co_nt_tk),-2,'0')				
												
			Set @nDu_cuoi_ky_co = (isnull(@nTkPs_co_dk,0) + isnull(@nTkPs_co_tk,0)) - (isnull(@nTkPs_no_dk,0) + isnull(@nTkPs_no_tk,0))
			Set @nDu_cuoi_ky_no = (isnull(@nTkPs_no_dk,0) + isnull(@nTkPs_no_tk,0)) - (isnull(@nTkPs_co_dk,0) + isnull(@nTkPs_co_tk,0))
			Set @nDu_cuoi_ky_nt_no	= (isnull(@nTkPs_no_nt_dk,0) + isnull(@nTkPs_no_nt_tk,0)) - (isnull(@nTkPs_co_nt_dk,0) + isnull(@nTkPs_co_nt_tk,0))
			Set @nDu_cuoi_ky_nt_co	= (isnull(@nTkPs_co_nt_dk,0) + isnull(@nTkPs_co_nt_tk,0)) - (isnull(@nTkPs_no_nt_dk,0) + isnull(@nTkPs_no_nt_tk,0))
								
			Set @nDu_cuoi_ky_co = CASE WHEN @nDu_cuoi_ky_co < 0 THEN 0 ELSE @nDu_cuoi_ky_co END
			Set @nDu_cuoi_ky_no = CASE WHEN @nDu_cuoi_ky_no < 0 THEN 0 ELSE @nDu_cuoi_ky_no END
			Set @nDu_cuoi_ky_nt_no	= CASE WHEN @nDu_cuoi_ky_nt_no < 0 THEN 0 ELSE @nDu_cuoi_ky_nt_no END
			Set @nDu_cuoi_ky_nt_co	= CASE WHEN @nDu_cuoi_ky_nt_co < 0 THEN 0 ELSE @nDu_cuoi_ky_nt_co END
						
			Insert into #glNkcscKh (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
				Values(N'        Số dư cuối kỳ:','        Closing Balance:', isnull(ABS(@nDu_cuoi_ky_no),0), isnull(ABS(@nDu_cuoi_ky_co),0), isnull(ABS(@nDu_cuoi_ky_nt_no),0), isnull(ABS(@nDu_cuoi_ky_nt_co),0),-3,'0')							
				
			--Insert into #glNkcscKh (dien_giai,dien_giai2,du_no,du_co,du_no_nt,du_co_nt,stt_ct_nkc,fsort)
			--	Values(N'        Số dư cuối kỳ:','        Closing Balance:', ABS(@nTkPs_no_ck), ABS(@nTkPs_co_ck), ABS(@nTkPs_no_nt_ck), ABS(@nTkPs_co_nt_ck),-3,'0')				

		
		;WITH CTE
		AS
		(
			Select DISTINCT ma_kh,fsort,ngay_ct, so_ct, stt_rec
			From  #glNkcscKh 
			WHERE stt_rec IS NOT NULL
		)
		Select ROW_NUMBER() OVER(PARTITION BY ma_kh ORDER BY ma_kh,fsort,ngay_ct, so_ct, stt_rec) as stt, 
			ma_kh, stt_rec
		INTO #NoTmpKH
		From  CTE
		
		
		;WITH CTE
		AS
		(
			Select ROW_NUMBER() OVER(PARTITION BY ma_kh,fsort,ngay_ct, so_ct, stt_rec 
				ORDER BY ma_kh,fsort,ngay_ct, so_ct, stt_rec, stt_rec0) as stt0, *
			From  #glNkcscKh 
			WHERE stt_rec IS NOT NULL
		)
		UPDATE a SET stt = CASE WHEN a.stt0 = 1 THEN b.stt ELSE NULL END
			FROM CTE a JOIN #NoTmpKH b ON a.ma_kh = b.ma_kh AND a.stt_rec = b.stt_rec
			
		Select * from #glNkcscKh			
			where (stt_ct_nkc <> -1 and stt_ct_nkc <> -2 and stt_ct_nkc <> -3) or stt_ct_nkc is null
			Order by ma_kh,fsort,ngay_ct, so_ct, stt_rec, stt_rec0
			
		--select * into #totalkh from #glNkcscKh
		
		--Update tổng cộng		
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcscKh			
			where stt_ct_nkc = -1 
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcscKh			
			where stt_ct_nkc = -2 
		Select isnull(du_no, 0) as du_no, isnull(du_no_nt,0) as du_no_nt, isnull(du_co,0) as du_co, isnull(du_co_nt,0) as du_co_nt, dien_giai,dien_giai2,ma_ct,stt_ct_nkc,fsort, isnull(tien,0) as tien, isnull(tien_nt,0) as tien_nt from #glNkcscKh			
			where stt_ct_nkc = -3
	END
	------------------------------------
	
END


