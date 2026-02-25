IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'QD15GLTCTM08' AND type = 'P')
 DROP PROCEDURE [QD15GLTCTM08]

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM08]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50)
AS
BEGIN
	SELECT * 
	INTO #Mau
	FROM Qd15GltctmMau WHERE mau = '' AND page = @Page

	SELECT * 
	INTO #PageOld
	FROM Qd15GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 2

		
	;WITH Sodu
	AS
	(
		select * from #TmCkkh
			WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT * FROM #TmCktk
			WHERE tk NOT IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
	)
	SELECT ma_kh, tk,
			SUM(du_no00) as no_ck, SUM(du_no_nt00) as no_ck_nt,
			SUM(du_co00) as co_ck, SUM(du_co_nt00) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
	INTO #SoDu
	FROM Sodu
	GROUP BY ma_kh, tk
		
	;WITH Sodu0
	AS
	(
		select * from #TmCkkh0
			WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT * FROM #TmCktk0
			WHERE tk NOT IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
	)
	SELECT ma_kh, tk,
			SUM(du_no00) as no_ck, SUM(du_no_nt00) as no_ck_nt,
			SUM(du_co00) as co_ck, SUM(du_co_nt00) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
	INTO #SoDu0
	FROM Sodu0
	GROUP BY ma_kh, tk
	
	
	UPDATE #Cal SET tien = 0, tien_nt = 0,
		tien0 = 0, tien_nt0 = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @taisan NUMERIC(1), @Cong_no NUMERIC(1)
	
	DECLARE @No BIGINT, @Count BIGINT
	SELECT @Count = MAX(No) FROM #Cal
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Tk = tk, @Cach_tinh = cach_tinh,
			@taisan = taisan, @Cong_no = cong_no
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.QD15GLTCTM08;2 @No, @Tk, @taisan, @Cong_no, @Bu_tru
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	--Update các chỉ tiêu không âm
	UPDATE #Cal SET tien = CASE WHEN lay_am = 0 THEN tien ELSE -tien END,
		tien_nt = CASE WHEN lay_am = 0 THEN tien_nt ELSE -tien_nt END,
		tien0 = CASE WHEN lay_am = 0 THEN tien0 ELSE -tien0 END,
		tien_nt0 = CASE WHEN lay_am = 0 THEN tien_nt0 ELSE -tien_nt0 END	
	
	
	--UPDATE #Mau SET chi_tieu = SPACE((bac_ct - 1) * 3) + chi_tieu,
	--				chi_tieu2 = SPACE((bac_ct - 1) * 3) + chi_tieu2
	--	WHERE bac_ct > 1
	
	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 2

	DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	INSERT INTO #Cal
		SELECT 0, * FROM #PageOld
	
	SET @No = 0
	UPDATE #Cal SET @No = No = @No + 1
	SELECT @Count = MAX(No) FROM #Cal

	
		
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@taisan = taisan, @Cong_no = cong_no
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0
		EXEC dbo.QD15GLTCTM08;3 @No, @Ma_so, @taisan, @Cong_no, @Cach_tinh,
			 @Tien0 OUTPUT, @Tien OUTPUT,@Tien_nt0 OUTPUT, @Tien_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	--UPDATE #Cal SET Ck1 = Tien, Ck_nt1 = Tien_nt,
	--				Ck0 = Tien0, Ck_nt0 = Tien_nt0
		
	IF NOT EXISTS(SELECT noi_dung FROM #Cal WHERE kind = 3)
		INSERT INTO #Cal(page, ma_so, noi_dung, kind) VALUES('P08', 'NOIDUNG', '', 3)
	
				
	SELECT * FROM #Cal ORDER BY ma_so
END












-- ================= Tính các chỉ tiêu lấy số dư tài khoản

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM08];2
	@No INT,@Tk udt_para_ma_dm,
	@taisan NUMERIC(1), @Cong_no NUMERIC(1),
	@Bu_tru INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	PRINT '======================'
	PRINT 'Chi tieu: ' + STR(@No) + ', Tk: ' + @Tk
	
	DECLARE @Tk0 udt_para_ma_dm
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	
	SET @Tk0 = LTRIM(RTRIM(@Tk)) + '%'
	DECLARE @No_dn udt_tien, @Co_dn udt_tien, @No_ck udt_tien, @Co_ck udt_tien;
	DECLARE @No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt, @No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt;
	
	IF @Cong_no = 1 --Là tài khoản công nợ
	BEGIN
		WITH ButruTH
		AS
		(
			SELECT ma_kh, 
				CASE WHEN @Bu_tru = 2 THEN @Tk ELSE tk END AS tk,
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
			FROM #SoDu
			WHERE RTRIM(tk) LIKE @Tk0
		)
		SELECT ma_kh, tk,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
		INTO #ButruTH
		FROM ButruTH
		GROUP BY ma_kh, tk;
		
		UPDATE #ButruTH
			SET no_dn = no_dn - co_dn,
			no_dn_nt = no_dn_nt - co_dn_nt,
			no_ck = no_ck - co_ck,
			no_ck_nt = no_ck_nt - co_ck_nt
			

		UPDATE #ButruTH
			SET co_dn = CASE WHEN no_dn > 0 THEN 0 ELSE -no_dn END,
			co_dn_nt = CASE WHEN no_dn_nt > 0 THEN 0 ELSE -no_dn_nt END,
			no_dn = CASE WHEN no_dn > 0 THEN no_dn ELSE 0 END,
			no_dn_nt = CASE WHEN no_dn_nt > 0 THEN no_dn_nt ELSE 0 END,
			co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
			co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
			no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
			no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END;
	

		WITH Tmp
		AS
		(
			SELECT ma_kh, 
				SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
				SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
				SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
				SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
			FROM #ButruTH
			GROUP BY ma_kh
		)
		SELECT @No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt),
			@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
			@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt),
			@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt)
		FROM Tmp

		IF @taisan = 1 --Tài khoản tài sản
			SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
				@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
				@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt
		

		;WITH ButruTH0
		AS
		(
			SELECT ma_kh, 
				CASE WHEN @Bu_tru = 2 THEN @Tk ELSE tk END AS tk,
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
			FROM #SoDu0
			WHERE RTRIM(tk) LIKE @Tk0
		)
		SELECT ma_kh, tk,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
		INTO #ButruTH0
		FROM ButruTH0
		GROUP BY ma_kh, tk;
		
		UPDATE #ButruTH0
			SET no_dn = no_dn - co_dn,
			no_dn_nt = no_dn_nt - co_dn_nt,
			no_ck = no_ck - co_ck,
			no_ck_nt = no_ck_nt - co_ck_nt
			

		UPDATE #ButruTH0
			SET co_dn = CASE WHEN no_dn > 0 THEN 0 ELSE -no_dn END,
			co_dn_nt = CASE WHEN no_dn_nt > 0 THEN 0 ELSE -no_dn_nt END,
			no_dn = CASE WHEN no_dn > 0 THEN no_dn ELSE 0 END,
			no_dn_nt = CASE WHEN no_dn_nt > 0 THEN no_dn_nt ELSE 0 END,
			co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
			co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
			no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
			no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END;
	
			
		;WITH Tmp0
		AS
		(
			SELECT ma_kh, 
				SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
				SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
				SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
				SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
			FROM #ButruTH0
			GROUP BY ma_kh
		)
		SELECT @No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt),
			@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
			@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt),
			@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt)
		FROM Tmp0

		IF @taisan = 1 --Tài khoản tài sản
			SELECT @Tien0 = @No_ck, @Tien_nt0 = @No_ck_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien0 = @Co_ck, @Tien_nt0 = @Co_ck_nt
	END
	ELSE --Không phải tài khoản công nợ
	BEGIN
		WITH ButruTH
		AS
		(
			SELECT CASE WHEN @Bu_tru = 2 THEN @Tk ELSE tk END AS tk,
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
			FROM #SoDu
			WHERE RTRIM(tk) LIKE @Tk0
		)
		SELECT tk,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
		INTO #ButruCN0
		FROM ButruTH
		GROUP BY tk;
		
		UPDATE #ButruCN0
			SET no_dn = no_dn - co_dn,
			no_dn_nt = no_dn_nt - co_dn_nt,
			no_ck = no_ck - co_ck,
			no_ck_nt = no_ck_nt - co_ck_nt
			

		UPDATE #ButruCN0
			SET co_dn = CASE WHEN no_dn > 0 THEN 0 ELSE -no_dn END,
			co_dn_nt = CASE WHEN no_dn_nt > 0 THEN 0 ELSE -no_dn_nt END,
			no_dn = CASE WHEN no_dn > 0 THEN no_dn ELSE 0 END,
			no_dn_nt = CASE WHEN no_dn_nt > 0 THEN no_dn_nt ELSE 0 END,
			co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
			co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
			no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
			no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END;
		
		
		SELECT @No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt),
			@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
			@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt),
			@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt)
		FROM #ButruCN0
		
		IF 1 = 1 OR @Bu_tru = 2
		BEGIN
			SELECT @Tien = SUM(no_ck - co_ck), @Tien_nt = SUM(no_ck_nt - co_ck_nt),
				@Tien0 = SUM(no_dn - co_dn), @Tien_nt0 = SUM(no_dn_nt - co_dn_nt)
			FROM #ButruCN0
			WHERE RTRIM(tk) LIKE @Tk0
			
		
			IF @taisan = 2
				SELECT @Tien = - @Tien, @Tien_nt = - @Tien_nt,
					@Tien0 = - @Tien0, @Tien_nt0 = - @Tien_nt0
		END
		ELSE
		BEGIN
			IF @taisan = 1 --Tài khoản tài sản
				SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
					@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt
			ELSE -- Tài khoản nguồn vốn
				SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
					@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt
		END
		
		--====
		;WITH ButruTH0
		AS
		(
			SELECT CASE WHEN @Bu_tru = 2 THEN @Tk ELSE tk END AS tk,
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
			FROM #SoDu0
			WHERE RTRIM(tk) LIKE @Tk0
		)
		SELECT tk,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
		INTO #ButruCN00
		FROM ButruTH0
		GROUP BY tk;
		
		UPDATE #ButruCN00
			SET no_dn = no_dn - co_dn,
			no_dn_nt = no_dn_nt - co_dn_nt,
			no_ck = no_ck - co_ck,
			no_ck_nt = no_ck_nt - co_ck_nt
			

		UPDATE #ButruCN00
			SET co_dn = CASE WHEN no_dn > 0 THEN 0 ELSE -no_dn END,
			co_dn_nt = CASE WHEN no_dn_nt > 0 THEN 0 ELSE -no_dn_nt END,
			no_dn = CASE WHEN no_dn > 0 THEN no_dn ELSE 0 END,
			no_dn_nt = CASE WHEN no_dn_nt > 0 THEN no_dn_nt ELSE 0 END,
			co_ck = CASE WHEN no_ck > 0 THEN 0 ELSE -no_ck END,
			co_ck_nt = CASE WHEN no_ck_nt > 0 THEN 0 ELSE -no_ck_nt END,
			no_ck = CASE WHEN no_ck > 0 THEN no_ck ELSE 0 END,
			no_ck_nt = CASE WHEN no_ck_nt > 0 THEN no_ck_nt ELSE 0 END;
		
		
		SELECT @No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt),
			@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
			@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt),
			@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt)
		FROM #ButruCN00
		
		IF 1 = 1 OR @Bu_tru = 2
		BEGIN
			SELECT @Tien0 = SUM(no_ck - co_ck), @Tien_nt0 = SUM(no_ck_nt - co_ck_nt)
			FROM #ButruCN00
			WHERE RTRIM(tk) LIKE @Tk0
		
			IF @taisan = 2
				SELECT @Tien0 = - @Tien0, @Tien_nt0 = - @Tien_nt0
		END
		ELSE
		BEGIN
			IF @taisan = 1 --Tài khoản tài sản
				SELECT @Tien0 = @No_ck, @Tien_nt0 = @No_ck_nt
			ELSE -- Tài khoản nguồn vốn
				SELECT @Tien0 = @Co_ck, @Tien_nt0 = @Co_ck_nt
		END
	END

	
	SELECT @Tien = ISNULL(@Tien, 0), @Tien_nt = ISNULL(@Tien_nt, 0),
		@Tien0 = ISNULL(@Tien0, 0), @Tien_nt0 = ISNULL(@Tien_nt0, 0)


	UPDATE #Cal SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0
	WHERE No = @No;
