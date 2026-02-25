IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Tong_Thue_Ky' AND type = 'P')
 DROP PROCEDURE [Tong_Thue_Ky]

GO


CREATE PROCEDURE [dbo].[Tong_Thue_Ky]
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@Ma_dvcs udt_para_ma_dm,
	@Mau_VND_NT udt_ma_nt,
	@index int,
	@ma_bpns udt_para_ma_dm = ''
AS
BEGIN
	declare  @ma_tn udt_para_ma_dm,@ma_thuetp udt_para_ma_dm,@nThu_nhap udt_tien,@nThu_nhap_nt udt_tien_nt,@min udt_tien
	declare @min_nt udt_tien_nt, @hd_ck numeric(1, 0), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0), @field varchar(max)
	--143062263 do them nguong chiu thue
--	set @field = 'case when max(isnull(thue_suat,0)) =0 then sum(a.thue) else sum(a.tien_tt*thue_suat*0.01) end  as t_thue'    --a.tien_tt*thue_suat*0.01
	set @field = 'sum(a.thue) as t_thue'
	if(@Mau_VND_NT = '2')
			set @field =  'case when thue_suat = 0 then sum(a.thue_nt) else sum(a.tien_tt_nt*thue_suat*0.01) end as t_thue'
	--set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	select @ma_tn = isnull(ma_tn, ''), @ma_thuetp = isnull(ma_thuetp, ''),
		   @min = min_tn, @min_nt = min_tn_nt, @hd_ck = hd_ck, @uq_qt_ck = uq_qt_ck, @thue_0_ck = thue_0_ck from #TableMau where id = @index 	
	select ma_ns into #ctcn30 from ctcn30 where 1 = 0
	declare @cmd nvarchar(max)
					
	set @cmd = 'select ' + @field + '
				into #ctcn30_tmp
				from ctcn30 as a, dmns as b
				where a.ma_ns = b.ma_ns and nam = '''+cast(year(@ngay_ct1) as varchar(4))+''' and thang between ''' + cast(month(@ngay_ct1) as varchar(2)) + ''' and ''' + cast(month(@ngay_ct2) as varchar(2))+''''
			  + ' and a.ma_dvcs like ''' + rtrim(ltrim(@Ma_dvcs)) + '%'''
			  + ' and a.ma_tn in ' + (case when @ma_tn = '' then '('''')' else @ma_tn end)
			
					   --+ ' and (a.ma_thuetp in ' + (case when @ma_thuetp = '' then '('''')' else @ma_thuetp end) + ' or  isnull(a.ma_thuetp,'''') = '''')'
					   + (case when @ma_thuetp = '' then '' else ' and a.ma_thuetp in ' + @ma_thuetp end)
					   + ' and a.tien_tt > 0 '
					   + (case when @ma_bpns = '' then '' else ' and b.ma_bpns LIKE ''' + @ma_bpns + '''' end)
					   --+ ' and ((@min = 0 or a.tien_tt >= @min) and (@min = 0 or a.tien_tt_nt >= @min_nt))'
					   --+ ' and (@hd_ck = 2 or ((case when @hd_ck = 1 then 1 else 0 end) = (case when isnull(b.ngay_hdld, '''') <> '''' and @ngay_ct2 >= b.ngay_hdld and isnull(b.hdld3thang,0) = 0 then 1 else 0 end)))'
					   --+ ' and (@uq_qt_ck = 2 or ((case when @uq_qt_ck = 1 then 1 else 0 end) = (case when b.uq_qt_ck = 1 then 1 else 0 end)))'
					   --+ ' and (@thue_0_ck = 2 or ((case when @thue_0_ck = 1 then 1 else 0 end) = (case when a.tien > 0 then 1 else 0 end)));
			  +'; exec CopyColumnFromTable ''#ctcn30_tmp'', ''#ctcn30'' ;drop table #ctcn30_tmp'
	
	print @cmd
	Exec sp_executesql @cmd, N'@min numeric(16, 2), @min_nt numeric(16, 2), @hd_ck numeric(1, 0), @ngay_ct2 varchar(8), @uq_qt_ck numeric(1, 0), @thue_0_ck numeric(1, 0)',  @min, @min_nt, @hd_ck, @ngay_ct2, @uq_qt_ck, @thue_0_ck	
	select @nThu_nhap = isnull(t_thue, 0) from #ctcn30	
	update  #TableMau set gia_tri = @nThu_nhap  where id = @index
	 
End

-- exec [dbo].[Tong_Thue_Ky] '2012','1','12','CTY','VND','TNCN-05KK'
 







