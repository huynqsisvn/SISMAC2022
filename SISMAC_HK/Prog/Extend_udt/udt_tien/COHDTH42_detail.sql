IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDTH42_detail' AND type = 'P')
 DROP PROCEDURE [COHDTH42_detail]

GO
 CREATE PROCEDURE [dbo].[COHDTH42_detail]
(
	@ma_hd udt_para_ma_dm,
	@ma_vt udt_para_ma_dm,
	@hdTuNg varchar(8),
	@hdDenNg varchar(8),
	@ctTuNg varchar(8),
	@ctDenNg varchar(8),
	@Condition nvarchar(max),
	@Filter nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	declare @cmd nvarchar(max), @key_ngay_hd nvarchar(max), @key_ngay_ct nvarchar(max)
	set @key_ngay_hd = ' 1 = 1 '
	if(rtrim(@hdTuNg) <> '')
		set @key_ngay_hd = @key_ngay_hd + ' and ngay_ct >= ''' + @hdTuNg + ''''
	if(rtrim(@hdDenNg) <> '')
		set @key_ngay_hd = @key_ngay_hd + 'and  ngay_ct <= ''' + @hdDenNg + ''''
		
	set @key_ngay_ct = ' 1 = 1 '
	if(rtrim(@ctTuNg) <> '')
		set @key_ngay_ct = @key_ngay_ct + ' and ngay_ct >= ''' + @ctTuNg + ''''
	if(rtrim(@ctDenNg) <> '')
		set @key_ngay_ct = @key_ngay_ct + 'and  ngay_ct <= ''' + @ctDenNg + ''''
--Loc hop dong
	
	select ma_hd into #dmhd from dmhd where 1 = 0
	set @cmd = 'select ltrim(rtrim(ma_hd)) ma_hd
				into #dmhd_tmp
				from dmhd
				Where ' + @key_ngay_hd + ' and ' +  @Condition + ';
				exec CopyColumnFromTable ''#dmhd_tmp'', ''#dmhd'' ;drop table #dmhd_tmp;'
	print @cmd
	Exec sp_executesql @cmd
	

---
	select ma_hd into #v_COHDTH41 from v_COHDTH41 where 1 = 0
	set @cmd = 'select distinct *
				into #v_COHDTH41_tmp
				from v_COHDTH41
				WHERE ' + @key_ngay_ct + ' and (ma_hd in (select ma_hd from #dmhd where isnull(rtrim(ltrim(ma_hd)),'''') <> ''''));
				exec CopyColumnFromTable ''#v_COHDTH41_tmp'', ''#v_COHDTH41'' ;drop table #v_COHDTH41_tmp;'
				
	print @cmd
	Exec sp_executesql @cmd

---
	select ma_hd into #COHDTH41 from v_COHDTH41 where 1 = 0
	set @cmd =  'select *
		into #COHDTH41_temp
		from #v_COHDTH41
		Where ' +  @Filter + '
		exec CopyColumnFromTable ''#COHDTH41_temp'', ''#COHDTH41'' ;drop table #COHDTH41_temp;'
	
	Exec sp_executesql @cmd	
	
	select stt_rec, stt_rec0, ma_ct, ngay_ct, so_ct, dien_giai, ma_ct0, stt_ct_nkc, ma_hd, ma_kh, ten_kh, ten_kh2, ma_kho, ma_vv, ten_vv, ma_vt, ten_vt, ten_vt2, dvt, sl_xuat, sl_nhap, nxt, gia2, gia_nt2, tien2, tien_nt2,
		ma_nt, ma_nx, ma_dvcs, ma_qs, ma_bp, ty_gia
	into #COHDTH41_detail
	from #COHDTH41	
	where rtrim(ltrim(ma_hd)) = rtrim(ltrim(@ma_hd))
		
	if(rtrim(ltrim(@ma_vt)) <> '')
	Begin
		delete from  #COHDTH41_detail where rtrim(ltrim(ma_vt)) <> rtrim(ltrim(@ma_vt))
	End		
	
	
	
	select *, isnull((Select Top 1 udt_gia From udt where 1=0), 0) as gia_xuat,
			  isnull((Select Top 1 udt_gia_nt From udt where 1=0), 0) as gia_nt_x,
			  isnull((Select Top 1 udt_gia From udt where 1=0), 0) as gia_nhap,
			  isnull((Select Top 1 udt_gia_nt From udt where 1=0), 0) as gia_nt_n,
			  isnull((Select Top 1 udt_tien From udt where 1=0), 0) as tien_xuat,
			  isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_nt_x,
			  isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_nhap,
			  isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_nt_n
	into #Output
	from #COHDTH41_detail
	
	update #Output set gia_xuat = gia2, gia_nt_x = gia_nt2 where nxt = 2
	update #Output set gia_nhap = gia2, gia_nt_n = gia_nt2 where nxt <> 2
	update #Output set tien_xuat = CASE WHEN ma_ct NOT IN ('HD3') THEN isnull(tien2,0) ELSE -isnull(tien2,0) END, 
						tien_nt_x = CASE WHEN ma_ct NOT IN ('HD3') THEN isnull(tien_nt2,0) ELSE -isnull(tien_nt2,0) END
	where nxt = 2
	update #Output set tien_nhap = isnull(tien2,0), tien_nt_n = isnull(tien_nt2,0) where nxt <> 2
	
	SELECT SUM(sl_xuat) as t_sl_xuat, SUM(tien_xuat) as t_tien_xuat, SUM(tien_nt_x) as t_tien_nt_x, SUM(tien_nhap) as t_tien_nhap, SUM(tien_nt_n) as t_tien_nt_n, SUM(sl_nhap) as t_sl_nhap from #Output
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct) as stt, * FROM #Output order by ngay_ct, stt_ct_nkc, so_ct

End

--exec COHDTH41_detail '12','VT01', '' , '20121008', '20110101', '20121011', ' 1=1', ' 1 = 1'

