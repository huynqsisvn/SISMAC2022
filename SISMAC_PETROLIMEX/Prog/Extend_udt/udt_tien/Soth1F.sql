IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Soth1F' AND type = 'P')
 DROP PROCEDURE [Soth1F]

GO
 CREATE PROCEDURE [dbo].[Soth1F]
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Advance NVARCHAR(4000) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	IF @Advance = ''
		SET @Advance = '1=1'
	
	DECLARE @Ma_nt0 udt_ma_nt
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	DECLARE @str NVARCHAR(4000)
	
	SELECT * INTO #Data FROM v_Soth1F WHERE 1=0
	SET @str = N'stt_rec, stt_rec0, ' +
		'ma_ct, ngay_ct, ngay_lct, so_ct, ma_bp, ' +
		'ma_kh, ma_vt,' +
		'ma_kho, ma_vv, ma_nx,' +
		'ma_nt,' +
		'ty_gia,' +
		'sl_nhap, tien_nhap, tien_nt_n, ' +
		'dien_giai,' +
		'gia, gia_nt,' +
		'gia2, gia_nt2,' +
		'tien2, tien_nt2,' +
		'ck, ck_nt, ' +
		'tien_sau_ck, tien_sau_ck_nt, thue_suat,' +
		'thue, thue_nt,' + 
		'tk_tl, tk_ck, tk_km, tk_vt, tk_gv, ma_dvcs, ma_qs,tk_thue_no,tk_thue_co'
	
	SET @str = N'INSERT INTO #Data(' + @str + ') SELECT ' + @str + ' FROM v_Soth1F ' +
		' WHERE ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND nxt = 1 AND ma_ct = ''PNF''' + 
		' AND ' + @Advance
	print @str
	EXEC sp_executesql @str
	
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct, ma_bp,
		dmkh.nh_kh1, dmkh.nh_kh2, dmkh.nh_kh3,
		dmvt.nh_vt1, dmvt.nh_vt2, dmvt.nh_vt3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_nx,
	    CASE WHEN RTRIM(ct70.ma_nt) = @Ma_nt0 THEN '' ELSE ct70.ma_nt END AS ma_nt,
		CASE WHEN RTRIM(ct70.ma_nt) = @Ma_nt0 THEN null ELSE ct70.ty_gia END AS ty_gia,
		ct70.sl_nhap, ct70.tien_nhap, ct70.tien_nt_n, 
		ct70.dien_giai,
		ct70.gia, ct70.gia_nt,
		ct70.gia2, ct70.gia_nt2,
		ct70.tien2, ct70.tien_nt2,
		ct70.ck, ct70.ck_nt, 
		ct70.tien_sau_ck, ct70.tien_sau_ck_nt, ct70.thue_suat,
		ct70.thue, ct70.thue_nt,
		(ct70.tien2 + ct70.thue - ct70.ck) AS pt ,
		(ct70.tien_nt2 + ct70.thue_nt - ct70.ck_nt) AS pt_nt ,
		dmvt.ten_vt, dmvt.ten_vt2,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		dmnx.ten_nx, dmnx.ten_nx2,
		CASE WHEN ct70.tien2 <> 0 Then Round(ct70.ck / ct70.tien2 * 100, 0) ELse 0 End as tl_ck,
		(ct70.tien2 - ct70.ck - ct70.tien_nhap) as lai,
		(ct70.tien_nt2 - ct70.ck_nt - ct70.tien_nt_n) as lai_nt,
		ct70.tk_tl, ct70.tk_ck, ct70.tk_km, ct70.tk_vt, ct70.tk_gv, ct70.ma_dvcs, ct70.ma_qs, ct70.tk_thue_no, ct70.tk_thue_co,
		CASE ct70.tien_nhap WHEN 0 THEN 0 ELSE ((ct70.tien2 - ct70.ck - ct70.tien_nhap)/ct70.tien_nhap)*100 End as ty_le, 
		CASE ct70.tien2 WHEN 0 THEN 0 ELSE ((ct70.tien2 - ct70.ck - ct70.tien_nhap)/ct70.tien2)*100 END as ty_le2,
		CASE ct70.tien_nt_n WHEN 0 THEN 0 ELSE ((ct70.tien_nt2 - ct70.ck_nt - ct70.tien_nt_n)/ct70.tien_nt_n) * 100 END as ty_le_nt,
		CASE ct70.tien_nt2 WHEN 0 THEN 0 ELSE ((ct70.tien_nt2 - ct70.ck_nt - ct70.tien_nt_n)/ct70.tien_nt2) * 100 END as ty_le_nt2
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
			
	SELECT 
		CAST(NULL as int)  as stt, 
		ma_vt,
		ten_vt,
		ten_vt2,
		sum(sl_nhap) as so_luong, 
		sum(tien2) as tien2, 
		sum(tien_nt2) as tien_nt2, 
		sum(ck) as ck, 
		sum(ck_nt) as ck_nt, 
		sum(tien_sau_ck) as tien_sau_ck, 
		sum(tien_sau_ck_nt) as tien_sau_ck_nt, 
		SUM(tien2 + thue - ck) AS pt ,
		SUM(tien_nt2 + thue_nt - ck_nt) AS pt_nt ,
		sum(thue) as thue, 
		sum(thue_nt) as thue_nt, 
		sum(tien_nhap) as tien, 
		sum(tien_nt_n) as tien_nt, 
		SUM(tien2 - ck - tien_nhap) AS lai,
		SUM(tien_nt2 - ck_nt - tien_nt_n) AS lai_nt,
		(select udt_gia from udt ) as gia, (select udt_gia_nt from udt ) as gia_nt,
		(select udt_gia from udt ) as gia2, (select udt_gia_nt from udt ) as gia_nt2,
		(select udt_ty_le from udt ) as ty_le, (select udt_ty_le from udt ) as ty_le2,
		(select udt_ty_le from udt ) as ty_le_nt, (select udt_ty_le from udt ) as ty_le_nt2
	INTO #Soth1F
	FROM #Ct70Tmp
	GROUP BY ma_vt, ten_vt, ten_vt2
	ORDER BY ma_vt, ten_vt, ten_vt2
	
	DECLARE @t_sl udt_so_luong,@t_tien udt_tien,@t_tien_nt udt_tien_nt, 
		@t_tien2 udt_tien,@t_tien_nt2 udt_tien_nt,
		@t_gia udt_gia, @t_gia_nt udt_gia_nt,
		@t_gia2 udt_gia, @t_gia_nt2 udt_gia_nt
	
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien), 
		   @t_tien_nt = SUM(tien_nt),
		   @t_tien2 = SUM(tien2), 
		   @t_tien_nt2 = SUM(tien_nt2) 
	FROM #Soth1F
		
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
	SET @t_gia2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien2/@t_sl END
	SET @t_gia_nt2 = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt2/@t_sl END
	
	UPDATE #Soth1F
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END),
		gia2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien2/so_luong END),
		gia_nt2 = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt2/so_luong END),
		ty_le = CASE tien WHEN 0 THEN 0 ELSE (lai/tien)*100 END,
		ty_le2 = CASE tien2 WHEN 0 THEN 0 ELSE (lai/tien2)*100 END,
		ty_le_nt = CASE tien_nt WHEN 0 THEN 0 ELSE (lai_nt/tien_nt) * 100 END,
		ty_le_nt2 = CASE tien_nt2 WHEN 0 THEN 0 ELSE (lai_nt/tien_nt2) * 100 END
		
	--Khai báo biến
	DECLARE @num int
	--Đánh số ngắt quãng
	SET @num = 0
	UPDATE #Soth1F 
		SET @num = CASE WHEN RTRIM(ma_vt) = '' THEN @num ELSE @num + 1 END,
			stt  = CASE WHEN RTRIM(ma_vt) = '' THEN NULL ELSE @num END
	SELECT s.*, d.dvt, d.nh_vt1, d.nh_vt2, d.nh_vt3
		FROM #Soth1F s LEFT JOIN dmvt d ON s.ma_vt = d.ma_vt
		ORDER BY ma_vt, ten_vt, ten_vt2
		
	SELECT  ROW_NUMBER() Over (Partition by ma_vt,stt_rec order by #Ct70Tmp.ngay_ct, dmct.stt_ct_nkc, #Ct70Tmp.so_ct, #Ct70Tmp.stt_rec0) as rn,
			#Ct70Tmp.*,
			dmct.ma_ct_in AS ma_ct0, dmct.stt_ct_nkc as stt_ct_nkc,
			CASE WHEN IsNull(ltrim(rtrim(tk_km)), '') = '' Then 0 Else 1 End as km
			INTO #tmp 
		FROM #Ct70Tmp
			LEFT JOIN dmct ON #Ct70Tmp.ma_ct = dmct.ma_ct
		ORDER BY ngay_ct, dmct.stt_ct_nkc, so_ct

	SELECT ROW_NUMBER() OVER(Partition by ma_vt ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec0) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	select * from #result ORDER BY ma_vt,ngay_ct, stt_ct_nkc, so_ct, stt_rec0,rn
		
	SELECT @t_gia as t_gia, @t_gia_nt as t_gia_nt,
		   @t_gia2 as t_gia2, @t_gia_nt2 as t_gia_nt2
END
	
	--exec [Soth1F] '20140101', '20141231', ' ma_dvcs = ''CTY'''

