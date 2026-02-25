IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH5_3' AND type = 'P')
 DROP PROCEDURE [SOTH5_3]

GO

--Exec [dbo].[SOTH5_3] 1,4,'20150901','tk LIKE ''131%'' AND ma_kh LIKE ''%'''
 CREATE PROCEDURE [dbo].[SOTH5_3]
	@Kieu_bc char(1),
	@Ky_bc int,  
	@Ngay_ct00 udt_ngay_ct, 
	@advance nvarchar(MAX)=''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT IDENTITY(int,1,1) as stt, (SELECT udt_ten_dien_giai from udt) AS ky, ps_no,ps_co,
		ps_no as no_dk, ps_co as co_dk, ps_no as no_ck, ps_co as co_ck,ps_no_nt,ps_co_nt,
		ps_no_nt as no_dk_nt, ps_co_nt as co_dk_nt, ps_no_nt as no_ck_nt, ps_co_nt as co_ck_nt
			INTO #SOTH5_3_CT
	FROM v_SOTH5_3
	WHERE 1= 0
	
	DECLARE @cmd nvarchar(max)
	declare @d1 udt_ngay_ct,@d2 udt_ngay_ct
	declare @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	declare @i int
	
	set @i = 1
    set @d1 = @Ngay_ct00	
    
	while  @i<= @Ky_bc		
	begin
		IF @Kieu_bc = '1' --Ngay
		  begin
			set @d2 =DateAdd(dd, 1, @d1)
		  end	
		else if @Kieu_bc = '2' -- Tuan
		  begin
			set @d2 = DateAdd(dd, 7, @d1)
		  end		
		else if @Kieu_bc = '3' -- Thang
		  begin
			set @d2 = DateAdd(mm, 1, @d1)		 	 
		  end	
		else if @Kieu_bc = '4' -- Quy
		  begin	
			set @d2 =  DateAdd(mm, 3, @d1)    
		  end	
		else if @Kieu_bc = '5' -- Nua nam
		  begin
			set @d2 =  DateAdd(mm, 6, @d1)  
		  end	
	  else if @Kieu_bc = '6' -- Nua nam
		  begin
			set @d2 =  DateAdd(mm, 12, @d1)  
		  end	
	    --SET @Ngay_ct2  =  @d2
 	    
 	    SET @Ngay_ct1 = @d1
		SET @Ngay_ct2 = DateAdd(dd, -1, @d2)                
        SET @d1 = @d2 
        
        

		SET @cmd = 'INSERT INTO #SOTH5_3_CT(ky, ps_no,ps_co,
		ps_no_nt,ps_co_nt)
			SELECT CASE WHEN '''+@Kieu_bc+''' = ''1'' THEN '''+REPLACE(CONVERT(CHAR(10), @Ngay_ct1, 103),'/','-')+''' ELSE  '''+REPLACE(CONVERT(CHAR(10), @Ngay_ct1, 103),'/','-')+''' + '' -> '' + '''+REPLACE(CONVERT(CHAR(10), @Ngay_ct2, 103),'/','-')+''' END,
			SUM(ps_no), SUM(ps_co),
			SUM(ps_no_nt), SUM(ps_co_nt)
		FROM v_SOTH5_3
		WHERE ngay_ct >= ''' + CONVERT(CHAR(10), @Ngay_ct1, 112) + ''' 
			AND ngay_ct <= ''' + CONVERT(CHAR(10), @Ngay_ct2, 112) + '''
			--AND (ma_ct = ''HDA'' OR ma_ct = ''HDX'' OR ma_ct = ''HD3'' OR ma_ct = ''PNF'')150928144348
			AND ' + @advance + ';'
		PRINT @cmd
		
		EXEC sp_executesql @cmd
		set @i = @i + 1;
	END
	SELECT  ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dk
	FROM cdkh11
	WHERE 1 = 0
	exec [GetSDKH_DVCS] 0, @Ngay_ct00, @advance, 'INSERT INTO #dk'
	
	DECLARE @Du_ck udt_tien, @Du_ck_nt udt_tien_nt
	SELECT @Du_ck = SUM(du_no00 - du_co00), @Du_ck_nt = SUM(du_no_nt00 - du_co_nt00)
		FROM #dk
	SET @Du_ck = ISNULL(@Du_ck, 0)
	SET @Du_ck_nt = ISNULL(@Du_ck_nt, 0)
	
	UPDATE #SOTH5_3_CT
		SET @Du_ck = no_ck = ISNULL(@Du_ck,0) + ISNULL(ps_no,0) - ISNULL(ps_co,0),
		@Du_ck_nt = no_ck_nt = ISNULL(@Du_ck_nt,0) + ISNULL(ps_no_nt,0) - ISNULL(ps_co_nt,0),
		no_dk = ISNULL(@Du_ck,0) - ISNULL(ps_no,0) + ISNULL(ps_co,0), 
		no_dk_nt = ISNULL(@Du_ck_nt,0) - ISNULL(ps_no_nt,0) + ISNULL(ps_co_nt,0)
		
	UPDATE #SOTH5_3_CT
	SET no_dk = CASE WHEN no_dk > 0 THEN no_dk ELSE 0 END,
		no_dk_nt = CASE WHEN no_dk_nt > 0 THEN no_dk_nt ELSE 0 END,
		co_dk = CASE WHEN no_dk < 0 THEN -no_dk ELSE 0 END,
		co_dk_nt = CASE WHEN no_dk_nt < 0 THEN -no_dk_nt ELSE 0 END,
		no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
		no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END,
		co_ck = CASE WHEN no_ck < 0 THEN -no_ck ELSE 0 END,
		co_ck_nt = CASE WHEN no_ck_nt < 0 THEN -no_ck_nt ELSE 0 END
	-- table chi tiet
	SELECT *
	FROM #SOTH5_3_CT
END

--exec SOTH1 '20140101', '20141231', 1, 'ma_gd = 1'

