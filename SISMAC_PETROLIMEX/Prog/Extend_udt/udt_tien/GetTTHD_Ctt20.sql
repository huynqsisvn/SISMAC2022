IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GetTTHD_Ctt20' AND type = 'P')
 DROP PROCEDURE [GetTTHD_Ctt20]

GO
 CREATE PROCEDURE [dbo].[GetTTHD_Ctt20]
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct2_ptt varchar(10),
	@In_tt int,
	@ShowDetail int,
    @cKey nvarchar(MAX)
)             
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

BEGIN  

		Declare @sSql NVARCHAR(MAX)
		DECLARE @Ma_nt0 udt_ma_nt

		SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
		IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'

		if @Ngay_ct2_ptt = ''
		   SELECT @Ngay_ct2_ptt = CONVERT(CHAR(10), GETDATE(), 112) 

		 --Xet dieu kien loc

		select 0 as a Into #DkLoc
		SET @sSql='SELECT stt_rec into #DkLoc0 from CTTT30 '+
				  'WHERE ma_tt = 0 and '+ @cKey+' and ngay_ct >= @Ngay_ct1 and ngay_ct <= @Ngay_ct2 ; ' +
				  'Exec CopyColumnFromTable ''#DkLoc0'', ''#DkLoc'' ;'+
				  'Drop table #DkLoc0'
		          
		EXECUTE sp_executesql @sSql, N'@cKey nvarchar(2000),@Ngay_ct1 smalldatetime,@Ngay_ct2 smalldatetime',
                             @cKey=@cKey,@Ngay_ct1=@Ngay_ct1,@Ngay_ct2=@Ngay_ct2
		
 
		SELECT  dbo.CTTT30.*,
				(select Ma_ct_in from dmct where 1=0) As Ma_ct_in ,
				(select Stt_ct_nkc from dmct where 1=0) AS Stt_ct_nkc,
				(select ten_kh from dmkh where 1=0) AS Ten_kh, 
				(select ten_kh from dmkh where 1=0) AS Ten_kh2, --ma_ct_in,stt_ct_nkc,ten_kh,ten_kh2,		       
		        DATEADD(day, isnull(han_tt,0), ngay_ct) AS ngay_tt0, 
				datediff(day,@Ngay_ct2_ptt,DATEADD(day, isnull(han_tt,0), ngay_ct) ) AS han_tt0, 
				ISNULL((select udt_tien from udt where 1 = 0),0)  AS t_tt11, 
				ISNULL((select udt_tien from udt where 1 = 0),0)   AS t_tt10, 
				ISNULL((select udt_tien_nt from udt where 1 = 0),0)   AS con_pt_nt, 
				ISNULL((select udt_tien from udt where 1 = 0),0)   AS con_pt, 
				ISNULL((select udt_tien from udt where 1 = 0),0)   AS da_tt 
		INTO #TmpglNkcsc		
		FROM dbo.CTTT30                 
		WHERE stt_rec in (select stt_rec from #DkLoc) ;		
 
 	--Tinh lai so tien phai tra cho cac hoa don
		SELECT  ma_kh, stt_rec_tt AS stt_rec, 
				Sum(isnull(tt_qd,0)) AS tt_qd ,
				sum(isnull(tt,0)) as tt,
				SUM(isnull(tt_qd,0)) as tt_hd_nt
		INTO #CtTt
		FROM dbo.CTTT30			
		WHERE Ma_tt = 1 AND (ngay_ct <= @Ngay_ct2_ptt)
		 and  stt_rec_tt in (SELECT stt_rec FROM #TmpglNkcsc) 
		GROUP BY ma_kh,stt_rec_tt ;				

	
    -- EXEC  [dbo].[Apttbk1] '20110101','20170516','20170516',0,'1=1'
    
		UPDATE  #TmpglNkcsc		
		SET     T_Tt_qd = isnull(cttt.T_Tt_qd,0) + isnull(T_Tt_qd0,0),
				T_Tt1 = isnull(cttt.T_Tt1,0) + isnull(T_Tt_qd0,0) * case when isnull(Ma_nt,@Ma_nt0)= @Ma_nt0 then 1 else Ty_gia end,
				T_Tt_nt1 = isnull(cttt.T_Tt_nt1,0) + case when isnull(Ma_nt,@Ma_nt0)= @Ma_nt0 then 0 else isnull(T_tt_qd0,0) end,
				T_tt10 = isnull(cttt.t_tt10,0) + isnull(T_Tt_qd0,0) * case when isnull(Ma_nt,@Ma_nt0)=@Ma_nt0 then 1 else Ty_gia end,
				T_tt11 = isnull(cttt.T_Tt11,0) + case when isnull(Ma_nt,@Ma_nt0)= @Ma_nt0 then 0 else isnull(T_tt_qd0,0) end
		FROM    #TmpglNkcsc glNkcsc  
		LEFT JOIN #CtTt cttt
					  ON glNkcsc.stt_rec = cttt.stt_rec ;
   	
   	
   		UPDATE  #TmpglNkcsc		      		    
   		SET Con_Pt_nt = isnull(T_tt_nt0,0) - isnull(T_Tt_qd,0),
			Con_Pt = isnull(T_tt0,0) - isnull(T_Tt1,0),
			Da_Tt = isnull(T_Tt_qd,0)
	
		UPDATE  #TmpglNkcsc		      		    
		SET     con_pt_nt = 0, 
				t_tt11 = 0
		WHERE   isnull(Ma_nt,@Ma_nt0)= @Ma_nt0
	
	
		UPDATE  #TmpglNkcsc		      		        
		SET Tat_toan = 0
		WHERE isnull(T_Tt_qd,0)<case when isnull(Ma_nt,@Ma_nt0)=@Ma_nt0 then isnull(T_tt0,0) else isnull(T_tt_nt0,0) end 

		UPDATE #TmpglNkcsc
		SET han_tt0 = 0
		WHERE Tat_toan = 1 ;		
		
				

		IF @In_tt = '0'
			DELETE #TmpglNkcsc WHERE Tat_Toan= 1  
		ELSE
										    
		UPDATE #TmpglNkcsc
		SET    Ma_ct_in = ct.Ma_ct_in, 
			   Stt_ct_nkc = ct.Stt_ct_nkc, 
			   Ten_kh = kh.Ten_kh, 
			   Ten_kh2 = kh.Ten_kh2
		FROM #TmpglNkcsc tmp left  join
			dbo.dmkh kh on tmp.ma_kh = kh.ma_kh left join               
			dbo.dmct ct on tmp.ma_ct = ct.ma_ct                 
	                
  		UPDATE #TmpglNkcsc
  		SET   stt_rec = stt_rec_pn 
  		WHERE isnull(dbo.trim(stt_rec_pn),'') <> ''
  			 	
  	
		select distinct	stt_rec,ma_ct,ma_ct_in,ten_kh,
    			t_tt0,t_tt1,con_pt,	han_tt0,ngay_tt0,han_tt,ma_vv,tk,ma_ct
    			ma_nt,ma_kh, ngay_ct, so_ct , left(convert(varchar,ma_tt - 1),1),
				t_tt_nt0,t_tt_nt1,t_tt11,con_pt_nt,t_tt0,t_tt1,con_pt,
				case when dbo.trim(isnull(dien_giai,''))='' then dbo.trim(isnull(ma_vv,''))
									else 
									   case when dbo.trim(isnull(ma_vv,''))='' then 
												dbo.trim(isnull(dien_giai,'')) 
											else
												dbo.trim(isnull(dien_giai,''))+' ('+dbo.trim(ma_vv)+')'
											end	                                  
									end as dien_giaii 					
   		from #TmpglNkcsc
   		order by ma_kh, ngay_ct, so_ct , left(convert(varchar,ma_tt - 1),1) ;
	   	 
 
END









