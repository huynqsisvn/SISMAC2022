IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH1G_Detail' AND type = 'P')
 DROP PROCEDURE [SOTH1G_Detail]

GO


--Exec [dbo].[SOTH1G_Detail] '20141201', '20141231', 0, ' 1=1 and ma_vt = ''VTMAN01'''
CREATE PROCEDURE [dbo].[SOTH1G_Detail]
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@giam_tru tinyint = 1, --khong dung
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cmd nvarchar(max)
	--148773432
	SELECT stt_rec, ngay_ct, ma_ct_in, so_ct, ma_kh, ten_kh, ten_kh2, 
		so_hdb,ngay_hdb,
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
		ma_nt, ty_gia, ma_nx, ma_kho, ma_bp, ma_vv, dien_giai, ma_ct,
		0 as km,
		tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, tk_thue_no, tk_thue_co, tk_thue_no as tk_thue, tk_thue_no as tk_thue_du, ma_dvcs, ma_qs
	INTO #SOTH1G_CT2
	FROM v_SOTH1G WHERE 1=0
	

		SET @cmd = 'INSERT INTO #SOTH1G_CT2
		SELECT stt_rec, ngay_ct, (ma_ct_in), (so_ct), 
			(ma_kh), (ten_kh), (ten_kh2), 
			so_hdb,ngay_hdb,
			(ISNULL(sl_gg, 0)) AS so_luong, 
			0 AS gia2, 0 AS gia_nt2, 
			tien2,
			tien_nt2,
			thue_suat ,
			thue , 
			thue_nt,
			CASE WHEN tien2 <> 0 Then Round(ck / tien2 * 100, 0) ELse 0 END,
			ck, 
			ck_nt,
			tien2 - ck ,
			tien_nt2 - ck_nt,
			(tien2 + thue - ck),
			(tien_nt2 + thue_nt - ck_nt),
			0 AS gia, 0 AS gia_nt, 
			(tien_xuat) AS tien, 
			(tien_nt_x) AS tien_nt, 
			(ma_nt), (ty_gia), (ma_nx), (ma_kho), (ma_bp), (ma_vv), (dien_giai), 
			(ma_ct),
			CASE WHEN IsNull(tk_km, '''') = '''' Then 0 Else 1 End as km,
			tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, tk_thue_no, tk_thue_co,
			CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_no ELSE tk_thue_co END as tk_thue,
			CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_co ELSE tk_thue_no END as tk_thue_du, 
			ma_dvcs, ma_qs
		FROM v_SOTH1G
		WHERE ngay_ct >= ''' + @ngay_ct1 + ''' 
			AND ngay_ct <= ''' + @ngay_ct2 + '''
			AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD3'' OR ma_ct = ''PNF'')
			AND ' + @advance + ' 
		
		ORDER BY stt_rec, ngay_ct, stt_rec0'	
		PRINT @cmd
		EXEC sp_executesql @cmd
	--END
	
	DECLARE @t_sl udt_so_luong, 
			@t_tien2 udt_tien, @t_tien_nt2 udt_tien_nt, 
			@t_gia2 udt_gia, @t_gia_nt2 udt_gia_nt,
			@t_thue udt_tien, @t_thue_nt udt_tien_nt,
			@t_pt udt_tien, @t_pt_nt udt_tien_nt
			
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien2 = SUM(tien2), @t_tien_nt2 = SUM(tien_nt2),
		   @t_thue = SUM(thue), @t_thue_nt = SUM(thue_nt),
		   @t_pt = SUM(pt), @t_pt_nt = SUM(pt_nt)
	FROM #SOTH1G_CT2
	
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END

	UPDATE #SOTH1G_CT2
	SET gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END)
		
	-- table tong cong
	SELECT @t_sl AS t_sl, 
		   @t_gia2 AS t_gia2, @t_gia_nt2 AS t_gia_nt2, 
		   @t_tien2 AS t_tien2, @t_tien_nt2 AS t_tien_nt2,
		   @t_thue AS t_thue, @t_thue_nt AS t_thue_nt,
		   @t_pt AS t_pt, @t_pt_nt AS t_pt_nt
		  
		   
	SELECT Row_number() OVER (PARTITION BY stt_rec ORDER BY  ngay_ct, stt_rec) as rn,* 
		INTO #tmp
	FROM #SOTH1G_CT2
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
		
	select * from #result
	ORDER BY ngay_ct,so_ct, stt_rec, rn
END

--exec SOTH1G_Detail '20140101', '20141130', 1, ' ma_vt = ''001'''
--exec SOTH1G '20101201', '20110130', 1, 'ma_gd = 1'
