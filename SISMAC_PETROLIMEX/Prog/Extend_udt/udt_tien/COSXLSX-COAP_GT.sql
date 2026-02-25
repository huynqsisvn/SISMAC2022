IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COAP_GT' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COAP_GT]

GO
--exec [COSXLSX-COAP_GT] '20120101','20120131','1=1'
CREATE PROCEDURE [dbo].[COSXLSX-COAP_GT]
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Filter varchar(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--lấy các phiếu nhập kho trong ct70
	SELECT 1 AS A
		INTO  #cttmpAdd1
		
	DECLARE @lst_ct70 VARCHAR(max);
	EXEC [GetFieldList] 'ct70', ',', 'id', @lst_ct70 OUTPUT;
	
	EXEC ('SELECT ' + @lst_ct70+ ', (Select stt_rec_lsx FROM [cosxlsx-ct60] WHERE 1 = 0)  AS stt_rec_lsx, (Select stt_rec0lsx FROM [cosxlsx-ct60] WHERE 1 = 0)  AS stt_rec0lsx
				INTO #tmp
			FROM ct70
			WHERE ma_ct LIKE ''PND'' AND ma_gd LIKE ''4'' AND (ngay_ct BETWEEN '''+@StartDate+''' AND '''+@EndDate+''')
				AND ma_vt IN (SELECT ma_vt FROM dmvt WHERE loai_vt LIKE ''51'')
				AND '+ @Filter +'
			ORDER BY ngay_ct, so_ct;
			Exec CopyColumnFromTable ''#tmp'', ''#cttmpAdd1'';')

	--Lấy các phiếu điều chuyển trong [cosxlsx-ct60]
	SELECT 1 AS A
		INTO #cttmpAdd2
		
	EXEC ('SELECT * 
				INTO #tmp
			FROM [cosxlsx-ct60]
			WHERE ma_ct LIKE ''DC3'' /*AND ma_gd = ''D''*/ AND (ngay_ct BETWEEN '''+@StartDate+''' AND '''+@EndDate+''')
				AND ma_vt IN (SELECT ma_vt FROM dmvt WHERE loai_vt LIKE ''51'')
				AND '+ @Filter +'
			ORDER BY ngay_ct, so_ct;
			Exec CopyColumnFromTable ''#tmp'', ''#cttmpAdd2'';')
	--select '#cttmpAdd2',* from #cttmpAdd2
	DECLARE @FieldsOut VARCHAR(MAX)
	EXEC [GetMergeFields] '#cttmpAdd1','#cttmpAdd2',@FieldsOut OUTPUT

	EXEC ('INSERT INTO #cttmpAdd1 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #cttmpAdd2');

	IF (SELECT COUNT(1) FROM #cttmpAdd1) = 0
		RETURN;

	SELECT IDENTITY(int, 1,1) AS id,*
		INTO #cttmp
	FROM #cttmpAdd1
	
	DECLARE @Round INT,@Round_NT INT, @Round_Gia INT, @Round_Gia_NT INT
	DECLARE @nam udt_nam,@thang varchar(2)
	SELECT @nam = dbo.GetYearOfDate(@StartDate),
			@thang = dbo.GetPeriodOfDate(@StartDate);
	
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	SELECT @Round_NT = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_NT'
	SET @Round_NT = ISNULL(@Round_NT, 0)
	
	SELECT @Round_Gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA'
	SET @Round_Gia = ISNULL(@Round_Gia, 0)
	
	SELECT @Round_Gia_NT = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA_NT'
	SET @Round_Gia_NT = ISNULL(@Round_Gia_NT, 0)
	
	--select a.so_ct,c.* FROM #cttmp A inner join [cosxlsx-coGTSP] C
	--		ON C.nam = @nam AND
	--			C.thang = @thang AND
	--			C.so_lsx LIKE A.so_lsx AND
	--			C.ma_bpht LIKE A.ma_bpht AND
	--			C.ma_sp LIKE A.ma_vt;
				 
	UPDATE A 
	SET A.tien_nt_n = ROUND(CASE WHEN C.dc_ck = 1 THEN C.gia_dc_nt ELSE C.gia_nt END * A.sl_nhap, @Round_NT),
		A.tien_nhap =  ROUND(CASE WHEN C.dc_ck = 1 THEN C.gia_dc ELSE C.gia END * A.sl_nhap, @Round),
		A.gia_nt = CASE WHEN C.dc_ck = 1 THEN C.gia_dc_nt ELSE C.gia_nt END,
		A.gia =  CASE WHEN C.dc_ck = 1 THEN C.gia_dc ELSE C.gia END
	FROM #cttmp A inner join [cosxlsx-coGTSP] C
			ON C.nam = @nam AND
				C.thang = @thang AND
				C.so_lsx LIKE A.so_lsx AND
				C.ma_bpht LIKE A.ma_bpht AND
				C.ma_sp LIKE A.ma_vt;

	--Dieu chinh lai phan chenh lech
	SELECT so_lsx,ma_bpht, ma_vt,
			SUM(tien_nt_n) as tien_nt,
			SUM(tien_nhap) as tien,
			SUM(tien_nt_n) * 0 as tien_cl_nt,
			SUM(tien_nhap) * 0 as tien_cl,
			SUM(gia_nt) as gia_cl_nt,
			SUM(gia) as gia_cl,
			0 AS dc_ck
		INTO #tChenhLech
	FROM #cttmp
	GROUP BY so_lsx,ma_bpht, ma_vt;
	
	UPDATE A 
	SET A.tien_cl_nt = C.tien_dc_nt - A.tien_nt,
		A.tien_cl =  C.tien_dc - A.tien,
		A.gia_cl_nt = C.gia_dc_nt,
		A.gia_cl = C.gia_dc,
		A.dc_ck = C.dc_ck
	FROM #tChenhLech A inner join [cosxlsx-coGTSP] C
			ON C.nam = @nam AND
				C.thang = @thang AND
				C.so_lsx LIKE A.so_lsx AND
				C.ma_bpht LIKE A.ma_bpht AND
				C.ma_sp LIKE A.ma_vt;
				
	--Dien lai Cttmp	
	WITH cte 
     AS (SELECT id,
                Row_number() 
                  OVER ( 
                    partition BY ma_vt, so_lsx,ma_bpht
                    ORDER BY id) rn 
         FROM   #cttmp) 
	SELECT id
		INTO #cte
	FROM   cte 
	WHERE  rn = 1 
	
	UPDATE A 
	SET A.tien_nt_n = CASE WHEN dc_ck = 0 THEN A.tien_nt_n + C.tien_cl_nt ELSE ROUND(C.gia_cl_nt * A.sl_nhap, @Round_NT) END,
		A.tien_nhap =  CASE WHEN dc_ck = 0 THEN A.tien_nhap + C.tien_cl ELSE ROUND(C.gia_cl * A.sl_nhap, @Round) END,
		A.gia_nt = CASE WHEN dc_ck = 0 THEN ROUND((A.tien_nt_n + C.tien_cl_nt) / A.sl_nhap, @Round_Gia_NT) ELSE C.gia_cl_nt END,
		A.gia = CASE WHEN dc_ck = 0 THEN ROUND((A.tien_Nhap + C.tien_cl) / A.sl_nhap, @Round_Gia) ELSE C.gia_cl END
	FROM #cttmp A inner join #tChenhLech C
			ON C.so_lsx LIKE A.so_lsx AND
			C.ma_bpht LIKE A.ma_bpht AND
				C.ma_vt LIKE A.ma_vt
	WHERE A.id IN (SELECT id FROM #cte);	
	--UPDATE A 
	--SET A.tien_nt_n = CASE WHEN dc_ck = 0 THEN A.tien_nt_n + C.tien_cl_nt ELSE ROUND(C.gia_cl_nt * A.sl_nhap, @Round_NT) END,
	--	A.tien_nhap =  CASE WHEN dc_ck = 0 THEN A.tien_nhap + C.tien_cl ELSE ROUND(C.gia_cl * A.sl_nhap, @Round) END,
	--	A.gia_nt = CASE WHEN dc_ck = 0 THEN ROUND((A.tien_nt_n + C.tien_cl_nt) / A.sl_nhap, @Round_Gia_NT) ELSE C.gia_cl_nt END,
	--	A.gia = CASE WHEN dc_ck = 0 THEN ROUND((A.tien_Nhap + C.tien_cl) / A.sl_nhap, @Round_Gia) ELSE C.gia_cl END
	--FROM #cttmp A inner join #tChenhLech C
	--		ON C.so_lsx LIKE A.so_lsx AND
	--			C.ma_vt LIKE A.ma_vt;		
	
	
	
	DECLARE @count int, @index int;
	
	SET @index = 1;
	
	SELECT @count = COUNT(1)
	FROM #cttmp
	
	DECLARE @ma_ct udt_ma_ct;
	DECLARE @ma_nt0 udt_ma_nt;
	DECLARE @stt_rec udt_stt_rec;
	DECLARE @ctname varchar(32);
	DECLARE @phname varchar(32);
	
	SELECT @ma_nt0 = value
	FROM options
	WHERE name like 'M_MA_NT0'
	
	PRINT 'CT'
	WHILE @index <= @count
	BEGIN
		--Khởi tạo biến
		DECLARE @ma_nt udt_ma_nt;
		DECLARE @stt_rec0 udt_stt_rec0, @stt_rec_lsx udt_stt_rec, @stt_rec0lsx udt_stt_rec0;
		DECLARE @tien_nt_n udt_tien_nt, @tien_nhap udt_tien, @gia udt_gia, @gia_nt udt_gia_nt;
		
		SELECT @ma_ct = ma_ct,
				@stt_rec = stt_rec,
				@stt_rec0 = stt_rec0,
				@stt_rec_lsx = stt_rec_lsx,
				@stt_rec0lsx = stt_rec0lsx,
				@tien_nt_n = tien_nt_n,
				@tien_nhap = tien_nhap,
				@gia = gia,
				@gia_nt = gia_nt,
				@ma_nt = ma_nt
		FROM #cttmp
		WHERE id = @index
		
		IF @ma_ct LIKE 'DC3'
		BEGIN
			UPDATE [cosxlsx-ct60]
			SET tien_nt_n = @tien_nt_n,
				tien_nhap = @tien_nhap,
				gia = @gia,
				gia_nt = @gia_nt
			WHERE stt_rec LIKE @stt_rec AND stt_rec0 LIKE @stt_rec0
			
			UPDATE [cosxlsx-ct60]
			SET tien_nt_x = @tien_nt_n,
				tien_xuat  = @tien_nhap,
				gia = @gia,
				gia_nt = @gia_nt
			WHERE stt_rec LIKE @stt_rec_lsx AND stt_rec0 LIKE @stt_rec0lsx
			
			SET @ctname = 'ct63'
		END
		ELSE
		BEGIN
			UPDATE ct70
			SET tien_nt_n = @tien_nt_n,
				tien_nhap = @tien_nhap,
				gia = @gia,
				gia_nt = @gia_nt
			WHERE stt_rec LIKE @stt_rec AND stt_rec0 LIKE @stt_rec0
			
			SELECT @ctname = m_ctdbf
			FROM dmct
			WHERE ma_ct LIKE @ma_ct
		END
		
		IF dbo.TRIM(ISNULL(@ma_nt,'')) LIKE '' OR @ma_nt = @ma_nt0
		BEGIN	
			UPDATE #cttmp
			SET tien_nt_n = tien_nhap,
				gia = gia_nt
			WHERE id = @index
		
			EXEC('UPDATE '+@ctname+'
					SET tien_nt = '+@tien_nhap+',
						tien = '+@tien_nhap+',
						gia = '+@gia+',
						gia_nt = '+@gia+'
					WHERE stt_rec LIKE '''+@stt_rec+''' AND stt_rec0 LIKE '''+@stt_rec0+''';')
		END
		ELSE
		BEGIN
			EXEC('UPDATE '+@ctname+'
					SET tien_nt = '+@tien_nt_n+',
						tien = '+@tien_nhap+',
						gia = '+@gia+',
						gia_nt = '+@gia_nt+'
				WHERE stt_rec LIKE '''+@stt_rec+''' AND stt_rec0 LIKE '''+@stt_rec0+''';')
		END
		
		SET @index = @index + 1;
	END
	PRINT 'PH'
	--Nhat lai Ph = SUM(CT)
	DECLARE @tien_nt udt_tien_nt, @tien udt_tien;
	DECLARE @post varchar(125)
	
	SELECT IDENTITY(int, 1,1) AS id, ma_ct, stt_rec, SUM(ISNULL(tien_nt_n,0)) as tien_nt, SUM(ISNULL(tien_nhap,0)) as tien
		INTO #tTotal
	FROM #cttmp
	GROUP BY stt_rec, ma_ct;
	
	SET @index = 1;
	
	SELECT @count = COUNT(1)
	FROM #tTotal
	
	WHILE @index <= @count
	BEGIN	
		SELECT @ma_ct = ma_ct,
				@stt_rec = stt_rec,
				@tien_nt = tien_nt,
				@tien = tien
		FROM #tTotal
		WHERE id = @index
		
		IF @ma_ct LIKE 'DC3'
		BEGIN
			SET @phname = 'ph63'
			SET @post = 'EXEC [COSXLSX-COCTDC3-Post] '''+@stt_rec+''', 1;'
		END
		ELSE
		BEGIN
			SELECT @phname = m_phdbf
			FROM dmct
			WHERE ma_ct LIKE @ma_ct
			
			IF @ma_ct LIKE 'PND' 
			BEGIN
				SET @post = 'EXEC [INCTPND-Post] '''+@stt_rec+''', 1;'
			END
		END
		
		print ('UPDATE '+@phname+'
				SET t_tien_nt = '+cast(@tien_nt as varchar(20))+',
					t_tien = '+cast(@tien as varchar(20))+'
				WHERE stt_rec LIKE '''+@stt_rec+''';
				'+@post)
		EXEC('UPDATE '+@phname+'
				SET t_tien_nt = '+@tien_nt+',
					t_tien = '+@tien+'
				WHERE stt_rec LIKE '''+@stt_rec+''';
				'+@post)
		
		SET @index = @index + 1;
	END	
END

