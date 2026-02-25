IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CAKUTV' AND type = 'P')
 DROP PROCEDURE [CAKUTV]

GO




CREATE PROCEDURE [dbo].[CAKUTV]	 
	@ngay_ct1 varchar(16),
	@ngay_ct2 varchar(16),
	@advance nvarchar(max)
AS
--  Exec [CAKUTV] '20120101','20120830',' 1=1 AND ma_dvcs like ''CTY%'' AND (nh_vv1 like N''%NHOM1%'')  AND( ma_hd like N''%123%'')'

SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
 
	SET @advance = @advance + ' AND isnull(dbo.trim(ma_ku),'''') != ''''';
	DECLARE @cmd nvarchar(MAX)
	DECLARE @ngay_ct0 udt_ngay_ct
	
	select @ngay_ct0 = dbo.GetStartDate(cast (@ngay_ct1 as smalldatetime))
 
  --select dbo.GetStartDate(cast('20120808' as smalldatetime))
 
 --Lay so du dau	
	SELECT 0 as a INTO #dudau1
	SET @cmd='SELECT tk, ma_ku,
				ps_co as du_co, 
				ps_co_nt as du_co_nt,
				ps_no as du_no , 
				ps_no_nt as du_no_nt
			INTO #dudau1_tmp
			FROM v_cakutv
			WHERE (ngay_ct BETWEEN ''' + dbo.trim(dbo.DTOS(@ngay_ct0))+ ''' AND ''' + dbo.trim(dbo.DTOS(DateAdd(day, -1, @ngay_ct1))) + ''') and ' + @advance + ';
			exec [CopyColumnFromTable] ''#dudau1_tmp'',''#dudau1'''
	
 	EXECUTE sp_executesql @cmd
 	
 	print @advance
  	
	SELECT 0 as a INTO #kudk
	SET @cmd=  'SELECT tk, ma_ku, 
						du_co00 as du_co, 
						du_co_nt00 as du_co_nt,
						du_no00 as du_no, 
						du_no_nt00 as du_no_nt
				INTO #kudk_tmp
				FROM v_cdku
				WHERE ' + @advance + ' AND nam = '''+ cast(YEAR(@ngay_ct0) as char(4)) + ''';		
				exec [CopyColumnFromTable] ''#kudk_tmp'',''#kudk'';DROP TABLE #kudk_tmp;'

	EXEC (@cmd)
	
 	--  Exec [CAKUTV] '20120801','20120831',' 1=1 AND tk like ''311%'' and ma_ku like ''KHCV05%'' AND ma_dvcs like ''CTY%'''

  
 
 
	INSERT INTO #dudau1
		SELECT * FROM #kudk
		
														

	SELECT identity(int,1,1) as stt, tk,  ma_ku,
			SUM(du_co - du_no) as du_dau, 
			SUM(du_co_nt - du_no_nt) as du_dau_nt
	INTO #dudau			
	FROM #dudau1
	GROUP BY tk, ma_ku
	ORDER BY tk,ma_ku
	
	--Bang chi tiet nhat

	SELECT 0 as a INTO #glnkcsct
	SET @cmd = 'SELECT CAST(NULL AS INT) stt1,ROW_NUMBER() OVER(PARTITION BY ma_ku  ORDER BY tk ASC) as stt2, tk,MAX(tk_du) as tk_du, 
				ten_ku as ten_tk,
				ten_ku2 as ten_tk2,
				ma_ku, 
				ma_ku as tkhoan_ku,
				MAX(ma_kh) as ma_kh,
				MAX(ten_kh) as ten_kh,
				MAX(ten_kh2) as ten_kh2,
				MAX(ma_vv) as ma_vv,
				MAX(ma_hdm) as so_dhm,
				MAX(ma_ct) as ma_ct,
				cast(2 as int) as ftag,
				ngay_ct,so_ct,
				ISNULL((select du_dau from #dudau where 1=0),0) AS du_dau ,
				ISNULL((select du_dau_nt from #dudau where 1=0),0) AS du_dau_nt ,
				SUM(Ps_no) AS ps_no,
				SUM(Ps_co) AS ps_co,
				SUM(Ps_no_nt) AS ps_no_nt,
				SUM(Ps_co_nt) AS ps_co_nt, 
				ISNULL((select du_dau from #dudau where 1=0),0) AS du_cuoi,
				ISNULL((select du_dau_nt from #dudau where 1=0),0) AS du_cuoi_nt, 	
				ISNULL((select udt_ngay_ct from udt where 1=0),null) as ngay_ku1,
				ISNULL((select udt_ngay_ct from udt where 1=0),null) as ngay_ku2,
				MAX(dien_giai) as dien_giai	,
				ma_qs,
				ma_dvcs
		INTO #glnkcsct_tmp
		FROM v_cakutv
		WHERE (ngay_ct BETWEEN ''' + @ngay_ct1 + ''' AND ''' + @ngay_ct2 + ''') AND ' + @advance + '
		GROUP BY tk, ma_ku,ten_ku,ten_ku2, ngay_ct,so_ct,ma_qs,ma_dvcs
		ORDER BY ma_dvcs,ma_ku, tk,  ngay_ct,so_ct;
		exec [CopyColumnFromTable] ''#glnkcsct_tmp'',''#glnkcsct'''
	

	EXEC (@cmd)



	--UPDATE #glnkcsct 
	--	SET ten_tk = dbo.Trim(dien_giai),
	--		ten_tk2 = dbo.Trim(dien_giai)
											
	DECLARE @i int
	DECLARE @n int
	DECLARE @_tk udt_para_ma_dm
	DECLARE @_ma_ku udt_para_ma_dm
	DECLARE @_du_dau udt_tien
	DECLARE @_du_dau_nt udt_tien_nt
	
	SET @_du_dau = 0
	SET @_du_dau_nt = 0
	set @_tk =''
	set @_ma_ku = ''

	
	SELECT @n = count(*)
		FROM #glnkcsct
	SET @i = 1
	WHILE @i <= @n
	BEGIN
		DECLARE @tkTmp udt_para_ma_dm
		DECLARE @ma_kuTmp udt_para_ma_dm
		DECLARE @ps_co udt_tien
		DECLARE @ps_no udt_tien
		DECLARE @ps_co_nt udt_tien_nt
		DECLARE @ps_no_nt udt_tien_nt
		
		SELECT  @tkTmp = tk, @ma_kuTmp = ma_ku,
				@ps_co = ps_co, @ps_co_nt = ps_co_nt,
				@ps_no = ps_no, @ps_no_nt = ps_no_nt
			FROM #glnkcsct
			WHERE stt2 = @i
		        
		IF @tkTmp <> @_tk OR @ma_kuTmp <> @_ma_ku
		BEGIN
			SET @_tk = @tkTmp
			SET @_ma_ku = @ma_kuTmp
			SET @_du_dau = 0
			SET @_du_dau_nt = 0
			--SELECT @_du_dau = du_dau, @_du_dau_nt = du_dau_nt
			--	FROM #glnkcsct
			--	WHERE stt = @i 
			select @_du_dau = du_dau, @_du_dau_nt = du_dau_nt
	        from #dudau
	        where tk = @_tk and ma_ku = @_ma_ku
	        
	   	--  Exec [CAKUTV] '20120801','20120831',' 1=1 AND tk like ''311%'' and ma_ku like ''KHCV05%'' AND ma_dvcs like ''CTY%'''
       
	
		END		
		
		UPDATE #glnkcsct
			SET du_dau = isnull(@_du_dau,0),
				du_dau_nt= isnull(@_du_dau_nt,0)
			WHERE  stt2 = @i  
		
		SET @_du_dau = (@_du_dau - @ps_no + @ps_co)
		SET @_du_dau_nt = (@_du_dau_nt  - @ps_no_nt+ @ps_co_nt)
		
		UPDATE #glnkcsct 
			SET du_cuoi = isnull(@_du_dau,0),
				du_cuoi_nt = isnull(@_du_dau_nt,0)
		WHERE stt2 = @i   
			
		SET @i = @i + 1
	END
		

--Group theo tk, ma_ku
	SELECT ma_dvcs, ma_ku,
		   isnull((select du_dau from #glnkcsct where 1=0),0) as du_dau,
		   isnull((select du_dau_nt from #glnkcsct where 1=0),0) as du_dau_nt,
		   SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
		   SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
		   isnull((select du_cuoi from #glnkcsct where 1=0),0) as du_cuoi,
		   isnull((select du_cuoi_nt from #glnkcsct where 1=0),0) as du_cuoi_nt
	INTO #tkku1
	FROM #glnkcsct
	GROUP BY ma_dvcs,ma_ku

								 

	--INSERT INTO #tkku1 (ma_ku,du_dau,du_dau_nt,ps_no,ps_no_nt, ps_co,ps_co_nt,du_cuoi,du_cuoi_nt)
	--SELECT ma_ku,isnull(du_dau,0),isnull(du_dau_nt,0),0,0,0,0,0,0
	--FROM #dudau
	
 
	
	SELECT ROW_NUMBER() OVER(ORDER BY ma_dvcs,ma_ku ASC) as stt1,
			(select udt_ten_dien_giai from udt) as ten_tk,
			ma_dvcs,ma_ku,
			CAST(1 as int) as ftag,
			(select udt_ma_ku from udt) as tkhoan_ku,
			(select udt_ten_dien_giai from udt) as ten_tk2,
			ISNULL((select udt_ngay_ct from udt where 1=0),null) as ngay_ku1,
			ISNULL((select udt_ngay_ct from udt where 1=0),null) as ngay_ku2,
			SUM(du_dau) as du_dau, SUM(du_dau_nt) as du_dau_nt,
			SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt,
			SUM(du_dau + ps_co - ps_no) as du_cuoi,
			SUM(du_dau_nt + ps_co_nt - ps_no_nt) as du_cuoi_nt
		INTO #tkku
		FROM #tkku1
		GROUP BY ma_dvcs,ma_ku
	
	
	UPDATE a
		SET ten_tk = b.ten_ku,
			ten_tk2 = b.ten_ku2,
			ngay_ku1 = b.ngay_ku1,
			ngay_ku2 = b.ngay_ku2
		FROM #tkku a, dmku b
		WHERE a.ma_ku = b.ma_ku
	
 	UPDATE #tkku
		SET tkhoan_ku = ma_ku
	-----

-- Group theo Tai khoan
	--SELECT tk, MAX(ten_tk) as ten_tk, MAX(ten_tk2) as ten_tk2, MAX(tkhoan_ku) as tkhoan_ku,
	--		CAST(0 as int) as ftag,
	--		SUM(du_dau) as du_dau,
	--		SUM(du_dau_nt) as du_dau_nt,
	--		SUM(ps_no) as ps_no,
	--		SUM(ps_no_nt) as ps_no_nt,
	--		SUM(ps_co) as ps_co,
	--		SUM(ps_co_nt) as ps_co_nt,
	--		SUM(du_cuoi) as du_cuoi,
	--		SUM(du_cuoi_nt)as du_cuoi_nt
	--	INTO #tktmp
	--	FROM #tkku
	--	GROUP BY tk
		
		
		
	--UPDATE a
	--	SET ten_tk = b.ten_tk,
	--		ten_tk2 = b.ten_tk2			
	--	FROM #tktmp a, dmtk b
	--	WHERE a.tk = b.tk
	--UPDATE #tktmp
	--	SET tkhoan_ku = tk
		-----
	----
	--151022145702 bỏ group
	--INSERT INTO #glnkcsct (tk,ten_tk,ten_tk2,tkhoan_ku,ftag,du_dau,du_dau_nt,ps_no,ps_no_nt,ps_co,ps_co_nt,du_cuoi,du_cuoi_nt)
	--	SELECT tk,ten_tk,ten_tk2,tkhoan_ku,ftag,isnull(du_dau,0),isnull(du_dau_nt,0),ps_no,ps_no_nt,ps_co,ps_co_nt,du_cuoi,du_cuoi_nt 
	--	FROM #tktmp
	
	
	
	INSERT INTO #glnkcsct (stt1,ma_dvcs,ten_tk,ma_ku,ftag,tkhoan_ku,ten_tk2,ngay_ku1,ngay_ku2,du_dau,du_dau_nt,ps_no,ps_no_nt,ps_co,ps_co_nt,du_cuoi,du_cuoi_nt)
		SELECT stt1,ma_dvcs,ten_tk,ma_ku,ftag,tkhoan_ku,ten_tk2,ngay_ku1,ngay_ku2,du_dau,du_dau_nt,ps_no,ps_no_nt,ps_co,ps_co_nt,du_cuoi,du_cuoi_nt 
		FROM #tkku
	--http://forum.fast.com.vn/showthread.php?t=13483
	DELETE #glnkcsct WHERE 
	 (du_dau = 0 AND ps_co = 0 and ps_no = 0)
	
	SELECT * from #glnkcsct
		 ORDER BY ma_dvcs,ma_ku,tk,stt2
		
	----#BRW#
	--SELECT * FROM #tktmp
END

--  Exec [CAKUTV] '20120101','20120830',' 1=1 AND  AND ma_dvcs like ''CTY%'''

