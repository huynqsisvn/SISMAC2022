IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO1D' AND type = 'P')
 DROP PROCEDURE [GLSO1D]

GO




 CREATE PROCEDURE [dbo].[GLSO1D]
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
	SET @tk_con = RTRIM(@tk) + '%'
	SET @Ma_dvcs = @Ma_dvcs + '%';
	
	-- lay cau truc table #glso1d từ view v_glso1d
	SELECT *, (select udt_tien from udt where 1 = 0) AS so_ton, (select udt_tien_nt from udt where 1 = 0) AS so_ton_nt
	INTO #glso1d_tmp
	FROM v_glso1d where 1=0

	-- Xay dung cấu trúc table #glso1d_dk_tk_ck 
	SELECT tk,
		   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
		   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
		   (ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
		   (ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
		   (ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
		   (ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
	INTO #glso1d_dk_tk_ck
	FROM v_glso1d where 1=0	
	
	DECLARE @M_ma_nt0 udt_para_ma_dm
	SELECT @M_ma_nt0=rtrim(value) from Options where name='M_MA_NT0'
	
	IF @gop_tk = 0 --không gộp theo tk_du
	BEGIN
		INSERT INTO #glso1d_tmp(stt_rec, tk, ten_tk, ten_tk2, 
			  ngay_ct, ngay_lct, ma_ct_in, so_ct, ong_ba, ma_kh, ten_kh,ten_kh2,
			  ngay_lo, so_lo, stt_ct_nkc, nh_dk, stt_rec0,
			  dien_giai, tk_du, ten_tk_du,ten_tk_du2, ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt, so_ton, so_ton_nt,ma_dvcs,ma_qs) 
		SELECT stt_rec, tk, ten_tk, ten_tk2, 
		  ngay_ct, ngay_lct, ma_ct_in, so_ct, ong_ba, ma_kh, ten_kh,ten_kh2, 
		  ngay_lo, so_lo, stt_ct_nkc, nh_dk, stt_rec0,
		  dien_giai, tk_du, ten_tk_du,ten_tk_du2, ma_vv, ma_ct, 
		  ma_nt, 
		  ty_gia, 
		  ps_no, ps_co, ps_no_nt, ps_co_nt, 0, 0,ma_dvcs,ma_qs
		FROM v_glso1d 
		WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
			AND tk LIKE @tk_con	AND ma_dvcs LIKE @Ma_dvcs
		ORDER BY ngay_ct, stt_ct_nkc, so_ct, ma_kh, stt_rec0
	END
	ELSE IF @gop_tk = 1 -- gộp theo tk_du
		BEGIN
			INSERT INTO #glso1d_tmp(stt_rec, tk, ten_tk, ten_tk2, 
			  ngay_ct, ngay_lct, ma_ct_in, so_ct, ong_ba, ma_kh, ten_kh,ten_kh2,
			  ngay_lo, so_lo, stt_ct_nkc, nh_dk, stt_rec0,
			  dien_giai, tk_du, ten_tk_du,ten_tk_du2, ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt, so_ton, so_ton_nt,ma_dvcs,ma_qs) 
		SELECT stt_rec, MAX(tk), MAX(ten_tk), MAX(ten_tk2), 
		  MAX(ngay_ct), MAX(ngay_lct), MAX(ma_ct_in), MAX(so_ct), MAX(ong_ba), MAX(ma_kh), 
		  MAX(ten_kh),MAX(ten_kh2), 
		  MAX(ngay_lo), MAX(so_lo), MAX(stt_ct_nkc), MAX(nh_dk), MAX(stt_rec0),
		  MAX(dien_giai), tk_du, ten_tk_du,ten_tk_du2, MAX(ma_vv), MAX(ma_ct), 
		  MAX(ma_nt), 
		  AVG(ty_gia), 
		  SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt), 0, 0,MAX(ma_dvcs),MAX(ma_qs)
		FROM v_glso1d 
		WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
			AND tk LIKE @tk_con	AND ma_dvcs LIKE @Ma_dvcs
		GROUP BY stt_rec, tk_du	, ten_tk_du, ten_tk_du2
			--select nh_dk from v_arso5
	END;
	select * into #glso1d from #glso1d_tmp
		ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, stt_rec0, nh_dk, ps_no_nt desc, ps_no desc--143105093,143106656
	
	--Lấy cấu trúc của CDTK11
	DECLARE @dk_tk varchar(100)
	SET @dk_tk = 'TK LIKE ''' + @tk_con + ''' AND MA_DVCS LIKE ''' + @Ma_dvcs +''''
	
	SELECT tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk 
	FROM cdtk11 
	WHERE 1 = 0
	EXEC [dbo].GetSDTK 0, @ngay_ct1, @dk_tk, 'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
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
		FROM #glso1d	
	)
	INSERT INTO #glso1d_dk_tk_ck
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
	UPDATE #glso1d_dk_tk_ck
	SET no_dk = no_dk - co_dk,
		no_dk_nt = no_dk_nt - co_dk_nt,
		no_ck = no_dk - co_dk + ps_no - ps_co,
		no_ck_nt = no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt
	
	UPDATE #glso1d_dk_tk_ck
	SET co_dk = CASE WHEN no_dk > 0 THEN 0 ELSE -no_dk END,
		co_dk_nt = CASE WHEN no_dk_nt > 0 THEN 0 ELSE -no_dk_nt END,
		no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END
	
	DECLARE @Dk udt_tien, @Dk_nt udt_tien_nt
	SELECT @Dk = SUM(no_dk - co_dk), @Dk_nt = SUM(no_dk_nt - co_dk_nt) FROM #glso1d_dk_tk_ck
	SET @Dk = ISNULL(@Dk, 0)
	SET @Dk_nt = ISNULL(@Dk_nt, 0)

	UPDATE #glso1d SET @Dk = so_ton = @Dk + ps_no - ps_co, @Dk_nt = so_ton_nt = @Dk_nt + ps_no_nt - ps_co_nt
	
	update #glso1d
	set ty_gia = null, ma_nt = ''
	where rtrim(ltrim(ma_nt)) = rtrim(ltrim(@M_ma_nt0))
	
	/*
		Ma loi 148439869, 148439840, 148439795, 148439762
		Yeu cau bo sung them stt
	*/
	
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, stt_rec0, nh_dk, ps_no_nt desc, ps_no desC) as rn,
			so_ct as so_ct_trim, *,
			isnull((Select Top 1 ps_no From ct00 where 1=0),0) as idu_no,
			isnull((Select Top 1 ps_no From ct00 where 1=0),0) as idu_co,
			isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as idu_no_nt,
			isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as idu_co_nt
			INTO #tmp
	FROM #glso1d
		
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct,stt_ct_nkc,so_ct,nh_dk) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
 	SELECT	case when ma_ct in ('PT1','BC1') then ltrim(so_ct) else '' end as so_ct_thu,
 			case when ma_ct in ('PC1','BN1') then ltrim(so_Ct) else '' end as so_ct_chi,* 
	from #result 
	ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, stt_rec0, nh_dk, rn
	
	ALTER TABLE #glso1d_dk_tk_ck ADD tk_nh nvarchar(24)
	ALTER TABLE #glso1d_dk_tk_ck ADD ten_nh nvarchar(128)
	ALTER TABLE #glso1d_dk_tk_ck ADD ten_nh2 nvarchar(128)
	
	UPDATE a SET tk_nh = b.tk_nh, ten_nh = b.ten_nh, a.ten_nh2 = b.ten_nh2
	FROM #glso1d_dk_tk_ck a, dmtknh b
	WHERE a.tk = b.tk
	
	SELECT *
	FROM #glso1d_dk_tk_ck
END


--exec glso1d '111T1', '20120101', '20121231', 1,''
--exec glso1d '821', '20100901', '20100930', 0,''
--exec glso1d '821', '20101001', '20101030', 0



