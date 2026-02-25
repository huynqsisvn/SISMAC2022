IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COVVTH3' AND type = 'P')
 DROP PROCEDURE [COVVTH3]

GO
--exec sp_executesql N'EXEC @store @tk, @ngay_ct1, @ngay_ct2, @cach_tinh, @condition',N'@store varchar(7),@tk varchar(3),@ngay_ct1 char(8),@ngay_ct2 char(8),@cach_tinh int,@condition nvarchar(24)',@store='COVVTH3',@tk='154',@ngay_ct1='20120101',@ngay_ct2='20120731',@cach_tinh=1,@condition=N' 1=1  AND tk like ''621%'''
CREATE PROCEDURE [dbo].[COVVTH3]
	@tk udt_para_ma_dm,
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@cach_tinh int,
	@condition	nvarchar(max),
	@advCondition nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	set @advCondition = @condition + ' AND ' + @advcondition;
	Declare @Cmd as nvarchar(max)
	
--Lấy cấu trúc của v_COVVTH3
	SELECT ma_vv, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt
	INTO #k_PsTk 
	FROM v_COVVTH3 
	WHERE 1 = 0

--Tinh phat sinh trong ky
	set @Cmd = 'Insert Into #k_PsTk(ma_vv, tk, tk_du, ps_no, ps_co, ps_no_nt, ps_co_nt)
	Select ma_vv, tk, tk_du, Sum(ps_no) as ps_no, Sum(ps_co) as ps_co,
							 Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt
	From v_COVVTH3
	Where ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''' and 1 = 1 and ' +  @advcondition +
	'Group by ma_vv,tk , tk_du'
	
	print @Cmd
	Exec sp_executesql @Cmd
	
	-----------------------------------------------------------------------------
	
----Lay so du dau ky
--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dauky_tmp 
		FROM cdvv 
		WHERE 1 = 0
		
	Set @condition = @condition + ' and tk like ''' + @tk + '%'''
	
	--Select @condition
		
	Exec [dbo].[GetSDVV] 0, @ngay_ct1, @condition, 'Insert Into #dauky_tmp(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
	--------------------------------------------------------------------------------
	--Select * From #dauky_tmp
	
	Select ma_vv, tk, Sum(du_no00) as du_no00, Sum(du_co00) as du_co00,
					  Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00
		   Into #dauky
		   From #dauky_tmp
		   Group by ma_vv, tk
		   
	--------------------------------------------------------------------------------
	--Select * From #dauky
	
----Tao bang
	Select * Into #k_Expr From COVVTH Where ma_bc = 'COVVTH3XL'	Order by stt
	--Select * From #k_Expr
	
	Select field_name, field_type, field_len, field_dec Into #gttmpstru From COVVTH where ma_bc = 'COVVTH3XL'
	
	Select * Into #k_GtTmp From #gttmpstru Where 1=0
	
	--Select * From #k_GtTmp
	exec CreateTableCOVVTH '#k_GtTmp', 'COVVTH3XL'
	
	Select ma_vv Into #k_dmsp1 From #k_PsTk 
	Insert Into #k_dmsp1 Select ma_vv From #dauky
	
	Select distinct #k_dmsp1.ma_vv, dmvv.ten_vv, dmvv.ten_vv2 Into #k_dmsp 
	From #k_dmsp1 , dmvv
	Where #k_dmsp1.ma_vv = dmvv.ma_vv
	
	UPDATE #dauky SET du_no00 = du_no00 - du_co00, du_no_nt00 = du_no_nt00 - du_co_nt00
		
	UPDATE #dauky
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END

	--Update #dauky Set du_no00 = -du_co00, du_no_nt00 = -du_co_nt00 Where du_co00 + du_co_nt00 <> 0
	--Update #dauky Set du_co00 = 0, du_co_nt00 = 0 Where du_co00 + du_co_nt00 <> 0
	
	--------------------------------------------------------------------------------
	--Select * From #dauky
	
	Insert Into #k_GtTmp (ma_vv, ten_vv, ten_vv2) Select ma_vv, ten_vv, ten_vv2/*, '',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0*/ From #k_dmsp
	
	--Gan default value
	exec [dbo].[SetNullToDefaultValueOfTempDb] '#k_GtTmp','' 
	
	Update #k_GtTmp set du_dk = #dauky.du_no00, du_dk_nt = #dauky.du_no_nt00
	From #dauky
	Where #k_GtTmp.ma_vv = #dauky.ma_vv
	
	------------------------------------------------------------------------------------
	--Select * From #k_GtTmp
	
