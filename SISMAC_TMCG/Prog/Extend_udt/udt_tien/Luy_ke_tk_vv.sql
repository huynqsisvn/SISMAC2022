IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Luy_ke_tk_vv' AND type = 'P')
 DROP PROCEDURE [Luy_ke_tk_vv]

GO
 CREATE PROCEDURE [dbo].[Luy_ke_tk_vv]
	@ma_dvcs udt_para_ma_dm,
	@tk udt_para_ma_dm, 
	@ma_vv udt_para_ma_dm, 
	@sKey		nvarchar(max), 
	@_ngay_ct	char(8), 
	@_lk_no		udt_tien OUTPUT,
	@_lk_no_nt	udt_tien_nt OUTPUT,
	@_lk_co		udt_tien OUTPUT,
	@_lk_co_nt	udt_tien_nt OUTPUT,
	@_lk_no1	udt_tien OUTPUT,
	@_lk_no_nt1 udt_tien_nt OUTPUT,
	@_lk_co1	udt_tien OUTPUT,
	@_lk_co_nt1 udt_tien_nt OUTPUT
	
AS
BEGIN
	Declare @cmd as nvarchar(max)
	Set @cmd = ''
	
	Select * Into #k_lkvv From lkvv 
	
	Select @_lk_no = 0, @_lk_no_nt = 0, @_lk_co = 0, @_lk_co_nt = 0, @_lk_no_nt1 = 0,
		   @_lk_co_nt1 = 0, @_lk_co1 = 0, @_lk_no1 = 0
		   
	
	
	Select 0 as a Into #k_lkvv_Sum
	
	Set @cmd = 'Select Sum(lk_no) as lk_no, Sum(lk_no_nt) as lk_no_nt, Sum(lk_co) as lk_co, Sum(lk_co_nt) as lk_co_nt,
					   Sum(lk_no1) as lk_no1, Sum(lk_no_nt1) as lk_no_nt1, Sum(lk_co1) as lk_co1, Sum(lk_co_nt1) as lk_co_nt1
				Into #k_lkvv_tmp
				From #k_lkvv  
				Where nam = year(''' + @_ngay_ct + ''' ) and tk like ''' + @tk + '%'' and ma_vv like ''' + @ma_vv + '%''
					  and ma_dvcs like ''' + @ma_dvcs + '%'' and ' +  @sKey + ';
				Exec CopyColumnFromTable ''#k_lkvv_tmp'', ''#k_lkvv_Sum'' ; '
	--print @cmd
	Exec sp_executesql @cmd
	
	Select Top 1 @_lk_no = lk_no, @_lk_no_nt = lk_no_nt, @_lk_co = lk_co, @_lk_co_nt = lk_co_nt,
		   @_lk_no1 = lk_no1, @_lk_no_nt1 = lk_no_nt1, @_lk_co1 = lk_co1, @_lk_co_nt1 = lk_co_nt1 
	From #k_lkvv_Sum
	
END


