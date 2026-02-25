IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDMTH42' AND type = 'P')
 DROP PROCEDURE [COHDMTH42]

GO
 CREATE PROCEDURE [dbo].[COHDMTH42]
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
--Loc hop dong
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
		
	select ma_hdm into #dmhdm from dmhdm where 1 = 0
	set @cmd = 'select distinct(ma_hdm)
				into #dmhdm_tmp
				from dmhdm
				Where ' + @key_ngay_hd + ' and ' +  @Condition + ';
				exec CopyColumnFromTable ''#dmhdm_tmp'', ''#dmhdm'' ;drop table #dmhdm_tmp;'
	print @cmd
	Exec sp_executesql @cmd
-- so lieu thuc hien
	select ma_hdm into #v_COHDMTH41 from v_COHDMTH41 where 1 = 0
	set @cmd = 'select distinct *
	into #v_COHDMTH41_tmp
	from v_COHDMTH41	
	WHERE ' + @key_ngay_ct + ' and (ma_hdm in (select ma_hdm from #dmhdm where isnull(rtrim(ltrim(ma_hdm)),'''') <> ''''));
	exec CopyColumnFromTable ''#v_COHDMTH41_tmp'', ''#v_COHDMTH41'' ;drop table #v_COHDMTH41_tmp;'
	
	print @cmd
	Exec sp_executesql @cmd
	
	select distinct(ma_hdm) into #COHDMTH41 from v_COHDMTH41 where ma_hdm <> ''
	set @cmd =  'select ma_hdm, ma_vt, dvt, MAX(stt_rec0) stt_rec0, sum(sl_nhap - sl_xuat) as sl_nhap,
						sum(tien0 - tien_xuat) as tien, sum(tien_nt0 - tien_nt_x) as tien_nt,
						sum(cp_nt) as cp_nt, sum(cp) as cp
		into #COHDMTH41_temp
		from #v_COHDMTH41
		Where ' +  @Filter + '
		Group by ma_hdm, ma_vt, dvt ;
		exec CopyColumnFromTable ''#COHDMTH41_temp'', ''#COHDMTH41'' ;drop table #COHDMTH41_temp;'
	print @cmd
	Exec sp_executesql @cmd
	select ma_hdm, ma_vt, dvt, sl_nhap, tien, tien_nt, cp_nt, cp, stt_rec0,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_hdm,
			isnull((Select Top 1 udt_stt_rec From udt where 1=0), null) as stt_rec,
			
			isnull((Select Top 1 udt_ma_ct From udt where 1=0),'') as ma_ct,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_ct,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
			isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,
			isnull((Select Top 1 udt_ma_kho From udt where 1=0),'') as ma_kho,	
			isnull((Select Top 1 udt_ma_vv From udt where 1=0),'') as ma_vv,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_kh,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_kh,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_kh_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_kh,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_kh_nt,
			
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia,
			isnull((Select Top 1 udt_gia_nt From  udt where 1=0),0) as gia_nt,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_cl,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_cl,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_cl_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_cl,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_cl_nt
			
	into #COHDMTH4
	from #COHDMTH41
	--------------	
	--select * from ct70
	update a
	set a.dien_giai = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt), a.dien_giai2 = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt2)
	from #COHDMTH4 as a, dmvt as b
	where a.ma_vt = b.ma_vt
	if(@chiphi = '1')
	Begin
		update #COHDMTH4 set tien_nt = tien_nt + cp_nt, tien = tien + cp
	End
	update #COHDMTH4 SET gia = isnull(tien,0)/sl_nhap, gia_nt = isnull(tien_nt, 0)/sl_nhap where sl_nhap <> 0
	
