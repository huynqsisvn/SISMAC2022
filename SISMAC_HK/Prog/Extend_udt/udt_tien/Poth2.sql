IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Poth2' AND type = 'P')
 DROP PROCEDURE [Poth2]

GO


CREATE PROCEDURE [dbo].[Poth2]
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@Advance NVARCHAR(4000) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	IF @Advance = ''
		SET @Advance = '1=1'

	DECLARE @str NVARCHAR(4000)

	SELECT * INTO #Data FROM ct70 WHERE 1=0

	SET @str = N'stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		ma_kh, ma_vt,
		ma_kho, ma_vv, ma_nx,
		dien_giai,
		ma_nt, ty_gia,
		gia, gia_nt,
		gia0, gia_nt0,
		sl_nhap, tien_nhap, tien_nt_n, 
		tien0, tien_nt0,
		db,
		cp, cp_nt, nk, nk_nt,
		thue, thue_nt,ma_qs,ma_dvcs'
	
	SET @str = N'INSERT INTO #Data(' + @str + ') SELECT ' + @str + ' FROM v_poth2 ' +
		' WHERE nxt = 1 AND ngay_ct BETWEEN  ''' + CONVERT(CHAR(8), @Ngay_ct1, 112) + ''' AND ''' +  CONVERT(CHAR(8), @Ngay_ct2, 112) + '''' +
		' AND ' + @Advance
	EXEC sp_executesql @str
	
	
	SELECT stt_rec, stt_rec0, 
		ma_ct, ngay_ct, ngay_lct, so_ct,
		ct70.ma_kh as ma,
		dmkh.ten_kh as ten,
		dmkh.ten_kh2 as ten2,
		dmkh.nh_kh1 as nh1,
		dmkh.nh_kh2 as nh2,
		dmkh.nh_kh3 as nh3,
		ct70.ma_kh, ct70.ma_vt,
		ma_kho, ct70.ma_vv, ct70.ma_nx,
		ct70.dien_giai,
		ct70.ma_nt, ct70.ty_gia,
		ct70.gia, ct70.gia_nt,
		ct70.gia0, ct70.gia_nt0,
		ct70.sl_nhap, ct70.tien_nhap, ct70.tien_nt_n, 
		ct70.tien0, ct70.tien_nt0,
		cp, cp_nt, nk, nk_nt,
		ct70.thue, ct70.thue_nt,
		dmkh.ten_kh, dmkh.ten_kh2,
		dmvv.ten_vv, dmvv.ten_vv2,
		db,
		dmnx.ten_nx, dmnx.ten_nx2,ct70.ma_qs,ct70.ma_dvcs
	INTO #Ct70Tmp
	FROM #Data ct70 left join dmkh on dmkh.ma_kh = ct70.ma_kh
		left join dmvv on dmvv.ma_vv = ct70.ma_vv
		left join dmvt on dmvt.ma_vt = ct70.ma_vt
		left join dmnx on dmnx.ma_nx = ct70.ma_nx
	WHERE ngay_ct BETWEEN @Ngay_ct1 and @Ngay_ct2
			
	SELECT 
		ROW_NUMBER() OVER(ORDER BY ma)  as stt, 
		'5' as fsort,
		'x' as tag,
		ma,
		ten,
		ten2,
		nh1, nh2, nh3,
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
		sum(db) as db, 
		sum(gia) as gia2,
		(SELECT udt_gia FROM udt) as gia, (SELECT udt_gia_nt FROM udt) as gia_nt,
		(SELECT udt_gia FROM udt) as gia0, (SELECT udt_gia_nt FROM udt) as gia_nt0,
		sum(tien_nhap*0.00) as ty_le
	INTO #Poth2ct
	FROM #Ct70Tmp
	GROUP BY ma, ten, ten2, nh1, nh2, nh3

	DECLARE @t_sl udt_so_luong,@t_tien udt_tien,@t_tien_nt udt_tien_nt, 
		@t_gia udt_gia, @t_gia_nt udt_gia_nt
	
	SELECT @t_sl = SUM(so_luong), @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt) 
		FROM #Poth2ct
		
	DECLARE @Round_Gia INT, @Round_Gia_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT' 
	
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE ROUND(@t_tien/@t_sl,@Round_gia) END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE ROUND(@t_tien_nt/@t_sl,@Round_gia_nt) END
	
	UPDATE #Poth2ct
	SET gia = (CASE so_luong WHEN 0 THEN gia2 ELSE ROUND(tien/so_luong,@Round_gia) END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE ROUND(tien_nt/so_luong,@Round_gia_nt) END),
		gia0 = (CASE so_luong WHEN 0 THEN 0 ELSE ROUND(tien0/so_luong,@Round_gia) END),
		gia_nt0 = (CASE so_luong WHEN 0 THEN 0 ELSE ROUND(tien_nt0/so_luong,@Round_gia_nt) END),
		Ty_le = CASE @t_tien WHEN 0 THEN 0 ELSE ROUND(tien/@t_tien*100, 2)  END
		
	
	SELECT *,
	(CASE so_luong WHEN 0 THEN 0 ELSE ROUND(((tien0+nk+db)/so_luong),@Round_gia) END) as gia_gt
	FROM #Poth2ct ORDER BY fSort	
END


