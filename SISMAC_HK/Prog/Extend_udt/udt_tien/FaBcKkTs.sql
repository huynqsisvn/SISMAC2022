IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaBcKkTs' AND type = 'P')
 DROP PROCEDURE [FaBcKkTs]

GO
--exec [FaBcKkTs] 2012,2,1,'1=1',''
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[FaBcKkTs](
       @nNam udt_nam,
      @nKy int,
      @cDau_cuoi int,
      @cKey nvarchar(MAX),
      @cOutTable varchar(50),
      @getgiamts int = 0)
      
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN  

Declare @Ngay1 udt_ngay_ct,
        @Ngay2 udt_ngay_ct

set @Ngay1 = DATEADD(day, -1,dbo.GetBOP(@nNam, @nKy))
set @Ngay2 = dbo.GetEOP(@nNam, @nKy)

----#BRW#
--SELECT @Ngay1, @Ngay2

--1. Gia tri cuoi ky
SELECT     So_the_ts + Ma_nv  as Stt,So_the_ts,Ma_nv, id,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Nguyen_gia) as Nguyen_gia,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*ISNULL(Gt_da_kh,0)) as gt_da_kh0,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_cl) as Gt_cl0,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*ISNULL(Gt_da_kh,0)) as Gt_da_kh,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_cl) as Gt_Cl,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_kh_ky) as Gt_kh_ky 	
into #FaKh1
FROM CTDMTS
WHERE Ngay_tg <= (case when @cDau_Cuoi = 1 then @ngay1 else @ngay2 end)
GROUP BY So_the_ts, id,Ma_nv


-- Gt da khau hao cua cuoi ky
SELECT  So_the_ts + Ma_nv  as Stt,
        So_the_ts,Ma_nv, id_ma_nv,
        SUM(Gt_kh_ky) as Gt_kh_ky
into #FadaKh1        
FROM CTKHTS
WHERE Nam*12+Ky <= @nNam*12+@nKy-case when @cDau_Cuoi =1 then 1 else 0 end
GROUP BY So_the_ts, id_ma_nv,Ma_nv

----#BRW#
--SELECT * FROM #FadaKh1 where so_the_ts LIKE 'LINH11%'

UPDATE #FaKh1
SET Gt_da_kh = Gt_da_kh + t1.Gt_kh_ky,
	Gt_cl = Gt_cl - t1.Gt_kh_ky
from #FaKh1 t2	
INNER
   JOIN #FadaKh1 t1
     ON t2.Stt = t1.Stt and t2.id = t1.id_ma_nv

 --2. Xet dieu kien loc

DECLARE @sSql NVARCHAR(MAX)
select So_the_ts,loai_ts,ma_bpts,tk_ts,tk_cp,ma_dvcs,nh_ts,nh_ts1,nh_ts2,nh_ts3 
	into #DkLocTMP
from DmTs where 1 = 0
SELECT @sSql='INSERT INTO #DkLocTMP SELECT So_the_ts,loai_ts,ma_bpts,tk_ts,tk_cp,ma_dvcs,nh_ts,nh_ts1,nh_ts2,nh_ts3 from DmTs '+
          'WHERE '+ @cKey+' and ngay_Mua <= case when @cDau_Cuoi =1 then @ngay1 else @ngay2 end '+
          (CASE WHEN @getgiamts = 0 THEN
          'AND (Ngay_giam > case when @cDau_Cuoi =1 then @ngay1 else @ngay2 end ' +
          '     or dbo.IsDateNull(Ngay_giam) = 1); ' ELSE '' END)+
          ';'
     print @sSql
     
EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000), @cDau_Cuoi int,@Ngay1 udt_ngay_ct,@Ngay2 udt_ngay_ct',
                            @cKey=@cKey, @cDau_Cuoi=@cDau_Cuoi,@Ngay1=@Ngay1,@Ngay2=@Ngay2

SELECT CTDmTs.so_the_ts+CTDmTs.ma_nv as stt, CTDmTs.so_the_ts, CTDmTs.ma_nv,
		(select udt_tien from udt) AS ngia1,
		(select udt_tien from udt) AS gt_da_kh1,
		(select udt_tien from udt) AS gt_cl1
	,(select udt_tien from udt) AS gt_kh_ky,
	(select udt_tien from udt) AS gt_da_kh0,
	(select udt_tien from udt) AS gt_cl0,
	CTDmTs.ngay_tg,
	MAX(#DkLocTMP.loai_ts) as loai_ts,MAX(#DkLocTMP.ma_bpts) as ma_bpts,MAX(#DkLocTMP.tk_ts) as tk_ts,
	MAX(#DkLocTMP.tk_cp) as tk_cp,
	MAX(#DkLocTMP.ma_dvcs) as ma_dvcs,
	CTDmTs.id,
	MAX(#DkLocTMP.nh_ts) as nh_ts,
	MAX(#DkLocTMP.nh_ts1) as nh_ts1,MAX(#DkLocTMP.nh_ts2) as nh_ts2,MAX(#DkLocTMP.nh_ts3) as nh_ts3
INTO  #TEMP0
FROM CTDmTs JOIN #DkLocTMP ON CTDmTs.So_the_ts = #DkLocTMP.So_the_ts
WHERE CTDmTs.Ngay_tg <= (case when @cDau_Cuoi = 1 then @ngay1 else @ngay2 end)
GROUP BY CTDmTs.So_the_ts, CTDmTs.id,CTDmTs.Ma_nv,CTDmTs.ngay_tg

UPDATE #TEMP0
set ngia1 = t1.Nguyen_gia,
    gt_da_kh1 = t1.Gt_da_kh,
    gt_cl1 = t1.Gt_Cl,
    gt_kh_ky = t1.gt_kh_ky,
    gt_da_kh0 = t1.gt_da_kh0,
    gt_cl0 = t1.gt_cl0
from #TEMP0 t2  
INNER
   JOIN #FaKh1 t1
     ON t2.stt = t1.stt and t2.id = t1.id
     

Exec CopyColumnFromTable '#TEMP0', @cOutTable;

END


