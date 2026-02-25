IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GetSdkh13' AND type = 'P')
 DROP PROCEDURE [GetSdkh13]

GO
 CREATE PROCEDURE [dbo].[GetSdkh13] 
	@ma_kh as udt_para_ma_dm,
	@tk as udt_para_ma_dm = ''
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT 

    DECLARE @Du13 AS udt_tien
	SELECT @Du13 = SUM(Du13) 
	FROM cdkh13
	WHERE ma_kh = @ma_kh
	
	SET @Du13 = ISNULL(@Du13, 0)
	SELECT @Du13 AS du13
END

