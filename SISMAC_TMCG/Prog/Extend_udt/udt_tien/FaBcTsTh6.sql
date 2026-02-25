IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaBcTsTh6' AND type = 'P')
 DROP PROCEDURE [FaBcTsTh6]

GO
--exec [FaBcTsTh6] 2012,11,2, '','1=1'
--select * from dmplts
CREATE PROCEDURE [dbo].[FaBcTsTh6](  
       @nNam udt_nam,
      @nKy int,
      @cDau_cuoi int,
       @ma_bpts udt_para_ma_dm,
      @cKey nvarchar(MAX)  )     
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN  
	DECLARE @cKeyKkTs nvarchar(MAX);
	SET @cKeyKkTs = @cKey;
	
	SELECT 1 AS A INTO #Ts_Bp WHERE 1 = 0
	EXEC [GetDstsofBp] @nNam, @nKy, @ma_bpts, '#Ts_Bp',@cDau_cuoi
	IF @ma_bpts NOT LIKE ''
	BEGIN		
		
		SET @cKeyKkTs = @cKeyKkTs + ' AND (so_the_ts in (SELECT so_the_ts from #Ts_Bp))'
	END
	select 0 as a Into #FaBcTstmp

	EXEC [DBO].[FaBcKkTs] @nNam,@nKy,@cDau_cuoi,@cKeyKkTs,'#FaBcTstmp'

	SELECT so_the_ts,
			SUM(NGia1) as ngia1,
			SUM(Gt_da_kh1) as gt_da_kh1,
			SUM(Gt_cl1) as gt_cl1
		INTO #FaBcTsTh6Tmp			
		FROM #FaBcTstmp 
		GROUP BY So_the_ts

	SELECT 0 as a INTO #FaBcTsTh6
	DECLARE @cmd nvarchar(MAX)
	SET @cmd =
			'SELECT *,
					(select udt_ma_nv from udt) as ma_nv,
					(select udt_tien from udt) as ngia1,
					(select udt_tien from udt) as gt_da_kh1,
					(select udt_tien from udt) as gt_cl1,
					isnull((select so_the_ts from dmts where 1=0),NULL) as ftage,
					loai_ts as loai_ts_order,
					ngay_mua as ngay_mua_order,
					CAST(0 AS INT) as ftag,
					identity(int,1,1) as stt
				INTO #FaBcTsTh6_tmp
				FROM dmts
				WHERE ' +  @cKey + ' AND so_the_ts in (SELECT so_the_ts FROM #FaBcTsTh6Tmp)
				ORDER BY loai_ts, ngay_mua,so_the_ts;
				exec [CopyColumnFromTable] ''#FaBcTsTh6_tmp'',''#FaBcTsTh6'''
	print @cmd
	exec (@cmd)	
	IF (select count(1) from #Ts_Bp) > 0
	BEGIN
		UPDATE #FaBcTsTh6
		SET ma_bpts = #Ts_Bp.ma_bpts
		FROM #FaBcTsTh6 INNER JOIN #Ts_Bp ON #FaBcTsTh6.so_the_ts = #Ts_Bp.so_the_ts
	END
	UPDATE a 
		SET ngia1 = b.ngia1,
			gt_da_kh1 = b.gt_da_kh1,
			gt_cl1 = b.gt_cl1,
			ma_nv = '',
			ftage = b.so_the_ts
		FROM #FaBcTsTh6 a, #FaBcTsTh6Tmp b
		WHERE a.so_the_ts = b.so_the_ts
		
print '======== add col'	
	exec [AddColumn] '#FaBcTstmp','ten_ts','udt_ten_dien_giai'
	exec [AddColumn] '#FaBcTstmp','ten_ts2','udt_ten_dien_giai'
	exec [AlterColumn] '#FaBcTstmp','ma_nv','udt_para_ma_dm'
	ALTER TABLE #FaBcTstmp ADD ftag int
	--ALTER TABLE #FaBcTstmp ADD ten_ts udt_ten_dien_giai
	--ALTER TABLE #FaBcTstmp ADD ten_ts2 udt_ten_dien_giai
	--ALTER TABLE #FaBcTstmp ALTER COLUMN ma_nv udt_para_ma_dm

	--Update Group
	UPDATE #FaBcTstmp SET ftag = 1, stt = null
	UPDATE a
		SET ten_ts = '   ' + b.ten_nv,
			ten_ts2 = '   ' + b.ten_nv2,
			a.ma_nv = cast('   ' + a.ma_nv as varchar(max))
		FROM #FaBcTstmp a, dmnv b
		WHERE a.ma_nv = b.ma_nv

	INSERT INTO #FaBcTsTh6(stt,so_the_ts,ma_nv,ngia1,gt_da_kh1,gt_cl1,ten_ts,ten_ts2,ftage,ftag,ngay_mua,loai_ts_order,ngay_mua_order) 
	select a.stt,a.ma_nv,a.ma_nv,a.ngia1,a.gt_da_kh1,a.gt_cl1,a.ten_ts,a.ten_ts2,a.so_the_ts,a.ftag,a.ngay_tg,b.loai_ts_order,b.ngay_mua_order
	from #FaBcTstmp a	INNER JOIN #FaBcTsTh6 b ON a.so_the_ts = b.so_the_ts
	WHERE a.so_the_ts in (SELECT so_the_ts
                   FROM #FaBcTstmp
                   GROUP BY so_the_ts
                   HAVING COUNT(so_the_ts) > 1
                  );

	--lấy sum
	--SELECT isnull((select ma_nv from #FaBcTstmp where 1=0),'') as ma_nv, 
	--		cast(N'Tổng:' as nvarchar(max)) as ten_nv, 
	--		cast('Total:' as nvarchar(max)) as ten_nv2,
	--		sum(ngia1) as ngia1, sum(gt_da_kh1) as gt_da_kh1, 
	--		sum(gt_cl1) as gt_cl1, 
	--		isnull((select ma_nv from #FaBcTstmp where 1=0),NULL) as ftage,
	--		cast(2 as int) as ftag
	--	INTO #tbSum
	--	FROM #FaBcTstmp		
		
	--Tạo bảng Sum chi tiết	
	--SELECT ma_nv,ten_ts as ten_nv, ten_ts2 as ten_nv2 , 
	--		sum(ngia1) as ngia1,
	--		sum(gt_da_kh1) as gt_da_kh1, 
	--		sum(gt_cl1) as gt_cl1,
	--		isnull((select ma_nv from #FaBcTstmp where 1=0),'') as ftage,
	--		cast(2 as int) as ftag
	--	INTO #tbSum_tmp
	--	FROM #FaBcTstmp
	--	GROUP BY ma_nv,ten_ts,ten_ts2		
		
	--Nối 2 bảng sum
	--INSERT INTO #tbSum SELECT * FROM #tbSum_tmp
	
	--Update ftage để tổng cộng luôn nằm về cuối bản
	--DECLARE @so_the_ts_max udt_so_the_ts_cc
	--SELECT @so_the_ts_max = MAX(so_the_ts) FROM #FaBcTsTh6
	
	--UPDATE #tbSum
	--	SET ftage = @so_the_ts_max
			
	--Thêm sum vào tbDetail	
	--INSERT INTO	#FaBcTsTh6 (ten_ts,ten_ts2,ngia1,gt_da_kh1,gt_cl1,ftage,ftag)
	--	SELECT ten_nv,ten_nv2,ngia1,gt_da_kh1,gt_cl1,ftage,ftag FROM #tbSum ORDER BY ma_nv

	--Detail			
	select *,CASE WHEN nam_sx = 0 THEN NULL ELSE nam_sx END AS nam_sx0 from #FaBcTsTh6	
		order by loai_ts_order,ngay_mua_order,ftage,ftag
	
END
--exec [FaBcTsTh6] 2014,8,12,'%','1=1'





