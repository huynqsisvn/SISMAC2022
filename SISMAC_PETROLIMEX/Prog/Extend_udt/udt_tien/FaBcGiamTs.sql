IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaBcGiamTs' AND type = 'P')
 DROP PROCEDURE [FaBcGiamTs]

GO
--exec [FaBcGiamTs] 2014,7,12,'1=1','',0
CREATE PROCEDURE [dbo].[FaBcGiamTs](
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
SET @Sql='SELECT So_the_ts,Ngay_giam into #DkLoc0 from DmTs WHERE '+ @cKey+'; ' +
         'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'';Drop table #DkLoc0'
EXECUTE sp_executesql @Sql, N'@cKey nvarchar(2000)',@cKey=@cKey
print '@Sql = '
print @Sql
print '@cKey = '
print @cKey
print @Ngay1
print @Ngay2
    
--2 - Gia tri giam cua tai san
SELECT  So_the_ts,
		Ma_nv,
		Ngay_tg,
		Ngay_ct,
		Ma_tg_ts,
		Dien_giai,
		so_ky as so_ky_kh,
		SUM(Nguyen_gia) as Nguyen_gia,
		SUM(Gt_da_kh) as Gt_da_kh,
		SUM(Gt_cl) as Gt_Cl				
INTO  #tmpTsGiamGt
FROM  CTDMTS
WHERE So_the_ts IN (Select So_the_ts FROM #DkLoc) 
      and Tang_giam = 2 and isnull(Ma_tg_ts,'')<>''
	  and (Ngay_tg between  @Ngay1 and @Ngay2)
GROUP BY So_the_ts, Ma_nv, Ngay_tg, Ngay_ct, Ma_tg_ts, Dien_giai, so_ky
ORDER BY So_the_ts,Ma_nv

SELECT So_the_ts,
       SUM(Nguyen_gia) as Nguyen_gia,
       SUM(Gt_da_kh) as Gt_da_kh,
       SUM(Gt_cl) as Gt_Cl
INTO #tmpCtdmts       
FROM CtDmts 
WHERE (Nam*12 + Ky) BETWEEN (@nNam*12 +@nKy1) and (@nNam*12 +@nKy2) 
GROUP BY So_the_ts 

SELECT So_the_ts,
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
   JOIN #tmpCtdmts t1
     ON t2.So_the_ts = t1.So_the_ts

SELECT  so_the_ts,
        ma_nv,
        (select udt_ngay_ct from udt) as ngay_ct,
        (select udt_ngay_ct from udt) as ngay_tg,
        (select udt_ma_tg_ts_cc from udt) as ma_tg_ts,
        dien_giai,
       (select udt_so_ky_kh from udt) as so_ky_kh,
        SUM(nguyen_gia) as nguyen_gia,
        SUM(gt_da_kh + gt_kh_ky) as gt_da_kh,
        SUM(gt_cl) as gt_cl        
INTO #tempOutTable        
FROM CTKHTS
WHERE so_the_ts in (SELECT so_the_ts FROM #DsGiam)
      AND so_the_ts + convert(varchar,(Nam * 12 + Ky)) IN
           (SELECT so_the_ts + convert(varchar,MAX(nam * 12 + ky))
            FROM CtKhTs
            WHERE Nam * 12 + ky <= @nNam * 12 + @nKy2
            GROUP BY so_the_ts)
GROUP BY so_the_ts, ma_nv,dien_giai 

--Tao bang TS giam khong tinh KH
SELECT  So_the_ts, Nguyen_gia,Gt_da_kh, Gt_Cl
INTO #tmpDsGiam  FROM #DsGiam 
WHERE So_the_ts NOT IN (Select So_the_ts FROM #tempOutTable)     

INSERT INTO #tempOutTable(So_the_ts,Nguyen_gia,Gt_da_kh,Gt_Cl)
SELECT So_the_ts,Nguyen_gia,Gt_da_kh,Gt_Cl FROM #tmpDsGiam

UPDATE #tempOutTable
SET Ngay_ct = convert(smalldatetime,t1.Ngay_giam),
    Ngay_tg = convert(smalldatetime,t1.Ngay_giam),
    Ma_tg_ts = convert(varchar,t1.Ma_Giam_ts),
    Dien_Giai = convert(nvarchar,t1.Ly_do_dc)
FROM #tempOutTable t2  
INNER
   JOIN dmts t1
     ON t2.So_the_ts = t1.So_the_ts

IF (@IsGiamTs='')
Begin
	INSERT INTO #tempOutTable SELECT * FROM #tmpTsGiamGt
	--SELECT * FROM #tempOutTable
	--SELECT * FROM #tmpTsGiamGt
End

SELECT a.*, b.loai_ts
INTO #Result
FROM #tempOutTable a LEFT JOIN dmts b ON a.so_the_ts = b.so_the_ts
	
Exec CopyColumnFromTable '#Result',@cOutTable;
    
END


