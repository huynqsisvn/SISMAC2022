IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCT_TP' AND type = 'P')
 DROP PROCEDURE [ZCCT_TP]

GO



--exec sp_executesql N'EXEC @store @tk, @ngay_ct1, @ngay_ct2, @cach_tinh, @condition',N'@store varchar(7),@tk varchar(3),@ngay_ct1 char(8),@ngay_ct2 char(8),@cach_tinh int,@condition nvarchar(24)',@store='ZCCT_TP',@tk='154',@ngay_ct1='20120101',@ngay_ct2='20120731',@cach_tinh=1,@condition=N' 1=1  AND tk like ''621%'''
--Exec [ZCCT_TP] '154', '20130101', '20130831', 2, ' 1=1 and ma_vv like ''HT001       '' and ma_dvcs like ''L04'' ', '1=1'
CREATE PROCEDURE [dbo].[ZCCT_TP]
	@Loai CHAR(1),
	@tk_dd udt_para_ma_dm,		
	@ngay_ct1	char(8),
	@ngay_ct2	char(8),
	@cach_tinh	int,
	@condition	nvarchar(max),
	@advCondition nvarchar(max)

AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	set @condition = @condition + ' AND ' + @advcondition;

	Declare @tk udt_para_ma_dm
	Declare @Cmd as nvarchar(max)

	Set @tk = ''
	Set @Cmd = ''
	
	Select identity(int,1,1) as id, * Into #k_expr 
	From ct_tp 
	Order By [type], stt
	
	Select 0 as a Into #k_qttmp0
	
	Exec CreateTableCT_TP '#k_qttmp0'
	
	Select *, 0 as stt, '[5]' as ftage, Cast('' as varchar(128)) as treesort
	Into #k_qttmp
	From #k_qttmp0 
		
	--Select * From #k_expr

	
	SELECT tk, Max([type]) as [type] Into #tk_du_ct
	FROM #k_expr 
	GROUP BY tk 
	ORDER BY tk 
	
	
	
	Select @tk = max(tk) From #tk_du_ct
	Where isnull(tk, '') <> ''
	
	--Select @tk
	
	--Lấy cấu trúc của v_zcct_tp
	SELECT ma_vv, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt
	INTO #k_PsTk 
	FROM v_zcct_tp 
	WHERE 1 = 0

	--Tinh phat sinh trong ky
	set @Cmd = 'Insert Into #k_PsTk(ma_vv, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt)
	Select ma_vv, tk, tk_du, Sum(ps_no) as ps_no, Sum(ps_co) as ps_co,
							 Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt
	From v_zcct_tp
	Where ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''' and 1 = 1 and ' +  @condition +
	'Group by ma_vv, tk, tk_du'
	
	print @Cmd
	Exec sp_executesql @Cmd
	
	--Select '#k_PsTk', * From #k_PsTk
	
	Set @condition = @condition + ' and tk like ''' + @tk_dd + '%'''
	----Lay so du dau ky
	--Lấy cấu trúc của cdvv
	SELECT ma_vv, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dauky_tmp 
		FROM cdvv 
		WHERE 1 = 0
		
	--Select @condition
		
	Exec [dbo].[GetSDVV_ZCCT_TP] 0, @ngay_ct1, @condition, 'Insert Into #dauky_tmp(ma_vv, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
	--------------------------------------------------------------------------------
	--Select * From #dauky_tmp
	
	Select ma_vv, Sum(du_no00) as du_no, Sum(du_co00) as du_co,
					  Sum(du_no_nt00) as du_no_nt, Sum(du_co_nt00) as du_co_nt
		   Into #dauky
		   From #dauky_tmp
		   Group by ma_vv

	--Select * From #dauky
	
	
	----Lay so du cuoi ky
	--Lấy cấu trúc của cdvv
	SELECT ma_vv, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #cuoiky_tmp 
		FROM cdvv 
		WHERE 1 = 0

	--Select @condition
		
	Exec [dbo].[GetSDVV_ZCCT_TP] 1, @ngay_ct2, @condition, 'Insert Into #cuoiky_tmp(ma_vv, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
	--------------------------------------------------------------------------------
	--Select * From #dauky_tmp
	
	Select ma_vv, Sum(du_no00) as du_no, Sum(du_co00) as du_co,
					  Sum(du_no_nt00) as du_no_nt, Sum(du_co_nt00) as du_co_nt
		   Into #cuoiky
		   From #cuoiky_tmp
		   Group by ma_vv

	--Select * From #cuoiky
	--Tao bang
	Select 0 as a Into #k_gtTmp
	Exec CreateTableCT_TP '#k_gtTmp'
	
	--Select * From #k_gtTmp
	
	Select distinct ma_vv Into #k_dmsp1
	From #k_pstk
	
	Insert Into #k_dmsp1(ma_vv) Select ma_vv From #dauky Where ma_vv not in (Select ma_vv From #k_dmsp1)
	Insert Into #k_dmsp1(ma_vv) Select ma_vv From #cuoiky Where ma_vv not in (Select ma_vv From #k_dmsp1)
	
	Select a.ma_vv, b.ten_vv, b.ten_vv2 Into #k_dmsp
	From #k_dmsp1 a inner join dmvv b on a.ma_vv = b.ma_vv
	
	--Select * From #k_dmsp
	
	Update #dauky Set du_no = -du_co, du_no_nt = -du_co_nt 
	Where du_co + du_co_nt <> 0
	
	Update #dauky Set du_co = 0, du_co_nt = 0 
	Where du_co + du_co_nt <> 0
	
	Update #cuoiky Set du_no = -du_co, du_no_nt = -du_co_nt 
	Where du_co + du_co_nt <> 0
	
	Update #cuoiky Set du_co = 0, du_co_nt = 0 
	Where du_co + du_co_nt <> 0
	
	
	Insert Into #k_GtTmp(ma_vv, ten_vv, ten_vv2) 
	Select ma_vv, ten_vv, ten_vv2 From #k_dmsp
	Exec [dbo].[SetNullToDefaultValueOfTempDb] '#k_GtTmp'
	
	--Select * From #k_GtTmp
	--Select * From #k_dmsp
	
	Update a Set a.du_dk = b.du_no, a.du_dk_nt = b.du_no_nt
	From #k_GtTmp a inner join #dauky b on a.ma_vv = b.ma_vv
	
	Update a Set a.du_ck = b.du_no, a.du_ck_nt = b.du_no_nt
	From #k_GtTmp a inner join #cuoiky b on a.ma_vv = b.ma_vv
	
	--Tinh phat sinh trong ky theo cac tk chi phi
	Declare @i as int, @stt as int
	Declare @k_ps_i as int, @k_ps_stt as int
	Declare @_Loai as varchar(4000), @_Field as varchar(4000), @_Tk as varchar(4000), @_Tk_du as varchar(4000), @_Keyt as varchar(4000)
	Declare @giamtru as int

	set @i = 1
	select @stt = count(*) From #k_Expr
	Set @_Keyt = ' 1=1 '

	while @i <= @stt
	Begin 
		Select @_Loai = ltrim(rtrim(loai)),
			   @_Field = ltrim(rtrim(field_name)),
			   @_Tk_du = Replace(ltrim(rtrim(tk_du)), ' ',''),
			   @_tk = ltrim(rtrim(tk)),
			   @giamtru = giamtru,
			   @_Keyt = Case When (@cach_tinh = 1 or giamtru = 2) Then '(Tk like ''' + ltrim(rtrim(tk)) + '%''  and ( Tk_du like ''' + Replace(ltrim(rtrim(@_Tk_du)), ',' , '%'' OR Tk_du like ''') + '%'')) '
						Else '(Tk like ''' + Replace(Replace(ltrim(rtrim(tk_du)), ' ',''), ',' , '%'' OR Tk like ''') + '%'') '
						End
		From #k_Expr 
		Where id = @i and loai like 'PS%'

		--Select @_Keyt
		
		Select 0 as a Into #k_ps
			
		SET @Cmd ='';
		if @_Loai like 'PSNO%'
		Begin
			set @Cmd = @Cmd + ' 
			Select ma_vv, Sum(ps_no) as ps_no, Sum(ps_no_nt) as ps_no_nt
			Into #k_ps_tmp
			From #k_PsTk
			Where ' + @_Keyt + '
			Group By ma_vv; exec CopyColumnFromTable ''#k_ps_tmp'', ''#k_ps'' ;drop table #k_ps_tmp;'
			
			exec sp_executesql @Cmd
			--Select '#k_ps', * From #k_ps
			
			--select @Cmd
			-----------------------------------------------------------------------------------
			--Select * From #k_PsTk
			--Select * From #k_Ps
			
			if @cach_tinh = 2 and @giamtru = 1
			Begin
				select 0 as a Into #k_giam_tru

				set @Cmd = @Cmd + ' 
				Select ma_vv, Sum(ps_co) as ps_co, Sum(ps_co_nt) as ps_co_nt
				Into #k_giam_tru_tmp
				From #k_PsTk
				Where ' + @_Keyt + ' and tk_du not like ''' + @_tk + '%'' 
				Group By ma_vv; exec CopyColumnFromTable ''#k_giam_tru_tmp'', ''#k_giam_tru'' ;drop table #k_giam_tru_tmp;'
				
				exec sp_executesql @Cmd
				
				--Them index cho table #k_ps de su dung while
				Select identity(int, 1, 1) as stt, * into #k_giam_tru_stt From #k_giam_tru
				
				Declare @k_giam_tru_i as int, @k_giam_tru_stt as int
				set @k_giam_tru_i = 1
				select @k_giam_tru_stt = count(*) From #k_giam_tru_stt
				
				-----------------------------------------------------------------------------------
				--Select * From #k_ps
				--Select * From #k_giam_tru
				
				While @k_giam_tru_i <= @k_giam_tru_stt
				Begin
					Declare @Giamtru_curr_Ma_vv as varchar(1000)
					Declare @Giamtru_ps_co as numeric(16,2), @Giamtru_ps_co_nt as numeric(16,2)
					
					Select @Giamtru_curr_Ma_vv = ma_vv, 
						   @Giamtru_ps_co = ps_co, 
						   @Giamtru_ps_co_nt = ps_co_nt
					From #k_giam_tru_stt where stt = @k_giam_tru_i
					
					--if ma_vv = @Giamtru_curr_Ma_vv
					if EXISTS(SELECT 1 FROM #k_ps WHERE ma_vv = @Giamtru_curr_Ma_vv)
					Begin
						if @_Loai = 'PSNO'
						Begin 
							Update #k_ps set ps_no = ps_no - @Giamtru_ps_co where ma_vv = @Giamtru_curr_Ma_vv
						End
						else
						Begin
							Update #k_ps set ps_no_nt = ps_no_nt - @Giamtru_ps_co_nt where ma_vv = @Giamtru_curr_Ma_vv
						End
					End
					Else
					Begin
						if @_Loai = 'PSNO'
						Begin
							INSERT INTO #k_ps(ma_vv, ps_no) VALUES(@Giamtru_curr_Ma_vv, -@Giamtru_ps_co)
						End
						Else
						Begin
							INSERT INTO #k_ps(ma_vv, ps_no_nt) VALUES(@Giamtru_curr_Ma_vv, -@Giamtru_ps_co_nt)
						End
					End
					
					set @k_giam_tru_i = @k_giam_tru_i + 1
				End --End while @k_giam_tru_i <= @k_giam_tru_stt
				
				Drop table #k_giam_tru
				Drop Table #k_giam_tru_stt

			End --End if @cach_tinh = 2 and @giamtru = 1

			--Select @i
			--Select @_Loai
			--Select @_TK
			--Select * From #k_ps
		End --End if @_Loai = 'PSNO'
		
		
		if @_Loai like 'PSCO%'
		Begin
			set @Cmd = @Cmd + ' 
			Select ma_vv, Sum(ps_co) as ps_co, Sum(ps_co_nt) as ps_co_nt
			Into #k_ps_tmp
			From #k_PsTk
			Where ' + @_Keyt + '
			Group By ma_vv; exec CopyColumnFromTable ''#k_ps_tmp'', ''#k_ps'' ;drop table #k_ps_tmp;'
			
			exec sp_executesql @Cmd
			
			if @cach_tinh = 2 and @giamtru = 1
			Begin
				select 0 as a Into #k_giam_tru_PSCO

				set @Cmd = @Cmd + ' 
				Select ma_vv, Sum(ps_no) as ps_no, Sum(ps_no_nt) as ps_no_nt
				Into #k_giam_tru_tmp
				From #k_PsTk
				Where ' + @_Keyt + ' and tk_du not like ''' + @tk + '%'' 
				Group By ma_vv; exec CopyColumnFromTable ''#k_giam_tru_tmp'', ''#k_giam_tru_PSCO'' ;drop table #k_giam_tru_tmp;'
				
				exec sp_executesql @Cmd
				
				--Them index cho table #k_ps de su dung while
				Select identity(int, 1, 1) as stt, * into #k_giam_tru_PSCO_stt From #k_giam_tru_PSCO
				
				Declare @k_giam_tru_PSCO_i as int, @k_giam_tru_PSCO_stt as int
				set @k_giam_tru_PSCO_i = 1
				select @k_giam_tru_PSCO_stt = count(*) From #k_giam_tru_PSCO_stt
				
				While @k_giam_tru_PSCO_i <= @k_giam_tru_PSCO_stt
				Begin
					Declare @Giamtru_curr_Ma_vv_PSCO as varchar(1000)
					Declare @Giamtru_ps_no as numeric(16,2), @Giamtru_ps_no_nt as numeric(16,2)
					
					Select @Giamtru_curr_Ma_vv_PSCO = ma_vv, 
						   @Giamtru_ps_no = ps_no, 
						   @Giamtru_ps_no_nt = ps_no_nt
					From #k_giam_tru_PSCO_stt where stt = @k_giam_tru_PSCO_i
					
					--if ma_vv = @Giamtru_curr_Ma_vv
					if EXISTS(SELECT 1 FROM #k_ps WHERE ma_vv = @Giamtru_curr_Ma_vv_PSCO)
					Begin
						if @_Loai = 'PSCO'
						Begin 
							Update #k_ps set ps_co = ps_co - @Giamtru_ps_no where ma_vv = @Giamtru_curr_Ma_vv_PSCO
						End
						else
						Begin
							Update #k_ps set ps_co_nt = ps_co_nt - @Giamtru_ps_no_nt where ma_vv = @Giamtru_curr_Ma_vv_PSCO
						End
					End
					Else
					Begin
						if @_Loai = 'PSCO'
						Begin
							INSERT INTO #k_ps(ma_vv, ps_co) VALUES(@Giamtru_curr_Ma_vv_PSCO, -@Giamtru_ps_no)
						End
						Else
						Begin
							INSERT INTO #k_ps(ma_vv, ps_co_nt) VALUES(@Giamtru_curr_Ma_vv_PSCO, -@Giamtru_ps_no_nt)
						End
					End
					
					set @k_giam_tru_PSCO_i = @k_giam_tru_PSCO_i + 1
				End --End while @k_giam_tru_i <= @k_giam_tru_stt
				
				Drop table #k_giam_tru_PSCO
				Drop Table #k_giam_tru_PSCO_stt

			End --End if @cach_tinh = 2 and @giamtru = 1
		End --End if @_Loai = 'PSCO'
		
				--Them index cho table #k_ps de su dung while
		Select identity(int, 1, 1) as stt, * into #k_ps_stt From #k_ps
		set @k_ps_i = 1
		select @k_ps_stt = count(*) From #k_ps_stt
		
		---------------------------------------------------------------------------------
		--Select * From #k_ps
		--Select * From #k_ps_stt
		
		while @k_ps_i <= @k_ps_stt
		Begin
			--print '@k_ps_i = '
			--print @k_ps_i
			--print '----------'
			
			Declare @ps udt_tien
			Declare @currMa_vv as varchar(1000)
			
			--select @_Loai
			--Select * From #k_ps_stt Where stt = @k_ps_i
			
			set @Cmd = ''
			if @_Loai = 'PSNO'
			Begin
				Select @ps = ps_no, @currMa_vv = ma_vv From #k_ps_stt Where stt = @k_ps_i
			End
			
			if @_Loai = 'PSNONT'
			Begin
				Select @ps = ps_no_nt, @currMa_vv = ma_vv From #k_ps_stt Where stt = @k_ps_i
			End
			
			if @_Loai = 'PSCO'
			Begin
				Select @ps = ps_co, @currMa_vv = ma_vv From #k_ps_stt Where stt = @k_ps_i
			End
			
			if @_Loai = 'PSCONT'
			Begin
				Select @ps = ps_co_nt, @currMa_vv = ma_vv From #k_ps_stt Where stt = @k_ps_i
			End

			
			--if @_Loai = 'PSNO' or @_Loai = 'PSCO'
			--Begin
				--print '***'
				--print @Cmd
				--print @_Field
				--print @ps
				--print @currMa_vv
				set @Cmd = 'Update #k_GtTmp set ' + @_Field + ' = ' + CONVERT(varchar(50), @ps)+ '
							Where #k_GtTmp.ma_vv = ''' + @currMa_vv + ' '' '

				--Select @cmd
				--Select @_Field, '#k_GtTmp', * From #k_GtTmp
				--print '*****'
				--print @Cmd			
				exec sp_executesql @Cmd		
			--End	
			
			set @k_ps_i = @k_ps_i + 1
		End --End while @k_ps_i <= @k_ps_stt		

		Drop Table #k_ps
		Drop Table #k_ps_stt
		
		set @i = @i + 1
		
		
	End --End while @i <= @stt
	
	----Tinh cac truong tong cong
	Declare @replace as nvarchar(max)
	
	set @i = 1
	Select @stt = count(*) From #k_Expr
	set @Cmd = ''
	While @i <= @stt
	Begin
		Select @replace = [replace] From #k_Expr Where loai like 'SUM%' and id = @i 
		if(@replace is not null or @replace <> '')
		Begin
			set @Cmd = 'Update #k_GtTmp set ' + @replace
			print '--Sum--'
			print @cmd
			exec sp_executesql @Cmd
			
			set @replace = null
		End
		set @i = @i + 1
	End
	
	Delete #k_GtTmp Where abs(du_dk) + abs(du_dk_nt) + abs(tong_cp) + abs(tong_cp_nt) = 0

	Select identity(int,1,1) as stt, * Into #Result From #k_GtTmp 
	Where abs(du_dk) + abs(cp_nvl) + abs(cp_nc) + abs(cp_mtc) + abs(cp_sxc) + --abs(cp_tp) +
		  abs(z_sp) + abs(cf_bh) + abs(z) + abs(tong_cp) + abs(du_ck) <> 0 
	order by ma_vv
	
	if @Loai = '2' 
	BEGIN
		SELECT a.*, b.ma_vv_me, b.nh_vv1, b.nh_vv2, b.nh_vv3
		FROM #Result a LEFT JOIN dmvv b ON a.ma_vv = b.ma_vv
		ORDER BY a.stt, a.ma_vv
		RETURN
	END
	
	SELECT ROW_NUMBER() OVER(ORDER BY id) as stt, field_name,
			name, name2, tien, tk, loai, tk_du, [replace]
		INTO #Result1
		FROM #k_expr
		WHERE ISNULL(loai, '') != '' AND field_name NOT LIKE '%_nt'


	SET @Cmd = ''
	SELECT @Cmd = @Cmd + 'UPDATE #Result1 SET tien = (SELECT SUM([' + RTRIM(LTRIM(field_name)) + ']) FROM #Result)
			WHERE field_name = ''' + field_name + ''''
			FROM #Result1
	
	PRINT @Cmd
	EXEC(@Cmd)
	

	SELECT *
	FROM #Result1 
	ORDER BY stt

	--SELECT *
	--FROM #Result
		
END


