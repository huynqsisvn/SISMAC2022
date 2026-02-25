IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FABCKHBP2' AND type = 'P')
 DROP PROCEDURE [FABCKHBP2]

GO
--select 1 as a into #tmp
--EXEC [FABCKHBP2TS] 2011,1,7,' 1= 1','#tmp';
--select *
--from #tmp
--SELECT * FROM dmplts WHERE MA_LOAI LIKE 'L02'
--EXEC [FABCKHBP2] 2012,6,6,' 1 = 1  and ma_dvcs like ''TSCD%'''
CREATE PROC [dbo].[FABCKHBP2] 
	@Nam udt_nam,
	@ky1 int,
	@ky2 int,
	@ma_bpts udt_para_ma_dm,
	@Nhom CHAR(1),
	@Thoi_kh_ck CHAR(1),
	@Het_kh_ck CHAR(1),
	@Kieu_xem CHAR(1),
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	DECLARE @cKeyKhTs nvarchar(MAX);
	SET @cKeyKhTs = @advance;
	
	Declare @_Ngay1 as varchar(50), @_Ngay2 as varchar(50)
	Set @_Ngay1 = Convert(varchar, dbo.GetBOP(@Nam, @ky1), 112)
	Set @_Ngay2 = Convert(varchar, dbo.GetEOP(@Nam, @ky2), 112)
	print @_Ngay1
	print @_Ngay2
	
	select 0 as a Into #Ts_Bp
	--IF @ma_bpts NOT LIKE ''
	--BEGIN		
	--	EXEC [GetDstsofBp] @nam, @ky2, @ma_bpts, '#Ts_Bp'
	--	SET @cKeyKhTs = @cKeyKhTs + ' AND (so_the_ts in (SELECT so_the_ts from #Ts_Bp))'
	--END
	--Tạo cấu trúc bảng tạm để chứa dữ liệu
	SELECT 1 AS A
		INTO #FABCKHBP2Tmp
	FROM ctdmts
	WHERE 1 = 0	
	
	EXEC [FABCKHTS3] @nam,@ky1,@ky2,@cKeyKhTs,'#FABCKHBP2Tmp';
	

	DELETE a
			FROM #FABCKHBP2Tmp a 
			WHERE EXISTS(SELECT 1 FROM dmts b 
								WHERE a.so_the_ts = b.so_the_ts 
										AND ngay_giam IS NOT NULL 
										AND ngay_giam <= @_Ngay1)
	
	IF @Thoi_kh_ck = '0'
		DELETE a
			FROM #FABCKHBP2Tmp a 
			WHERE EXISTS(SELECT 1 FROM dmts b 
								WHERE a.so_the_ts = b.so_the_ts 
										AND ngay_kh1 IS NOT NULL 
										AND ngay_kh1 <= @_Ngay1)

	IF @ma_bpts NOT LIKE ''
		DELETE a
				FROM #FABCKHBP2Tmp a 		
				WHERE ma_bpts != @ma_bpts
				
	--select * from #FABCKHBP2Tmp
	--Nhóm lại theo so_the_ts
	--Thêm các thông tin khác cho mỗi dòng
	SELECT 	a.so_the_ts,
			MAX(ISNULL(c.ngay_kh, b.ngay_kh0)) as ngay_kh0,
			MAX(ISNULL(c.so_ky, b.so_ky_kh)) as so_ky_kh,
			a.ma_bpts, MAX(a.ma_nv) as ma_nv,
			MAX(CASE WHEN b.kieu_kh = '1' THEN c.gt_kh_ky ELSE 0 END) as gt_kh_1_ky,
			SUM(ISNULL(a.nguyen_gia1,0)) AS nguyen_gia,SUM(ISNULL(a.gt_kh_ky,0)) AS gt_kh_ky,
			SUM(ISNULL(a.gt_da_kh1,0)) AS gt_da_kh,SUM(ISNULL(a.gt_cl1,0)) AS gt_cl
		INTO #FABCKHBP2
	FROM #FABCKHBP2Tmp A LEFT JOIN dmts B ON A.so_the_ts = B.so_the_ts
					LEFT JOIN ctdmts c ON A.so_the_ts = c.so_the_ts AND a.id = c.id
	GROUP BY a.so_the_ts, a.ma_bpts
	ORDER BY a.so_the_ts, a.ma_bpts, MAX(b.loai_ts), MAX(a.ma_nv) ; --CASE WHEN @Kieu_xem = 1 THEN b.ma_bpts ELSE a.ma_bpts END
	
	SELECT so_the_ts, SUM(nguyen_gia) as nguyen_gia, SUM(gt_kh_ky) as gt_kh_ky,
					SUM(gt_da_kh) as gt_da_kh
				INTO #Total
				FROM #FABCKHBP2
				GROUP BY so_the_ts
				
	IF @Het_kh_ck = '0'
			DELETE #FABCKHBP2 WHERE so_the_ts IN (SELECT so_the_ts FROM #Total WHERE nguyen_gia = gt_da_kh AND gt_kh_ky = 0)
			
	IF @ma_bpts NOT LIKE ''
	BEGIN	
		DELETE #FABCKHBP2 WHERE ma_bpts != @Ma_bpts	
	END
	
	DECLARE @gt_cl udt_tien
	
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.so_the_ts ORDER BY a.so_the_ts, a.ma_bpts,b.loai_ts,a.so_the_ts, a.ma_nv) as stt, a.*
			FROM #FABCKHBP2 a LEFT JOIN dmts b ON a.so_the_ts = b.so_the_ts
	)
	UPDATE a SET nguyen_gia = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) ELSE 0 END,
				@gt_cl = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) - ISNULL(a.gt_da_kh, 0) ELSE ISNULL(@gt_cl, 0) - ISNULL(a.gt_kh_ky, 0) END,
				gt_cl = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) - ISNULL(a.gt_da_kh, 0) ELSE ISNULL(@gt_cl, 0) END
		FROM CTE a LEFT JOIN #Total b ON a.so_the_ts = b.so_the_ts
	
	
	SELECT ROW_NUMBER() OVER(ORDER BY a.ma_bpts,b.loai_ts,a.so_the_ts, a.ma_nv) as stt, 
			a.*, b.ten_ts, b.ten_ts2, b.nh_ts, c.ten_nh_ts, c.ten_nh_ts2,
			b.kieu_kh as kieu_kh, b.loai_ts,
			tk_ts,tk_kh, tk_cp, ma_phi, ma_bpht, ma_vv, nh_ts1,
			nh_ts2, nh_ts3, ma_dvcs
	FROM #FABCKHBP2 a LEFT JOIN dmts b ON a.so_the_ts = b.so_the_ts
				LEFT JOIN dmnhomts c ON b.nh_ts = c.nh_ts
	ORDER BY a.ma_bpts,b.loai_ts,a.so_the_ts, a.ma_nv
END

