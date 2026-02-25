
/****** Object:  StoredProcedure [dbo].[INTDTB]    Script Date: 25/02/2025 09:43:29 ******/
DROP PROCEDURE [dbo].[INTDTB]
GO

/****** Object:  StoredProcedure [dbo].[INTDTB]    Script Date: 25/02/2025 09:43:29 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[INTDTB]
    @StartDate VARCHAR(8),
    @EndDate VARCHAR(8)

AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL SNAPSHOT;


    -- Tạo bảng tạm từ các view
    SELECT * INTO #PHTMP FROM v_PH85;
    SELECT *, 
           time_display AS han_display, 
           time_display AS number_remain, 
           ngay_ct AS ngay_ban ,
		   stt_dong as color_tag
    INTO #CTTMP  
    FROM v_CT85;



    -- Lấy ngày hiện tại
    DECLARE @CurrentDate DATE = GETDATE();  

    -- Cập nhật thông tin hạn trưng bày và số ngày còn lại
    UPDATE #CTTMP
    SET han_display = time_display - DATEDIFF(DAY, ngay_ct, @CurrentDate),
        number_remain =  DATEDIFF(DAY, ngay_ct, @CurrentDate) - time_display 
	

	UPDATE a
	SET a.ngay_ban = CASE 
						WHEN b.ngay_ct IS NULL THEN NULL 
						ELSE b.ngay_ct 
					 END
	FROM #CTTMP a
	LEFT JOIN ct81 b ON a.ma_lo = b.ma_lo AND a.ma_vt = b.ma_vt
	WHERE b.ngay_ct IS NULL OR b.ngay_ct BETWEEN @StartDate AND @EndDate;
	 

    -- Cập nhật thêm số tương ứng với màu sắc
    UPDATE #CTTMP
    SET color_tag = CASE
                        WHEN han_display > 5 THEN 1 
                        WHEN han_display <= 5  THEN 2  
                        WHEN number_remain >= 0 THEN 3                  
                     END;

	UPDATE cttmp 
	SET cttmp.color_tag = 4
	FROM #CTTMP AS cttmp
	LEFT JOIN ct81 AS ct81
		ON cttmp.ma_lo = ct81.ma_lo
		AND cttmp.ma_vt = ct81.ma_vt  
	WHERE EXISTS (
		SELECT 1
		FROM #CTTMP 
		WHERE #CTTMP.ma_lo = ct81.ma_lo  
		AND #CTTMP.ma_vt = ct81.ma_vt  
	)

	

    -- Thực hiện câu lệnh SQL động
    DECLARE @SQL NVARCHAR(MAX);
    SET @SQL = 'SELECT 
				ROW_NUMBER() OVER (ORDER BY ngay_ct) AS stt,
                ma_vt, 
                ten_vt,
                ma_lo,
                so_luong, 
				time_display,
                han_display, 
                number_remain, 
                ngay_ban,
                color_tag
            FROM #CTTMP 
            WHERE ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + ''';';

 
    EXEC sp_executesql @SQL; 
	 --- exec   [INTDTB]  '20250101' ,'20251231'
    -- Xóa bảng tạm
    DROP TABLE #PHTMP;
    DROP TABLE #CTTMP;
END



GO


