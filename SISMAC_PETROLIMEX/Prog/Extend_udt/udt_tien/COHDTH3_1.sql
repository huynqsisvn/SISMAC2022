IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDTH3_1' AND type = 'P')
 DROP PROCEDURE [COHDTH3_1]

GO
 CREATE PROCEDURE [dbo].[COHDTH3_1]
	--@tk udt_para_ma_dm,
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),	
	@condition	nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @Cmd as nvarchar(max)
	
--Lấy cấu trúc của v_COHDTH3
	SELECT ma_hd, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt
	INTO #k_PsTk 
	FROM v_COHDTH3 
	WHERE 1 = 0
--select * from ct00 where ma_hd like 'hd001%'
--Tinh phat sinh trong ky
	set @Cmd = 'Insert Into #k_PsTk(ma_hd, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt)
		Select ma_hd, tk, tk_du, Sum(ps_no) as ps_no, Sum(ps_co) as ps_co,
							 Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt
		From v_COHDTH3
		Where ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''' and 1 = 1 and ' +  @condition +
		'Group by ma_hd,tk , tk_du'
	
	print @Cmd
	Exec sp_executesql @Cmd
	
	-----------------------------------------------------------------------------
	--Set @condition = @condition + ' and tk like ''' + @tk + '%'''	
		
--Tao bang
	Select * Into #k_Expr From COHDTH3 Order by stt	
	Select field_name, field_type, field_len, field_dec Into #k_GtTmp From #k_Expr where 1=0
	--Select * From #k_GtTmp
	exec CreateTableCOHDTH3 '#k_GtTmp'
	
	Select distinct #k_PsTk.ma_hd, 
			dmhd.dien_giai,
			dmhd.dien_giai2
		Into #k_dmsp 
		From #k_PsTk , dmhd
		Where #k_PsTk.ma_hd = dmhd.ma_hd
	
	--------------------------------------------------------------------------------
	Insert Into #k_GtTmp (ma_hd, dien_giai,dien_giai2) Select ma_hd, dien_giai,dien_giai2 From #k_dmsp
	
	--Gan default value
	exec [dbo].[SetNullToDefaultValueOfTempDb] '#k_GtTmp','' 
	------------------------------------------------------------------------------------
	
----Tinh phat sinh trong ky theo cac tk chi phi	
	print '----Tinh phat sinh trong ky theo cac tk chi phi----'	
	Declare @i as int, @stt as int
	Declare @k_ps_i as int, @k_ps_stt as int
	Declare @_Loai as varchar(MAX), @_Field as varchar(MAX), @_Field_nt as varchar(MAX), @_Tk udt_tk_list, 
	@_Keyt as varchar(MAX)
	--Declare @giamtru as int
	set @i = 1
	
	SELECT identity(int,1,1) as id, * INTO #k_ExprTmp FROM #k_Expr WHERE loai like '%PS%'
	select @stt = count(*) From #k_ExprTmp
	--select * from #k_GtTmp
	--select * from #k_ExprTmp
	--select * from 	v_COHDTH3 where ma_hd like 'HD001%'
--	------------------------------------------------------------------------------------
	while @i <= @stt 
	Begin 		
		Print '<<< @i=' + CAST(@i as varchar) + '>>>'
		select @_Loai = ltrim(rtrim(loai)),
			   @_Field = ltrim(rtrim(field_name)),
			   @_Field_nt = ltrim(rtrim(field_name)) + '_nt',
			   @_Tk = ltrim(rtrim(tk_du)),
			   @_Keyt = '(Tk_du like ''' + Replace(ltrim(rtrim(@_Tk)), ',' , '%'' OR Tk_du like ''') + '%'') '
		FROM #k_ExprTmp
		WHERE @i = id
				print @_Keyt
		
		select 0 as a Into #k_ps
		
		--SET @Cmd ='';
		--if @_Loai like 'PSNO%'
		--Begin
			set @Cmd = ' 
			SELECT MAX(tk) as tk, SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,SUM(ps_co) as ps_co,SUM(ps_co_nt) as ps_co_nt,ma_hd
			INTO #k_ps_tmp
			FROM #k_PsTk
			WHERE ' + @_Keyt + '
			GROUP BY ma_hd; 
			exec CopyColumnFromTable ''#k_ps_tmp'', ''#k_ps'' ;drop table #k_ps_tmp;'
			
			print @Cmd
			exec sp_executesql @Cmd
		---------------------------------------------------------------------------------
		DECLARE @ps udt_tien
		DECLARE @ps_nt udt_tien_nt
		DECLARE @ma_hd udt_para_ma_dm				
		select Identity(int,1,1) as id,* INTO #k_psTmp from #k_ps
		set @k_ps_i = 1
		select @k_ps_stt = count(*) From #k_psTmp
		while @k_ps_i <= @k_ps_stt
		Begin						
			
			SELECT @ps = CASE WHEN @_Loai like 'PSNO%' THEN ps_no
								ELSE ps_co END,
					@ps_nt = CASE WHEN @_Loai like 'PSNO%' THEN ps_no_nt
								ELSE ps_co_nt END,
					@ma_hd = ma_hd
				FROM #k_psTmp 
				WHERE @k_ps_i = id
			SET @cmd =			
				'UPDATE #k_GtTmp											
					SET ' + @_Field + ' = ' + CAST(@ps as varchar(20)) + ',' +
						@_Field_nt +' = ' + CAST(@ps_nt as varchar(50)) + '
					WHERE ma_hd = ''' + @ma_hd + ''''
			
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
	print '----Tinh cac truong tong cong----'
	
	Declare @replace as nvarchar(max)
	SELECT identity(int,1,1) as id,* INTO #k_ExprSUM FROM #k_Expr WHERE loai like '%SUM%'
	set @i = 1
	Select @stt = count(*) From #k_ExprSUM
	set @Cmd = ''
	While @i <= @stt
	Begin
		Select @replace = [replace] From #k_ExprSUM Where loai like 'SUM%' and id = @i
		PRINT @replace
		if(@replace is not null or @replace <> '')
		Begin
			set @Cmd = 'Update #k_GtTmp set ' + @replace			
			--print @Cmd
			exec sp_executesql @Cmd			
			set @replace = null
		End
		set @i = @i + 1
	End
	--Table Browse
	UPDATE #k_GtTmp SET ma_hd = dbo.padl(rtrim(ma_hd), dbo.fsize('dmhd', 'ma_hd'), ' ')
	select ROW_NUMBER() OVER(ORDER BY ma_hd) AS stt,* from #k_GtTmp
	--Table chitiet
	select distinct tk_du, dmtk.ten_tk as ten_tk_du, dmtk.ten_tk2 as ten_tk_du2
		into #dsTK
	from #k_Expr INNER JOIN dmtk ON #k_Expr.tk_du = dmtk.tk
	
	where ltrim(rtrim(ISNULL(tk_du,''))) != '' 
	
	EXEC ('select ROW_NUMBER() OVER(PARTITION BY ma_hd ORDER BY ngay_ct) as stt, a.*, ten_tk_du, ten_tk_du2 INTO #tmp
			from v_COHDTH3 a INNER JOIN #dsTK b ON a.tk_du LIKE rtrim(ltrim(b.tk_du)) + ''%''
			Where ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''' and 1 = 1 and ' +  @condition + '; SELECT * FROM #tmp')
END

