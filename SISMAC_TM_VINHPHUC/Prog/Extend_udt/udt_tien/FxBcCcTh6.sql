IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxBcCcTh6' AND type = 'P')
 DROP PROCEDURE [FxBcCcTh6]

GO
--exec [FxBcCcTh6] 2012,9,1,'1=1'
--select * from dmccct
CREATE PROCEDURE [dbo].[FxBcCcTh6](
       @nNam udt_nam,
      @nKy int,
      @cDau_cuoi int,
       @ma_bpcc udt_ma_bp,
      @cKey nvarchar(MAX)  )     
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN  
	DECLARE @cKeyKkCc nvarchar(MAX);
	SET @cKeyKkCc = @cKey;
	
	SELECT 1 AS A INTO #Cc_Bp
	
	IF @ma_bpcc NOT LIKE ''
	BEGIN		
		EXEC [GetDsccofBp] @nNam, @nKy, @ma_bpcc, '#Cc_Bp'
		SET @cKeyKkCc = @cKeyKkCc + ' AND (ma_cc in (SELECT ma_cc from #Cc_Bp))'
	END
	
	select 0 as a Into #FxBcCctmp

	EXEC [DBO].[FxBcKkCc] @nNam,@nKy,@cDau_cuoi,@cKeyKkCc,'#FxBcCctmp'
	
	SELECT ma_cc,
			SUM(NGia1) as ngia1,
			SUM(Gt_da_kh1) as gt_da_kh1,
			SUM(Gt_cl1) as gt_cl1
		INTO #FxBcCcTh6Tmp			
		FROM #FxBcCctmp 
		GROUP BY Ma_cc
	
	SELECT 0 as a INTO #FxBcCcTh6
	DECLARE @cmd nvarchar(MAX)
	SET @cmd =
			'SELECT *,
					(select udt_ma_nv from udt) as ma_nv,
					(select udt_gia from udt) as ngia1,
					(select udt_tien from udt) as gt_da_kh1,
					(select udt_tien from udt) as gt_cl1,
					isnull((select ma_cc from dmcc where 1=0),'''') as ftage,
					0 as ftag,
					identity(int,1,1) as stt
				INTO #FxBcCcTh6_tmp
				FROM dmcc
				WHERE ' +  @cKey + ' AND ma_cc in (SELECT ma_cc FROM #FxBcCcTh6Tmp)
				ORDER BY ma_cc;
				exec [CopyColumnFromTable] ''#FxBcCcTh6_tmp'',''#FxBcCcTh6'''
	print @cmd
	exec (@cmd)	
	
	UPDATE a 
		SET ngia1 = b.ngia1,
			gt_da_kh1 = b.gt_da_kh1,
			gt_cl1 = b.gt_cl1,
			ma_nv = '',
			ftage = b.ma_cc
		FROM #FxBcCcTh6 a, #FxBcCcTh6Tmp b
		WHERE a.ma_cc = b.ma_cc
	
	ALTER TABLE #FxBcCctmp ADD ten_cc nvarchar(128)
	ALTER TABLE #FxBcCctmp ADD ten_cc2 nvarchar(128)
	ALTER TABLE #FxBcCctmp ADD ftag int
	ALTER TABLE #FxBcCctmp ALTER COLUMN ma_nv varchar(50)
	
	--Update Group
	UPDATE #FxBcCctmp SET ftag = 1, stt = null
	UPDATE a
		SET ten_cc = '   ' + b.ten_nv,
			ten_cc2 = '   ' + b.ten_nv2,
			a.ma_nv = cast('   ' + a.ma_nv as varchar(MAX))
		FROM #FxBcCctmp a, dmnv b
		WHERE a.ma_nv = b.ma_nv
	
	INSERT INTO #FxBcCcTh6(stt,ma_cc,ma_nv,ngia1,gt_da_kh1,gt_cl1,ten_cc,ten_cc2,ftage,ftag) select stt,ma_nv,ma_nv,ngia1,gt_da_kh1,gt_cl1,ten_cc,ten_cc2,ma_cc,ftag from #FxBcCctmp		
	
	--lấy sum
	SELECT isnull((select ma_nv from #FxBcCctmp where 1=0),'') as ma_nv, 
			cast(N'Tổng:' as nvarchar(MAX)) as ten_nv, 
			cast('Total:' as nvarchar(MAX)) as ten_nv2,
			sum(ngia1) as ngia1, sum(gt_da_kh1) as gt_da_kh1, 
			sum(gt_cl1) as gt_cl1, 
			isnull((select ma_nv from #FxBcCctmp where 1=0),'') as ftage,
			cast(2 as int) as ftag
		INTO #tbSum
		FROM #FxBcCctmp		
		
	--Tạo bảng Sum chi tiết	
	SELECT ma_nv,ten_cc as ten_nv, ten_cc2 as ten_nv2 , 
			sum(ngia1) as ngia1,
			sum(gt_da_kh1) as gt_da_kh1, 
			sum(gt_cl1) as gt_cl1,
			isnull((select ma_nv from #FxBcCctmp where 1=0),'') as ftage,
			cast(2 as int) as ftag
		INTO #tbSum_tmp
		FROM #FxBcCctmp
		GROUP BY ma_nv,ten_cc,ten_cc2		
		
	--Nối 2 bảng sum
	INSERT INTO #tbSum SELECT * FROM #tbSum_tmp
	
	--Update ftage để tổng cộng luôn nằm về cuối bảng
	DECLARE @ma_cc_max udt_so_the_ts_cc
	SELECT @ma_cc_max = isnull(MAX(ma_cc),'') FROM #FxBcCcTh6
	
	UPDATE #tbSum
		SET ftage = @ma_cc_max
			
	--Thêm sum vào tbDetail	
	INSERT INTO	#FxBcCcTh6 (ten_cc,ten_cc2,ngia1,gt_da_kh1,gt_cl1,ftage,ftag)
		SELECT ten_nv,ten_nv2,ngia1,gt_da_kh1,gt_cl1,ftage,ftag FROM #tbSum ORDER BY ma_nv
		
	--Detail			
	select * from #FxBcCcTh6	
		order by ftage,ftag
	
END
--exec [FxBcCcTh6] 2012,2,2,'1=1'


--select * from dmpbcc