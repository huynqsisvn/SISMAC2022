IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDMTH41' AND type = 'P')
 DROP PROCEDURE [COHDMTH41]

GO
 CREATE PROCEDURE [dbo].[COHDMTH41]
(
	@hdTuNg varchar(8),
	@hdDenNg varchar(8),
	@ctTuNg varchar(8),
	@ctDenNg varchar(8),
	@chiphi char(1),
	@Condition nvarchar(max),
	@Filter nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
declare @cmd nvarchar(max), @key_ngay_hd nvarchar(max), @key_ngay_ct nvarchar(max), @key nvarchar(max)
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
	
	select ma_hdm into #dmhdm from dmhdm where 1 = 0
	set @cmd = 'select ma_hdm
				into #dmhdm_tmp
				from dmhdm
				Where ' + @key_ngay_hd + ' and ' +  @Condition + ';
				exec CopyColumnFromTable ''#dmhdm_tmp'', ''#dmhdm'' ;drop table #dmhdm_tmp;'
	print @cmd
	Exec sp_executesql @cmd
	
-- so lieu thuc hien
	select ma_hdm into #ct70 from ct70 where 1 = 0
	set @cmd = 'select distinct *
	into #v_COHDMTH41_tmp
	from ct70	
	WHERE ' + @key_ngay_ct + ' and (ma_hdm in (select ma_hdm from #dmhdm where isnull(rtrim(ltrim(ma_hdm)),'''') <> ''''));
	exec CopyColumnFromTable ''#v_COHDMTH41_tmp'', ''#ct70'' ;drop table #v_COHDMTH41_tmp;'
	
	print @cmd
	Exec sp_executesql @cmd
	
	select ma_hdm into #COHDMTH41 from v_COHDMTH41
	
	set @cmd =  'select ma_hdm, ma_vt, stt_rec0, sum(sl_nhap - sl_xuat) as sl_nhap,
						sum(isnull(tien0, 0) - isnull(tien_xuat, 0)) as tien, sum(isnull(tien_nt0, 0) - isnull(tien_nt_x, 0)) as tien_nt,
						sum(isnull(cp_nt, 0)) as cp_nt, sum(isnull(cp, 0)) as cp
		into #COHDMTH41_temp
		from #ct70
		Where ' +  @Filter + '
		Group by ma_hdm, ma_vt, stt_rec0;
		exec CopyColumnFromTable ''#COHDMTH41_temp'', ''#COHDMTH41'' ;drop table #COHDMTH41_temp;'
	print @cmd
	Exec sp_executesql @cmd
	select ma_hdm, ma_vt, sl_nhap, tien, tien_nt, cp_nt, cp, stt_rec0,
			(Select Top 1 udt_ngay_ct From udt ) as ngay_hdm,
			(Select Top 1 udt_stt_rec From udt ) as stt_rec,
			
			(Select Top 1 udt_ma_ct From udt ) as ma_ct,
			(Select Top 1 udt_ngay_ct From udt ) as ngay_ct,
			(Select Top 1 udt_so_ct From udt ) as so_ct,
			(Select Top 1 udt_ten_dien_giai From udt ) as dien_giai,
			(Select Top 1 udt_ten_dien_giai From udt ) as dien_giai2,
			(Select Top 1 udt_ma_kh From udt ) as ma_kh,
			(Select Top 1 udt_ma_kho From udt ) as ma_kho,	
			(Select Top 1 udt_ma_vv From udt ) as ma_vv,
			(Select Top 1 udt_dvt From udt ) as dvt,
			
			(Select Top 1 udt_so_luong From udt ) as sl_kh,
			(Select Top 1 udt_gia From udt ) as gia_kh,
			(Select Top 1 udt_gia_nt From udt ) as gia_kh_nt,					
			(Select Top 1 udt_tien From udt ) as tien_kh,			
			(Select Top 1 udt_tien_nt From udt ) as tien_kh_nt,
			
			(Select Top 1 udt_gia From udt ) as gia,
			(Select Top 1 udt_gia_nt From  udt ) as gia_nt,
			
			(Select Top 1 udt_so_luong From udt ) as sl_cl,
			(Select Top 1 udt_gia From udt ) as gia_cl,
			(Select Top 1 udt_gia_nt From udt ) as gia_cl_nt,					
			(Select Top 1 udt_tien From udt ) as tien_cl,			
			(Select Top 1 udt_tien_nt From udt ) as tien_cl_nt
			
	into #COHDMTH4
	from #COHDMTH41
	update a
	set a.dien_giai = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt),
		a.dien_giai2 = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt2), a.dvt = b.dvt
	from #COHDMTH4 as a, dmvt as b
	where a.ma_vt = b.ma_vt
	if(@chiphi = '1')
	Begin
		update #COHDMTH4 set tien_nt = tien_nt + cp_nt, tien = tien + cp
	End
	update #COHDMTH4 SET gia = isnull(tien,0)/sl_nhap, gia_nt = isnull(tien_nt, 0)/sl_nhap where sl_nhap <> 0
	
	--Tinh tong cong
	select ma_hdm, sum(isnull(sl_kh,0)) as sl_kh, sum(isnull(tien_kh, 0)) as tien_kh, sum(isnull(tien_kh_nt, 0)) as tien_kh_nt,
					sum(isnull(sl_nhap,0)) as sl_nhap, sum(isnull(tien, 0)) as tien, sum(isnull(tien_nt, 0)) as tien_nt,
					sum(isnull(sl_cl,0)) as sl_cl, sum(isnull(tien_cl, 0)) as tien_cl, sum(isnull(tien_cl_nt, 0)) as tien_cl_nt
	into #Total_tmp
	from #COHDMTH4
	group by ma_hdm
	
	select ma_hdm, sl_kh, tien_kh, tien_kh_nt, sl_nhap, tien, tien_nt, sl_cl, tien_cl, tien_cl_nt,
			(Select Top 1 udt_ten_dien_giai From udt ) as dien_giai,
			(Select Top 1 udt_ten_dien_giai From udt ) as dien_giai2,
			(Select Top 1 udt_ma_kh From udt ) as ma_kh,
			(Select Top 1 udt_so_ct From udt ) as so_ct,
			(Select Top 1 udt_ngay_ct From udt ) as ngay_ct
	into #Total
	from #Total_tmp
	--select dien_giai from ct70
	update a
	set a.ma_kh = b.ma_kh,
		a.ngay_ct = b.ngay_ct,
		a.so_ct = b.so_ct
	from #Total as a, dmhdm as b
	where a.ma_hdm = b.ma_hdm
	
	update a
	set a.dien_giai = rtrim(b.ma_kh) + ' - ' + rtrim(b.ten_kh),
		a.dien_giai2 = rtrim(b.ma_kh) + ' - ' + rtrim(b.ten_kh2)
	from #Total as a, dmkh as b
	where a.ma_kh = b.ma_kh
	
	ALTER TABLE #COHDMTH4 ADD ftag numeric(2,0)
	update #COHDMTH4	set ftag = 5
	
	insert #COHDMTH4(ftag,ma_hdm, ma_vt, dvt, sl_nhap, tien, tien_nt, cp_nt, cp, ngay_hdm, stt_rec, stt_rec0, ma_ct, ngay_ct, so_ct, dien_giai,dien_giai2, ma_kh, ma_kho, ma_vv, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, gia, gia_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt)
	select 1,ma_hdm, '', '', sl_nhap, tien, tien_nt, 0, 0, null, '', '', '', ngay_ct, so_ct, dien_giai,dien_giai2, ma_kh, '', '', sl_kh, 0, 0, tien_kh, tien_kh_nt, 0, 0, sl_cl, 0, 0, tien_cl, tien_cl_nt
	from #Total
	
	update a
	set a.ngay_hdm = b.ngay_ct
	from #COHDMTH4 as a, dmhdm as b
	where a.ma_hdm = b.ma_hdm
	
	select SUM(sl_nhap) as sl_nhap, SUM(tien) as tien, SUM(tien_nt) as tien_nt from #COHDMTH4 WHERE ftag = 1
	select * from #COHDMTH4 order by ngay_hdm, ma_hdm , ftag, stt_rec0
	
End
--exec COHDMTH41 '20130101' , '20131230', '20130101', '20131230', '1', ' 1=1 ', '1 = 1'

