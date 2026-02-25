IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH1' AND type = 'P')
 DROP PROCEDURE [SOTH1]

GO
CREATE PROCEDURE [dbo].[SOTH1]
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@giam_tru tinyint = 0, --khong dung
	@advance nvarchar(max),
	@Select NVARCHAR(MAX) = '',
	@Join NVARCHAR(MAX) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cmd nvarchar(max)
	
	SELECT 1 as a
	INTO #SOTH1_CT
	WHERE 1=0

		SET @cmd = 'SELECT Row_number() OVER (ORDER BY  ma_vt) as stt, ma_vt,
			MAX(ten_vt) AS ten_vt, MAX(ten_vt2) AS ten_vt2, MAX(dvt) AS dvt,
			SUM(sl_xuat) AS so_luong, 
			(SELECT udt_gia from udt) AS gia, (SELECT udt_gia_nt from udt) AS gia_nt,
			SUM(tien_xuat) AS tien, 
			SUM(tien_nt_x) AS tien_nt, 
			(SELECT udt_gia from udt) AS gia2, (SELECT udt_gia_nt from udt) AS gia_nt2,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 END) AS tien2, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 END) AS tien_nt2,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue END) AS thue, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue_nt END) AS thue_nt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck END) AS ck, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck_nt END) AS ck_nt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE (tien2 + thue - ck) END) AS pt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE (tien_nt2 + thue_nt - ck_nt) END) AS pt_nt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 + thue END) AS pt_not_ck,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 + thue_nt END) AS pt_not_ck_nt,
			SUM(tien2) AS lai,
			SUM(tien_nt2) AS lai_nt,
			(SELECT udt_ty_le from udt) AS ty_le, (SELECT udt_ty_le from udt)  AS ty_le_nt,
			(SELECT udt_ty_le from udt)  AS ty_le2, (SELECT udt_ty_le from udt)  AS ty_le_nt2,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 - ck END) AS tien_sau_ck,
			SUM(CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 - ck_nt end) AS tien_sau_ck_nt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN sl_nhap ELSE 0 END) as sl_hbtl, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN tien2 ELSE 0 END) as tien_hbtl, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN tien_nt2 ELSE 0 END) as tien_hbtl_nt, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN ck ELSE 0 END) as tien_ck_tl, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN ck_nt ELSE 0 END) as tien_ck_tl_nt, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN thue ELSE 0 END) as tien_thue_tl, 
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN thue_nt ELSE 0 END) as tien_thue_tl_nt,
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN tien_nhap ELSE 0 END) as tien_von_tl,
			SUM(CASE WHEN tk_tl NOT LIKE '''' THEN tien_nt_n ELSE 0 END) as tien_von_tl_nt,
			SUM(CASE WHEN tk_gg NOT LIKE '''' THEN tien2 ELSE 0 END) as tien_giam_gia,
			SUM(CASE WHEN tk_gg NOT LIKE '''' THEN tien_nt2 ELSE 0 END) as tien_giam_gia_nt,
			SUM(CASE WHEN tk_gg NOT LIKE '''' THEN thue ELSE 0 END) as tien_thue_giam_gia, 
			SUM(CASE WHEN tk_gg NOT LIKE '''' THEN thue_nt ELSE 0 END) as tien_thue_giam_gia_nt,
			SUM(sl_xuat) as sl_thuan,
			SUM(tien_xuat) as tien_von_thuan,
			SUM(tien_nt_x) as tien_von_thuan_nt,
			SUM(tien2)  as dt_thuan,
			SUM(tien_nt2)  as dt_thuan_nt,
			SUM(thue) as tien_thue_thuan,
			SUM(thue_nt) as tien_thue_thuan_nt
			INTO #tmp
		FROM v_SOTH1
		WHERE ngay_ct >= ''' + @ngay_ct1 + ''' 
			AND ngay_ct <= ''' + @ngay_ct2 + '''
			AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD3'' OR ma_ct = ''PNF'')
			AND ' + @advance + '
		GROUP BY ma_vt
		ORDER BY ma_vt;
		exec [CopyColumnFromTable]	''#tmp'',''#SOTH1_CT'' '
		PRINT @cmd
		EXEC sp_executesql @cmd
	--Sửa theo UR ngày 21/8/2015 
	--Sl thuần (SL thuần = SL - SL hbtl)
	--Dt thuần (DT thuần = Tiền hàng - Tiền ck - giảm giá - tiền hbtl  + tiền ck tl)
	--Tiền thuế thuần (Tiền thuế thuần = Thuế - Thuế hbtl - thuế giảm giá)
	--Tiền vốn thuần (Tiền vốn thuần = Tiền vốn - Tiền vốn hbtl)
	UPDATE #SOTH1_CT
	SET sl_thuan = so_luong - sl_hbtl,
		dt_thuan = tien2 - ck - tien_giam_gia - tien_hbtl + tien_ck_tl,
		dt_thuan_nt = tien_nt2 - ck_nt - tien_giam_gia_nt - tien_hbtl_nt + tien_ck_tl_nt,
		tien_thue_thuan = thue - tien_thue_tl - tien_thue_giam_gia,
		tien_thue_thuan_nt = thue_nt - tien_thue_tl_nt - tien_thue_giam_gia_nt,
		tien_von_thuan = tien - tien_von_tl,
		tien_von_thuan_nt = tien_nt - tien_von_tl_nt,
		lai = tien2 - ck - tien - tien_hbtl - tien_giam_gia + tien_ck_tl + tien_von_tl,
		lai_nt = tien_nt2 - ck_nt - tien_nt - tien_hbtl_nt - tien_giam_gia_nt + tien_ck_tl_nt + tien_von_tl_nt
		
	UPDATE #SOTH1_CT
	SET pt_not_ck_nt = dt_thuan_nt + tien_thue_thuan_nt,
		pt_not_ck = dt_thuan + tien_thue_thuan
	--END
	
	DECLARE @t_sl udt_so_luong, 
			@t_tien udt_tien,@t_tien_nt udt_tien_nt, 
			@t_gia udt_gia,@t_gia_nt udt_gia_nt,
			@t_tien2 udt_tien,@t_tien_nt2 udt_tien_nt, 
			@t_gia2 udt_gia,@t_gia_nt2 udt_gia_nt,
			@t_thue udt_tien,@t_thue_nt udt_tien_nt,
			@t_ck udt_tien,@t_ck_nt udt_tien_nt,
			@t_pt udt_tien,@t_pt_nt udt_tien_nt,
			@t_pt_not_ck udt_tien, @t_pt_not_ck_nt udt_tien_nt,
			@t_lai udt_tien,@t_lai_nt udt_tien_nt,
			
			@t_tien_sau_ck udt_tien,@t_tien_sau_ck_nt udt_tien_nt,
			@t_sl_hbtl udt_so_luong, 
			@t_tien_hbtl udt_tien,@t_tien_hbtl_nt udt_tien_nt,
			@t_tien_ck_tl udt_tien,@t_tien_ck_tl_nt udt_tien_nt,
			@t_tien_thue_tl udt_tien,@t_tien_thue_tl_nt udt_tien_nt,
			@t_tien_von_tl udt_tien,@t_tien_von_tl_nt udt_tien_nt,
			@t_tien_giam_gia udt_tien,@t_tien_giam_gia_nt udt_tien_nt,
			@t_tien_thue_giam_gia udt_tien,@t_tien_thue_giam_gia_nt udt_tien_nt,
			@t_sl_thuan udt_so_luong, 
			@t_tien_von_thuan udt_tien,@t_tien_von_thuan_nt udt_tien_nt,
			@t_dt_thuan udt_tien,@t_dt_thuan_nt udt_tien_nt,
			@t_tien_thue_thuan udt_tien,@t_tien_thue_thuan_nt udt_tien_nt
			
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt),
		   @t_tien2 = SUM(tien2), @t_tien_nt2 = SUM(tien_nt2),
		   @t_thue = SUM(thue), @t_thue_nt = SUM(thue_nt),
		   @t_ck = SUM(ck), @t_ck_nt = SUM(ck_nt),
		   @t_pt = SUM(pt), @t_pt_nt = SUM(pt_nt),
		   @t_pt_not_ck = SUM(pt_not_ck), @t_pt_not_ck_nt = SUM(pt_not_ck_nt),
		   @t_lai = SUM(lai), @t_lai_nt = SUM(lai_nt),
   		   
   		   @t_tien_sau_ck = SUM(tien_sau_ck), @t_tien_sau_ck_nt = SUM(tien_sau_ck_nt),
   		   @t_sl_hbtl = SUM(sl_hbtl), 
		   @t_tien_hbtl = SUM(tien_hbtl), @t_tien_hbtl_nt = SUM(tien_hbtl_nt),
		   @t_tien_ck_tl = SUM(tien_ck_tl), @t_tien_ck_tl_nt = SUM(tien_ck_tl_nt),
		   @t_tien_thue_tl = SUM(tien_thue_tl), @t_tien_thue_tl_nt = SUM(tien_thue_tl_nt),
		   @t_tien_von_tl = SUM(tien_von_tl), @t_tien_von_tl_nt = SUM(tien_von_tl_nt),
		   @t_tien_giam_gia = SUM(tien_giam_gia), @t_tien_giam_gia_nt = SUM(tien_giam_gia_nt),
		   @t_tien_thue_giam_gia = SUM(tien_thue_giam_gia), @t_tien_thue_giam_gia_nt = SUM(tien_thue_giam_gia_nt),
		   @t_sl_thuan = SUM(sl_thuan), 
		   @t_tien_von_thuan = SUM(tien_von_thuan), @t_tien_von_thuan_nt = SUM(tien_von_thuan_nt),
		   @t_dt_thuan = SUM(dt_thuan), @t_dt_thuan_nt = SUM(dt_thuan_nt),
		   @t_tien_thue_thuan = SUM(tien_thue_thuan), @t_tien_thue_thuan_nt = SUM(tien_thue_thuan_nt)
   		   
	FROM #SOTH1_CT;
		
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END
	
	UPDATE #SOTH1_CT
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END),
		ty_le = CASE tien WHEN 0 THEN 0 ELSE (lai/tien)*100 END,
		ty_le_nt = CASE tien_nt WHEN 0 THEN 0 ELSE (lai_nt/tien_nt)*100 END,
		ty_le2 = CASE tien2 WHEN 0 THEN 0 ELSE (lai/tien2)*100 END,
		ty_le_nt2 = CASE tien_nt2 WHEN 0 THEN 0 ELSE (lai_nt/tien_nt2)*100 END
	
	-- table tong cong
	SELECT @t_sl AS t_sl, 
		   @t_gia AS t_gia, @t_gia_nt AS t_gia_nt, 
		   @t_tien AS t_tien, @t_tien_nt AS t_tien_nt, 
		   @t_gia2 AS t_gia2, @t_gia_nt2 AS t_gia_nt2, 
		   @t_tien2 AS t_tien2, @t_tien_nt2 AS t_tien_nt2,
		   @t_thue AS t_thue, @t_thue_nt AS t_thue_nt,
		   @t_ck AS t_ck, @t_ck_nt AS t_ck_nt,
		   @t_pt AS t_pt, @t_pt_nt AS t_pt_nt,
		   @t_pt_not_ck AS t_pt_not_ck, @t_pt_not_ck_nt AS t_pt_not_ck_nt,
		   @t_lai AS t_lai, @t_lai_nt AS t_lai_nt,
   		   
   		   @t_tien_sau_ck AS t_tien_sau_ck, @t_tien_sau_ck_nt AS t_tien_sau_ck_nt,
   		   @t_sl_hbtl AS t_sl_hbtl, 
		   @t_tien_hbtl AS t_tien_hbtl, @t_tien_hbtl_nt AS t_tien_hbtl_nt,
		   @t_tien_ck_tl AS t_tien_ck_tl, @t_tien_ck_tl_nt AS t_tien_ck_tl_nt,
		   @t_tien_thue_tl AS t_tien_thue_tl, @t_tien_thue_tl_nt AS t_tien_thue_tl_nt,
		   @t_tien_von_tl AS t_tien_von_tl, @t_tien_von_tl_nt AS t_tien_von_tl_nt,
		   @t_tien_giam_gia AS t_tien_giam_gia, @t_tien_giam_gia_nt AS t_tien_giam_gia_nt,
		   @t_tien_thue_giam_gia AS t_tien_thue_giam_gia, @t_tien_thue_giam_gia_nt AS t_tien_thue_giam_gia_nt,
		   @t_sl_thuan AS t_sl_thuan, 
		   @t_tien_von_thuan AS t_tien_von_thuan, @t_tien_von_thuan_nt AS t_tien_von_thuan_nt,
		   @t_dt_thuan AS t_dt_thuan, @t_dt_thuan_nt AS t_dt_thuan_nt,
		   @t_tien_thue_thuan AS t_tien_thue_thuan, @t_tien_thue_thuan_nt AS t_tien_thue_thuan_nt
	
	-- table chi tiet
	
	DECLARE @defaultSelect NVARCHAR(MAX)
	SET @defaultSelect = 'a.ma_vt,a.ten_vt,a.ten_vt2,a.dvt,a.tien_thue_thuan_nt, a.pt_not_ck_nt, a.so_luong, a.dt_thuan_nt, a.tien_nt, a.lai_nt, a.dt_thuan, a.tien, a.lai, a.ty_le2, a.ty_le,a.tien_von_thuan,a.tien_von_thuan_nt,a.tien_von_tl,a.tien_von_tl_nt,a.sl_thuan';
	
	SET @defaultSelect = REPLACE(@defaultSelect, ' ', '')
	print @select 
	SELECT @Select = @Select + ','+items
	FROM dbo.SPLIT(@defaultSelect,',')
	WHERE @Select NOT LIKE '%'+ltrim(rtrim(items))+'%'
	
		
	exec('SELECT '+@Select+'
			FROM #SOTH1_CT a '+@Join+';')
	
END

--exec SOTH1 '20140101', '20141231', 1, 'ma_gd = 1'
