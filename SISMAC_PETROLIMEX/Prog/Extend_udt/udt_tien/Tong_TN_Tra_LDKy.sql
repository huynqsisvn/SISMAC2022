IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Tong_TN_Tra_LDKy' AND type = 'P')
 DROP PROCEDURE [Tong_TN_Tra_LDKy]

GO



CREATE PROCEDURE [dbo].[Tong_TN_Tra_LDKy]
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@Ma_dvcs udt_para_ma_dm,
	@Mau_VND_NT udt_ma_nt,
	@index int,
	@ma_bpns udt_para_ma_dm = ''
AS
BEGIN

	declare @ma_tn udt_para_ma_dm,@ma_thuetp udt_para_ma_dm,@nThu_nhap udt_tien,@nThu_nhap_nt udt_tien_nt,@min udt_tien
	declare @min_nt udt_tien_nt, @hd_ck numeric(1, 0), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0), @field varchar(50)
	set @field = 'sum(a.tien) as t_tien'
	if(@Mau_VND_NT = '2')		
		set @field = 'sum(a.tien_nt) as t_tien'
	--set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	select @ma_tn = isnull(ma_tn, ''), @ma_thuetp = isnull(ma_thuetp, ''),
		   @min = min_tn, @min_nt = min_tn_nt, @hd_ck = hd_ck, @uq_qt_ck = uq_qt_ck, @thue_0_ck = thue_0_ck from #TableMau where id = @index 
	
	
	select ma_ns into #ctcn30 from ct30 where 1 = 0
	declare @cmd nvarchar(max)
 	
		set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b
				where a.ma_ns = b.ma_ns AND b.hdld3thang = 1 and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					  -- + ' and ((ma_nt = @Mau_VND_NT and a.thue > 0) or (ma_nt<>@Mau_VND_NT and thue_nt > 0))'
					   --+ ' and ((@min = 0 or a.tien_tt >= @min) and (@min = 0 or a.tien_tt_nt >= @min_nt))'
					   --+ ' and (@hd_ck = 2 or ((case when @hd_ck = 1 then 1 else 0 end) = (case when isnull(b.ngay_hdld, '''') <> '''' and  b.ngay_hdld<=@ngay_ct2 and isnull(b.hdld3thang,0) = 0 then 1 else 0 end)))'
					   --+ ' and (@uq_qt_ck = 2 or ((case when @uq_qt_ck = 1 then 1 else 0 end) = (case when b.uq_qt_ck = 1 then 1 else 0 end)))'
					   --+ ' and (@thue_0_ck = 2 or ((case when @thue_0_ck = 1 then 1 else 0 end) = (case when a.tien > 0 then 1 else 0 end)));
					+';exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'

	print @cmd
	Exec sp_executesql @cmd, N'@min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)',  @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30
	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
	
End


GO



--- Tong thu nhap tra cho lao dong trong ky
CREATE PROCEDURE [dbo].[Tong_TN_Tra_LDKy];2
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@Ma_dvcs udt_para_ma_dm,
	@Mau_VND_NT char(1),
	@index int,
	@ma_bpns udt_para_ma_dm = ''
AS
BEGIN

	declare @ma_tn udt_para_ma_dm,@ma_thuetp udt_para_ma_dm,@nThu_nhap udt_tien,@nThu_nhap_nt udt_tien_nt,@min udt_tien
	declare @min_nt udt_tien_nt, @hd_ck numeric(1, 0), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0), @field varchar(50)
	set @field = 'sum(a.tien) as t_tien'
	if(@Mau_VND_NT = '2')		
		set @field = 'sum(a.tien_nt) as t_tien'
	--set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	select @ma_tn = isnull(ma_tn, ''), @ma_thuetp = isnull(ma_thuetp, ''),
		   @min = min_tn, @min_nt = min_tn_nt, @hd_ck = hd_ck, @uq_qt_ck = uq_qt_ck, @thue_0_ck = thue_0_ck from #TableMau where id = @index 
	
	
	select ma_ns into #ctcn30 from ct30 where 1 = 0
	declare @cmd nvarchar(max)
 	
		set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b
				where a.ma_ns = b.ma_ns AND b.hdld3thang != 1 and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					--+ ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					  -- + ' and ((ma_nt = @Mau_VND_NT and a.thue > 0) or (ma_nt<>@Mau_VND_NT and thue_nt > 0))'
					   --+ ' and ((@min = 0 or a.tien_tt >= @min) and (@min = 0 or a.tien_tt_nt >= @min_nt))'
					   --+ ' and (@hd_ck = 2 or ((case when @hd_ck = 1 then 1 else 0 end) = (case when isnull(b.ngay_hdld, '''') <> '''' and  b.ngay_hdld<=@ngay_ct2 and isnull(b.hdld3thang,0) = 0 then 1 else 0 end)))'
					   --+ ' and (@uq_qt_ck = 2 or ((case when @uq_qt_ck = 1 then 1 else 0 end) = (case when b.uq_qt_ck = 1 then 1 else 0 end)))'
					   --+ ' and (@thue_0_ck = 2 or ((case when @thue_0_ck = 1 then 1 else 0 end) = (case when a.tien > 0 then 1 else 0 end)));
					+';exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'

	print @cmd
	Exec sp_executesql @cmd, N'@min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)',  @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30
	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
	
