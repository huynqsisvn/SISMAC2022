IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDTH3P_3' AND type = 'P')
 DROP PROCEDURE [COTDTH3P_3]

GO
-- exec [dbo].[COTDTH3P_3] '154', '20120101', '20121231', '1=1' 					

CREATE PROCEDURE [dbo].[COTDTH3P_3]
	@tk udt_para_ma_dm,
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),	
	@condition	nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @Cmd as nvarchar(max)	
	if dbo.trim(@tk)<>''  
	      set @tk = ' and tk like '''+@tk +'%'''
--Lấy cấu trúc của v_COTDTH3
	SELECT ma_td3 as ma_td,ten_td,ten_td2, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt
	INTO #k_PsTk 
	FROM v_COTDTH3_3 
	WHERE 1 = 0
--Tinh phat sinh trong ky
	set @Cmd = 'Insert Into #k_PsTk(ma_td, ten_td, ten_td2, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt)
				Select ma_td3 as ma_td, max(ten_td),max(ten_td2), tk, tk_du, Sum(ps_no) as ps_no, Sum(ps_co) as ps_co,
									    Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt
				From v_COTDTH3_3
				Where dbo.trim(isnull(ma_td3,'''')) not like '''' 
				and isnull(ps_no,0)+isnull(ps_no_nt,0)>0
				and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''''+@tk +' and ' +  @condition + '
				Group by ma_td3, tk, tk_du'
			
	
	Exec sp_executesql @Cmd
	
							
		-----------------------------------------------------------------------------
		
--Tao bang
	Select * Into #k_Expr From COTDTH3 Order by stt	
	Select field_name, field_type, field_len, field_dec Into #k_GtTmp From #k_Expr where 1=0

	--select * from #k_Expr
	--select * from #k_PsTk
 -- exec [dbo].[COTDTH3P] '154', '20120101', '20121231', '1=1' 					


	--Select * From #k_GtTmp
	exec CreateTableCOTDTH3 '#k_GtTmp'

	--Select distinct ma_td, ten_td, ten_td2
	--Into #k_dmsp 
	--From #k_PsTk 
		
	--Select distinct #k_PsTk.ma_td, 
	--		dmtd2.ten_td,
	--		dmtd.ten_td2
	--	Into #k_dmsp 
	--	From #k_PsTk , dmtd2
	--	Where #k_PsTk.ma_td = dmtd.ma_td
	
	--------------------------------------------------------------------------------
	Insert Into #k_GtTmp (ma_td, ten_td,ten_td2) Select distinct ma_td, ten_td, ten_td2 From #k_PsTk
	
	--Gan default value
	exec [dbo].[SetNullToDefaultValueOfTempDb] '#k_GtTmp','' 
	------------------------------------------------------------------------------------

     ----Tinh phat sinh trong ky theo cac tk chi phi	
	
	
	Declare @i as int, @stt as int
	Declare @k_ps_i as int, @k_ps_stt as int
	Declare @_Loai as varchar(4000), @_Field as varchar(4000), @_Field_nt as varchar(4000), @_Tk as varchar(4000), @_Keyt as varchar(4000)


	set @i = 1
	
	SELECT identity(int,1,1) as id, * INTO #k_ExprTmp FROM #k_Expr WHERE loai like '%PS%'
	select @stt = count(*) From #k_ExprTmp
	

--	------------------------------------------------------------------------------------
	while @i <= @stt
	Begin 		

	
		select @_Loai = ltrim(rtrim(loai)),
			   @_Field = ltrim(rtrim(field_name)),
			   @_Field_nt = ltrim(rtrim(field_name)) + '_nt',
			   @_Tk = Replace(ltrim(rtrim(tk_du)), ' ',''),
			   @_Keyt = '(Tk_du like ''' + Replace(ltrim(rtrim(@_Tk)), ',' , ''' OR Tk_du like ''') + '%'') '
		FROM #k_ExprTmp
		WHERE @i = id
			
		select 0 as a Into #k_ps		
	
		set @Cmd = ' 
		SELECT tk, SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,SUM(ps_co) as ps_co,SUM(ps_co_nt) as ps_co_nt,ma_td
		INTO #k_ps_tmp
		FROM #k_PsTk
		WHERE ' + @_Keyt + '
		GROUP BY ma_td,tk; 
		exec CopyColumnFromTable ''#k_ps_tmp'', ''#k_ps'' ;drop table #k_ps_tmp;'
		
		exec sp_executesql @Cmd

		---------------------------------------------------------------------------------
		DECLARE @ps udt_tien
		DECLARE @ps_nt udt_tien_nt
		DECLARE @ma_td udt_ma_td				
		select Identity(int,1,1) as id,* INTO #k_psTmp from #k_ps
		set @k_ps_i = 1
		select @k_ps_stt = count(*) From #k_psTmp
		while @k_ps_i <= @k_ps_stt
		Begin							
			SELECT @ps = CASE WHEN @_Loai like 'PSNO%' THEN ps_no
								ELSE ps_co END,
					@ps_nt = CASE WHEN @_Loai like 'PSNO%' THEN ps_no_nt
								ELSE ps_co_nt END,
					@ma_td = ma_td
				FROM #k_psTmp 
				WHERE @k_ps_i = id
			SET @cmd =	'UPDATE #k_GtTmp											
					     SET ' + @_Field + ' = ' + CAST(@ps as varchar(20)) + '						
					     WHERE ma_td = ''' + @ma_td + ''''
			
			print @cmd
			Exec sp_executesql @cmd
			
			SET @k_ps_i = @k_ps_i + 1
		End 	
			
		Drop Table #k_ps
		Drop Table #k_psTmp
		
		set @i = @i + 1
	End --End while @i <= @stt
--	------------------------------------------------------------------
	
	
--Tinh cac truong tong cong
	
	Declare @replace as nvarchar(max)
	SELECT identity(int,1,1) as id,* 
	INTO #k_ExprSUM FROM #k_Expr WHERE loai like '%SUM%'
	set @i = 1
	Select @stt = count(*) From #k_ExprSUM
	set @Cmd = ''
	While @i <= @stt
	Begin
		Select @replace = [replace] From #k_ExprSUM Where loai like 'SUM%' and id = @i
		
		if(@replace is not null or @replace <> '')
		Begin
			set @Cmd = 'Update #k_GtTmp set ' + @replace			
			exec sp_executesql @Cmd			
			set @replace = null
		End
		set @i = @i + 1
	End
		
	--Table Browse
	select ROW_NUMBER() OVER(ORDER BY ma_td) AS stt,ma_td,ten_td,ten_td2,ps_621,ps_622,ps_627,tong_cf from #k_GtTmp
	
	--Table chitiet


	EXEC ('select *, ma_td3 as ma_td from v_COTDTH3_3 
	       where  dbo.trim(isnull(ma_td3,'''')) not like '''' and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + '''' +@tk+' and ' +  @condition + '
	       order by ngay_ct, tk, ma_ct, so_ct')
				
	
	
END