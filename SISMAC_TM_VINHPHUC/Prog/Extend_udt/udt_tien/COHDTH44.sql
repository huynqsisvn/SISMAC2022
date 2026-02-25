IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDTH44' AND type = 'P')
 DROP PROCEDURE [COHDTH44]

GO
 CREATE PROCEDURE [dbo].[COHDTH44]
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
	
	set @cmd =  'select ma_hd, ma_vt, ten_vt, dvt,stt_rec, stt_rec0, sl_xuat - sl_nhap as sl_xuat,
						 CASE WHEN nxt = 2 AND ma_ct NOT IN (''HD3'') THEN tien2 ELSE -tien2 END as tien,
						 CASE WHEN nxt = 2 AND ma_ct NOT IN (''HD3'') THEN tien_nt2 ELSE -tien_nt2 END as tien_nt, 
						 gia2 as gia,
						 gia_nt2 as gia_nt, 
						 ma_bp, ma_kho, ma_vv,ma_kh,
						 ma_ct0, dien_giai, ma_nx, ma_dvcs,ngay_ct,so_ct, ma_ct, ten_kh,ten_kh2, ma_nt,ty_gia
				into #COHDTH41_temp
				from #v_COHDTH41
				Where ' +  @Filter + ';
				exec CopyColumnFromTable ''#COHDTH41_temp'', ''#COHDTH41'' ;drop table #COHDTH41_temp;'
	print @cmd
	Exec sp_executesql @cmd
	select  ma_hd, ma_vt, ten_vt, dvt,stt_rec, sl_xuat, tien, tien_nt, stt_rec0,ma_bp,ma_kho,ma_vv,ma_kh,
			ma_ct0, dien_giai, ma_nx, ma_dvcs,ngay_ct,so_ct, ma_ct, ten_kh,ten_kh2, ma_nt,ty_gia,
			gia,gia_nt,
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_kh,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_kh,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_kh_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_kh,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_kh_nt,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_cl,
			isnull((Select Top 1 udt_gia From udt where 1=0),0) as gia_cl,
			isnull((Select Top 1 udt_gia_nt From udt where 1=0),0) as gia_cl_nt,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_cl,			
			isnull((Select Top 1 udt_tien_nt From udt where 1=0), 0) as tien_cl_nt
	into #COHDTH41tmp
	from #COHDTH41

	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec,ma_hd ORDER BY ma_hd, ngay_ct, stt_rec0) as rn, * 
		INTO #tmp
	FROM #COHDTH41tmp 
		
	SELECT ROW_NUMBER() OVER(PARTITION BY ma_hd ORDER BY ma_hd, ngay_ct, stt_rec0) as stt, *
		INTO #COHDTH4
	FROM #tmp
	WHERE rn = 1
		
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
		
	INSERT INTO #COHDTH4
		SELECT * FROM #tmp2
		
	--If @ps_ck = 0
	--Begin
	--	Delete #COHDTH4
	--End
