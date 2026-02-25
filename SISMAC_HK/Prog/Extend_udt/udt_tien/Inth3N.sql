IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Inth3N' AND type = 'P')
 DROP PROCEDURE [Inth3N]

GO
--udt_para_ma_dm
 CREATE PROCEDURE [dbo].[Inth3N]
	@loai_bc Char(1), --Nhóm theo
	@ct_theo Char(1), --Chi tiết theo
	@Ngay_ct1 udt_ngay_ct, --Từ ngày
	@Ngay_ct2 udt_ngay_ct, --Đến ngày
	@Advance NVARCHAR(MAX) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	IF @Advance = ''
		SET @Advance = '1=1'
	DECLARE @str NVARCHAR(MAX)
	
	--SELECT * INTO #Data FROM v_Inth3N WHERE ngay_ct BETWEEN @Ngay_ct1 and @Ngay_ct2
	--INSERT INTO #Data EXEC sp_executesql @str
	
	--SET @str = N'DELETE FROM #Data WHERE NOT (' + @Advance + ')'
	
	SELECT * INTO #Data FROM v_Inth3N WHERE 1=0
	SET @str = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct,' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx,' +
		'ma_nt,' +
		'ty_gia,' +
		'sl_nhap, v_ct70.tien_nhap, v_ct70.tien_nt_n, ' +
		'dien_giai,' +
		'gia, gia_nt,' +
		'gia0, gia_nt0,' +
		'tien0, tien_nt0,' +
		'cp, cp_nt, nk, nk_nt,' +
		'thue, thue_nt'
	
	SET @str = N'INSERT INTO #Data(' + @str + ') SELECT ' + @str + ' FROM v_ct70 ' +
		' WHERE ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND nxt = 1' + 
		' AND ' + @Advance
	EXEC sp_executesql @str
	print '***********************'
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		dmkh.nh_kh1, dmkh.nh_kh2, dmkh.nh_kh3,
		dmvt.nh_vt1, dmvt.nh_vt2, dmvt.nh_vt3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_nx,
		ct70.ma_nt,
		ct70.ty_gia,
		ct70.sl_nhap, ct70.tien_nhap, ct70.tien_nt_n, 
		ct70.dien_giai,
		ct70.gia, ct70.gia_nt,
		ct70.gia0, ct70.gia_nt0,
		ct70.tien0, ct70.tien_nt0,
		cp, cp_nt, nk, nk_nt,
		ct70.thue, ct70.thue_nt,
		dmvt.ten_vt, dmvt.ten_vt2,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		dmnx.ten_nx, dmnx.ten_nx2,
		replicate(' ', 64) as ma,
		replicate(N' ', 4000) as ten,
		replicate(N' ', 4000) as ten2,
		replicate(' ', 64) as ma0,
		replicate(N' ', 4000) as ten0,
		replicate(N' ', 4000) as ten02,
		replicate(' ', 64) as ma1,
		replicate(N' ', 4000) as ten1,
		replicate(N' ', 4000) as ten12
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
	
	IF @loai_bc = '1' --Nhóm theo mặt hàng (vật tư)
		UPDATE #Ct70Tmp
		SET ma = '',
			ten =  CASE WHEN ten_vt IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt) END,
			ten2 = CASE WHEN ten_vt2 IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt2) END,
			ma0 = ma_vt,
			ten0 = ten_vt,
			ten02 = ten_vt2
	ELSE
	IF @loai_bc = '2' --Nhóm theo khách hàng
		UPDATE #Ct70Tmp
		SET ma = '',
			ten = CASE WHEN ten_kh IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh) END,
			ten2 = CASE WHEN ten_kh2 IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh2) END,
			ma0 = ma_kh,
			ten0 = ten_kh,
			ten02 = ten_kh2
	ELSE
		IF @loai_bc = '3' --Nhóm theo vụ việc
			UPDATE #Ct70Tmp
			SET ma = '',
				ten = CASE WHEN ten_vv IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv) END,
				ten2 = CASE WHEN ten_vv2 IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv2) END,
				ma0 = ma_vv,
				ten0 = ten_vv,
				ten02 = ten_vv2
		ELSE -- 4 - Nhóm theo mã nhập xuất
			UPDATE #Ct70Tmp
			SET ma = '',
				ten = CASE WHEN ten_nx IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx) END,
				ten2 = CASE WHEN ten_nx2 IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx2) END,
				ma0 = ma_nx,
				ten0 = ten_nx,
				ten02 = ten_nx2
		
	SELECT 
		CAST(NULL as int)  as stt, 
		'5' as fsort,
		'5' as fsort2,
		ma,
		ten,
		ten2,
		ma0,
		ten0,
		ten02,
		ma1,
		ten1,
		ten12,
		'0' as tag,
		sum(sl_nhap) as so_luong, 
		sum(tien0) as tien0, 
		sum(tien_nt0) as tien_nt0, 
		sum(cp) as cp, 
		sum(cp_nt) as cp_nt, 
		sum(nk) as nk, 
		sum(nk_nt) as nk_nt, 
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien_nhap) as tien, 
		sum(tien_nt_n) as tien_nt, 
		ISNULL((SELECT udt_gia from udt where 1 = 0),0) as gia, 
		ISNULL((SELECT udt_gia_nt from udt where 1 = 0),0) as gia_nt,
		ISNULL((SELECT udt_gia from udt where 1 = 0),0) as gia0, 
		ISNULL((SELECT udt_gia_nt from udt where 1 = 0),0) as gia_nt0,
		ISNULL((SELECT udt_ty_le from udt where 1 = 0),0) as ty_le
	INTO #Inth3Nct
	FROM #Ct70Tmp
	GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
	
		
	IF @ct_theo = '1' --Chi tiết theo mặt hàng
	BEGIN
		DELETE #Ct70Tmp
		WHERE ISNULL(dbo.TRIM(ma_vt),'') LIKE ''
		
		UPDATE #Ct70Tmp
		SET ma = ma_vt,
			ten = ten_vt,
			ten2 = ten_vt2,
			ma1 = ma_vt,
			ten1 = ten_vt,
			ten12 = ten_vt2
	END
	ELSE
		IF @ct_theo = '2' --Chi tiết theo khách hàng
		BEGIN
			DELETE #Ct70Tmp
			WHERE ISNULL(dbo.TRIM(ma_kh),'') LIKE ''
			
			UPDATE #Ct70Tmp
			SET ma = ma_kh,
				ten = ten_kh,
				ten2 = ten_kh2,
				ma1 = ma_kh,
				ten1 = ten_kh,
				ten12 = ten_kh2
		END
		ELSE
			IF @ct_theo ='3' --Chi tiết theo vụ việc
			BEGIN
				DELETE #Ct70Tmp
				WHERE ISNULL(dbo.TRIM(ma_vv),'') LIKE ''
				
				UPDATE #Ct70Tmp
				SET ma = ma_vv,
					ten = ten_vv,
					ten2 = ten_vv2,
					ma1 = ma_vv,
					ten1 = ten_vv,
					ten12 = ten_vv2
			END
			ELSE	-- Chi tiết theo mã nhập xuất
			BEGIN
				DELETE #Ct70Tmp
				WHERE ISNULL(dbo.TRIM(ma_nx),'') LIKE ''
				
				UPDATE #Ct70Tmp
				SET ma = ma_nx,
					ten = ten_nx,
					ten2 = ten_nx2,
					ma1 = ma_nx,
					ten1 = ten_nx,
					ten12 = ten_nx2
			END
	SELECT 
		CAST(NULL as int)  as stt, 
		'5' as fsort,
		'6' as fsort2,
		ma,
		ten,
		ten2,
		ma0,
		ten0,
		ten02,
		ma1,
		ten1,
		ten12,
		'1' as tag,
		sum(sl_nhap) as so_luong, 
		sum(tien0) as tien0, 
		sum(tien_nt0) as tien_nt0, 
		sum(cp) as cp, 
		sum(cp_nt) as cp_nt, 
		sum(nk) as nk, 
		sum(nk_nt) as nk_nt, 
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien_nhap) as tien, 
		sum(tien_nt_n) as tien_nt, 
		ISNULL((SELECT udt_gia from udt where 1 = 0),0) as gia, 
		ISNULL((SELECT udt_gia_nt from udt where 1 = 0),0) as gia_nt,
		ISNULL((SELECT udt_gia from udt where 1 = 0),0) as gia0, 
		ISNULL((SELECT udt_gia_nt from udt where 1 = 0),0) as gia_nt0,
		ISNULL((SELECT udt_ty_le from udt where 1 = 0),0) as ty_le
	INTO #Inth3Nct2
	FROM #Ct70Tmp
	GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
	ORDER BY ma0, ma1, fSort, fsort2
	
	DECLARE @t_sl udt_so_luong, @t_tien udt_tien, @t_tien_nt udt_tien_nt, 
		@t_gia udt_gia, @t_gia_nt udt_gia_nt
	
	SELECT @t_sl = SUM(so_luong), @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt) 
		FROM #Inth3Nct
		
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	
	UPDATE #Inth3Nct
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien0/so_luong END),
		gia_nt0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt0/so_luong END),
		Ty_le = CASE @t_tien WHEN 0 THEN 0 ELSE tien/@t_tien*100 END
	
	UPDATE #Inth3Nct2
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien0/so_luong END),
		gia_nt0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt0/so_luong END),
		Ty_le = CASE @t_tien WHEN 0 THEN 0 ELSE tien/@t_tien*100 END
	--Xóa các nhóm không tồn tại chi tiết
	DELETE #Inth3Nct 
	WHERE ma0 NOT IN (SELECT ma0 FROM #Inth3Nct2)
	
	INSERT #Inth3Nct SELECT * FROM #Inth3Nct2
	--sort
	SELECT * INTO #Inth3Nct_tmp FROM #Inth3Nct 
	ORDER BY ma0, ma1, fSort, fsort2
	--Khai báo biến
	DECLARE @num int
	--Đánh số ngắt quãng
	SET @num = 0
	UPDATE #Inth3Nct_tmp 
		SET @num = CASE WHEN RTRIM(tag) = '0' THEN @num ELSE @num + 1 END,
			stt  = CASE WHEN RTRIM(tag) = '0' THEN NULL ELSE @num END
		--SET @num = CASE WHEN RTRIM(ma1) = '' THEN @num ELSE @num + 1 END,
		--	stt  = CASE WHEN RTRIM(ma1) = '' THEN NULL ELSE @num END
	SELECT CAST(CASE WHEN stt IS NULL THEN 1 ELSE 0 END AS BIT) AS bold, * 
		FROM #Inth3Nct_tmp
		ORDER BY ma0, ma1, fSort, fsort2
	SELECT #Ct70Tmp.*, dmct.ma_ct_in AS ma_ct0, dmct.stt_ct_nkc as stt_ct_nkc
		FROM #Ct70Tmp
			LEFT JOIN dmct ON #Ct70Tmp.ma_ct = dmct.ma_ct
		ORDER BY ngay_ct,stt_ct_nkc, so_ct
	SELECT sum(so_luong) as so_luong, 
		   sum(tien) as tien, 
		   sum(tien_nt) as tien_nt
	FROM #Inth3Nct2
END
	

