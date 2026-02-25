IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH1G' AND type = 'P')
 DROP PROCEDURE [SOTH1G]

GO
--Exec [dbo].[SOTH1G] '20141201', '20141231', 0, ' 1=1 and ma_vt = ''VTMAN01'''
 CREATE PROCEDURE [dbo].[SOTH1G]
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@giam_tru tinyint = 0, --khong dung
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cmd nvarchar(max)
	SELECT ma_vt, ten_vt, ten_vt2, dvt, 
		(sl_xuat*0) AS so_luong,
		(gia*0) AS gia, (gia_nt*0) AS gia_nt,
		(tien_xuat*0) AS tien, (tien_nt_x*0) AS tien_nt,
		(gia*0) AS gia2, (gia_nt*0) AS gia_nt2,
		tien2, tien_nt2, thue, thue_nt, ck, ck_nt, 
		(tien_xuat*0) AS pt, (tien_nt_x*0) AS pt_nt
	INTO #SOTH1G_CT
	FROM v_SOTH1G WHERE 1=0
	
	

		SET @cmd = 'INSERT INTO #SOTH1G_CT 
		SELECT ma_vt, MAX(ten_vt) AS ten_vt, MAX(ten_vt2) AS ten_vt2, MAX(dvt) AS dvt,
			SUM(ISNULL(sl_gg, 0)) AS so_luong, 
			0 AS gia, 0 AS gia_nt,
			SUM(tien_xuat) AS tien, 
			SUM(tien_nt_x) AS tien_nt, 
			0 AS gia2, 0 AS gia_nt2,
			SUM(tien2) AS tien2, 
			SUM(tien_nt2) AS tien_nt2,
			SUM(thue) AS thue, 
			SUM(thue_nt) AS thue_nt,
			SUM(ck) AS ck, 
			SUM(ck_nt) AS ck_nt,
			SUM((tien2 + thue - ck)) AS pt,
			SUM((tien_nt2 + thue_nt - ck_nt)) AS pt_nt
		FROM v_SOTH1G
		WHERE ngay_ct >= ''' + @ngay_ct1 + ''' 
			AND ngay_ct <= ''' + @ngay_ct2 + '''
			AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD3'' OR ma_ct = ''PNF'')
			AND ' + @advance + '
		GROUP BY ma_vt
		ORDER BY ma_vt'
		PRINT @cmd
		EXEC sp_executesql @cmd
	
	DECLARE @t_sl udt_so_luong, 
			@t_tien2 udt_tien,@t_tien_nt2 udt_tien_nt, 
			@t_gia2 udt_gia,@t_gia_nt2 udt_gia_nt,
			@t_thue udt_tien,@t_thue_nt udt_tien_nt,
			@t_pt udt_tien,@t_pt_nt udt_tien_nt
			
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien2 = SUM(tien2), @t_tien_nt2 = SUM(tien_nt2),
		   @t_thue = SUM(thue), @t_thue_nt = SUM(thue_nt),
		   @t_pt = SUM(pt), @t_pt_nt = SUM(pt_nt)
	FROM #SOTH1G_CT;
		
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END
	
	UPDATE #SOTH1G_CT
	SET gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END)
		
	-- table tong cong
	SELECT @t_sl AS t_sl, 
		   @t_gia2 AS t_gia2, @t_gia_nt2 AS t_gia_nt2, 
		   @t_tien2 AS t_tien2, @t_tien_nt2 AS t_tien_nt2,
		   @t_thue AS t_thue, @t_thue_nt AS t_thue_nt,
		   @t_pt AS t_pt, @t_pt_nt AS t_pt_nt
	
	-- table chi tiet
	SELECT Row_number() OVER (ORDER BY  a.ma_vt) as stt, a.*,
			b.nh_vt1 as nh_vt1, b.nh_vt2 as nh_vt2, b.nh_vt3 as nh_vt3
	FROM #SOTH1G_CT a
	LEFT JOIN dmvt b ON a.ma_vt = b.ma_vt
	
	---- table chi tiet 2
	--EXEC SOTH1G_Detail @ngay_ct1, @ngay_ct2, @giam_tru, @advance
END

--exec SOTH1G '20140101', '20141231', 1, 'ma_gd = 1'
