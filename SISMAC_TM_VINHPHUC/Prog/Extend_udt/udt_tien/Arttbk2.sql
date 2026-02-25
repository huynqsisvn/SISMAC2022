IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Arttbk2' AND type = 'P')
 DROP PROCEDURE [Arttbk2]

GO


--exec [Arttbk2] '20130619','20130619','20130619',0,'ma_dvcs LIKE ''S1'''
--select * from cttt20 where ngay_ct = '20130619' and stt_rec like 'A0000033HD0'
CREATE PROCEDURE [dbo].[Arttbk2]
(
	@Ngay_ct1 SmallDateTime,
	@Ngay_ct2 SmallDateTime,
	@Ngay_ct2_ptt SmallDateTime,
	@In_tt char(1),
	@Kieu_xem int,
    @cKey nvarchar(MAX)
)             
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN  

-- EXEC  [dbo].[Arttbk2] '20120301','20120331','20120331',0,'1=1 and ma_kh = ''KH077-01        '''
Declare @sSql NVARCHAR(MAX)
DECLARE @Count INT, @No INT

 --Xet dieu kien loc

select 0 as a Into #DkLoc

if @Kieu_xem = 1
SET @sSql='SELECT distinct stt_rec_tt as stt_rec into #DkLoc0 from v_arttbk2 '+
          'WHERE ma_tt = 1 and '+ @cKey+' and ngay_ct >= @Ngay_ct1 and ngay_ct <= @Ngay_ct2 ; ' +
          'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
          'Drop table #DkLoc0'
else
SET @sSql='SELECT distinct stt_rec into #DkLoc0 from v_arttbk2 '+
          'WHERE ma_tt = 1 and '+ @cKey+' and ngay_ct >= @Ngay_ct1 and ngay_ct <= @Ngay_ct2 ; ' +
          'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
          'Drop table #DkLoc0'

print       @sSql    
EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000),@Ngay_ct1 smalldatetime,@Ngay_ct2 smalldatetime',
                            @cKey=@cKey,@Ngay_ct1=@Ngay_ct1,@Ngay_ct2=@Ngay_ct2
	--Tih phat sinh trong ky	
SELECT 0 as a into #TmpglNkcsc where 1 = 0
SELECT 0 as a into #tmpDetail where 1 = 0

