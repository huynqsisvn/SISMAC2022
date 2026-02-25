IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaTheTs' AND type = 'P')
 DROP PROCEDURE [FaTheTs]

GO
 CREATE PROCEDURE [dbo].[FaTheTs] (
 @nNam udt_nam,
 @ma_bpts udt_para_ma_dm,
@cKey nvarchar(MAX))
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	SELECT 1 AS A INTO #Ts_Bp where 1 = 0
	
	DECLARE @cKeyKkTs nvarchar(MAX);
	SET @cKeyKkTs = @cKey;
	
	DECLARE @nKy int
	SET @nKy = 12
	EXEC [GetDstsofBp] @nNam, @nKy, @ma_bpts, '#Ts_Bp',2
	IF @ma_bpts NOT LIKE ''
	BEGIN		
		
		SET @cKey = @cKey + ' AND (so_the_ts in (SELECT so_the_ts from #Ts_Bp))'
		
		SET @cKeyKkTs = @cKeyKkTs + ' AND (so_the_ts in (SELECT so_the_ts from #Ts_Bp))'
	END

Declare @Ngay1 udt_ngay_ct,
@Ngay2 udt_ngay_ct,
@sSql NVARCHAR(MAX)
 
set @Ngay1 = dbo.GetBOP(@nNam, @nKy)
set @Ngay2 = dbo.GetEOP(@nNam, @nKy)

--Xet dieu kien loc

select 0 as a Into #DkLoc
SET @sSql='SELECT So_the_ts into #DkLoc0 from DmTs '+
'WHERE '+ @cKey+' and ngay_Mua <= @ngay2  ; ' +
'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
'Drop table #DkLoc0'
EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000),@Ngay1 udt_ngay_ct,@Ngay2 udt_ngay_ct',
@cKey=@cKey,@Ngay1=@Ngay1,@Ngay2=@Ngay2

SELECT  cast( 0 as bit) as tag, *,(select udt_tien from udt) as ngia1,
					(select udt_tien from udt) as gt_cl0,
					(select udt_tien from udt) as gt_da_kh1
INTO #FaTheTs
FROM dbo.v_dmts 
WHERE So_the_ts IN (SELECT So_the_ts FROM #DkLoc)

select 0 as a Into #FaBcTstmp

EXEC [DBO].[FaBcKkTs] @nNam,@nKy,2,@cKeyKkTs,'#FaBcTstmp',1

IF (select count(1) from #Ts_Bp) > 0
	BEGIN
		UPDATE #FaTheTs
		SET ma_bpts = #Ts_Bp.ma_bpts
		FROM #FaTheTs INNER JOIN #Ts_Bp ON #FaTheTs.so_the_ts = #Ts_Bp.so_the_ts
	END
	--DELETE #FaTheTs WHERE NOT EXISTS(SELECT 1 FROM #FaBcTstmp WHERE  #FaBcTstmp.so_the_ts = #FaTheTs.so_the_ts)
	SELECT SUM(b.ngia1) as ngia1,			
			SUM(b.gt_da_kh0) as gt_da_kh0,
			SUM(b.gt_cl0) as gt_cl0,
			 SUM(b.gt_da_kh1) as gt_da_kh1,
			 so_the_ts
			 INTO #sum
	FROM #FaBcTstmp b
	GROUP BY so_the_ts

	UPDATE a 
		SET ngia1 = b.ngia1,			
			gt_da_kh0 = b.gt_da_kh0,
			gt_cl0 = b.gt_cl0,
			gt_da_kh1 = b.gt_da_kh1
		FROM #FaTheTs a, #sum b
		WHERE a.so_the_ts = b.so_the_ts
SELECT ROW_NUMBER() OVER(ORDER BY so_the_ts) as stt,* FROM #FaTheTs order by so_the_ts;

END

--exec FaTheTs 2012,10,'1=1'
--select * from dmts
--select * from v_dmts



