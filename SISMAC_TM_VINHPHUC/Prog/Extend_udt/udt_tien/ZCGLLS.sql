IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCGLLS' AND type = 'P')
 DROP PROCEDURE [ZCGLLS]

GO
 CREATE PROCEDURE [dbo].[ZCGLLS]
	@nam udt_nam,
	@Ky int,
	@ma_vv udt_para_ma_dm,
	@user_id udt_user_id
AS
BEGIN
	declare @ngay_ct1 varchar(8), @ngay_ct2 varchar(8)
	SELECT @ngay_ct1 = CAST(@Nam as varchar(4)) + dbo.[PADL](CAST(@Ky as varchar(2)),2,'0') +  dbo.[PADL](CAST(DAY(ngay_dn) as varchar(2)),2,'0')
	FROM dmstt
	SELECT @ngay_ct2 =  CONVERT(varchar(8), DATEADD(DAY,-1,DATEADD(MONTH,1,cast(@ngay_ct1 as smalldatetime))),112)
	SELECT ngay_ct,so_ct,ma_vv, ISNULL(tien_cdt,0) AS tien_ct, ISNULL(tien_cdt_nt,0) AS tien_ct_nt,
			ISNULL(tien_giu,0) as tien_giu, ISNULL(tien_giu_nt,0) as tien_giu_nt,ISNULL(tien_cdt,0) - ISNULL(tien_giu,0) AS tien_sd,ISNULL(tien_cdt_nt,0) - ISNULL(tien_giu_nt,0) AS tien_sd_nt, ISNULL(tien_tu,0) AS tien_tu, ISNULL(tien_tu_nt,0) AS tien_tu_nt,'XXXXXXXXXXXX' AS fsort
			INTO #gldk_dn
	FROM zccdls 
	WHERE ma_vv LIKE @ma_vv AND Ngay_ct = DATEADD(DAY,-1,cast(@ngay_ct1 as smalldatetime))
	ORDER BY ngay_ct,so_ct
	DECLARE @Tk_no udt_tk_list, @Tk_co udt_tk_list
	SELECT @tk_no ='', @tk_co = ''
	SELECT @tk_no = @tk_no + CASE WHEN @tk_no NOT LIKE '' THEN ',' ELSE '' END  + tk_no,
			@tk_co = @tk_co + CASE WHEN @tk_co NOT LIKE '' THEN ',' ELSE '' END  + tk_co
	FROM zcctls
	WHERE ten LIKE 'TIEN_CT'
	
	DECLARE @key varchar(max), @key_a varchar(max)
	SELECT @key_a = 'a.ps_no != 0'
	IF @tk_no NOT LIKE ''
	BEGIN
		SELECT @key_a = @key_a + ' AND ( a.tk LIKE ''' + replace(replace(@tk_no,', ','%'' OR a.tk LIKE '''),',','%'' OR a.tk LIKE ''') +'%'' )'
	END
	IF @tk_co NOT LIKE ''
	BEGIN
		SELECT @key_a = @key_a + ' AND ( a.tk_du LIKE ''' + replace(replace(@tk_co,', ','%'' OR a.tk_du LIKE '''),',','%'' OR a.tk_du LIKE ''') +'%'' )'
	END
	SELECT 'tl_ls' + dbo.[PADL](CAST(@Ky as varchar(2)),2,'0') AS tl_ls, tl_gl/100 AS tl_gl, ma_vv
		INTO #Dmls_tmp
	FROM dmls
	WHERE ma_vv LIKE @ma_vv AND nam = @Nam
	--Tính phát sinh trong kỳ
	SELECT a.stt_rec, a.ngay_ct, a.so_ct, a.ma_vv, a.ps_no AS tien_ct, a.ps_no_nt AS tien_ct_nt,
			a.ps_no*b.tl_gl AS tien_giu, a.ps_no_nt*b.tl_gl AS tien_giu_nt,
			a.ps_no*0 AS tien_tu,a.ps_no_nt*0 AS tien_tu_nt,
			a.ps_no*0 AS tien_sd,a.ps_no_nt*0 AS tien_sd_nt,
			a.ps_no*0 AS chenh_lech, a.ps_no_nt*0 AS chenh_lech_nt,
			a.ps_no*0 AS lai_suat,0 AS so_ngay,
			a.ps_no*0 AS tien_lai, a.ps_no_nt*0 AS tien_lai_nt,
			a.dien_giai, a.ma_ct, a.so_ct as fsort
			INTO #glNkcsc
	FROM ct00 a, #Dmls_tmp b
	WHERE 1 = 0
	EXEC('INSERT intO #glNkcsc
			SELECT a.stt_rec, a.ngay_ct, a.so_ct, a.ma_vv, a.ps_no,a.ps_no_nt,
				a.ps_no*b.tl_gl,a.ps_no_nt*b.tl_gl,
				a.ps_no*0,a.ps_no_nt * 0,
				a.ps_no*0,a.ps_no_nt*0,
				a.ps_no*0,a.ps_no_nt*0,
				a.ps_no*0,0,
				a.ps_no*0,a.ps_no_nt*0,
				a.dien_giai, a.ma_ct, a.so_ct
			FROM ct00 a, #Dmls_tmp b
			WHERE ' + @key_a + ' AND (a.ngay_ct BETWEEN '''+@ngay_ct1+''' AND '''+@ngay_ct2+''') AND a.ma_vv LIKE '''+@ma_vv+''' AND a.ma_vv = b.ma_vv')
	
	SELECT @tk_no ='', @tk_co = ''
	SELECT @tk_no = @tk_no + CASE WHEN @tk_no NOT LIKE '' THEN ',' ELSE '' END  + tk_no,
			@tk_co = @tk_co + CASE WHEN @tk_co NOT LIKE '' THEN ',' ELSE '' END  + tk_co
	FROM zcctls
	WHERE ten LIKE 'TIEN_TU'
	SELECT @key = 'ps_no != 0'
	IF @tk_no NOT LIKE ''
	BEGIN
		SELECT @key = @key + ' AND ( tk LIKE ''' + replace(replace(@tk_no,', ','%'' OR tk LIKE '''),',','%'' OR tk LIKE ''') +'%'' )'
	END
	IF @tk_co NOT LIKE ''
	BEGIN
		SELECT @key = @key + ' AND ( tk_du LIKE ''' + replace(replace(@tk_co,', ','%'' OR tk_du LIKE '''),',','%'' OR tk_du LIKE ''') +'%'' )'
	END
	--Tính phát sinh trong kỳ
	SELECT stt_rec, 
				ngay_ct, 
				so_ct, 
				ma_vv, 
				ps_no AS tien_tu,
				ps_no_nt AS tien_tu_nt,
				ps_no*0 AS tien_giu,
				ps_no_nt*0 AS tien_giu_nt,
				ps_no*0 AS tien_sd,
				ps_no_nt*0 AS tien_sd_nt,
				ps_no*0 AS chenh_lech,
				ps_no_nt*0 AS chenh_lech_nt,
				ps_no*0 AS lai_suat,
				0 AS so_ngay,
				ps_no*0 AS tien_lai,
				ps_no_nt*0 AS tien_lai_nt,
				dien_giai, 
				ma_ct, so_ct as fsort
			INTO #glNkcsc_tu
	FROM ct00 
	WHERE 1 = 0
	EXEC('INSERT intO #glNkcsc_tu
			SELECT stt_rec, ngay_ct, so_ct, 
				ma_vv, ps_no, ps_no_nt,
				ps_no*0,ps_no_nt*0,
				ps_no*0,ps_no_nt*0,
				ps_no*0 ,ps_no_nt*0,
				ps_no*0,
				0,
				ps_no*0,ps_no_nt*0,
				dien_giai, 
				ma_ct, so_ct
			FROM ct00 a
			WHERE ' + @key + ' AND (ngay_ct BETWEEN '''+@ngay_ct1+''' AND '''+@ngay_ct2+''') AND ma_vv LIKE '''+@ma_vv+''' ')
	
	INSERT intO #glNkcsc(stt_rec, ngay_ct, so_ct, ma_vv, tien_tu, tien_tu_nt, tien_giu, tien_giu_nt,tien_sd,tien_sd_nt,tien_ct,tien_ct_nt,
				chenh_lech,chenh_lech_nt,lai_suat,so_ngay,tien_lai, tien_lai_nt,dien_giai, ma_ct, fsort)
	SELECT stt_rec, ngay_ct, so_ct, ma_vv, tien_tu, tien_tu_nt, tien_giu, tien_giu_nt,tien_sd,tien_sd_nt,0,0,
				chenh_lech,chenh_lech_nt,lai_suat,so_ngay,tien_lai,tien_lai_nt,dien_giai, ma_ct, fsort
	FROM #glNkcsc_tu
	UNION ALL
	SELECT '',ngay_ct,so_ct,ma_vv,tien_tu, tien_tu_nt, tien_giu, tien_giu_nt,tien_sd,tien_sd_nt,tien_ct,tien_ct_nt, 0, 0, 0,0,0, 0,'','', fsort
	FROM #gldk_dn
	
	UPDATE #glNkcsc
	SET tien_sd = tien_ct - tien_giu,
		tien_sd_nt = tien_ct_nt - tien_giu_nt
	
	UPDATE #glNkcsc
	SET chenh_lech = tien_sd - tien_tu,
		chenh_lech_nt = tien_sd_nt - tien_tu_nt
		
	SELECT distinct ma_vv, IDENTITY(INT,1,1) AS id
		INTO #glNkcsc_VV
	FROM #glNkcsc
	ORDER BY ma_vv
	
	DECLARE @id int, @count int
	DECLARE @id1 int, @count1 int
	DECLARE @ma_vv1 udt_ma_vv
	DECLARE @tien_ct udt_tien, @tien_giu udt_tien, @tien_tu udt_tien, @tien_lai udt_tien
	DECLARE @tien_ct_nt udt_tien_nt, @tien_giu_nt udt_tien_nt, @tien_tu_nt udt_tien_nt, @tien_lai_nt udt_tien_nt
	DECLARE @ngay1 udt_ngay_ct, @cl udt_tien, @cl_nt udt_tien_nt, @tl_ls numeric(16,2)
	DECLARE @Round int, @Round_nt int
	SELECT @Round = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) as int) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	--TRONG FOX BIEN NAY LUON BANG 0
	SET @tl_ls = 0
	
	SELECT @id = 1, @count = COUNT(1)
	FROM #glNkcsc_VV
	
	WHILE @id <= @count
	BEGIN
		SELECT @ma_vv1 = ma_vv,
			@tien_ct = 0,
			@tien_giu = 0,
			@tien_tu = 0,
			@tien_lai = 0,
			@tien_ct_nt = 0,
			@tien_giu_nt = 0,
			@tien_tu_nt = 0,
			@tien_lai_nt = 0,
			@cl = 0,
			@cl_nt = 0
		FROM #glNkcsc_VV
		WHERE id = @id
			
		IF OBJECT_ID('tempdb..#glNkcsc_tmp') IS NOT NULL
			DROP TABLE #glNkcsc_tmp
		SELECT stt_rec, ngay_ct, so_ct, ma_vv, tien_ct, tien_ct_nt,
			tien_giu, tien_giu_nt,tien_tu, tien_tu_nt,tien_sd, tien_sd_nt,
			chenh_lech, chenh_lech_nt,lai_suat,so_ngay,
			tien_lai, tien_lai_nt,dien_giai, ma_ct, fsort, identity(int,1,1) id
			INTO #glNkcsc_tmp
		FROM #glNkcsc
		WHERE  ma_vv = @ma_vv1
		ORDER BY ma_vv,ngay_ct, fsort,so_ct
		SELECT @id1 = 1, @count1 = COUNT(1)
		FROM #glNkcsc_tmp
		
		WHILE @id1 <= @count1
		BEGIN
			UPDATE #glNkcsc_tmp
			SET chenh_lech = @cl + tien_sd - tien_tu, 
				chenh_lech_nt = @cl_nt + tien_sd_nt - tien_tu_nt,
				lai_suat = @tl_ls 				
			WHERE id = @id1
			
			SELECT @ngay1 = ngay_ct,
				@cl = chenh_lech,
				@cl_nt = chenh_lech_nt
			FROM #glNkcsc_tmp
			WHERE id = @id1
			
			IF @id1 != @count1
			BEGIN
				UPDATE #glNkcsc_tmp
				SET so_ngay = DATEDIFF(day, @ngay1, ngay_ct) 
				WHERE id = @id1
			END
			ELSE
			BEGIN
				UPDATE #glNkcsc_tmp
				SET so_ngay = DATEDIFF(day, @ngay1, @ngay_ct2) 
				WHERE id = @id1
			END
			
			UPDATE #glNkcsc_tmp
			SET tien_lai = CASE WHEN Chenh_lech > 0 THEN 0 ELSE ABS(ROUND(chenh_lech*lai_suat/30*so_ngay/100, @Round)) END,
				tien_lai_nt = CASE WHEN Chenh_lech_nt > 0 THEN 0 ELSE ABS(ROUND(Chenh_lech_nt*lai_suat/30*so_ngay/100, @Round_nt)) END
			WHERE id = @id1
			
			SET @id1 = @id1 + 1
		END
		
		DELETE FROM #glNkcsc WHERE ma_vv = @ma_vv1
		
		INSERT intO #glNkcsc(stt_rec, ngay_ct, so_ct, ma_vv, tien_ct, tien_ct_nt,
			tien_giu, tien_giu_nt,tien_tu, tien_tu_nt,tien_sd, tien_sd_nt,
			chenh_lech, chenh_lech_nt,lai_suat,so_ngay,
			tien_lai, tien_lai_nt,dien_giai, ma_ct, fsort)
		SELECT stt_rec, ngay_ct, so_ct, ma_vv, tien_ct, tien_ct_nt,
			tien_giu, tien_giu_nt,tien_tu, tien_tu_nt,tien_sd, tien_sd_nt,
			chenh_lech, chenh_lech_nt,lai_suat,so_ngay,
			tien_lai, tien_lai_nt,dien_giai, ma_ct, fsort
		FROM #glNkcsc_tmp
		SELECT @tien_ct = SUM(tien_ct),
			@tien_giu = SUM(tien_giu),
			@tien_tu = SUM(tien_tu),
			@tien_lai = SUM(tien_lai),
			@tien_ct_nt = SUM(tien_ct_nt),
			@tien_giu_nt = SUM(tien_giu_nt),
			@tien_tu_nt = SUM(tien_tu_nt),
			@tien_lai_nt = SUM(tien_lai_nt)
		FROM #glNkcsc_tmp
		
		IF(SELECT COUNT(1) FROM zccdls WHERE ngay_ct = @ngay_ct2 AND ma_vv = @ma_vv1) > 0
		BEGIN
			UPDATE zccdls
			SET tien_cdt = @tien_ct, 
				tien_giu = @tien_giu,
				tien_tu = @tien_tu + @tien_lai,
				tien_cdt_nt = @tien_ct_nt, 
				tien_giu_nt = @tien_giu_nt,
				tien_tu_nt = @tien_tu_nt + @tien_lai_nt,
				[user_id] = @user_id,
				[date] = CONVERT(varchar(8), GETDATE(), 112),
				[time] = CONVERT (varchar(8),GETDATE(), 108)
			WHERE ngay_ct = @ngay_ct2 AND ma_vv = @ma_vv1
		END
		ELSE
		BEGIN
			INSERT intO zccdls(ngay_ct,ma_vv,tien_cdt,tien_cdt_nt,tien_giu,tien_giu_nt,tien_tu,tien_tu_nt,[user_id],[date],[time],user_id0,date0,time0)
			SELECT @ngay_ct2,@ma_vv1,@tien_ct,@tien_ct_nt,@tien_giu,@tien_giu_nt,@tien_tu + @tien_lai,@tien_tu_nt + @tien_lai_nt,
				@user_id,CONVERT(varchar(8), GETDATE(), 112),Convert (varchar(8),GetDate(), 108),@user_id,CONVERT(varchar(8), GETDATE(), 112),Convert (varchar(8),GetDate(), 108)
		END
			
		SET @id = @id + 1
	END
END

