IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDTH42' AND type = 'P')
 DROP PROCEDURE [COHDTH42]

GO
 CREATE PROCEDURE [dbo].[COHDTH42]
(
	@hdTuNg varchar(8),
	@hdDenNg varchar(8),
	@ctTuNg varchar(8),
	@ctDenNg varchar(8),
	@Condition nvarchar(max),
	@Filter nvarchar(max),
	@ps_ck	VARCHAR(1) = '*'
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
	set @cmd = 'select ltrim(rtrim(ma_hd)) as ma_hd
				into #dmhd_tmp
				from dmhd
				Where ' + @key_ngay_hd + ' and ' +  @Condition + ';
				exec CopyColumnFromTable ''#dmhd_tmp'', ''#dmhd'' ;drop table #dmhd_tmp;'
	print @cmd
	Exec sp_executesql @cmd
	
-- so lieu thuc hien
	select ma_hd into #v_COHDTH41 from v_COHDTH41 where 1 = 0
	set @cmd = 'select distinct *
				into #v_COHDTH41_tmp
				from v_COHDTH41
				WHERE ' + @key_ngay_ct + ' and (ma_hd in (select ma_hd from #dmhd));
				exec CopyColumnFromTable ''#v_COHDTH41_tmp'', ''#v_COHDTH41'' ;drop table #v_COHDTH41_tmp;'
				
	print @cmd
	Exec sp_executesql @cmd
	--select * from #dmhd select * from #v_COHDTH41
	select ma_hd into #COHDTH41 from v_COHDTH41
	
	set @cmd =  'select ma_hd, ma_vt, ten_vt, dvt, Max(stt_rec0) as stt_rec0, sum(sl_xuat - sl_nhap) as sl_xuat,
						 sum(CASE WHEN nxt = 2 AND ma_ct NOT IN (''HD3'') THEN tien2 ELSE -tien2 END) as tien,
						 sum(CASE WHEN nxt = 2 AND ma_ct NOT IN (''HD3'') THEN tien_nt2 ELSE -tien_nt2 END) as tien_nt,max(ma_bp) ma_bp
				into #COHDTH41_temp
				from #v_COHDTH41
				Where ' +  @Filter + '
				Group by ma_hd, ma_vt, ten_vt, dvt ;
				exec CopyColumnFromTable ''#COHDTH41_temp'', ''#COHDTH41'' ;drop table #COHDTH41_temp;'
	print @cmd
	Exec sp_executesql @cmd
	
	select CAST(NULL as INT) as stt, ma_hd, ma_vt, ten_vt, dvt, sl_xuat, tien, tien_nt, stt_rec0,ma_bp,
			ma_hd as ma_hd_show,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_hd,
			isnull((Select Top 1 udt_ma_ct From udt where 1=0), '') as ma_ct,	
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_ct,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,					
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
			isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,	
			isnull((Select Top 1 udt_ma_nt From  udt where 1=0),'') as ma_nt,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_kh,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_kh,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_kh_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_kh,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_kh_nt,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_cl,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_cl,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_cl_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_cl,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_cl_nt,
			
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia,
			isnull((Select Top 1 udt_gia_nt From  udt where 1=0),0) as gia_nt
	into #COHDTH4
	from #COHDTH41

	update a
	set a.dien_giai = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt),
		a.dien_giai2 = rtrim(b.ma_vt) + ' - ' + rtrim(b.ten_vt2),
		a.so_ct = ltrim(rtrim(a.ma_hd))
	from #COHDTH4 as a, dmvt as b
	where a.ma_vt = b.ma_vt
	
	update a
	set a.ngay_hd = b.ngay_ct
	from #COHDTH4 as a, dmhd as b
	where rtrim(a.ma_hd) = ltrim(b.ma_hd)

	update #COHDTH4 SET gia = isnull(tien,0)/sl_xuat, 
	gia_nt = isnull(tien_nt, 0)/sl_xuat,
	ma_hd_show = ''
	where sl_xuat <> 0
	

	--If @ps_ck = 0
	--Begin
	--	Delete #COHDTH4
	--End
--LAY SO LIEU KE HOACH
--150928155509 yêu cầu chỉ lên những vật tư có trong dk lọc
	declare @cmd1 nvarchar(max)
	select ma_hd into #KEHOACH from v_COHDTH42 WHERE  1 = 0
	set @cmd1 = 'select distinct ma_hd,ngay_hd, ma_vt, dvt, ma_nt, so_luong as sl_kh,ten_vt, ten_vt2 , isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'''') as dien_giai, isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'''') as dien_giai2, gia2 as gia_kh, gia_nt2 as gia_kh_nt, tien_nt2 as tien_kh_nt, tien2 as tien_kh, stt_rec0
				into #KEHOACH_tmp
				from v_COHDTH42
				where  ma_hd in (select ma_hd from #dmhd) AND ' +  @Filter + '
				exec CopyColumnFromTable ''#KEHOACH_tmp'', ''#KEHOACH'' ;drop table #KEHOACH_tmp;' 
	print @cmd1
	
	Exec sp_executesql @cmd1
	
	update #KEHOACH set dien_giai = rtrim(ma_vt) + ' - ' + rtrim(ten_vt), dien_giai2 = rtrim(ma_vt) + ' - ' + rtrim(ten_vt2)
	declare @M_MA_NT0 udt_ma_nt
	select @M_MA_NT0 = value from options where name = 'M_MA_NT0'
	
	update #KEHOACH set gia_kh_nt = 0, tien_kh_nt = 0 where ma_nt = @M_MA_NT0
-- LAY NHƯNG VAT TU CHƯA THUC HIEN 

	select ma_hd,ngay_hd, ma_vt, ten_vt, dvt, dien_giai, dien_giai2, stt_rec0
	into #THIEU
	from #KEHOACH
	where rtrim(ltrim(ma_hd)) + rtrim(ltrim(ma_vt)) not in (select rtrim(ltrim(ma_hd)) + rtrim(ltrim(ma_vt)) from #COHDTH4)
	
	insert #COHDTH4(ma_hd, ma_vt, ten_vt, dvt, stt_rec0, sl_xuat, tien, tien_nt, ngay_hd, ma_ct, ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, ma_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt, gia, gia_nt)
	select ma_hd, ma_vt, ten_vt, dvt, stt_rec0, 0, 0, 0, ngay_hd, '', null, rtrim(ltrim(ma_hd)), dien_giai, dien_giai2, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	from #THIEU
	
	update a
	set a.sl_kh = b.sl_kh, a.gia_kh = b.gia_kh, a.gia_kh_nt = b.gia_kh_nt, a.tien_kh = b.tien_kh, a.tien_kh_nt = b.tien_kh_nt
	from #COHDTH4 as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	update a
	set a.sl_cl = a.sl_kh - a.sl_xuat, a.tien_cl = a.tien_kh - a.tien, a.tien_cl_nt = a.tien_kh_nt - a.tien_nt
	from #COHDTH4 as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	
	update a
	set a.gia_cl = a.tien_cl/a.sl_cl, a.gia_cl_nt = a.tien_cl_nt/a.sl_cl
	from #COHDTH4 as a, #KEHOACH as b
	where (rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt))) and a.sl_cl <>0 --and a.stt_rec0 = b.stt_rec0 

	if @ps_ck = '1'
	BEGIN
		--con thuc hien
		DELETE FROM #COHDTH4 WHERE sl_kh <= sl_xuat
	END
	if @ps_ck = '2'
	BEGIN
		--da hoan thanh
		DELETE FROM #COHDTH4 WHERE sl_kh > sl_xuat
	END
	
-- Tinh tong cong
	select ngay_hd,ma_hd, sum(isnull(sl_kh, 0)) as sl_kh, sum(isnull(tien_kh, 0)) as tien_kh, sum(isnull(tien_kh_nt, 0)) as tien_kh_nt,
				sum(isnull(sl_xuat,0)) as sl_xuat, sum(isnull(tien, 0)) as tien, sum(isnull(tien_nt, 0)) as tien_nt,
				sum(isnull(sl_cl,0)) as sl_cl, sum(isnull(tien_cl, 0)) as tien_cl, sum(isnull(tien_cl_nt, 0)) as tien_cl_nt,
				MAX(ma_bp) as ma_bp, ma_hd as ma_hd_show
	into #Total_tmp
	from #COHDTH4
	group by ngay_hd,ma_hd
	
	select ROW_NUMBER() OVER(ORDER BY ngay_hd, ltrim(rtrim(ma_hd))) as stt, ltrim(rtrim(ma_hd)) as ma_hd, sl_kh, tien_kh, tien_kh_nt, sl_xuat, tien, tien_nt, sl_cl, tien_cl, tien_cl_nt,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
			isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			ngay_hd,ma_bp, ma_hd_show
	into #Total
	from #Total_tmp

	
	update a
	set a.ma_kh = b.ma_kh,
		a.ma_bp = b.ma_bp
	from #Total as a, dmhd as b
	where a.ma_hd = ltrim(rtrim(b.ma_hd))
	
	update a
	set a.dien_giai = rtrim(b.ten_kh), a.dien_giai2 = rtrim(b.ten_kh2)
	from #Total as a, dmkh as b
	where a.ma_kh = b.ma_kh
	
	ALTER TABLE #COHDTH4 ADD ftag numeric(2,0)
	update #COHDTH4	set ftag = 5,
		ma_bp = ''
	
	insert #COHDTH4(stt, ftag,ma_hd, ma_vt, ten_vt, dvt, sl_xuat, tien, tien_nt, ngay_hd, ma_ct, ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, ma_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt, gia, gia_nt,ma_bp,ma_hd_show)
	select stt, 1,ma_hd, ma_kh, '', '', sl_xuat, tien, tien_nt, ngay_hd, '', ngay_hd, ltrim(rtrim(so_ct)), dien_giai, dien_giai2, ma_kh, '', sl_kh, 0, 0, tien_kh, tien_kh_nt, sl_cl, 0, 0, tien_cl, tien_cl_nt, 0, 0 ,ma_bp,ma_hd_show
	from #Total
	
	--update a
	--set a.ngay_hd = b.ngay_ct
	--from #COHDTH4 as a, dmhd as b
	--where a.ma_hd = b.ma_hd
	DECLARE @len int
	SELECT @len = CHARACTER_MAXIMUM_LENGTH 
	from information_schema.columns where domain_name like 'udt_so_ct'	
	
	UPDATE 	#COHDTH4
	SET ma_hd = dbo.[PADL](rtrim(ltrim(ma_hd)),@len,' ')

	select * into #Output from #COHDTH4 order by ngay_hd, ltrim(rtrim(ma_hd)) , ftag, stt_Rec0
	select SUM(sl_xuat) as sl_xuat, SUM(tien) as tien, SUM(tien_nt) as tien_nt, SUM(sl_cl) as sl_cl, SUM(sl_kh) as sl_kh, SUM(tien_kh) as tien_kh, SUM(tien_kh_nt) as tien_kh_nt, SUM(tien_cl) as tien_cl, SUM(tien_cl_nt) as tien_cl_nt from #OUTPUT WHERE ftag = '1'
	select * from #Output
End
--exec [COHDTH42] '20130101' , '20130831', '20130101', '20130831', ' 1=1  ', '1 = 1 '

