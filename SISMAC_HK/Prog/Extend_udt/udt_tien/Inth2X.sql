IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Inth2X' AND type = 'P')
 DROP PROCEDURE [Inth2X]

GO
 CREATE PROCEDURE [dbo].[Inth2X]
	@loai_bc int, --Nhóm theo
	@Ngay_ct1 varchar(8), --Từ ngày
	@Ngay_ct2 varchar(8), --Đến ngày
	@Advance NVARCHAR(MAX) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	Declare @M_ROUND_GIA as int, @M_ROUND_GIA_NT as int
	
	Select Top 1 @M_ROUND_GIA = value From sysvar Where name = 'M_ROUND_GIA'
	Select Top 1 @M_ROUND_GIA_NT = value From sysvar Where name = 'M_ROUND_GIA_NT'
	
	IF @Advance = ''
		SET @Advance = '1=1'
	DECLARE @str NVARCHAR(MAX)
	
	SELECT * INTO #Data FROM v_inth2x WHERE 1=0
	SET @str = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct,' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx,' +
		'ma_nt,' +
		'ty_gia,' +
		'sl_xuat, tien_xuat, tien_nt_x, ' +
		'dien_giai,' +
		'gia, gia_nt,' +
		'gia0, gia_nt0,' +
		'tien0, tien_nt0,' +
		'cp, cp_nt, nk, nk_nt,' +
		'thue, thue_nt' 
		
	SET @str = N'INSERT INTO #Data(' + @str + ') SELECT ' + @str + ' FROM v_ct70 ' +
		' WHERE ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND nxt = 2' + 
		' AND ' + @Advance
	EXEC sp_executesql @str
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		dmkh.nh_kh1, dmkh.nh_kh2, dmkh.nh_kh3,
		dmvv.nh_vv1, dmvv.nh_vv2, dmvv.nh_vv3,
		dmvt.nh_vt1, dmvt.nh_vt2, dmvt.nh_vt3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_nx,
		ct70.ma_nt,
		ct70.ty_gia,
		ct70.sl_xuat, ct70.tien_xuat, ct70.tien_nt_x, 
		ct70.dien_giai,
		ct70.gia, ct70.gia_nt,
		ct70.gia0, ct70.gia_nt0,
		ct70.tien0, ct70.tien_nt0,
		cp, cp_nt, nk, nk_nt,
		ct70.thue, ct70.thue_nt,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		dmnx.ten_nx, dmnx.ten_nx2,
		replicate(' ', 64) as ma0,
		replicate(N' ', 128) as ten0,
		replicate(N' ', 128) as ten02
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		
		
	--select '************',* from #data
	
	--select * from #data
	IF @loai_bc = 1 --Nhóm theo khách hàng
		UPDATE #Ct70Tmp
		SET ma0 = ma_kh,
			ten0 = ten_kh,
			ten02 = ten_kh2
	ELSE
		IF @loai_bc = 2 --Nhóm theo vụ việc
			UPDATE #Ct70Tmp
			SET ma0 = ma_vv,
				ten0 = ten_vv,
				ten02 = ten_vv2
		ELSE -- 3 Nhóm theo mã nhập xuất
			UPDATE #Ct70Tmp
			SET ma0 = ma_nx,
				ten0 = ten_nx,
				ten02 = ten_nx2
	
	--Tao table detail
	SELECT 	stt_rec, ma_vt, 
			IsNull((Select ma_ct_in From dmct Where 1=0), '') as ma_ct0,
			IsNull((Select stt_ct_nkc From dmct Where 1=0), 0) as stt_ct_nkc,
			ngay_ct, so_ct, ma_kh, ten_kh, ten_kh2, ma_vv, ma_nx, ma_kho,
			sl_xuat as so_luong, gia, tien_xuat AS tien, ma_nt, ty_gia, gia_nt, tien_nt_x AS tien_nt, 
			dien_giai, ma_ct 
	Into #Ct70Tmp_Detail
	FROM #Ct70Tmp 
	
	Update #Ct70Tmp_Detail Set ma_ct0 = b.ma_ct_in, stt_ct_nkc = b.stt_ct_nkc
	From #Ct70Tmp_Detail a left join dmct b on a.ma_ct = b.ma_ct
	
	Update #Ct70Tmp_Detail Set gia = ROUND(tien / so_luong,@M_ROUND_GIA),
							   gia_nt = ROUND(tien_nt / so_luong,@M_ROUND_GIA_NT)
	Where so_luong <> 0
	--End tao table detail	
	
	SELECT 	ma0, Max(ten0) as ten0, Max(ten02) as ten02,
			Max(nh_kh1) as nh_kh1, Max(nh_kh2) as nh_kh2, Max(nh_kh3) as nh_kh3,
			Max(nh_vv1) as nh_vv1, Max(nh_vv2) as nh_vv2, Max(nh_vv3) as nh_vv3,
			Max(nh_vt1) as nh_vt1, Max(nh_vt2) as nh_vt2, Max(nh_vt3) as nh_vt3,
			'' as nh_nx1, '' as nh_nx2, '' as nh_nx3,
			SUM(sl_xuat) AS so_luong, 
			IsNull((Select gia From ct70 Where 1=0), 0) as gia,
			IsNull((Select gia_nt From ct70 Where 1=0), 0) as gia_nt,
			ISNULL((SELECT udt_ty_le from udt where 1 = 0),0) AS ty_le, 
			SUM(tien_xuat) AS tien, 
			SUM(tien_nt_x) AS tien_nt 
		Into #tInbcnxthnx
		FROM #Ct70Tmp 
		WHERE  (ma0 <> '' and @loai_bc <> 3) or ( 1=1 and @loai_bc = 3)
		GROUP BY ma0 
		ORDER BY ma0 
		
		Update #tInbcnxthnx 
		Set gia = Round(tien / so_luong, @M_ROUND_GIA), 
			gia_nt = Round(tien_nt / so_luong, @M_ROUND_GIA_NT) 
		Where so_luong <> 0
		
		Declare @ntTien udt_tien
		Set @ntTien = 0
		Select @ntTien = Sum(tien) From #tInbcnxthnx
		
		Update #tInbcnxthnx Set ty_le = Round(tien / @ntTien, 4) * 100
		Where @ntTien <> 0
	
		
	Select Sum(so_luong) as t_so_luong, (Sum(gia) * 0) as t_gia, (Sum(gia_nt) * 0) as t_gia_nt,
		   Sum(tien) as t_tien, Sum(tien_nt) as t_tien_nt
	Into #TongCong
	From #tInbcnxthnx
	
	Update #TongCong Set t_gia = ROUND(t_tien / t_so_luong, @M_ROUND_GIA), 
						 t_gia_nt = ROUND(t_tien_nt / t_so_luong, @M_ROUND_GIA_NT)
	
	--Tra ket qua					 
	Select * From #TongCong
	If @loai_bc	= 1
	Begin
		Select row_number() Over (Order By ma0) as stt,
			   ma0 as ma_kh, ten0 as ten_kh, ten02 as ten_kh2, *
		From #tInbcnxthnx
	End
	Else If @loai_bc = 2
	Begin
		Select row_number() Over (Order By ma0) as stt,
			   ma0 as ma_vv, ten0 as ten_vv, ten02 as ten_vv2, *
		From #tInbcnxthnx
	End
	Else
	Begin
		Select row_number() Over (Order By ma0) as stt,
			   ma0 as ma_nx, ten0 as ten_nx, ten02 as ten_nx2, *
		From #tInbcnxthnx
	End
	
	Select * From #Ct70Tmp_Detail
	Order by ngay_ct, stt_ct_nkc, so_ct
	
	
END
	