if @Kieu_xem = 1
BEGIn
		SELECT  CAST(0 as int) tag, a.ma_dvcs,a.ma_ct,ngay_ct0,so_ct0,so_seri,a.ma_kh,dien_giai,ma_vv,a.tk,
		        stt_rec,ngay_ct,a.so_ct,a.ma_nt,tat_toan,stt_rec_tt,ngay_tt, isnull(a.han_tt,0) han_tt, 	           
  	            ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,so_dh,ma_hd,ma_ku,
  	            ma_hdm,so_ct_tc,ngay_ct_tc,ma_qs, ma_tt,	              			   
		        a.ngay_ct AS ngay_ct1,		        
				a.so_ct AS so_ct1, 
		        dbo.dmct.ma_ct_in,stt_ct_nkc,ten_kh,ten_kh2,		       
		        DATEADD(day, isnull(a.han_tt,0), ngay_ct) AS ngay_tt0,
				tien_hd,(SELECT TOP 1 udt_tien_nt FROM udt) as tien_dt,
				(SELECT TOP 1 udt_tien_nt FROM udt) as tien_tt,
				(SELECT TOP 1 udt_tien_nt FROM udt) AS con_pt, 
				(SELECT TOP 1 udt_tk FROM udt) as tk_tt,
				ma_bp,
				datediff(day,cast(@Ngay_ct2_Ptt as datetime),DATEADD(day, isnull(a.han_tt,0), ngay_ct)) as so_ngay_dh
		INTO #TmpglNkcsc1		
		FROM    dbo.cttt20 a left  join
                dbo.dmkh   on a.ma_kh = dbo.dmkh.ma_kh left  join               
                dbo.dmct   on a.ma_ct = dbo.dmct.ma_ct                 
		WHERE   stt_rec in (select stt_rec from #DkLoc) ;		
 		
 		----#BRW#
 		--SELECT '#TmpglNkcsc', @Ngay_ct2_Ptt,so_ct, ngay_ct,han_tt,* FROM #TmpglNkcsc 

		SELECT  CAST(1 as int) tag, a.ma_dvcs,a.ma_ct,a.ngay_ct0,a.so_ct0,
				a.so_seri,a.ma_kh,a.dien_giai,a.ma_vv,
				(SELECT TOP 1 udt_tk FROM udt) as tk,
		        a.stt_rec,a.ngay_ct,a.so_ct,a.ma_nt,
		        a.tat_toan,a.stt_rec_tt,a.ngay_tt, isnull(a.han_tt,0) han_tt, 	           
  	            a.ma_sp,a.sl_sp,a.so_lsx,a.ma_bpht,a.ma_phi,
  	            a.loai_ct,a.so_dh,a.ma_hd,a.ma_ku,
  	            a.ma_hdm,a.so_ct_tc,a.ngay_ct_tc,a.ma_qs,a.ma_tt,	              			   
		        #TmpglNkcsc1.ngay_ct1,
				#TmpglNkcsc1.so_ct1, 
		        dbo.dmct.ma_ct_in,dbo.dmct.stt_ct_nkc,dbo.dmkh.ten_kh,dbo.dmkh.ten_kh2,		       
		        null AS ngay_tt0, 
		        (SELECT TOP 1 udt_tien_nt FROM udt) AS tien_hd, a.tien_dt,a.tien_dt as tien_tt,
		        (SELECT TOP 1 udt_tien_nt FROM udt) AS con_pt, 
				a.tk_tt as tk_tt,
				a.ma_bp, NULL as so_ngay_dh
		INTO  #tmpDetail1		
		FROM    dbo.cttt20 a
			left join dbo.dmkh  on a.ma_kh = dbo.dmkh.ma_kh 
            left join dbo.dmct  on a.ma_ct = dbo.dmct.ma_ct     
            JOIN #TmpglNkcsc1 ON a.stt_rec_tt = #TmpglNkcsc1.Stt_rec            
		WHERE a.ngay_ct >= @Ngay_ct1 and a.ngay_ct <= @Ngay_ct2 --a.Ngay_ct <= @Ngay_ct2_ptt

		--151013112743
		DELETE #TmpglNkcsc1
		WHERE NOT EXISTS(SELECT 1 FROM #tmpDetail1 WHERE #tmpDetail1.stt_rec_tt = #TmpglNkcsc1.Stt_rec)
		
		 Exec CopyColumnFromTable '#TmpglNkcsc1', '#TmpglNkcsc';
		 Exec CopyColumnFromTable '#tmpDetail1', '#tmpDetail';
		--Select '#TmpglNkcsc', * From #TmpglNkcsc
		--Select '#tmpDetail', * From #tmpDetail
		 --UPDATE #tmpDetail
			--SET Ngay_ct1 = glNkcsc.Ngay_ct,
			--	So_ct1 = glNkcsc.so_ct
			--FROM #tmpDetail detail JOIN #TmpglNkcsc glNkcsc
			--ON detail.stt_rec= glNkcsc.stt_rec_tt

		SELECT  Stt_rec_tt as Stt_rec,
				sum(isnull(tien_dt,0)) as tien_dt
		INTO #tempCtTt
		FROM #tmpDetail		
		GROUP BY Stt_rec_tt

		SELECT  a.Stt_rec_tt as Stt_rec,
				sum(isnull(a.tien_dt,0)) as tien_dt
		INTO #tempCtTtDk
		FROM dbo.cttt20 a JOIN #TmpglNkcsc1 ON a.stt_rec_tt = #TmpglNkcsc1.Stt_rec            
		WHERE a.ngay_ct < @Ngay_ct1 --a.Ngay_ct <= @Ngay_ct2_ptt
		GROUP BY a.Stt_rec_tt
		
		UPDATE #TmpglNkcsc
        SET	tien_dt = ISNULL(dk.tien_dt,0),
            con_pt = glNkcsc.tien_hd - ISNULL(dk.tien_dt,0) - ISNULL(cttt.tien_dt,0)
		FROM #TmpglNkcsc glNkcsc 
			LEFT JOIN #tempCtTtDk dk ON glNkcsc.stt_rec = dk.stt_rec 
			LEFT JOIN #tempCtTt cttt ON glNkcsc.stt_rec = cttt.stt_rec ;
		UPDATE #TmpglNkcsc
		SET tat_toan = CASE WHEN con_pt <= 0 THEN 1 ELSE 0 END		
		where tat_toan = 0
		IF @In_tt = '0' 
		BEGIn	
			DELETE #TmpglNkcsc where Tat_Toan= 1 ;
		END
		--Thêm các thanh toán
		insert into #TmpglNkcsc 
		select * from #tmpDetail where exists(select 1 from #TmpglNkcsc WHERE #TmpglNkcsc.stt_rec = #tmpDetail.stt_rec_tt)
		
END
ELSE
BEGIN
	SELECT  a.ma_dvcs,a.ma_ct,ngay_ct0,so_ct0,so_seri,a.ma_kh,dien_giai,ma_vv,(SELECT TOP 1 udt_tk FROM udt) as tk,
		        stt_rec,ngay_ct,a.so_ct,a.ma_nt,tat_toan,stt_rec_tt,ngay_tt, isnull(a.han_tt,0) han_tt, 	           
  	            ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,so_dh,ma_hd,ma_ku,
  	            ma_hdm,so_ct_tc,ngay_ct_tc,ma_qs,  ma_tt,	              			   
		      a.ngay_ct AS ngay_ct1,
				a.so_ct AS so_ct1, 
		        dbo.dmct.ma_ct_in,stt_ct_nkc,ten_kh,ten_kh2,		       
		        null AS ngay_tt0, 
		        (SELECT TOP 1 udt_tien_nt FROM udt) AS tien_hd, tien_dt,
		        (SELECT TOP 1 udt_tien_nt FROM udt) AS con_pt, 
				a.tk_tt as tk_tt,
				ma_bp, NULL as so_ngay_dh
		INTO  #tmpDetail3		
		FROM    dbo.cttt20 a
			left join dbo.dmkh  on a.ma_kh = dbo.dmkh.ma_kh 
            left join dbo.dmct  on a.ma_ct = dbo.dmct.ma_ct                 
		WHERE   stt_rec in (select stt_rec from #DkLoc) 
			AND a.ngay_ct >= @Ngay_ct1 and a.ngay_ct <= @Ngay_ct2 --Ngay_ct <= @Ngay_ct2_ptt
		
		
		
		SELECT  ROW_NUMBER() OVER(ORDER BY a.ma_kh,b.ngay_ct, b.so_ct) as stt,
				CAST(1 as int) tag, a.ma_dvcs,a.ma_ct,a.ngay_ct0,a.so_ct0,a.so_seri,a.ma_kh,
				a.dien_giai,a.ma_vv,a.tk,
		        a.stt_rec,a.ngay_ct,a.so_ct,a.ma_nt,a.tat_toan,
		       b.stt_rec as stt_rec_tt,a.ngay_tt, isnull(a.han_tt,0) han_tt, 	           
  	            a.ma_sp,a.sl_sp,a.so_lsx,a.ma_bpht,a.ma_phi,a.loai_ct,
  	            a.so_dh,a.ma_hd,a.ma_ku,
  	            a.ma_hdm,a.so_ct_tc,a.ngay_ct_tc,a.ma_qs, a.ma_tt,	              			   
		        b.ngay_ct AS ngay_ct1,		        
				b.so_ct AS so_ct1, 
		        dbo.dmct.ma_ct_in,dbo.dmct.stt_ct_nkc,dbo.dmkh.ten_kh,dbo.dmkh.ten_kh2,		       
		        DATEADD(day, isnull(a.han_tt,0), a.ngay_ct) AS ngay_tt0,
				a.tien_hd,
				b.tien_dt as tien_dt,
				b.tien_dt as tien_tt,
				a.tien_hd - ISNULL(b.tien_dt,0) AS con_pt,  
				(SELECT TOP 1 udt_tk FROM udt) as tk_tt,
				a.ma_bp,
				datediff(day,cast(@Ngay_ct2_Ptt as datetime),DATEADD(day, isnull(a.han_tt,0), a.ngay_ct)) as so_ngay_dh
		INTO #TmpglNkcsc2		
		FROM    dbo.cttt20 a left  join
                dbo.dmkh   on a.ma_kh = dbo.dmkh.ma_kh left  join               
                dbo.dmct   on a.ma_ct = dbo.dmct.ma_ct                 
				JOIN #tmpDetail3 b ON b.stt_rec_tt = a.stt_rec
		ORDER BY a.ma_kh,b.ngay_ct, b.so_ct,tag, a.ngay_ct, a.ma_tt,a.so_ct,a.stt_rec;	
	
		SET @Count = @@ROWCOUNT
		SET @No = 1
			
		--DECLARE @stt_rec udt_stt_rec, @tien_dt udt_tien_nt, @tien_tt udt_tien
		--SELECT @stt_rec = '', @tien_dt = 0, @tien_tt = 0;

		--UPDATE #TmpglNkcsc2
		--SET 
		--	 @tien_dt = tien_dt = (CASE WHEN @stt_rec != stt_rec THEN 0 ELSE @tien_dt +  @tien_tt END),
		--	 @tien_tt = tien_tt,
		--	 con_pt = tien_hd - @tien_dt - @tien_tt,
		--	@stt_rec = stt_rec			
	
		SELECT  IDENTITY(int, 1,1) as stt,
				CAST(0 as int) tag, MAX(ma_dvcs) ma_dvcs,MAX(ma_ct) ma_ct,MAX(ngay_ct0) ngay_ct0,MAX(so_ct0) so_ct0,
				MAX(so_seri) so_seri,ma_kh,MAX(dien_giai) dien_giai,
				MAX(ma_vv) ma_vv,MAX(tk) tk,
		        stt_rec,MAX(ngay_ct) ngay_ct,MAX(so_ct) so_ct,MAX(ma_nt) ma_nt,MAX(tat_toan) tat_toan,
		        MAX(stt_rec_tt) stt_rec_tt,MAX(ngay_tt) ngay_tt, MAX(han_tt) han_tt, 	           
  	            MAX(ma_sp) ma_sp,MAX(sl_sp) sl_sp,MAX(so_lsx) so_lsx,MAX(ma_bpht) ma_bpht,
  	            MAX(ma_phi) ma_phi,MAX(loai_ct) loai_ct,MAX(so_dh) so_dh,MAX(ma_hd) ma_hd,MAX(ma_ku) ma_ku,
  	            MAX(ma_hdm) ma_hdm,MAX(so_ct_tc) so_ct_tc,MAX(ngay_ct_tc) ngay_ct_tc,MAX(ma_qs) ma_qs,MAX(ma_tt) ma_tt,	              			   
		        MAX(ngay_ct1) ngay_ct1,
				MAX(so_ct1) so_ct1, 
		        MAX(ma_ct_in) ma_ct_in,MAX(stt_ct_nkc) stt_ct_nkc,MAX(ten_kh) ten_kh,MAX(ten_kh2) ten_kh2,		       
		        MAX(ngay_tt0) ngay_tt0, 
		        SUM(ISNULL(tien_hd,0)) tien_hd, SUM(ISNULL(tien_dt,0)) tien_dt,
		        (select udt_tien_nt from udt) tien_tt,
		        SUM(ISNULL(con_pt,0)) con_pt, 
				MAX(tk_tt) tk_tt,
				MAX(ma_bp) ma_bp, MAX(so_ngay_dh) so_ngay_dh
		INTO  #tmpDetail2		
		FROM    #tmpDetail3
		GROUP BY stt_rec,ma_kh
				
		SELECT  stt_rec_tt, tien_dt
		INTO  #tmpttdk		
		FROM    dbo.cttt20  a
		WHERE   stt_rec_tt in (select stt_rec from #TmpglNkcsc2) 
			AND a.ngay_ct < @Ngay_ct1  --Ngay_ct <= @Ngay_ct2_ptt

				
		DECLARE @stt_rec udt_stt_rec, @stt_rec_tt udt_stt_rec, @tien_dt udt_tien_nt, @tien_tt udt_tien
		SELECT @stt_rec = '', @tien_dt = 0, @tien_tt = 0;
		
		----#BRW#
		--SELECT * FROM #tmpttdk
		--SELECT * FROM #tmpDetail2 ORDER BY stt
		--SELECT * FROM #TmpglNkcsc2
		
		UPDATE #TmpglNkcsc2 SET tien_dt = 0

		WHILE @No <= @Count
		BEGIN
			SET @Tien_dt = 0
			SELECT @Stt_rec = stt_rec, @Stt_rec_tt = stt_rec_tt FROm #TmpglNkcsc2 WHERE stt = @no
			SELECT @Tien_dt = tien_dt FROM #tmpttdk WHERE stt_rec_tt = @Stt_rec
			
			;WITH CTE
			AS
			(
				SELECT a.stt_rec_tt, 
						SUM(CASE WHEN b.stt = @No THEN 0 ELSE a.tien_dt END) as tien_dt,
						SUM(CASE WHEN b.stt = @No THEN a.tien_dt ELSE 0 END) as tien_tt 
					FROM #tmpDetail2 a JOIN  #TmpglNkcsc2 b ON a.stt_rec = b.stt_rec_tt
					WHERE b.stt <= @No
					GROUP BY a.stt_rec_tt
			)
			UPDATE a SET tien_dt = @Tien_dt + ISNULL(b.tien_dt, 0),
					con_pt = tien_hd -  @Tien_dt - ISNULL(b.tien_dt, 0) - ISNULL(b.tien_tt, 0)
				FROM #TmpglNkcsc2 a LEFT JOIN CTE b ON a.stt_rec = b.stt_rec_tt
				WHERE a.stt = @no
			--
			--SELECT tien_dt, @Tien_tt, * FROM #TmpglNkcsc2
			--	WHERE stt_rec_tt != @Stt_rec 
			--			AND stt_rec = @Stt_rec_tt
			--Continue
			SET @No = @No + 1
		END
		
		 Exec CopyColumnFromTable '#TmpglNkcsc2', '#TmpglNkcsc';
		 Exec CopyColumnFromTable '#tmpDetail2', '#tmpDetail';
		 
		 --UPDATE #TmpglNkcsc
			--SET 
			--	Ngay_ct1 = detail.Ngay_ct,
			--	So_ct1 = detail.so_ct,
			--	tien_dt = detail.tien_dt,
			--	con_pt = glNkcsc.tien_hd - ISNULL(detail.tien_dt,0)
			--FROM #TmpglNkcsc glNkcsc JOIN #tmpDetail3 detail
			--ON detail.stt_rec_tt= glNkcsc.stt_rec
			
		UPDATE #TmpglNkcsc
		SET tat_toan = CASE WHEN con_pt <= 0 THEN 1 ELSE 0 END		
		where tat_toan = 0
		IF @In_tt = '0' 
		BEGIn	
			WITH CTE
			AS
			(
				SELECT stt_rec FROM #TmpglNkcsc where Tat_Toan= 1
			)
			DELETE a
				FROM #TmpglNkcsc a 
				where EXISTS(SELECT 1 FROM CTE b WHERE a.stt_rec = b.stt_rec OR a.stt_rec_tt = b.stt_rec)
		END
		
		--151022082856
		DELETE #tmpDetail
		WHERE NOT EXISTS(SELECT 1 FROM #TmpglNkcsc WHERE #tmpDetail.stt_rec_tt = #TmpglNkcsc.Stt_rec)
		
		--Thêm các thanh toán
		insert into #TmpglNkcsc 
		select * from #tmpDetail
		
END
		---0
		--Select '#TmpglNkcsc', * From #TmpglNkcsc
		--Select '#tmpDetail', * From #tmpDetail

       --=============================================
               
		
 		----#BRW#
   	    select ROW_NUMBER() OVER(ORDER BY ma_kh,Ngay_ct1, so_ct1,tag, ngay_ct, ma_tt,so_ct,stt_rec) as stt, tag, 
   				ma_dvcs,ma_tt,stt_rec,ma_ct,dbo.trim(so_ct) as so_ct,ngay_ct0,so_ct0,ngay_ct,so_seri,ma_kh,
  	           dbo.trim(dien_giai) as dien_giai,	            
  	           ma_vv,tk,ma_nt,
  	           
  	           isnull(tien_hd,0) as tien_hd,
  	           isnull(tien_dt,0) as tien_dt,
  	           isnull(tien_tt,0) as tien_tt,
  	           isnull(con_pt,0) as con_pt,
		       tat_toan,stt_rec_tt,ngay_tt, han_tt, 	           
  	            ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,so_dh,ma_hd,ma_ku,
  	            ma_hdm,so_ct_tc,ngay_ct_tc,ma_qs,    	                          			   
		        ngay_ct1,so_ct1, ma_ct_in,stt_ct_nkc,ten_kh,ten_kh2,ngay_tt0,
				tk_tt, ma_bp, so_ngay_dh, so_ngay_dh as so_ngay_qh
				INTO #result
  	    from  #TmpglNkcsc 

		UPDATE #result
		SET so_ngay_dh = CASE WHEN so_ngay_dh >= 0 THEN so_ngay_dh ELSE NULL END,
			so_ngay_qh = CASE WHEN so_ngay_qh < 0 THEN ABS(so_ngay_qh) ELSE NULL END
	

		exec [SetNullToDefaultValueOfTempDb] '#result'
		select * from #result order by stt
END







