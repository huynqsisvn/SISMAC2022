IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Caso1' AND type = 'P')
 DROP PROCEDURE [Caso1]

GO




 CREATE PROCEDURE [dbo].[Caso1] 
	@tk udt_para_ma_dm,
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@ma_dvcs udt_para_ma_dm,
	@OutputInsert VARCHAR(4000) = '', --Tên bảng nhận dữ liệu ra
	@stt_rec udt_stt_rec = '' 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @tk_con udt_para_ma_dm
	DECLARE @Ma_nt0 udt_para_ma_dm
	
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	SET @tk_con = RTRIM(@tk) + '%'
	SET @ma_dvcs = @ma_dvcs + '%'
	-- lay cau truc table #Caso1 từ view v_Caso1
	SELECT *,
		   (ps_no*0) AS so_du, (ps_no_nt*0) AS so_du_nt
	INTO #Caso1
	FROM v_Caso1 where 1=0

	-- Xay dung cấu trúc table #Caso1_dk_tk_ck 
	SELECT tk, 
		   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
		   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
		   (ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
		   (ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
		   (ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
		   (ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
	INTO #Caso1_dk_tk_ck
	FROM v_Caso1 where 1=0	
	
	INSERT INTO #Caso1(stt_rec, tk_du, tk, ten_tk, ten_tk2, 
			  ngay_ct, ngay_lct, ma_ct_in, so_ct, 
			  Stt_Ct_nkc,
			  ong_ba, ma_kh, ten_kh, ten_kh2,
			  dien_giai, ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt,
			  so_du, so_du_nt,ma_qs, ma_dvcs) 
	SELECT stt_rec, MAX(tk_du), MAX(tk), MAX(ten_tk) , MAX(ten_tk2), 
		  MAX(ngay_ct), MAX(ngay_lct), MAX(ma_ct_in), MAX(so_ct), 
		  MAX(Stt_Ct_nkc) Stt_Ct_nkc,
		  MAX(ong_ba), MAX(ma_kh), MAX(ten_kh), MAX(ten_kh2),
		  MAX(dien_giai0), MAX(ma_vv), MAX(ma_ct), 
		  CASE WHEN RTRIM(MAX(ma_nt)) = @Ma_nt0 THEN '' ELSE MAX(ma_nt) END, 
		  CASE WHEN RTRIM(MAX(ma_nt)) = @Ma_nt0 THEN NULL ELSE MAX(ty_gia) END, 
		  SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt),
		  0, 0,MAX(ma_qs), MAX(ma_dvcs)
	FROM v_Caso1
	WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
			AND tk LIKE @tk_con
			AND ma_dvcs LIKE @ma_dvcs
			AND (@stt_rec = '' OR stt_rec != @stt_rec)
	GROUP BY stt_rec
	
	
	UPDATE a SET ma_kh = b.ma_kh,
				ten_kh = b.ten_kh,
				ten_kh2 = b.ten_kh2
		FROM #Caso1 a JOIN v_thuchi b ON a.stt_rec = b.stt_rec

	--Lấy cấu trúc của CDTK11
	DECLARE @dk_tk varchar(100)
	SET @dk_tk = 'TK LIKE ''' + @tk_con + ''' AND MA_DVCS LIKE ''' + @Ma_dvcs +''''
	
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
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
		FROM #Caso1
	)
	INSERT INTO #Caso1_dk_tk_ck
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
	DECLARE @dk udt_tien, @dk_nt udt_tien_nt
	DECLARE @ck udt_tien, @ck_nt udt_tien_nt
	
	UPDATE #Caso1_dk_tk_ck
	SET @dk = no_dk - co_dk,
		@dk_nt = no_dk_nt - co_dk_nt,
		@ck = @dk + ps_no - ps_co,
		@ck_nt = @dk_nt + ps_no_nt - ps_co_nt,
		no_dk = CASE WHEN @dk > 0 THEN @dk ELSE 0 END,
		co_dk = CASE WHEN @dk > 0 THEN 0 ELSE -@dk END,
		no_dk_nt = CASE WHEN @dk_nt > 0 THEN @dk_nt ELSE 0 END,
		co_dk_nt = CASE WHEN @dk_nt > 0 THEN 0 ELSE -@dk_nt END,
		no_ck = CASE WHEN @ck > 0 THEN @ck ELSE 0 END,
		co_ck = CASE WHEN @ck > 0 THEN 0 ELSE -@ck END,
		no_ck_nt = CASE WHEN @ck_nt > 0 THEN @ck_nt ELSE 0 END,
		co_ck_nt = CASE WHEN @ck_nt > 0 THEN 0 ELSE -@ck_nt END
	
	SELECT * 
	INTO #o_Caso1	
	FROM #Caso1	
	ORDER BY Ngay_ct,Stt_Ct_nkc,So_ct,nh_dk	
	
	CREATE CLUSTERED INDEX IDX_o_Caso1 ON #o_Caso1(Ngay_ct,Stt_Ct_nkc,So_ct,nh_dk)
	
	UPDATE #o_Caso1
	SET @dk = @dk + ps_no - ps_co,
		@dk_nt = @dk_nt + ps_no_nt - ps_co_nt,
		so_du = @dk,
		so_du_nt = @dk_nt

	IF @OutputInsert = ''
	BEGIN
		SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct,stt_ct_nkc,so_ct , nh_dk) as rn, * 
			INTO #tmp
		FROM #o_Caso1 
		
		SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct,stt_ct_nkc,so_ct , nh_dk) as stt, *
			INTO #result
		FROM #tmp
		WHERE rn = 1
		
		SELECT NULL as stt, *
			INTO #tmp2
		FROM #tmp
		WHERE rn != 1
		
		INSERT INTO #result
			SELECT * FROM #tmp2
			
 		SELECT case when ma_ct in ('PT1','BC1') then ltrim(so_ct) else '' end as so_ct_thu,
 				case when ma_ct in ('PC1','BN1') then ltrim(so_Ct) else '' end as so_ct_chi,
				* from #result
		ORDER BY ngay_ct,stt_ct_nkc,so_ct , nh_dk, rn--,CASE WHEN Ps_no > 0 THEN 0 ELSE 1 END
	END
	IF @OutputInsert = ''
		SELECT * FROM #Caso1_dk_tk_ck
	IF @OutputInsert != '' AND @OutputInsert LIKE '%INSERT%'
		BEGIN
			
		
			DECLARE @OutCmd NVARCHAR(4000)
			SET @OutCmd = @OutputInsert +
				N' SELECT tk, no_dk, no_dk_nt, co_dk, co_dk_nt,
							ps_no, ps_no_nt, ps_co, ps_co_nt,
							no_ck, no_ck_nt, co_ck, co_ck_nt 
					FROM #Caso1_dk_tk_ck';
			
			EXEC sp_ExecuteSql @OutCmd
		END
	
END



