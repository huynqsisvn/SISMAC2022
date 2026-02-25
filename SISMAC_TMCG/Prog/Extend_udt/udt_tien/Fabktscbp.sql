IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fabktscbp' AND type = 'P')
 DROP PROCEDURE [Fabktscbp]

GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[Fabktscbp] 
	@nam udt_nam,
	@Ky1 int,
	@Ky2 int,
	@advandce nvarchar(max)
AS
BEGIN
	declare @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @Key nvarchar(max),@ChrOut char(2)
	set @Ngay_ct1 =  dbo.GetBOP(@nam, @Ky1)
	set @Ngay_ct2 =  dbo.GetEOP(@nam, @Ky2)	
	
	--Tạo cấu trúc	
	SELECT CAST(NULL as INT) as id,
	so_the_ts, ma_bpts as ma_bpts0,
				ma_bpts,
				ky,
				nam, 				
				loai_ts as ma_loai,
				ten_ts,
				ten_ts2,
				ngay_kh,
				ghi_chu,
				nh_ts, tk_kh, tk_cp,
				ma_phi, ma_bpht, ma_vv,
	(select udt_tien from udt) as nguyen_gia
	INTO #FabktscbpTmp
	FROM v_Fabktscbp1
	WHERE 1=0
	
	--Lấy dữ liệu
	declare @cmd nvarchar(max)	
	set @cmd = 'SELECT ROW_NUMBER() OVER(PARTITION BY so_the_ts ORDER BY so_the_ts, ngay_kh) as id,
				so_the_ts, 
				'''' as ma_bpts0,
				ma_bpts,
				ky,
				nam, 				
				loai_ts,
				ten_ts,
				ten_ts2,
				ngay_kh,
				ghi_chu,
				nh_ts, tk_kh, tk_cp,
				ma_phi, ma_bpht, ma_vv,
				null as nguyen_gia
				FROM v_Fabktscbp1
				WHERE  ngay_kh BETWEEN @Ngay_ct3 AND @Ngay_ct4' +
				' AND ' + @advandce;;--+ ' AND ' + @advandce;

	DECLARE @Param NVARCHAR(500);
	SET @Param = N'@Ngay_ct3 Smalldatetime, @Ngay_ct4 Smalldatetime'

	print @cmd				
	INSERT INTO #FabktscbpTmp 	 EXEC sp_ExecuteSql @Cmd, @Param,@Ngay_ct3 = @Ngay_ct1, @Ngay_ct4 = @Ngay_ct2

	UPDATE a SET ma_bpts0 = b.ma_bpts
		FROM #FabktscbpTmp a LEFT JOIN #FabktscbpTmp b ON a.so_the_ts = b.so_the_ts AND a.id = b.id + 1

	--Lấy nguyên giá
	SELECT so_the_ts, sum(nguyen_gia) as nguyen_gia
	INTO #temp_nguyengia
	FROM ctdmts	
	WHERE so_the_ts in (SELECT so_the_ts FROM #FabktscbpTmp)
	GROUP BY so_the_ts
	

	--Thêm Nguyên giá cho các công cụ
	UPDATE #FabktscbpTmp set nguyen_gia = b.nguyen_gia
	FROM #FabktscbpTmp a,  #temp_nguyengia b
	WHERE a.so_the_ts = b.so_the_ts

	--Thêm thông tin công cụ 
	select 1 as ftag,0 as chuyen_bp,a.*,b.ts0
	into #Fabktscbp_tmp
	from #Fabktscbptmp a LEFT JOIN ctbpts b ON a.so_the_ts = b.so_the_ts and a.ky = b.ky and a.ma_bpts = b.ma_bpts
	ORDER BY a.ma_loai,a.so_the_ts

	SELECT so_the_ts, COUNT(*) as chuyen_bp	
	INTO #tmp
	FROM #Fabktscbp_tmp
	GROUP BY so_the_ts
	
	UPDATE #Fabktscbp_tmp
	SET chuyen_bp = b.chuyen_bp
	FROM #Fabktscbp_tmp a, #tmp b
	WHERE a.so_the_ts = b.so_the_ts
	
	DELETE #Fabktscbp_tmp WHERE ts0 = 1
	
	SELECT ROW_NUMBER() OVER(ORDER BY ma_loai, so_the_ts, ngay_kh) as stt, * FROM #Fabktscbp_tmp 
	ORDER BY ma_loai, so_the_ts, ngay_kh, ftag
END

--exec Fabktscbp 2012,2,' 1=1 and ma_dvcs = ''cty'''

--select * from v_Fabktscbp where 
--select * from ctdmts where nam = '2012'
--select * from dmts where so_the_ts like 'ts%'
--select * from ctbpts order by so_the_ts;select * from dmts
--select * from dmplts
--select * from dmtgts
--select * from ctctts
--select * from ctkhts
--select * from ctdmts


