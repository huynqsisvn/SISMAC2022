IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Soth3' AND type = 'P')
 DROP PROCEDURE [Soth3]

GO
--Exec [Soth3] '2', '1', '20140101', '20141231', '1=1' 
 CREATE PROCEDURE [dbo].[Soth3]
	@loai_bc Char(1), --Nhóm theo
	@ct_theo Char(1), --Chi tiết theo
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
	
	--SELECT * INTO #Data FROM v_Soth3 WHERE ngay_ct BETWEEN @Ngay_ct1 and @Ngay_ct2
	--INSERT INTO #Data EXEC sp_executesql @str
	
	--SET @str = N'DELETE FROM #Data WHERE NOT (' + @Advance + ')'
	--select * from ct70;select * from v_soth2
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
			(tien_nt2*0) as tl_ck, (sl_nhap * 0) AS sl_hbtl, (sl_nhap * 0) AS sl_thuan, 
			0 as km,
			tk_thue_no as tk_thue,
			tk_thue_no as tk_thue_du
	INTO #Data 
	FROM v_Soth3 WHERE 1=0
	
	SET @strInsert = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct,' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx, ma_bp,' +
		'ma_nt,' +
		'ty_gia,' +
		'sl_xuat, tien_xuat, tien_nt_x, ' +
		'dien_giai, gia, gia_nt, gia2, gia_nt2, tien2, tien_nt2, ck, ck_nt, thue, thue_nt,
		tien_sau_ck, tien_sau_ck_nt, tien_hbtl, tien_hbtl_nt, tien_ck_tl, tien_ck_tl_nt,
		tien_thue_tl, tien_thue_tl_nt, tien_von_tl, tien_von_tl_nt,
		tien_giam_gia, tien_giam_gia_nt, tien_thue_giam_gia, tien_thue_giam_gia_nt, sl_thuan,
		dt_thuan, dt_thuan_nt, tien_thue_thuan, tien_thue_thuan_nt, tien_von_thuan, tien_von_thuan_nt,
		tl_ck, thue_suat, sl_hbtl, km, tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, 
		tk_thue_no, tk_thue_co, ma_dvcs, ma_qs, tk_thue, tk_thue_du'
		
	SET @strSelect = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct,' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx, ma_bp,' +
		'ma_nt,' +
		'ty_gia,' +
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE sl_xuat END sl_xuat, '+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_xuat END tien_xuat, '+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt_x END tien_nt_x, ' +
		'dien_giai, '+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia END gia,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia_nt END gia_nt,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia2 END gia2,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE gia_nt2 END gia_nt2,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 END tien2,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 END tien_nt2,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck END ck,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE ck_nt END ck_nt,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue END thue,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE thue_nt END thue_nt,'+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien2 - ck END tien_sau_ck, '+
		'CASE WHEN tk_tl NOT LIKE '''' OR tk_gg NOT LIKE '''' THEN 0 ELSE tien_nt2 - ck_nt END tien_sau_ck_nt,'+
		'CASE WHEN tk_tl NOT LIKE '''' THEN tien2 ELSE 0 END as tien_hbtl, 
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
		sl_xuat - sl_nhap as sl_thuan,
		CASE WHEN tk_tl NOT LIKE '''' THEN ck ELSE -ck END + (tien2 - tien_nhap)  as dt_thuan,
		CASE WHEN tk_tl NOT LIKE '''' THEN ck_nt ELSE -ck_nt END + (tien_nt2 - tien_nt_n)  as dt_thuan_nt,
		CASE WHEN tk_tl NOT LIKE '''' THEN -1 Else 1 END * thue as tien_thue_thuan,
		CASE WHEN tk_tl NOT LIKE '''' THEN -1 Else 1 END * thue_nt as tien_thue_thuan_nt,
		tien_xuat - tien_nhap as tien_von_thuan,
		tien_nt_x - tien_nt_n as tien_von_thuan_nt,
		CASE WHEN tien2 <> 0 Then Round(ck / tien2 * 100, 0) ELse 0 End as tl_ck, thue_suat,
		CASE WHEN tk_tl NOT LIKE '''' THEN sl_nhap ELSE 0 END AS sl_hbtl,
		CASE WHEN IsNull(tk_km, '''') = '''' Then 0 Else 1 End as km,
		tk_dt, tk_tl, tk_ck, tk_km, tk_gg, tk_vt, tk_gv, 
		tk_thue_no, tk_thue_co, ma_dvcs, ma_qs,
		CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_no ELSE tk_thue_co END as tk_thue,
		CASE WHEN ma_ct LIKE ''PNF'' THEN tk_thue_co ELSE tk_thue_no END as tk_thue_du'
		
	SET @str = N'INSERT INTO #Data(' + @strInsert + ') SELECT ' + @strSelect + ' FROM v_Soth3 ' +
		' WHERE ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		--' AND nxt = 2 
		' AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' or ma_ct = ''PNF'' or ma_ct = ''HD3'')' + 
		' AND ' + @Advance
		
	EXEC sp_executesql @str
	
	--select * from #Data where ma_vt like 'VTA006          '
	SELECT stt_rec, stt_rec0,
		ma_ct, ngay_ct, ngay_lct, so_ct, dmvt.dvt,
		dmkh.nh_kh1, dmkh.nh_kh2, dmkh.nh_kh3,
		dmvt.nh_vt1, dmvt.nh_vt2, dmvt.nh_vt3,
		ct70.ma_kh, ct70.ma_vt, ct70.ma_bp,
		ma_kho, ct70.ma_vv, ct70.ma_nx,ct70.ma_nt,ct70.ty_gia,
		ct70.sl_xuat, ct70.tien_xuat, ct70.tien_nt_x, 
		ct70.dien_giai,
		ct70.gia, ct70.gia_nt,
		ct70.gia2, ct70.gia_nt2,
		ct70.tien2, ct70.tien_nt2,
		ct70.ck, ct70.ck_nt, 
		ct70.thue, ct70.thue_nt,
		(ct70.tien2 + ct70.thue - ct70.ck) AS pt ,
		(ct70.tien_nt2 + ct70.thue_nt - ct70.ck_nt) AS pt_nt ,
		dmvt.ten_vt, dmvt.ten_vt2,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		dmnx.ten_nx, dmnx.ten_nx2,
		dmbp.ten_bp, dmbp.ten_bp2,
		(Select udt_para_ma_dm From udt) as ma,
		(Select udt_ten_dien_giai From udt) as ten,
		(Select udt_ten_dien_giai From udt) as ten2,
		(Select udt_para_ma_dm From udt) as ma0,
		(Select udt_ten_dien_giai From udt) as ten0,
		(Select udt_ten_dien_giai From udt) as ten02,
		(Select udt_para_ma_dm From udt) as ma1,
		(Select udt_ten_dien_giai From udt) as ten1,
		(Select udt_ten_dien_giai From udt) as ten12,
		ct70.tien_sau_ck, ct70.tien_sau_ck_nt,ct70.tien_hbtl, ct70.tien_hbtl_nt, 
		ct70.tien_ck_tl, ct70.tien_ck_tl_nt, ct70.tien_thue_tl, ct70.tien_thue_tl_nt, 
		ct70.tien_von_tl, ct70.tien_von_tl_nt, ct70.tien_giam_gia, ct70.tien_giam_gia_nt, 
		ct70.tien_thue_giam_gia, ct70.tien_thue_giam_gia_nt, ct70.sl_thuan,
		ct70.dt_thuan, ct70.dt_thuan_nt, 
		ct70.tien_thue_thuan, ct70.tien_thue_thuan_nt, ct70.tien_von_thuan, ct70.tien_von_thuan_nt,
		ct70.tl_ck, ct70.thue_suat, ct70.sl_hbtl, ct70.km,
		ct70.tk_dt, ct70.tk_tl, ct70.tk_ck, ct70.tk_km, ct70.tk_gg, ct70.tk_vt, ct70.tk_gv, 
		ct70.tk_thue_no, ct70.tk_thue_co, ct70.ma_dvcs, ct70.ma_qs, ct70.tk_thue, ct70.tk_thue_du
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
		left join dmbp on dmbp.ma_bp = ct70.ma_bp
	IF @loai_bc = '1' --Nhóm theo mặt hàng (vật tư)
		UPDATE #Ct70Tmp
		SET ma = '',
			ten = CASE WHEN ten_vt IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt) END,
			ten2 = CASE WHEN ten_vt2 IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt2) END,
			ma0 = CASE WHEN ma_vt is null THEN '' ELSE ma_vt END,
			ten0 = ten_vt,
			ten02 = ten_vt2
	ELSE
	IF @loai_bc = '2' --Nhóm theo khách hàng
	begin
		UPDATE #Ct70Tmp
		SET ma = '',
			ten = CASE WHEN ten_kh IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh) END,
			ten2 = CASE WHEN ten_kh2 IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh2) END,
			ma0 = CASE WHEN ma_kh is null THEN '' ELSE ma_kh END,
			ten0 = ten_kh,
			ten02 = ten_kh2
	end
	ELSE
		IF @loai_bc = '3' --Nhóm theo vụ việc
			UPDATE #Ct70Tmp
			SET ma = '',
				ten = CASE WHEN ten_vv IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv) END,
				ten2 = CASE WHEN ten_vv2 IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv2) END,
				ma0 = CASE WHEN ma_vv is null THEN '' ELSE ma_vv END,
				ten0 = ten_vv,
				ten02 = ten_vv2
		ELSE 
			IF @loai_bc = '4' -- 4 - Nhóm theo mã nhập xuất
				UPDATE #Ct70Tmp
				SET ma = '',
					ten = CASE WHEN ten_nx IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx) END,
					ten2 = CASE WHEN ten_nx2 IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx2) END,
					ma0 = CASE WHEN ma_nx is null THEN '' ELSE ma_nx END,
					ten0 = ten_nx,
					ten02 = ten_nx2
			ELSE -- 5 - Nhóm theo nhân viên bán hàng
				UPDATE #Ct70Tmp
				SET ma = '',
					ten = CASE WHEN ten_bp IS NULL THEN ' - ' ELSE RTRIM(ma_bp) + ' - ' + RTRIM(ten_bp) END,
					ten2 = CASE WHEN ten_bp2 IS NULL THEN ' - ' ELSE RTRIM(ma_bp) + ' - ' + RTRIM(ten_bp2) END,
					ma0 = CASE WHEN ma_bp is null THEN '' ELSE ma_bp END,
					ten0 = ten_bp,
					ten02 = ten_bp2
		
	IF @ct_theo = '1' --Chi tiết theo mặt hàng
			UPDATE #Ct70Tmp
			SET ma = ma_vt,
				ten = ten_vt,
				ten2 = ten_vt2,
				ma1 = CASE WHEN ma_vt is null THEN '' ELSE ma_vt END,
				ten1 = ten_vt,
				ten12 = ten_vt2
	ELSE
		IF @ct_theo = '2' --Chi tiết theo khách hàng
			UPDATE #Ct70Tmp
			SET ma = ma_kh,
				ten = ten_kh,
				ten2 = ten_kh2,
				ma1 = CASE WHEN ma_kh is null THEN '' ELSE ma_kh END,
				ten1 = ten_kh,
				ten12 = ten_kh2
		ELSE
			IF @ct_theo ='3' --Chi tiết theo vụ việc
				UPDATE #Ct70Tmp
				SET ma = ma_vv,
					ten = ten_vv,
					ten2 = ten_vv2,
					ma1 = CASE WHEN ma_vv is null THEN '' ELSE ma_vv END,
					ten1 = ten_vv,
					ten12 = ten_vv2
			ELSE
				IF @ct_theo ='4' -- Chi tiết theo mã nhập xuất
					UPDATE #Ct70Tmp
					SET ma = ma_nx,
						ten = ten_nx,
						ten2 = ten_nx2,
						ma1 = CASE WHEN ma_nx is null THEN '' ELSE ma_nx END,
						ten1 = ten_nx,
						ten12 = ten_nx2
				ELSE -- Chi tiết theo nhân viên bán hàng
					UPDATE #Ct70Tmp
					SET ma = ma_bp,
						ten = ten_bp,
						ten2 = ten_bp2,
						ma1 = CASE WHEN ma_bp is null THEN '' ELSE ma_bp END,
						ten1 = ten_bp,
						ten12 = ten_bp2

		
	SELECT 
		CAST(NULL as int)  as stt, 
		'5' as fsort,
		'6' as fsort2,
		'1' as tag,
		ma,
		ten,
		ten2,
		ma0,
		ten0,
		ten02,
		ma1,
		ten1,
		ten12,
		max(dvt) as dvt,
		sum(sl_xuat) as so_luong, 
		sum(tien2) as tien2, 
		sum(tien_nt2) as tien_nt2, 
		sum(ck) as ck, 
		sum(ck_nt) as ck_nt, 
		SUM(tien2 + thue - ck) AS pt ,
		SUM(tien_nt2 + thue_nt - ck_nt) AS pt_nt ,
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien_xuat) as tien, 
		sum(tien_nt_x) as tien_nt, 
		SUM(tien2 - ck - tien_xuat) AS lai,
		SUM(tien_nt2 - ck_nt - tien_nt_x) AS lai_nt,
		Sum(tien_sau_ck) as tien_sau_ck, Sum(tien_sau_ck_nt) as tien_sau_ck_nt, 
		Sum(sl_hbtl) as sl_hbtl,
		Sum(tien_hbtl) as tien_hbtl, Sum(tien_hbtl_nt) as tien_hbtl_nt, 
		Sum(tien_ck_tl) as tien_ck_tl, Sum(tien_ck_tl_nt) as tien_ck_tl_nt,
		Sum(tien_thue_tl) as tien_thue_tl, Sum(tien_thue_tl_nt) as tien_thue_tl_nt, 
		Sum(tien_von_tl) as tien_von_tl, Sum(tien_von_tl_nt) as tien_von_tl_nt,
		Sum(tien_giam_gia) as tien_giam_gia, Sum(tien_giam_gia_nt) as tien_giam_gia_nt, 
		Sum(tien_thue_giam_gia) as tien_thue_giam_gia, Sum(tien_thue_giam_gia_nt) as tien_thue_giam_gia_nt,
		Sum(sl_thuan) as sl_thuan,
		Sum(dt_thuan) as dt_thuan, Sum(dt_thuan_nt) as dt_thuan_nt, 
		Sum(tien_thue_thuan) as tien_thue_thuan, Sum(tien_thue_thuan_nt) as tien_thue_thuan_nt, 
		Sum(tien_von_thuan) as tien_von_thuan, Sum(tien_von_thuan_nt) as tien_von_thuan_nt,
		(select udt_gia from udt ) as gia, (select udt_gia_nt from udt ) as gia_nt,
		(select udt_gia from udt ) as gia2, (select udt_gia_nt from udt ) as gia_nt2,
		(select udt_ty_le from udt ) as ty_le2, (select udt_ty_le from udt ) as ty_le_nt2
	INTO #Soth3ct2
	FROM #Ct70Tmp
	--WHERE ma is not null AND ma != ''
	GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
	ORDER BY ma0, ma1, fSort, fsort2
	
	
	SELECT 
		CAST(NULL as int)  as stt, 
		'5' as fsort,
		'5' as fsort2,
		'0' as tag,
		max(ma) as ma,
		max(ten) as ten,
		max(ten2) as ten2,
		ma0,
		ten0,
		ten02,
		max(ma1) as ma1,
		max(ten1) as ten1,
		max(ten12) as ten12,
		max(dvt) as dvt,
		sum(so_luong) as so_luong, 
		sum(tien2) as tien2, 
		sum(tien_nt2) as tien_nt2, 
		sum(ck) as ck, 
		sum(ck_nt) as ck_nt, 
		SUM(pt) AS pt ,
		SUM(pt_nt) AS pt_nt ,
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien) as tien, 
		sum(tien_nt) as tien_nt, 
		SUM(lai) AS lai,
		SUM(lai_nt) AS lai_nt,
		Sum(tien_sau_ck) as tien_sau_ck, Sum(tien_sau_ck_nt) as tien_sau_ck_nt, 
		Sum(sl_hbtl) as sl_hbtl,
		Sum(tien_hbtl) as tien_hbtl, Sum(tien_hbtl_nt) as tien_hbtl_nt, 
		Sum(tien_ck_tl) as tien_ck_tl, Sum(tien_ck_tl_nt) as tien_ck_tl_nt,
		Sum(tien_thue_tl) as tien_thue_tl, Sum(tien_thue_tl_nt) as tien_thue_tl_nt, 
		Sum(tien_von_tl) as tien_von_tl, Sum(tien_von_tl_nt) as tien_von_tl_nt,
		Sum(tien_giam_gia) as tien_giam_gia, Sum(tien_giam_gia_nt) as tien_giam_gia_nt, 
		Sum(tien_thue_giam_gia) as tien_thue_giam_gia, Sum(tien_thue_giam_gia_nt) as tien_thue_giam_gia_nt,
		Sum(sl_thuan) as sl_thuan,
		Sum(dt_thuan) as dt_thuan, Sum(dt_thuan_nt) as dt_thuan_nt, 
		Sum(tien_thue_thuan) as tien_thue_thuan, Sum(tien_thue_thuan_nt) as tien_thue_thuan_nt, 
		Sum(tien_von_thuan) as tien_von_thuan, Sum(tien_von_thuan_nt) as tien_von_thuan_nt,
		(select udt_gia from udt ) as gia, (select udt_gia_nt from udt ) as gia_nt,
		(select udt_gia from udt ) as gia2, (select udt_gia_nt from udt ) as gia_nt2,
		(select udt_ty_le from udt ) as ty_le2, (select udt_ty_le from udt ) as ty_le_nt2
	INTO #Soth3ct
	FROM #Soth3ct2 
	GROUP BY ma0, ten0, ten02
	--GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
	
	UPDATE #Soth3ct SET dvt = ''
		
		
	DECLARE @t_sl udt_so_luong,		@t_tien udt_tien,		@t_tien_nt udt_tien_nt, 
			@t_tien2 udt_tien,		@t_tien_nt2 udt_tien_nt,
			@t_gia udt_gia ,		@t_gia_nt udt_gia_nt,
			@t_gia2 udt_gia,		@t_gia_nt2 udt_gia_nt,
			@t_thue udt_tien,		@t_thue_nt udt_tien_nt,
			@t_ck udt_tien,			@t_ck_nt udt_tien_nt,
			@t_pt udt_tien,			@t_pt_nt udt_tien_nt,
			@t_lai udt_tien,		@t_lai_nt udt_tien_nt
	
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien),		@t_tien_nt = SUM(tien_nt),
		   @t_tien2 = SUM(tien2),	@t_tien_nt2 = SUM(tien_nt2),
		   @t_thue = SUM(thue),		@t_thue_nt = SUM(thue_nt), 
		   @t_ck = SUM(ck),			@t_ck_nt = SUM(ck_nt), 
		   @t_pt = SUM(pt),			@t_pt_nt = SUM(pt_nt), 
		   @t_lai = SUM(lai),		@t_lai_nt = SUM(lai_nt)
		FROM #Soth3ct
		
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END
	
	UPDATE #Soth3ct
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END),
		ty_le2 = CASE @t_tien2 WHEN 0 THEN 0 ELSE (tien2/@t_tien2)*100 END,
		ty_le_nt2 = CASE @t_tien_nt2 WHEN 0 THEN 0 ELSE (tien_nt2/@t_tien_nt2)*100 END,
		ma = '', 
		ten = RTRIM(ma0) + ' - ' + CASE WHEN ten0 is null THEN '' ELSE ten0 END,
		ten2 = RTRIM(ma0) + ' - ' + CASE WHEN ten02 is null THEN '' ELSE ten02 END
	
	UPDATE #Soth3ct2
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END),
		ty_le2 = CASE @t_tien2 WHEN 0 THEN 0 ELSE (tien2/@t_tien2)*100 END,
		ty_le_nt2 = CASE @t_tien_nt2 WHEN 0 THEN 0 ELSE (tien_nt2/@t_tien_nt2)*100 END
		
	INSERT #Soth3ct SELECT * FROM #Soth3ct2
		
	--sort
	SELECT * INTO #Soth3ct_tmp FROM #Soth3ct 
	ORDER BY ma0, tag, ma1, fSort, fsort2
	--Khai báo biến
	DECLARE @num int
	--Đánh số ngắt quãng
	SET @num = 0
	UPDATE #Soth3ct_tmp 
		SET @num = CASE WHEN RTRIM(tag) = '0' THEN @num ELSE @num + 1 END,
			stt  = CASE WHEN RTRIM(tag) = '0' THEN NULL ELSE @num END
		--SET @num = CASE WHEN RTRIM(ma1) = '' THEN @num ELSE @num + 1 END,
		--	stt  = CASE WHEN RTRIM(ma1) = '' THEN NULL ELSE @num END
	
	SELECT * 
		FROM #Soth3ct_tmp
		ORDER BY ma0, tag, ma1, fSort, fsort2
	
	SELECT ROW_NUMBER() Over(Partition by ma0 + ma1,stt_rec Order by #Ct70Tmp.ngay_ct, dmct.stt_ct_nkc, #Ct70Tmp.so_ct) as rn,  
			#Ct70Tmp.*, dmct.ma_ct_in AS ma_ct0, dmct.stt_ct_nkc as stt_ct_nkc
			INTO #tmp
		FROM #Ct70Tmp
			LEFT JOIN dmct ON #Ct70Tmp.ma_ct = dmct.ma_ct
		--WHERE #Ct70Tmp.ma1 is not null AND #Ct70Tmp.ma1 != ''
		ORDER BY ngay_ct,dmct.stt_ct_nkc, so_ct
	
	SELECT ROW_NUMBER() OVER(Partition by ma0 + ma1 ORDER BY ngay_ct, stt_ct_nkc, so_ct) as stt, *
			INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	SELECT * FROM #result
	ORDER BY ngay_ct, stt_ct_nkc, so_ct, rn
	
	SELECT @t_sl as t_sl, 
		   @t_gia as t_gia, @t_gia_nt as t_gia_nt,
		   @t_gia2 as t_gia2, @t_gia_nt2 as t_gia_nt2,
		   @t_tien as t_tien, @t_tien_nt as t_tien_nt,
		   @t_tien2 as t_tien2, @t_tien_nt2 as t_tien_nt2,
		   @t_thue as t_thue, @t_thue_nt as t_thue_nt,
		   @t_ck as t_ck, @t_ck_nt as t_ck_nt,
		   @t_pt as t_pt, @t_pt_nt as t_pt_nt,
		   @t_lai as t_lai, @t_lai_nt as t_lai_nt
		   
END
	
	--exec [Soth3] '2', '1', '20140101', '20141231', ''
	--exec Soth3 @loai_bc='1',@ct_theo='5',@Ngay_ct1='2012-02-01 00:00:00',@Ngay_ct2='2012-02-29 00:00:00',@Advance='1=1'

