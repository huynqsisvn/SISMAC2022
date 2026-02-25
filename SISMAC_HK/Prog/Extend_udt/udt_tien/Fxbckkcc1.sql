IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fxbckkcc1' AND type = 'P')
 DROP PROCEDURE [Fxbckkcc1]

GO
--exec [Fxbckkcc] 2012,2,1,'1=1',''
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[Fxbckkcc1](
       @nNam udt_nam,
      @nKy1 int,
      @nKy2 int,
      @cDau_cuoi int,
      @cKey nvarchar(MAX),
      @cOutTable varchar(50))             
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN  
Declare @Ngay1 udt_ngay_ct,
        @Ngay2 udt_ngay_ct

set @Ngay1 = DATEADD(day, -1,dbo.GetBOP(@nNam, @nKy1))
set @Ngay2 = dbo.GetEOP(@nNam, @nKy2)


--1. Gia tri cuoi ky
SELECT     ma_cc  as Stt,ma_cc,
		Ngay_tg,
		1 as tang_giam,
		Nguyen_gia as Nguyen_gia,
		Gt_da_kh as gt_da_kh0,
		Gt_cl as Gt_cl0,
		Gt_da_kh as Gt_da_kh,
		Gt_cl as Gt_Cl,
		Gt_kh_ky as Gt_kh_ky 	
into #ctdmcctmp
FROM ctdmcc
WHERE Ngay_tg <= (case when @cDau_Cuoi = 1 then @ngay1 else @ngay2 end)

INSERT INTO #ctdmcctmp
SELECT     ma_cc  as Stt,ma_cc,
		ISNULL(ngay_giam, ngay_hong) as Ngay_tg,
		2 as tang_giam,
		Nguyen_gia as Nguyen_gia,
		Gt_da_kh as gt_da_kh0,
		Gt_cl as Gt_cl0,
		Gt_da_kh as Gt_da_kh,
		Gt_cl as Gt_Cl,
		Gt_kh_ky as Gt_kh_ky 	
FROM ctdmcc
WHERE ISNULL(ngay_giam, ngay_hong) <= (case when @cDau_Cuoi = 1 then @ngay1 else @ngay2 end)

--1. Gia tri cuoi ky
SELECT     ma_cc  as Stt,ma_cc,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Nguyen_gia) as Nguyen_gia,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*ISNULL(Gt_da_kh,0)) as gt_da_kh0,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_cl) as Gt_cl0,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*ISNULL(Gt_da_kh,0)) as Gt_da_kh,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_cl) as Gt_Cl,
		   SUM((case when tang_giam = 1 then 1 else -1 end)*Gt_kh_ky) as Gt_kh_ky 	
into #FaKh1
FROM #ctdmcctmp
WHERE Ngay_tg <= (case when @cDau_Cuoi = 1 then @ngay1 else @ngay2 end)
GROUP BY ma_cc



-- Gt da khau hao cua cuoi ky
SELECT  ma_cc  as Stt,
        ma_cc,
        SUM(Gt_kh_ky) as Gt_kh_ky
into #FadaKh1        
FROM ctkhcc
WHERE Nam*12+Ky <= case when @cDau_Cuoi =1 then @nNam*12+@nKy1 - 1 else @nNam*12+@nKy2 end
GROUP BY ma_cc


UPDATE #FaKh1
SET Gt_da_kh = Gt_da_kh + t1.Gt_kh_ky,
	Gt_cl = Gt_cl - t1.Gt_kh_ky
from #FaKh1 t2	
INNER
   JOIN #FadaKh1 t1
     ON t2.Stt = t1.Stt

 --2. Xet dieu kien loc

DECLARE @sSql NVARCHAR(MAX)
select 0 as a Into #DkLoc
SET @sSql='SELECT ma_cc into #DkLoc0 from v_ctdmcc '+
          'WHERE '+ @cKey+'  '+
          'AND (Ngay_giam > case when @cDau_Cuoi =1 then @ngay1 else @ngay2 end ' +
          '     or dbo.IsDateNull(Ngay_giam) = 1); ' +
          'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
          'Drop table #DkLoc0'
     print @sSql
     
EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000), @cDau_Cuoi int,@Ngay1 udt_ngay_ct,@Ngay2 udt_ngay_ct',
                            @cKey=@cKey, @cDau_Cuoi=@cDau_Cuoi,@Ngay1=@Ngay1,@Ngay2=@Ngay2


SELECT a.ma_cc as stt, MAX(a.ma_cc_me) as ma_cc_me, a.ma_cc, 
		(select udt_tien from udt) AS ngia1,
		(select udt_tien from udt) AS gt_da_kh1,
		(select udt_tien from udt) AS gt_cl1
	,(select udt_tien from udt) AS gt_kh_ky,
	(select udt_tien from udt) AS gt_da_kh0,
	(select udt_tien from udt) AS gt_cl0,
	a.ngay_tg,
	MAX(c.loai_cc) as loai_cc,MAX(c.ma_bpcc) as ma_bpcc,MAX(c.tk_cc) as tk_cc,
	MAX(c.tk_cp) as tk_cp,
	MAX(c.ma_dvcs) as ma_dvcs,
	MAX(c.nh_cc1) as nh_cc1,MAX(c.nh_cc2) as nh_cc2,MAX(c.nh_cc3) as nh_cc3
INTO  #TEMP0
FROM ctdmcc a JOIN #DkLoc ON a.ma_cc = #DkLoc.ma_cc
	LEFT JOIN dmcc c ON a.ma_cc_me = c.ma_cc_me
WHERE EXISTS(SELECT 1 FROM #FaKh1)
GROUP BY a.ma_cc, a.ngay_tg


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
     ON t2.stt = t1.stt

IF @cOutTable = '' 
	SELECT * FROM #Temp0
ELSE
	Exec CopyColumnFromTable '#TEMP0', @cOutTable;

END