--LAY SO LIEU KE HOACH
	declare @cmd1 nvarchar(max)
	select ma_hd 
		into #KEHOACH 
	from v_COHDTH43 
	WHERE  1 = 0
	set @cmd1 = 'select distinct ma_hd, ma_vt, dvt, ma_nt, so_luong as sl_kh,ten_vt, ten_vt2 , ten_kh, ten_kh2, gia2 as gia_kh, gia_nt2 as gia_kh_nt, tien_nt2 as tien_kh_nt, tien2 as tien_kh, stt_rec0,
					ma_bp, ma_kho, ma_vv,ma_kh,ma_ct0, dien_giai, ma_nx, ma_dvcs
				into #KEHOACH_tmp
				from v_COHDTH44
				where  ma_hd in (select ma_hd from #dmhd) AND ' +  @Filter + '
				exec CopyColumnFromTable ''#KEHOACH_tmp'', ''#KEHOACH'' ;drop table #KEHOACH_tmp;' 
	print @cmd1
	
	Exec sp_executesql @cmd1
	
	declare @M_MA_NT0 udt_ma_nt
	select @M_MA_NT0 = value from options where name = 'M_MA_NT0'
	
	update #KEHOACH set gia_kh_nt = 0, tien_kh_nt = 0
	where ma_nt = @M_MA_NT0
-- LAY NHƯNG VAT TU CHƯA THUC HIEN 
	SELECT * INTO #Totalinfo FROM #COHDTH4 

	select ma_hd, ma_vt, ten_vt, dvt, stt_rec0, ma_bp, ma_kho, ma_vv,ma_kh,ma_ct0, dien_giai, ma_nx, ma_dvcs
	into #THIEU
	from #KEHOACH
	where rtrim(ltrim(ma_hd)) + rtrim(ltrim(ma_vt)) not in (select rtrim(ltrim(ma_hd)) + rtrim(ltrim(ma_vt)) from #Totalinfo)
	
	insert #Totalinfo(ma_hd, ma_vt, ten_vt, dvt, stt_rec0, sl_xuat, tien, tien_nt, ma_ct, ngay_ct, so_ct, ten_kh, ten_kh2, ma_kh, ma_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt, gia, gia_nt,ma_ct0, dien_giai, ma_nx, ma_dvcs)
	select ma_hd, ma_vt, ten_vt, dvt, stt_rec0, 0, 0, 0, '', null, rtrim(ltrim(ma_hd)), '', '', '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,ma_ct0, dien_giai, ma_nx, ma_dvcs
	from #THIEU
	
	SELECT udt_ma_hop_dong as ma_hd
		INTO #listhd
	FROM udt
	WHERE 1 = 0;
	
-- Tinh tong cong
	select ma_hd,ma_vt, MAX(isnull(sl_kh, 0)) as sl_kh, MAX(isnull(tien_kh, 0)) as tien_kh, MAX(isnull(tien_kh_nt, 0)) as tien_kh_nt,
				sum(isnull(sl_xuat,0)) as sl_xuat, sum(isnull(tien, 0)) as tien, sum(isnull(tien_nt, 0)) as tien_nt,
				sum(isnull(sl_cl,0)) as sl_cl, sum(isnull(tien_cl, 0)) as tien_cl, sum(isnull(tien_cl_nt, 0)) as tien_cl_nt,
				sum(isnull(gia_cl,0)) as gia_cl, sum(isnull(gia_cl_nt,0)) as gia_cl_nt, 
				sum(isnull(gia_kh,0)) as gia_kh, sum(isnull(gia_kh_nt,0)) as gia_kh_nt,
				sum(isnull(gia,0)) as gia, sum(isnull(gia_nt,0)) as gia_nt
	into #Total_tmp
	from #Totalinfo
	group by ma_hd,ma_vt
	
	update a
	set a.sl_kh = b.sl_kh, a.gia_kh = b.gia_kh, a.gia_kh_nt = b.gia_kh_nt, a.tien_kh = b.tien_kh, a.tien_kh_nt = b.tien_kh_nt
	from #Total_tmp as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	update a
	set a.sl_cl = a.sl_kh - a.sl_xuat, a.tien_cl = a.tien_kh - a.tien, a.tien_cl_nt = a.tien_kh_nt - a.tien_nt
	from #Total_tmp as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	
	update a
	set a.gia_cl = a.tien_cl/a.sl_cl, a.gia_cl_nt = a.tien_cl_nt/a.sl_cl
	from #Total_tmp as a, #KEHOACH as b
	where (rtrim(ltrim(a.ma_hd)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hd)) + rtrim(ltrim(b.ma_vt))) and a.sl_cl <>0 --and a.stt_rec0 = b.stt_rec0 
	
	
	if @ps_ck = '1'
	BEGIN
		--con thuc hien
		DELETE FROM #Total_tmp output deleted.ma_hd into #listhd
		WHERE sl_kh <= sl_xuat
	END
	if @ps_ck = '2'
	BEGIN
		--da hoan thanh
		DELETE FROM #Total_tmp output deleted.ma_hd into #listhd
		WHERE sl_kh > sl_xuat
	END
	DELETE #COHDTH4
	WHERE  EXISTS (SELECT 1 FROM #listhd WHERE #listhd.ma_hd = #COHDTH4.ma_hd)

	select ROW_NUMBER() OVER(ORDER BY ma_hd) as stt, ltrim(rtrim(ma_hd)) as ma_hd, sl_kh, tien_kh, tien_kh_nt, sl_xuat, tien, tien_nt, sl_cl, tien_cl, tien_cl_nt,
			gia_cl, gia_cl_nt, gia_kh, gia_kh_nt,gia,gia_nt,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
			isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0),0) as ngay_ct
	into #Total
	from #Total_tmp
	
	update a
	set a.dien_giai = ISNULL(b.dien_giai,'')
	from #Total as a, dmhd as b
	where a.ma_hd = ltrim(rtrim(b.ma_hd))
	
	--update a
	--set a.dien_giai = rtrim(b.ten_kh), a.dien_giai2 = rtrim(b.ten_kh2)
	--from #Total as a, dmkh as b
	--where a.ma_kh = b.ma_kh
	UPDATE #Total
	SET dien_giai = LTRIM(RTRIM(ma_hd)) + ' - ' + dien_giai
	
	ALTER TABLE #COHDTH4 ADD ftag numeric(2,0)
	update #COHDTH4	set ftag = 5
	
	insert #COHDTH4(ftag,ma_hd,dien_giai, sl_xuat, tien, tien_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt, gia, gia_nt)
	select 1,ma_hd, dien_giai,sl_xuat, tien, tien_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt,gia,gia_nt
	from #Total	
	
	DECLARE @ma_nt0 varchar(50)
	SELECT @ma_nt0 = value FROM options where name LIKE 'M_MA_NT0'
	
	UPDATE #COHDTH4 SET ma_hd = dbo.padl(rtrim(ma_hd), dbo.fsize('dmhd', 'ma_hd'), ' '),
	ty_gia = CASE WHEN ma_nt like @ma_nt0 THEN NULL ELSE ty_gia END,
	ma_nt = CASE WHEN ma_nt like @ma_nt0 THEN NULL ELSE ma_nt END

	select * into #Output from #COHDTH4
	select ISNULL(SUM(sl_xuat),0) as sl_xuat, ISNULL(SUM(tien),0) as tien, ISNULL(SUM(tien_nt),0) as tien_nt, ISNULL(SUM(sl_cl),0) as sl_cl, 
	ISNULL(SUM(sl_kh),0) as sl_kh, ISNULL(SUM(tien_kh),0) as tien_kh, ISNULL(SUM(tien_kh_nt),0) as tien_kh_nt, ISNULL(SUM(tien_cl),0) as tien_cl, 
	ISNULL(SUM(tien_cl_nt),0) as tien_cl_nt 
	from #OUTPUT 
	WHERE ftag = '1'
	
	select * from #Output order by ma_hd, ftag, ngay_ct, stt_rec0,rn
End
--exec [COHDTH43] '20130101' , '20130831', '20130101', '20130831', ' 1=1  ', '1 = 1 '



