IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FaBcTsTh5' AND type = 'P')
 DROP PROCEDURE [FaBcTsTh5]

GO
--exec [FaBcTsTh5] 2011,2,2,'1=1'
CREATE PROCEDURE [dbo].[FaBcTsTh5](
       @nNam udt_nam,
      @nKy int,
      @cDau_cuoi int,
       @ma_bpts udt_para_ma_dm,
      @cKey nvarchar(MAX))             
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

SELECT So_the_ts,SUM(NGia1) as NGia1,SUM(Gt_da_kh1) as Gt_da_kh1,SUM(Gt_cl1) as Gt_cl1
	,SUM(gt_da_kh0) as gt_da_kh0,SUM(gt_kh_ky) as gt_kh_ky
INTO #FaBcTsTh5Tmp			
FROM #FaBcTstmp 
GROUP BY So_the_ts

--select * from #FaBcTstmp
SELECT ROW_NUMBER() OVER(ORDER BY loai_ts,ngay_mua, so_the_ts) as stt,*, (select udt_tien from udt) as ngia1,(select udt_tien from udt) as gt_da_kh1,(select udt_tien from udt) as gt_cl1
INTO #FaBcTsTh5
FROM v_Dmts		
WHERE So_the_ts in (Select So_the_ts from #FaBcTsTh5Tmp)
order by loai_ts,ngay_mua, so_the_ts

IF (select count(1) from #Ts_Bp) > 0
BEGIN
	UPDATE #FaBcTsTh5
	SET ma_bpts = #Ts_Bp.ma_bpts
	FROM #FaBcTsTh5 INNER JOIN #Ts_Bp ON #FaBcTsTh5.so_the_ts = #Ts_Bp.so_the_ts
END

UPDATE #FaBcTsTh5
set 
	nGia1 = t1.NGia1,
    Gt_da_kh1 = t1.Gt_da_kh1,
    Gt_Cl1 = t1.Gt_Cl1,
    gt_kh_ky = t1.gt_kh_ky,
    gt_da_kh0 = t1.gt_da_kh0
from #FaBcTsTh5 t2  
INNER
   JOIN #FaBcTsTh5Tmp t1
     ON t2.So_the_ts = t1.So_the_ts
select * from #FaBcTsTh5  
--select stt,so_the_ts,ten_ts,ten_ts2,ngia1,gt_da_kh1,gt_cl1,so_hieu_ts,dvt,nuoc_sx, CASE WHEN nam_sx = 0 THEN NULL ELSE nam_sx END AS nam_sx,
--nh_ts1,nh_ts2,nh_ts3,convert(varchar,tinh_kh) tinh_kh,ma_tg_ts,ngay_mua,ngay_kh0,so_ky_kh,tien_cl,CASE WHEN dbo.IsDateNull(ngay_khc) = 0 THEN ngay_khc ELSE NULL END AS ngay_khc,
--ngay_kh1,convert(varchar,kieu_kh) kieu_kh,ty_le_kh,tong_sl,ma_bpts,ma_bpht,convert(varchar,loai_pb) loai_pb,tk_ts,tk_kh,tk_cp,cong_suat,
--loai_ts,ts_kt,ngay_dc,ly_do_dc,ngay_giam,ma_giam_ts,ly_do_giam,so_luong,ghi_chu,
--[status],ma_td1,ma_td2,ma_td3,ngay_td1,ngay_td2,ngay_td3,gc_td1,gc_td2,gc_td3,
--sl_td1,sl_td2,sl_td3,ngay_dvsd,so_ct,ma_tra_cuu,ma_phi,ma_dvcs
--from #FaBcTsTh5 

--select * from #FaBcTsTh5 
END
