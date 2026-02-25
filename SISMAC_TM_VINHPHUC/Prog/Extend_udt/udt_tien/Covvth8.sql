IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Covvth8' AND type = 'P')
 DROP PROCEDURE [Covvth8]

GO
 CREATE PROCEDURE [dbo].[Covvth8]
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @ngay_ct0 as varchar(10), @cmd as nvarchar(max)
	Declare @keyvv as nvarchar(max), @keyPsDk as nvarchar(max), @key as nvarchar(max),
			@stk_vt as nvarchar(max), @ptk_vt as nvarchar(max)
	Select @ngay_ct0 = Convert(varchar(10), dbo.GetStartDate(@ngay_ct1), 112)
	
	Set @cmd = ''
	Set @keyvv = ' 1=1 '
	Set @keyPsDk = ' 1=1 '
	Set @key = ' 1=1 '
	Set @ptk_vt = '152,153,155,157'
	
	Select ltrim(rtrim(items)) as items Into #TableAdvance
	From dbo.SplitString(@advance, 'and')
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_vv%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_vv%' 
	End
	else
	Begin
		Set @key = @key + ' and ltrim(rtrim(IsNull(ma_vv, ''''))) <> '''' '
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_vv1%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'nh_vv1%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_vv2%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'nh_vv2%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_vv3%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'nh_vv3%' 
	End
	
	if @key <> ' 1=1 '
	Begin
		Set @key = @key + ' and (ma_vv in (Select ma_vv From dmvv Where ' + @key + ')) '
	End
	print @keyvv
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_dvcs%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_dvcs%' 
		Select @keyvv = @keyvv + ' and ' +  items From #TableAdvance Where items like 'ma_dvcs%' 
	End
	print @keyvv
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_kho%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_kho%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_kh%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_kh%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_nx%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_nx%' 
	End
	
	Set @stk_vt = ' and (tk_vt LIKE ''' + Replace(Replace(@ptk_vt, ' ', ''), ',', '%'' OR tk_vt LIKE ''') + '%'')'	
	Set @KeyPsDk = @key + ' and (ngay_ct between ''' + @ngay_ct0 + ''' and DateAdd(day, -1, ''' + @ngay_ct1 + ''')) ' + @stk_vt
	Set @key = @key + ' and (ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''') ' + @stk_vt
	
	--Select @keyvv
	--Select @KeyPsDk
	--Select @key
--Lay so luy ke dau ky
	Select 0 as a Into #lkdkTmp
	Set @cmd = 'SELECT ma_vv, ma_dvcs, ma_vt, ma_vt as ma_vt1, 
					   sl_lk + ISNULL(sl00, 0) as sl_lkdk, 
					   tien_lk + ISNULL(tien00, 0) as tien_lkdk, 
					   tien_lk_nt + ISNULL(tien_nt00, 0) as t_lkdk_nt 
				INTO #lkdkTmp1
				FROM lkvtsxxl 
				WHERE ' + @keyvv + ' AND 
					 (ABS(IsNull(sl_lk, 0)) + ABS(IsNull(sl00, 0)) + ABS(IsNull(tien_lk, 0)) + ABS(IsNull(tien_lk_nt, 0)) + ABS(IsNull(tien00, 0)) + ABS(IsNull(tien_nt00, 0)) ) <> 0
					 and nam = YEAR(''' + @ngay_ct0 + ''')
				ORDER BY ma_vv;
				Exec CopyColumnFromTable  ''#lkdkTmp1'', ''#lkdkTmp'' '
				--print @cmd
	Exec sp_executesql @cmd
	PRINT @cmd
		print 'aaaaaaaaaaa'

