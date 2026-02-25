IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Gltcb200' AND type = 'P')
 DROP PROCEDURE [Gltcb200]

GO

CREATE PROCEDURE [dbo].[Gltcb200]                        
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Mau udt_para_ma_dm,
	@Advance VARCHAR(8000) = '',
	@OutputCmd VARCHAR(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	IF @Ngay_ct2 IS NULL
		RETURN
		
	DECLARE @StartDate udt_ngay_ct
	SET @StartDate = dbo.GetStartDate(@Ngay_ct2)
	
	DECLARE @Cmd NVARCHAR(4000), @LocDk NVARCHAR(4000)
				
	IF @Advance = '' OR @Advance = '1=1'
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''''
	ELSE
		SET @LocDk = 'ma_dvcs LIKE ''' + @Ma_dvcs + ''' AND ' + @Advance

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			0*du_co00 as no_dn, 0*du_co_nt00 as no_dn_nt,
			0*du_co00 as co_dn, 0*du_co_nt00 as co_dn_nt
		INTO #Cktk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #Cktk(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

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
		

	--Lấy cấu trúc của cdtk11
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
			(select udt_tien from udt where 1 = 0) as no_dn, (select udt_tien_nt from udt where 1 = 0) as no_dn_nt,
			(select udt_tien from udt where 1 = 0) as co_dn, (select udt_tien_nt from udt where 1 = 0) as co_dn_nt
		INTO #Ckkh
		FROM cdkh11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDkh_dvcs 1, @Ngay_ct2, @LocDk, 'INSERT INTO #Ckkh(ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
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
	
	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, stt, bold, in_ck, ts_nv, cong_no, ngoai_bang, 
		tk, tk_du, cach_tinh, kind, ma_so, chi_tieu, chi_tieu2, 
		tien0, tien, tien_nt0, tien_nt, th_minh, khong_am,date,time,c.user_name,date0,time0,b.user_name as user_name0
	INTO #Gltcb200
	FROM dmmaubcct LEFT JOIN userinfo b ON dmmaubcct.user_id0 = b.user_id 
		LEFT JOIN userinfo c ON dmmaubcct.user_id = c.user_id 
	WHERE mau_bc = @Mau
	
	UPDATE #Gltcb200 SET tien = 0, tien_nt = 0,
		tien0 = 0, tien_nt0 = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_para_ma_dm, @Tk_du udt_para_ma_dm,@Cach_tinh udt_cong_thuc
	DECLARE @Ts_nv NUMERIC(1)
	DECLARE @Ngoai_bang NUMERIC(1), @kind char(1)
	DECLARE @cong_no char(1)
	
	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #Gltcb200
	
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Tk = tk, @Tk_du = tk_du, @Cach_tinh = cach_tinh,
			@Ts_nv = ts_nv,
			@Ngoai_bang = ngoai_bang, @kind = kind, @cong_no = cong_no
		FROM #Gltcb200
		WHERE No = @No

		--Neu la tinh theo cong thuc thi bo qua dong nay
		IF @Ngoai_bang = 2 OR  @kind = '3' --RTRIM(@Cach_tinh) != ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END

		IF @kind = '1'
		begin
			EXEC dbo.Gltcb200;21 @No, @Tk, @Ts_nv, @cong_no
		end
		ELSE
		begin
			EXEC dbo.Gltcb200;22 @ngay_ct1, @ngay_ct2, @ma_dvcs,@No, @Tk, @Tk_du, @Ts_nv, @cong_no
		end
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	--Update các chỉ tiêu không âm
	UPDATE #Gltcb200 SET tien = CASE WHEN khong_am = 1 AND tien < 0 THEN 0 ELSE tien END,
		tien_nt = CASE WHEN khong_am = 1 AND tien_nt < 0 THEN 0 ELSE tien_nt END,
		tien0 = CASE WHEN khong_am = 1 AND tien0 < 0 THEN 0 ELSE tien0 END,
		tien_nt0 = CASE WHEN khong_am = 1 AND tien_nt0 < 0 THEN 0 ELSE tien_nt0 END
		
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt
	
	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@Ts_nv = ts_nv, 
			@Ngoai_bang = ngoai_bang, @kind = kind
		FROM #Gltcb200
		WHERE No = @No
		
		--Tinh toan dua vao cong thuc
		IF @Ngoai_bang = 2 OR @kind != '3' --RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
			
		SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0
		EXEC dbo.Gltcb200;3 @No, @Ma_so, @Ts_nv, @Cach_tinh, 
			 @Tien0 OUTPUT, @Tien OUTPUT,@Tien_nt0 OUTPUT, @Tien_nt OUTPUT
		
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	if @OutputCmd != ''
	BEGIN
		SET @OutputCmd = @OutputCmd + CHAR(13) + ' SELECT ma_so, tien0, tien, tien_nt0, tien_nt FROM #Gltcb200'
		EXEC (@OutputCmd)
	END
	ELSE
	BEGIN
		SELECT * FROM #Gltcb200 ORDER BY stt
		--SELECT * FROM #Dk
		SELECT @StartDate ngay_ct0
	END
END




GO

/*---------------- Tinh toan chi tieu theo cach tinh cong thuc -------------------*/
CREATE PROCEDURE [dbo].[Gltcb200];3 --Tinh theo cong thuc              
	@No INT,@Ma_so udt_para_ma_dm,
	@Ts_nv NUMERIC(1),
	@Cong_thuc udt_cong_thuc, 
	@Tien0 udt_tien OUTPUT,@Tien udt_tien OUTPUT,
	@Tien_nt0 udt_tien_nt OUTPUT,@Tien_nt udt_tien_nt OUTPUT
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @Tk0 udt_para_ma_dm,@Ma udt_para_ma_dm

	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,
		@Ts_nv1 NUMERIC(1),
		@Cong_thuc1 udt_cong_thuc
	DECLARE @Tien01 udt_tien,@Tien1 udt_tien
	DECLARE @Tien_nt01 udt_tien_nt,@Tien_nt1 udt_tien_nt 
	
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0
	
	SELECT IDENTITY(int, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-*/')
	
	DECLARE @Code VARCHAR(50), @Operator CHAR(1), @CurrentOperator CHAR(1)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList
	SET @CurrentOperator = '+'

	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		--SELECT @Code = RTRIM(code)
		--FROM #CodeList
		--WHERE ID = @ID
		SELECT @Code = RTRIM(code), @Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		--SET @dau = ''
		--SELECT @dau = substring(@Code, 1, 1) WHERE substring(@Code, 1, 1) IN ('-','*','/')
		--SET @Code = Case when @dau = '' then @Code Else substring(@Code, 2, len(@Code)) END
		
		SELECT @No1 = No, @Ma_so1 = ma_so, @Cong_thuc1 = cach_tinh,
			@Ts_nv1 = ts_nv, 
			@Tien1 = tien, @Tien_nt1 = tien_nt,
			@Tien01 = tien0, @Tien_nt01 = tien_nt0
		FROM #Gltcb200
		WHERE ma_so = @Code

		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
				IF @CurrentOperator = '+' 
				BEGIN
					SELECT @Tien = @Tien + @Tien1, 
								@Tien_nt = @Tien_nt + @Tien_nt1, 
								@Tien0 = @Tien0 + @Tien01, 
								@Tien_nt0 = @Tien_nt0 + @Tien_nt01
				END
				ELSE
				BEGIN
					IF @CurrentOperator = '-' 
					BEGIN
						SELECT @Tien = @Tien - @Tien1, 
									@Tien_nt = @Tien_nt - @Tien_nt1, 
									@Tien0 = @Tien0 - @Tien01, 
									@Tien_nt0 = @Tien_nt0 - @Tien_nt01
					END
					ELSE
						IF @CurrentOperator = '*' 
						BEGIN
							SELECT @Tien = @Tien * @Tien1, 
										@Tien_nt = @Tien_nt * @Tien_nt1, 
										@Tien0 = @Tien0 * @Tien01, 
										@Tien_nt0 = @Tien_nt0 * @Tien_nt01
						END
						ELSE
							IF @CurrentOperator = '/' 
							BEGIN
								
								SELECT @Tien = CASE WHEN @Tien1 = 0 THEN 0 ELSE @Tien / @Tien1 END, 
										@Tien_nt = CASE WHEN @Tien_nt1 = 0 THEN 0 ELSE @Tien_nt / @Tien_nt1 END, 
										@Tien0 = CASE WHEN @Tien01 = 0 THEN 0 ELSE @Tien0 / @Tien01 END, 
										@Tien_nt0 = CASE WHEN @Tien_nt01 = 0 THEN 0 ELSE @Tien_nt0 / @Tien_nt01 END
							END
							
				END

			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END
		SELECT @Tien1 = 0, @Tien_nt1 = 0, @Tien01 = 0, @Tien_nt01 = 0
		
		EXEC dbo.Gltcb200;3 @No1, @Ma_so1, @Ts_nv1, @Cong_thuc1,
			@Tien01 OUTPUT, @Tien1 OUTPUT, @Tien_nt01 OUTPUT, @Tien_nt1 OUTPUT

		IF @CurrentOperator = '+' 
		BEGIN
			SELECT @Tien = @Tien + @Tien1, 
						@Tien_nt = @Tien_nt + @Tien_nt1, 
						@Tien0 = @Tien0 + @Tien01, 
						@Tien_nt0 = @Tien_nt0 + @Tien_nt01
		END
		ELSE
		BEGIN
			IF @CurrentOperator = '-' 
			BEGIN
				SELECT @Tien = @Tien - @Tien1, 
							@Tien_nt = @Tien_nt - @Tien_nt1, 
							@Tien0 = @Tien0 - @Tien01, 
							@Tien_nt0 = @Tien_nt0 - @Tien_nt01
			END
			ELSE
				IF @CurrentOperator = '*' 
				BEGIN
					SELECT @Tien = @Tien * @Tien1, 
								@Tien_nt = @Tien_nt * @Tien_nt1, 
								@Tien0 = @Tien0 * @Tien01, 
								@Tien_nt0 = @Tien_nt0 * @Tien_nt01
				END
				ELSE
					IF @CurrentOperator = '/' 
					BEGIN
						
						SELECT @Tien = CASE WHEN @Tien1 = 0 THEN 0 ELSE @Tien / @Tien1 END, 
								@Tien_nt = CASE WHEN @Tien_nt1 = 0 THEN 0 ELSE @Tien_nt / @Tien_nt1 END, 
								@Tien0 = CASE WHEN @Tien01 = 0 THEN 0 ELSE @Tien0 / @Tien01 END, 
								@Tien_nt0 = CASE WHEN @Tien_nt01 = 0 THEN 0 ELSE @Tien_nt0 / @Tien_nt01 END
				
				END
					
		END		
		
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END
	
	UPDATE #Gltcb200 SET 
		tien = ROUND(ISNULL(@Tien, 0),@Round), tien_nt = ROUND(ISNULL(@Tien_nt, 0),@Round_nt),
		tien0 = ROUND(ISNULL(@Tien0, 0),@Round), tien_nt0 = ROUND(ISNULL(@Tien_nt0, 0),@Round_nt)
	WHERE No = @No;

END


GO

/****** BBBB -----------------------Tinh cach chi tieu theo so du tk------------------ ******/
CREATE PROCEDURE [dbo].[Gltcb200];21                        
	@No INT,@Tk udt_para_ma_dm,
	@Ts_nv NUMERIC(1), 
	@cong_no char(1)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @Tk0 udt_para_ma_dm
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	SET @Tk0 = LTRIM(RTRIM(@Tk)) + '%'
	DECLARE @No_dn udt_tien,@Co_dn udt_tien,@No_ck udt_tien,@Co_ck udt_tien;
	DECLARE @No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt, @No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt;

	SELECT CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END ma_kh, tk,
		SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
		SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
		SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
		SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
	INTO #ButruTH
	FROM #SoDu
	WHERE RTRIM(tk) LIKE @Tk0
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
		
	SELECT CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END AS ma_kh, 
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
			SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
			SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
			INTO #tmp
	FROM #ButruTH
	GROUP BY CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END

	SELECT @No_dn = SUM(no_dn), @No_dn_nt = SUM(no_dn_nt),
		@Co_dn = SUM(co_dn), @Co_dn_nt = SUM(co_dn_nt),
		@No_ck = SUM(no_ck), @No_ck_nt = SUM(no_ck_nt),
		@Co_ck = SUM(co_ck), @Co_ck_nt = SUM(co_ck_nt)
	FROM #tmp
	
	--http://forum.fast.com.vn/showthread.php?t=17741
	IF @cong_no = 0
	BEGIN
		--làm theo fox fa10 giải quyet mã loi 154167206
		IF @Ts_nv = 1 --Tài khoản tài sản
			SELECT @Tien = @No_ck - @Co_ck, @Tien_nt = @No_ck_nt - @Co_ck_nt,
				@Tien0 = @No_dn - @Co_dn, @Tien_nt0 = @No_dn_nt - @Co_dn_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien = @Co_ck - @No_ck, @Tien_nt = @Co_ck_nt - @No_ck_nt,
				@Tien0 = @Co_dn - @No_dn, @Tien_nt0 = @Co_dn_nt - @No_dn_nt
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

	UPDATE #Gltcb200 SET tien = ROUND(ISNULL(@Tien, 0),@Round), tien_nt = ROUND(ISNULL(@Tien_nt, 0),@Round_nt),
		tien0 = ROUND(ISNULL(@Tien0, 0),@Round), tien_nt0 = ROUND(ISNULL(@Tien_nt0, 0),@Round_nt)
	WHERE No = @No;

END 



GO

--*********************** Lay theo so phat sinh ********************************
CREATE PROCEDURE [dbo].[Gltcb200];22 --Lay theo so phat sinh  
	@ngay_ct1 udt_ngay_ct,                
	@ngay_ct2 udt_ngay_ct,
	@ma_dvcs udt_para_ma_dm,
	@No INT,@Tk udt_para_ma_dm, @Tk_du udt_para_ma_dm,
	@Ts_nv NUMERIC(1),
	@cong_no char(1)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Tk0 udt_para_ma_dm, @Tk_du0 udt_para_ma_dm
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	SET @Tk0 = LTRIM(RTRIM(@Tk)) + '%'
	SET @Tk_du0 = LTRIM(RTRIM(@Tk_du)) + '%'
	DECLARE @Ps_no udt_tien,@Ps_co udt_tien
	DECLARE @Ps_no_nt udt_tien_nt, @Ps_co_nt udt_tien_nt;
	
	SELECT CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END AS ma_kh, tk,
		SUM(Ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
		SUM(Ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt
	INTO #ButruTH
	FROM ct00
	WHERE ngay_ct between @ngay_ct1 and @ngay_ct2 and ma_dvcs like @ma_dvcs and RTRIM(tk) LIKE @Tk0 and RTRIM(tk_du) LIKE @Tk_du0
	GROUP BY CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END, tk;
	
	UPDATE #ButruTH
			SET ps_no = ps_no - ps_co,
			ps_no_nt = ps_no_nt - ps_co_nt
			
	UPDATE #ButruTH
	SET ps_co = CASE WHEN ps_no > 0 THEN 0 ELSE -ps_no END,
	ps_co_nt = CASE WHEN ps_no_nt > 0 THEN 0 ELSE -ps_no_nt END,
	ps_no = CASE WHEN ps_no > 0 THEN ps_no ELSE 0 END,
	ps_no_nt = CASE WHEN ps_no_nt > 0 THEN ps_no_nt ELSE 0 END
			
	SELECT CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END AS ma_kh, 
		SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
		SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt
		INTO #tmp
	FROM #ButruTH
	GROUP BY CASE WHEN @cong_no = 0 THEN '' ELSE ma_kh END

	SELECT @Ps_no = SUM(Ps_no), @Ps_no_nt = SUM(ps_no_nt),
		@Ps_co = SUM(ps_co), @Ps_co_nt = SUM(ps_co_nt)
	FROM #tmp

	IF @Ts_nv = 1 --Tài khoản tài sản
		SELECT @Tien = @Ps_no, @Tien_nt = @Ps_no_nt,
			@Tien0 = 0, @Tien_nt0 = 0
	ELSE -- Tài khoản nguồn vốn
		SELECT @Tien = @Ps_co, @Tien_nt = @Ps_co_nt,
			@Tien0 = 0, @Tien_nt0 = 0
	
	UPDATE #Gltcb200 SET tien = ROUND(@Tien,@Round), tien_nt = ROUND(@Tien_nt,@Round_nt),
		tien0 = ROUND(@Tien0,@Round), tien_nt0 = ROUND(@Tien_nt0,@Round_nt)
	WHERE No = @No;
END 


