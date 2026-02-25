IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARCTBH1' AND type = 'P')
 DROP PROCEDURE [ARCTBH1]

GO
 CREATE PROCEDURE [dbo].[ARCTBH1]
(
	@TuNg varchar(8),
	@DenNg varchar(8),
	@tk_dt udt_para_ma_dm,
	@tk_gt udt_para_ma_dm,
	@tk_thue udt_para_ma_dm,
	@tk_thue_gt udt_para_ma_dm,
	@filter varchar(max)
)
--Luu y: bao cao nay dung chung report voi GLTH3
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	declare @KeyDt nvarchar(max), @KeyGt nvarchar(max)	
--Key doanh thu
	
	--set @KeyDt = '((ma_ct in (''HDA'',''HDX'')) OR ( ma_ct in (''PNF'',''HD4'')))'
	set @KeyDt = '(ma_ct in (''HDA'',''HDX''))'
	
	if(@tk_dt <> '')
	Begin
		set @KeyDt = '(((tk_dt LIKE ''' + Replace(Replace(@tk_dt, ' ', ''), ',', '%'' OR tk_dt LIKE ''') + '%'') AND ma_ct in (''HDA'',''HDX''))'
		set @KeyDt = @KeyDt + ' OR ((tk_ck LIKE ''' + Replace(Replace(@tk_gt, ' ', ''), ',', '%'' OR tk_ck LIKE ''') + '%'') AND ma_ct in (''PNF'',''HD4'')))'	
	End

--Key giam tru
	set @KeyGt = 'ma_ct in (''PNF'',''HD4'') AND ma_ct not in (''HDA'',''HDX'')'
	
	if(@tk_gt <> '')
	Begin
		set @KeyGt = '(tk_tl LIKE ''' + Replace(Replace(@tk_gt, ' ', ''), ',', '%'' OR tk_tl LIKE ''') + '%'') AND '+@KeyGt
	End
	
	if(@tk_thue <> '')
	Begin
		set @KeyDt = @KeyDt + ' AND ((tk_thue_no LIKE ''' + Replace(Replace(@tk_thue, ' ', ''), ',', '%'' OR tk_thue_no LIKE ''') + '%'') OR '
		set @KeyDt = @KeyDt + '(tk_thue_co LIKE ''' + Replace(Replace(@tk_thue, ' ', ''), ',', '%'' OR tk_thue_co LIKE ''') + '%'')) '
	End
	
	if(@tk_thue_gt <> '')
	Begin
		set @keyGT = @keyGT + ' AND ((tk_thue_no LIKE ''' + Replace(Replace(@tk_thue_gt, ' ', ''), ',', '%'' OR tk_thue_no LIKE ''') + '%'') OR '
		set @keyGT = @keyGT + '(tk_thue_co LIKE ''' + Replace(Replace(@tk_thue_gt, ' ', ''), ',', '%'' OR tk_thue_co LIKE ''') + '%'')) '
	End
	
	print @KeyDT
	print @keyGT
--
	select * into #ARCTBH0 FROM v_ARCTBH1 where 1 = 0
	declare @cmd nvarchar(max)
	set @cmd = 'select stt_rec, stt_rec0, ma_ct, so_ct, ngay_ct, ngay_lct,
	ma_dvcs, ma_nx, tk_dt, tk_tl, tk_ck,
	ma_nt, ty_gia,
	gia2, gia_nt2, ma_kh, ma_vt, ma_kho, dien_giai,
	sl_nhap, tien_nhap, tien_nt_n,
	sl_xuat, tien_xuat, tien_nt_x, tien2, tien_nt2,thue, thue_nt,
	ck as c_khau, ck_nt as c_khau_nt, ten_kh, ten_kh2, ten_vt, dvt, ten_kho, tk_km as tk_du,
	tk_km, tk_vt, tk_gv, ma_bp, ma_vv, ma_qs
	into #ARCTBH0_tmp
	from v_ARCTBH1
	where ngay_ct between ''' + @TuNg + ''' and ''' + @DenNg + ''' and '  + @filter + ' and ' + @keyDT + ' ;
	exec CopyColumnFromTable ''#ARCTBH0_tmp'', ''#ARCTBH0'' ;drop table #ARCTBH0_tmp;'
	print @cmd
	Exec sp_executesql @cmd
	--select * from #ARCTBH0
