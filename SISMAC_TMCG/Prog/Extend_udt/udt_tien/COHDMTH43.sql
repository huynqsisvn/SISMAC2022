IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COHDMTH43' AND type = 'P')
 DROP PROCEDURE [COHDMTH43]

GO



 CREATE PROCEDURE [dbo].[COHDMTH43]
(
	@hdTuNg varchar(8),
	@hdDenNg varchar(8),
	@ctTuNg varchar(8),
	@ctDenNg varchar(8),
	@Condition nvarchar(max),
	@Filter nvarchar(max),
	@ps_ck	VARCHAR(1) = '',
	@filternt varchar(1) = '0'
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
	DECLARE @ma_nt0 udt_ma_nt
	
	SELECT @ma_nt0 = value
	FROM options
	where name like 'M_MA_NT0'
	
	if @filternt = 0
		set @Condition = @Condition+' and ma_nt LIKE '''+@ma_nt0+'''';
	else
		set @Condition = @Condition+' and ma_nt not LIKE '''+@ma_nt0+'''';
--Loc hop dong
	
	select ma_hdm into #dmhdm from dmhd where 1 = 0
	set @cmd = 'select ltrim(rtrim(ma_hdm)) as ma_hdm
				into #dmhdm_tmp
				from dmhdm
				Where ' + @key_ngay_hd + ' and ' +  @Condition + ';
				exec CopyColumnFromTable ''#dmhdm_tmp'', ''#dmhdm'' ;drop table #dmhdm_tmp;'
	print @cmd
	Exec sp_executesql @cmd

-- so lieu thuc hien
	select ma_hdm into #v_COHDTH41 from v_COHDTH41 where 1 = 0
	set @cmd = 'select distinct *
				into #v_COHDTH41_tmp
				from v_COHDTH41
				WHERE ' + @key_ngay_ct + ' and (ma_hdm in (select ma_hdm from #dmhdm));
				exec CopyColumnFromTable ''#v_COHDTH41_tmp'', ''#v_COHDTH41'' ;drop table #v_COHDTH41_tmp;'
				
	print @cmd
	Exec sp_executesql @cmd
	
	--select * from #dmhd select * from #v_COHDTH41
	select ma_hdm into #COHDTH41 from v_COHDTH41
	
	set @cmd =  'select ma_hdm, ma_vt, ten_vt, ten_vt2, dvt, Max(stt_rec0) as stt_rec0, sum(sl_nhap) as sl_nhap, sum(sl_xuat) as sl_tl,
						MAX(status2) status2,
						 sum(CASE WHEN '''+@filternt+''' = ''0'' THEN tien0 ELSE tien_nt0 END) as tien,
						 sum(CASE WHEN '''+@filternt+''' = ''0'' THEN tien_xuat ELSE tien_nt_x END) as tien_tl, max(ma_kho) ma_kho, max(ma_vv) ma_vv,max(ma_kh) ma_kh
				into #COHDTH41_temp
				from #v_COHDTH41
				Where ' +  @Filter + '
				Group by ma_hdm, ma_vt, ten_vt, ten_vt2, dvt ;
				exec CopyColumnFromTable ''#COHDTH41_temp'', ''#COHDTH41'' ;drop table #COHDTH41_temp;'
	print @cmd
	Exec sp_executesql @cmd
	select  ma_hdm, ma_vt, ten_vt, ten_vt2, dvt, sl_nhap,sl_tl, tien,tien_tl, stt_rec0,ma_kho,ma_vv,ma_kh,status2,
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_hd,
			isnull((Select Top 1 udt_ma_ct From udt where 1=0), '') as ma_ct,	
			isnull((Select Top 1 udt_ngay_ct From udt where 1=0), null) as ngay_ct,
			isnull((Select Top 1 udt_so_ct From udt where 1=0),'') as so_ct,
			(Select Top 1 udt_ten_dien_giai From udt where 1=0) as dien_giai,	
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as ten_kh,						
			isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as ten_kh2,
			(Select Top 1 udt_ma_kh From udt where 1=0) as ma_kh_dh,
			(Select Top 1 udt_ten_dien_giai From udt where 1=0) as ten_kh_dh,						
			(Select Top 1 udt_ten_dien_giai From udt where 1=0) as ten_kh_dh2,
			--isnull((Select Top 1 udt_ma_kh From udt where 1=0),'') as ma_kh,	
			isnull((Select Top 1 udt_ma_nt From  udt where 1=0),'') as ma_nt,
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_kh,				
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_kh,			
			
			isnull((Select Top 1 udt_so_luong From udt where 1=0), 0) as sl_cn,					
			isnull((Select Top 1 udt_tien From udt where 1=0),0) as tien_cn,
			(Select Top 1 udt_ma_dvcs From udt where 1=0) as ma_dvcs
		into #COHDTH4
	from #COHDTH41
	
	update a
	set a.ten_kh = rtrim(b.ten_kh),
		a.ten_kh2 = rtrim(b.ten_kh2),
		a.so_ct = ltrim(rtrim(a.ma_hdm))
	from #COHDTH4 as a, dmkh as b
	where a.ma_kh = b.ma_kh

--LAY SO LIEU KE HOACH
	declare @cmd1 nvarchar(max)
	select ma_hdm into #KEHOACH from [v_COHDMTH43] WHERE  1 = 0
	set @cmd1 = 'select ma_hdm, ma_vt, dvt, ma_nt, SUM(so_luong) as sl_kh,ten_vt, ten_vt2 , ten_kh, ten_kh2, SUM(CASE WHEN '''+@filternt+''' = 0 THEN tien ELSE tien_nt END) as tien_kh, MAX(stt_rec0) stt_rec0,
					ma_kho, ma_vv,ma_kh, status2
				into #KEHOACH_tmp
				from [v_COHDMTH43]
				where  ma_hdm in (select ma_hdm from #dmhdm) AND ' +  @Filter + '
				GROUP BY ma_hdm, ma_vt, dvt, ma_nt,ten_vt, ten_vt2 , ten_kh, ten_kh2, ma_kho, ma_vv,ma_kh,status2				exec CopyColumnFromTable ''#KEHOACH_tmp'', ''#KEHOACH'' ;drop table #KEHOACH_tmp;' 
	print @cmd1
	
	Exec sp_executesql @cmd1

-- LAY NHƯNG VAT TU CHƯA THUC HIEN 
	
	select ma_hdm, ma_vt, ten_vt, ten_vt2, dvt, stt_rec0
	into #THIEU
	from #KEHOACH
	where rtrim(ltrim(ma_hdm)) + rtrim(ltrim(ma_vt)) not in (select rtrim(ltrim(ma_hdm)) + rtrim(ltrim(ma_vt)) from #COHDTH4)
	
	insert #COHDTH4(ma_hdm, ma_vt, ten_vt, ten_vt2, dvt, stt_rec0, sl_nhap, tien, sl_tl, tien_tl, ngay_hd, ma_ct, ngay_ct, so_ct, ten_kh, ten_kh2, ma_kh, ma_nt, sl_kh, tien_kh, sl_cn, tien_cn)
	select ma_hdm, ma_vt, ten_vt, ten_vt2, dvt, stt_rec0, 0, 0,0,0, null, '', null, rtrim(ltrim(ma_hdm)), '', '', '', '', 0, 0, 0, 0
	from #THIEU
	
	update a
	set a.sl_kh = b.sl_kh, 
		a.tien_kh = b.tien_kh
	from #COHDTH4 as a, #KEHOACH as b
	where rtrim(ltrim(a.ma_hdm)) + rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_hdm)) + rtrim(ltrim(b.ma_vt)) --and a.stt_rec0 = b.stt_rec0
	
	update a
	set a.sl_cn = a.sl_kh - a.sl_nhap + a.sl_tl, 
		a.tien_cn = a.tien_kh - a.tien + a.tien_tl
	from #COHDTH4 as a
	
	--UPDATE #COHDTH4
	--SET status2 = CASE WHEN  sl_cn > 0 THEN '1' ELSE '2' END
	--WHERE ISNULL(status2,'1') = '1'
	
	
-- Tinh tong cong
	select ma_hdm, sum(isnull(sl_kh, 0)) as sl_kh, sum(isnull(tien_kh, 0)) as tien_kh,
				sum(isnull(sl_nhap,0)) as sl_nhap, sum(isnull(tien, 0)) as tien,
				sum(isnull(sl_tl,0)) as sl_tl, sum(isnull(tien_tl, 0)) as tien_tl,
				sum(isnull(sl_cn,0)) as sl_cn, sum(isnull(tien_cn, 0)) as tien_cn
	into #Total_tmp
	from #COHDTH4
	group by ma_hdm
	
	
	ALTER TABLE #COHDTH4 ADD ftag numeric(2,0)
	update #COHDTH4	set ftag = 5
	
	--insert #COHDTH4(stt, ftag,ma_hd, ma_vt, ten_vt, dvt, sl_xuat, tien, tien_nt, ngay_hd, ma_ct, ngay_ct, so_ct, dien_giai, dien_giai2, ma_kh, ma_nt, sl_kh, gia_kh, gia_kh_nt, tien_kh, tien_kh_nt, sl_cl, gia_cl, gia_cl_nt, tien_cl, tien_cl_nt, gia, gia_nt)
	--select stt, 1,ma_hd, ma_kh, '', '', sl_xuat, tien, tien_nt, ngay_ct, '', ngay_ct, ltrim(rtrim(so_ct)), dien_giai, dien_giai2, ma_kh, '', sl_kh, 0, 0, tien_kh, tien_kh_nt, sl_cl, 0, 0, tien_cl, tien_cl_nt, 0, 0 
	--from #Total	
	update a
	set a.ngay_hd = b.ngay_ct,
		a.dien_giai = b.dien_giai,
		a.ma_kh_dh	= b.ma_kh,
		a.ten_kh_dh = rtrim(c.ten_kh),
		a.ten_kh_dh2 = rtrim(c.ten_kh2),
		--update ma_kh = ma_kh_dh
		a.ma_kh	= b.ma_kh,
		a.ten_kh = rtrim(c.ten_kh),
		a.ten_kh2 = rtrim(c.ten_kh2),
		a.status2 = b.status2	,
		a.ma_dvcs = b.ma_dvcs	,
		a.ma_nt = b.ma_nt
	from #COHDTH4 as a INNER JOIN dmhdm b ON rtrim(ltrim(a.ma_hdm)) = rtrim(ltrim(b.ma_hdm))
			INNER JOIN dmkh as c ON b.ma_kh = c.ma_kh	
	where a.ma_hdm = b.ma_hdm
	
	UPDATE #COHDTH4 SET ma_hdm = dbo.padl(rtrim(ma_hdm), dbo.fsize('dmhdm', 'ma_hdm'), ' ')

	if @ps_ck = '1'
	BEGIN
		--con thuc hien
		DELETE FROM #COHDTH4 WHERE ISNULL(status2,'1') != '1'
	END
	if @ps_ck = '2'
	BEGIN
		--da hoan thanh
		DELETE FROM #COHDTH4 WHERE ISNULL(status2,'1') != '2'
	END
	
	SELECT ROW_NUMBER() OVER(PARTITION BY ma_hdm ORDER BY ma_hdm , ftag,ngay_hd, stt_rec0) as rn, * 
		INTO #tmp
	FROM #COHDTH4 
		
	SELECT ROW_NUMBER() OVER(ORDER BY ma_hdm , ftag,ngay_hd, stt_rec0) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
		
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
		
	INSERT INTO #result
		SELECT * FROM #tmp2
	
	UPDATE #result SET status2 = ISNULL(status2,'1')
		

	select *,CASE WHEN status2 = 1 THEN N'Đang thực hiện' ELSE N'Đã đóng' END as ten_status2
	,CASE WHEN status2 = 1 THEN N'Processing' ELSE N'Closed' END as ten_status22
	from #result order by ma_hdm , ftag,ngay_hd, stt_rec0,rn
End
--



