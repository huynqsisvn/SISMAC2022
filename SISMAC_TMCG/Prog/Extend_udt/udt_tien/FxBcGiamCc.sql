IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxBcGiamCc' AND type = 'P')
 DROP PROCEDURE [FxBcGiamCc]

GO
--exec [FxBcGiamcc] 2014,7,12,'1=1','',0
CREATE PROCEDURE [dbo].[FxBcGiamCc](
      @nNam udt_nam,
      @nKy1 int,
      @nKy2 int,
      @cKey nvarchar(MAX),
      @cOutTable varchar(50),
      @IsGiamTs CHAR(1))             
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN  
Declare @Ngay1 udt_ngay_ct,
        @Ngay2 udt_ngay_ct

set @Ngay1 = dbo.GetBOP(@nNam, @nKy1)
set @Ngay2 = dbo.GetEOP(@nNam, @nKy2)

--1 - Dieu hien loc
DECLARE @Sql NVARCHAR(MAX)
select 0 as a Into #DkLoc
SET @Sql='SELECT ma_cc_me, ma_cc,Ngay_giam into #DkLoc0 from v_ctdmcc WHERE '+ @cKey+'; ' +
         'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'';Drop table #DkLoc0'
EXECUTE sp_executesql @Sql, N'@cKey nvarchar(2000)',@cKey=@cKey
print '@Sql = '
print @Sql
print '@cKey = '
print @cKey
print @Ngay1
print @Ngay2
    
--2 - Gia tri giam cua tai san
SELECT  ma_cc_me, ma_cc,
		Ngay_tg,
		Ngay_ct,
		ISNULL(ma_giam_cc, ma_hong_cc) as Ma_tg_cc,
		Dien_giai,
		so_ky as so_ky_kh,
		SUM(Nguyen_gia) as Nguyen_gia,
		SUM(Gt_da_kh) as Gt_da_kh,
		SUM(Gt_cl) as Gt_Cl				
INTO  #tmpTsGiamGt
FROM  v_ctdmcc
WHERE ma_cc IN (Select ma_cc FROM #DkLoc) 
      and isnull(Ma_tg_cc,'')<>''
	  and (ISNULL(ngay_giam, ngay_hong) between  @Ngay1 and @Ngay2)
GROUP BY ma_cc_me, ma_cc, Ngay_tg, Ngay_ct, ISNULL(ma_giam_cc, ma_hong_cc), Dien_giai, so_ky
ORDER BY ma_cc_me, ma_cc

SELECT ma_cc_me, ma_cc,
       SUM(Nguyen_gia) as Nguyen_gia,
       SUM(Gt_da_kh) as Gt_da_kh,
       SUM(Gt_cl) as Gt_Cl
INTO #tmpctdmcc       
FROM v_ctdmcc 
WHERE (Nam*12 + Ky) BETWEEN (@nNam*12 +@nKy1) and (@nNam*12 +@nKy2) 
GROUP BY ma_cc_me, ma_cc 

SELECT ma_cc_me, ma_cc,
       (select udt_tien from udt) as Nguyen_gia,
       (select udt_tien from udt) as Gt_da_kh,
       (select udt_tien from udt) as Gt_Cl
INTO #DsGiam       
FROM #DkLoc
WHERE Ngay_giam BETWEEN @Ngay1 and @Ngay2
   
UPDATE #DsGiam
set Nguyen_gia = t1.Nguyen_gia,
    gt_da_kh = t1.Gt_da_kh,
    gt_cl = t1.Gt_Cl
from #DsGiam t2  
INNER
   JOIN #tmpctdmcc t1
     ON t2.ma_cc = t1.ma_cc

SELECT  ma_cc_me, ma_cc,
        (select udt_ngay_ct from udt) as ngay_ct,
        (select udt_ngay_ct from udt) as ngay_tg,
        (select udt_ma_tg_ts_cc from udt) as ma_tg_cc,
        dien_giai,
       (select udt_so_ky_kh from udt) as so_ky_kh,
        SUM(nguyen_gia) as nguyen_gia,
        SUM(gt_da_kh + gt_kh_ky) as gt_da_kh,
        SUM(gt_cl) as gt_cl        
INTO #tempOutTable        
FROM ctkhcc
WHERE ma_cc in (SELECT ma_cc FROM #DsGiam)
      AND ma_cc + convert(varchar,(Nam * 12 + Ky)) IN
           (SELECT ma_cc + convert(varchar,MAX(nam * 12 + ky))
            FROM ctkhcc
            WHERE Nam * 12 + ky <= @nNam * 12 + @nKy2
            GROUP BY ma_cc)
GROUP BY ma_cc_me, ma_cc, dien_giai 

--Tao bang TS giam khong tinh KH
SELECT  ma_cc, Nguyen_gia,Gt_da_kh, Gt_Cl
INTO #tmpDsGiam  FROM #DsGiam 
WHERE ma_cc NOT IN (Select ma_cc FROM #tempOutTable)     

INSERT INTO #tempOutTable(ma_cc,Nguyen_gia,Gt_da_kh,Gt_Cl)
SELECT ma_cc,Nguyen_gia,Gt_da_kh,Gt_Cl FROM #tmpDsGiam

UPDATE #tempOutTable
SET Ngay_ct = convert(smalldatetime,t1.Ngay_giam),
    Ngay_tg = convert(smalldatetime,t1.Ngay_giam),
    Ma_tg_cc = convert(varchar,t1.Ma_Giam_cc),
    Dien_Giai = convert(nvarchar,t1.Ly_do_giam),
	ma_cc_me = t1.ma_cc_me
FROM #tempOutTable t2  
INNER
   JOIN ctdmcc t1
     ON t2.ma_cc = t1.ma_cc

IF (@IsGiamTs='')
Begin
	INSERT INTO #tempOutTable SELECT * FROM #tmpTsGiamGt
	--SELECT * FROM #tempOutTable
	--SELECT * FROM #tmpTsGiamGt
End

SELECT a.*, b.loai_cc
INTO #Result
FROM #tempOutTable a LEFT JOIN dmcc b ON a.ma_cc_me = b.ma_cc_me
	
Exec CopyColumnFromTable '#Result',@cOutTable;
    
END