--

	/*Sua theo ma loi 148746650*/

	set @cmd = 'INSERT #ARCTBH0(stt_rec, stt_rec0, ma_ct, so_ct, ngay_ct, ngay_lct,
									ma_dvcs, ma_nx, tk_dt, tk_tl, tk_ck,
									gia2, gia_nt2, ma_kh, ma_vt, ma_kho, dien_giai,
									sl_nhap, tien_nhap, tien_nt_n,
									sl_xuat, tien_xuat, tien_nt_x, tien2, tien_nt2,thue, thue_nt,
									c_khau, c_khau_nt, ten_kh, ten_kh2, ten_vt, dvt, ten_kho, tk_du,
									tk_km, tk_vt, tk_gv, ma_bp, ma_vv, ma_qs)
				 SELECT stt_rec, stt_rec0, ma_ct, so_ct as so_ct, ngay_ct, ngay_lct,
									ma_dvcs, ma_nx, tk_dt, tk_tl, tk_ck,
									gia2, gia_nt2, ma_kh, ma_vt, ma_kho, dien_giai,
									sl_nhap, tien_nhap, tien_nt_n,
									sl_xuat, tien_xuat, tien_nt_x, tien2, tien_nt2,thue, thue_nt,
									ck, ck_nt, ten_kh, ten_kh2, ten_vt, dvt, ten_kho, tk_km,
									tk_km, tk_vt, tk_gv, ma_bp, ma_vv, ma_qs
				FROM v_ARCTBH1
				WHERE stt_rec + stt_rec0 NOT IN (SELECT stt_rec + stt_rec0 FROM #ARCTBH0) AND ngay_ct between ''' + @TuNg + ''' and ''' + @DenNg + ''' and '  + @filter + ' and ' + @keyGT
	print @cmd
	Exec sp_executesql @cmd
	--select * from v_ARCTBH1 where so_ct like '%0000017%'
	update #ARCTBH0 set tk_du = ma_nx where isnull(tk_du,'') = ''
	
	
	select a.*,	(Select Top 1 udt_so_luong From udt ) as so_luong,
				(Select Top 1 udt_gia From udt ) as gia_ban,	
				(Select Top 1 udt_gia_nt From udt ) as gia_ban_nt,
				(Select Top 1 udt_tien From udt ) as dthu,	
				(Select Top 1 udt_tien_nt From  udt ) as dthu_nt,
				(Select Top 1 udt_tien From udt ) as dthu_gt,
				(Select Top 1 udt_tien_nt From udt ) as dthu_gt_nt,
				(Select Top 1 udt_tien From udt ) as tvon,					
				(Select Top 1 udt_tien_nt From udt ) as tvon_nt,			
				(Select Top 1 udt_tien From udt ) as tvon_gt,
				(Select Top 1 udt_tien_nt From udt ) as tvon_gt_nt,
				(Select Top 1 udt_tien From udt ) as giam_tru,
				(Select Top 1 udt_tien_nt From udt ) as giam_t_nt,
				b.ma_ct_in as ma_ct0,
				b.stt_ct_nkc,
				CAST(NULL AS Int) as stt
	into #ARCTBH1
	from #ARCTBH0 a left join dmct b ON a.ma_ct = b.ma_ct

	update #ARCTBH1 set giam_tru = dthu_gt + c_khau, giam_t_nt = dthu_gt_nt + c_khau_nt
	
	update #ARCTBH1
	set so_luong = sl_xuat, gia_ban = gia2,	gia_ban_nt = gia_nt2, dthu = tien2, dthu_nt = tien_nt2,	tvon = tien_xuat, tvon_nt = tien_nt_x
	where ltrim(rtrim(ma_ct)) = 'HDA' or ltrim(rtrim(ma_ct)) = 'HDX'
	
	update #ARCTBH1
	set tvon_gt = tien_nhap, tvon_gt_nt = tien_nt_n, dthu_gt = tien2, dthu_gt_nt = tien_nt2,
		so_luong = sl_nhap--143105902
	where ltrim(rtrim(ma_ct)) in ('PNF','HD4')
	
	select sum(so_luong) as t_so_luong, sum(tvon) as t_tvon, sum(tvon_nt) as t_tvon_nt, sum(tvon_gt) as t_tvon_gt, sum(tvon_gt_nt) as t_tvon_gt_nt,
		   sum(dthu) as t_dthu, sum(dthu_nt) as t_dthu_nt, sum(dthu_gt) as t_dthu_gt, sum(dthu_gt_nt) as t_dthu_gt_nt,
		   sum(c_khau) as t_c_khau, sum(c_khau_nt) as t_c_khau_nt
	into #Tong
	from #ARCTBH1
	
	DECLARE @Stt INT
	SET @Stt = 0
	UPDATE #ARCTBH1 SET @Stt = @Stt + 1, stt = @Stt

	;WITH CTE
	AS
	(
		Select DISTINCT ngay_ct, stt_ct_nkc, so_ct, stt_rec
		From  #ARCTBH1 
	)
	Select ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct,Stt_rec) as stt, stt_rec
	INTO #NoTmp
	From  CTE
	
	;WITH CTE
	AS
	(
		Select ROW_NUMBER() OVER(PARTITION BY ngay_ct, stt_ct_nkc, so_ct,Stt_rec ORDER BY ngay_ct, stt_ct_nkc, so_ct,Stt_rec) as stt1, *
		From  #ARCTBH1 
	)
	UPDATE a SET stt = CASE WHEN c.stt1 = 1 THEN b.stt ELSE NULL END
		FROM #ARCTBH1 a JOIN #NoTmp b ON a.stt_rec = b.stt_rec
			JOIN CTE c ON a.stt = c.stt
	
	UPDATE #ARCTBH1 SET Thue = 0, thue_nt = 0
	
	select * from #Tong
	select distinct *,
			dbo.trim(so_ct) as so_ct1, ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct) stt 
		from #ARCTBH1 
		order by ngay_ct, stt_ct_nkc, so_ct, stt_rec
End
--exec arctbh1 '20120201', '20120729','', '', '1=1 and ma_vt LIKE ''%'''
--select * from dmct