--LAY SO LIEU KE HOACH
	declare @cmd1 nvarchar(max)
	select ma_hdm_i into #KEHOACH from v_COHDMTH42 WHERE  1 = 0
	set @cmd1 = 'select distinct ma_hdm_i as ma_hdm , ma_vt, dvt, ma_nt, stt_rec0, so_luong as sl_kh, ten_vt , ten_vt2,  isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'''') as dien_giai, isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'''') as dien_giai2, gia0 as gia_kh, gia_nt0 as gia_kh_nt, tien_nt0 as tien_kh_nt, tien0 as tien_kh	
				into #KEHOACH_tmp
				from v_COHDMTH42
				where  ma_hdm_i in (select ma_hdm from #dmhdm) AND ' +  @Filter + '
				exec CopyColumnFromTable ''#KEHOACH_tmp'', ''#KEHOACH'' ;drop table #KEHOACH_tmp;' 
	print @cmd1
	Exec sp_executesql @cmd1
	update #KEHOACH set dien_giai = rtrim(ma_vt) + ' - ' + rtrim(ten_vt),
						dien_giai2 = rtrim(ma_vt) + ' - ' + rtrim(ten_vt2)
	
	declare @M_MA_NT0 udt_para_ma_dm
	select @M_MA_NT0 = value from options where name = 'M_MA_NT0'
	
	update #KEHOACH set gia_kh_nt = 0, tien_kh_nt = 0 where ma_nt = @M_MA_NT0
	update #KEHOACH set gia_kh_nt = 0, gia_kh = 0 where sl_kh = 0
	update #KEHOACH set gia_kh_nt = (tien_kh_nt / sl_kh), gia_kh = (tien_kh / sl_kh) where sl_kh <> 0
	
-- LAY NHƯNG VAT TU CHƯA THUC HIEN 
	select ma_hdm, ma_vt, ten_vt, dvt, dien_giai, dien_giai2, stt_rec0
	into #THIEU
	from #KEHOACH
	where rtrim(ltrim(ma_hdm)) + rtrim(ltrim(ma_vt)) not in (select rtrim(ltrim(ma_hdm)) + rtrim(ltrim(ma_vt)) from #COHDMTH4)
	insert #COHDMTH4(ma_hdm, ma_vt, dvt, stt_rec0, sl_nhap, tien, tien_nt, cp_nt, cp, ngay_hdm, stt_rec, ma_ct, ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, ma_kho, ma_vv, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, gia, gia_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt)
	select ma_hdm, ma_vt, dvt, stt_rec0, 0, 0, 0, 0, 0, null,  '', '', null, '', dien_giai, dien_giai2, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	from #THIEU
	
	update a
	set a.sl_kh = b.sl_kh, a.gia_kh = b.gia_kh, a.gia_kh_nt = b.gia_kh_nt, a.tien_kh = b.tien_kh, a.tien_kh_nt = b.tien_kh_nt
	from #COHDMTH4 as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hdm)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hdm)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
		
	update a
	set a.sl_cl = a.sl_kh - a.sl_nhap, a.tien_cl = a.tien_kh - a.tien, a.tien_cl_nt = a.tien_kh_nt - a.tien_nt
	from #COHDMTH4 as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hdm)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hdm)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	
	update a
	set a.gia_cl = a.tien_cl/a.sl_cl, a.gia_cl_nt = a.tien_cl_nt/a.sl_cl
	from #COHDMTH4 as a, #KEHOACH as b
	where (rtrim(ltrim(a.ma_hdm)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hdm)) + rtrim(ltrim(b.ma_vt))) and a.sl_cl <>0 --and a.stt_rec0 = b.stt_rec0
	
	
	--Tinh tong cong
	select ma_hdm, sum(isnull(sl_kh,0)) as sl_kh, sum(isnull(tien_kh, 0)) as tien_kh, sum(isnull(tien_kh_nt, 0)) as tien_kh_nt,
					sum(isnull(sl_nhap,0)) as sl_nhap, sum(isnull(tien, 0)) as tien, sum(isnull(tien_nt, 0)) as tien_nt,
					sum(isnull(sl_cl,0)) as sl_cl, sum(isnull(tien_cl, 0)) as tien_cl, sum(isnull(tien_cl_nt, 0)) as tien_cl_nt
	into #Total_tmp
	from #COHDMTH4
	group by ma_hdm
	
	select ma_hdm, sl_kh, tien_kh, tien_kh_nt, sl_nhap, tien, tien_nt, sl_cl, tien_cl, tien_cl_nt,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
			isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0),0) as ngay_ct
	into #Total
	from #Total_tmp
	
	update a
	set a.ma_kh = b.ma_kh,
		a.ngay_ct = b.ngay_ct,
		a.so_ct = b.so_ct
	from #Total as a, dmhdm as b
	where a.ma_hdm = b.ma_hdm
	
	update a
	set a.dien_giai = rtrim(b.ma_kh) + ' - ' + rtrim(b.ten_kh), a.dien_giai2 = rtrim(b.ma_kh) + ' - ' + rtrim(b.ten_kh2)
	from #Total as a, dmkh as b
	where a.ma_kh = b.ma_kh
	
	ALTER TABLE #COHDMTH4 ADD ftag numeric(2,0)
	update #COHDMTH4 set ftag = 5
	
	insert #COHDMTH4(ftag,ma_hdm, ma_vt, dvt, sl_nhap, tien, tien_nt, cp_nt, cp, ngay_hdm, stt_rec, stt_rec0, ma_ct, ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, ma_kho, ma_vv, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, gia, gia_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt)
	select 1,ma_hdm, '', '', sl_nhap, tien, tien_nt, 0, 0, null, '', '', '', ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, '', '', sl_kh, 0, 0, tien_kh, tien_kh_nt, 0, 0, sl_cl, 0, 0, tien_cl, tien_cl_nt
	from #Total
	
	--update #COHDMTH4
	--set gia_cl=null,gia_cl_nt=null,gia_kh=null,gia_kh_nt=null,gia=null,gia_nt=null
	--where ftag = 1
	
	
    select SUM(sl_nhap) as sl_nhap, SUM(tien) as tien, SUM(tien_nt) as tien_nt, SUM(tien_kh) as tien_kh, SUM(sl_kh) as sl_kh, SUM(tien_kh_nt) as tien_kh_nt, SUM(sl_cl) as sl_cl, SUM(tien_cl) as tien_cl, SUM(tien_cl_nt) as tien_cl_nt from #COHDMTH4 where ftag = 1

	update a
	set a.ngay_hdm = b.ngay_ct
	from #COHDMTH4 as a, dmhdm as b
	where a.ma_hdm = b.ma_hdm
	
	
	select * from #COHDMTH4 order by ngay_hdm, ma_hdm , ftag, stt_rec0
	
End
--exec COHDMTH42 '20130101' , '20131208', '20130101', '20131208', '1', ' 1=1 ', '1 = 1'
--exec [COHDMTH42] '20100301' , '20120308', '20100301', '20120331','0', ' 1=1 and ma_hdm = ''1002_001''', '1 = 1'
 

