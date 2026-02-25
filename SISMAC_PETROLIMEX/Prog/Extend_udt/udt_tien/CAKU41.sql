IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CAKU41' AND type = 'P')
 DROP PROCEDURE [CAKU41]

GO
 CREATE PROCEDURE [dbo].[CAKU41]
(
	@StartDate varchar(8),
	@EndDate varchar(8),
	@tk udt_para_ma_dm,
	@ma_ku udt_para_ma_dm,
	@ma_dvcs udt_para_ma_dm
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
begin
	SELECT du_no00 AS no_dau, du_co00 AS co_dau, du_no_nt00 AS no_dau_nt, du_co_nt00 AS co_dau_nt,
		   du_no00 AS ps_no, du_co00 AS ps_co, du_no_nt00 AS ps_no_nt, du_co_nt00 AS ps_co_nt,
		   du_no00 AS no_cuoi, du_co00 AS co_cuoi, du_no_nt00 AS no_cuoi_nt, du_co_nt00 AS co_cuoi_nt
	INTO #Summary
	FROM cdKU11 
	WHERE 1 = 0
	
	SELECT ma_ku, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk
	FROM cdKU11 
	WHERE 1 = 0
	
	DECLARE @FILTER nvarchar(max);
	SET @FILTER = ' ma_ku LIKE '''+@ma_ku+''' AND tk LIKE '''+@tk+''' AND ma_dvcs LIKE '''+@ma_dvcs+''''
	
	EXEC [dbo].GetSDKU 0, @StartDate, @FILTER, 'INSERT INTO #dk(ma_ku, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	SELECT 
		SUM(du_no00) as du_no00, 
		SUM(du_co00) AS du_co00,
		SUM(du_no_nt00) as du_no_nt00, 
		SUM(du_co_nt00) AS du_co_nt00
		into #kq1
	FROM #dk
		
	UPDATE #kq1
		SET du_no00 = du_no00 - du_co00,
		du_no_nt00 = du_no_nt00 - du_co_nt00
	
	UPDATE #kq1
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
		
	INSERT INTO #Summary(no_dau, co_dau, no_dau_nt, co_dau_nt )
		SELECT SUM(ISNULL(du_no00,0)), SUM(ISNULL(du_co00,0)), SUM(ISNULL(du_no_nt00,0)), SUM(ISNULL(du_co_nt00,0))
		FROM #kq1
	
	SELECT *
		INTO #glNkcsc
	FROM v_Caku41
	WHERE (Ngay_ct between @StartDate AND @EndDate )
			 AND tk LIKE @tk
			  AND Ma_ku LIKE @ma_ku
			   AND ma_dvcs LIKE @ma_dvcs
	Order by ngay_ct, stt_ct_nkc, so_ct, stt_rec, nh_dk, CASE WHEN ps_no >0 THEN 0 ELSE 1 END	   	
		
	--Then dau ky
	SELECT 
		SUM(du_no00) as du_no00, 
		SUM(du_co00) AS du_co00,
		SUM(du_no_nt00) as du_no_nt00, 
		SUM(du_co_nt00) AS du_co_nt00
		into #kq2
	FROM #dk
		
	UPDATE #kq2
	SET du_no00 = du_no00 - du_co00,
		du_no_nt00 = du_no_nt00 - du_co_nt00

	UPDATE #kq2
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
		
	INSERT INTO #Summary(no_cuoi, co_cuoi, no_cuoi_nt, co_cuoi_nt)
		SELECT SUM(ISNULL(du_no00,0)), SUM(ISNULL(du_co00,0)), SUM(ISNULL(du_no_nt00,0)), SUM(ISNULL(du_co_nt00,0))
		FROM #kq2
	
	--thêm ps trong kỳ
	INSERT INTO #Summary(ps_no, ps_co, ps_no_nt, ps_co_nt)
		SELECT SUM(ISNULL(ps_no,0)), SUM(ISNULL(ps_co,0)), SUM(ISNULL(ps_no_nt,0)), SUM(ISNULL(ps_co_nt,0)) 
		FROM #glNkcsc

	SELECT SUM(ISNULL(no_dau,0)) as no_dau, SUM(ISNULL(co_dau,0)) as co_dau, SUM(ISNULL(no_dau_nt,0)) as no_dau_nt, SUM(ISNULL(co_dau_nt,0)) as co_dau_nt,
		SUM(ISNULL(ps_no,0)) as ps_no, SUM(ISNULL(ps_co,0)) as ps_co, SUM(ISNULL(ps_no_nt,0)) as ps_no_nt, SUM(ISNULL(ps_co_nt,0)) as ps_co_nt,
		SUM(ISNULL(no_cuoi,0)) as no_cuoi, SUM(ISNULL(co_cuoi,0)) as co_cuoi, SUM(ISNULL(no_cuoi_nt,0)) as no_cuoi_nt, SUM(ISNULL(co_cuoi_nt,0)) as co_cuoi_nt
	INTO #SummaryResult
	FROM #Summary

		
	--Tinh cuoi ky	
	DECLARE @du_cuoi udt_tien,@du_cuoi_nt udt_tien_nt
	
	select  @du_cuoi = (no_dau-co_dau)+ps_no-ps_co,
			@du_cuoi_nt = (no_dau_nt-co_dau_nt)+ps_no_nt-ps_co_nt
	from #SummaryResult
		
			
	UPDATE #SummaryResult
	SET    no_cuoi  = CASE WHEN @du_cuoi > 0 THEN @du_cuoi ELSE 0 END,
		   co_cuoi  = CASE WHEN @du_cuoi < 0 THEN - @du_cuoi ELSE 0 END,
           no_cuoi_nt = CASE WHEN @du_cuoi_nt > 0 THEN @du_cuoi_nt ELSE 0 END,
	       co_cuoi_nt  = CASE WHEN @du_cuoi_nt < 0 THEN - @du_cuoi_nt ELSE 0 END
	       
	SELECT * FROM #SummaryResult
	
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, nh_dk, CASE WHEN ps_no >0 THEN 0 ELSE 1 END) as rn,* 
		INTO #tmp
	FROM #glNkcsc 
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, nh_dk, CASE WHEN ps_no >0 THEN 0 ELSE 1 END) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	select * from #result ORDER BY ngay_ct, stt_ct_nkc, so_ct, stt_rec, nh_dk,rn
end

--exec [CAKU41] '20120101', '20121231', '311%','%','cty%'
--SELECT ma_ku, tk, ps_no, ps_co, ps_no_nt, ps_co_nt 
--FROM v_ct00  
--WHERE ngay_ct BETWEEN '20120101' AND '20121231' AND  ma_ku LIKE '%' AND tk LIKE '311%' AND ma_dvcs LIKE 'CTY%'

