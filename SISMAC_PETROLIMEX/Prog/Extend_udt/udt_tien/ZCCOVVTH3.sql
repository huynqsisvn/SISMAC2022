IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOVVTH3' AND type = 'P')
 DROP PROCEDURE [ZCCOVVTH3]

GO

--EXEC [ZCCOVVTH3] '20130228', '20130228','BTLA1' , ' 1 = 1', '', '1'
CREATE PROC [dbo].[ZCCOVVTH3]
	
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@ma_vv udt_para_ma_dm,
	@tk_gt udt_para_ma_dm,
	@Advance nvarchar(max),
	@Ma_dvcs udt_ma_dvcs ,
	@cach_tinh char(1)

AS
BEGIN

	declare @ngay_ct0 udt_ngay_ct, @Cmd nvarchar(MAX), @FieldsOut nvarchar(MAX),  @Nam udt_nam, @tk udt_ghi_chu
	set @ngay_ct0 = dbo.GetStartDate(@ngay_ct1)
	set @nam = YEAR(@ngay_ct1)
		
--- Gen_key
	declare @key nvarchar(max), @key1 nvarchar(max), @key2 nvarchar(max), @key3 nvarchar(max),  @key1z nvarchar(max), @key99 nvarchar(max)
	if(rtrim(isnull(@ma_vv, '')) <> '')
		set @key = ' ma_vv like ''' + rtrim(ltrim(@ma_vv)) + '%'''
	else
		set @key = ' rtrim(isnull(ma_vv, '''')) <> '''''
		
	set @key = @key + ' AND ' + rtrim(@Advance)
	set @key1 = @key
	set @key = @key + ' AND rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key2 = ' rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key3 = ' rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key1z = ' nam = ' + cast(@nam as CHAR(4)) + ' AND ' + @key1
	set @key1 = ' nam = ' + cast(@nam as CHAR(4)) + ' AND ' + @key2 + ' AND ' + @key1
	
