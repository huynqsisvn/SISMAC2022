IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDLK1' AND type = 'P')
 DROP PROCEDURE [COTDLK1]

GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
--Exec [dbo].[COTDLK1] '20140101', '20141231', '', 2, ' 1=1 AND (ps_co <> 0 or ps_co_nt <> 0) and ma_dvcs like ''CTY%'' and (ma_kh like ''118%'')'
CREATE PROCEDURE [dbo].[COTDLK1]
	@ngay_ct1	varchar(8),
	@ngay_ct2	varchar(8),
	@tk			udt_para_ma_dm,
	@noco		int,	
	@advance	nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare  @Nam udt_nam
	Declare @ngay_ct0 as varchar(10), @ngay_ky1 as varchar(10)
	Declare @key as nvarchar(max), @key1 as nvarchar(max), @key_detail as nvarchar(max), @key_tk as nvarchar(max)
	Declare @cmd as nvarchar(max)	
	
	Set @nam = year(@ngay_ct1)
	Select @ngay_ct0 = Convert(varchar(10), dbo.GetStartDate(@ngay_ct1), 112)
	Select Top 1 @ngay_ky1 = Convert(varchar(10), ngay_ky1, 112) From dmstt
	Set @key = ' 1=1 '
	Set @key1 = ' 1=1 '
	Set @key_detail = ' 1=1 and (ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''') '
	Set @key_tk = null
	Set @cmd = ''	
	Select @key_tk = COALESCE(@key_tk + ',', '') + rtrim(tk_lktd) 
	From dmtklktd
	Where tk_lktd like @tk + '%' and no_co = @noco

	if(ltrim(rtrim(@key_tk)) = '' or @key_tk is null)
	Begin
		Set @key = ' 1=0 '
	End
	else
	Begin
		Set @key = '(tk LIKE ''' + Replace(Replace(@key_tk, ' ', ''), ',', '%'' OR tk LIKE ''') + '%'')'	
	End
	Set @key1 = @key
	
	Select ltrim(rtrim(items)) as items Into #TableAdvance
	From dbo.SplitString(@advance, 'and')
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%ma_nt%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%ma_nt%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like '%ma_nt%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%ma_ct%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%ma_ct%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like '%ma_ct%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%so_ct1%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%so_ct1%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like '%so_ct1%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%so_ct2%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%so_ct2%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like '%so_ct2%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%dien_giai%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%dien_giai%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like '%dien_giai%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%ma_kh%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_kh%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like 'ma_kh%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like '%ma_td%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like '%ma_td%' 
		Select @key1 = @key1 + ' and ' +  items From #TableAdvance Where items like '%ma_td%' 
	End
	else
	Begin
		Set @key = @key + ' and ltrim(rtrim(IsNull(ma_td, ''''))) <> '''' '
		Set @key1 = @key1 + ' and ltrim(rtrim(IsNull(ma_td, ''''))) <> '''' '
	End
	
	Declare @key_nh_td as nvarchar(max)
	Set @key_nh_td = ' 1=1 '
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_td1%'))
	Begin
		Select @key_nh_td = @key_nh_td + ' and ' +  items From #TableAdvance Where items like 'nh_td1%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_td2%'))
	Begin
		Select @key_nh_td = @key_nh_td + ' and ' +  items From #TableAdvance Where items like 'nh_td2%' 
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'nh_td3%'))
	Begin
		Select @key_nh_td = @key_nh_td + ' and ' +  items From #TableAdvance Where items like 'nh_td3%' 
	End
	
	if @key_nh_td <> ' 1=1 '
	Begin
		Set @key = @key + ' and (ma_td in (Select ma_td From dmtd Where ' + @key_nh_td + ')) '
		Set @key1 = @key1 + ' and (ma_td in (Select ma_td From dmtd Where ' + @key_nh_td + ')) '
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'tk_du%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'tk_du%' 
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like 'tk_du%' 
	End
	

	if @noco = 1
	Begin
		Set @key = @key + ' and (ps_no <> 0 or ps_no_nt <> 0)'
		Set @key_detail = @key_detail + ' and (ps_no <> 0 or ps_no_nt <> 0)'
	End
	
	if @noco = 2
	Begin
		Set @key = @key + ' and (ps_co <> 0 or ps_co_nt <> 0)'
		Set @key_detail = @key_detail + ' and (ps_co <> 0 or ps_co_nt <> 0)'
	End
	
	if(Exists(Select 1 From #TableAdvance Where ltrim(rtrim(items)) like 'ma_dvcs%'))
	Begin
		Select @key = @key + ' and ' +  items From #TableAdvance Where items like 'ma_dvcs%' 
		Select @key1 = @key1 + ' and ' +  items From #TableAdvance Where items like 'ma_dvcs%'
		Select @key_detail = @key_detail + ' and ' +  items From #TableAdvance Where items like 'ma_dvcs%' 
	End
	
	print @key1
		
--Lay tu luy ke tu do 
	Select 0 as a Into #lktd_tmp
	Set @cmd = 'Select ''2'' as fsort, tk, ma_td, 
						sum(lk_no_nt) as ps_no_nt00, sum(lk_no) as ps_no00, 
						sum(lk_co_nt) as ps_co_nt00, sum(lk_co) as ps_co00,
						sum(lk_no_nt1) as ps_no_nt01, sum(lk_no1) as ps_no01, 
						sum(lk_co_nt1) as ps_co_nt01, sum(lk_co1) as ps_co01 
				Into #lktd_tmp1
				From lktd
				Where ' + @key1 + ' and nam = ' + Cast(@nam as varchar) + '
				Group By tk, ma_td;
				Exec CopyColumnFromTable  ''#lktd_tmp1'', ''#lktd_tmp''  '
	Exec sp_executesql @cmd


--Lay so tu dau nam	
	Select 0 as a Into #dau_ki_tmp
	Set @cmd = 'Select ''2'' as fsort, 
						tk, ma_td, 
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_td,
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_td2,
						SUM(ps_no) AS ps_no1, 
						SUM(ps_co) AS ps_co1, 
						SUM(ps_no_nt) AS ps_no_nt1, 
						SUM(ps_co_nt) AS ps_co_nt1
				Into #dau_ki_tmp1
				From v_Cotdlk1
				Where ' + @key + ' and (ngay_ct between ''' + @ngay_ct0 + ''' and DateAdd(day, -1, ''' + @ngay_ct1 + ''')) 
							AND ngay_ct >= ''' + @ngay_ky1 + '''
				Group By tk,ma_td ;
				Exec CopyColumnFromTable  ''#dau_ki_tmp1'', ''#dau_ki_tmp'' '
	Exec sp_executesql @cmd
	--0
	--Select '#dau_ki_tmp' as '#dau_ki_tmp', * From #dau_ki_tmp
	
-- Tinh phat sinh tu dau nam
	Select 0 as a Into #psinh_tmp
	Set @cmd = ' Select ''2'' as fsort, 
						tk, ma_td, 
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_td,
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_td2,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_no_nt00,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_co_nt00,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_no00,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_co00,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_no_nt01,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_co_nt01,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_no01,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_co01,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_no_nt1,
						IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_co_nt1,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_no1,
						IsNull((Select udt_tien From udt Where 1=0), 0) as ps_co1,
						SUM(ps_no) AS ps_no, 
						SUM(ps_co) AS ps_co, 
						SUM(ps_no_nt) AS ps_no_nt, 
						SUM(ps_co_nt) AS ps_co_nt 
					Into #psinh_tmp1
					From ct00 
					Where ' + @key + ' and (ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''')
					Group By tk,ma_td;
					Exec CopyColumnFromTable  ''#psinh_tmp1'', ''#psinh_tmp'' '
	Exec sp_executesql @cmd
	--0
	--Select '#psinh_tmp' as '#psinh_tmp', * From #psinh_tmp
	
-- Ket qua
	Insert Into #psinh_tmp(fsort,tk,ma_td,ten_td,ten_td2,ps_no_nt00,ps_co_nt00,ps_no00,ps_co00,ps_no_nt01,ps_co_nt01,ps_no01,ps_co01,ps_no_nt1,ps_co_nt1,ps_no1,ps_co1,ps_no,ps_co,ps_no_nt,ps_co_nt)
					Select fsort,tk,ma_td,'','',ps_no_nt00,ps_co_nt00,ps_no00,ps_co00,ps_no_nt01,ps_co_nt01,ps_no01,ps_co01,0,0,0,0,0,0,0,0
					From #lktd_tmp
	
	Insert Into #psinh_tmp(fsort,tk,ma_td,ten_td,ten_td2,ps_no_nt00,ps_co_nt00,ps_no00,ps_co00,ps_no_nt01,ps_co_nt01,ps_no01,ps_co01,ps_no_nt1,ps_co_nt1,ps_no1,ps_co1,ps_no,ps_co,ps_no_nt,ps_co_nt)					
					Select fsort,tk,ma_td,ten_td,ten_td2,0,0,0,0,0,0,0,0,ps_no_nt1,ps_co_nt1,ps_no1,ps_co1,0,0,0,0
					From #dau_ki_tmp
	
	Select  max(fsort) as fsort, tk, ma_td, max(ten_td) as ten_td, max(ten_td2) as ten_td2, 
			sum(ps_no00) as ps_no00, 
			sum(ps_co00) as ps_co00, 
			SUM(ps_no_nt00) AS ps_no_nt00, 
			SUM(ps_co_nt00) AS ps_co_nt00,
			sum(ps_no1 + ps_no01) as ps_no1, 
			sum(ps_co1 + ps_co01) as ps_co1, 
			SUM(ps_no_nt1 + ps_no_nt01) AS ps_no_nt1, 
			SUM(ps_co_nt1 + ps_co_nt01) AS ps_co_nt1,
			sum(isnull(ps_no,0)) as ps_no, 
			sum(isnull(ps_co,0)) as ps_co, 
			SUM(isnull(ps_no_nt,0)) AS ps_no_nt, 
			SUM(isnull(ps_co_nt,0)) AS ps_co_nt,
			IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_no_nt20,
			IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_co_nt20,
			IsNull((Select udt_tien From udt Where 1=0), 0) as ps_no20,
			IsNull((Select udt_tien From udt Where 1=0), 0) as ps_co20,
			IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_no_nt2,
			IsNull((Select udt_tien_nt From udt Where 1=0), 0) as ps_co_nt2,
			IsNull((Select udt_tien From udt Where 1=0), 0) as ps_no2,
			IsNull((Select udt_tien From udt Where 1=0), 0) as ps_co2
		Into #tGlbcnthpstk
		From #psinh_tmp 
		Group By tk, ma_td 
		Order By tk, ma_td 
	
	Update #tGlbcnthpstk Set ps_no_nt20 = isnull(ps_no_nt1,0) + isnull(ps_no_nt,0),
							 Ps_co_nt20 = isnull(ps_co_nt1,0) + isnull(ps_co_nt,0),
							 ps_no20 = isnull(ps_no1,0) + isnull(ps_no,0),
							 ps_co20 = isnull(Ps_co1,0) + isnull(ps_co,0)
		
--  Exec [dbo].[COTDLK1] '20130101', '20121231', '', 2, ' 1=1 AND (ps_co <> 0 or ps_co_nt <> 0) and ma_dvcs like ''CTY%'' '


	Update #tGlbcnthpstk Set ps_no_nt2 = isnull(ps_no_nt00,0) + isnull(ps_no_nt20,0), 
							 Ps_co_nt2 = isnull(ps_co_nt00,0) + isnull(ps_co_nt20,0),
							 ps_no2 = isnull(ps_no00,0) + isnull(ps_no20,0),
							 ps_co2 = isnull(Ps_co00,0) + isnull(ps_co20,0)

	Update #tGlbcnthpstk Set ten_td = b.ten_td, ten_td2 = b.ten_td2
	From #tGlbcnthpstk a left join dmtd b on a.ma_td = b.ma_td
	
	
	
	--Tao detail (filter lại theo tk và ma_td trên client)
	Select 0 as a Into #tDetail
	Set @cmd = 'SELECT  IsNull((Select udt_ma_ct From udt Where 1=0), '''') as ma_ct0,
						IsNull((Select stt_ct_nkc From dmct Where 1=0), 0) as stt_ct_nkc,
						ngay_ct, so_ct, ma_kh, 
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_kh,
						IsNull((Select udt_ten_dien_giai From udt Where 1=0), '''') as ten_kh2,
						ma_td, tk, tk_du, ps_no, ps_co, ma_nt, ty_gia, ps_no_nt , ps_co_nt, 
						dien_giai, stt_rec,	ma_ct 
				Into #tDetailTmp
				FROM ct00 
				WHERE ' + @key_detail + ';
				Exec CopyColumnFromTable  ''#tDetailTmp'', ''#tDetail'' ' 
	Exec sp_executesql @cmd
	
	Update #tDetail Set ma_ct0 = b.ma_ct_in, stt_ct_nkc = b.stt_ct_nkc,
						ten_kh = c.ten_kh, ten_kh2 = c.ten_kh2
	From #tDetail a left join dmct b on a.ma_ct = b.ma_ct
					left join dmkh c on a.ma_kh = c.ma_kh
	
	Select 0--Them cau select nay de ko bi double khi preview
	--Dung cho browse
	Select * From #tGlbcnthpstk
	
	--Dung cho preview
	Select fsort, tk, ma_td, ten_td, ten_td2,
		   (Case When @noco = 1 Then ps_no00 Else ps_co00 End) as ps00,
		   (Case When @noco = 1 Then ps_no_nt00 Else ps_co_nt00 End) as ps_nt00,
		   (Case When @noco = 1 Then ps_no1 Else ps_co1 End) as ps1,
		   (Case When @noco = 1 Then ps_no_nt1 Else ps_co_nt1 End) as ps_nt1,
		   (Case When @noco = 1 Then ps_no Else ps_co End) as ps,
		   (Case When @noco = 1 Then ps_no_nt Else ps_co_nt End) as ps_nt,
   		   (Case When @noco = 1 Then ps_no20 Else ps_co20 End) as ps20,
		   (Case When @noco = 1 Then ps_no_nt20 Else ps_co_nt20 End) as ps_nt20,	
   		   (Case When @noco = 1 Then ps_no2 Else ps_co2 End) as ps2,
		   (Case When @noco = 1 Then ps_no_nt2 Else ps_co_nt2 End) as ps_nt2
	From #tGlbcnthpstk
	
	--Dung cho detail F5
	Select *, so_ct as so_ct_trim From #tDetail
	Order by ngay_ct, so_ct, stt_ct_nkc

	
END

