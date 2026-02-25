IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CAKUV1' AND type = 'P')
 DROP PROCEDURE [CAKUV1]

GO
 CREATE PROCEDURE [dbo].[CAKUV1]	 
	@tk udt_para_ma_dm,
	@ngay_ct1 char(8),
	@advance nvarchar(max),
	@ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin	--	Lay luy ke dau ky cua ke uoc
	DECLARE @cmd nvarchar(MAX)
	select 0 as a into #T_cdku	

	SET @cmd='
		SELECT ma_ku,tk, 
			(select udt_tien_nt from udt ) as ps_no_nt,
			(select udt_tien from udt ) as Ps_no, 
			tien_nt0 as ps_co_nt, 
			tien0 as ps_co 	    	
	    INTO #tmp		
	    FROM DMKU	
		WHERE ' + @advance + ';
		EXEC [CopyColumnFromTable] ''#tmp'',''#T_cdku'';DROP TABLE #tmp'		
	EXEC (@cmd)
	
    SET @advance = @advance + ' AND isnull(Ma_Ku,'''')<>'''' 
                    AND Tk like '''+@tk+'%''
                    AND ma_dvcs like '''+@ma_dvcs+'%'''

	--Lay so phat sinh
	select 0 as a into #T_PsKu	

	SET @cmd='SELECT ma_ku, 
					 tk, 
					 ps_no_nt, 
					 ps_no, 
					 (select udt_tien_nt from udt ) as ps_co_nt,
					 (select udt_tien from udt ) as ps_co  
			  INTO #tmp
			  FROM v_CAKUV1 
			  WHERE ' + @advance + ';
			  EXEC [CopyColumnFromTable] ''#tmp'',''#T_PsKu'';DROP TABLE #tmp'

 print @cmd		  
			  
	EXEC (@cmd)

insert into #T_PsKu select * from #T_cdku

 -- Tong theo khe uoc
	SELECT  1 as ftag,max(a.tk) as tk, a.ma_ku as ma_ku, a.ma_ku as ma_ku1, 
			max(ten_ku) as ten_ku , max(ten_ku2) as ten_ku2, 
			Sum(Ps_Co_Nt) as vay_nt, 
			Sum(Ps_Co) as vay, 
			Sum(Ps_No_Nt) as da_tra_nt, 
			Sum(Ps_No) as da_tra, 
			Sum(Ps_Co_Nt - Ps_No_Nt) as p_tra_nt, 
			Sum(Ps_Co - Ps_No) as p_tra,
			max(Ngay_ku1) as ngay_vay, 
			max(Ngay_Ku2) as ngay_dh, 
			max(Lai_Suat1) as ls_th , 
			max(Lai_Suat2) as ls_qh 
	INTO #T_KuVay			
	FROM #T_PsKu a LEFT JOIN dmku b
	    ON a.ma_ku = b.ma_ku
	GROUP BY a.Ma_ku 		

	-- Tong theo TK
	SELECT 	0 as ftag,max(ten_ku) as ten_ku, max(ten_ku2) as ten_ku2,tk as ma_ku, tk, 
			Sum(vay_nt) as vay_nt, 
			Sum(vay) as vay, 
			Sum(da_tra_nt) as da_tra_nt, 
			Sum(da_tra) as da_tra, 
			Sum(p_tra_nt) as p_tra_nt, 
			Sum(p_tra) as p_tra
	INTO #T_Total
	FROM #T_KuVay 
	GROUP BY Tk 
	
	UPDATE #T_Total
	SET  ten_ku = b.ten_tk,
	     ten_ku2 = b.ten_tk2
	FROM #T_Total a, dmtk b
	WHERE a.tk = b.tk       
	
	 

    insert into #T_KuVay(ftag,ten_ku,ten_ku2,ma_ku,tk, vay_nt,vay,da_tra_nt,da_tra,p_tra_nt,p_tra) 
	SELECT  ftag,ten_ku,ten_ku2,ma_ku,tk, vay_nt,vay,da_tra_nt,da_tra,p_tra_nt,p_tra
	FROM #T_Total
	
	select * from  #T_KuVay order by tk, ma_ku1

END	
