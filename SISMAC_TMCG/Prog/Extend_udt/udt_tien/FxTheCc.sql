IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxTheCc' AND type = 'P')
 DROP PROCEDURE [FxTheCc]

GO
 CREATE PROCEDURE [dbo].[FxTheCc] (
 @nNam udt_nam,
 @ma_bpcc udt_para_ma_dm,
@cKey nvarchar(MAX))
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
Declare @Ngay1 udt_ngay_ct,
@Ngay2 udt_ngay_ct,
@sSql NVARCHAR(MAX)
 
set @Ngay1 = dbo.GetBOP(@nNam, 12)
set @Ngay2 = dbo.GetEOP(@nNam, 12)

--Xet dieu kien loc

select 0 as a Into #DkLoc
SET @sSql='SELECT ma_cc_me into #DkLoc0 from dmcc '+
'WHERE '+ @cKey+' and ngay_Mua <= @ngay2  ; ' +
'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
'Drop table #DkLoc0'
EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000),@Ngay1 udt_ngay_ct,@Ngay2 udt_ngay_ct',
@cKey=@cKey,@Ngay1=@Ngay1,@Ngay2=@Ngay2

SELECT  cast( 0 as bit) as tag, a.*,b.sl_cc, b.ma_cc,CASE WHEN b.ngay_giam IS NOT NULL THEN b.ngay_giam ELSE b.ngay_hong END as ngay_giam1,b.ma_giam_cc as ma_giam_cc1,(select udt_tien from udt) as ngia1,
					(select udt_tien from udt) as gt_cl0,
					(select udt_tien from udt) as gt_da_kh1
INTO #FxTheCC
FROM dbo.v_dmcc0 a INNER JOIN ctdmcc b ON a.ma_cc_me = b.ma_cc_me
WHERE a.ma_cc_me IN (SELECT ma_cc_me FROM #DkLoc)

select 0 as a Into #FxBcCctmp

EXEC [DBO].[FxBcKkCc] @nNam,12,2,@cKey,'#FxBcCctmp',1,@ma_bpcc

	--DELETE #FaTheTs WHERE NOT EXISTS(SELECT 1 FROM #FaBcTstmp WHERE  #FaBcTstmp.so_the_ts = #FaTheTs.so_the_ts)
	SELECT SUM(b.ngia1) as ngia1,			
			SUM(b.gt_da_kh0) as gt_da_kh0,
			SUM(b.gt_cl0) as gt_cl0,
			 SUM(b.gt_da_kh1) as gt_da_kh1,
			 ma_cc,
			 MAX(b.ma_bpcc) ma_bpcc
			 INTO #sum
	FROM #FxBcCctmp b
	GROUP BY ma_cc

	UPDATE a 
		SET ngia1 = b.ngia1,			
			gt_da_kh0 = b.gt_da_kh0,
			gt_cl0 = b.gt_cl0,
			gt_da_kh1 = b.gt_da_kh1,
			ma_bpcc = b.ma_bpcc
		FROM #FxTheCC a, #sum b
		WHERE a.ma_cc = b.ma_cc
		
SELECT ROW_NUMBER() OVER(ORDER BY a.ma_cc_me,a.ma_cc) as stt,a.* ,
	b.ten_tg_ts as ten_tang,b.ten_tg_ts2 as ten_tang2,
	c.ten_tg_ts as ten_giam,c.ten_tg_ts2 as ten_giam2
FROM #FxTheCC a LEFT JOIN dmtgts b ON a.ma_tg_cc = b.ma_tg_ts
	LEFT JOIN dmtgts c ON a.ma_giam_cc1 = c.ma_tg_ts
order by a.ma_cc_me,a.ma_cc;

END

--exec FaTheTs 2012,10,'1=1'
--select * from dmts
--select * from v_dmts



