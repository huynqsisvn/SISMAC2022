IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOTD_Cal' AND type = 'P')
 DROP PROCEDURE [ZCCOTD_Cal]

GO

--select * from dmtd
--exec zccotd 'CT00104','%'
CREATE PROC [dbo].[ZCCOTD_Cal]
(
	@ma_vv udt_para_ma_dm
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	--Tính tổng tiền, thuế
	SELECT IDENTITY(INT,1,1) id, *
		INTO #tDmtd1
	FROM dmtd4
	WHERE (ma_vv LIKE @ma_vv OR @ma_vv LIKE '') AND ltrim(rtrim(cong_thuc)) NOT LIKE ''
	ORDER BY bac_dt DESC
	
	DECLARE @index int, @count int
	SELECT @index = 1, @count = COUNT(1)
	FROM #tDmtd1
	IF @count > 0
	BEGIN
		DECLARE @cach_tinh udt_cong_thuc
		DECLARE @tien udt_tien, @sl_td3 udt_tien
		DECLARE @ma_td4 udt_ma_td, @ma_vv_update udt_ma_vv
		
		WHILE @index <= @count
		BEGIN
			SELECT @cach_tinh = ' ' + ltrim(rtrim(cach_tinh)),
				@tien = 0,
				@sl_td3 = 0,
				@ma_td4 = ma_td4,
				@ma_vv_update = ma_vv
			FROM #tDmtd1
			WHERE id = @index
			
			SELECT *
				INTO #cach_tinh
			FROM dbo.split(@cach_tinh,'+')
			
			SELECT @sl_td3 = @sl_td3 + ISNULL(CASE WHEN b.items like '%-%' THEN -a.sl_td3 ELSE a.sl_td3 END , 0) ,
				@tien = @tien + ISNULL(CASE WHEN b.items like '%-%' THEN -a.tien ELSE a.tien END , 0)
			FROM dmtd4 a INNER JOIN #cach_tinh b ON ltrim(rtrim(b.items)) = ltrim(rtrim(a.ma_td4)) AND (ma_vv LIKE @ma_vv OR @ma_vv LIKE '')/* AND ma_dvcs LIKE @ma_dvcs*/
			
			UPDATE dmtd4
			SET sl_td3 = @sl_td3,
				tien = @tien
			WHERE ma_vv = @ma_vv_update and ma_td4 = @ma_td4
			
			drop table #cach_tinh
			SET @index = @index + 1
		END
	END
END

