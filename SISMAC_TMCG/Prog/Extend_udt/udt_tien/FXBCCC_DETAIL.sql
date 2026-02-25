IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FXBCCC_DETAIL' AND type = 'P')
 DROP PROCEDURE [FXBCCC_DETAIL]

GO

--EXEC [FXBCKKCC] 2011,05,1,' 1=1';
--EXEC [FXBCCC] 2011,05,1,' 1=1'
--exec [FXBCCC_DETAIL]  2011,1,2,'CCGIATHANHANH01',' 1 = 1 '
CREATE PROC [dbo].[FXBCCC_DETAIL] 
	@nam udt_nam,
	@ky numeric(16, 2),
	@dau_cuoi udt_tien,
	@ma_cc udt_para_ma_dm,
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
	--Tạo cấu trúc bảng tạm để chứa dữ liệu
	SELECT 1 AS A
		INTO #FxBcCc_Detail
	FROM ctdmcc
	WHERE 1 = 0	
	SET @advance = @advance + ' AND ma_cc like ''' + @ma_cc + '''';
	print @advance
	EXEC [FXBCKKCC] @nam,@ky,@dau_cuoi,@advance,'#FxBcCc_Detail';
		
	SELECT *
	FROM #FxBcCc_Detail
END

