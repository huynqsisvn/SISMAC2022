IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Ingia_tb' AND type = 'P')
 DROP PROCEDURE [Ingia_tb]

GO
CREATE PROCEDURE [dbo].[Ingia_tb] 
	@Period1 int,
	@Year1 int,
	@Period2 int,
	@Year2 int,
	@Ma_kho udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@Tk_vt udt_para_ma_dm,
	@Tk_cl_vt_loc udt_para_ma_dm,
	@Nh_vt1 udt_para_ma_dm,
	@Nh_vt2 udt_para_ma_dm,
	@Nh_vt3 udt_para_ma_dm,
	@Nh_sc Int,
	@Dk_cl int,
	@Tinh_giatb int,
	@Advance VARCHAR(255) = '',
	@OutMa_vts VARCHAR(MAX) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
SET NOCOUNT OFF

	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
	SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year2, @Period2)
	SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct2)
	SET @Ngay_ct2 =DATEADD(DAY, -1, @Ngay_ct2)
	
	--lay danh sach vat tu tham gia tinh gia
	SELECT ma_vt
	INTO #DmvtTmp
	FROM dmvt
	WHERE vt_ton_kho=1 AND gia_ton = 1 AND ma_vt LIKE @Ma_vt
		AND tk_vt LIKE @Tk_vt 
		AND nh_vt1 LIKE @Nh_vt1 AND nh_vt2 LIKE @Nh_vt2 AND nh_vt3 LIKE @Nh_vt3
	--select * from #DmvtTmp
	
	--xoa cac vat tu loai tru
	IF @OutMa_vts NOT LIKE ''
	BEGIN
		EXEC('DELETE #DmvtTmp WHERE ' + @OutMa_vts)
	END
	
	--xoa cac vat tu khong thoa dieu kien
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'DELETE #DmvtTmp WHERE NOT(' + @Advance + ')'
	IF @Advance != '' AND @Advance != '1=1'
		EXEC (@Cmd)

	--danh sach chung tu can post lai	
	SELECT IDENTITY(INT,1,1) AS id, stt_rec, ma_ct
		INTO #POSTLIST
	FROM ct70
	WHERE 1 = 0
	
	--dach sach cac vat tu thieu tk de tao phieu xuat chenh lech
	SELECT ngay_ct, so_ct, ma_kho, ma_vt, ma_vv, (select ten_vt from dmvt where 1 = 0) as ten_vt, tk_vt, ma_nx, tien_nt_x, tien_xuat
		INTO #PXHERRORLIST
	FROM ct70 
	WHERE 1 = 0
	
	--danh sach phieu xuat chenh lech
	SELECT ngay_ct, so_ct, ma_kho, ma_vt, ma_vv, (select ten_vt from dmvt where 1 = 0) as ten_vt, tk_vt, ma_nx, tien_nt_x, tien_xuat
		INTO #PXHLIST
	FROM ct70 
	WHERE 1 = 0


	DECLARE @Count INT, @No INT,@UpdateCT INT, @Success INT

	--Xóa cac pxh lien quan trong ky tinh
	SELECT stt_rec into #tbcl 
	FROM CT70 WITH(INDEX(IX_CT70_ngay_ct)) 
	WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH' AND ma_kho LIKE @Ma_kho 
			AND ma_kho in (Select ma_kho From dmkho Where ma_dvcs like @Ma_dvcs)
			AND exists (SELECT 1 FROM #DmvtTmp WHERE #DmvtTmp.ma_vt = CT70.ma_vt)

	IF @Nh_sc = 0
		DELETE CT00 WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH' AND exists(select 1 from #tbcl WHERE #tbcl.stt_rec = CT00.stt_rec) 
	ELSE
		DELETE CT00 WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH' --exists(select 1 from #tbcl WHERE #tbcl.stt_rec = CT00.stt_rec) 
--	DELETE CT00 WHERE exists(select 1 from #tbcl WHERE #tbcl.stt_rec = CT00.stt_rec) 
	DELETE CT70 WHERE exists(select 1 from #tbcl WHERE #tbcl.stt_rec = CT70.stt_rec) 


	DECLARE @Gia_Vt VARCHAR(10)
	SELECT @Gia_vt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_Gia_Vt'
	SET @Gia_vt = ISNULL(@Gia_vt, '1')
	
	--tinh so lan can chay de dung
	IF @Gia_vt = 2
	BEGIN
		CREATE TABLE #MaxCal (CalCount TINYINT)
		INSERT INTO #MaxCal EXEC GetMaxTransfers @Ngay_ct1, @Ngay_ct2, @Ma_vt, 1

		--SELECT CalCount FROM #MaxCal

		SELECT @Count = CalCount FROM #MaxCal
		SELECT @Count = ISNULL(@Count, 0) + 2
	END
	ELSE
	BEGIN
		SET @Count = 1
	END
	
	--danh sach vat tu, kho, du an phai chay hien tai
	SELECT ma_kho, ma_vt, ma_vv
		INTO #tmp2
	FROM ct70
	WHERE 1=0

	SELECT  @No = 0
	WHILE @No < @Count
	BEGIN
		--select @No as No
		--neu la lan cuoi thi cap nhat vao ct
		SELECT @UpdateCT = CASE WHEN @No = @Count - 1 THEN 1 ELSE 0 END
		--tinh va cap nhat gia vam dmgiavv
		EXEC [dbo].[Ingia_tb];2 @Period1, @Year1, @Period2, @Year2, @Ma_Kho, @Ma_dvcs, @Ma_vt,@Ma_vv, @Tinh_giatb, @Gia_vt, @Advance, @UpdateCT
		
		SET @No = @No + 1
	END
	
	--xu ly chenh lech
	IF @Dk_cl != 0
		EXEC [dbo].[Ingia_tb];5 @Period1, @Year1, @Ngay_ct1, @Ngay_ct2, @Ma_Kho, @Ma_dvcs, @Ma_vt,@Ma_vv, @Nh_sc, @Dk_cl, @Tinh_giatb, @Tk_cl_vt_loc, @Advance

	SELECT *
	FROM #PXHERRORLIST

	SELECT *
	FROM #PXHLIST

	SELECT *
	FROM #POSTLIST

END








GO





CREATE PROCEDURE [dbo].[Ingia_tb];2 
@Period1 int,
@Year1 int,
@Period2 int,
@Year2 int,
@Ma_kho udt_para_ma_dm,
@Ma_dvcs udt_para_ma_dm,
@Ma_vt udt_para_ma_dm,
@Ma_vv udt_para_ma_dm,
@Tinh_giatb int,
@Gia_Vt VARCHAR(10),
@Advance VARCHAR(MAX) = '',
@UpdateCT INT = 1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	SET NOCOUNT OFF
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	--lay so du va cac ps nhap trong ky
	SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00
	INTO #TmpSdckvt
	FROM cdvtvv
	WHERE 1=0

	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Year1, @Period1)
	SET @Ngay_ct2 = dbo.GetStartDateOfPeriod(@Year2, @Period2) --CAST((LTRIM(STR(@Year2)) +'/' + LTRIM(STR(@Period2)) + '/' +'01') AS udt_ngay_ct)
	SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct2)
	SET @Ngay_ct2 =DATEADD(DAY, -1, @Ngay_ct2)

	--lay cac phat sinh nhap trong ky
	INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)			
		SELECT ma_kho, ma_vt, ISNULL(ma_vv,''), sl_nhap, tien_nhap, tien_nt_n
		FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND nxt = 1 and pn_gia_tb = 0
							
	DECLARE @Condition NVARCHAR(MAX)
	SET @Condition = N'EXISTS (SELECT 1 FROM #DmvtTmp b WHERE a.ma_vt = b.ma_vt)'
	IF @Ma_dvcs != ''
		SET @Condition =@Condition  +  N' AND EXISTS (SELECT 1 FROM dmkho WHERE dmkho.ma_kho = a.ma_kho AND dmkho.ma_dvcs LIKE ''' + @Ma_dvcs + ''')'
															
	--lay so du ton dau tuong ung voi cach tinh gia trung binh
	EXEC [dbo].GetSDTonKhoVV 0, @Ngay_ct1, @Condition, 'INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)';

	--lay cac phieu xuat dich danh
	INSERT INTO #TmpSdckvt(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)
	SELECT ma_kho, ma_vt, ISNULL(ma_vv,''), - sl_xuat, - tien_xuat, - tien_nt_x
	FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
	AND nxt = 2 AND px_gia_dd = 1

	DELETE FROM #TmpSdckvt 
		WHERE NOT exists (SELECT 1 FROM #DmvtTmp WHERE #DmvtTmp.ma_vt = #TmpSdckvt.ma_vt)
			OR (@Ma_kho != '' AND ma_kho NOT in (Select ma_kho From dmkho Where ma_dvcs LIKE @Ma_dvcs))


	UPDATE a SET ma_vv = CASE WHEN b.ton_kho_vv = 1 THEN a.ma_vv ELSE '' END
		FROM #TmpSdckvt a LEFT JOIN dmkho b ON a.ma_kho = b.ma_kho


	IF EXISTS(SELECT 1 FROM options WHERE name = 'M_GIA_VT' AND value = '1')
		UPDATE #TmpSdckvt SET ma_vv = '', ma_kho = ''

	--loai bo gia tri null truoc khi tinh
	UPDATE #TmpSdckvt SET ma_kho = ISNULL(ma_kho, ''), ma_vt = ISNULL(ma_vt, ''),
		ma_vv = ISNULL(ma_vv, ''),
		ton00 = ISNULL(ton00, 0),du00 = ISNULL(du00, 0),du_nt00 = ISNULL(du_nt00, 0)

	DECLARE @Ma_dvcs_luu udt_ma_dvcs
	SET @Ma_dvcs_luu = @Ma_dvcs --SUBSTRING(@Ma_dvcs, 1, LEN(@Ma_dvcs) - 1)
	IF LEN(@Ma_dvcs) > 0 AND RIGHT(@Ma_dvcs, 1) = '%'
		SET @Ma_dvcs_luu = SUBSTRING(@Ma_dvcs, 1, LEN(@Ma_dvcs) - 1)

	--bang gia chi tiet tuong ung voi vat tu, kho, du an
	select ma_kho, ma_dvcs, ma_vt,ma_vv,
			sl_nhap as ton00,
			tien0 as du00,
			tien_nt0 as du_nt00,
			gia,gia_nt
		INTO #DmGiaTmp
		FROM ct70
		WHERE 1=0

	INSERT INTO #DmGiaTmp(ma_kho, ma_dvcs, ma_vt,ma_vv,
		ton00,du00,du_nt00,gia,gia_nt)
	SELECT ma_kho, @ma_dvcs_luu, ma_vt,ma_vv,
		SUM(ton00) as ton00,
		SUM(du00) as du00,
		SUM(du_nt00) as du_nt00,
		0,
		0
	FROM #TmpSdckvt
	GROUP BY ma_kho, ma_vt, ma_vv
	ORDER BY ma_vv,ma_kho, ma_vt

	-- tinh gia
	UPDATE #DmGiaTmp SET gia = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du00/ton00, @Round_Gia) END,
		gia_nt = CASE WHEN ton00 = 0 THEN 0 ELSE ROUND(du_nt00/ton00, @Round_Gia_nt) END;

	DELETE FROM dmgiavv WHERE nam = @Year2 and ma_vt not in (SELECT ma_vt FROM dmvt);

	WITH InsItem
	AS
	(
		SELECT ma_kho, ma_dvcs, ma_vt, ma_vv
		FROM #DmGiaTmp
		EXCEPT
		SELECT ma_kho, ma_dvcs, ma_vt, ISNULL(ma_vv,'')
		FROM dmgiavv WHERE nam = @Year2
	)
	--bo sung cac danh sach vat tu, kho, du an chua co trong dmgiavv
	INSERT INTO dmgiavv(nam, ma_kho, ma_dvcs, ma_vt, ma_vv)
	SELECT @Year2, ma_kho, ma_dvcs, ma_vt, ma_vv
	FROM InsItem

	--update gia
	UPDATE dmgiavv
		SET gia01 = CASE WHEN 1 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia01 END,
		gia_nt01 = CASE WHEN 1 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt01 END,
		gia02 = CASE WHEN 2 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia02 END,
		gia_nt02 = CASE WHEN 2 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt02 END,
		gia03 = CASE WHEN 3 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia03 END,
		gia_nt03 = CASE WHEN 3 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt03 END,
		gia04 = CASE WHEN 4 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia04 END,
		gia_nt04 = CASE WHEN 4 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt04 END,
		gia05 = CASE WHEN 5 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia05 END,
		gia_nt05 = CASE WHEN 5 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt05 END,
		gia06 = CASE WHEN 6 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia06 END,
		gia_nt06 = CASE WHEN 6 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt06 END,
		gia07 = CASE WHEN 7 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia07 END,
		gia_nt07 = CASE WHEN 7 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt07 END,
		gia08 = CASE WHEN 8 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia08 END,
		gia_nt08 = CASE WHEN 8 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt08 END,
		gia09 = CASE WHEN 9 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia09 END,
		gia_nt09 = CASE WHEN 9 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt09 END,
		gia10 = CASE WHEN 10 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia10 END,
		gia_nt10 = CASE WHEN 10 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt10 END,
		gia11 = CASE WHEN 11 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia11 END,
		gia_nt11 = CASE WHEN 11 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt11 END,
		gia12 = CASE WHEN 12 BETWEEN @Period1 AND @Period2 THEN t.gia ELSE gia12 END,
		gia_nt12 = CASE WHEN 12 BETWEEN @Period1 AND @Period2 THEN t.gia_nt ELSE gia_nt12 END
	FROM dmgiavv d JOIN #DmGiaTmp t ON d.ma_kho = t.ma_kho AND d.ma_dvcs = t.ma_dvcs AND t.ma_vt = d.ma_vt AND t.ma_vv = d.ma_vv
	WHERE d.nam = @Year2

	EXEC dbo.SetNullToDefaultValue 'dmgiavv'


--cap nhat gia cho ct70 va cac phieu xuat, nhap
	EXEC [dbo].[Ingia_tb];3 @Ngay_ct1 , @Ngay_ct2, @Gia_vt, @Ma_Kho, @Ma_dvcs, @Ma_vt,@Ma_vv, @Tinh_giatb, @Advance, @UpdateCT

END








GO





CREATE PROCEDURE [dbo].[Ingia_tb];3 
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Gia_vt varchar(10),
	@Ma_kho udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@Tinh_giatb int,
	@Advance VARCHAR(255) = '',
	@UpdateCT INT = 1
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN

	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Gia_tb_nt VARCHAR(10), @Ma_nt0 char(3)
	SELECT @Gia_tb_nt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_TB_NT'
	SET @Gia_tb_nt = ISNULL(@Gia_tb_nt, '0')

	SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	SET @Ma_nt0 = ISNULL(@Ma_nt0, 'VND')

	--SET @Gia_tb_nt = '0'
	--lay danh sach cac phieu can ap gia
	SELECT CAST(ROW_NUMBER() OVER(ORDER BY ngay_ct, so_ct) AS INT) recno, 
		pn_gia_tb,
		stt_rec, stt_rec0, ma_vt, ma_kho, ma_khon, ma_nt, ma_ct, ngay_ct, so_ct, nxt, ct_dc,
		gia * 0 as gia, gia_nt * 0 as gia_nt, sl_xuat, sl_nhap, tien_nhap, tien_nt_n, tien_xuat, tien_nt_x, tk_gv, ma_nx, tk_vt,
		gc_td1, gc_td2, gc_td3, ma_bpht,
		ma_hd, ma_hdm, ma_ku,
		ma_phi, ma_px, ma_sp,
		ma_td, ma_td2, ma_td3,
		ISNULL(ma_vv,'') as ma_vv,  sl_td1, sl_td2,
		sl_td3, so_lsx--danh sach truong tu do de map voi ct00
	INTO #Ct70TmpOutputList0001
	FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
	AND ((nxt = 2 AND px_gia_dd != 1) OR (nxt = 1 AND pn_gia_tb = 1))
	AND ma_kho LIKE @Ma_kho 
	AND (@Ma_dvcs = '' OR ma_kho in (Select ma_kho From dmkho Where ma_dvcs LIKE @Ma_dvcs))
	AND ma_vt LIKE @Ma_vt
	AND ISNULL(ma_vv,'') LIKE @Ma_vv
	AND ma_ct != 'PNE' AND ma_ct != 'PNV'
	AND EXISTS (SELECT 1 FROM #DmGiaTmp WHERE ct70.ma_vt = #DmGiaTmp.ma_vt 
					AND ct70.ma_kho = CASE WHEN @Gia_vt = 2 THEN #DmGiaTmp.ma_kho ELSE ct70.ma_kho END
					AND ISNULL(ct70.ma_vv,'') = CASE WHEN @Gia_vt = 2 
					AND EXISTS (SELECT 1 FROM dmkho WHERE ton_kho_vv = 1 AND dmkho.ma_kho = #DmGiaTmp.ma_kho) 
							THEN #DmGiaTmp.ma_vv ELSE ISNULL(ct70.ma_vv,'') END)
	--ap gia
	UPDATE #Ct70TmpOutputList0001
	SET gia_nt = CASE WHEN ma_nt = @Ma_nt0 THEN d.gia
	WHEN ma_nt != @Ma_nt0 AND @Gia_tb_nt = '1' THEN d.gia_nt ELSE 0 END,
		gia = d.gia
	FROM #Ct70TmpOutputList0001 c JOIN #DmGiaTmp d
	ON c.ma_vt = d.ma_vt 
		AND c.ma_kho = CASE WHEN @Gia_vt = 2 THEN d.ma_kho ELSE c.ma_kho END
		AND c.ma_vv = CASE WHEN @Gia_Vt = 2 AND EXISTS (SELECT 1 FROM dmkho WHERE ton_kho_vv = 1 AND dmkho.ma_kho = d.ma_kho) THEN d.ma_vv ELSE c.ma_vv END
			
	-- bo sung them cac phieu nhap dieu chuyen
	INSERT INTO #Ct70TmpOutputList0001 (stt_rec, stt_rec0, ma_vt, ma_vv, ma_kho, ma_khon, ma_nt, ma_ct, ngay_ct, so_ct, nxt, ct_dc,
		gia, gia_nt, sl_xuat, sl_nhap, tien_nhap, tien_nt_n, tien_xuat, tien_nt_x)
	SELECT c.stt_rec, c.stt_rec0, c.ma_vt, ISNULL(c.ma_vv,''), c.ma_kho, c.ma_khon,
		c.ma_nt, c.ma_ct, c.ngay_ct, c.so_ct, c.nxt, c.ct_dc,
		t.gia, t.gia_nt, c.sl_xuat, c.sl_nhap, c.tien_nhap, c.tien_nt_n, c.tien_xuat, c.tien_nt_x
	FROM ct70 c WITH(INDEX(IX_CT70_stt_rec_px)) JOIN #Ct70TmpOutputList0001 t ON c.stt_rec_px = t.stt_rec AND c.stt_rec0px = t.stt_rec0
	WHERE c.ma_ct = 'PNE' OR c.ma_ct = 'PNV'

	--bang thong tin cac dong duoc cap nhat trong ct70
	--cap nhat ct70 dua ra table update		
	SELECT stt_rec, tk_gv, ma_nx, tk_vt, tien_nhap, tien_nt_n,
			tien_xuat, tien_nt_x, nxt,
			gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx
			INTO #ct70updateTmp
	FROM CT70
	WHERE 1 = 0
			
	UPDATE CT70 SET gia_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, gia = t.gia,
	tien_nt_n = ROUND(c.sl_nhap * CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, @Round_nt), tien_nhap = ROUND(c.sl_nhap * t.gia, @Round),
	tien_nt_x = ROUND(c.sl_xuat * CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE t.gia_nt END, @Round_nt), tien_xuat = ROUND(c.sl_xuat * t.gia, @Round)
	OUTPUT INSERTED.stt_rec, INSERTED.tk_gv, INSERTED.ma_nx, INSERTED.tk_vt, INSERTED.tien_nhap, INSERTED.tien_nt_n,
			INSERTED.tien_xuat, INSERTED.tien_nt_x, INSERTED.nxt,
			INSERTED.gc_td1, INSERTED.gc_td2, INSERTED.gc_td3, INSERTED.ma_bpht, INSERTED.ma_hd, INSERTED.ma_hdm, INSERTED.ma_ku, INSERTED.ma_phi, INSERTED.ma_px, INSERTED.ma_sp, INSERTED.ma_td, INSERTED.ma_td2, INSERTED.ma_td3, INSERTED.ma_vv, INSERTED.sl_td1, INSERTED.sl_td2, INSERTED.sl_td3, INSERTED.so_lsx
			INTO #ct70updateTmp
	FROM Ct70 c WITH(INDEX(IX_CT70_stt_rec)) INNER JOIN #Ct70TmpOutputList0001 t
	ON c.stt_rec = t.stt_rec AND c.stt_rec0 = t.stt_rec0
	AND c.ma_ct = t.ma_ct
	AND c.ma_vt = t.ma_vt AND c.ma_kho = t.ma_kho 
	AND ISNULL(c.ma_vv,'')= t.ma_vv
	
	--Start dvt1
	UPDATE CT70 SET gia1 = ROUND(c.gia*isnull(c.he_so1,0), @Round_Gia), gia_nt1 = ROUND(c.gia_nt*isnull(c.he_so1,0), @Round_gia_nt)
	FROM CT70 as c WITH(INDEX(IX_CT70_stt_rec)) INNER JOIN #Ct70TmpOutputList0001 t
	ON c.stt_rec = t.stt_rec AND c.stt_rec0 = t.stt_rec0
	AND c.ma_ct = t.ma_ct
	AND c.ma_vt = t.ma_vt AND c.ma_kho = t.ma_kho 
	AND ISNULL(c.ma_vv,'')= t.ma_vv
	INNER JOIN dmvt as b ON c.ma_vt = b.ma_vt
	WHERE LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt)) and c.he_so1 <> 0 and c.dvt1 is not null
	--End dvt1
	
	SELECT stt_rec, tk_gv, ma_nx, tk_vt, tien_nhap, tien_nt_n,
			tien_xuat, tien_nt_x, nxt,
			gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx
		INTO #ct70update
		FROM CT70
		WHERE stt_rec IN (SELECT stt_rec FROM #ct70updateTmp)

	IF @Tinh_giatb != 0
	BEGIN
		SELECT stt_rec,tk_gv,ma_nx,tk_vt,SUM(tien_nhap) as tien_nhap, SUM(tien_nt_n) as tien_nt_n,
			SUM(tien_xuat) as tien_xuat, SUM(tien_nt_x) as tien_nt_x,MAX(nxt) as nxt,
			gc_td1,gc_td2,gc_td3,ma_bpht,ma_hd,ma_hdm,ma_ku,ma_phi,ma_px,ma_sp,ma_td,ma_td2,ma_td3,ma_vv,sl_td1,sl_td2,sl_td3,so_lsx
		INTO #Ct70gv
		FROM #ct70update
		GROUP BY stt_rec,tk_gv,ma_nx,tk_vt,gc_td1,gc_td2,gc_td3,ma_bpht,ma_hd,ma_hdm,ma_ku,ma_phi,ma_px,ma_sp,ma_td,ma_td2,ma_td3,ma_vv,sl_td1,sl_td2,sl_td3,so_lsx
		
		UPDATE CT00
		SET ps_no = CASE WHEN ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct NOT IN ('PND','PNF')) OR
								(c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct IN ('PND','PNF'))
						THEN (CASE WHEN t.nxt = 2 THEN t.tien_xuat ELSE tien_nhap END)
					ELSE ps_no END,
			ps_co = CASE WHEN (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct NOT IN ('PND','PNF')) OR
								((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct IN ('PND','PNF'))
						THEN (CASE WHEN t.nxt = 2 THEN t.tien_xuat ELSE tien_nhap END) 
					ELSE ps_co END,
			ps_no_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE (CASE WHEN ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct NOT IN ('PND','PNF')) OR
																			(c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct IN ('PND','PNF'))
																	THEN (CASE WHEN t.nxt = 2 THEN t.tien_nt_x ELSE tien_nt_n END)
																ELSE ps_no_nt END) END,
			ps_co_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE (CASE WHEN (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct NOT IN ('PND','PNF')) OR
																		((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct IN ('PND','PNF'))
																	THEN (CASE WHEN t.nxt = 2 THEN t.tien_nt_x ELSE tien_nt_n END)
																ELSE ps_co_nt END) END
		FROM CT00 c WITH(INDEX(IX_CT00_stt_rec)) INNER JOIN #Ct70gv t
		ON c.stt_rec = t.stt_rec
		WHERE ISNULL(c.gc_td1,'') LIKE ISNULL(t.gc_td1,'')
			AND ISNULL(c.gc_td2,'') LIKE ISNULL(t.gc_td2,'')
			AND ISNULL(c.gc_td3,'') LIKE ISNULL(t.gc_td3,'')
			AND ISNULL(c.ma_bpht,'') LIKE ISNULL(t.ma_bpht,'')
			AND ISNULL(c.ma_hd,'') LIKE ISNULL(t.ma_hd,'')
			AND ISNULL(c.ma_hdm,'') LIKE ISNULL(t.ma_hdm,'')
			AND ISNULL(c.ma_ku,'') LIKE ISNULL(t.ma_ku,'')
			AND ISNULL(c.ma_phi,'') LIKE ISNULL(t.ma_phi,'')
			AND ISNULL(c.ma_px,'') LIKE ISNULL(t.ma_px,'')
			AND ISNULL(c.ma_sp,'') LIKE ISNULL(t.ma_sp,'')
			AND ISNULL(c.ma_td,'') LIKE ISNULL(t.ma_td,'')
			AND ISNULL(c.ma_td2,'') LIKE ISNULL(t.ma_td2,'')
			AND ISNULL(c.ma_td3,'') LIKE ISNULL(t.ma_td3,'')
			AND ISNULL(c.ma_vv,'') LIKE ISNULL(t.ma_vv,'')
			AND ISNULL(c.sl_td1,0)= ISNULL(t.sl_td1,0)
			AND ISNULL(c.sl_td2,0)= ISNULL(t.sl_td2,0)
			AND ISNULL(c.sl_td3,0)= ISNULL(t.sl_td3,0)
			AND ISNULL(c.so_lsx,'') LIKE ISNULL(t.so_lsx,'')
			AND (nh_dk LIKE 'A%' OR nh_dk LIKE 'K%' OR nh_dk LIKE 'G%')
			AND (((((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt ) OR (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx))) AND c.ma_ct NOT IN ('PND','PNF')) OR 
				(((c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx)) OR ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt)) AND c.ma_ct IN ('PND','PNF')) )
	END

	DELETE #Ct70TmpOutputList0001 WHERE ma_ct = 'PNE' OR ma_ct = 'PNV'
	--dua vao danh sach post
	INSERT INTO #POSTLIST(stt_rec, ma_ct)
		SELECT stt_rec, MAX(Ma_ct)
		FROM #Ct70TmpOutputList0001
		WHERE ma_ct NOT LIKE 'PXG' AND
			NOT EXISTS (SELECT 1 FROM #POSTLIST WHERE #POSTLIST.stt_rec=#Ct70TmpOutputList0001.stt_rec)
		GROUP BY stt_rec	

	--cap nhat cho hda
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'HDA')
	BEGIN
		UPDATE CT81 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
		tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round) ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
		gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT81 c WITH(INDEX(IX_CT81_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH81 p WITH(INDEX(IX_PH81_stt_rec)) ON c.stt_rec = p.stt_rec
		WHERE t.ma_ct LIKE 'HDA';
		
		--Start Dvt1
		UPDATE CT81 SET gia = ROUND(t.Gia*isnull(c.he_so1,0),@Round_Gia), 
		gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0),@Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0),@Round_Gia_nt) END,
		tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0),@Round_Gia), @Round) ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0),@Round_Gia_nt), @Round_nt) END,
		tien = ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0),@Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT81 c WITH(INDEX(IX_CT81_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH81 p WITH(INDEX(IX_PH81_stt_rec)) ON c.stt_rec = p.stt_rec
				JOIN dmvt as b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'HDA' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));
		--End Dvt1
		
		
		WITH Tmp81
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct81
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct81.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph81 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph81 p WITH(INDEX(IX_PH81_stt_rec)) INNER JOIN Tmp81 t ON p.stt_rec = t.stt_rec

	END
	
	--cap nhat cho hdx
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'HDX')
	BEGIN
		UPDATE CT82 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round) ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT82 c WITH(INDEX(IX_CT82_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH82 p WITH(INDEX(IX_PH82_stt_rec)) ON c.stt_rec = p.stt_rec
		WHERE t.ma_ct LIKE 'HDX';
		
		--Start Dvt1
		UPDATE CT82 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), 
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round) ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT82 c WITH(INDEX(IX_CT82_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH82 p WITH(INDEX(IX_PH82_stt_rec)) ON c.stt_rec = p.stt_rec
				JOIN dmvt as b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'HDX' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));
		--End Dvt1
		
		WITH Tmp82
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct82
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct82.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph82 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph82 p WITH(INDEX(IX_PH82_stt_rec)) INNER JOIN Tmp82 t ON p.stt_rec = t.stt_rec

	END
	
	--cap nhat cho pxd
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXD')
	BEGIN
		UPDATE CT84 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT84 c WITH(INDEX(IX_CT84_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH84 p WITH(INDEX(IX_PH84_stt_rec)) ON c.stt_rec = p.stt_rec 
		WHERE t.ma_ct LIKE 'PXD';
		
		--Start Dvt1
		UPDATE CT84 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), 
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)  ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(c.so_luong * ROUND(t.gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT84 c WITH(INDEX(IX_CT84_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH84 p WITH(INDEX(IX_PH84_stt_rec)) ON c.stt_rec = p.stt_rec 
				JOIN DMVT b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'PXD' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));
		--End Dvt1
		
		WITH Tmp84
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct84
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct84.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph84 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph84 p WITH(INDEX(IX_PH84_stt_rec)) INNER JOIN Tmp84 t ON p.stt_rec = t.stt_rec
			
	END
	
	--cap nhat cho pnd
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PND')
	BEGIN
		UPDATE CT74 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT74 c WITH(INDEX(IX_CT74_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH74 p WITH(INDEX(IX_PH74_stt_rec)) ON c.stt_rec = p.stt_rec 
		WHERE t.ma_ct LIKE 'PND';

		--Start Dvt1
		UPDATE CT74 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), 
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)  ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT74 c WITH(INDEX(IX_CT74_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH74 p WITH(INDEX(IX_PH74_stt_rec)) ON c.stt_rec = p.stt_rec 
				JOIN DMVT b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'PND' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));
		--End Dvt1
		
		WITH Tmp74
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct74
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct74.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph74 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph74 p WITH(INDEX(IX_PH74_stt_rec)) INNER JOIN Tmp74 t ON p.stt_rec = t.stt_rec		
	END
	
	--cap nhat cho pxe
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXE')
	BEGIN
		UPDATE CT85 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT85 c WITH(INDEX(IX_CT85_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH85 p WITH(INDEX(IX_PH85_stt_rec)) ON c.stt_rec = p.stt_rec  
		WHERE t.ma_ct LIKE 'PXE';

		--Start Dvt1
		UPDATE CT85 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), 
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)  ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT85 c WITH(INDEX(IX_CT85_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH85 p WITH(INDEX(IX_PH85_stt_rec)) ON c.stt_rec = p.stt_rec  
				JOIN dmvt as b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'PXE' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));	
		--End Dvt1
		
		WITH Tmp85
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct85
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct85.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph85 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph85 p WITH(INDEX(IX_PH85_stt_rec)) INNER JOIN Tmp85 t ON p.stt_rec = t.stt_rec
	END
	
	--cap nhat cho pxv
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PXV')
	BEGIN
		UPDATE CT95 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT95 c WITH(INDEX(IX_CT95_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH95 p WITH(INDEX(IX_PH95_stt_rec)) ON c.stt_rec = p.stt_rec  
		WHERE t.ma_ct LIKE 'PXV';

		--Start Dvt1
		UPDATE CT95 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia),
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)  ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(c.so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT95 c WITH(INDEX(IX_CT95_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH95 p WITH(INDEX(IX_PH95_stt_rec)) ON c.stt_rec = p.stt_rec 
				JOIN dmvt as b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'PXV' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));	
		
		--End Dvt1
		
		WITH Tmp95
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct95
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct95.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph95 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph95 p WITH(INDEX(IX_PH95_stt_rec)) INNER JOIN Tmp95 t ON p.stt_rec = t.stt_rec
			
	END
	
	--cap nhat cho pnf
	IF EXISTS( SELECT 1 FROM #Ct70TmpOutputList0001 WHERE ma_ct LIKE 'PNF')
	BEGIN
		UPDATE CT76 SET gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN t.Gia ELSE t.Gia_nt END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * t.Gia, @Round)  ELSE ROUND(so_luong * t.Gia_nt, @Round_nt) END,
			gia = t.Gia, tien = ROUND(so_luong * t.Gia, @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT76 c WITH(INDEX(IX_CT76_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH76 p WITH(INDEX(IX_PH76_stt_rec)) ON p.pn_gia_tb = 1 AND c.stt_rec = p.stt_rec
		WHERE t.ma_ct LIKE 'PNF';
		
		--Start Dvt1
		UPDATE CT76 SET gia = ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), 
			gia_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia) ELSE ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt) END,
			tien_nt = CASE WHEN p.ma_nt = @Ma_nt0 THEN ROUND(so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)  ELSE ROUND(c.so_luong * ROUND(t.Gia_nt*isnull(c.he_so1,0), @Round_Gia_nt), @Round_nt) END,
			tien = ROUND(so_luong * ROUND(t.Gia*isnull(c.he_so1,0), @Round_Gia), @Round)
		FROM #Ct70TmpOutputList0001 t JOIN CT76 c WITH(INDEX(IX_CT76_stt_rec)) ON t.stt_rec = c.stt_rec AND t.stt_rec0 = c.stt_rec0
				JOIN PH76 p WITH(INDEX(IX_PH76_stt_rec)) ON p.pn_gia_tb = 1 AND c.stt_rec = p.stt_rec
				JOIN dmvt as b ON c.ma_vt = b.ma_vt
		WHERE t.ma_ct LIKE 'PNF' AND LTRIM(RTRIM(c.dvt1)) <> LTRIM(RTRIM(b.dvt));	
		--End Dvt1
		
		WITH Tmp76
		AS
		(
			SELECT stt_rec, SUM(tien_nt) tien_nt, SUM(tien) tien
			FROM ct76
			WHERE EXISTS (SELECT 1 FROM  #POSTLIST WHERE #POSTLIST.stt_rec = ct76.stt_rec)
			GROUP BY stt_rec
		)
		UPDATE ph76 SET t_tien_nt = t.tien_nt, t_tien = t.tien
		FROM ph76 p WITH(INDEX(IX_PH76_stt_rec)) INNER JOIN Tmp76 t ON p.stt_rec = t.stt_rec
	END
END








GO





CREATE PROCEDURE [dbo].[Ingia_tb];4 
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@Advance VARCHAR(MAX) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN

	--store khong dung do chuyen doan goi post ve C#
	SELECT stt_rec, ma_ct
	INTO #Ct70
	FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND ((nxt = 2 AND px_gia_dd != 1) OR (nxt = 1 AND pn_gia_tb = 1))
		AND ma_kho LIKE @Ma_kho AND ma_vt LIKE @Ma_vt AND ma_vv LIKE @Ma_vv
		AND ma_ct != 'PNE' AND ma_ct != 'PNV'

	SELECT DISTINCT IDENTITY(INT,1,1) AS recno , stt_rec, ma_ct
		INTO #Ct70TmpOutputList0002
	FROM #Ct70

	DECLARE @Stt_rec udt_stt_rec, @Stt_rec0 udt_stt_rec0, @Ma_ct udt_ma_ct

	DECLARE @RecNo INT, @Count INT
	SELECT @Count = MAX(recno) FROM #Ct70TmpOutputList0002
	SET @Count = ISNULL(@Count, 0)
	SET @RecNo = 0
	UPDATE #Ct70TmpOutputList0002 SET @RecNo = recno = @RecNo + 1

	PRINT 'Ap gia'
	SET @RecNo = 1

	WHILE @RecNo <= @Count
	BEGIN
		SELECT @Stt_rec = stt_rec, @Ma_ct = ma_ct
		FROM #Ct70TmpOutputList0002
		WHERE recno = @RecNo

		SET @RecNo = @RecNo + 1

		IF NOT EXISTS (SELECT 1 FROM #POSTLIST WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec)
		BEGIN
			INSERT INTO #POSTLIST(stt_rec, ma_ct)
			VALUES(@Stt_rec,@Ma_ct)
		END
	END
END








GO





CREATE PROCEDURE [dbo].[Ingia_tb];5 
	@Period1 int,
	@Year1 int,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@Nh_sc int,
	@Dk_cl int,
	@Tinh_giatb INT,
	@Tk_cl_vt_loc udt_para_ma_dm,
	@Advance VARCHAR(MAX) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN

	DECLARE @Ws_id VARCHAR(10)
	SELECT @Ws_id = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_WS_ID'
	SET @Ws_id = ISNULL(@Ws_id, 'A')

	DECLARE @Gia_Vt VARCHAR(10)
	SELECT @Gia_vt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_Gia_Vt'
	SET @Gia_vt = ISNULL(@Gia_vt, '1')

	DECLARE @Gia_tb_nt VARCHAR(10)
	SELECT @Gia_tb_nt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_GIA_TB_NT'
	SET @Gia_tb_nt = ISNULL(@Gia_tb_nt, '0')

	DECLARE @Ap_px_ct VARCHAR(10)
	SELECT @Ap_px_ct = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_AP_PX_CT'
	SET @Ap_px_ct = ISNULL(@Ap_px_ct, '');

	DECLARE @Ap_px VARCHAR(10)
	SELECT @Ap_px = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_AP_PX'
	SET @Ap_px = ISNULL(@Ap_px, '1');

	DECLARE @Ma_nt0 udt_ma_nt
	SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	SET @Ma_nt0 = ISNULL(@Ma_nt0, 'VND')
	
	--lay chi tiet gia cua vat tu, kho, du an
	SELECT ma_kho, ma_vt, ma_vv,
			CASE WHEN @Period1 = 1 THEN gia01
				WHEN @Period1 = 2 THEN gia02
				WHEN @Period1 = 3 THEN gia03
				WHEN @Period1 = 4 THEN gia04
				WHEN @Period1 = 5 THEN gia05
				WHEN @Period1 = 6 THEN gia06
				WHEN @Period1 = 7 THEN gia07
				WHEN @Period1 = 8 THEN gia08
				WHEN @Period1 = 9 THEN gia09
				WHEN @Period1 = 10 THEN gia10
				WHEN @Period1 = 11 THEN gia11
				WHEN @Period1 = 12 THEN gia12
			ELSE 0 END AS gia,
			CASE WHEN @Period1 = 1 THEN gia_nt01
				WHEN @Period1 = 2 THEN gia_nt02
				WHEN @Period1 = 3 THEN gia_nt03
				WHEN @Period1 = 4 THEN gia_nt04
				WHEN @Period1 = 5 THEN gia_nt05
				WHEN @Period1 = 6 THEN gia_nt06
				WHEN @Period1 = 7 THEN gia_nt07
				WHEN @Period1 = 8 THEN gia_nt08
				WHEN @Period1 = 9 THEN gia_nt09
				WHEN @Period1 = 10 THEN gia_nt10
				WHEN @Period1 = 11 THEN gia_nt11
				WHEN @Period1 = 12 THEN gia_nt12
			ELSE 0 END AS gia_nt
		INTO #DmGiaCL
		FROM dmgiavv
		WHERE nam = @Year1
			AND ma_kho LIKE @Ma_kho 
			AND (@Ma_dvcs = '' OR @Ma_dvcs = '%' OR @Gia_vt = 1 OR ma_kho in (Select ma_kho From dmkho Where ma_dvcs LIKE @Ma_dvcs))
			AND ma_vt LIKE @Ma_vt 
			AND ma_vv LIKE @Ma_vv


	SELECT DISTINCT stt_rec, ma_ct 
		INTO #Apcl
		FROM ct70
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
			--http://forum.fast.com.vn/showthread.php?t=17880&p=192098#post192098
			--AND ma_kho LIKE @Ma_kho --and ma_kho in (Select ma_kho From dmkho Where ma_dvcs like @Ma_dvcs)
			AND 1 = CASE WHEN @Gia_vt = '2' OR @Gia_vt = '3' THEN 
					CASE WHEN ma_kho LIKE @Ma_kho THEN 1 ELSE 0 END
				ELSE 
					CASE WHEN ma_kho = '' THEN 1 ELSE 0 END
				END
			AND (@Ma_dvcs = '' OR @Ma_dvcs = '%' OR ma_kho in (Select ma_kho From dmkho Where ma_dvcs LIKE @Ma_dvcs))
			AND ma_vt LIKE @Ma_vt 
			AND ma_vv LIKE @Ma_vv
			
	UPDATE a SET is_ap_tien_cl = 0, tien_tb = 0, tien_tb_nt = 0
		FROM ct70 a JOIN #Apcl b ON a.stt_rec = b.stt_rec

			
	UPDATE a SET is_ap_tien_cl = 0
		FROM ph81 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	UPDATE a SET tien_tb = 0, tien_tb_nt = 0
		FROM ct81 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	UPDATE a SET is_ap_tien_cl = 0
		FROM ph82 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	UPDATE a SET tien_tb = 0, tien_tb_nt = 0
		FROM ct82 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	UPDATE a SET is_ap_tien_cl = 0
		FROM ph84 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	UPDATE a SET tien_tb = 0, tien_tb_nt = 0
		FROM ct84 a JOIN #Apcl b ON a.stt_rec = b.stt_rec
			
	SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, 0 * du00 as tien_cl, 0 * du_nt00 as tien_cl_nt,
		(select udt_gia from udt where 1 = 0) AS gia, (select udt_gia_nt from udt where 1 = 0) AS gia_nt,
		CAST ('' AS CHAR(11)) AS stt_rec, CAST(0 AS INT) AS recno
	INTO #TmpSdckvtcl
	FROM cdvtvv
	WHERE 1=0

	DECLARE @dkWhere nvarchar(max)
	SET @dkWhere = 'ma_vt IN (SELECT ma_vt FROM #DmvtTmp) AND ma_kho LIKE '''+@Ma_kho+''' AND ma_vv LIKE '''+@Ma_vv+''''
	EXEC [dbo].GetSDTonKhoVV 1, @Ngay_ct2, @dkWhere, 'INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)';
	UPDATE #TmpSdckvtcl
	SET ma_vv = ''
	where ma_vv IS NULL
	
	if @ma_kho != '%'
		DELETE #TmpSdckvtcl WHERE ma_kho NOT LIKE @ma_kho 

	
	if @ma_dvcs != '' AND @ma_dvcs != '%'
		DELETE #TmpSdckvtcl WHERE ma_kho NOT IN (Select ma_kho From dmkho Where ma_dvcs LIKE @Ma_dvcs)
		

	if @Ma_vv != '%'
		DELETE #TmpSdckvtcl WHERE ma_vv NOT LIKE @Ma_vv

	UPDATE a SET ma_vv = CASE WHEN ISNULL(b.ton_kho_vv, 0) = 0 THEN '' ELSE '' END
		FROM #TmpSdckvtcl a LEFT JOIN dmkho b ON a.ma_kho = b.ma_kho

	SELECT ma_kho, ma_vt, ma_vv,
			SUM(ton00) as ton00,
			SUM(du00) as du00,
			SUM(du_nt00) as du_nt00
		INTO #TmpTotal
		FROM #TmpSdckvtcl
		GROUP BY ma_kho, ma_vt, ma_vv
		
	DELETE #TmpSdckvtcl

	INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00)
		SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00
			FROM #TmpTotal

	--xoa cac ton cuoi khong con
	DELETE #TmpSdckvtcl WHERE ton00 = 0 AND du00 = 0
		AND du_nt00 = CASE WHEN @Gia_tb_nt = '0' THEN du_nt00 ELSE 0 END

	--ap gia cho ton cuoi
	UPDATE t SET gia = g.gia, gia_nt = g.gia_nt
		FROM #TmpSdckvtcl t JOIN #DmGiaCL g ON t.ma_vt = g.ma_vt

	--xu ly cho truong hop chon tao px chenh lech cho so luong = 0 va tien != 0
	DECLARE @Round INT, @Round_nt INT

	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	IF @Dk_cl = 1
	BEGIN

	DELETE #TmpSdckvtcl WHERE ton00 != 0
	UPDATE #TmpSdckvtcl SET tien_cl = du00, tien_cl_nt = du_nt00
	END
	IF @Dk_cl = 2
	BEGIN
		--Mã lỗi 160817085048: Làm giống như trường hợp @Dk_cl = 3
		SET @Dk_cl = 3
	END

	SELECT @Dk_cl AS '@Dk_cl'

	IF @Dk_cl = 3
	BEGIN
		UPDATE #TmpSdckvtcl SET tien_cl = du00 - ROUND(ton00 * gia,@Round), tien_cl_nt = du_nt00 - ROUND(ton00 * gia_nt,@Round_nt)
		
		IF @Gia_Vt = 1
		BEGIN
			--Can bang tien
			SELECT distinct IDENTITY(INT,1,1) id, ma_vt
				INTO #dsvtcl
			FROM #TmpSdckvtcl
			
			DECLARE @tien_cb_cl udt_tien, @tien_cb_cl_nt udt_tien_nt
			DECLARE @countcl int, @icl int, @ma_vtcl udt_para_ma_dm
			
			SELECT @icl = 1,
					@countcl = COUNT(1)
			FROM #dsvtcl
			WHILE @icl <= @countcl
			BEGIN
				SELECT @ma_vtcl = ma_vt
				FROM #dsvtcl
				WHERE id = @icl
				SELECT @tien_cb_cl = ISNULL(SUM(tien_cl),0), @tien_cb_cl_nt = ISNULL(SUM(tien_cl_nt),0)
				FROM #TmpSdckvtcl
				WHERE ma_vt LIKE @ma_vtcl
				

				;WITH CTE AS 
				( 
					SELECT TOP 1 * 
					FROM #TmpSdckvtcl
					WHERE ma_vt LIKE @ma_vtcl
					ORDER BY ma_kho DESC
				) 
				UPDATE CTE SET tien_cl=tien_cl+@tien_cb_cl, 
								tien_cl_nt=tien_cl_nt+@tien_cb_cl_nt
				IF EXISTS(SELECT 1 FROM #TmpSdckvtcl GROUP BY ma_vt HAVING SUM(tien_cl)!=0 OR SUM(tien_cl_nt)!=0)
				BEGIN
					;WITH CTE1 AS 
					( 
					SELECT TOP 1 * 
					FROM #TmpSdckvtcl
					WHERE ma_vt LIKE @ma_vtcl
					ORDER BY ma_kho DESC
					) 
					UPDATE CTE1 SET tien_cl=tien_cl-2*@tien_cb_cl, 
									tien_cl_nt=tien_cl_nt-2*@tien_cb_cl_nt;
									
					;WITH CTE1 AS 
					( 
					SELECT TOP 1 * 
					FROM #TmpSdckvtcl
					WHERE ma_vt LIKE @ma_vtcl
					ORDER BY ma_kho DESC
					) 
					INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, tien_cl, tien_cl_nt, gia, gia_nt,
					stt_rec, recno)
						SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, @tien_cb_cl, @tien_cb_cl_nt, gia, gia_nt,
							stt_rec, recno
						FROM CTE1
				END
				ELSE
				BEGIN
					;WITH CTE AS 
					( 
					SELECT TOP 1 * 
					FROM #TmpSdckvtcl
					WHERE ma_vt LIKE @ma_vtcl
					ORDER BY ma_kho DESC
					)
					INSERT INTO #TmpSdckvtcl(ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, tien_cl, tien_cl_nt, gia, gia_nt,
					stt_rec, recno)
						SELECT ma_kho, ma_vt, ma_vv, ton00, du00, du_nt00, -@tien_cb_cl, -@tien_cb_cl_nt, gia, gia_nt,
							stt_rec, recno
						FROM CTE
				END
				SET @icl = @icl + 1
			END
		END
	END

	--xoa cac chi tiet khong ps chenh lech
	DELETE #TmpSdckvtcl WHERE tien_cl = 0
	AND tien_cl_nt = CASE WHEN @Gia_tb_nt = '0' THEN tien_cl_nt ELSE 0 END

	--tao stt_rec
	DECLARE @Num INT, @Count INT, @s VARCHAR(50)
	SET @s = SUBSTRING(LTRIM(STR(YEAR(@Ngay_ct2))), 3, 2) + REPLICATE('0', 2 - LEN(LTRIM(STR(MONTH(@Ngay_ct2))))) + LTRIM(STR(MONTH(@Ngay_ct2)))
	SET @num = 0
	UPDATE #TmpSdckvtcl
	SET @num = recno = @num + 1,
	stt_rec = LTRIM(STR(@Num))

	UPDATE #TmpSdckvtcl
	SET stt_rec = @Ws_id + 'PXH' + @s + REPLICATE('0', 11 - 4 - LEN(@s) - LEN(RTRIM(stt_rec))) + RTRIM(stt_rec)

	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8), @User_id udt_user_id

	SET @Date = CONVERT(smalldatetime, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1

	DECLARE @Tk_vt udt_para_ma_dm,@Tk_cl_vt udt_para_ma_dm,@Dien_giai udt_ten_dien_giai
	DECLARE @ma_bpht udt_ma_bp, @ma_phi udt_ma_phi
	
	DECLARE @Stt_rec udt_stt_rec
	DECLARE @Tien_cl udt_tien, @Tien_cl_nt udt_tien_nt, @Ok INT
	DECLARE @So_ct udt_so_ct
	
	SET @So_ct = LTRIM(STR(MONTH(@Ngay_ct2)))
	SET @So_ct = REPLICATE('0', 2 - LEN(@So_ct)) + @So_ct
	SET @So_ct = REPLICATE(' ', 12 - 6) + 'PXCL' + @So_ct

	--tao px chenh lech
	SELECT @Count = MAX(recno) FROM #TmpSdckvtcl
	SET @num = 1
	declare @i INT, @result INT

	SELECT stt_rec, tk_gv, ma_nx, tk_vt, tien_nhap, tien_nt_n,
			tien_xuat, tien_nt_x, nxt,
			gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx
			INTO #ct70updateTotal
	FROM CT70
	WHERE 1 = 0

	DECLARE @Ma_dvcs_luu udt_ma_dvcs
	--SET @Ma_dvcs_luu = @Ma_dvcs --SUBSTRING(@Ma_dvcs, 1, LEN(@Ma_dvcs) - 1)
	--IF LEN(@Ma_dvcs) > 0 AND RIGHT(@Ma_dvcs, 1) = '%'
	--	SET @Ma_dvcs_luu = SUBSTRING(@Ma_dvcs, 1, LEN(@Ma_dvcs) - 1)

	WHILE @Num <= @Count
	BEGIN
		SELECT @Stt_rec = stt_rec, @Tien_cl = tien_cl, @Tien_cl_nt = tien_cl_nt,
			@Ma_kho = ma_kho, @Ma_vt = ma_vt, @Ma_vv = ma_vv
		FROM #TmpSdckvtcl
		WHERE recno = @Num
		
		SELECT @Ma_dvcs_luu = ma_dvcs FROM dmkho WHERE ma_kho = @Ma_kho
		SET @Ma_dvcs_luu = ISNULL(@Ma_dvcs_luu, '')


		--neu khong chenh lech thi xet phieu tiep theo
		IF ISNULL(@Tien_cl, 0) = 0 AND ISNULL(@Tien_cl_nt, 0) = 0
		BEGIN
			SET @Num = @Num + 1
			CONTINUE
		END

		--Cap nhat lai stt_rec de dam bao khong trung
		SELECT @i = 1, @result = 0

		WHILE @result = 0
		BEGIN
			SELECT @Stt_rec = @Ws_id + 'PXH' + @s + REPLICATE('0', 11 - 4 - LEN(@s) - LEN(RTRIM(CAST(@i as VARCHAR(50))))) + RTRIM(CAST(@i as VARCHAR(50)));
			set @i = @i + 1
			IF NOT EXISTS (SELECT 1 FROM ct70 WHERE stt_rec = @Stt_rec)
			BEGIN
				set @result = 1
			END
		END

		SET @OK = 0
		--xu ly cho truong hop chon ap chenh lech vao px dau hay cuoi
		IF @Ap_px = '2'
			EXEC [dbo].[Ingia_tb];6 @Ngay_ct1, @Ngay_ct2, @Ma_kho, @Ma_dvcs, @Ma_vt, @Ma_vv, @Stt_rec, @Tien_cl, @Tien_cl_nt,
				@Ma_nt0, @Ap_px_ct, @Ap_px, @OK OUTPUT

		SET @Num = @Num + 1
		-- neu ap chenh lech vao px dau hay cuoi thanh cong thi xu ly phieu tiep theo
		IF @OK = 1
			CONTINUE

		SELECT @Tk_vt = tk_vt,
			@Tk_cl_vt = tk_cl_vt,
			@Dien_giai = N'Chênh lệch NX: ' + RTRIM(@Ma_vt) + ' - ' + ten_vt
		FROM dmvt
		WHERE ma_vt = @Ma_vt

		IF RTRIM(@Tk_cl_vt) = ''
			SET @Tk_cl_vt = @Tk_cl_vt_loc

		SELECT @Tk_vt = CASE WHEN dbo.TRIM(ISNULL(tk_dl, '')) != '' THEN tk_dl ELSE @Tk_vt END, 
				@ma_dvcs = ma_dvcs
		FROM dmkho 
		WHERE ma_kho = @Ma_kho
			--AND ma_kho in (Select ma_kho From dmkho Where ma_dvcs = @Ma_dvcs)

	
		Select @ma_bpht = ma_bpht, @ma_phi = ma_phi 
		From dmtk
		Where tk like @Tk_cl_vt
		
		--nhung vat tu co chenh lech nhung khong khai bao tk chenh lech
		IF ISNULL(@Tk_vt, '') = '' OR ISNULL(@Tk_cl_vt, '') = ''
		BEGIN
			INSERT INTO #PXHERRORLIST
			SELECT @Ngay_ct2, @So_ct, @Ma_kho, @Ma_vt, @Ma_vv, ten_vt, @Tk_vt, @Tk_cl_vt, @Tien_cl_nt, @Tien_cl
			FROM dmvt
			WHERE ma_vt = @Ma_vt
			CONTINUE
		END


		--Post ct70
		--SELECT @Stt_rec, 'Post PXH'
		INSERT INTO ct70(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct, sl_xuat, tien_xuat, tien_nt_x,
			ma_kho, ma_vt, ma_vv, tk_vt, ma_nx, dien_giai,
			ma_nt, ty_gia, [status],
			date, time, [user_id], date0, time0, [user_id0], ma_dvcs, nxt, 
			ma_bpht, ma_phi)
		VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct, 0, @Tien_cl, @Tien_cl_nt,
			@Ma_kho, @Ma_vt,@Ma_vv, @Tk_vt, @Tk_cl_vt, @Dien_giai,
			@Ma_nt0, 0, '2',
			@Date, @Time, @User_id, @Date, @Time, @User_id, @Ma_dvcs_luu, 2,
			@ma_bpht, @ma_phi)

		INSERT INTO #PXHLIST
			SELECT a.ngay_ct, a.so_ct, a.ma_kho, a.ma_vt, a.ma_vv, b.ten_vt, a.tk_vt, a.ma_nx, a.tien_nt_x, tien_xuat
			FROM ct70 a left join dmvt b on a.ma_vt =b.ma_vt
			WHERE stt_rec LIKE @Stt_rec

		--Post ct00
		IF @tinh_giatb = 2  AND @Nh_sc = 0 --@Tinh_giatb != 0
		BEGIN
			INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
				ps_no, ps_no_nt, ps_co, ps_co_nt,
				tk, tk_du, dien_giai,dien_giai0,
				ma_nt, ty_gia, [status],
				nh_dk, nh_dkc,
				date, time, [user_id], date0, time0, [user_id0], ma_dvcs,Ma_vv, 
				ma_bpht, ma_phi)
			VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
				@Tien_cl, @Tien_cl_nt, 0, 0,
				@Tk_cl_vt, @Tk_vt, @Dien_giai,@Dien_giai,
				@Ma_nt0, 0, '2',
				'001', '001',
				@Date, @Time, @User_id, @Date, @Time, @User_id, @Ma_dvcs_luu,@Ma_vv,
				@ma_bpht, @ma_phi)

			INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
				ps_no, ps_no_nt, ps_co, ps_co_nt,
				tk, tk_du, dien_giai,dien_giai0,
				ma_nt, ty_gia, [status],
				nh_dk, nh_dkc,
				date, time, [user_id], date0, time0, [user_id0],ma_dvcs,Ma_vv, 
				ma_bpht, ma_phi)
			VALUES(@Stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
				0, 0, @Tien_cl, @Tien_cl_nt,
				@Tk_vt, @Tk_cl_vt, @Dien_giai,@Dien_giai,
				@Ma_nt0, 0, '2',
				'001', '001',
				@Date, @Time, @User_id, @Date, @Time, @User_id,@Ma_dvcs_luu,@Ma_vv,
				@ma_bpht, @ma_phi)
			END
	END
	--Post ct00
	IF @tinh_giatb = 2 AND @Nh_sc = 1
	BEGIN
		SELECT MAX(stt_rec) as stt_rec, 
					ma_dvcs, Ma_vv, ma_px, ma_bpht, ma_phi,
					ma_nx as tk, tk_vt as tk_du, 
					SUM(tien_xuat) as ps_no, SUM(tien_nt_x) as ps_no_nt  
				INTO #Ct00PostPXH
				FROM ct70
				WHERE ngay_ct = @Ngay_ct2 AND ma_ct = 'PXH'
				GROUP BY ma_dvcs, Ma_vv, ma_px, ma_bpht, ma_phi, ma_nx, tk_vt
			
			INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
						ps_no, ps_no_nt, ps_co, ps_co_nt,
						tk, tk_du, dien_giai,dien_giai0,
						ma_nt, ty_gia, [status],
						nh_dk, nh_dkc,
						date, time, [user_id], date0, time0, [user_id0], ma_dvcs, Ma_vv,
						ma_px, ma_bpht, ma_phi)
					SELECT stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
							ps_no, ps_no_nt, 0, 0,
							tk, tk_du, @Dien_giai,@Dien_giai,
							@Ma_nt0, 0, '2',
							'001', '001',
							@Date, @Time, @User_id, @Date, @Time, @User_id, ma_dvcs, Ma_vv,
						ma_px, ma_bpht, ma_phi
						FROM #Ct00PostPXH
				
			INSERT INTO ct00(stt_rec, stt_rec0, ma_gd, ma_ct, ngay_lct, ngay_ct, so_ct,
						ps_no, ps_no_nt, ps_co, ps_co_nt,
						tk, tk_du, dien_giai,dien_giai0,
						ma_nt, ty_gia, [status],
						nh_dk, nh_dkc,
						date, time, [user_id], date0, time0, [user_id0], ma_dvcs, Ma_vv,
						ma_px, ma_bpht, ma_phi)
					SELECT stt_rec, '001', '8', 'PXH', @Ngay_ct2, @Ngay_ct2, @So_ct,
							0, 0,ps_no, ps_no_nt, 
							tk_du, tk, @Dien_giai,@Dien_giai,
							@Ma_nt0, 0, '2',
							'001', '001',
							@Date, @Time, @User_id, @Date, @Time, @User_id, ma_dvcs, Ma_vv,
						ma_px, ma_bpht, ma_phi
						FROM #Ct00PostPXH
	END
	
	if(select COUNT(1) from #ct70updateTotal) >0
	BEGIN
		SELECT distinct stt_rec, tk_gv, ma_nx, tk_vt, nxt,
				gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx 
				INTO #ct70updateTotalGroup
		FROM #ct70updateTotal

		SELECT c.stt_rec,c.tk_gv,c.ma_nx,c.tk_vt,SUM(c.tien_nhap) as tien_nhap, SUM(c.tien_nt_n) as tien_nt_n,
				SUM(c.tien_xuat) as tien_xuat, SUM(c.tien_nt_x) as tien_nt_x,MAX(c.nxt) as nxt,
				c.gc_td1,c.gc_td2,c.gc_td3,c.ma_bpht,c.ma_hd,c.ma_hdm,c.ma_ku,c.ma_phi,c.ma_px,c.ma_sp,c.ma_td,c.ma_td2,c.ma_td3,c.ma_vv,c.sl_td1,c.sl_td2,c.sl_td3,c.so_lsx
				INTO #Ct70dkgv
		FROM ct70 c WITH(INDEX(IX_CT70_stt_rec)) INNER JOIN #ct70updateTotalGroup t ON c.stt_rec = t.stt_rec
			WHERE ISNULL(c.gc_td1,'') LIKE ISNULL(t.gc_td1,'')
			AND ISNULL(c.gc_td2,'') LIKE ISNULL(t.gc_td2,'')
			AND ISNULL(c.gc_td3,'') LIKE ISNULL(t.gc_td3,'')
			AND ISNULL(c.ma_bpht,'') LIKE ISNULL(t.ma_bpht,'')
			AND ISNULL(c.ma_hd,'') LIKE ISNULL(t.ma_hd,'')
			AND ISNULL(c.ma_hdm,'') LIKE ISNULL(t.ma_hdm,'')
			AND ISNULL(c.ma_ku,'') LIKE ISNULL(t.ma_ku,'')
			AND ISNULL(c.ma_phi,'') LIKE ISNULL(t.ma_phi,'')
			AND ISNULL(c.ma_px,'') LIKE ISNULL(t.ma_px,'')
			AND ISNULL(c.ma_sp,'') LIKE ISNULL(t.ma_sp,'')
			AND ISNULL(c.ma_td,'') LIKE ISNULL(t.ma_td,'')
			AND ISNULL(c.ma_td2,'') LIKE ISNULL(t.ma_td2,'')
			AND ISNULL(c.ma_td3,'') LIKE ISNULL(t.ma_td3,'')
			AND ISNULL(c.ma_vv,'') LIKE ISNULL(t.ma_vv,'')
			AND ISNULL(c.sl_td1,0)= ISNULL(t.sl_td1,0)
			AND ISNULL(c.sl_td2,0)= ISNULL(t.sl_td2,0)
			AND ISNULL(c.sl_td3,0)= ISNULL(t.sl_td3,0)
			AND ISNULL(c.so_lsx,'') LIKE ISNULL(t.so_lsx,'')
			AND ISNULL(c.tk_gv,'') LIKE ISNULL(t.tk_gv,'')
			AND ISNULL(c.ma_nx,'') LIKE ISNULL(t.ma_nx,'')
			AND ISNULL(c.tk_vt,'') LIKE ISNULL(t.tk_vt,'')
		GROUP BY c.stt_rec,c.tk_gv,c.ma_nx,c.tk_vt,c.gc_td1,c.gc_td2,c.gc_td3,c.ma_bpht,c.ma_hd,c.ma_hdm,c.ma_ku,c.ma_phi,c.ma_px,c.ma_sp,c.ma_td,c.ma_td2,c.ma_td3,c.ma_vv,c.sl_td1,c.sl_td2,c.sl_td3,c.so_lsx
		
		----Xét dích danh
		--UPDATE a
		--SET px_gia_dd = 1
		--FROM ct70 a WITH(INDEX(IX_CT70_stt_rec))
		--WHERE EXISTS (SELECT 1 FROM #Ct70dkgv WHERE #Ct70dkgv.stt_rec = a.stt_rec)
		
		--Update giá vốn
		UPDATE CT00
			SET ps_no = CASE WHEN ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct NOT IN ('PND','PNF')) OR
									(c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct IN ('PND','PNF'))
							THEN (CASE WHEN t.nxt = 2 THEN t.tien_xuat ELSE tien_nhap END)
						ELSE ps_no END,
				ps_co = CASE WHEN (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct NOT IN ('PND','PNF')) OR
									((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct IN ('PND','PNF'))
							THEN (CASE WHEN t.nxt = 2 THEN t.tien_xuat ELSE tien_nhap END) 
						ELSE ps_co END,
				ps_no_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE (CASE WHEN ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct NOT IN ('PND','PNF')) OR
																				(c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct IN ('PND','PNF'))
																		THEN (CASE WHEN t.nxt = 2 THEN t.tien_nt_x ELSE tien_nt_n END)
																	ELSE ps_no_nt END) END,
				ps_co_nt = CASE WHEN c.ma_nt = @Ma_nt0 THEN 0 ELSE (CASE WHEN (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx) AND c.ma_ct NOT IN ('PND','PNF')) OR
																			((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt AND c.ma_ct IN ('PND','PNF'))
																		THEN (CASE WHEN t.nxt = 2 THEN t.tien_nt_x ELSE tien_nt_n END)
																	ELSE ps_co_nt END) END
			FROM CT00 c WITH(INDEX(IX_CT00_stt_rec)) INNER JOIN #Ct70dkgv t
			ON c.stt_rec = t.stt_rec
			WHERE ISNULL(c.gc_td1,'') LIKE ISNULL(t.gc_td1,'')
				AND ISNULL(c.gc_td2,'') LIKE ISNULL(t.gc_td2,'')
				AND ISNULL(c.gc_td3,'') LIKE ISNULL(t.gc_td3,'')
				AND ISNULL(c.ma_bpht,'') LIKE ISNULL(t.ma_bpht,'')
				AND ISNULL(c.ma_hd,'') LIKE ISNULL(t.ma_hd,'')
				AND ISNULL(c.ma_hdm,'') LIKE ISNULL(t.ma_hdm,'')
				AND ISNULL(c.ma_ku,'') LIKE ISNULL(t.ma_ku,'')
				AND ISNULL(c.ma_phi,'') LIKE ISNULL(t.ma_phi,'')
				AND ISNULL(c.ma_px,'') LIKE ISNULL(t.ma_px,'')
				AND ISNULL(c.ma_sp,'') LIKE ISNULL(t.ma_sp,'')
				AND ISNULL(c.ma_td,'') LIKE ISNULL(t.ma_td,'')
				AND ISNULL(c.ma_td2,'') LIKE ISNULL(t.ma_td2,'')
				AND ISNULL(c.ma_td3,'') LIKE ISNULL(t.ma_td3,'')
				AND ISNULL(c.ma_vv,'') LIKE ISNULL(t.ma_vv,'')
				AND ISNULL(c.sl_td1,0)= ISNULL(t.sl_td1,0)
				AND ISNULL(c.sl_td2,0)= ISNULL(t.sl_td2,0)
				AND ISNULL(c.sl_td3,0)= ISNULL(t.sl_td3,0)
				AND ISNULL(c.so_lsx,'') LIKE ISNULL(t.so_lsx,'')
				AND (nh_dk LIKE 'A%' OR nh_dk LIKE 'K%' OR nh_dk LIKE 'G%')
				AND (((((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt ) OR (c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx))) AND c.ma_ct NOT IN ('PND','PNF')) OR 
					(((c.tk LIKE t.tk_vt AND (c.tk_du LIKE t.tk_gv OR c.tk_du LIKE t.ma_nx)) OR ((c.tk LIKE t.tk_gv OR c.tk LIKE t.ma_nx) AND c.tk_du LIKE t.tk_vt)) AND c.ma_ct IN ('PND','PNF')) )
	END

END








GO





CREATE PROCEDURE [dbo].[Ingia_tb];6 
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_kho udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Ma_vt udt_para_ma_dm,
	@Ma_vv udt_para_ma_dm,
	@Stt_rec char(11),
	@Tien_cl numeric(16,2),
	@Tien_cl_nt numeric(16,2),
	@Ma_nt0 char(3),
	@Ap_px_ct VARCHAR(10),
	@Ap_px VARCHAR(10),
	@Ok INT OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN

	DECLARE @Stt_rec_px char(11), @Stt_rec0_px udt_para_ma_dm;
	DECLARE @Ma_ct char(3), @Ma_nx udt_para_ma_dm, @Ma_nt char(3), @Tk_vt udt_para_ma_dm
	SET @Ok = 0

	DECLARE @Gia_Vt VARCHAR(10)
	SELECT @Gia_vt = RTRIM(value) FROM options WHERE RTRIM(name) = 'M_Gia_Vt'
	SET @Gia_vt = ISNULL(@Gia_vt, '1')

	--SELECT @Stt_rec, @Ap_px_ct, @Ap_px
	--truong hop ap chenh lech vao px dau
	IF @Ap_px = '2'
		SELECT TOP 1 @Stt_rec_px = stt_rec, @Stt_rec0_px = stt_rec0,
			@Ma_ct = ma_ct, @Ma_nx = ma_nx, @Ma_nt = ma_nt,
			@Tk_vt = tk_vt
		FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
			AND ma_vt LIKE @Ma_vt 
			AND (ma_kho LIKE @Ma_kho)
			AND (ma_vv LIKE @Ma_vv OR @Gia_Vt = 1 OR @Gia_Vt = 2)
			--AND px_gia_dd = 0 --Theo FA10 áp lun cho phieu dich danh
			AND nxt = 2 AND dbo.InList(ma_ct, @Ap_px_ct, ',') = 1
			AND px_gia_dd != 1
		ORDER BY [status], ngay_ct
	ELSE
	
	--truong hop ap chenh lech vao px cuoi
	IF @Ap_px = '3' 
		SELECT TOP 1 @Stt_rec_px = stt_rec, @Stt_rec0_px = stt_rec0,
			@Ma_ct = ma_ct, @Ma_nx = ma_nx, @Ma_nt = ma_nt,
			@Tk_vt = tk_vt
		FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
			AND ma_vt LIKE @Ma_vt 
			AND (ma_kho LIKE @Ma_kho)
			AND (ma_vv LIKE @Ma_vv OR @Gia_Vt = 1 OR @Gia_Vt = 2)
			--AND px_gia_dd = 0 --Theo FA10 áp lun cho phieu dich danh
			AND nxt = 2 AND dbo.InList(ma_ct, @Ap_px_ct, ',') = 1
			AND px_gia_dd != 1
		ORDER BY [status], ngay_ct DESC
	-- khong thuoc 2 truong hop tren thi khong xu ly tiep
	ELSE
		RETURN

	SELECT '1' as '1', @Stt_rec Stt_rec, @Stt_rec_px Stt_rec_px, @Stt_rec0_px Stt_rec0_px,@Tien_cl Tien_cl, @Tien_cl_nt Tien_cl_nt, @Ma_kho as kho
	
	--neu khong co px hay khong co tien cl thi khong xu ly tiep
	IF @Stt_rec_px IS NULL OR @Tien_cl_nt IS NULL OR @Tien_cl IS NULL
		RETURN

	IF @Tien_cl_nt = 0 AND @Tien_cl = 0
		RETURN

	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
		
	--update ct70
	SELECT CAST(ROW_NUMBER() OVER(ORDER BY ngay_ct, so_ct) AS INT) recno, stt_rec, stt_rec0, ma_vt, ma_kho, ma_khon, ma_nt, ma_ct, ngay_ct, so_ct, nxt, ct_dc,
		ROUND(Tien_xuat + @Tien_cl,@Round) as tien_xuat, ROUND(Tien_nt_x + @Tien_cl_nt,@Round_nt) as tien_nt_x, tk_gv, ma_nx, tk_vt,
		gc_td1, gc_td2, gc_td3, ma_bpht,
		ma_hd, ma_hdm, ma_ku,
		ma_phi, ma_px, ma_sp,
		ma_td, ma_td2, ma_td3,
		ISNULL(ma_vv,'') as ma_vv,  sl_td1, sl_td2,
		sl_td3, so_lsx--danh sach truong tu do de map voi ct00
	INTO #Ct70CTCL
	FROM ct70 WITH(INDEX(IX_CT70_ngay_ct))
	WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		AND stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px AND ma_ct = @Ma_ct
		AND ma_nx = @Ma_nx AND tk_vt = @Tk_vt

	SELECT stt_rec, tk_gv, ma_nx, tk_vt, tien_nhap, tien_nt_n,
			tien_xuat, tien_nt_x, nxt,
			gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx
	INTO #ct70update
	FROM CT70
	WHERE 1 = 0

	UPDATE ct70 
	SET Tien_Xuat = #Ct70CTCL.Tien_Xuat, Tien_nt_x = #Ct70CTCL.Tien_nt_x,
		Tien_tb = ROUND(@Tien_cl,@Round), Tien_tb_nt = ROUND(@Tien_cl_nt,@Round_nt)
	OUTPUT INSERTED.stt_rec, INSERTED.tk_gv, INSERTED.ma_nx, INSERTED.tk_vt, INSERTED.tien_nhap, INSERTED.tien_nt_n,
			INSERTED.tien_xuat, INSERTED.tien_nt_x, INSERTED.nxt,
			INSERTED.gc_td1, INSERTED.gc_td2, INSERTED.gc_td3, INSERTED.ma_bpht, INSERTED.ma_hd, INSERTED.ma_hdm, INSERTED.ma_ku, INSERTED.ma_phi, INSERTED.ma_px, INSERTED.ma_sp, INSERTED.ma_td, INSERTED.ma_td2, INSERTED.ma_td3, INSERTED.ma_vv, INSERTED.sl_td1, INSERTED.sl_td2, INSERTED.sl_td3, INSERTED.so_lsx
	INTO #ct70update
	FROM ct70 WITH(INDEX(IX_CT70_stt_rec)) INNER JOIN #Ct70CTCL ON ct70.stt_rec = #Ct70CTCL.stt_rec AND ct70.stt_rec0 = #Ct70CTCL.stt_rec0
	WHERE ct70.ma_nx = #Ct70CTCL.ma_nx AND ct70.tk_vt = #Ct70CTCL.tk_vt

	INSERT INTO #ct70updateTotal(stt_rec, tk_gv, ma_nx, tk_vt,nxt,
		gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx)
	SELECT stt_rec, tk_gv, ma_nx, tk_vt, nxt,
		gc_td1, gc_td2, gc_td3, ma_bpht, ma_hd, ma_hdm, ma_ku, ma_phi, ma_px, ma_sp, ma_td, ma_td2, ma_td3, ma_vv, sl_td1, sl_td2, sl_td3, so_lsx 
	FROM #ct70update a	

	--cap nhat vao ph va ct truong hop la hda
	IF @Ma_ct = 'HDA'
	BEGIN
		UPDATE CT81
		SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
		FROM CT81 WITH(INDEX(IX_CT81_stt_rec)) 
		WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
		
		UPDATE PH81  
		SET sua_tien = 1, Px_gia_dd = '1',  t_tien = ROUND(t_tien + @Tien_cl,@Round),
			t_tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(t_tien_nt + @Tien_cl,@Round) ELSE  ROUND(t_tien_nt + @Tien_cl_nt,@Round_nt) END 
		FROM PH81 WITH(INDEX(IX_PH81_stt_rec))
		WHERE stt_rec = @Stt_rec_px
	END
	ELSE
--cap nhat vao ph va ct truong hop la hdx
	IF @Ma_ct = 'HDX'
	BEGIN
		UPDATE CT82 
		SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
		FROM CT82 WITH(INDEX(IX_CT82_stt_rec))
		WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
		
		UPDATE PH82 
		SET sua_tien = 1, Px_gia_dd = '1', t_tien = ROUND(t_tien + @Tien_cl,@Round),
			t_tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(t_tien_nt + @Tien_cl,@Round) ELSE  ROUND(t_tien_nt + @Tien_cl_nt,@Round_nt) END
		FROM PH82 WITH(INDEX(IX_PH82_stt_rec))
		WHERE stt_rec = @Stt_rec_px
	END
	ELSE
	--cap nhat vao ph va ct truong hop la pxd
	IF @Ma_ct = 'PXD'
	BEGIN
		UPDATE CT84 
		SET Tien = ROUND(Tien + @Tien_cl,@Round), Tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(Tien + @Tien_cl,@Round) ELSE  ROUND(Tien_nt + @Tien_cl_nt,@Round_nt) END
		FROM CT84 WITH(INDEX(IX_CT84_stt_rec))
		WHERE stt_rec = @Stt_rec_px AND stt_rec0 = @Stt_rec0_px
		
		UPDATE PH84 
		SET sua_tien = 1, 
			Px_gia_dd = 1,
			t_tien = ROUND(t_tien + @Tien_cl,@Round),
			t_tien_nt = CASE WHEN @Ma_nt = @Ma_nt0 THEN ROUND(t_tien_nt + @Tien_cl,@Round) ELSE  ROUND(t_tien_nt + @Tien_cl_nt,@Round_nt) END
		FROM PH84 WITH(INDEX(IX_PH84_stt_rec))
		WHERE stt_rec = @Stt_rec_px
	END
	--cap nhat vao ct00
	IF @Ma_nt = @Ma_nt0
		SET @Tien_cl_nt = 0

	--UPDATE ct00 SET ps_co = ROUND(ps_co + @tien_cl,@Round), ps_co_nt = ROUND(ps_co_nt + @tien_cl_nt,@Round_nt)
	--WHERE stt_rec = @Stt_rec_px
	--AND tk = @Tk_vt AND tk_du = @Ma_nx

	--UPDATE ct00 SET ps_no = ROUND(ps_no + @tien_cl,@Round), ps_no_nt = ROUND(ps_no_nt + @tien_cl_nt,@Round_nt)
	--WHERE stt_rec = @Stt_rec_px
	--AND tk = @Ma_nx AND tk_du = @Tk_vt

	SET @Ok = 1
	RETURN
END




