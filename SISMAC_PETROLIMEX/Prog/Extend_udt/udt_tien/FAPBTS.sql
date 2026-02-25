IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FAPBTS' AND type = 'P')
 DROP PROCEDURE [FAPBTS]

GO

 CREATE PROCEDURE [dbo].[FAPBTS]
	@Nam udt_nam, 
	@Ky INT,
	@Ky2 INT,
	@so_the_ts udt_para_ma_dm,
	@ma_bpts udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @i int
	SET @i = @Ky
	WHILE @i <= @Ky2
	BEGIN
		EXEC [FAPBTS];2 @Nam,@i,@so_the_ts,@ma_bpts,@Ma_dvcs
		SET @i = @i + 1
	END	
	
	 SELECT ROW_NUMBER() OVER(ORDER BY ky,loai_ts, so_the_ts, ma_bpts, ma_vv, so_lsx, ma_sp) as stt, * 
	 FROM v_ctpbts WHERE nam = @Nam and (ky BETWEEN @Ky AND @Ky2) AND 
		so_the_ts LIKE @so_the_ts + '%' AND
		ma_bpts LIKE @ma_bpts + '%' AND
		ma_dvcs LIKE @Ma_dvcs + '%' 	 
	ORDER BY ky,loai_ts, so_the_ts, ma_bpts, ma_vv, so_lsx, ma_sp
END



GO


CREATE PROCEDURE [dbo].[FAPBTS];2
	@Nam udt_nam, 
	@Ky INT,
	@so_the_ts udt_para_ma_dm,
	@ma_bpts udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT nam,ky,ma_dvcs,so_the_ts,ma_bpts,
				MAX(ma_bpht) as ma_bpht,MAX(ma_px) as ma_px,MAX(tk_cp) tk_cp,MAX(ma_vv) ma_vv,
				(SELECT udt_so_lsx FROM udt) as so_lsx,
				(SELECT udt_ma_vt FROM udt) as ma_sp,
				SUM(gt_kh_ky) as gt_kh_ky,
				CAST(1 AS INT) he_so,
				CAST(1 AS INT) t_he_so,
				(SELECT udt_tien FROM udt) as gt_pb
			INTO #ctkhts
		FROM ctkhts
		WHERE nam = @Nam and ky = @Ky AND 
			so_the_ts LIKE @so_the_ts + '%' AND
			ma_bpts LIKE @ma_bpts + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'
		GROUP BY nam,ky,ma_dvcs,so_the_ts,ma_bpts

		
		DECLARE @ngay_ct1 udt_ngay_ct
		set @Ngay_ct1 = dbo.GetBOP(@Nam, @Ky)
		
		SELECT ROW_NUMBER() OVER(PARTITION BY so_the_ts, ma_bpts,tk_cp,ma_bpht,ma_px,ma_vv,so_lsx,ma_sp ORDER BY ngay_hl1 DESC) rn, *
			INTO #hspbts
		FROM hspbts
		WHERE ngay_hl1 <= @Ngay_ct1 AND
			(dbo.IsDateNull(ngay_hl2) = 1 OR ngay_hl2 >= @Ngay_ct1) AND
			so_the_ts LIKE @so_the_ts + '%' AND
			ma_bpts LIKE @ma_bpts + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'

		DELETE #hspbts WHERE rn > 1
		--Lấy ds ts, bp có khai báo hs
		SELECT a.nam,a.ky,a.ma_dvcs,b.so_the_ts,b.ma_bpts,b.ma_bpht,b.ma_px,b.tk_cp,b.ma_vv,b.so_lsx,b.ma_sp,b.he_so,a.gt_kh_ky
			INTO #cthskhts
		FROM #ctkhts a INNER JOIN #hspbts b ON a.so_the_ts = b.so_the_ts AND a.ma_bpts = b.ma_bpts

		--Tổng hs
		SELECT so_the_ts,ma_bpts,SUM(he_so) as t_he_so
			INTO #tongcthskhts
		FROM #cthskhts
		GROUP BY so_the_ts,ma_bpts
		
		DELETE #ctkhts WHERE EXISTS(SELECT 1 FROM #cthskhts WHERE #cthskhts.so_the_ts = #ctkhts.so_the_ts AND #cthskhts.ma_bpts = #ctkhts.ma_bpts)
		
		INSERT INTO #ctkhts(nam,ky,ma_dvcs,so_the_ts,ma_bpts,ma_bpht,ma_px,tk_cp,ma_vv,so_lsx,ma_sp,he_so,t_he_so,gt_kh_ky)
			SELECT b.nam,b.ky,b.ma_dvcs, b.so_the_ts,b.ma_bpts,b.ma_bpht,b.ma_px,b.tk_cp,b.ma_vv,b.so_lsx,b.ma_sp,b.he_so,c.t_he_so,b.gt_kh_ky
			FROM #cthskhts b INNER JOIN dmts a ON a.so_the_ts = b.so_the_ts
				INNER JOIN #tongcthskhts c ON b.so_the_ts = c.so_the_ts AND b.ma_bpts = c.ma_bpts
			
		DECLARE @Round INT
		SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'

		UPDATE #ctkhts
		SET gt_pb = ROUND(gt_kh_ky * he_so / t_he_so,@Round)
		
		DELETE FROM ctpbts
		WHERE nam = @Nam and ky = @Ky AND 
			so_the_ts LIKE @so_the_ts + '%' AND
			ma_bpts LIKE @ma_bpts + '%' AND
			ma_dvcs LIKE @Ma_dvcs + '%'
			
		DELETE a 
		FROM ctpbts a 
		WHERE a.nam = @Nam and a.ky = @Ky 
			AND a.ma_dvcs LIKE @Ma_dvcs + '%'
			AND NOT EXISTS(SELECT 1 FROM ctkhts b 
					WHERE a.nam = b.nam AND a.ky = b.ky
						AND a.so_the_ts = b.so_the_ts
						AND a.ma_bpts = b.ma_bpts
						AND a.ma_dvcs = b.ma_dvcs)
		
		EXEC [SetNullToDefaultValueOfTempDb] '#tableInsert'
		print '1'
		
		SELECT a.nam,a.ky,a.ma_dvcs,a.so_the_ts,a.ma_bpts,a.ma_bpht,a.ma_px,b.ma_phi,b.tk_kh,a.tk_cp,a.ma_vv,a.so_lsx,a.ma_sp,a.gt_kh_ky,a.gt_pb
			INTO #tableInsert
		FROM #ctkhts a INNER JOIN dmts b ON a.so_the_ts = b.so_the_ts
		
		INSERT INTO ctpbts(nam,ky,ma_dvcs,so_the_ts,ma_bpts,ma_bpht,ma_px,ma_phi,tk_kh,tk_cp,ma_vv,so_lsx,ma_sp,gt_kh_ky,gt_pb)
			SELECT a.nam,a.ky,a.ma_dvcs,a.so_the_ts,a.ma_bpts,a.ma_bpht,a.ma_px,a.ma_phi,a.tk_kh,a.tk_cp,a.ma_vv,a.so_lsx,a.ma_sp,a.gt_kh_ky,a.gt_pb
			FROM #tableInsert a				
END