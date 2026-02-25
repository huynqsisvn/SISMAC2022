IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Soth2' AND type = 'P')
 DROP PROCEDURE [Soth2]

GO




--Exec [dbo].[Soth2] '1', '20140101', '20141231', '1=1'
 CREATE PROCEDURE [dbo].[Soth2]
	@loai_bc Char(1), --Nhóm theo
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Advance NVARCHAR(4000) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	IF @Advance = ''
		SET @Advance = '1=1'

	DECLARE @str NVARCHAR(MAX), @strInsert NVARCHAR(MAX), @strSelect NVARCHAR(MAX)
	Set @str = ''
	Set @strInsert = ''
	Set @strSelect = ''
	
	
	--Tao cau truc table de lay du lieu len bao cao
	SELECT *,
			(tien_xuat*0) AS tien_sau_ck, (tien_nt_x*0) AS tien_sau_ck_nt,
	  		(tien_xuat*0) AS tien_hbtl, (tien_nt_x*0) AS tien_hbtl_nt,
			(tien_xuat*0) AS tien_ck_tl, (tien_nt_x*0) AS tien_ck_tl_nt,
			(tien_xuat*0) AS tien_thue_tl, (tien_nt_x*0) AS tien_thue_tl_nt,
			(tien_xuat*0) AS tien_von_tl, (tien_nt_x*0) AS tien_von_tl_nt,
			(tien_xuat*0) AS tien_giam_gia, (tien_nt_x*0) AS tien_giam_gia_nt,
			(tien_xuat*0) AS tien_thue_giam_gia, (tien_nt_x*0) AS tien_thue_giam_gia_nt,
			(tien_xuat*0) AS dt_thuan, (tien_nt_x*0) AS dt_thuan_nt,
			(tien_xuat*0) AS tien_thue_thuan, (tien_nt_x*0) AS tien_thue_thuan_nt,
			(tien_xuat*0) AS tien_von_thuan, (tien_nt_x*0) AS tien_von_thuan_nt,
			
			(tien_nt2*0) as tl_ck, (sl_nhap * 0) AS sl_hbtl,
			0 as km, tk_thue_no as tk_thue, tk_thue_no as tk_thue_du
	INTO #Data 
	FROM v_Soth2 WHERE 1=0

	--Danh cach cot can insert
	SET @strInsert = N'stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		ma_kh, ma_vt, ma_bp,
		ma_kho, ma_vv, ma_nx,
		dien_giai, ma_nt, ty_gia, gia, gia_nt, gia2, gia_nt2,
		sl_xuat, tien_xuat, tien_nt_x, tien2, tien_nt2,	ck, ck_nt, thue, thue_nt,
		tien_sau_ck, tien_sau_ck_nt, tien_hbtl, tien_hbtl_nt, tien_ck_tl, tien_ck_tl_nt,
		tien_thue_tl, tien_thue_tl_nt, tien_von_tl, tien_von_tl_nt,
		tien_giam_gia, tien_giam_gia_nt, tien_thue_giam_gia, tien_thue_giam_gia_nt,
		dt_thuan, dt_thuan_nt, tien_thue_thuan, tien_thue_thuan_nt, tien_von_thuan, tien_von_thuan_nt,
		tl_ck, thue_suat, sl_hbtl, km, tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, 
		tk_thue_no, tk_thue_co, ma_dvcs, ma_qs,tk_thue,tk_thue_du'
	
	--Danh sach cot select	
	SET @strSelect = N'stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		ma_kh, ma_vt, ma_bp,
		ma_kho, ma_vv, ma_nx,
		dien_giai, ma_nt, ty_gia, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia END gia, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia_nt END gia_nt, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia2 END gia2, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia_nt2 END gia_nt2,
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE sl_xuat END sl_xuat, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_xuat END tien_xuat, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt_x END tien_nt_x, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 END tien2,
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 END tien_nt2,	
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck END ck, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck_nt END ck_nt, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue END thue, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue_nt END thue_nt,
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 - ck END tien_sau_ck, 
		CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 - ck_nt end tien_sau_ck_nt,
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
		tien2 as dt_thuan,
		tien_nt2 as dt_thuan_nt,
		thue as tien_thue_thuan,
		thue_nt as tien_thue_thuan_nt,
		tien_xuat - tien_nhap as tien_von_thuan,
		tien_nt_x - tien_nt_n as tien_von_thuan_nt,
		CASE WHEN tien2 <> 0 Then Round(ck / tien2 * 100, 0) ELse 0 End as tl_ck, thue_suat,
		CASE WHEN tk_tl NOT LIKE '''' THEN sl_nhap ELSE 0 END AS sl_hbtl,
		CASE WHEN IsNull(tk_km, '''') = '''' Then 0 Else 1 End as km,
		tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, 
		tk_thue_no, tk_thue_co, ma_dvcs, ma_qs, 
		CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_no ELSE tk_thue_co END tk_thue, 
		CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_co ELSE tk_thue_no END tk_thue_du '
	
	--Do du lieu vao table cau truc
	SET @str = N'INSERT INTO #Data(' + @strInsert + ') SELECT ' + @strSelect + ' FROM v_Soth2 ' +
		' WHERE (ma_ct = ''HDA'' or ma_ct = ''HDX'' or ma_ct = ''PNF'' or ma_ct = ''HD3'') AND ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND ' + @Advance

	EXEC sp_executesql @str
	
	EXEC Setnulltodefaultvalueoftempdb '#Data', 'id'
	
	UPDATE #Data
	SET dt_thuan = tien2 - ck - tien_giam_gia - tien_hbtl + tien_ck_tl,
		dt_thuan_nt = tien_nt2 - ck_nt - tien_giam_gia_nt - tien_hbtl_nt + tien_ck_tl_nt,
		tien_thue_thuan = thue - tien_thue_tl - tien_thue_giam_gia,
		tien_thue_thuan_nt = thue_nt - tien_thue_tl_nt - tien_thue_giam_gia_nt
	----#BRW#
	--SELECT * FROM #Data

	--Chinh sua lai du lieu tuy theo loai bao cao
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		CASE WHEN @loai_bc = '1' THEN ct70.ma_kh WHEN @loai_bc = '4' THEN ct70.ma_vv WHEN @loai_bc = '2' THEN ct70.ma_bp ELSE ct70.ma_nx END ma,
		CASE WHEN @loai_bc = '1' THEN dmkh.ten_kh WHEN @loai_bc = '4' THEN dmvv.ten_vv WHEN @loai_bc = '2' THEN dmbp.ten_bp ELSE dmnx.ten_nx END ten,
		CASE WHEN @loai_bc = '1' THEN dmkh.ten_kh2 WHEN @loai_bc = '4' THEN dmvv.ten_vv2 WHEN @loai_bc = '2' THEN dmbp.ten_bp2 ELSE dmnx.ten_nx2 END ten2,
		CASE WHEN @loai_bc = '1' THEN dmkh.nh_kh1 WHEN @loai_bc = '4' THEN dmvv.nh_vv1 ELSE '' END nh1,
		CASE WHEN @loai_bc = '1' THEN dmkh.nh_kh2 WHEN @loai_bc = '4' THEN dmvv.nh_vv2 ELSE '' END nh2,
		CASE WHEN @loai_bc = '1' THEN dmkh.nh_kh3 WHEN @loai_bc = '4' THEN dmvv.nh_vv3 ELSE '' END nh3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_bp, ct70.ma_nx,
		ct70.dien_giai,
		ct70.ma_nt, ct70.ty_gia,
		ct70.gia, ct70.gia_nt,
		ct70.gia2, ct70.gia_nt2,
		ct70.sl_xuat, ct70.tien_xuat, ct70.tien_nt_x, 
		ct70.tien2, ct70.tien_nt2,
		ct70.ck, ct70.ck_nt, 
		(ct70.tien2 + ct70.thue - ct70.ck) as pt,
		(ct70.tien_nt2 + ct70.thue_nt - ct70.ck_nt) as pt_nt,
		ct70.thue, ct70.thue_nt,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		dmnx.ten_nx, dmnx.ten_nx2,
		ct70.tien_sau_ck, ct70.tien_sau_ck_nt, ct70.tien_hbtl, ct70.tien_hbtl_nt, 
		ct70.tien_ck_tl, ct70.tien_ck_tl_nt, ct70.tien_thue_tl, ct70.tien_thue_tl_nt, 
		ct70.tien_von_tl, ct70.tien_von_tl_nt, ct70.tien_giam_gia, ct70.tien_giam_gia_nt, 
		ct70.tien_thue_giam_gia, ct70.tien_thue_giam_gia_nt, ct70.dt_thuan, ct70.dt_thuan_nt, 
		ct70.tien_thue_thuan, ct70.tien_thue_thuan_nt, ct70.tien_von_thuan, ct70.tien_von_thuan_nt,
		ct70.tl_ck, ct70.thue_suat, ct70.sl_hbtl, ct70.km,
		ct70.tk_dt, ct70.tk_tl, ct70.tk_ck, ct70.tk_km, ct70.tk_gg, ct70.tk_vt, ct70.tk_gv, 
		ct70.tk_thue_no, ct70.tk_thue_co, ct70.ma_dvcs, ct70.ma_qs, ct70.tk_thue, ct70.tk_thue_du
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmbp on dmbp.ma_bp = ct70.ma_bp
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
	WHERE ngay_ct BETWEEN @Ngay_ct1 and @Ngay_ct2
	
	---Loai bao cao = 3 thì xoa bộ phận là null
	if(@loai_bc = '2')
	Begin
		delete from #Ct70Tmp where isnull(ma_bp,'') = ''
	End
	---
	---Loai bao cao = 2 thì xoa du an là null
	if(@loai_bc = '4')
	Begin
		delete from #Ct70Tmp where isnull(ma_vv,'') = ''
	End
	---
	
	--Group by lai de len du lieu bao cao
	SELECT 
		ROW_NUMBER() OVER(ORDER BY ma)  as stt, 
		'5' as fsort,
		'x' as tag,
		ma,
		ten,
		ten2,
		nh1, nh2, nh3,
		sum(sl_xuat) as so_luong, 
		sum(tien2) as tien2, 
		sum(tien_nt2) as tien_nt2, 
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(ck) as ck, 
		sum(ck_nt) as ck_nt, 
		sum(tien2 + thue - ck) as pt,
		sum(tien_nt2 + thue_nt - ck_nt) as pt_nt,
		SUM(tien2 + thue) as t_tien,
		SUM(tien_nt2 + thue_nt) as t_tien_nt,
		sum(tien_xuat) as tien, 
		sum(tien_nt_x) as tien_nt, 
		sum(tien_xuat*0) as gia, sum(tien_nt_x*0) as gia_nt,
		sum(tien_xuat*0) as gia2, sum(tien_nt_x*0) as gia_nt2,
		sum(tien_xuat * 0.00) as ty_le,
		sum(tien_nt_x * 0.00) as ty_le_nt,
		sum(tien2) as lai,
		sum(tien_nt2) as lai_nt,
		Sum(tien_sau_ck) as tien_sau_ck, Sum(tien_sau_ck_nt) as tien_sau_ck_nt, 
		Sum(tien_hbtl) as tien_hbtl, Sum(tien_hbtl_nt) as tien_hbtl_nt, 
		Sum(tien_ck_tl) as tien_ck_tl, Sum(tien_ck_tl_nt) as tien_ck_tl_nt,
		Sum(tien_thue_tl) as tien_thue_tl, Sum(tien_thue_tl_nt) as tien_thue_tl_nt, 
		Sum(tien_von_tl) as tien_von_tl, Sum(tien_von_tl_nt) as tien_von_tl_nt,
		Sum(tien_giam_gia) as tien_giam_gia, Sum(tien_giam_gia_nt) as tien_giam_gia_nt, 
		Sum(tien_thue_giam_gia) as tien_thue_giam_gia, Sum(tien_thue_giam_gia_nt) as tien_thue_giam_gia_nt,
		Sum(dt_thuan) as dt_thuan, Sum(dt_thuan_nt) as dt_thuan_nt, 
		Sum(tien_thue_thuan) as tien_thue_thuan, Sum(tien_thue_thuan_nt) as tien_thue_thuan_nt, 
		Sum(tien_von_thuan) as tien_von_thuan, Sum(tien_von_thuan_nt) as tien_von_thuan_nt
	INTO #Soth2ct
	FROM #Ct70Tmp
	GROUP BY ma, ten, ten2, nh1, nh2, nh3


	--Tinh gia tri cot gia va ty le
	DECLARE @t_sl udt_so_luong,
			@t_tien2 udt_tien,
			@t_tien_nt2 udt_tien_nt, 
			@t_gia udt_gia, 
			@t_gia_nt udt_gia_nt
	
	SELECT @t_sl = SUM(so_luong), @t_tien2 = SUM(tien2), @t_tien_nt2 = SUM(tien_nt2) 
		FROM #Soth2ct
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END
	
	UPDATE #Soth2ct
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END),
		ty_le = CASE @t_tien2 WHEN 0 THEN 0 ELSE ROUND(tien2/@t_tien2*100, 2)  END,
		ty_le_nt = CASE @t_tien_nt2 WHEN 0 THEN 0 ELSE ROUND(tien_nt2/@t_tien_nt2*100, 2)  END,
		lai = tien2 - ck - tien - tien_hbtl - tien_giam_gia + tien_ck_tl + tien_von_tl,
		lai_nt = tien_nt2 - ck_nt - tien_nt - tien_hbtl_nt - tien_giam_gia_nt + tien_ck_tl_nt + tien_von_tl_nt
	--Cân bằng tỷ lệ để đạt 100%
	DECLARE @ty_le numeric(16,2), @ty_le_nt numeric(16,2)
	DECLARE @stt int
	SELECT @ty_le = 100 - SUM(ty_le),
		@ty_le_nt = 100 - SUM(ty_le_nt)
	FROM #Soth2ct
	
	if(@ty_le != 0)
	BEGIN
		SELECT TOP 1 @stt = stt
		FROM #Soth2ct
		WHERE ty_le !=0
		order by stt

		UPDATE #Soth2ct
		SET ty_le = ty_le + @ty_le
		where stt = @stt
	END
	
	if(@ty_le_nt != 0)
	BEGIN
		SELECT TOP 1 @stt = stt
		FROM #Soth2ct
		WHERE ty_le_nt !=0
		order by stt
		
		UPDATE #Soth2ct
		SET ty_le_nt = ty_le_nt + @ty_le_nt
		where stt = @stt
	END
	--SELECT * FROM #Ct70Tmp
	--Tra ket qua man hinh chinh
	SELECT (tien2+thue) as tong_tien_tt_1,(tien_nt2+thue_nt) as tong_tien_tt_1_nt,(tien2-tien)as lai_gop_1,(tien_nt2-tien_nt)as lai_gop_1_nt,* FROM #Soth2ct ORDER BY fSort
	
	--Tra ket qua man hinh chi tiet
	SELECT Row_number() OVER (Partition by #Ct70Tmp.ma, #Ct70Tmp.stt_rec ORDER BY #Ct70Tmp.ngay_ct, dmct.stt_ct_nkc, #Ct70Tmp.so_ct) as rn,
			#Ct70Tmp.*, dmct.ma_ct_in AS ma_ct0, dmct.stt_ct_nkc as stt_ct_nkc 
			INTO #tmp
	FROM #Ct70Tmp
			INNER JOIN dmct ON #Ct70Tmp.ma_ct = dmct.ma_ct
	ORDER BY ngay_ct,dmct.stt_ct_nkc, so_ct
		
	SELECT ROW_NUMBER() OVER(Partition by ma ORDER BY ngay_ct, stt_ct_nkc, so_ct) as stt, *
			INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	update #result
	set tk_thue=tk_thue_du,
	tk_thue_du=tk_thue
	where ma_ct='HD3'
		
	select * from #result
	ORDER BY ngay_ct, stt_ct_nkc, so_ct, rn
	
	--select * from #result
	--where stt_rec='BHD30000231'
	--ORDER BY ngay_ct, stt_ct_nkc, so_ct, rn
	
	IF @loai_bc = '1' --Nhóm theo khách hàng
			SELECT * from dmnhkh
	ELSE
		IF @loai_bc = '4' --Nhóm theo vụ việc
			SELECT * from dmnhvv
		ELSE -- Nhóm theo mã nhập xuất
			SELECT * from dmnhkh WHERE 1 = 0

	--Table summary		
	SELECT 
		sum(so_luong) as so_luong, 
		sum(tien2) as tien2, 
		sum(tien_nt2) as tien_nt2, 
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(ck) as ck, 
		sum(ck_nt) as ck_nt, 
		sum(pt) as pt,
		sum(pt_nt) as pt_nt,
		sum(tien) as tien, 
		sum(tien_nt) as tien_nt, 
		sum(lai) as lai,
		sum(lai_nt) as lai_nt
	FROM #Soth2ct		
END

