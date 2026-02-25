IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO1B' AND type = 'P')
 DROP PROCEDURE [GLSO1B]

GO






CREATE PROCEDURE [dbo].[GLSO1B] 
	@tk udt_para_ma_dm,
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@ma_dvcs udt_para_ma_dm,
	@mLan varchar(50)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @tk_con udt_para_ma_dm
	SET @tk_con = RTRIM(@tk) + '%'
	SET @ma_dvcs = RTRIM(@ma_dvcs) + '%'
	
	DECLARE @Ma_nt0 udt_para_ma_dm
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	-- lay cau truc table #Caso1 từ view v_Caso1
	SELECT *,
		   (ps_no*0) AS so_du, (ps_no_nt*0) AS so_du_nt, cast(null as int) as bold
	INTO #Caso1
	FROM v_Caso1 where 1=0

	-- Xay dung cấu trúc table #Caso1_dk_tk_ck 
	SELECT tk, 
		   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
		   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
		   (ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
		   (ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
		   (ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
		   (ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
	INTO #Caso1_dk_tk_ck
	FROM v_Caso1 where 1=0	
	
	INSERT INTO #Caso1(stt_rec,stt_ct_nkc, tk_du, tk, ten_tk_du, ten_tk_du2, ma_qs, ma_dvcs,
			  ngay_ct,  ngay_lct, ma_ct_in, so_ct, 
			  ong_ba, ma_kh, ten_kh, ten_kh2,
			  dien_giai, ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt,
			  so_du, so_du_nt, nh_dk) 
	SELECT stt_rec,Stt_ct_nkc, tk_du, tk, ten_tk , ten_tk2,  ma_qs, ma_dvcs,
		  ngay_ct, ngay_ct, ma_ct_in, so_ct, 
		  ong_ba, ma_kh, ten_kh, ten_kh2,
		  dien_giai, ma_vv, ma_ct, 
		  CASE WHEN RTRIM(ma_nt) = @Ma_nt0 THEN '' ELSE ma_nt END, 
		  CASE WHEN RTRIM(ma_nt) = @Ma_nt0 THEN NULL ELSE ty_gia END, 
		  ps_no, ps_co, ps_no_nt, ps_co_nt,
		  0, 0, nh_dk
	FROM v_Caso1
	WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
			AND tk LIKE @tk_con
			AND ma_dvcs LIKE @ma_dvcs			


	--Lấy cấu trúc của CDTK11
	DECLARE @dk_tk varchar(100)
	SET @dk_tk = 'TK LIKE ''' + @tk_con + ''' AND MA_DVCS LIKE ''' + @Ma_dvcs +''''
	
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk 
	FROM cdtk11 
	WHERE 1 = 0
	EXEC [dbo].GetSDTK_dvcs 0, @ngay_ct1, @dk_tk, 'INSERT INTO #dk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	WITH Balance
	AS
	(
		SELECT @tk AS tk,
			   du_no00 as no_dk, du_no_nt00 as no_dk_nt,
			   du_co00 as co_dk, du_co_nt00 as co_dk_nt,
			   (du_no00*0) as ps_no, (du_no_nt00*0) as ps_no_nt,
			   (du_no00*0) as ps_co, (du_no_nt00*0) as ps_co_nt
		FROM #dk WHERE tk like @tk_con
		UNION ALL
		SELECT @tk AS tk,
			   (ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
			   (ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
			   ps_no, ps_no_nt,
			   ps_co, ps_co_nt
		FROM #Caso1
	)
	INSERT INTO #Caso1_dk_tk_ck
	SELECT tk,
		   SUM(no_dk) AS no_dk, SUM(no_dk_nt) AS no_dk_nt,
		   SUM(co_dk) AS co_dk, SUM(co_dk_nt) AS co_dk_nt,
		   SUM(ps_no) AS ps_no, SUM(ps_no_nt) AS ps_no_nt,
		   SUM(ps_co) AS ps_co, SUM(ps_co_nt) AS ps_co_nt,
		   0 AS no_ck, 0 AS no_ck_nt, 
		   0 AS co_ck, 0 AS co_ck_nt
	FROM Balance
	GROUP BY tk
	
	--tính nợ đầu kỳ và cuối kỳ
	DECLARE @dk udt_tien, @dk_nt udt_tien_nt
	DECLARE @ck udt_tien,@ck_nt udt_tien_nt		
	
	UPDATE #Caso1_dk_tk_ck
	SET @dk = no_dk - co_dk,
		@dk_nt = no_dk_nt - co_dk_nt,
		@ck = @dk + ps_no - ps_co,
		@ck_nt = @dk_nt + ps_no_nt - ps_co_nt,
		no_dk = CASE WHEN @dk > 0 THEN @dk ELSE 0 END,
		co_dk = CASE WHEN @dk > 0 THEN 0 ELSE -@dk END,
		no_dk_nt = CASE WHEN @dk_nt > 0 THEN @dk_nt ELSE 0 END,
		co_dk_nt = CASE WHEN @dk_nt > 0 THEN 0 ELSE -@dk_nt END,
		no_ck = CASE WHEN @ck > 0 THEN @ck ELSE 0 END,
		co_ck = CASE WHEN @ck > 0 THEN 0 ELSE -@ck END,
		no_ck_nt = CASE WHEN @ck_nt > 0 THEN @ck_nt ELSE 0 END,
		co_ck_nt = CASE WHEN @ck_nt > 0 THEN 0 ELSE -@ck_nt END
	
	
	SELECT * , (select udt_ten_dien_giai from udt) as dien_giai1,(select udt_ten_dien_giai from udt) as dien_giai2
	INTO #o_Caso1	
	FROM #Caso1	
	ORDER BY ngay_ct ASC, ma_ct_in ASC, ma_ct ASC 	
		
	--update  #o_Caso1 set stt_ct_nkc =0
	
	SELECT 	ngay_ct AS ngay, max(ma_nt) as ma_nt,
			isnull((select ps_no from #o_Caso1 where 1=0),0) AS du_dau, 
			isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS du_dau_nt, 

			-2 AS stt_ct_nkc, 
			SUM(isnull(Ps_no,0)) AS ps_no, 
			SUM(isnull(Ps_no_nt,0)) AS ps_no_nt, 
			SUM(isnull(Ps_co,0)) AS ps_co, 
			SUM(isnull(Ps_co_nt,0)) AS ps_co_nt, 
			isnull((select ps_no from #o_Caso1 where 1=0),0) AS du_cuoi, 
			isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS du_cuoi_nt, 
			case when @mlan ='V' then
			     N'Tổng phát sinh trong ngày:'
			   else
			      N'Total arising amount:'
			   end AS dien_giai,
			N'Tổng phát sinh trong ngày:' as dien_giai1,
			N'Total arising amount:' as dien_giai2
			    		   
	INTO #tPhat_sinh				
	FROM #o_Caso1 
	GROUP BY ngay_ct 
	ORDER BY ngay_ct	
		
	UPDATE #tPhat_sinh
	SET @dk = @dk + ps_no - ps_co,
		@dk_nt = @dk_nt + ps_no_nt - ps_co_nt,
		du_cuoi = @dk,
		du_cuoi_nt = @dk_nt
	
	update 	#tPhat_sinh
	set du_dau = du_cuoi-ps_no+ps_co,
		du_dau_nt = du_cuoi_nt-ps_no_nt+ps_co_nt

		
	--	Exec [dbo].[GLSO1B] '111', '20120101', '20120730','','V'
		
		

		
	SELECT	ngay, 
			case when du_dau > 0 then du_dau else 0 end AS ps_no , 
		--    abs(du_dau) as ps_no,
			case when du_dau < 0 then - du_dau else 0 end AS ps_co , 
		--    abs(du_dau_nt) as ps_no_nt,  
			case when du_dau_nt > 0 then du_dau_nt else 0 end AS ps_no_nt , 
			case when du_dau_nt < 0 then - Du_dau_nt else 0 end AS ps_co_nt , 
			-3 AS stt_ct_nkc , ma_nt,
			(select udt_ten_dien_giai from udt) as dien_giai,                    		 
			(select udt_ten_dien_giai from udt) as dien_giai1,
			(select udt_ten_dien_giai from udt) as dien_giai2
	INTO  #tDau_ky
	FROM #tPhat_sinh
	
	-- select * from #tDau_ky ,'Minh' as aaa
	
	
	UPDATE #tDau_ky
	SET 	 dien_giai = case when @mLan = 'V' then
				            N'Số dư ' + case when Ps_no > 0 then N'nợ ' 
				                            when Ps_Co > 0 then N'có '  
				                            else '' end + N'đầu ngày:' 
                         else
                            N'Opening ' + case when Ps_no > 0 then 'debit ' 
                                              when Ps_Co > 0 then 'credit ' 
                                              else '' end +'balance:'
						 end ,
			 dien_giai1 = N'Số dư ' + case when Ps_no > 0 then N'nợ ' 
				              when Ps_Co > 0 then N'có ' 
				              else '' end + N'đầu ngày:',	
			 dien_giai2 = N'Opening ' + case when Ps_no > 0 then 'debit' 
                                when Ps_Co > 0 then 'credit' 
                                else '' end +' balance:'        
 
		SELECT  ngay, 
		--	abs(du_cuoi) as ps_no,		 
		--	abs(du_cuoi_nt) as ps_no_nt,  
				case when isnull(du_cuoi,0) > 0 then isnull(du_cuoi,0) else 0 end AS ps_no , 
				case when isnull(du_cuoi,0) < 0 then - isnull(du_cuoi,0) else 0 end AS ps_co , 
				case when isnull(du_cuoi_nt,0) > 0 then isnull(du_cuoi_nt,0) else 0 end AS ps_no_nt , 
				case when isnull(du_cuoi_nt,0) < 0 then - isnull(du_cuoi_nt,0) else 0 end AS ps_co_nt , 
				-1 AS stt_ct_nkc, 
			(select udt_ten_dien_giai from udt) as dien_giai,                    		 
			(select udt_ten_dien_giai from udt) as dien_giai1,
			(select udt_ten_dien_giai from udt) as dien_giai2			                           		
		INTO  #tCuoi_ky
	    FROM #tPhat_sinh
	 
	 	UPDATE #tCuoi_ky
	    SET 	dien_giai = case when @mLan = 'V' then
					            N'Số dư ' + case when Ps_no > 0 then N'nợ ' 
					                            when Ps_Co > 0 then N'có '					                             
					                            else '' end + N'cuối ngày:' 
	                        else
	                            N'Closing ' + case when Ps_no > 0 then 'debit ' 
	                                              when Ps_Co > 0 then 'credit ' 
	                                              else '' end +'balance:' 
	                        end,
	             dien_giai1=  N'Số dư ' + case when Ps_no > 0 then N'nợ ' 
				                   when Ps_Co > 0 then N'có ' 
				                   else '' end + N'cuối ngày:',
				                            			 
				 dien_giai2 =  N'Closing ' + case when Ps_no > 0 then 'debit ' 
                                     when Ps_Co > 0 then 'credit ' 
                                     else '' end +'balance:'    
                                                                
		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai, dien_giai1, dien_giai2,ps_no,ps_co,ps_no_nt,ps_co_nt, bold)
		select ngay,stt_ct_nkc,dien_giai,upper(dien_giai1), upper(dien_giai2),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),1
		from #tDau_ky		

		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,ps_no_nt,ps_co_nt,bold)
		select ngay,stt_ct_nkc,dien_giai,upper(dien_giai1), upper(dien_giai2),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),1
		from #tPhat_sinh

		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,ps_no_nt,ps_co_nt,bold)
		select ngay,stt_ct_nkc,dien_giai,upper(dien_giai1), upper(dien_giai2),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),1
		from #tCuoi_ky
		 
		update #o_Caso1
			set ten_tk_du = b.ten_tk, ten_tk_du2 = b.ten_tk2
			from #o_Caso1 a left join dmtk b on a.tk_du = b.tk
			where a.tk_du is not null
-- Exec [dbo].[GLSO1B] '111', '20120714', '20120714','','V'
		          
 		SELECT case when ma_ct in ('PT1','BC1') then ltrim(so_ct) else '' end as so_ct_thu,
 				case when ma_ct in ('PC1','BN1') then ltrim(so_Ct) else '' end as so_ct_chi, * 
 		 FROM #o_Caso1 order by ngay_ct, stt_ct_nkc, so_ct,nh_dk, ps_co_nt, ps_co
        
		SELECT * FROM #tDau_ky order by ngay		   

	 
END