--Lay phat sinh dau ky		
	Select 0 as a Into #PsDkTmp
	Set @cmd = 'SELECT 	ma_vv, ma_vt, ma_vt as ma_vt1, 
						sum(sl_xuat - sl_nhap) AS sl_lkdk, 
						sum(tien_xuat - tien_nhap) AS tien_lkdk, 
						sum(tien_nt_x - tien_nt_n) AS t_lkdk_nt 
				Into #PsDkTmp1
				FROM ct70 
				WHERE ' + @keyPsDk + '
				GROUP BY ma_vv, ma_vt ;
				Exec CopyColumnFromTable  ''#PsDkTmp1'', ''#PsDkTmp'''
	Exec sp_executesql @cmd
	
	Insert Into #lkdkTmp(ma_vv,ma_dvcs,ma_vt,ma_vt1,sl_lkdk,tien_lkdk,t_lkdk_nt)
	Select ma_vv,'',ma_vt,ma_vt1,sl_lkdk,tien_lkdk,t_lkdk_nt 
	From #PsDkTmp
	
--Lay phat sinh trong ky
	Select 0 as a Into #tInbcnxbkDetail
	Set @cmd = 'SELECT stt_rec, 
					   IsNull((Select udt_ma_ct From udt Where 1=0), '''') as ma_ct0,
					   IsNull((Select stt_ct_nkc From dmct Where 1=0), 0) as stt_ct_nkc,
					   ngay_ct, so_ct, ma_kh, 
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_kh,
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_kh2,
					   ma_vv, 
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_vv,
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_vv2,
					   ma_nx, ma_kho, ma_vt, ma_vt as ma_vt1, 
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_vt,
					   IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_vt2,
					   IsNull((Select udt_dvt From udt Where 1=0), NULL) as dvt,
					   sl_xuat, sl_nhap, tien_xuat, tien_nhap, tien_nt_x, tien_nt_n, 
					   IsNull((Select udt_so_luong From udt Where 1=0), 0) as sl_lkdk,
					   IsNull((Select udt_tien From udt Where 1=0), 0) as tien_lkdk,	 
					   IsNull((Select udt_tien_nt From udt Where 1=0), 0) as t_lkdk_nt,	
					   sl_xuat - sl_nhap as so_luong,
					   gia, gia_nt, 
					   tien_xuat - tien_nhap as tien,
					   tien_nt_x - tien_nt_n as tien_nt,
					   IsNull((Select udt_so_luong From udt Where 1=0), 0) as sl_lkck,
					   IsNull((Select udt_tien From udt Where 1=0), 0) as tien_lkck,	 
					   IsNull((Select udt_tien_nt From udt Where 1=0), 0) as t_lkck_nt,	
					   ma_nt, ty_gia, dien_giai, ma_ct, tk_vt, ma_dvcs 
				INTO #tInbcnxbkDetailTmp
				FROM ct70 
				WHERE ' + @key + '
				ORDER BY stt_rec ;
				Exec CopyColumnFromTable  ''#tInbcnxbkDetailTmp'', ''#tInbcnxbkDetail'' '
	Exec sp_executesql @cmd
	
	Insert Into #tInbcnxbkDetail(ma_vv,ma_dvcs,ma_vt,ma_vt1,sl_lkdk,tien_lkdk,t_lkdk_nt)
	Select ma_vv,ma_dvcs,ma_vt,ma_vt1,sl_lkdk,tien_lkdk,t_lkdk_nt
	From #lkdkTmp
	
	Exec SetNullToDefaultValueOfTempDb '#tInbcnxbkDetail'
	
	Update #tInbcnxbkDetail Set sl_lkck = sl_lkdk + so_Luong,
								tien_lkck = tien_lkdk + tien,
								t_lkck_nt = t_lkdk_nt + tien_nt
	
	Update #tInbcnxbkDetail	Set ma_ct0 = b.ma_ct_in, stt_ct_nkc = b.stt_ct_nkc,
								ten_kh = c.ten_kh, ten_kh2 = c.ten_kh2,
								ten_vt = d.ten_vt, ten_vt2 = d.ten_vt2, dvt = d.dvt
	From #tInbcnxbkDetail a left join dmct b on a.ma_ct = b.ma_ct
							left join dmkh c on a.ma_kh = c.ma_kh
							left join dmvt d on a.ma_vt = d.ma_vt
							
	
	SELECT Cast(0 as int) as ftag, ma_vv,
		   IsNull((Select udt_ma_vt From udt Where 1=0), '') as ma_vt,
		   IsNull((Select udt_ma_vt From udt Where 1=0), '') as ma_vt1,
   		   Max(ten_vt) as ten_vt, Max(ten_vt2) as ten_vt2, 
   		   SUM(tien) AS tien, 
		   SUM(tien_nt) AS tien_nt, 
		   IsNull((Select udt_dvt From udt Where 1=0), NULL) as dvt,
		   sum(so_luong) as so_luong, 
		   sum(sl_lkdk) as sl_lkdk, 
		   Sum(tien_lkdk) as tien_lkdk, 
		   Sum(t_lkdk_nt) as t_lkdk_nt, 
		   sum(sl_lkck) as sl_lkck, 
		   Sum(tien_lkck) as tien_lkck, 
		   Sum(t_lkck_nt) as t_lkck_nt
	INTO #tInbcnxbkMaster
	FROM #tInbcnxbkDetail 
	GROUP BY ma_vv 
	ORDER BY ma_vv
	
	Update #tInbcnxbkMaster Set so_luong = 0, sl_lkdk = 0, sl_lkck = 0

	Update #tInbcnxbkMaster Set ten_vt = rtrim(b.ma_vv) + ' - ' + rtrim(b.ten_vv),
								ten_vt2 = rtrim(b.ma_vv) + ' - ' + rtrim(b.ten_vv2)
	From #tInbcnxbkMaster a left join dmvv b on a.ma_vv = b.ma_vv
	
	SELECT Cast (3 as int) as ftag, 
		   Max(ma_vv) as ma_vv, Max(ma_vt1) as ma_vt1, Max(ma_vt) as ma_vt,
		   Max(dvt) as dvt, Max(ten_vt) as ten_vt, Max(ten_vt2) as ten_vt2,
		   SUM(tien) AS tien, SUM(tien_nt) AS tien_nt, sum(so_luong) as so_luong, 
		   sum(sl_lkdk) as sl_lkdk, 
		   Sum(tien_lkdk) as tien_lkdk, 
		   Sum(t_lkdk_nt) as t_lkdk_nt, 
		   sum(sl_lkck) as sl_lkck, 
		   Sum(tien_lkck) as tien_lkck, 
		   Sum(t_lkck_nt) as t_lkck_nt 
	INTO #t_vttmp
	FROM #tInbcnxbkDetail 
	GROUP BY ma_vv, ma_vt1 
	
	Update #t_vttmp Set ma_vt = ma_vt1
	
	Exec getfieldlist '#t_vttmp'	
	
	Insert Into #tInbcnxbkMaster(ftag,ma_vv,ma_vt1,ma_vt,dvt,ten_vt,ten_vt2,tien,tien_nt,so_luong,sl_lkdk,tien_lkdk,t_lkdk_nt,sl_lkck,tien_lkck,t_lkck_nt)	
	Select ftag,ma_vv,ma_vt1,ma_vt,dvt,ten_vt,ten_vt2,tien,tien_nt,so_luong,sl_lkdk,tien_lkdk,t_lkdk_nt,sl_lkck,tien_lkck,t_lkck_nt
	From #t_vttmp
	
	Exec SetNullToDefaultValueOfTempDb '#tInbcnxbkMaster'
	
	Select Row_number() OVER (PARTITION BY ma_vv Order by ma_vt) as stt ,* 
	Into #Result
	From #tInbcnxbkMaster	 
	Order By ma_vv + ma_vt1

	Update #Result Set stt = stt - 1
	Update #Result Set stt = null Where ftag = 0
	Update #Result Set so_luong = null, sl_lkdk = null, sl_lkck = null Where ftag = 0
	
	Select Sum(tien) as t_tien, Sum(tien_lkdk) as t_tien_lkdk, Sum(tien_lkck) as t_tien_lkck,
		   Sum(tien_nt) as t_tien_nt, Sum(t_lkdk_nt) as t_lkdk_nt, Sum(t_lkck_nt) as t_lkck_nt
	From #Result
	Where ftag = 0
	
	Select * From #Result
	Select * From #tInbcnxbkDetail--Filter lai theo ma_vv va ma_vt o client
	Where ABS(isnull(tien, 0)) + ABS(isnull(tien_nt, 0)) <> 0
	Order By ngay_ct, so_ct
	
END

