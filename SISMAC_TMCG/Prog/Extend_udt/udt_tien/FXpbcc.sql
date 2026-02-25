IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FXpbcc' AND type = 'P')
 DROP PROCEDURE [FXpbcc]

GO

 CREATE PROCEDURE [dbo].[FXpbcc]
	@Nam udt_nam, 
	@Ky INT,
	@Ky2 INT,
	@ma_cc_me udt_para_ma_dm,
	@ma_bpcc udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @i int
	SET @i = @Ky
	WHILE @i <= @Ky2
	BEGIN
		EXEC [FXpbcc];2 @Nam,@i,@ma_cc_me,@ma_bpcc,@Ma_dvcs
		SET @i = @i + 1
	END	
	 SELECT ROW_NUMBER() OVER(ORDER BY ky, ma_cc_me, ma_bpcc, ma_vv, so_lsx, ma_sp) as stt, * 
	 FROM v_ctpbcc WHERE nam = @Nam and (ky BETWEEN @Ky AND @Ky2) AND 
			ma_cc_me LIKE @ma_cc_me + '%' AND
			ma_bpcc LIKE @ma_bpcc + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%' 	 
	ORDER BY ky, ma_cc_me, ma_bpcc, ma_vv, so_lsx, ma_sp
END



GO


CREATE PROCEDURE [dbo].[FXpbcc];2
	@Nam udt_nam, 
	@Ky INT,
	@ma_cc_me udt_para_ma_dm,
	@ma_bpcc udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT nam,ky,ma_dvcs,ma_cc_me,ma_bpcc,
				MAX(ma_bpht) as ma_bpht,MAX(ma_px) ma_px,MAX(tk_cp) tk_cp,MAX(ma_vv) ma_vv,
				(SELECT udt_so_lsx FROM udt) as so_lsx,
				(SELECT udt_ma_vt FROM udt) as ma_sp,
				SUM(gt_kh_ky) as gt_kh_ky,
				CAST(1 AS INT) he_so,
				CAST(1 AS INT) t_he_so,
				(SELECT udt_tien FROM udt) as gt_pb
			INTO #ctkhcc
		FROM ctkhcc
		WHERE nam = @Nam and ky = @Ky AND 
			ma_cc_me LIKE @ma_cc_me + '%' AND
			ma_bpcc LIKE @ma_bpcc + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'
		GROUP BY nam,ky,ma_dvcs,ma_bpcc,ma_cc_me

		
		DECLARE @ngay_ct1 udt_ngay_ct
		set @Ngay_ct1 = dbo.GetBOP(@Nam, @Ky)
		
		SELECT ROW_NUMBER() OVER(PARTITION BY ma_cc_me, ma_bpcc,tk_cp,ma_bpht,ma_px,ma_vv,so_lsx,ma_sp ORDER BY ngay_hl1 DESC) rn, *
			INTO #hspbcc
		FROM hspbcc
		WHERE ngay_hl1 <= @Ngay_ct1 AND
			(dbo.IsDateNull(ngay_hl2) = 1 OR ngay_hl2 >= @Ngay_ct1) AND
			ma_cc_me LIKE @ma_cc_me + '%' AND
			ma_bpcc LIKE @ma_bpcc + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'

		DELETE #hspbcc WHERE rn > 1
		--Lấy ds ts, bp có khai báo hs
		SELECT a.nam,a.ky,a.ma_dvcs,b.ma_cc_me,b.ma_bpcc,b.ma_bpht,b.ma_px,b.tk_cp,b.ma_vv,b.so_lsx,b.ma_sp,b.he_so,a.gt_kh_ky
			INTO #cthskhcc
		FROM #ctkhcc a INNER JOIN #hspbcc b ON a.ma_cc_me = b.ma_cc_me AND a.ma_bpcc = b.ma_bpcc

		--Tổng hs
		SELECT ma_cc_me,ma_bpcc,SUM(he_so) as t_he_so
			INTO #tongcthskhcc
		FROM #cthskhcc
		GROUP BY ma_cc_me,ma_bpcc
		
		DELETE #ctkhcc WHERE EXISTS(SELECT 1 FROM #cthskhcc WHERE #cthskhcc.ma_cc_me = #ctkhcc.ma_cc_me AND #cthskhcc.ma_bpcc = #ctkhcc.ma_bpcc)
		
		INSERT INTO #ctkhcc(nam,ky,ma_dvcs,ma_cc_me,ma_bpcc,ma_bpht,ma_px,tk_cp,ma_vv,so_lsx,ma_sp,he_so,t_he_so,gt_kh_ky)
			SELECT b.nam,b.ky,b.ma_dvcs, b.ma_cc_me,b.ma_bpcc,b.ma_bpht,b.ma_px,b.tk_cp,b.ma_vv,b.so_lsx,b.ma_sp,b.he_so,c.t_he_so,b.gt_kh_ky
			FROM #cthskhcc b INNER JOIN dmcc a ON a.ma_cc_me = b.ma_cc_me
				INNER JOIN #tongcthskhcc c ON b.ma_cc_me = c.ma_cc_me AND b.ma_bpcc = c.ma_bpcc
			
		DECLARE @Round INT
		SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'

		UPDATE #ctkhcc
		SET gt_pb = ROUND(gt_kh_ky * he_so / t_he_so,@Round)
		
		DELETE FROM ctpbcc
		WHERE nam = @Nam and ky = @Ky AND 
			ma_cc_me LIKE @ma_cc_me + '%' AND
			ma_bpcc LIKE @ma_bpcc + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'
			
		
		DELETE a 
		FROM ctpbcc a 
		WHERE a.nam = @Nam and a.ky = @Ky 
			AND a.ma_dvcs LIKE @Ma_dvcs + '%'
			AND NOT EXISTS(SELECT 1 FROM ctkhcc b 
					WHERE a.nam = b.nam AND a.ky = b.ky
						AND a.ma_cc_me = b.ma_bpcc
						AND a.ma_bpcc = b.ma_bpcc
						AND a.ma_dvcs = b.ma_dvcs)
											

		SELECT a.nam,a.ky,a.ma_dvcs,a.ma_cc_me,a.ma_bpcc,a.ma_bpht,a.ma_px,b.tk_kh, b.ma_phi,a.tk_cp,a.ma_vv,a.so_lsx,a.ma_sp,a.gt_kh_ky,a.gt_pb
			INTO #tableInsert
		FROM #ctkhcc a INNER JOIN dmcc b ON a.ma_cc_me = b.ma_cc_me
		
		EXEC [SetNullToDefaultValueOfTempDb] '#tableInsert'
		
		--CHỉ thêm những phan bổ chưa tạo bút toán

		INSERT INTO ctpbcc(nam,ky,ma_dvcs,ma_cc_me,ma_bpcc,ma_bpht,ma_px,ma_phi,tk_kh,tk_cp,ma_vv,so_lsx,ma_sp,gt_kh_ky,gt_pb)
			SELECT a.nam,a.ky,a.ma_dvcs,a.ma_cc_me,a.ma_bpcc,a.ma_bpht,a.ma_px,a.ma_phi,a.tk_kh,a.tk_cp,a.ma_vv,a.so_lsx,a.ma_sp,a.gt_kh_ky,a.gt_pb
			FROM #tableInsert a		
END
