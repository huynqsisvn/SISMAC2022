IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GltcbC' AND type = 'P')
 DROP PROCEDURE [GltcbC]

GO
 CREATE PROCEDURE [dbo].[Gltcb]
	@Ngay_ct udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru INT,
	@Mau udt_para_ma_dm,
	@Advance VARCHAR(8000) = '',
	@OutputCmd VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	IF @Ngay_ct IS NULL
		RETURN
		
	DECLARE @StartDate udt_ngay_ct
	SET @StartDate = dbo.GetStartDate(@Ngay_ct)
	
	DECLARE @Cmd NVARCHAR(4000), @LocDk NVARCHAR(4000)
				
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ' + @Advance

		--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 0, @StartDate, @LocDk, 'INSERT INTO #dk(ma_dvcs, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #Cktk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct, @LocDk, 'INSERT INTO #Cktk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	UPDATE #Cktk SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd =  N'INSERT INTO #Cktk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
									' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
									' SELECT tk, 0, 0, 0, 0, ' + 
									' du_no1, du_co1, du_no_nt1, du_co_nt1' +
									' FROM cdtk' +
				' WHERE nam = ' + STR(YEAR(@StartDate), 4) +
                ' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
		
	--Lấy cấu trúc của cdkh11
	SELECT ma_dvcs, ma_kh, tk, du_no00 no_dk, du_co00 co_dk, 
		du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
		INTO #dkkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 0, @StartDate, @LocDk, 'INSERT INTO #dkkh(ma_dvcs, ma_kh, tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #Ckkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct, @LocDk, 'INSERT INTO #Ckkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	UPDATE #Ckkh SET no_dn = 0, co_dn = 0, no_dn_nt = 0, co_dn_nt = 0
	
	--Tính dư đầu năm
	SET @Cmd = N'INSERT INTO #Ckkh(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00,' + 
		' no_dn, co_dn, no_dn_nt, co_dn_nt)' +
		' SELECT ma_kh, tk, 0, 0, 0, 0, ' + 
		' du_no1, du_co1, du_no_nt1, du_co_nt1' +
		' FROM cdkh' +
		' WHERE nam = ' + STR(YEAR(@StartDate), 4) +
				' AND ma_dvcs LIKE ''' + @Ma_dvcs + ''''
		
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	EXEC sp_ExecuteSQL @Cmd;
	
	WITH Sodu
	AS
	(
		select * from #Ckkh
			WHERE tk IN (SELECT tk FROM dmtk WHERE tk_cn = 1)
		UNION ALL
		SELECT '' AS ma_kh, * FROM #Cktk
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
	
	--#BRW#
	--SELECt * FROM #SoDu WHERE tk LIKE '3312%' ORDER BY tk
	
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, ts_nv, cong_no, ngoai_bang, 
		tk, cach_tinh, ma_so, chi_tieu, chi_tieu2, 
		tien0, tien, tien_nt0, tien_nt, th_minh, khong_am
	INTO #Gltcb
	FROM dmmaubcct
	WHERE mau_bc = @Mau
	
	UPDATE #Gltcb SET tien = 0, tien_nt = 0,
		tien0 = 0, tien_nt0 = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @Ts_nv NUMERIC(1), @Cong_no NUMERIC(1)
	DECLARE @Ngoai_bang NUMERIC(1)
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltcb
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Tk = tk, @Cach_tinh = cach_tinh,
			@Ts_nv = ts_nv, @Cong_no = cong_no,
			@Ngoai_bang = ngoai_bang
		FROM #Gltcb
		WHERE No = @No
		
		IF @Ngoai_bang = 1 OR  RTRIM(@Cach_tinh) != ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		EXEC dbo.Gltcb;2 @No, @Tk, @Ts_nv, @Cong_no, @Bu_tru
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	--Update các chỉ tiêu không âm
	UPDATE #Gltcb SET tien = CASE WHEN khong_am = 1 AND tien < 0 THEN 0 ELSE tien END,
		tien_nt = CASE WHEN khong_am = 1 AND tien_nt < 0 THEN 0 ELSE tien_nt END,
		tien0 = CASE WHEN khong_am = 1 AND tien0 < 0 THEN 0 ELSE tien0 END,
		tien_nt0 = CASE WHEN khong_am = 1 AND tien_nt0 < 0 THEN 0 ELSE tien_nt0 END
		
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Ts_nv = ts_nv, @Cong_no = cong_no,
			@Ngoai_bang = ngoai_bang
		FROM #Gltcb
		WHERE No = @No
		
		IF @Ngoai_bang = 1 OR RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0
		EXEC dbo.Gltcb;3 @No, @Ma_so, @Ts_nv, @Cong_no, @Cach_tinh,
			 @Tien0 OUTPUT, @Tien OUTPUT,@Tien_nt0 OUTPUT, @Tien_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	if @OutputCmd != ''
	BEGIN
		SET @OutputCmd = @OutputCmd + CHAR(13) + ' SELECT ma_so, tien0, tien, tien_nt0, tien_nt FROM #Gltcb'
		EXEC (@OutputCmd)
	END
	ELSE
	BEGIN
		SELECT * FROM #Gltcb ORDER BY stt
		--SELECT * FROM #Dk
		SELECT @StartDate ngay_ct0
	END
END





















-- ================= Tính các chỉ tiêu lấy số dư tài khoản
  

GO
 CREATE PROCEDURE [dbo].[Gltcb];2
	@No INT,@Tk udt_para_ma_dm,
	@Ts_nv NUMERIC(1), @Cong_no NUMERIC(1),
	@Bu_tru INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Tk0 udt_para_ma_dm
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	
	SET @Tk0 = LTRIM(RTRIM(@Tk)) + '%'
	DECLARE @No_dn udt_tien,@Co_dn udt_tien,@No_ck udt_tien,@Co_ck udt_tien;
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
	
		-- #BRW#
		--IF RTRIM(@Tk) = '3312'
		--	SELECT * FROM #ButruTH;
			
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

		IF @Ts_nv = 1 --Tài khoản tài sản
			SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
				@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
				@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt
		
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
		
		--#BRW#
		--SELECT * FROM #ButruCN0
		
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
		
			IF @Ts_nv = 2
				SELECT @Tien = - @Tien, @Tien_nt = - @Tien_nt,
					@Tien0 = - @Tien0, @Tien_nt0 = - @Tien_nt0
		END
		ELSE
		BEGIN
			IF @Ts_nv = 1 --Tài khoản tài sản
				SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
					@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt
			ELSE -- Tài khoản nguồn vốn
				SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
					@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt
		END
	END

	
	SELECT @Tien = ISNULL(@Tien, 0), @Tien_nt = ISNULL(@Tien_nt, 0),
		@Tien0 = ISNULL(@Tien0, 0), @Tien_nt0 = ISNULL(@Tien_nt0, 0)

	UPDATE #Gltcb SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0
	WHERE No = @No;
END 





















-- ================= Tính các chỉ tiêu theo công thức
  

GO
 CREATE PROCEDURE [dbo].[Gltcb];3
	@No INT,@Ma_so udt_para_ma_dm,
	@Ts_nv NUMERIC(1), @Cong_no NUMERIC(1),
	@Cong_thuc udt_cong_thuc,
	@Tien0 udt_tien OUTPUT,@Tien udt_tien OUTPUT,
	@Tien_nt0 udt_tien_nt OUTPUT,@Tien_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Tk0 udt_para_ma_dm,@Ma udt_para_ma_dm

	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Ts_nv1 NUMERIC(1), @Cong_no1 NUMERIC(1),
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
			@Ts_nv1 = ts_nv, @Cong_no1 = cong_no,
			@Tien1 = tien, @Tien_nt1 = tien_nt,
			@Tien01 = tien0, @Tien_nt01 = tien_nt0
		FROM #Gltcb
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
		
		EXEC dbo.Gltcb;3 @No1, @Ma_so1, @Ts_nv1, @Cong_no1, @Cong_thuc1,
			@Tien01 OUTPUT, @Tien1 OUTPUT, @Tien_nt01 OUTPUT, @Tien_nt1 OUTPUT

		SELECT @Tien = @Tien + @Tien1, 
				@Tien_nt = @Tien_nt + @Tien_nt1, 
				@Tien0 = @Tien0 + @Tien01, 
				@Tien_nt0 = @Tien_nt0 + @Tien_nt01
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
	END

	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Tien) + '/' + STR(@Tien0)
	UPDATE #Gltcb SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0
	WHERE No = @No;
END


