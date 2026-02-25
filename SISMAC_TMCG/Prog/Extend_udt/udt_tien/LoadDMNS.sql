IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'LoadDMNS' AND type = 'P')
 DROP PROCEDURE [LoadDMNS]

GO


 CREATE PROCEDURE [dbo].[LoadDMNS](
@ma_ns udt_para_ma_dm,
@is_insert int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN	

	SELECT *
		INTO #dmns
	FROM v_dmns
	WHERE ma_ns LIKE @ma_ns
	
	IF(@is_insert = 1)
	BEGIN
		DECLARE @idstt_rec INT
		SET @idstt_rec = 1
		
		DECLARE @M_ws_id udt_para_ma_dm
		declare @len as int
		
		SELECT @M_ws_id = rtrim(ltrim(value))
		FROM options
		WHERE name LIKE 'M_WS_ID'
		
		IF(SELECT COUNT(1) FROM dmns)>0
		BEGIN
			SELECT @idstt_rec = MAX(SUBSTRING(stt_rec,LEN(stt_rec)-6,7))
			FROM dmns
			SET @idstt_rec = @idstt_rec + 1;
		END
		
		set @len = (select length from syscolumns where id = object_id('dmns') and name = 'stt_rec')
		
		IF(SELECT COUNT(1) FROM #dmns)=0
		BEGIN
			INSERT INTO dmns(stt_rec,dt_cu_tru,hdld3thang,uq_qt_ck,khu_kt_ck,thue_ck,giam_tru,[status])
			VALUES(@M_ws_id + 'NS1'+ replace(str(@idstt_rec, @len -4), ' ', '0'),1,0,0, 0,1,1,1)
			
			INSERT INTO #dmns(stt_rec,dt_cu_tru,hdld3thang,uq_qt_ck,khu_kt_ck,thue_ck,giam_tru,[status])
			VALUES(@M_ws_id + 'NS1'+ replace(str(@idstt_rec, @len -4), ' ', '0'),1,0,0,0,1,1,1)
		END
		ELSE
		BEGIN
			UPDATE #dmns
			SET stt_rec = @M_ws_id + 'NS1'+ replace(str(@idstt_rec, @len -4), ' ', '0')
			
			INSERT INTO dmns(stt_rec,dt_cu_tru,hdld3thang,uq_qt_ck,khu_kt_ck,thue_ck,giam_tru,[status])
			VALUES(@M_ws_id + 'NS1'+ replace(str(@idstt_rec, @len -4), ' ', '0'),1,0,0,0,1,1,1)
			--DECLARE @FieldsOut VARCHAR(4000)
			--EXEC [GetMergeFields] '#dmns','dmns',@FieldsOut OUTPUT
			
			--EXEC ('INSERT INTO dmns ( ' + @FieldsOut + ')
			--			SELECT ' + @FieldsOut + '
			--			FROM #dmns')	
		END
	END

	SELECT *
	FROM #dmns;
	--ppap
	SELECT *
	FROM v_ctnpt
	WHERE ma_ns LIKE @ma_ns
						
	SELECT *
		INTO #ctgtk
	FROM v_ctgtk
	WHERE ma_ns LIKE @ma_ns
	
	SELECT *
		INTO #dmgt
	FROM dmgt where status = 1
	
	--Tạo bảng xoay
	IF(SELECT COUNT(1) FROM #ctgtk) =0
	BEGIN
		INSERT INTO #ctgtk(ma_ns,ma_gt,luong_thang_nt,luong_thang,luong_nt,luong,tien_gt,tien_gt_nt)
			SELECT @ma_ns,ma_gt,0,0,0,0,0,0
			FROM #dmgt
	END
	ELSE IF(SELECT COUNT(1) FROM #ctgtk) != (SELECT COUNT(1) FROM #dmgt)
	BEGIN
		SELECT DISTINCT IDENTITY(int,1,1) as Id, key_gt 
			INTO #lstKey
		FROM #ctgtk
		
		DECLARE @id INT, @count INT
		DECLARE @stt_rec udt_para_ma_dm,@key_gt VARCHAR(50),
				@ma_dvcs udt_para_ma_dm,@dien_giai udt_ten_dien_giai,
				@ngay_hl1 udt_ngay_ct,@ngay_hl2 udt_ngay_ct,
				@luong_nt udt_tien_nt,@luong udt_tien,
				@luong_thang_nt udt_tien_nt,@luong_thang udt_tien
				
		SELECT @count=COUNT(1)
		FROM #lstKey
		
		SET @id = 1
		WHILE @id <= @count
		BEGIN
			SELECT @key_gt = key_gt
			FROM #lstKey
			
			SELECT *
				INTO #ctgtk_key_gt
			FROM #ctgtk
			WHERE key_gt like @key_gt
			
			SELECT @stt_rec = stt_rec,
					@ma_dvcs = ma_dvcs,
					@ngay_hl1 = ngay_hl1,
					@ngay_hl2 = ngay_hl2,
					@dien_giai = dien_giai,
					@luong_nt = luong_nt,
					@luong = luong,
					@luong_thang_nt = luong_thang_nt,
					@luong_thang = luong_thang
			FROM #ctgtk
			
			INSERT INTO #ctgtk(stt_rec,key_gt,ma_dvcs,ma_ns,ngay_hl1,ngay_hl2,ma_gt,dien_giai,luong_nt,luong,tien_gt,tien_gt_nt,luong_thang_nt,luong_thang)
			SELECT @stt_rec,@key_gt,@ma_dvcs,@ma_ns,@ngay_hl1,@ngay_hl2,A.ma_gt,@dien_giai,@luong_nt,@luong,0,0,@luong_thang_nt,@luong_thang
			FROM #dmgt A
			WHERE ma_gt NOT IN ( SELECT ma_gt FROM #ctgtk_key_gt)
			
			DROP TABLE #ctgtk_key_gt
			
			SET @id = @id + 1;
		END		
	END
	
	SELECT A.*
		INTO #ctgtkOrder
	FROM #ctgtk A inner join #dmgt B on A.ma_gt = B.ma_gt
	ORDER BY B.f3_order
	
	SELECT *
	FROM #ctgtkOrder
	
	DECLARE @ColumnsGenerate NVARCHAR(MAX)
	SELECT 1 as A
	INTO #Pivot
	
	IF(SELECT TOP 1 value FROM options WHERE name like 'M_THUE_TNCN_NT') = 1
		exec [CreatePivotTable] '#ctgtkOrder','#Pivot','ma_gt','tien_gt;tien_gt_nt','a_;b_',@ColumnsGenerate OUTPUT
	ELSE
		exec [CreatePivotTable] '#ctgtkOrder','#Pivot','ma_gt','tien_gt','a_',@ColumnsGenerate OUTPUT
	
	SELECT @ColumnsGenerate
	
	SELECT *
	FROM #Pivot
	
	SELECT *
	FROM #dmgt
END

