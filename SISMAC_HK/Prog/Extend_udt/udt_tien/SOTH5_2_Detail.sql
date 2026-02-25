IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH5_2_Detail' AND type = 'P')
 DROP PROCEDURE [SOTH5_2_Detail]

GO
CREATE PROCEDURE [dbo].[SOTH5_2_Detail]
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cmd nvarchar(max)
	--148773432
	SELECT stt_rec, ngay_ct, ma_ct_in, so_ct, ma_kh, ten_kh, ten_kh2, 
		ma_vt, ten_vt, ten_vt2,dvt,
		(sl_xuat*0) AS so_luong,
		(gia*0) AS gia2, (gia_nt*0) AS gia_nt2,
		tien2, tien_nt2, 
		thue_suat,
		thue, thue_nt, 
		(tien_nt2*0) as tl_ck,
		ck, ck_nt, 
		(tien2*0) AS tien_sau_ck, (tien_nt2*0) AS tien_sau_ck_nt,
		(tien2*0) AS pt, (tien_nt2*0) AS pt_nt,
		(gia*0) AS gia, (gia_nt*0) AS gia_nt,
		(tien2*0) AS tien, (tien_nt2*0) AS tien_nt,
		(sl_xuat*0) AS sl_hbtl, 
		(tien_xuat*0) AS tien_hbtl, (tien_nt_x*0) AS tien_hbtl_nt,
		(tien_xuat*0) AS tien_ck_tl, (tien_nt_x*0) AS tien_ck_tl_nt,
		(tien_xuat*0) AS tien_thue_tl, (tien_nt_x*0) AS tien_thue_tl_nt,
		(tien_xuat*0) AS tien_von_tl, (tien_nt_x*0) AS tien_von_tl_nt,
		(tien_xuat*0) AS tien_giam_gia, (tien_nt_x*0) AS tien_giam_gia_nt,
		(tien_xuat*0) AS tien_thue_giam_gia, (tien_nt_x*0) AS tien_thue_giam_gia_nt,
		ma_nt, ty_gia, ma_nx, ma_kho, ma_bp, ma_vv, dien_giai, ma_ct,
		0 as km,
		tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, tk_thue_no, tk_thue_co, tk_thue_no as tk_thue, tk_thue_no as tk_thue_du, ma_dvcs, ma_qs
	INTO #SOTH1_CT2
	FROM v_SOTH5_2 WHERE 1=0
	
	--IF @giam_tru = 0
	--BEGIN
	--	SET @cmd = 'INSERT INTO #SOTH1_CT2
	--	SELECT stt_rec, ngay_ct, (ma_ct_in), (so_ct), 
	--		(ma_kh), (ten_kh), (ten_kh2), 
	--		(sl_xuat) AS so_luong, 0 AS gia2, 0 AS gia_nt2, (tien2), (tien_nt2), 
	--		(thue), (thue_nt), (ck), (ck_nt), 
	--		(tien2 + thue - ck) AS pt, (tien_nt2 + thue_nt - ck_nt) AS pt_nt,
	--		0 AS gia, 0 AS gia_nt, (tien_xuat) AS tien, (tien_nt_x) AS tien_nt,
	--		(ma_nt), (ty_gia), (ma_nx), (ma_kho), (ma_bp), (ma_vv), 
	--		(dien_giai), (ma_ct)
	--	FROM v_SOTH1
	--	WHERE ngay_ct >= ''' + @ngay_ct1 + ''' 
	--		AND ngay_ct <= ''' + @ngay_ct2 + '''
	--		AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD2'')
	--		AND ' + @advance + ' 
	--	ORDER BY stt_rec, ngay_ct, stt_rec0'		
	--	PRINT @cmd
	--	EXEC sp_executesql @cmd
	--END
	--ELSE 
	--BEGIN
		--155055170
		SET @cmd = 'INSERT INTO #SOTH1_CT2
		SELECT stt_rec, ngay_ct, (ma_ct_in), (so_ct), 
			(ma_kh), (ten_kh), (ten_kh2), 
			ma_vt, ten_vt, ten_vt2, dvt,
			(sl_xuat) AS so_luong, 
			0 AS gia2, 0 AS gia_nt2, 
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 END, 
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN NULL ELSE thue_suat END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue END, 
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue_nt END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN NULL ELSE CASE WHEN tien2 <> 0 Then Round(ck / tien2 * 100, 0) ELse 0 End END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck END, 
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck_nt END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 - ck  END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 - ck_nt END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE (tien2 + thue - ck) END,
			CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE (tien_nt2 + thue_nt - ck_nt) END,
			0 AS gia, 0 AS gia_nt, 
			(tien_xuat) AS tien, 
			(tien_nt_x) AS tien_nt, 
			CASE WHEN tk_tl NOT LIKE '''' THEN sl_nhap ELSE 0 END AS sl_hbtl,
			CASE WHEN tk_tl NOT LIKE '''' THEN tien2 ELSE 0 END as tien_hbtl, 
			CASE WHEN tk_tl NOT LIKE '''' THEN tien_nt2 ELSE 0 END as tien_hbtl_nt, 
			CASE WHEN tk_tl NOT LIKE '''' THEN ck ELSE 0 END as tien_ck_tl, 
			CASE WHEN tk_tl NOT LIKE '''' THEN ck_nt ELSE 0 END as tien_ck_tl_nt, 
			CASE WHEN tk_tl NOT LIKE '''' THEN thue ELSE 0 END as tien_thue_tl, 
			CASE WHEN tk_tl NOT LIKE '''' THEN thue_nt ELSE 0 END as tien_thue_tl_nt,
			CASE WHEN tk_tl NOT LIKE '''' THEN tien_nhap ELSE 0 END as tien_von_tl,
			CASE WHEN tk_tl NOT LIKE '''' THEN tien_nt_n ELSE 0 END as tien_von_tl_nt,
			CASE WHEN tk_gg NOT LIKE '''' THEN tien2 ELSE 0 END as tien_giam_gia,
			CASE WHEN tk_gg NOT LIKE '''' THEN tien_nt2 ELSE 0 END as tien_giam_gia_nt,
			CASE WHEN tk_gg NOT LIKE '''' THEN thue ELSE 0 END as tien_thue_giam_gia, 
			CASE WHEN tk_gg NOT LIKE '''' THEN thue_nt ELSE 0 END as tien_thue_giam_gia_nt,
			(ma_nt), (ty_gia), (ma_nx), (ma_kho), (ma_bp), (ma_vv), (dien_giai), 
			(ma_ct),
			CASE WHEN IsNull(tk_km, '''') = '''' Then 0 Else 1 End as km,
			tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, tk_thue_no, tk_thue_co,
			CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_no ELSE tk_thue_co END as tk_thue,
			CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_co ELSE tk_thue_no END as tk_thue_du, 
			ma_dvcs, ma_qs
		FROM v_SOTH5_2
		WHERE ngay_ct >= ''' + CONVERT(CHAR(10), @Ngay_ct1, 112) + ''' 
			AND ngay_ct <= ''' + CONVERT(CHAR(10), @Ngay_ct2, 112) + '''
			AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD3'' OR ma_ct = ''PNF'')
			AND ' + @advance + ' 
		
		ORDER BY stt_rec, ngay_ct, stt_rec0'	
		PRINT @cmd
		EXEC sp_executesql @cmd
	--END

	DECLARE @t_sl udt_so_luong, 
			@t_tien udt_tien, @t_tien_nt udt_tien_nt, 
			@t_gia udt_gia, @t_gia_nt udt_gia_nt,
			@t_tien2 udt_tien, @t_tien_nt2 udt_tien_nt, 
			@t_gia2 udt_gia, @t_gia_nt2 udt_gia_nt,
			@t_thue udt_tien, @t_thue_nt udt_tien_nt,
			@t_ck udt_tien, @t_ck_nt udt_tien_nt,
			@t_pt udt_tien, @t_pt_nt udt_tien_nt
			
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt),
		   @t_tien2 = SUM(tien2), @t_tien_nt2 = SUM(tien_nt2),
		   @t_thue = SUM(thue), @t_thue_nt = SUM(thue_nt),
		   @t_ck = SUM(ck), @t_ck_nt = SUM(ck_nt),
		   @t_pt = SUM(pt), @t_pt_nt = SUM(pt_nt)
	FROM #SOTH1_CT2
	
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END

	UPDATE #SOTH1_CT2
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END)
		
	-- table tong cong
	SELECT @t_sl AS t_sl, 
		   @t_gia AS t_gia, @t_gia_nt AS t_gia_nt, 
		   @t_tien AS t_tien, @t_tien_nt AS t_tien_nt, 
		   @t_gia2 AS t_gia2, @t_gia_nt2 AS t_gia_nt2, 
		   @t_tien2 AS t_tien2, @t_tien_nt2 AS t_tien_nt2,
		   @t_thue AS t_thue, @t_thue_nt AS t_thue_nt,
		   @t_ck AS t_ck, @t_ck_nt AS t_ck_nt,
		   @t_pt AS t_pt, @t_pt_nt AS t_pt_nt
		  
		   
	SELECT Row_number() OVER (PARTITION BY stt_rec ORDER BY  ngay_ct, stt_rec) as rn,* 
		INTO #tmp
	FROM #SOTH1_CT2
	ORDER BY ngay_ct
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_rec) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
	--170828161431
	select *
	into #temp
	from #result
	ORDER BY ngay_ct, so_ct, stt_rec, rn
	
	DELETE FROM #result
	update a
	set a.stt=b.stt
	from #temp as a INNER JOIN #temp as b
	on a.stt_rec=b.stt_rec and b.stt is not null
	
	--update #temp set stt = null
	--where rn <>1
	
	--select * from #temp order by stt, rn
	insert into #result
	select * from #temp order by stt, rn
	update #result set stt = null
	where rn <>1
	--HD3
	select *
	into #tmpHD3
	from v_ph23 where stt_rec in (select stt_rec from #result where ma_ct='HD3')
	
	update a
	set a.tk_thue=b.tk_thue_no,
	a.tk_thue_du=b.tk_thue_co
	from #result as a inner join #tmpHD3 as b on a.stt_rec=b.stt_rec
		
	select * from #result
	--ORDER BY ngay_ct,so_ct, stt_rec, rn
	--ORDER BY ngay_ct, so_ct, stt_rec, rn
END

--exec SOTH1_Detail '20140101', '20141130', 1, ' ma_vt = ''001'''
--exec SOTH1 '20101201', '20110130', 1, 'ma_gd = 1'
