IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARSO5' AND type = 'P')
 DROP PROCEDURE [ARSO5]

GO
 CREATE PROCEDURE [dbo].[ARSO5] 
	@tk udt_para_ma_dm,
	@ma_kh udt_para_ma_dm,	
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@gop_tk int,
	@ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @tk_con udt_para_ma_dm
	SET @tk_con = RTRIM(@tk) + '%'
	SET @ma_dvcs = dbo.trim(@ma_dvcs) + '%'
	
	-- lay cau truc table #ARSO5 từ view v_ARSO5
	SELECT *,
		   (select udt_tien from udt) AS no_ck, (select udt_tien_nt from udt ) AS no_ck_nt,
		   (select udt_tien from udt) AS co_ck, (select udt_tien_nt from udt ) AS co_ck_nt
	INTO #ARSO5
	FROM v_ARSO5 where 1=0

	-- Xay dung cấu trúc table #ARSO5_dk_tk_ck 
	SELECT tk, 
		   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
		   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
		   (ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
		   (ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
		   (ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
		   (ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
	INTO #ARSO5_dk_tk_ck
	FROM v_ARSO5 where 1=0	
		
	IF @gop_tk = 0 --không gộp theo tk_du
	BEGIN
	    
				INSERT INTO #ARSO5(stt_rec, tk, ten_tk, ten_tk2, ten_tk_du, ten_tk_du2, 
						  ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh,ten_kh,ten_kh2,
						  dien_giai, tk_du, ma_vv, ma_ct, ma_nt, ty_gia, 
						  ps_no, ps_co, ps_no_nt, ps_co_nt,
						  no_ck, no_ck_nt, co_ck, co_ck_nt,ma_qs,ma_dvcs) 
				SELECT stt_rec, tk, ten_tk, ten_tk2, ten_tk_du, ten_tk_du2, 
					  ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh,ten_kh,ten_kh2,
					  dien_giai, tk_du, ma_vv, ma_ct, ma_nt, ty_gia, 
					  ps_no, ps_co, ps_no_nt, ps_co_nt,
					  0, 0, 0, 0,ma_qs,ma_dvcs
				FROM v_ARSO5
				WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
						AND tk LIKE @tk_con	
						AND ISNULL(ma_kh,'') = CASE WHEN dbo.trim(@ma_kh) = '' THEN ISNULL(ma_kh,'') ELSE @ma_kh END
						AND ma_dvcs like @ma_dvcs
						
						
	  
	END
	ELSE IF @gop_tk = 1 -- gộp theo tk_du
		BEGIN
			INSERT INTO #ARSO5(stt_rec, tk_du, tk, ten_tk, ten_tk2, ten_tk_du, ten_tk_du2, 
					  ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh,ten_kh,ten_kh2,
					  dien_giai, ma_vv, ma_ct, ma_nt, ty_gia, 
					  ps_no, ps_co, ps_no_nt, ps_co_nt,
					  no_ck, no_ck_nt, co_ck, co_ck_nt,ma_qs,ma_dvcs) 
			SELECT stt_rec, tk_du, MAX(tk), MAX(ten_tk) , MAX(ten_tk2), ten_tk_du, ten_tk_du2, 
				  MAX(ngay_ct), MAX(ngay_lct), MAX(ma_ct_in), MAX(so_ct),MAX(stt_ct_nkc),MAX(nh_dk), MAX(ma_kh),MAX(ten_kh),MAX(ten_kh2),
				  MAX(dien_giai0) as dien_giai, MAX(ma_vv), MAX(ma_ct), MAX(ma_nt), AVG(ty_gia), 
				  SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt),
				  0, 0, 0, 0,MAX(ma_qs),MAX(ma_dvcs)
			FROM v_ARSO5
			WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
					AND tk LIKE @tk_con
					AND ISNULL(ma_kh,'') = CASE WHEN dbo.trim(@ma_kh) = '' THEN ISNULL(ma_kh,'') ELSE @ma_kh END
					AND ma_dvcs like @ma_dvcs
			GROUP BY stt_rec, tk_du, ten_tk_du, ten_tk_du2
			--select nh_dk from v_arso5
		END;
	  
	--Lấy cấu trúc của CDKH11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00,du_no_nt00, du_co_nt00
	INTO #dk 
	FROM cdkh11 
	WHERE 1 = 0

	DECLARE @key nvarchar(100)
	SET @key = ' tk LIKE ''' + @tk_con	 + ''' AND ma_dvcs like ''' + @ma_dvcs + ''''

	IF EXISTS(SELECT 1 FROM dmtk WHERE tk_cn = 1 AND tk LIKE @Tk_con) AND dbo.trim(@ma_kh)<>'' 
	BEGIN
		set @key = @key + ' AND ma_kh LIKE ''' +  @ma_kh  + '%'''
		EXEC [dbo].GetSDkh 0, @ngay_ct1, @key , 'INSERT INTO #dk(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	END
	ELSE
		EXEC [dbo].GetSDTK 0, @ngay_ct1, @key , 'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
 	 
	WITH Balance
	AS
	(
		SELECT @tk AS tk,
			   du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			   du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			   (du_no00*0) as ps_no, (du_no_nt00*0) as ps_no_nt,
			   (du_no00*0) as ps_co, (du_no_nt00*0) as ps_co_nt
		FROM #dk -- WHERE tk like @tk_con AND ma_kh = @ma_kh
		UNION ALL
		SELECT @tk AS tk,
			   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
			   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
			   ps_no, ps_no_nt,
			   ps_co, ps_co_nt
		FROM #ARSO5
	)	
	INSERT INTO #ARSO5_dk_tk_ck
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
	
	UPDATE #ARSO5_dk_tk_ck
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
		
		
	SELECT *,
		(Select Top 1 udt_tien From udt) as idu_no,
		(Select Top 1 udt_tien From udt) as idu_co,
		(Select Top 1 udt_tien_nt From udt) as idu_no_nt,
		(Select Top 1 udt_tien_nt From udt) as idu_co_nt
	INTO #o_ARSO5	
	FROM #ARSO5	
	ORDER BY ngay_ct,stt_ct_nkc,so_ct,nh_dk
	
	--UPDATE #o_ARSO5
	--SET @dk = @dk + ps_no - ps_co,
	--	@dk_nt = @dk_nt + ps_no_nt - ps_co_nt,
	--	no_ck = CASE WHEN @dk > 0 THEN @dk ELSE 0 END,
	--	co_ck = CASE WHEN @dk > 0 THEN 0 ELSE -@dk END,
	--	no_ck_nt = CASE WHEN @dk_nt > 0 THEN @dk_nt ELSE 0 END,
	--	co_ck_nt = CASE WHEN @dk_nt > 0 THEN 0 ELSE -@dk_nt END

	PRINT 'Tinh du cuoi'
	
	UPDATE #o_ARSO5
	SET @dk = no_ck =@dk + ps_no - ps_co,
		@dk_nt = no_ck_nt = @dk_nt + ps_no_nt - ps_co_nt

	UPDATE #o_ARSO5
	SET no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END,
		co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END
	
	/*
		Ma loi 148439694, 148439678
		Yeu cau them stt
	*/
	
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct,stt_ct_nkc,so_ct,nh_dk) as rn, * 
		INTO #tmp
	FROM #o_ARSO5	
	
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
		
	select * from #result ORDER BY ngay_ct,stt_ct_nkc,so_ct,nh_dk,rn
	SELECT * FROM #ARSO5_dk_tk_ck 
END



