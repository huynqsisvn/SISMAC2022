IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-CODDNVL' AND type = 'P')
 DROP PROCEDURE [COSXLSX-CODDNVL]

GO

CREATE PROCEDURE [dbo].[COSXLSX-CODDNVL]
	 @Nam udt_nam,
	@ky int,
	@ma_dvcs udt_ma_dvcs
AS
BEGIN
  
--EXEC [dbo].[COSXLSX-CODDNVL] 2015,10, 'anhbtn01'
	SELECT a.nam, a.thang, a.ma_bpht, a.so_lsx, a.ma_sp, b.ten_vt AS ten_sp, b.ten_vt2 AS ten_sp2,
	b.doi_tuong_gt, g.ten_dt_gt, g.ten_dt_gt2, c.ngay_lkh,d.ten_bpht,d.ten_bpht2,
	a.date,a.time,a.user_id,a.user_name,a.date0,a.time0,a.user_name0,a.user_id0, a.ma_dvcs, a.ma_ytcp,h.ten_ytcp,h.ten_ytcp2
	,(select udt_tien from udt) as t_tien_dd,(select udt_tien_nt from udt) as t_tien_dd_nt
	INTO #PhTmp
	FROM [cosxlsx-cdvtsxph] a LEFT JOIN [dmvt] b ON a.ma_sp = b.ma_vt
		LEFT JOIN [lsxph] c ON a.so_lsx = c.so_lsx
		LEFT JOIN [dmbpht] d ON a.ma_bpht = d.ma_bpht
		LEFT JOIN dmdtgt g ON b.doi_tuong_gt = g.doi_tuong_gt
		LEFT JOIN [cosxlsx-dmytcp] h ON a.ma_ytcp = h.ma_ytcp
	WHERE a.nam*13 + a.thang = @nam*13 + @ky AND a.ma_dvcs = @ma_dvcs
	
	SELECT a.*, b.ten_vt, b.ten_vt2, b.dvt
	INTO #CtTmp
	FROM [cosxlsx-cdvtsx] a LEFT JOIN dmvt b ON a.ma_vt = b.ma_vt
	WHERE (a.ma_bpht + a.so_lsx + a.ma_sp + a.ma_ytcp) IN (SELECT (ma_bpht + so_lsx + ma_sp + ma_ytcp)  FROM #PhTmp) 
	  AND (isnull(a.ma_vt,'') <> '') 
	  AND (a.nam*13 + a.thang = @nam*13 + @ky ) 
	  AND a.ma_dvcs = @ma_dvcs
	  
	SELECT ma_bpht,so_lsx,ma_sp,ma_ytcp,SUM(tien_dd) as t_tien_dd,SUM(tien_dd_nt) as t_tien_dd_nt
		INTO #tmp
	FROM #CtTmp
	GROUP BY ma_bpht,so_lsx,ma_sp,ma_ytcp
	
	UPDATE a
	SET t_tien_dd = b.t_tien_dd,
		t_tien_dd_nt = b.t_tien_dd_nt
	FROM #PhTmp a INNER JOIN #tmp b ON a.ma_bpht = b.ma_bpht AND a.so_lsx = b.so_lsx AND a.ma_sp = b.ma_sp AND a.ma_ytcp = b.ma_ytcp
	
	select ROW_NUMBER() OVER(ORDER BY ma_sp,so_lsx,ma_bpht,ma_ytcp) as stt,ma_bpht+'_'+so_lsx+'_'+ma_sp+'_'+ma_ytcp as tag,*
    from #PhTmp order by  ma_sp,so_lsx,ma_bpht,ma_ytcp
    
    select ROW_NUMBER() OVER(PARTITION BY ma_bpht,so_lsx,ma_sp,ma_ytcp ORDER BY ma_sp,so_lsx,ma_bpht,ma_ytcp) as stt, ma_bpht+'_'+so_lsx+'_'+ma_sp+'_'+ma_ytcp as tag,*
    from #CtTmp order by  ma_sp,so_lsx,ma_bpht,ma_ytcp;
    
 
END

