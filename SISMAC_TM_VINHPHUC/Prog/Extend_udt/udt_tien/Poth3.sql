IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Poth3' AND type = 'P')
 DROP PROCEDURE [Poth3]

GO






 CREATE PROCEDURE [dbo].[Poth3]
	@loai_bc Char(1), --Nhóm theo
	@ct_theo Char(1), --Chi tiết theo
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Advance NVARCHAR(4000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN	
	IF @Advance = ''
		SET @Advance = '1=1'
	DECLARE @str NVARCHAR(4000)
	DECLARE @M_MA_NT0 udt_ma_nt
	SELECT @M_MA_NT0 = value
	FROM OPTIONS
	WHERE name LIKE 'M_MA_NT0'
	
	--SELECT * INTO #Data FROM v_Poth3 WHERE ngay_ct BETWEEN @Ngay_ct1 and @Ngay_ct2
	--INSERT INTO #Data EXEC sp_executesql @str
	
	--SET @str = N'DELETE FROM #Data WHERE NOT (' + @Advance + ')'
	
	SELECT * INTO #Data FROM v_Poth3 WHERE 1=0
	SET @str = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct,' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx,' +
		'ma_nt,' +
		'ty_giaf,' +
		'sl_nhap, v_ct70.tien_nhap, v_ct70.tien_nt_n, ' +
		'dien_giai,' +
		'gia, gia_nt,' +
		'gia0, gia_nt0,' +
		'tien0, tien_nt0,' +
		'cp, cp_nt, nk, nk_nt,' +
		'thue, thue_nt,ma_qs,ma_dvcs,dvt,tk_vt'
	
	SET @str = N'INSERT INTO #Data(' + @str + ') SELECT ' + @str + ' FROM v_ct70 ' +
		' WHERE ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND nxt = 1' + 
		' AND ' + @Advance
	print @str
	EXEC sp_executesql @str
	
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		dmkh.nh_kh1, dmkh.nh_kh2, dmkh.nh_kh3,
		dmvt.nh_vt1, dmvt.nh_vt2, dmvt.nh_vt3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_nx,
		CASE WHEN RTRIM(ct70.ma_nt) LIKE @M_MA_NT0 THEN '' ELSE ct70.ma_nt END AS ma_nt,
		CASE WHEN RTRIM(ct70.ma_nt) LIKE @M_MA_NT0 THEN null ELSE ct70.ty_giaf END AS ty_giaf,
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
		replicate(N' ', 128) as ten,
		replicate(N' ', 128) as ten2,
		replicate(' ', 64) as ma0,
		replicate(N' ', 128) as ten0,
		replicate(N' ', 128) as ten02,
		replicate(' ', 64) as ma1,
		replicate(N' ', 128) as ten1,
		replicate(N' ', 128) as ten12, ct70.ma_qs, ct70.ma_dvcs, ct70.dvt, ct70.tk_vt
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
	
	IF @loai_bc = '0' --Nhóm theo mặt hàng (vật tư)
	BEGIN
		DELETE #Ct70Tmp WHERE dbo.TRIM(ISNULL(ma_vt,'')) LIKE ''
		
		UPDATE #Ct70Tmp
		SET ma = '',
			ten = CASE WHEN ten_vt IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt) END,
			ten2 = CASE WHEN ten_vt2 IS NULL THEN ' - ' ELSE RTRIM(ma_vt) + ' - ' + RTRIM(ten_vt2) END,
			ma0 = ma_vt,
			ten0 = ten_vt,
			ten02 = ten_vt2
	END
	ELSE
	IF @loai_bc = '1' --Nhóm theo khách hàng
	BEGIN
		DELETE #Ct70Tmp WHERE dbo.TRIM(ISNULL(ma_kh,'')) LIKE ''
	
		UPDATE #Ct70Tmp
		SET ma = '',
			ten = CASE WHEN ten_kh IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh) END,
			ten2 = CASE WHEN ten_kh2 IS NULL THEN ' - ' ELSE RTRIM(ma_kh) + ' - ' + RTRIM(ten_kh2) END,
			ma0 = ma_kh,
			ten0 = ten_kh,
			ten02 = ten_kh2
	END
	ELSE
		IF @loai_bc = '2' --Nhóm theo vụ việc
		BEGIN
			DELETE #Ct70Tmp WHERE dbo.TRIM(ISNULL(ma_vv,'')) LIKE ''
			
			UPDATE #Ct70Tmp
			SET ma = '',
				ten = CASE WHEN ten_vv IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv) END,
				ten2 = CASE WHEN ten_vv2 IS NULL THEN ' - ' ELSE RTRIM(ma_vv) + ' - ' + RTRIM(ten_vv2) END,
				ma0 = ma_vv,
				ten0 = ten_vv,
				ten02 = ten_vv2
		END
		ELSE -- 4 - Nhóm theo mã nhập xuất
		BEGIN
			DELETE #Ct70Tmp WHERE dbo.TRIM(ISNULL(ma_nx,'')) LIKE ''
			
			UPDATE #Ct70Tmp
			SET ma = '',
				ten = CASE WHEN ten_nx IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx) END,
				ten2 = CASE WHEN ten_nx2 IS NULL THEN ' - ' ELSE RTRIM(ma_nx) + ' - ' + RTRIM(ten_nx2) END,
				ma0 = ma_nx,
				ten0 = ten_nx,
				ten02 = ten_nx2
		END	
	
	IF @ct_theo = '0' --Chi tiết theo mặt hàng
			UPDATE #Ct70Tmp
			SET ma = ma_vt,
				ten = ten_vt,
				ten2 = ten_vt2,
				ma1 = ma_vt,
				ten1 = ten_vt,
				ten12 = ten_vt2
	ELSE
		IF @ct_theo = '1' --Chi tiết theo khách hàng
			UPDATE #Ct70Tmp
			SET ma = ma_kh,
				ten = ten_kh,
				ten2 = ten_kh2,
				ma1 = ma_kh,
				ten1 = ten_kh,
				ten12 = ten_kh2
		ELSE
			IF @ct_theo ='2' --Chi tiết theo vụ việc
				UPDATE #Ct70Tmp
				SET ma = ma_vv,
					ten = ten_vv,
					ten2 = ten_vv2,
					ma1 = ma_vv,
					ten1 = ten_vv,
					ten12 = ten_vv2
			ELSE	-- Chi tiết theo mã nhập xuất
				UPDATE #Ct70Tmp
				SET ma = ma_nx,
					ten = ten_nx,
					ten2 = ten_nx2,
					ma1 = ma_nx,
					ten1 = ten_nx,
					ten12 = ten_nx2
		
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
		max(dvt) dvt,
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
		ISNULL((SELECT udt_gia FROM udt WHERE 1 = 0),0) as gia, 
		ISNULL((SELECT udt_gia_nt FROM udt WHERE 1 = 0),0) as gia_nt,
		ISNULL((SELECT udt_gia FROM udt WHERE 1 = 0),0) as gia0, 
		ISNULL((SELECT udt_gia_nt FROM udt WHERE 1 = 0),0) as gia_nt0,
		ISNULL((SELECT udt_ty_le FROM udt WHERE 1 = 0),0) as ty_le
	INTO #Poth3ct2
	FROM #Ct70Tmp
	--WHERE ma is not null AND ma != ''
	GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
	ORDER BY ma0, ma1, fSort, fsort2
	
	SELECT 
		CAST(NULL as int)  as stt, 
		'5' as fsort,
		'5' as fsort2,
		max(ma) as ma,
		max(ten) as ten,
		max(ten2) as ten2,
		ma0,
		ten0,
		ten02,
		max(ma1) as ma1,
		max(ten1) as ten1,
		max(ten12) as ten12,
		max(dvt) dvt,
		'0' as tag,
		sum(so_luong) as so_luong, 
		sum(tien0) as tien0, 
		sum(tien_nt0) as tien_nt0, 
		sum(cp) as cp, 
		sum(cp_nt) as cp_nt, 
		sum(nk) as nk, 
		sum(nk_nt) as nk_nt, 
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien) as tien, 
		sum(tien_nt) as tien_nt, 
		ISNULL((SELECT udt_gia FROM udt WHERE 1 = 0),0) as gia, 
		ISNULL((SELECT udt_gia_nt FROM udt WHERE 1 = 0),0) as gia_nt,
		ISNULL((SELECT udt_gia FROM udt WHERE 1 = 0),0) as gia0, 
		ISNULL((SELECT udt_gia_nt FROM udt WHERE 1 = 0),0) as gia_nt0,
		ISNULL((SELECT udt_ty_le FROM udt WHERE 1 = 0),0) as ty_le
	INTO #Poth3ct
	FROM #Poth3ct2
	GROUP BY ma0, ten0, ten02
	--GROUP BY ma, ten, ten2, ma0, ten0, ten02, ma1, ten1, ten12
		
	DECLARE @t_sl udt_so_luong, 
			@t_tien udt_tien,@t_tien_nt udt_tien_nt, 
			@t_gia udt_gia,@t_gia_nt udt_gia_nt,
			@t_tien0 udt_tien,@t_tien_nt0 udt_tien_nt, 
			@t_gia0 udt_gia,@t_gia_nt0 udt_gia_nt,
			@t_thue udt_tien,@t_thue_nt udt_tien_nt,
			@t_cp udt_tien,@t_cp_nt udt_tien_nt,
			@t_nk udt_tien,@t_nk_nt udt_tien_nt
	
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt), 
		   @t_tien0 = SUM(tien0), @t_tien_nt0 = SUM(tien_nt0),
		   @t_thue = SUM(thue), @t_thue_nt = SUM(thue_nt),
		   @t_cp = SUM(cp), @t_cp_nt = SUM(cp_nt),
		   @t_nk = SUM(nk), @t_nk_nt = SUM(nk_nt)
	FROM #Poth3ct
		
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	SET @t_gia0 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien0/@t_sl END
	SET @t_gia_nt0 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt0/@t_sl END
	
	UPDATE #Poth3ct
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien0/so_luong END),
		gia_nt0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt0/so_luong END),
		Ty_le = CASE @t_tien WHEN 0 THEN 0 ELSE (tien/@t_tien)*100 END
	
	UPDATE #Poth3ct
	SET ma = '', 
		ten = RTRIM(ma0) + ' - ' + CASE WHEN ten0 is null THEN '' ELSE ten0 END,
		ten2 = RTRIM(ma0) + ' - ' + CASE WHEN ten02 is null THEN '' ELSE ten02 END
		
	UPDATE #Poth3ct2
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien0/so_luong END),
		gia_nt0 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt0/so_luong END),
		Ty_le = CASE @t_tien WHEN 0 THEN 0 ELSE (tien/@t_tien)*100 END
		
	INSERT #Poth3ct SELECT * FROM #Poth3ct2
	
	--sort
	SELECT * INTO #Poth3ct_tmp FROM #Poth3ct 
	ORDER BY ma0, tag, ma1, fSort, fsort2	
	--Khai báo biến
	DECLARE @num int
	--Đánh số ngắt quãng
	SET @num = 0
	UPDATE #Poth3ct_tmp 
		SET @num = CASE WHEN RTRIM(tag) = '0' THEN @num ELSE @num + 1 END,
			stt  = CASE WHEN RTRIM(tag) = '0' THEN NULL ELSE @num END
	SELECT CAST(CASE WHEN stt IS NULL THEN 1 ELSE 0 END AS BIT) AS bold, * 
		FROM #Poth3ct_tmp
		ORDER BY ma0, tag, ma1, fSort, fsort2
		
	SELECT ROW_NUMBER() OVER(PARTITION BY ma0,ma1 ORDER BY ngay_ct, dmct.stt_ct_nkc, #Ct70Tmp.so_ct)  as stt,#Ct70Tmp.*, dmct.ma_ct_in AS ma_ct0, dmct.stt_ct_nkc as stt_ct_nkc
		FROM #Ct70Tmp
			LEFT JOIN dmct ON #Ct70Tmp.ma_ct = dmct.ma_ct
		--WHERE #Ct70Tmp.ma1 is not null AND #Ct70Tmp.ma1 != ''
		ORDER BY ngay_ct, dmct.stt_ct_nkc, #Ct70Tmp.so_ct
		
	SELECT @t_sl as t_sl, 
		   @t_gia as t_gia, @t_gia_nt as t_gia_nt,
		   @t_gia0 as t_gia0, @t_gia_nt0 as t_gia_nt0,
		   @t_tien as t_tien, @t_tien_nt as t_tien_nt,
		   @t_tien0 as t_tien0, @t_tien_nt0 as t_tien_nt0,
		   @t_thue as t_thue, @t_thue_nt as t_thue_nt,
		   @t_cp as t_cp, @t_cp_nt as t_cp_nt,
		   @t_nk as t_nk, @t_nk_nt as t_nk_nt
END
