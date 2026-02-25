IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO1BA' AND type = 'P')
 DROP PROCEDURE [GLSO1BA]

GO
 CREATE PROCEDURE [dbo].[GLSO1BA] 
	@tk udt_para_ma_dm,
	@ngay_ct1 udt_ngay_ct,
	@ngay_ct2 udt_ngay_ct,
	@ma_dvcs udt_para_ma_dm,
	@mLan varchar(50)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @tk_con udt_para_ma_dm
	SET @tk_con = @tk + '%'
	SET @ma_dvcs = @ma_dvcs + '%'
	
	DECLARE @Ma_nt0 udt_ma_nt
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
	
	INSERT INTO #Caso1(stt_rec,stt_ct_nkc, tk_du, tk, ten_tk_du, ten_tk_du2, 
			  ngay_ct,  ngay_lct, ma_ct_in, so_ct, 
			  ong_ba, ma_kh, ten_kh, ten_kh2,
			  dien_giai, ma_vv, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt,
			  so_du, so_du_nt) 
	SELECT stt_rec,max(Stt_ct_nkc), MAX(tk_du), MAX(tk), MAX(ten_tk) , MAX(ten_tk2), 
		  MAX(ngay_ct), MAX(ngay_ct), MAX(ma_ct_in), MAX(so_ct), 
		  MAX(ong_ba), MAX(ma_kh), MAX(ten_kh), MAX(ten_kh2),
		  MAX(dien_giai), MAX(ma_vv), MAX(ma_ct), 
		  CASE WHEN RTRIM(MAX(ma_nt)) = @Ma_nt0 THEN '' ELSE MAX(ma_nt) END, 
		  CASE WHEN RTRIM(MAX(ma_nt)) = @Ma_nt0 THEN NULL ELSE MAX(ty_gia) END, 
		  SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt),
		  0, 0
	FROM v_Caso1
	WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
			AND tk LIKE @tk_con
			AND ma_dvcs LIKE @ma_dvcs
			
	GROUP BY stt_rec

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
	DECLARE @dk udt_tien,@dk_nt udt_tien_nt
	DECLARE @ck udt_tien, @ck_nt udt_tien_nt
	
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
			 , (select udt_ten_dien_giai from udt) as dien_giai3,(select udt_ten_dien_giai from udt) as dien_giai4			 
			 ,isnull((select ps_no from #o_Caso1 where 1=0),0) AS sum_du_dau 
			 ,isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS sum_du_dau_nt 			 
			 ,isnull((select ps_no from #o_Caso1 where 1=0),0) AS sum_du_cuoi 
			 ,isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS sum_du_cuoi_nt 
			 
	INTO #o_Caso1	
	FROM #Caso1	
	ORDER BY ngay_ct ASC, ma_ct_in ASC, ma_ct ASC 	
		
	update  #o_Caso1 set stt_ct_nkc =0
	
	SELECT 	ngay_ct AS ngay, 
			isnull((select ps_no from #o_Caso1 where 1=0),0) AS du_dau, 
			isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS du_dau_nt, 
			2 AS stt_ct_nkc, 
			SUM(Ps_no) AS ps_no, 
			SUM(Ps_no_nt) AS ps_no_nt, 
			SUM(Ps_co) AS ps_co, 
			SUM(Ps_co_nt) AS ps_co_nt, 
			isnull((select ps_no from #o_Caso1 where 1=0),0) AS du_cuoi, 
			isnull((select ps_no_nt from #o_Caso1 where 1=0),0) AS du_cuoi_nt, 
			case when @mlan ='V' then
			     N'Tổng phát sinh trong ngày:'
			   else
			      N'Total in period:'
			   end AS dien_giai,
			N'Tổng phát sinh trong ngày:' as dien_giai1,
			N'Total in period:' as dien_giai2,
			N'' as ten_du_dau ,
			N'' as ten_du_dau2,
			N'' as ten_du_cuoi ,
			N'' as ten_du_cuoi2
			    		   
	INTO #tPhat_sinh				
	FROM #o_Caso1 
	GROUP BY ngay_ct 
		
		
	UPDATE #tPhat_sinh
	SET @dk = @dk + ps_no - ps_co,
		@dk_nt = @dk_nt + ps_no_nt - ps_co_nt,
		du_cuoi = @dk,
		du_cuoi_nt = @dk_nt
	
	update 	#tPhat_sinh
	set du_dau = du_cuoi-ps_no+ps_co,
		du_dau_nt = du_cuoi_nt-ps_no_nt+ps_co_nt

		
	--	Exec [dbo].[GLSO1B] '111', '20120101', '20120730','','E'
		
		
	SELECT	ngay, 
			case when du_dau > 0 then du_dau else 0 end AS ps_no , 
			case when du_dau < 0 then - du_dau else 0 end AS ps_co , 
			case when du_dau_nt > 0 then du_dau_nt else 0 end AS ps_no_nt , 
			case when du_dau_nt < 0 then - Du_dau_nt else 0 end AS ps_co_nt , 
			1 AS stt_ct_nkc, 
			case when @mLan = 'V' then
				            N'Số dư ' + case when Ps_no > 0 then N'nợ' 
				                            when Ps_Co > 0 then N'có' 
				                            else '' end + N' đầu ngày:' 
                         else
                            N'Opening ' + case when Ps_no > 0 then 'debit' 
                                              when Ps_Co > 0 then 'credit' 
                                              else '' end +' balance:'
						 end as dien_giai,
			 N'Số dư ' + case when Ps_no > 0 then N'nợ' 
				              when Ps_Co > 0 then N'có' 
				              else '' end + N' đầu ngày:' as dien_giai1,	
			 N'Opening ' + case when Ps_no > 0 then 'debit' 
                                when Ps_Co > 0 then 'credit' 
                                else '' end +' balance:' as 	dien_giai2                            		 
		INTO  #tDau_ky
		FROM #tPhat_sinh
	
 
		SELECT  ngay, 
				case when du_cuoi > 0 then du_cuoi else 0 end AS ps_no , 
				case when du_cuoi < 0 then -du_cuoi else 0 end AS ps_co , 
				case when du_cuoi_nt > 0 then du_cuoi_nt else 0 end AS ps_no_nt , 
				case when du_cuoi_nt < 0 then -du_cuoi_nt else 0 end AS ps_co_nt , 
				3 AS stt_ct_nkc, 
				case when @mLan = 'V' then
					            N'Số dư ' + case when Ps_no > 0 then N'nợ' 
					                            when Ps_Co > 0 then N'có' 
					                            else '' end + N' cuối ngày:' 
	                        else
	                            N'Closing ' + case when Ps_no > 0 then 'debit' 
	                                              when Ps_Co > 0 then 'credit' 
	                                              else '' end +' balance:' 
	                        end   as dien_giai,
	              N'Số dư ' + case when Ps_no > 0 then N'nợ' 
				                   when Ps_Co > 0 then N'có' 
				                   else '' end + N' cuối ngày:' as dien_giai1 ,
				                            			 
				  N'Closing ' + case when Ps_no > 0 then 'debit' 
                                     when Ps_Co > 0 then 'credit' 
                                     else '' end +' balance:'   as dien_giai2                                		
		INTO  #tCuoi_ky
	    FROM #tPhat_sinh
	 
		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai, dien_giai1, dien_giai2, ps_no,ps_co, bold)
		select ngay,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,1
		from #tDau_ky
		

		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,bold)
		select ngay,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,1
		from #tPhat_sinh

		insert into #o_Caso1(ngay_ct,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,bold)
		select ngay,stt_ct_nkc,dien_giai,dien_giai1, dien_giai2,ps_no,ps_co,1
		from #tCuoi_ky
		
		update #o_Caso1
		set a.sum_du_dau = b.ps_no,
		    a.sum_du_dau_nt = b.ps_co,
		    a.dien_giai1 = upper(b.dien_giai1),
		    a.dien_giai2 = upper(b.dien_giai2)
        from  #o_Caso1 a left join #tDau_ky b
                  on a.ngay_lct = b.ngay
                  

		
-- Exec [dbo].[GLSO1BA] '111', '20120101', '20120730','','E'
		SELECT * FROM #o_Caso1 order by ngay_ct, stt_ct_nkc, so_ct

		SELECT * FROM #tDau_ky order by ngay		   

	
END


