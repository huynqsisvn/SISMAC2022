IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Tong_TN_Tra_KTKy' AND type = 'P')
 DROP PROCEDURE [Tong_TN_Tra_KTKy]

GO


 CREATE PROCEDURE [dbo].[Tong_TN_Tra_KTKy]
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
						
	
	
--select tien_tt_nt from ct30

	set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b , ctcn30 c
				where a.ma_ns = b.ma_ns and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					   + ' AND b.dt_cu_tru = 1 AND b.hdld3thang = 1'
					--   + ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					--http://forum.fast.com.vn/showthread.php?t=15532
					   + ' and a.ma_dvcs = c.ma_dvcs and a.ma_ns = c.ma_ns and a.ma_tn = c.ma_tn and year(a.ngay_ct) = c.nam and month(a.ngay_ct) = c.thang and IsNull(c.thue, 0) <> 0 '
					   + '; exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'
	print @cmd
	Exec sp_executesql @cmd, N'@Mau_VND_NT varchar(3), @min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)', @Mau_VND_NT, @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
End




--Tong thu nhap tra cho lao dong thuoc dien khau tru trong ky
 


GO


 CREATE PROCEDURE [dbo].[Tong_TN_Tra_KTKy];2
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
						
	
	
--select tien_tt_nt from ct30

	set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b, ctcn30 c
				where a.ma_ns = b.ma_ns and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					   + ' AND b.dt_cu_tru = 1 AND b.hdld3thang = 0'
					--   + ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					   + ' and a.ma_dvcs = c.ma_dvcs and a.ma_ns = c.ma_ns and a.ma_tn = c.ma_tn and year(a.ngay_ct) = c.nam and month(a.ngay_ct) = c.thang and IsNull(c.thue, 0) <> 0 '
					   + '; exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'
	print @cmd
	Exec sp_executesql @cmd, N'@Mau_VND_NT varchar(3), @min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)', @Mau_VND_NT, @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
End



--Tong thu nhap tra cho lao dong thuoc dien khau tru trong ky
 


GO


 CREATE PROCEDURE [dbo].[Tong_TN_Tra_KTKy];3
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
						
	
	
--select tien_tt_nt from ct30

	set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ct30 as a, dmns as b, ctcn30 c
				where a.ma_ns = b.ma_ns and ngay_ct between ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2+''''
					   + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
					   + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
					   + ' AND b.dt_cu_tru = 2'
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					--   + ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					   + ' and a.ma_dvcs = c.ma_dvcs and a.ma_ns = c.ma_ns and a.ma_tn = c.ma_tn and year(a.ngay_ct) = c.nam and month(a.ngay_ct) = c.thang and IsNull(c.thue, 0) <> 0 '
					   + '; exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'
	print @cmd
	Exec sp_executesql @cmd, N'@Mau_VND_NT varchar(3), @min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)', @Mau_VND_NT, @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_tien, 0) from #ctcn30	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
End



