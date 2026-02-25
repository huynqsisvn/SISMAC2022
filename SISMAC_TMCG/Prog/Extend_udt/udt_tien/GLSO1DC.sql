IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO1DC' AND type = 'P')
 DROP PROCEDURE [GLSO1DC]

GO
 CREATE PROCEDURE [dbo].[GLSO1DC]
(
	--cac bien bat buoc nhap
	@tk udt_para_ma_dm,
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@gop_tk int,
	@Ma_dvcs udt_para_ma_dm
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @tk_con udt_para_ma_dm
	SET @tk_con = rtrim(@tk) + '%'
	SET @Ma_dvcs =rtrim(@Ma_dvcs) + '%';
	-- lay cau truc table #GLSO1DC từ view v_GLSO1DC
	SELECT CAST(NULL as int) as row_num, *, (select udt_tien from udt where 1 = 0) AS so_ton, (select udt_tien_nt from udt where 1 = 0) AS so_ton_nt
	INTO #GLSO1DC
	FROM v_GLSO1DC where 1=0

	ALTER TABLE #GLSO1DC ALTER COLUMN so_ct VARCHAR(500)
	
	-- Xay dung cấu trúc table #GLSO1DC_dk_tk_ck 
	SELECT tk,
		   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
		   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
		   (ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
		   (ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
		   (ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
		   (ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
	INTO #GLSO1DC_dk_tk_ck
	FROM v_GLSO1DC where 1=0	
	
	DECLARE @M_ma_nt0 udt_para_ma_dm
	SELECT @M_ma_nt0=rtrim(value) from Options where name='M_MA_NT0'

	SELECT identity(int,1,1) as id, stt_rec, tk, ten_tk, ten_tk2, 
	  ngay_ct, ngay_lct, ma_ct_in, ltrim(rtrim(so_ct)) as so_ct, ong_ba, ma_kh, ten_kh, ten_kh2,
	  ngay_lo, so_lo, stt_ct_nkc, nh_dk,
	  dien_giai, tk_du, ten_tk_du, ten_tk_du2, ma_vv, ma_ct, 
	  ma_nt, 
	  ty_gia, 
	  ps_no, ps_co, ps_no_nt, ps_co_nt, 0 as so_ton, 0 as so_ton_nt,ma_dvcs, ma_qs
		INTO #tmp1
	FROM v_GLSO1DC 
	WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
		AND tk LIKE @tk_con	AND (@Ma_dvcs = '' OR ma_dvcs LIKE @Ma_dvcs)
	ORDER BY ngay_ct,stt_ct_nkc, so_ct,nh_dk, ma_kh,tk_du
	
	INSERT INTO #GLSO1DC(row_num,stt_rec, tk, ten_tk, ten_tk2, 
			  ngay_ct, ngay_lct, ma_ct_in, so_ct, ong_ba, ma_kh, ten_kh, ten_kh2,
			  ngay_lo, so_lo, stt_ct_nkc, nh_dk,
			  dien_giai, tk_du, ten_tk_du, ten_tk_du2,ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt, so_ton, so_ton_nt,ma_dvcs, ma_qs) 
	SELECT id, stt_rec, tk, ten_tk, ten_tk2, 
	  ngay_ct, ngay_lct, ma_ct_in, so_ct, ong_ba, ma_kh, ten_kh, ten_kh2,
	  ngay_lo, so_lo, stt_ct_nkc, nh_dk,
	  dien_giai, tk_du, ten_tk_du, ten_tk_du2, ma_vv, ma_ct, 
	  ma_nt, 
	  ty_gia, 
	  ps_no, ps_co, ps_no_nt, ps_co_nt, 0 as so_ton, 0 as so_ton_nt,ma_dvcs, ma_qs
	FROM #tmp1
	--Lấy cấu trúc của CDTK11
	DECLARE @dk_tk varchar(100)
	SET @dk_tk = 'TK LIKE ''' + @tk_con + ''' AND MA_DVCS LIKE ''' + @Ma_dvcs +''''
	
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk 
	FROM cdtk11 
	WHERE 1 = 0
	EXEC [dbo].GetSDTK_dvcs 0, @ngay_ct1, @dk_tk, 'INSERT INTO #dk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	WITH Balance
	AS
	(
		SELECT @tk AS tk,
			   du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			   du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			   (du_no00*0) as ps_no, (du_no_nt00*0) as ps_no_nt,
			   (du_no00*0) as ps_co, (du_no_nt00*0) as ps_co_nt
		FROM #dk WHERE tk like @tk_con
		UNION ALL
		SELECT @tk AS tk,
			   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
			   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
			   ps_no, ps_no_nt,
			   ps_co, ps_co_nt
		FROM #GLSO1DC	
	)
	INSERT INTO #GLSO1DC_dk_tk_ck
	SELECT tk,
		   SUM(no_dk) AS no_dk, SUM(no_dk_nt) AS no_dk_nt,
		   SUM(co_dk) AS co_dk, SUM(co_dk_nt) AS co_dk_nt,
		   SUM(ps_no) AS ps_no, SUM(ps_no_nt) AS ps_no_nt,
		   SUM(ps_co) AS ps_co, SUM(ps_co_nt) AS ps_co_nt,
		   0 AS no_ck, 0 AS no_ck_nt,
		   0 AS co_ck, 0 AS co_ck_nt
	FROM Balance
	GROUP BY tk
	
	--tính nợ đầu kỳ và cuối kỳ
	UPDATE #GLSO1DC_dk_tk_ck
	SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	
	
	UPDATE #GLSO1DC_dk_tk_ck
	SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
	
	
	DECLARE @Dk udt_tien, @Dk_nt udt_tien_nt
	SELECT @Dk = SUM(no_dk - co_dk), @Dk_nt = SUM(no_dk_nt - co_dk_nt) FROM #GLSO1DC_dk_tk_ck
	SET @Dk = ISNULL(@Dk, 0)
	SET @Dk_nt = ISNULL(@Dk_nt, 0);
	
	----#BRW#
	--SELECT @Dk Dk, @Dk_nt Dk_nt
	--SELECT * FROm #GLSO1DC

	;WITH CTE
	as
	(
		SELECT ROW_NUMBER()OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct, nh_dk) as rn 
		FROM #GLSO1DC 
	)
	
	UPDATE #GLSO1DC 
	SET @Dk = so_ton = @Dk + ps_no - ps_co, 
	@Dk_nt = so_ton_nt = @Dk_nt + ps_no_nt - ps_co_nt
	FROM #GLSO1DC INNER JOIN CTE ON #GLSO1DC.row_num = CTE.rn
	----#BRW#
	--SELECT @Dk Dk, @Dk_nt Dk_nt
	--SELECT * FROm #GLSO1DC
	
	update #GLSO1DC
	set ty_gia = null, ma_nt = ''
	where rtrim(ltrim(ma_nt)) = rtrim(ltrim(@M_ma_nt0))
	
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct, stt_ct_nkc, so_ct, nh_dk) as rn,*
		INTO #tmp
	FROM #GLSO1DC
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct, nh_dk) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	SELECT * FROM #result ORDER BY ngay_ct, stt_ct_nkc, so_ct, nh_dk, rn;
	
	SELECT *
	FROM #GLSO1DC_dk_tk_ck
END



--exec GLSO1DC '331', '20100820', '20100831', 1,''
--exec GLSO1DC '821', '20100901', '20100930', 0,''
--exec GLSO1DC '821', '20101001', '20101030', 0