------
	select max([type]) as [type], tk
	into #Tk_du_ct
	from thcp
	where rtrim(ltrim(isnull([type],''))) = '1'
	group by tk
	order by tk
	
	select @tk = tk from #Tk_du_ct where isnull(tk, '') <> ''
	
	--1. Tinh tong phat sinh trong ky
	select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3, b.ma_bpkd, b.ma_bpth, b.ma_vv_me
	into #table_1
	from ct00 as a left join dmvv as b ON a.ma_vv = b.ma_vv
	
	select ma_vv into #pstk from dmvv where 1 = 0
	SET @Cmd = 'SELECT max(ma_ct) ma_ct, tk, tk_du, ma_vv,
						sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_co, 0)) as ps_co,
						sum(isnull(ps_no_nt, 0)) as ps_no_nt, sum(isnull(ps_co_nt, 0)) as ps_co_nt
				into #temp
				from #table_1
				where ngay_ct between @ngay_ct1 and @ngay_ct2 and ' +  @key + ' AND tk_du NOT LIKE ''' + @tk_gt + '%''
				group by tk, tk_du, ma_vv
				Exec CopyColumnFromTable ''#temp'', ''#pstk''; drop table #temp'
	print @cmd
	EXEC sp_executesql @Cmd, N'@Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct', @ngay_ct1 = @ngay_ct1, @ngay_ct2 = @ngay_ct2
	--delete from #pstk where ps_no = 0 AND ps_co = 0 AND ps_no_nt = 0 AND ps_co_nt = 0
	--2. Du dau ky của vv
	--2.1 Lấy đầu năm
	select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3, b.ma_bpkd, b.ma_bpth, b.ma_vv_me
	into #table_2
	from cdvv as a left join dmvv as b ON a.ma_vv = b.ma_vv
	
	select ma_vv into #dau_nam from dmvv where 1 = 0
	set @Cmd = 'select ma_vv, du_no00 as du_no, du_co00 as du_co, du_no_nt00 as du_no_nt, du_co_nt00 as du_co_nt
				into #dau_nam_tmp
				from #table_2
				where nam = ' + cast(@nam as CHAR(4)) + ' and ' + @key + + ' AND rtrim(isnull(tk,'''')) like ''' + @tk + '%''' + ';
				Exec CopyColumnFromTable ''#dau_nam_tmp'', ''#dau_nam''; drop table #dau_nam_tmp'
	print @cmd
	EXEC sp_executesql @Cmd
	
	--2.2 Lấy so phat sinh từ đầu năm -> @ngay_ct1
	declare @Ngay_ct10 udt_ngay_ct
	set @Ngay_ct10 = DATEADD(day, -1, @ngay_ct1)

	select ma_vv into #du_dau from dmvv where 1 = 0	
	set @Cmd = 'select ma_vv, sum(isnull(ps_no, 0)) as du_no, sum(isnull(ps_co, 0)) as du_co,
							  sum(isnull(ps_no_nt, 0)) as du_no_nt, sum(isnull(ps_co_nt, 0)) as du_co_nt
				into #du_dau_tmp
				from #table_1
				where ngay_ct between @ngay_ct0 and @Ngay_ct10 and ' + @key + + ' AND rtrim(isnull(tk,'''')) like ''' + @tk + '%''' + '
				group by ma_vv;
				Exec CopyColumnFromTable ''#du_dau_tmp'', ''#du_dau''; drop table #du_dau_tmp'
	EXEC sp_executesql @Cmd, N'@ngay_ct0 udt_ngay_ct, @Ngay_ct10 udt_ngay_ct', @ngay_ct0 = @ngay_ct0, @Ngay_ct10 = @Ngay_ct10

	insert into #du_dau(ma_vv, du_co, du_no, du_co_nt, du_no_nt)
	select ma_vv, du_co, du_no, du_co_nt, du_no_nt from #dau_nam

	
	select ma_vv, sum(isnull(du_no, 0)) as du_no, sum(isnull(du_co, 0)) as du_co,
				  sum(isnull(du_no_nt, 0)) as du_no_nt, sum(isnull(du_co_nt, 0)) as du_co_nt
	into #du_dau_ky
	from #du_dau
	group by ma_vv
	order by ma_vv
	
	update #du_dau_ky
	set du_no = du_no - du_co,
		du_no_nt = du_no_nt - du_co_nt
	
	update #du_dau_ky
	set du_co = case when du_no <=0 then -du_no else du_co end,
		du_co_nt = case when du_no_nt <=0 then -du_no_nt else du_co_nt end
	
	update #du_dau_ky
	set du_no = case when du_no < 0 then 0 else du_no end,
		du_no_nt = case when du_no_nt < 0 then 0 else du_no_nt end
	
	update #du_dau_ky
	set du_co = case when du_no > 0 then 0 else du_co end,
		du_co_nt = case when du_no_nt > 0 then 0 else du_co_nt end
	
	--3. Tạo bảng
	select ma_vv into #GtTmp from dmvv where 1 = 0	
	
	set @Cmd = 'CREATE TABLE [dbo].[#qttmp0_tmp]('	
	select @Cmd = @Cmd + field_name + ' ' + data_type + ',' + CHAR(13)
	from thcp
	
	set @Cmd = SUBSTRING(rtrim(ltrim(@Cmd)), 1, LEN(rtrim(ltrim(@Cmd))) - 2)	
	set @Cmd = @Cmd + ')' + CHAR(13)	
	set @Cmd = @Cmd + 'Exec CopyColumnFromTable ''#qttmp0_tmp'', ''#GtTmp''; drop table #qttmp0_tmp'
	set @Cmd = LOWER(@Cmd)
	EXEC sp_executesql @Cmd
	----
	select ma_vv into #dmsp1 from #pstk	
	insert into #dmsp1(ma_vv) select ma_vv from #du_dau_ky	
	select distinct ma_vv into #dmsp from #dmsp1
	
	update #du_dau_ky
	set du_no = -du_co,
		du_no_nt = -du_co_nt
	where du_co + du_co_nt <> 0
	
	update #du_dau_ky
	set du_co = 0,
		du_co_nt = 0
	where du_co + du_co_nt <> 0
	
	insert into #GtTmp(ma_vv) select ma_vv from #dmsp order by ma_vv	
	
	
	--Tinh ps trong ky theo cac tk chi phi
	select IDENTITY(int ,1, 1) as id, * into #thcp from thcp order by stt
	declare @i int, @count int, @field varchar(50), @loai varchar(50), @tk_du udt_ghi_chu, @giam_tru int, @keyt nvarchar(400)--, @key_du nvarchar(256), @key_lk nvarchar(256)
	declare @j int, @count_j int, @m_ps udt_tien, @m_ps_nt udt_tien_nt, @ps udt_tien, @ps_nt udt_tien_nt, @ma_vv_info udt_para_ma_dm
	set @i = 1
	select @count = COUNT(*) from #thcp 

	while(@i <= @count)
	Begin
		set @loai = ''
		set @tk_du = ''
		set @tk = ''
		set @field = ''
		if exists(select 1 from #thcp where id = @i AND rtrim(ltrim(isnull([type],''))) = '1' AND rtrim(ltrim(isnull(loai,''))) LIKE 'PS%')
		Begin
			select @field = rtrim(ltrim(isnull(field_name,''))),
				   @loai = rtrim(ltrim(ISNULL(loai,''))),
				   @tk_du = REPLACE(isnull(tk_du, ''), ' ', ''),
				   @tk = REPLACE(isnull(tk, ''), ' ', ''),
				   @giam_tru = giamtru
			from #thcp
			where id = @i
			
			if(@cach_tinh = '1' or @giam_tru = 2)
				set @keyt = 'rtrim(isnull(tk,'''')) like ''' + rtrim(ltrim(isnull(@tk,''''))) + '%'' and (tk_du like ''' + REPLACE(@tk_du, ',', '%'' OR tk_du like ''') + '%'')'
			else
				set @keyt = 'rtrim(isnull(tk,'''')) like ''' + rtrim(ltrim(isnull(@tk,''''))) + '%'' and (tk_du like ''' + REPLACE(@tk_du, ',', '%'' OR tk_du like ''') + '%'')'
			
			select ma_vv into #ps from dmvv where 1 = 0
			select ma_vv into #giam_tru from dmvv where 1 = 0
			
			--PSNO
			if rtrim(ltrim(@loai)) = 'PSNO'
			Begin
			
				set @Cmd = 'select  ma_vv,
									sum(isnull(ps_no, 0)) as ps_no,
									sum(isnull(ps_no_nt, 0)) as ps_no_nt
							into #ps_tmp
							from #pstk
							where ' + @keyt + ' AND tk_du NOT LIKE ''' + @tk_gt + '%''
							group by ma_vv ;
							Exec CopyColumnFromTable ''#ps_tmp'', ''#ps''; drop table #ps_tmp'
				print @cmd
				EXEC sp_executesql @Cmd
				
				if(@cach_tinh = '2' and @giam_tru = 1)
				Begin
					
					set @Cmd = 'select ma_vv,
									sum(isnull(ps_co, 0)) as ps_co,
									sum(isnull(ps_co_nt, 0)) as ps_co_nt
							into #ps_tmp
							from #pstk
							where ' + @keyt + '
							group by ma_vv ;
							Exec CopyColumnFromTable ''#ps_tmp'', ''#giam_tru''; drop table #ps_tmp'
					print @cmd
					EXEC sp_executesql @Cmd
					
					set @j = 1		
					select IDENTITY(int, 1, 1) as id, * into #giam_tru_tmp from #giam_tru order by ma_vv
					select @count_j = COUNT(*) from #giam_tru_tmp
			
					while (@j <= @count_j)
					Begin
						set @ps = 0
						set @ps_nt = 0
						set @ma_vv_info = ''
						select @ma_vv_info = ma_vv, @ps = ps_co, @ps_nt = ps_co_nt from #giam_tru_tmp where id = @j
						if exists(select 1 from #ps where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(@ma_vv_info)))
						Begin			
							update #ps
							set ps_no = isnull(ps_no, 0) - isnull(@ps, 0),
								ps_no_nt = isnull(ps_no_nt, 0) - isnull(@ps_nt, 0)
							where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(@ma_vv_info))
						End
						else
							insert into #ps(ma_vv, ps_no, ps_no_nt) values (@ma_vv_info, -isnull(@ps, 0), -isnull(@ps_nt, 0))
							
						set @j = @j + 1
					End
					drop table #giam_tru_tmp
				End
			End
			
			--PSCO
			if rtrim(ltrim(@loai)) = 'PSCO'
			Begin
			
				set @Cmd = 'select  ma_vv,
									sum(isnull(ps_co, 0)) as ps_co,
									sum(isnull(ps_co_nt, 0)) as ps_co_nt
							into #ps_tmp
							from #pstk
							where ' + @keyt + '
							group by ma_vv
							Exec CopyColumnFromTable ''#ps_tmp'', ''#ps''; drop table #ps_tmp'
				print @cmd
				EXEC sp_executesql @Cmd
				
				if(@cach_tinh = '2' and @giam_tru = 1)
				Begin
					set @Cmd = 'select ma_vv,
									sum(isnull(ps_no, 0)) as ps_no,
									sum(isnull(ps_no_nt, 0)) as ps_no_nt
							into #ps_tmp
							from #pstk
							where ' + @keyt + ' AND tk_du NOT LIKE ''' + @tk_gt + '%''
							group by ma_vv
							Exec CopyColumnFromTable ''#ps_tmp'', ''#giam_tru''; drop table #ps_tmp'
					print @cmd
					EXEC sp_executesql @Cmd
					
					set @j = 1		
					select IDENTITY(int, 1, 1) as id, * into #giam_tru_tmp2 from #giam_tru order by ma_vv
					select @count_j = COUNT(*) from #giam_tru_tmp2
			
					while (@j <= @count_j)
					Begin
						set @ps = 0
						set @ps_nt = 0
						set @ma_vv_info = ''
						select @ma_vv_info = ma_vv, @ps = ps_no, @ps_nt = ps_no_nt from #giam_tru_tmp2 where id = @j
						if exists(select 1 from #ps where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(@ma_vv_info)))
						Begin			
							update #ps
							set ps_co = isnull(ps_co, 0)  - isnull(@ps, 0),
								ps_co_nt = isnull(ps_co_nt, 0)  - isnull(@ps_nt, 0)
							where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(@ma_vv_info))
						End
						else
							insert into #ps(ma_vv, ps_co, ps_co_nt) values (@ma_vv_info, -isnull(@ps, 0), -isnull(@ps_nt, 0))
						set @j = @j + 1
					End
					drop table #giam_tru_tmp2
				End
			End
			
			set @j = 1		
			select IDENTITY(int, 1, 1) as id, * into #ps_tmp0 from #ps
			select @count_j = COUNT(*) from #ps_tmp0			
			while (@j <= @count_j)
			Begin
				set @m_ps = 0
				set @m_ps_nt = 0
				set @ma_vv_info = ''
				if @loai = 'PSNO'
					select 	@m_ps = ps_no, @m_ps_nt = ps_no_nt, @ma_vv_info = ma_vv from #ps_tmp0 where id = @j
				if @loai = 'PSCO'
					select 	@m_ps = ps_co, @m_ps_nt = ps_co_nt, @ma_vv_info = ma_vv from #ps_tmp0 where id = @j
					
				set @Cmd = 'update #GtTmp
							set ' + @field + ' = @m_ps 
							where rtrim(ltrim(isnull(ma_vv, ''''))) = rtrim(ltrim(isnull(@ma_vv_info, '''')))'

				EXEC sp_executesql @Cmd, N'@m_ps udt_tien, @ma_vv_info udt_ma_vv', @m_ps = @m_ps, @ma_vv_info = @ma_vv_info
				set @j = @j + 1
			End
				
			drop table #ps_tmp0
			drop table #ps
			drop table #giam_tru	
		End
		set @i = @i + 1	
	End
	
	--Tính tổng cộng theo công thức
	exec SetNullToDefaultValueOfTempDb #GtTmp

	declare @replace nvarchar(200)
	set @j = 1
	select @count_j = COUNT(*) from #thcp
	While @j <= @count_j
	Begin
		set @replace = ''
		if exists (select 1 from #thcp where rtrim(ltrim(isnull(loai, ''))) = 'SUM' and id = @j)
		Begin
			select @replace = [replace] from #thcp where rtrim(ltrim(isnull(loai, ''))) = 'SUM' and id = @j
			set @Cmd = 'update #GtTmp set ' + rtrim(ltrim(@replace))
			print @cmd
			EXEC sp_executesql @Cmd
		End
		set @j = @j + 1
	End
		
	select a.*,			
			CAST('5' as char(1)) as ftage,
			CAST(null as int) as treeSort,
			 b.ma_vv_me, b.nh_vv1, b.nh_vv2, b.nh_vv3,
			CAST('' as nvarchar(100)) as ftag,
			b.bac_vv
			--CAST(1 as int) as node_type			
	into #GtTmp1
	from #GtTmp as a left join dmvv as b ON rtrim(isnull(a.ma_vv,'')) = rtrim(isnull(b.ma_vv,''))
	order by ma_vv
	
	update a
	set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
	from #GtTmp1 as a left join dmvv as b ON rtrim(isnull(a.ma_vv,'')) = rtrim(isnull(b.ma_vv,''))

	select * 
	into #Ketqua 
	from #GtTmp1 
	
	delete from #Ketqua where tong_cp = 0
------------////////////////////
	declare @v_Browse nvarchar(max), @e_Browse nvarchar(max), @Detail_Report nvarchar(max), @v_Title_report nvarchar(max), @e_Title_report nvarchar(max)
	set @v_Browse = N'stt0:45:fl:HR:H=Stt;ma_vv:100:fl:H=Mã dự án;ten_vv:250:fl:H=Tên dự án:S=Tổng cộng&HC'
	set @e_Browse = N'stt0:45:fl:HR:H=No.;ma_vv:100:fl:H=Project code;ten_vv2:250:fl:H=Project name:S=Total&HC'
	set @v_Title_report = ''
	set @e_Title_report = ''
	set @Detail_Report = ''
	
	set @j = 1
	select @count_j = COUNT(*) from #thcp
	While @j <= @count_j
	Begin
		set @replace = ''
		if exists (select 1 from #thcp where rtrim(ltrim(isnull(loai, ''))) <> '' and id = @j)
		Begin
			select @v_Browse = @v_Browse + N';' + lower(rtrim(ltrim(field_name))) + N':N0:I0:S:H=' + rtrim(ltrim(name)),
				   @e_Browse = @e_Browse + N';' + lower(rtrim(ltrim(field_name))) + N':N0:I0:S:H=' + rtrim(ltrim(name2)),
				   @v_Title_report = @v_Title_report + upper(rtrim(ltrim(name))) + ';',
				   @e_Title_report = @e_Title_report + upper(rtrim(ltrim(name2))) + ';',
				   @Detail_Report = @Detail_Report + lower(rtrim(ltrim(field_name))) + ';'
			from #thcp 
			where id = @j
		End
		set @j = @j + 1
	End
	--SET @v_browse = @v_browse + N';ma_vv_me:100:h=Mã dự án mẹ;nh_vv1:100:h=Nhóm dự án 1;nh_vv2:100:h=Nhóm dự án 2;nh_vv3:100:h=Nhóm dự án 3'
	--SET @e_browse = @e_browse + N';ma_vv_me:100:h=Parent project code;nh_vv1:100:h=Project group 1;nh_vv2:100:h=Project group 2;nh_vv3:100:h=Project group 3'
	--Bo ma_vv_me
	SET @v_browse = @v_browse + N';nh_vv1:100:h=Nhóm dự án 1;nh_vv2:100:h=Nhóm dự án 2;nh_vv3:100:h=Nhóm dự án 3'
	SET @e_browse = @e_browse + N';nh_vv1:100:h=Project group 1;nh_vv2:100:h=Project group 2;nh_vv3:100:h=Project group 3'
	
	if(len(rtrim(ltrim(@v_Title_report))) > 3)
		set @v_Title_report = SUBSTRING(rtrim(ltrim(@v_Title_report)), 1, LEN(rtrim(ltrim(@v_Title_report))) - 1)
	if(len(rtrim(ltrim(@v_Title_report))) > 3)
		set @e_Title_report = SUBSTRING(rtrim(ltrim(@e_Title_report)), 1, LEN(rtrim(ltrim(@e_Title_report))) - 1)
	if(len(rtrim(ltrim(@v_Title_report))) > 3)
		set @Detail_Report = SUBSTRING(rtrim(ltrim(@Detail_Report)), 1, LEN(rtrim(ltrim(@Detail_Report))) - 1)
		
--------////////////////
	--http://forum.fast.com.vn/showthread.php?t=14724
	--Sum tu bang co ma_vv_me, va chi sum ma_vv_me
	select @v_Browse as v_Browse, @e_Browse as e_Browse, @Detail_Report as Detail_Report,
			@v_Title_report as v_Title_report, @e_Title_report as e_Title_report,
			@ngay_ct1 as ngay_ct1, @ngay_ct2 as ngay_ct2
	
	SELECT ROW_NUMBER()OVER(order by ma_vv) as stt0, CASE WHEN ftag = '1' THEN '1' ELSE '0' END as bold, * 
	FROM #Ketqua order by ma_vv
	
	--select ROW_NUMBER()OVER(order by  ma_vv) as stt0, CASE WHEN bac_vv = '1' THEN '1' ELSE '0' END as bold, * 
	--from #tTempxyz_Order_1
	--order by ma_vv
END

--EXEC [ZCCOVVTH3] '20130101', '20131231','' , ' 1 = 1  AND ( nh_vv1 like N''%100%'')', '', '1'
