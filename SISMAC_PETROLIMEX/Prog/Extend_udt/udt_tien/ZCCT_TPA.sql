IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCT_TPA' AND type = 'P')
 DROP PROCEDURE [ZCCT_TPA]

GO
--Exec [ZCCT_TPA] '', 'A0001', '20130101', '20130831', ' 1=1  AND ma_vv = ''A0001''', ' 1 = 1  AND ( nh_vv1 like N''%100%'')'
CREATE PROCEDURE [dbo].[ZCCT_TPA]
	@Ma_dvcs udt_para_ma_dm ,
	@ma_vv udt_para_ma_dm,
	@ngay_ct1	char(8),
	@ngay_ct2	char(8),
	@condition	nvarchar(max),
	@advCondition nvarchar(max)

AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	Set @condition = @condition + ' and ' + @advCondition
	
	Declare @cmd as nvarchar(max)
	Declare @ngay_ct0 as char(8)
	
	Set @cmd = ''
	Set @ngay_ct0 = ''

	Select * Into #m_zccp_lk From zc_cp_lk

	SELECT	stt, tk, tk_du, loai, name AS danhmuc, name2 AS danhmuc2,
			IsNull((Select ps_no From ct00 where 1=0), 0) as thang,
			IsNull((Select ps_no_nt From ct00 where 1=0), 0) as thang_nt,
			IsNull((Select ps_no From ct00 where 1=0), 0) as lk_nam,
			IsNull((Select ps_no_nt From ct00 where 1=0), 0) as lk_nam_nt,
			IsNull((Select ps_no From ct00 where 1=0), 0) as lk_ct,
			IsNull((Select ps_no_nt From ct00 where 1=0), 0) as lk_ct_nt
	Into #kcplk
	FROM #m_zccp_lk
	ORDER BY stt
	
	--Select * From #kcplk
	select @ngay_ct0 =  CONVERT(varchar, dbo.getstartdate(@ngay_ct1), 112)
	
	Select 0 as a Into #k_cttc
	Set @cmd = N' Select * Into #k_cttc_tmp From v_ZCCT_TPA Where ma_dvcs like ''' + @ma_dvcs + '%'' and
				(ngay_ct between ''' + @ngay_ct0 + ''' and ''' + @ngay_ct2 + ''') and ' 
				+ @condition + ';
				Exec CopyColumnFromTable ''#k_cttc_tmp'', ''#k_cttc'' ; '
	Exec sp_executesql @cmd
	--Select * From #k_cttc
	
	--Hieu chinh lai tai khoan.
	
	Declare @i as int, @rowcount as int
	Declare @tk_tg as varchar(4000), @_tk as varchar(4000), @tk_du_tg as varchar(4000), @_tk_du as varchar(4000)
	Declare @_loai as varchar(4000), @skc as nvarchar(max)
	
	Declare @luy_ke_nam_co udt_tien, @luy_ke_nam_no udt_tien, 
			@luy_ke_nam_no_nt udt_tien_nt, @luy_ke_nam_co_nt udt_tien_nt, 
			@luy_ke_ct_no udt_tien, @luy_ke_ct_co udt_tien, 
			@luy_ke_ct_no_nt udt_tien_nt, @luy_ke_ct_co_nt udt_tien_nt, 
			@thang_no udt_tien, @thang_co udt_tien, 
			@thang_no_nt udt_tien_nt, @thang_co_nt udt_tien_nt, 
			@_lk_no udt_tien, @_lk_no_nt udt_tien_nt, 
			@_lk_co udt_tien, @_lk_co_nt udt_tien_nt, 
			@_lk_no_nt1 udt_tien_nt, @_lk_co_nt1 udt_tien_nt, 
			@_lk_co1 udt_tien, @_lk_no1 udt_tien

	Declare @stk_du as nvarchar(max), @tk_kt as nvarchar(max)

	Set @tk_kt= ''
	
	Set @tk_tg = ''
	Set @_tk = ''
	Set @tk_du_tg = ''
	Set @_tk_du = ''
	
	
	Select identity(int,1,1) as id, * Into #kcplk_stt
	From #kcplk
	Select @i = 1, @rowcount = count(1) From #kcplk_stt
	
	--Select * From #kcplk_stt
	
	While @i <= @rowcount
	Begin
		Set @tk_tg = ''
		Select @_tk = ltrim(rtrim(tk)) From #kcplk_stt 
		Where @i = id
		
		if ltrim(rtrim(isnull(@_tk, ''))) <> ''
		Begin
			Set @_tk = replace(@_tk, ' ' , '')
			Set @tk_tg = ' tk like ''' + replace (@_tk, ',', '%'' or tk like ''') + '%'''
		End
		--Select @tk_tg
		
		
		
		Set @tk_du_tg = ''
		Select @_tk_du = ltrim(rtrim(tk_du)) From #kcplk_stt 
		Where @i = id
		
		if ltrim(rtrim(isnull(@_tk_du, ''))) <> ''
		Begin
			Set @_tk_du = replace(@_tk_du, ' ' , '')
			Set @tk_du_tg = ' tk_du like ''' + replace (@_tk_du, ',', '%'' or tk_du like ''') + '%'''
		End
		--Select @tk_du_tg
		
		Select @_loai = loai From #kcplk_stt 
		Where @i = id
		 
		Set @skc = ''
		
		Select @luy_ke_nam_co = 0, @luy_ke_nam_no = 0, @luy_ke_nam_no_nt = 0,
			   @luy_ke_nam_co_nt = 0, @luy_ke_ct_no = 0, @luy_ke_ct_co = 0, 
			   @luy_ke_ct_no_nt = 0, @luy_ke_ct_co_nt = 0, @thang_no = 0, @thang_co = 0, 
			   @thang_no_nt = 0, @thang_co_nt = 0, 
			   @_lk_no = 0, @_lk_no_nt = 0, @_lk_co = 0, @_lk_co_nt = 0, @_lk_no_nt1 = 0, 
			   @_lk_co_nt1 = 0, @_lk_co1 = 0, @_lk_no1 = 0

		Exec [dbo].[Luy_ke_tk_vv] @ma_dvcs, '', @ma_vv, @tk_tg, @ngay_ct0, 
								  @_lk_no OUTPUT, @_lk_no_nt OUTPUT, @_lk_co OUTPUT, @_lk_co_nt OUTPUT,
								  @_lk_no1 OUTPUT, @_lk_no_nt1 OUTPUT, @_lk_co1 OUTPUT, @_lk_co_nt1 OUTPUT
					
		if ltrim(rtrim(isnull(@tk_tg, ''))) = ''
		Begin
			Set @tk_tg = ' 1=1 '
		End
		
		if ltrim(rtrim(isnull(@tk_du_tg, ''))) = ''
		Begin
			Set @tk_du_tg = ' 1=1 '
		End
		
		if ltrim(rtrim(@_loai)) = 'noco'
		Begin
			Set @skc=' NOT (tk like ''154%'' OR tk_du like ''154%'') '
		End
		else
		Begin
			Set @skc = ' 1=1 '
		End
		
		--Tinh thau phu Lay phap no tk=154 va khong lay tk_du la dau 6		
		Set @stk_du = ''
		if charindex('154', @tk_tg) > 0
		Begin
			Set @stk_du = ' AND not tk_du like ''6%'''
		End
		
		Set @tk_kt= @tk_tg + ' AND ' + @tk_du_tg + ' AND ' + @skc + @stk_du
		
		Set @cmd = ''
		
		
		if charindex('no', @_loai) > 0
		Begin
			Set @cmd = 'Select @thang_no = IsNull(Sum(ps_no), 0), @thang_no_nt = IsNull(Sum(ps_no_nt), 0)
						From #k_cttc
						Where (ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2  +
						 ''') and ' + @tk_kt
			Exec sp_executesql @cmd, N'@thang_no udt_tien output, @thang_no_nt udt_tien_nt output',@thang_no = @thang_no output, @thang_no_nt = @thang_no_nt output
		
			
			Set @cmd = 'Select @luy_ke_nam_no = IsNull(Sum(ps_no), 0), @luy_ke_nam_no_nt = IsNull(Sum(ps_no_nt), 0)
			From #k_cttc
			Where (ngay_ct between ''' + @ngay_ct0 + ''' and ''' + @ngay_ct2  +
			 ''') and ' + @tk_kt
			Exec sp_executesql @cmd, N'@luy_ke_nam_no udt_tien output, @luy_ke_nam_no_nt udt_tien_nt output',@luy_ke_nam_no = @luy_ke_nam_no output, @luy_ke_nam_no_nt = @luy_ke_nam_no_nt output
		End
		
		
		if charindex('co', @_loai) > 0
		Begin
			Set @cmd = 'Select @thang_co = IsNull(Sum(ps_co), 0), @thang_co_nt = IsNull(Sum(ps_co_nt), 0)
						From #k_cttc
						Where (ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2  +
						 ''') and ' + @tk_kt
			Exec sp_executesql @cmd, N'@thang_co udt_tien output, @thang_co_nt udt_tien_nt output',@thang_co = @thang_co output, @thang_co_nt = @thang_co_nt output
		
			
			Set @cmd = 'Select @luy_ke_nam_co = IsNull(Sum(ps_co), 0), @luy_ke_nam_co_nt = IsNull(Sum(ps_co_nt), 0)
			From #k_cttc
			Where (ngay_ct between ''' + @ngay_ct0 + ''' and ''' + @ngay_ct2  +
			 ''') and ' + @tk_kt
			Exec sp_executesql @cmd, N'@luy_ke_nam_co udt_tien output, @luy_ke_nam_co_nt udt_tien_nt output',@luy_ke_nam_co = @luy_ke_nam_co output, @luy_ke_nam_co_nt = @luy_ke_nam_co_nt output
		End
		
		Update #kcplk_stt Set thang = @thang_no - @thang_co, 
						  thang_nt = @thang_no_nt - @thang_co_nt, 
						  lk_nam = @luy_ke_nam_no - @luy_ke_nam_co, 
						  lk_nam_nt = @luy_ke_nam_no_nt - @luy_ke_nam_co_nt
		Where id = @i

	
		Update #kcplk_stt Set lk_ct = Isnull(lk_nam, 0) + IsNull(@_lk_no, 0) - IsNull(@_lk_co, 0),
						  lk_ct_nt = IsNull(lk_nam_nt, 0) + IsNull(@_lk_no_nt, 0) - IsNull(@_lk_co_nt, 0)
		Where id = @i

		Set @i = @i + 1
		
	End
	
	Select * From #kcplk_stt
	
	
	
END