End






GO


--- Tong thu nhap tra cho lao dong trong ky

CREATE PROCEDURE [dbo].[Tong_TN_Tra_LDKy];3
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@Ma_dvcs udt_para_ma_dm,
	@Mau_VND_NT char(1),
	@index int,
	@ma_bpns udt_para_ma_dm = ''
AS
BEGIN

	declare @ma_tn udt_para_ma_dm,@ma_thuetp udt_para_ma_dm,@nThu_nhap udt_tien,@nThu_nhap_nt udt_tien_nt,@min udt_tien
	declare @min_nt udt_tien_nt, @hd_ck numeric(1, 0), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0), @field varchar(50)
	set @field = 'sum(a.tien) as t_tien'
	if(@Mau_VND_NT = '2')		
		set @field = 'sum(a.tien_nt) as t_tien'
	--set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	select @ma_tn = isnull(ma_tn, ''), @ma_thuetp = isnull(ma_thuetp, ''),
		   @min = min_tn, @min_nt = min_tn_nt, @hd_ck = hd_ck, @uq_qt_ck = uq_qt_ck, @thue_0_ck = thue_0_ck from #TableMau where id = @index 
	
	
	select ma_ns into #ctcn30 from ct30 where 1 = 0
	declare @cmd nvarchar(max)
 	
		set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b
				where a.ma_ns = b.ma_ns AND b.dt_cu_tru = 2 and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					--   + ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					  -- + ' and ((ma_nt = @Mau_VND_NT and a.thue > 0) or (ma_nt<>@Mau_VND_NT and thue_nt > 0))'
					   --+ ' and ((@min = 0 or a.tien_tt >= @min) and (@min = 0 or a.tien_tt_nt >= @min_nt))'
					   --+ ' and (@hd_ck = 2 or ((case when @hd_ck = 1 then 1 else 0 end) = (case when isnull(b.ngay_hdld, '''') <> '''' and  b.ngay_hdld<=@ngay_ct2 and isnull(b.hdld3thang,0) = 0 then 1 else 0 end)))'
					   --+ ' and (@uq_qt_ck = 2 or ((case when @uq_qt_ck = 1 then 1 else 0 end) = (case when b.uq_qt_ck = 1 then 1 else 0 end)))'
					   --+ ' and (@thue_0_ck = 2 or ((case when @thue_0_ck = 1 then 1 else 0 end) = (case when a.tien > 0 then 1 else 0 end)));
					+';exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'

	print @cmd
	Exec sp_executesql @cmd, N'@min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)',  @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30
	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
	
End



GO



CREATE PROCEDURE [dbo].[Tong_TN_Tra_LDKy];4
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@Ma_dvcs udt_para_ma_dm,
	@Mau_VND_NT char(1),
	@index int,
	@ma_bpns udt_para_ma_dm = ''
AS
BEGIN

	declare @ma_tn udt_para_ma_dm,@ma_thuetp udt_para_ma_dm,@nThu_nhap udt_tien,@nThu_nhap_nt udt_tien_nt,@min udt_tien
	declare @min_nt udt_tien_nt, @hd_ck numeric(1, 0), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0), @field varchar(50)
	set @field = 'sum(a.tien) as t_tien'
	if(@Mau_VND_NT = '2')		
		set @field = 'sum(a.tien_nt) as t_tien'
	--set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	select @ma_tn = isnull(ma_tn, ''), @ma_thuetp = isnull(ma_thuetp, ''),
		   @min = min_tn, @min_nt = min_tn_nt, @hd_ck = hd_ck, @uq_qt_ck = uq_qt_ck, @thue_0_ck = thue_0_ck from #TableMau where id = @index 
	
	
	select ma_ns into #ctcn30 from ct30 where 1 = 0
	declare @cmd nvarchar(max)
 	
		set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b
				where a.ma_ns = b.ma_ns ' --AND b.hdld3thang != 1'
					   + ' and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					--+ ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					  -- + ' and ((ma_nt = @Mau_VND_NT and a.thue > 0) or (ma_nt<>@Mau_VND_NT and thue_nt > 0))'
					   --+ ' and ((@min = 0 or a.tien_tt >= @min) and (@min = 0 or a.tien_tt_nt >= @min_nt))'
					   --+ ' and (@hd_ck = 2 or ((case when @hd_ck = 1 then 1 else 0 end) = (case when isnull(b.ngay_hdld, '''') <> '''' and  b.ngay_hdld<=@ngay_ct2 and isnull(b.hdld3thang,0) = 0 then 1 else 0 end)))'
					   --+ ' and (@uq_qt_ck = 2 or ((case when @uq_qt_ck = 1 then 1 else 0 end) = (case when b.uq_qt_ck = 1 then 1 else 0 end)))'
					   --+ ' and (@thue_0_ck = 2 or ((case when @thue_0_ck = 1 then 1 else 0 end) = (case when a.tien > 0 then 1 else 0 end)));
					+';exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'

	print @cmd
	Exec sp_executesql @cmd, N'@min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)',  @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30
	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
	
End