----Tinh phat sinh trong ky theo cac tk chi phi	
	print '----Tinh phat sinh trong ky theo cac tk chi phi----'	
	Declare @i as int, @stt as int
	Declare @k_ps_i as int, @k_ps_stt as int
	Declare @_Loai as varchar(MAX), @_Field as varchar(MAX), @_Tk as varchar(MAX), @_Keyt as varchar(MAX)
	Declare @giamtru as int

	set @i = 1
	select @stt = count(*) From #k_Expr
	------------------------------------------------------------------------------------
	--Select * From #k_Expr
	
	while @i <= @stt
	Begin 
		--Tao table #k_ps
		--print '@i = '
		--print @i
		--print '----------'
		--set @_Loai = ''
		--set @_Field = ''
		--set @_Tk = ''
		--set @_Keyt = ''
		--set @giamtru = 0
		--Select @_Loai='', @_Field='', @_Tk='',@giamtru=0,@_Keyt=''
		
		select @_Loai = ltrim(rtrim(loai)),
			   @_Field = ltrim(rtrim(field_name)),
			   @_Tk = Replace(ltrim(rtrim(tk_du)), ' ',''),
			   @giamtru = giamtru,
			   @_Keyt = Case When (@cach_tinh = 1 or giamtru = 2) Then '(Tk like ''' + @tk + '%''  and ( Tk_du like ''' + Replace(ltrim(rtrim(@_Tk)), ',' , ''' OR Tk_du like ''') + '%'')) '
						Else '(Tk like ''' + Replace(ltrim(rtrim(@_Tk)), ',' , ''' OR Tk like ''') + '%'') '
						End
		From covvth 
		Where ma_bc = 'COVVTH3XL' and stt = @i and loai like 'PS%'
		
		--print '@_Loai = '
		--print @_Keyt
		--print '----------'
		--select @_Keyt
		--if @_Loai = 'PSNO' or @_Loai = 'PSCO'
		--Begin
			select 0 as a Into #k_ps
		--End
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
				Where ' + @_Keyt + ' and tk_du not like ''' + @tk + '%'' 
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
					Declare @Giamtru_curr_Ma_vv as udt_ma_vv
					Declare @Giamtru_ps_co udt_tien, @Giamtru_ps_co_nt udt_tien_nt
					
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
					Declare @Giamtru_curr_Ma_vv_PSCO as udt_ma_vv
					Declare @Giamtru_ps_no udt_tien, @Giamtru_ps_no_nt udt_tien_nt
					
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
			Declare @currMa_vv as udt_ma_vv
			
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
				
				--print '*****'
				--print @Cmd			
				exec sp_executesql @Cmd		
			--End	
			
			set @k_ps_i = @k_ps_i + 1
		End --End while @k_ps_i <= @k_ps_stt		
		--if @_Loai = 'PSNO' or @_Loai = 'PSCO'
		--Begin
			--Select * From #k_ps
			Drop Table #k_ps
			Drop Table #k_ps_stt
		--End
		
		set @i = @i + 1
	End --End while @i <= @stt
	
	------------------------------------------------------------------
	--Select * From #k_GtTmp
	
----Tinh cac truong tong cong
	print '----Tinh cac truong tong cong----'
	Declare @replace as nvarchar(max)
	
	set @i = 1
	Select @stt = count(*) From #k_Expr
	set @Cmd = ''
	While @i <= @stt
	Begin
		Select @replace = [replace] From #k_Expr Where loai like 'SUM%' and stt = @i
		if(@replace is not null or @replace <> '')
		Begin
			set @Cmd = 'Update #k_GtTmp set ' + @replace
			--print '----'
			--print '@i = '
			--print @i
			--print @Cmd
			exec sp_executesql @Cmd
			
			set @replace = null
		End
		set @i = @i + 1
	End
	
DELETE FROM #k_GtTmp
WHERE (abs(isnull(du_dk,0)) + abs(isnull(ps_621,0)) + abs(isnull(ps_622,0)) +
	   abs(isnull(ps_623,0)) + abs(isnull(ps_627,0)) + abs(isnull(tong_cp,0)) +
	   abs(isnull(du_ck,0)) + abs(isnull(gia,0)) + abs(isnull(du_dk_nt,0)) +
	   abs(isnull(ps_nt_621,0)) + abs(isnull(ps_nt_622,0)) + abs(isnull(ps_nt_623,0)) +
	   abs(isnull(ps_nt_627,0)) + abs(isnull(tong_cp_nt,0)) + abs(isnull(du_ck_nt,0)) +
	   abs(isnull(gia_nt,0))) = 0	
	Select identity(int,1,1) as stt, * Into #Result From #k_GtTmp order by ma_vv
	
	Select * From #Result order by stt, ma_vv
	
END

--exec [dbo].[COVVTH3] '621', '20120801', '20120928', 1, '1=1 and ma_vv = ''MAN'' ', ''
--exec [dbo].[COVVTH3] '621', '20110201', '20110228', 2, '1=1 and ma_vv = ''MAN'' '