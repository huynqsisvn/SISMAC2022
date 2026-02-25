IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fxbkcccbp' AND type = 'P')
 DROP PROCEDURE [Fxbkcccbp]

GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[Fxbkcccbp] 
	@nam udt_nam,
	@Ky1 int,
	@Ky2 int,
	@Chitietsl udt_para_ma_dm,
	@advandce nvarchar(max)
AS
BEGIN
	declare @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @Key nvarchar(max),@ChrOut char(2)
	set @Ngay_ct1 =  dbo.GetBOP(@nam, @Ky1)
	set @Ngay_ct2 =  dbo.GetEOP(@nam, @Ky2)	
	
	--Tạo cấu trúc	
	SELECT CAST(NULL as INT) as id,
				cc0,      
				ma_cc_me, 
				ma_cc, 
				ma_bpcc as ma_bpcc0,
				ma_bpcc,
				ky,
				nam, 				
				loai_cc as ma_loai,
				ten_cc,
				ten_cc2,
				sl_cc,
				ngay_kh,
				ghi_chu,nh_cc,
				tk_cc, tk_kh, tk_cp,
				ma_phi, ma_bpht, ma_vv,
	(select udt_tien from udt) as nguyen_gia
	INTO #FxbkcccbpTmp
	FROM v_Fxbkcccbp1
	WHERE 1=0
	
	--Lấy dữ liệu
	declare @cmd nvarchar(max)	
	set @cmd = 'SELECT ROW_NUMBER() OVER(PARTITION BY ma_cc_me, ma_cc ORDER BY ma_cc_me, ma_cc, ngay_kh) as id,
				cc0,      
				ma_cc_me, 
				ma_cc, 
				'''' as ma_bpcc0,
				ma_bpcc,
				ky,
				nam, 				
				loai_cc,
				ten_cc,
				ten_cc2,
				sl_cc,
				ngay_kh,
				ghi_chu, nh_cc,
				tk_cc, tk_kh, tk_cp,
				ma_phi, ma_bpht, ma_vv,
				null as nguyen_gia
				FROM v_Fxbkcccbp1
				WHERE  ngay_kh BETWEEN @Ngay_ct3 AND @Ngay_ct4' +
				' AND ' + @advandce;;--+ ' AND ' + @advandce;

	DECLARE @Param NVARCHAR(500);
	SET @Param = N'@Ngay_ct3 Smalldatetime, @Ngay_ct4 Smalldatetime'

	print @cmd				
	INSERT INTO #FxbkcccbpTmp 	 EXEC sp_ExecuteSql @Cmd, @Param,@Ngay_ct3 = @Ngay_ct1, @Ngay_ct4 = @Ngay_ct2
	
	UPDATE a SET ma_bpcc0 = b.ma_bpcc
		FROM #FxbkcccbpTmp a LEFT JOIN #FxbkcccbpTmp b ON a.ma_cc = b.ma_cc AND a.id = b.id + 1


	--Lấy nguyên giá
	SELECT ma_cc, sum(nguyen_gia) as nguyen_gia
	INTO #temp_nguyengia
	FROM ctdmcc	
	WHERE ma_cc in (SELECT ma_cc FROM #FxbkcccbpTmp)
	GROUP BY ma_cc
	

	--Thêm Nguyên giá cho các công cụ
	UPDATE #FxbkcccbpTmp set nguyen_gia = b.nguyen_gia
	FROM #FxbkcccbpTmp a,  #temp_nguyengia b
	WHERE a.ma_cc = b.ma_cc

	--Thêm thông tin công cụ 
	select 1 as ftag,0 as chuyen_bp,a.*
	into #Fxbkcccbp_tmp
	from #Fxbkcccbptmp a LEFT JOIN ctbpcc b ON a.ma_cc = b.ma_cc and a.ngay_kh = b.ngay_kh and a.ma_bpcc = b.ma_bpcc
	ORDER BY a.ma_loai,a.ma_cc

	SELECT ma_cc, COUNT(*) as chuyen_bp	
	INTO #tmp
	FROM #Fxbkcccbp_tmp
	GROUP BY ma_cc
	
	UPDATE #Fxbkcccbp_tmp
	SET chuyen_bp = b.chuyen_bp
	FROM #Fxbkcccbp_tmp a, #tmp b
	WHERE a.ma_cc = b.ma_cc
	
	DELETE #Fxbkcccbp_tmp WHERE cc0 =1		
	
	IF @Chitietsl = 2
	BEGIN
		
		SELECT ROW_NUMBER() OVER(ORDER BY ma_loai, ma_cc_me, ma_cc, ngay_kh ) as stt, 
			MAX(ftag) as ftag,
			ma_loai, ma_cc_me, ngay_kh, ma_bpcc0, ma_bpcc,
			MAX(ma_cc) as ma_cc,
			MAX(ten_cc) as ten_cc, MAX(ten_cc2) as ten_cc2,
			SUM(sl_cc) as sl_cc, 
			MAX(ghi_chu) as ghi_chu,
			MAX(nh_cc) as nh_cc,
			MAX(tk_cp) as tk_cp,
			MAX(tk_kh) as tk_kh,
			MAX(ma_phi) as ma_phi,
			MAX(ma_bpht) as ma_bpht,
			MAX(ma_vv) as ma_vv
		FROM #Fxbkcccbp_tmp 
		GROUP BY ma_loai, ma_cc_me, ma_cc, ngay_kh, ma_bpcc0, ma_bpcc
		ORDER BY ma_loai, ma_cc_me, ma_cc, ngay_kh
		
		RETURN
	END
	
	SELECT ROW_NUMBER() OVER(ORDER BY ma_loai, ma_cc_me, ma_cc, ngay_kh) as stt, * FROM #Fxbkcccbp_tmp 
	ORDER BY ma_loai, ma_cc_me, ma_cc, ngay_kh, ftag
END

--exec Fxbkcccbp 2012,2,' 1=1 and ma_dvcs = ''cty'''

--select * from v_Fxbkcccbp where 
--select * from ctdmcc where nam = '2012'
--select * from dmcc where ma_cc like 'ts%'
--select * from ctbpcc order by ma_cc;select * from dmcc
--select * from dmplts
--select * from dmtgts
--select * from ctctts
--select * from ctkhts
--select * from ctdmcc


