IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INSD13' AND type = 'P')
 DROP PROCEDURE [INSD13]

GO

CREATE PROCEDURE [dbo].[INSD13]
(
	@MaKho udt_para_ma_dm,
	@MaVt udt_para_ma_dm,
	@Nam udt_nam
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
IF(@Nam<>0)
BEGIN

	if(@MaKho='')
		SET	@MaKho ='%'
	if(@MaVt='')
		SET	@MaVt ='%'

	SELECT ma_vt, tk_vt, ten_vt, dvt
	INTO #DmvtTmp
	FROM dmvt
	WHERE ma_vt like @MaVt

	Delete cdvt13 where ma_kho like @MaKho and ma_vt like @MaVt

	----- Tinh_Ton_Dau   -------------
	SELECT a.ma_vt, a.ma_kho,
			SUM(Ton00) AS ton_dau, SUM(Du00) AS du_dau, SUM(Du_Nt00) AS du_dau_nt,
			ISNULL((select udt_so_luong from udt where 1 = 0),0) as ton_tk,
			ISNULL((select udt_tien from udt where 1 = 0),0) as du_tk, 
			ISNULL((select udt_tien_nt from udt where 1 = 0),0) as du_tk_nt,
			ISNULL((select udt_so_luong from udt where 1 = 0),0) as ton_cuoi,
			ISNULL((select udt_tien from udt where 1 = 0),0) as du_cuoi, 
			ISNULL((select udt_tien_nt from udt where 1 = 0),0) as du_cuoi_nt
	INTO #TonDau
	FROM cdvt a join #DmvtTmp b on a.ma_vt = b.ma_vt
	WHERE a.Nam = @Nam and  a.ma_vt like @MaVt and  a.ma_kho like @MaKho
	GROUP BY  a.ma_vt, a.ma_kho

	--------- Tinh_Phat_Sinh -----------

	--- 1 . Lá»c chá»©ng tá»« vĂ o Table #TmpCt70
	DECLARE @Ngayct1 as varchar(50)
	DECLARE @Ngayct13 as varchar(50)
	SET @Ngayct1 = dbo.GetBOP(@Nam, 1)
	SET @Ngayct13= dbo.GetEOP(@Nam, 12)
	
	SELECT  stt_rec, ma_vt, ma_vv, ma_kh, nxt, ma_nt, ma_kho, Ma_khoN, ct_dc,
			pn_gia_tb, px_gia_dd, gia AS gia,
			sl_nhap, sl_xuat, tien_nhap, tien_xuat, tien_nt_n, tien_nt_x
	INTO #TmpCt70
	FROM v_ct70
	WHERE ma_vt like @MaVt and  ma_kho like @MaKho
	and (ngay_ct between @Ngayct1 and @Ngayct13)

	SELECT 	ma_vt, ma_kho,
			SUM(sl_nhap) - SUM(sl_xuat) AS ton_tk ,
			SUM(tien_nhap) - SUM(tien_xuat) AS du_tk,
			SUM(tien_nt_n) - SUM(tien_nt_x) AS du_tk_nt
	INTO #PS
	FROM #TmpCt70
	GROUP BY ma_vt,ma_kho

	--------- Tinh_ton_cuoi -----------
	Insert Into #TonDau Select ma_vt, ma_kho, 0, 0, 0, ton_tk, du_tk, du_tk_nt, 0, 0, 0
	From #PS

	Select ma_kho, ma_vt,
			Sum(ton_dau) as ton_dau, Sum(du_dau) as du_dau, Sum(du_dau_nt) as du_dau_nt,
			Sum(ton_tk) as ton_tk, Sum(du_tk) as du_tk, Sum(du_tk_nt) as du_tk_nt,
			Sum(ton_cuoi) as ton_cuoi, Sum(du_cuoi) as du_cuoi, Sum(du_cuoi_nt) as du_cuoi_nt
	Into #TonCuoi
	From #TonDau
	Group by ma_kho, ma_vt

	Update #TonCuoi Set ton_cuoi = ton_dau + ton_tk,
						du_cuoi = du_dau + du_tk,
						du_cuoi_nt = du_dau_nt + du_tk_nt

	-- Update vao cdvt13
	Update cdvt13 Set ton13 = #TonCuoi.ton_cuoi,
						du13 = #TonCuoi.du_cuoi,
						du_nt13 = #TonCuoi.du_cuoi_nt
	From #TonCuoi
	Where cdvt13.ma_kho = #TonCuoi.ma_kho and cdvt13.ma_vt = #TonCuoi.ma_vt

	Insert Into cdvt13(ma_kho, ma_vt, ton13, du13, du_nt13)
	Select ma_kho, ma_vt, ton_cuoi, du_cuoi, du_cuoi_nt From #TonCuoi
	Where ma_kho + ma_vt not in (Select ma_kho + ma_vt From cdvt13)
	
	--cdvtvv13
	Delete cdvtvv13 where ma_kho like @MaKho and ma_vt like @MaVt

	----- Tinh_Ton_Dau   -------------
	SELECT a.ma_vt, a.ma_kho,a.ma_vv,
			SUM(Ton00) AS ton_dau, SUM(Du00) AS du_dau, SUM(Du_Nt00) AS du_dau_nt,
			ISNULL((select udt_so_luong from udt where 1 = 0),0) as ton_tk,
			ISNULL((select udt_tien from udt where 1 = 0),0) as du_tk, 
			ISNULL((select udt_tien_nt from udt where 1 = 0),0) as du_tk_nt,
			ISNULL((select udt_so_luong from udt where 1 = 0),0) as ton_cuoi,
			ISNULL((select udt_tien from udt where 1 = 0),0) as du_cuoi, 
			ISNULL((select udt_tien_nt from udt where 1 = 0),0) as du_cuoi_nt
	INTO #TonDauVV
	FROM cdvtvv a join #DmvtTmp b on a.ma_vt = b.ma_vt
	WHERE a.Nam = @Nam and  a.ma_vt like @MaVt and  a.ma_kho like @MaKho
	GROUP BY  a.ma_vt, a.ma_kho,a.ma_vv

	--------- Tinh_Phat_Sinh -----------

	SELECT 	ma_vt, ma_kho,ma_vv,
			SUM(sl_nhap) - SUM(sl_xuat) AS ton_tk ,
			SUM(tien_nhap) - SUM(tien_xuat) AS du_tk,
			SUM(tien_nt_n) - SUM(tien_nt_x) AS du_tk_nt
	INTO #PSVV
	FROM #TmpCt70
	GROUP BY ma_vt,ma_kho,ma_vv

	--------- Tinh_ton_cuoi -----------
	Insert Into #TonDauVV Select ma_vt, ma_kho,ma_vv, 0, 0, 0, ton_tk, du_tk, du_tk_nt, 0, 0, 0
	From #PSVV
	
	UPDATE a SET ma_vv = ''
		FROM #TonDauVV a
		WHERE EXISTS(SELECT * FROM dmkho b WHERE b.ton_kho_vv = 0 AND a.ma_kho = b.ma_kho)
	
	Select ma_kho, ma_vt,ma_vv,
			Sum(ton_dau) as ton_dau, Sum(du_dau) as du_dau, Sum(du_dau_nt) as du_dau_nt,
			Sum(ton_tk) as ton_tk, Sum(du_tk) as du_tk, Sum(du_tk_nt) as du_tk_nt,
			Sum(ton_cuoi) as ton_cuoi, Sum(du_cuoi) as du_cuoi, Sum(du_cuoi_nt) as du_cuoi_nt
	Into #TonCuoiVV
	From #TonDauVV
	Group by ma_kho, ma_vt,ma_vv

	Update #TonCuoiVV Set ton_cuoi = ton_dau + ton_tk,
						du_cuoi = du_dau + du_tk,
						du_cuoi_nt = du_dau_nt + du_tk_nt

	-- Update vao cdvtvv13
	Update cdvtvv13 Set ton13 = #TonCuoiVV.ton_cuoi,
						du13 = #TonCuoiVV.du_cuoi,
						du_nt13 = #TonCuoiVV.du_cuoi_nt
	From #TonCuoiVV
	Where cdvtvv13.ma_kho = #TonCuoiVV.ma_kho and cdvtvv13.ma_vt = #TonCuoiVV.ma_vt
		and cdvtvv13.ma_vv = #TonCuoiVV.ma_vv

	Insert Into cdvtvv13(ma_kho, ma_vt, ma_vv, ton13, du13, du_nt13)
	Select ma_kho, ma_vt, ma_vv, ton_cuoi, du_cuoi, du_cuoi_nt From #TonCuoiVV a
	Where not EXISTS(Select ma_kho + ma_vt + ma_vv From cdvtvv13 b WHERE a.ma_kho = b.ma_kho AND a.ma_vt = b.ma_vt AND a.ma_vv = b.ma_vv)
END

--Exec INSD13 '','',2013