END 















-- ================= Tính các chỉ tiêu theo công thức

GO
 CREATE PROCEDURE [dbo].[QD15GLTCTM08];3
	@No INT,@Ma_so udt_para_ma_dm,
	@taisan NUMERIC(1), @Cong_no NUMERIC(1),
	@Cong_thuc udt_cong_thuc,
	@Tien0 udt_tien OUTPUT,@Tien udt_tien OUTPUT,
	@Tien_nt0 udt_tien_nt OUTPUT,@Tien_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Tk0 udt_para_ma_dm,@Ma udt_para_ma_dm

	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@taisan1 NUMERIC(1), @Cong_no1 NUMERIC(1),
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien01 udt_tien,@Tien1 udt_tien
	DECLARE @Tien_nt01 udt_tien_nt,@Tien_nt1 udt_tien_nt 

	SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0
	
	SELECT ROW_NUMBER() OVER(ORDER By items) AS ID, items code
	INTO #CodeList
	FROM dbo.split(@Cong_thuc, '+')
	
	DECLARE @Code VARCHAR(50)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList

	--#MSG#
	PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	PRINT N'Số phép toán cộng:' + STR(@Count)
	
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code)
		FROM #CodeList
		WHERE ID = @ID
		
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@taisan1 = taisan, @Cong_no1 = cong_no,
			@Tien1 = tien, @Tien_nt1 = tien_nt,
			@Tien01 = tien0, @Tien_nt01 = tien_nt0
		FROM #Cal
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			SELECT @Tien = @Tien + @Tien1, 
					@Tien_nt = @Tien_nt + @Tien_nt1, 
					@Tien0 = @Tien0 + @Tien01, 
					@Tien_nt0 = @Tien_nt0 + @Tien_nt01

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			CONTINUE
		END
		SELECT @Tien1 = 0, @Tien_nt1 = 0, @Tien01 = 0, @Tien_nt01 = 0
		
		EXEC dbo.QD15GLTCTM08;3 @No1, @Ma_so1, @taisan1, @Cong_no1, @Cong_thuc1,
			@Tien01 OUTPUT, @Tien1 OUTPUT, @Tien_nt01 OUTPUT, @Tien_nt1 OUTPUT

		SELECT @Tien = @Tien + @Tien1, 
				@Tien_nt = @Tien_nt + @Tien_nt1, 
				@Tien0 = @Tien0 + @Tien01, 
				@Tien_nt0 = @Tien_nt0 + @Tien_nt01
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Tien) + '/' + STR(@Tien0)
	UPDATE #Cal SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0
	WHERE No = @No;
END
