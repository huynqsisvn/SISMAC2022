IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FXBCKHBP2' AND type = 'P')
 DROP PROCEDURE [FXBCKHBP2]

GO
--select 1 as a into #tmp
--EXEC [FXBCKHBP2TS] 2011,1,7,' 1= 1','#tmp';
--select *
--from #tmp
--SELECT * FROM dmplts WHERE MA_LOAI LIKE 'L02'
--EXEC [FXBCKHBP2] 2012,6,6,' 1 = 1  and ma_dvcs like ''TSCD%'''
CREATE PROC [dbo].[FXBCKHBP2] 
	@Nam udt_nam,
	@ky1 int,
	@ky2 int,
	@ma_bpcc udt_para_ma_dm,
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
	
	--select 0 as a Into #Ts_Bp
	--IF @ma_bpcc NOT LIKE ''
	--BEGIN		
	--	EXEC [GetDstsofBp] @nam, @ky2, @ma_bpcc, '#Ts_Bp'
	--	SET @cKeyKhTs = @cKeyKhTs + ' AND (ma_cc in (SELECT ma_cc from #Ts_Bp))'
	--END
	--Tạo cấu trúc bảng tạm để chứa dữ liệu
	SELECT 1 AS A
		INTO #FXBCKHBP2Tmp
	FROM ctdmcc
	WHERE 1 = 0	
	
	EXEC [FXBCKHCC3] @nam,@ky1,@ky2,@cKeyKhTs,'#FXBCKHBP2Tmp';

	DELETE a
			FROM #FXBCKHBP2Tmp a 
			WHERE EXISTS(SELECT 1 FROM dmcc b 
								WHERE a.ma_cc_me = b.ma_cc_me)
					AND ((a.ngay_giam IS NOT NULL 
					AND a.ngay_giam <= @_Ngay1)
					OR ( a.ngay_hong IS NOT NULL 
					AND a.ngay_hong <= @_Ngay1))
	
	IF @Thoi_kh_ck = '0'
		DELETE a
			FROM #FXBCKHBP2Tmp a 
			WHERE EXISTS(SELECT 1 FROM dmcc b 
								WHERE a.ma_cc_me = b.ma_cc_me )
					AND a.ngay_kh1 IS NOT NULL 
					AND a.ngay_kh1 <= @_Ngay1

	IF @ma_bpcc NOT LIKE ''
		DELETE a
				FROM #FXBCKHBP2Tmp a 		
				WHERE ma_bpcc != @ma_bpcc

				
	--select * from #FXBCKHBP2Tmp
	--Nhóm lại theo ma_cc
	--Thêm các thông tin khác cho mỗi dòng
	SELECT 	a.ma_cc_me, a.ma_cc,
			MAX(ISNULL(c.ngay_kh, b.ngay_kh0)) as ngay_kh0,
			MAX(ISNULL(c.so_ky, b.so_ky_kh)) as so_ky_kh,
			a.ma_bpcc, 
			MAX(c.gt_kh_ky) as gt_kh_1_ky,
			SUM(ISNULL(a.nguyen_gia1,0)) AS nguyen_gia,SUM(ISNULL(a.gt_kh_ky,0)) AS gt_kh_ky,
			SUM(ISNULL(a.gt_da_kh1,0)) AS gt_da_kh,SUM(ISNULL(a.gt_cl1,0)) AS gt_cl
		INTO #FXBCKHBP2
	FROM #FXBCKHBP2Tmp A LEFT JOIN dmcc B ON a.ma_cc_me = b.ma_cc_me
					LEFT JOIN ctdmcc c ON a.ma_cc = c.ma_cc --AND a.id = c.id
	GROUP BY a.ma_cc_me, a.ma_cc, a.ma_bpcc
	ORDER BY a.ma_cc_me, a.ma_cc, a.ma_bpcc, MAX(b.loai_cc) ; --CASE WHEN @Kieu_xem = 1 THEN b.ma_bpcc ELSE a.ma_bpcc END
	
	SELECT ma_cc, SUM(nguyen_gia) as nguyen_gia, SUM(gt_kh_ky) as gt_kh_ky,
					SUM(gt_da_kh) as gt_da_kh
				INTO #Total
				FROM #FXBCKHBP2
				GROUP BY ma_cc
				
	IF @Het_kh_ck = '0'
			DELETE #FXBCKHBP2 WHERE ma_cc IN (SELECT ma_cc FROM #Total WHERE nguyen_gia = gt_da_kh AND gt_kh_ky = 0)
			
	IF @ma_bpcc NOT LIKE ''
	BEGIN	
		DELETE #FXBCKHBP2 WHERE ma_bpcc != @ma_bpcc	
	END
	
	DECLARE @gt_cl udt_tien
		
	
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.ma_cc ORDER BY a.ma_cc, a.ma_bpcc,b.loai_cc,a.ma_cc) as stt, a.*
			FROM #FXBCKHBP2 a LEFT JOIN dmcc b ON a.ma_cc_me = b.ma_cc_me
	)
	UPDATE a SET nguyen_gia = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) ELSE 0 END,
				@gt_cl = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) - ISNULL(a.gt_da_kh, 0) ELSE ISNULL(@gt_cl, 0) - ISNULL(a.gt_kh_ky, 0) END,
				gt_cl = CASE WHEN a.stt = 1 THEN ISNULL(b.nguyen_gia, 0) - ISNULL(a.gt_da_kh, 0) ELSE ISNULL(@gt_cl, 0) END
		FROM CTE a LEFT JOIN #Total b ON a.ma_cc = b.ma_cc
	
	
	SELECT ROW_NUMBER() OVER(ORDER BY a.ma_bpcc,b.loai_cc,a.ma_cc) as stt, 
			a.*, b.ten_cc, b.ten_cc2, b.nh_cc, c.ten_nh_cc, c.ten_nh_cc2,
			b.kieu_kh as kieu_kh, b.loai_cc,
			b.tk_cc, b.tk_kh, d.tk_cp, b.ma_phi, d.ma_bpht, d.ma_vv, 
			d.sl_cc,
			b.nh_cc1, b.nh_cc2, b.nh_cc3, b.ma_dvcs
	FROM #FXBCKHBP2 a LEFT JOIN dmcc b ON a.ma_cc_me = b.ma_cc_me
				LEFT JOIN dmnhomcc c ON b.nh_cc = c.nh_cc
				LEFT JOIN ctdmcc d ON a.ma_cc = d.ma_cc
	ORDER BY a.ma_bpcc,b.loai_cc,a.ma_cc
END

