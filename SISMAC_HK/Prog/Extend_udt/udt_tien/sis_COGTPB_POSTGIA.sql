IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'sis_COGTPB_POSTGIA' AND type = 'P')
 DROP PROCEDURE [sis_COGTPB_POSTGIA]

GO
--Exec [sis_COGTPB_POSTGIA] 2021, 1, 1, '20210101', '20210131', '', '154','PND'
CREATE PROCEDURE [dbo].[sis_COGTPB_POSTGIA]
	@nam		udt_nam,
	@thang		int,
	@thang2		int,
	@ngay_ct1	smalldatetime,
	@ngay_ct2	smalldatetime,
	@ma_px		udt_ma_px,
	@tk			udt_tk,
	@ma_ct_list	udt_para_ma_dm
AS
BEGIN
	IF(@ma_px IS NULL or LTRIM(RTRIM(@ma_px))='')
	BEGIN
		SET @ma_px = '%'
	END
	SET @tk = LTRIM(RTRIM(@tk)) + '%'
	
	DECLARE @M_ROUND_GIA as int, @M_ROUND_GIA_NT as int
	DECLARE @M_ROUND as int, @M_ROUND_NT as int
	SELECT TOP 1 @M_ROUND_GIA = value FROM sysvar WHERE name = 'M_ROUND_GIA'
	SELECT TOP 1 @M_ROUND_GIA_NT = value FROM sysvar WHERE name = 'M_ROUND_GIA_NT'
	SELECT TOP 1 @M_ROUND = value FROM sysvar WHERE name = 'M_ROUND'
	SELECT TOP 1 @M_ROUND_NT = value FROM sysvar WHERE name = 'M_ROUND_NT'
	
	--Lấy danh sách phân xưởng
	SELECT ma_px, ten_px, ten_px2, tk_dd 
	INTO #TMPdmpx
	FROM dmpx
	WHERE ma_px LIKE RTRIM(@ma_px) AND status = '1' and loai_gt = '1'
	
	----8.Lay cac ctu can phai cap nhat
	SELECT stt_rec, stt_rec0, ma_nx, ma_px, ma_vt, nxt,
			ma_ct, ma_nt,
			stt_rec_px, stt_rec0px, 
			sl_nhap, tien_nhap, tien_nt_n, gia_nt, gia
			INTO #k_pntp
			FROM ct70 
			WHERE ma_nx LIKE RTRIM(@tk) AND ma_px IN (SELECT ma_px FROM #TMPdmpx)
				AND (ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
				AND ma_ct IN (@ma_ct_list)
				AND ma_vt IN (SELECT ma_vt FROM dmvt WHERE loai_vt LIKE '51')
			ORDER BY ma_nx, ma_px
	
	SELECT IDENTITY(int, 1,1) AS id,*
		INTO #cttmp
	FROM #k_pntp
	
	UPDATE a 
	SET a.tien_nt_n = ROUND(c.gt_dv_nt * a.sl_nhap, @M_ROUND),
		a.tien_nhap =  ROUND(c.gt_dv * a.sl_nhap, @M_ROUND),
		a.gia_nt = c.gt_dv_nt,
		a.gia =  c.gt_dv
	FROM #cttmp a inner join THE_GT c
			ON c.nam = @nam AND
				c.thang = @thang AND
				c.thang2 = @thang2 AND
				c.ngay_ct1 = @ngay_ct1 AND
				c.ngay_ct2 = @ngay_ct2 AND
				c.ma_px = a.ma_px AND
				c.ma_vt = a.ma_vt
				WHERE c.tp = 1
	
	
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
		DECLARE @stt_rec0 udt_stt_rec0, @stt_rec_px udt_stt_rec, @stt_rec0px udt_stt_rec0;
		DECLARE @tien_nt_n udt_tien_nt, @tien_nhap udt_tien, @gia udt_gia, @gia_nt udt_gia_nt;
		
		SELECT @ma_ct = ma_ct,
				@stt_rec = stt_rec,
				@stt_rec0 = stt_rec0,
				@stt_rec_px = stt_rec_px,
				@stt_rec0px = stt_rec0px,
				@tien_nt_n = tien_nt_n,
				@tien_nhap = tien_nhap,
				@gia = gia,
				@gia_nt = gia_nt,
				@ma_nt = ma_nt
		FROM #cttmp
		WHERE id = @index
		
		UPDATE ct70
			SET tien_nt_n = @tien_nt_n,
				tien_nhap = @tien_nhap,
				gia = @gia,
				gia_nt = @gia_nt
			WHERE stt_rec LIKE @stt_rec AND stt_rec0 LIKE @stt_rec0
			
		SELECT @ctname = m_ctdbf
			FROM dmct
			WHERE ma_ct LIKE @ma_ct
		
		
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
	
	SELECT IDENTITY(int, 1,1) AS id, ma_ct, stt_rec, ROUND(SUM(ISNULL(tien_nt_n,0)), @M_ROUND_NT) as tien_nt, ROUND(SUM(ISNULL(tien_nhap,0)), @M_ROUND) as tien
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
		
		SELECT @phname = m_phdbf
			FROM dmct
			WHERE ma_ct LIKE @ma_ct
			
			IF @ma_ct LIKE 'PND' 
			BEGIN
				SET @post = 'EXEC [INCTPND-Post] '''+@stt_rec+''', 1;'
			END
		
		EXEC('UPDATE '+@phname+'
				SET t_tien_nt = '+@tien_nt+',
					t_tien = '+@tien+'
				WHERE stt_rec LIKE '''+@stt_rec+''';
				'+@post)
		
		SET @index = @index + 1;
	END
	
	--Xu ly chech lech 1, 2 dong
	
	
	--Lấy bang so du dau ky
	SELECT ma_px, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #DDDK
		FROM CDPX WHERE 1=0
	DECLARE @filter NVARCHAR(400)
	SET @filter = 'ma_px IN (select ma_px FROM #TMPdmpx) AND tk like ' + '''' + LTRIM(RTRIM(@tk)) + '''' 
	EXEC dbo.GetSDPX 0, @ngay_ct1, @filter, 'INSERT INTO #DDDK(ma_px, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	
	DECLARE @ps_cl udt_tien, @ps_cl_nt udt_tien_nt, @ps_no udt_tien, @ps_no_nt udt_tien_nt
	DECLARE @ps_co udt_tien, @ps_co_nt udt_tien_nt, @ma_pxcl udt_ma_px
	
	SELECT @ps_cl = 0, @ps_cl_nt = 0, @ps_no = 0, @ps_no_nt = 0, @ps_co = 0, @ps_co_nt = 0, @ma_pxcl = ''
	
	SELECT IDENTITY(int, 1,1) AS id,
			a.ma_px,sum(a.ps_no) as ps_no,
			sum(a.ps_no_nt) as ps_no_nt,
			sum(a.ps_co) as ps_co,
			sum(a.ps_co_nt) as ps_co_nt,
			sum(a.dd_ck) as dd_ck,
			sum(a.dd_ck_nt) as dd_ck_nt,
			sum(a.dd_dk) as dd_dk,
			sum(a.dd_dk_nt) as dd_dk_nt
			INTO #TMPtongps
			FROM(
	SELECT a.ma_px,
			sum(a.ps_no*0) as ps_no,
			sum(a.ps_no_nt*0) as ps_no_nt,
			sum(a.ps_co) as ps_co,
			sum(a.ps_co_nt) as ps_co_nt,
			sum(isnull(a.ps_co,0)*0) as dd_ck,
			sum(isnull(a.ps_co_nt,0)*0) as dd_ck_nt,
			sum(isnull(a.ps_co,0)*0) as dd_dk,
			sum(isnull(a.ps_co_nt,0)*0) as dd_dk_nt
			FROM CT00 as a
			WHERE a.tk like @tk AND (a.ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
				AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
				AND ma_ct IN (@ma_ct_list)
			GROUP BY a.ma_px
		UNION ALL
		SELECT a.ma_px,
			sum(isnull(a.du_no00,0)*0) as ps_no,
			sum(isnull(a.du_no_nt00,0)*0) as ps_no_nt,
			sum(isnull(a.du_no00,0)*0) as ps_co,
			sum(isnull(a.du_no_nt00,0)*0) as ps_co_nt,
			sum(isnull(a.du_no00,0)*0) as dd_ck,
			sum(isnull(a.du_no_nt00,0)*0) as dd_ck_nt,
			sum(isnull(a.du_no00,0)-isnull(a.du_co00,0)) as dd_dk,
			sum(isnull(a.du_no_nt00,0)-isnull(a.du_co_nt00,0)) as dd_dk_nt
			FROM #DDDK as a
			GROUP BY a.ma_px
		UNION ALL
		SELECT a.ma_px,
			sum(isnull(a.tien,0)*0) as ps_no,
			sum(isnull(a.tien_nt,0)*0) as ps_no_nt,
			sum(isnull(a.tien,0)*0) as ps_co,
			sum(isnull(a.tien_nt,0)*0) as ps_co_nt,
			sum(isnull(a.tien,0)) as dd_ck,
			sum(isnull(a.tien_nt,0)) as dd_ck_nt,
			sum(isnull(a.tien,0)*0) as dd_dk,
			sum(isnull(a.tien_nt,0)*0) as dd_dk_nt
			FROM CDDDPX as a
			WHERE a.tk like @tk AND a.ngay = @ngay_ct2
				AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
			GROUP BY a.ma_px
		UNION ALL	
		SELECT a.ma_px,  
			sum(a.ps_no) as ps_no,
			sum(a.ps_no_nt) as ps_no_nt,
			sum(a.ps_co*0) as ps_co,
			sum(a.ps_co_nt*0) as ps_co_nt,
			sum(isnull(a.ps_co,0)*0) as dd_ck,
			sum(isnull(a.ps_co_nt,0)*0) as dd_ck_nt,
			sum(isnull(a.ps_co,0)*0) as dd_dk,
			sum(isnull(a.ps_co_nt,0)*0) as dd_dk_nt
			FROM CT00 as a 
			WHERE a.tk like @tk AND (a.ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2)
				AND a.ma_px IN (SELECT ma_px FROM #TMPdmpx)
				AND a.ma_ct NOT IN (@ma_ct_list)
			GROUP BY a.ma_px
			) AS a
			GROUP BY a.ma_px
	
	
	SET @index = 1;
	
	SELECT @count = COUNT(1)
	FROM #TMPtongps
	
	WHILE @index <= @count
	BEGIN
		SELECT @ma_pxcl = ISNULL(ma_px,''),
			@ps_cl = ISNULL(dd_dk,0) + ISNULL(ps_no,0) - ISNULL(ps_co,0) - ISNULL(dd_ck,0),
			@ps_cl_nt = ISNULL(dd_dk_nt,0) + ISNULL(ps_no_nt,0) - ISNULL(ps_co_nt,0) - ISNULL(dd_ck_nt,0)
			FROM #TMPtongps
			WHERE id = @index
		
		SELECT @count = COUNT(1) FROM #cttmp WHERE ma_px = @ma_pxcl
		IF(@count > 0 AND (ABS(@ps_cl) + ABS(@ps_cl_nt)) <> 0)
		BEGIN
			--Khởi tạo biến
			DECLARE @ma_nt_cl udt_ma_nt, @ma_ct_cl udt_ma_ct;
			DECLARE @stt_rec_cl udt_stt_rec, @stt_rec0_cl udt_stt_rec0, @stt_rec_px_cl udt_stt_rec, @stt_rec0px_cl udt_stt_rec0;
			DECLARE @tien_nt_n_cl udt_tien_nt, @tien_nhap_cl udt_tien;
			
			SELECT TOP 1 @ma_ct_cl = ma_ct,
					@stt_rec_cl = stt_rec,
					@stt_rec0_cl = stt_rec0,
					@stt_rec_px_cl = stt_rec_px,
					@stt_rec0px_cl = stt_rec0px,
					@tien_nt_n_cl = tien_nt_n,
					@tien_nhap_cl = tien_nhap,
					@ma_nt_cl = ma_nt
			FROM #cttmp
			WHERE ma_px = @ma_pxcl
			
			SET @tien_nt_n_cl = @tien_nt_n_cl + @ps_cl_nt
			SET @tien_nhap_cl = @tien_nhap_cl + @ps_cl
			
			SELECT @phname = m_phdbf, @ctname = m_ctdbf
			FROM dmct
			WHERE ma_ct LIKE @ma_ct_cl
		
			--Tinh bang CT
			IF dbo.TRIM(ISNULL(@ma_nt_cl,'')) LIKE '' OR @ma_nt_cl = @ma_nt0
			BEGIN
				UPDATE ct70
					SET tien_nt_n = @tien_nhap_cl,
						tien_nhap = @tien_nhap_cl
					WHERE stt_rec LIKE @stt_rec_cl AND stt_rec0 LIKE @stt_rec0_cl
				
				EXEC('UPDATE '+@ctname+'
						SET tien_nt = '+@tien_nhap_cl +',
							tien = '+@tien_nhap_cl +'
						WHERE stt_rec LIKE '''+@stt_rec_cl+''' AND stt_rec0 LIKE '''+@stt_rec0_cl+''';')
			END
			ELSE
			BEGIN
				UPDATE ct70
					SET tien_nt_n = @tien_nt_n_cl,
						tien_nhap = @tien_nhap_cl
					WHERE stt_rec LIKE @stt_rec_cl AND stt_rec0 LIKE @stt_rec0_cl
				
				EXEC('UPDATE '+@ctname+'
						SET tien_nt = '+@tien_nt_n_cl +',
							tien = '+@tien_nhap_cl +'
					WHERE stt_rec LIKE '''+@stt_rec_cl+''' AND stt_rec0 LIKE '''+@stt_rec0_cl+''';')
			END
		
			--Tinh bang PH
			IF @ma_ct_cl LIKE 'PND' 
			BEGIN
				SET @post = 'EXEC [INCTPND-Post] '''+@stt_rec_cl+''', 1;'
			END
			EXEC('UPDATE '+@phname+'
					SET t_tien_nt = t_tien_nt+ '+@ps_cl_nt+',
						t_tien = t_tien + '+@ps_cl+'
					WHERE stt_rec LIKE '''+@stt_rec_cl+''';
					'+@post)
			
		END

			
		SET @index = @index + 1
	END	
	
END

