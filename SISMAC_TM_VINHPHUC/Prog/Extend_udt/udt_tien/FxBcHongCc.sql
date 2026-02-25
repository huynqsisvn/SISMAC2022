IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FxBcHongCc' AND type = 'P')
 DROP PROCEDURE [FxBcHongCc]

GO




CREATE PROCEDURE [dbo].[FxBcHongCc](
       @nNam udt_nam,
      @nKy1 int,
      @nKy2 int,
      @cKey nvarchar(MAX),
      @cOutTable varchar(50)
      )             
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
SET @Sql='SELECT Ma_cc,Ngay_hong into #DkLoc0 from DmCc WHERE'+ @cKey+'; ' +
         'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'';Drop table #DkLoc0'
         

EXECUTE sp_executesql @Sql, N'@cKey nvarchar(2000)',@cKey=@cKey
     
--2 - Gia tri hong cua cong cu
--SELECT  Ma_cc,
--		Ma_nv,
--		Ngay_ct,
--		Ma_tg_cc,
--		Dien_giai,
--		so_ky as so_ky_kh,
--		SUM(Nguyen_gia) as Nguyen_gia,
--		SUM(Gt_da_kh) as Gt_da_kh,
--		SUM(Gt_cl) as Gt_Cl				
--INTO  #tmpCcHongGt
--FROM  CTDMCC
--WHERE Ma_cc IN (Select Ma_cc FROM #DkLoc) 
--      and isnull(Ma_tg_cc,'')<>''
--	  and (Ngay_ct between  @Ngay1 and @Ngay2)
--GROUP BY Ma_cc, Ma_nv, Ngay_ct, Ma_tg_cc, Dien_giai, so_ky
--ORDER BY Ma_cc,Ma_nv


SELECT Ma_cc,
       SUM(Nguyen_gia) as Nguyen_gia,
       SUM(Gt_da_kh) as Gt_da_kh,
       SUM(Gt_cl) as Gt_Cl
INTO #tmpCtdmcc       
FROM CtDmcc 
WHERE (Nam*12 + Ky) BETWEEN (@nNam*12 +@nKy1) and (@nNam*12 +@nKy2) 
GROUP BY Ma_cc 

SELECT Ma_cc,
       (select udt_tien from udt) as Nguyen_gia,
       (select udt_tien from udt) as Gt_da_kh,
       (select udt_tien from udt) as Gt_Cl
INTO #DsHong       
FROM #DkLoc
WHERE Ngay_hong BETWEEN @Ngay1 and @Ngay2
   
UPDATE #Dshong
set Nguyen_gia = t1.Nguyen_gia,
    gt_da_kh = t1.Gt_da_kh,
    gt_cl = t1.Gt_Cl
from #DsHong t2  
INNER
   JOIN #tmpCtdmcc t1
     ON t2.Ma_cc = t1.Ma_cc

SELECT  ma_cc,
        ma_nv,
        (select udt_ngay_ct from udt) as ngay_ct,
        (select udt_ma_tg_ts_cc from udt) as ma_tg_cc,
        dien_giai,
        (select udt_so_ky_kh from udt) as so_ky_kh,
        SUM(nguyen_gia) as nguyen_gia,
        SUM(gt_da_kh + gt_kh_ky) as gt_da_kh,
        SUM(gt_cl) as gt_cl        
INTO #tempOutTable        
FROM CTKHCC
WHERE ma_cc in (SELECT ma_cc FROM #Dshong)
      AND ma_cc + convert(varchar,(Nam * 12 + Ky)) IN
           (SELECT ma_cc + convert(varchar,MAX(nam * 12 + ky))
            FROM CtKhCc
            WHERE Nam * 12 + ky <= @nNam * 12 + @nKy2
            GROUP BY ma_cc)
GROUP BY ma_cc, ma_nv,dien_giai 

--Tao bang CC hong khong tinh KH
SELECT  Ma_cc, Nguyen_gia,Gt_da_kh, Gt_Cl
INTO #tmpDshong  
FROM #Dshong 
WHERE Ma_cc NOT IN (Select Ma_cc FROM #tempOutTable)     

INSERT INTO #tempOutTable(Ma_cc,Nguyen_gia,Gt_da_kh,Gt_Cl)
SELECT Ma_cc,Nguyen_gia,Gt_da_kh,Gt_Cl FROM #tmpDshong

UPDATE #tempOutTable
SET Ngay_ct = convert(smalldatetime,t1.Ngay_hong),
   -- Ma_tg_cc = convert(varchar,t1.Ma_cc),
    dien_giai = t1.Ly_do_hong
FROM #tempOutTable t2  
INNER   JOIN dmcc t1
     ON t2.Ma_cc = t1.Ma_cc

--IF (@IshongCc='')
--Begin
--	INSERT INTO #tempOutTable SELECT * FROM #tmpCchongGt
--	--SELECT * FROM #tempOutTable
--	--SELECT * FROM #tmpCchongGt
--End
Exec CopyColumnFromTable '#tempOutTable',@cOutTable;
    
END




