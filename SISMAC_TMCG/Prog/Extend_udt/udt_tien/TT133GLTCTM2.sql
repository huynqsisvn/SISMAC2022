IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TT133GLTCTM2' AND type = 'P')
 DROP PROCEDURE [TT133GLTCTM2]

GO






CREATE PROCEDURE [dbo].[TT133GLTCTM2]
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ngay_ct3 udt_ngay_ct,
	@Ngay_ct4 udt_ngay_ct,
	@Mau udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Bu_tru BIT,
	@Page VARCHAR(50),
	@computername VARCHAR(50)= '',
	@processid VARCHAR(50)= ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--select * from  #TmCkvv where tk like '2411'
	SELECT * 
	INTO #Mau
	FROM TT133GltctmMau WHERE (mau = @Mau OR (mau = '' AND hien_chi_tiet != 0)) AND page = @Page
	

	--SELECT * 
	--INTO #PageOld
	--FROM TT133GltctmMau WHERE @Mau != '' AND mau = @Mau AND page = @Page

	SELECT ROW_NUMBER() OVER(ORDER By stt) AS No, * 
	INTO #Cal
	FROM #Mau	
	WHERE kind != 4

	
	UPDATE #Cal SET tien = 0, tien_nt = 0,
		tien0 = 0, tien_nt0 = 0
		
	--Tính theo số dư tài khoản
	DECLARE @Ma_so udt_para_ma_dm,@Tk udt_tk_list,@Tk_du udt_tk_list,@Tk_giam_tru udt_tk_list,@Cach_tinh udt_cong_thuc
	DECLARE @no_co NUMERIC(1), @dau_cuoi NUMERIC(1), @cach_sd NUMERIC(1), @tang_giam NUMERIC(1), @Cong_no NUMERIC(1),@chi_tiet_tren_tong_tu NUMERIC(5,2),@chi_tiet_tren_tong_den NUMERIC(5,2),@kind numeric(1, 0), @chi_tiet numeric(1, 0), @hien_chi_tiet numeric(1, 0)
	DECLARE @Cac_ben_lq VARCHAR(MAX)
	
	DECLARE @No BIGINT, @Count BIGINT, @count1 BIGINT
	SELECT @Count = MAX(No) FROM #Cal
	SELECT @count1 = @Count
	--#MSG#
	PRINT N'Số chỉ tiêu:' + STR(@Count)

	--select * from #Cal
	SET @No = 1
	WHILE @No <= @Count
	BEGIN
		
		SELECT @Tk = tk, @Cach_tinh = cach_tinh,
			@no_co = no_co, @Cong_no = cong_no, @chi_tiet_tren_tong_tu = chi_tiet_tren_tong_tu, @chi_tiet_tren_tong_den = chi_tiet_tren_tong_den,
				@kind = kind, @chi_tiet = ISNULL(chi_tiet, 0), @hien_chi_tiet = hien_chi_tiet, @Tk_du = tk_du, @Tk_giam_tru = tk_giam_tru,
				@dau_cuoi = dau_cuoi, @cach_sd = cach_sd, @tang_giam = tang_giam,
				@Cac_ben_lq = LTRIM(RTRIM(ISNULL(cac_ben_lq, '')))
		FROM #Cal
		WHERE No = @No
		
		IF RTRIM(@Cach_tinh) != ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		--Neu khong hiện kết quả chi tiết theo đối tượng công nợ thi xoa lun
		--IF ISNULL(@chi_tiet,0) = '0' and ISNULL(@chi_tiet_tren_tong,0)!=0
		--BEGIN
		--	DELETE #Cal WHERE No = @No 
		--	--Tính chỉ tiêu kế tiếp
		--	SET @No = @No + 1
		--	CONTINUE
		--END
		
		IF @kind != 1 OR @cach_sd = 1
			EXEC dbo.TT133GLTCTM2;2 @No, @Tk,@Tk_du,@Tk_giam_tru, @no_co, @Cong_no, @chi_tiet_tren_tong_tu,@chi_tiet_tren_tong_den, @Bu_tru, @kind,@Count1, @chi_tiet, @hien_chi_tiet,@tang_giam,@Cac_ben_lq,@computername,@processid
		ELSE
			EXEC dbo.TT133GLTCTM2;4 @No, @Tk,@Tk_du,@Tk_giam_tru, @no_co, @Cong_no, @chi_tiet_tren_tong_tu,@chi_tiet_tren_tong_den, @Bu_tru, @kind,@Count1, @chi_tiet, @hien_chi_tiet,@dau_cuoi,@computername,@processid
		SELECT @Count1 = MAX(No) FROM #Cal
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END

	--Update các chỉ tiêu không âm
	--UPDATE #Cal SET tien = CASE WHEN lay_am = 1  THEN -tien ELSE tien END,
	--	tien_nt = CASE WHEN lay_am = 1  THEN -tien_nt ELSE tien_nt END,
	--	tien0 = CASE WHEN lay_am = 1 THEN -tien0 ELSE tien0 END,
	--	tien_nt0 = CASE WHEN lay_am = 1 THEN -tien_nt0 ELSE tien_nt0 END	
	--WHERE kind = 1
	--151911377
	UPDATE #Cal SET tien = CASE WHEN lay_am = 1 AND tien < 0  THEN 0 ELSE tien END,
		tien_nt = CASE WHEN lay_am = 1  AND tien_nt < 0 THEN 0 ELSE tien_nt END,
		tien0 = CASE WHEN lay_am = 1 AND tien0 < 0 THEN 0 ELSE tien0 END,
		tien_nt0 = CASE WHEN lay_am = 1 AND tien_nt0 < 0 THEN 0 ELSE tien_nt0 END	
	WHERE kind = 1
	
	--161114151448
	UPDATE #Cal SET tien = CASE WHEN ISNULL(lay_am, 1) = 1 AND tien < 0  THEN 0 ELSE tien END,
		tien_nt = CASE WHEN ISNULL(lay_am, 1) = 1  AND tien_nt < 0 THEN 0 ELSE tien_nt END,
		tien0 = CASE WHEN ISNULL(lay_am, 1) = 1 AND tien0 < 0 THEN 0 ELSE tien0 END,
		tien_nt0 = CASE WHEN ISNULL(lay_am, 1) = 1 AND tien_nt0 < 0 THEN 0 ELSE tien_nt0 END	
	WHERE kind = 1 AND page = 'CPXD'
	
	--UPDATE #Mau SET chi_tieu = SPACE((bac_ct - 1) * 3) + chi_tieu,
	--				chi_tieu2 = SPACE((bac_ct - 1) * 3) + chi_tieu2
	--	WHERE bac_ct > 1
	
	INSERT INTO #Cal
		SELECT 0, * FROM #Mau WHERE kind = 4

	--DELETE #Cal WHERE ma_so IN (SELECT ma_so FROM #PageOld)
	--INSERT INTO #Cal
	--	SELECT 0, * FROM #PageOld
	
	--SET @No = 0
	--UPDATE #Cal SET @No = No = @No + 1
	--SELECT @Count = MAX(No) FROM #Cal

	
		
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt
	
	DECLARE @Tien11 udt_tien,@Tien12 udt_tien,@Tien13 udt_tien
	DECLARE @Tien01 udt_tien,@Tien02 udt_tien,@Tien03 udt_tien
	
	DECLARE @ps_tang udt_tien,@ps_giam udt_tien
	DECLARE @ps_tang_nt udt_tien_nt,@ps_giam_nt udt_tien_nt

	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh,
			@no_co = no_co, @Cong_no = cong_no, @tang_giam = tang_giam
		FROM #Cal
		WHERE No = @No

		PRINT '<< ' + LTRIM(STR(@No)) + ':' + @Ma_so + '>>'
	
		IF RTRIM(@Cach_tinh) = ''
		BEGIN
			--Tính chỉ tiêu kế tiếp
			SET @No = @No + 1
			CONTINUE
		END
		--select *
		--FROM #Cal
		--WHERE No = @No
		SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0,
			@Tien11 = 0, @Tien12 = 0, @Tien13 = 0,
			@Tien01 = 0, @Tien02 = 0, @Tien03 = 0,
			@ps_tang = 0, @ps_giam = 0, @ps_tang_nt = 0,@ps_giam_nt = 0
		EXEC dbo.TT133GLTCTM2;3 @No, @Ma_so, @no_co, @Cong_no, @Cach_tinh, @tang_giam,
			 @Tien0 OUTPUT, @Tien OUTPUT,@Tien_nt0 OUTPUT, @Tien_nt OUTPUT,
			 @ps_tang OUTPUT, @ps_giam OUTPUT, @ps_tang_nt OUTPUT, @ps_giam_nt OUTPUT,
			 @Tien11 OUTPUT, @Tien12 OUTPUT, @Tien13 OUTPUT,
			@Tien01 OUTPUT, @Tien02 OUTPUT, @Tien03 OUTPUT
		--select *
		--FROM #Cal
		--WHERE No = @No
		--Tính chỉ tiêu kế tiếp
		SET @No = @No + 1
	END
	
	--UPDATE #Cal SET Ck1 = Tien, Ck_nt1 = Tien_nt,
	--				Ck0 = Tien0, Ck_nt0 = Tien_nt0
	--delete #cal where mau = ''
	SELECT * FROM #Cal ORDER BY ma_so,no
END











-- ================= Tính các chỉ tiêu lấy số dư tài khoản












GO




CREATE PROCEDURE [dbo].[TT133GLTCTM2];2
	@No INT,@Tk udt_tk_list,
	@Tk_du udt_tk_list,
	@Tk_giam_tru udt_tk_list,
	@no_co NUMERIC(1), @Cong_no NUMERIC(1),
	@chi_tiet_tren_tong_tu numeric(5,2),
	@chi_tiet_tren_tong_den numeric(5,2),
	@Bu_tru INT, @kind numeric(1,0), @Count INT,
	@chi_tiet INT, @hien_chi_tiet INT,
	@tang_giam NUMERIC(1),
	@Cac_ben_lq VARCHAR(MAX),
	@computername VARCHAR(50)= '',
	@processid VARCHAR(50)= ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	PRINT '======================'
	PRINT 'Chi tieu <;2>: ' + STR(@No) + ', Tk: ' + @Tk
	DECLARE @sqlCommand nvarchar(MAX), @sqlParameters nvarchar(MAX)
	DECLARE @Tk0 NVARCHAR(MAX),@Tk_du0 NVARCHAR(MAX),@Tk_giam_tru0 NVARCHAR(MAX)
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	DECLARE @ps_tang udt_tien,@ps_giam udt_tien
	DECLARE @ps_tang_nt udt_tien_nt,@ps_giam_nt udt_tien_nt 
	SELECT @Tk0 = NULL,@Tk_du0 = NULL,@Tk_giam_tru0 = NULL
	
	SELECT @Tk0 = COALESCE(@Tk0 + ' OR tk LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk,',')
	
	SELECT @Tk_du0 = COALESCE(@Tk_du0 + ' OR tk_du LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk_du LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk_du,',')
	
	SELECT @Tk_giam_tru0 = COALESCE(@Tk_giam_tru0 + ' OR tk_du NOT LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk_du NOT LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk_giam_tru,',')
	
	SELECT @Tk0='('+ISNULL(@Tk0,'1=1')+')',
		@Tk_du0='('+ISNULL(@Tk_du0,'1=1')+')',
		@Tk_giam_tru0='('+ISNULL(@Tk_giam_tru0,'1=1')+')'
	
	--if @chi_tiet_tren_tong_tu = 0
	--	SET @chi_tiet_tren_tong_tu = 0.01
		
	DECLARE @LqCmd NVARCHAR(MAX)
	SET @LqCmd = CASE WHEN @Cac_ben_lq = '' THEN '' ELSE ' AND dbo.InList(a.ma_kh, ''' + @Cac_ben_lq + ''', '','') = 1' END
	
	if @chi_tiet_tren_tong_den = 0
		SET @chi_tiet_tren_tong_den = 100
	 
	DECLARE @No_dn udt_tien, @Co_dn udt_tien, @No_ck udt_tien, @Co_ck udt_tien;
	DECLARE @ps_no udt_tien, @ps_co udt_tien, @ps_no_nt udt_tien, @ps_co_nt udt_tien;
	DECLARE @No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt, @No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt;

		SELECT (select udt_para_ma_dm from udt where 1 = 0) as key_field, 
			tk,
			no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt,
				no_ck as ps_no, no_ck_nt as ps_no_nt,
				co_ck as ps_co, co_ck_nt as ps_co_nt
			INTO #ButruTH
		FROM TT133TmpSoDu
		WHERE 1 = 0
		
		IF @kind = 1
		BEGIN
			if @chi_tiet = 0 
			BEGIN
				exec('SELECT 
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
				
				INSERT INTO #ButruTH(no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH1;')
				
			END
			IF @chi_tiet = 1
			BEGIN
				exec('SELECT tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				
				INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH1
				GROUP BY tk;')

			END
			if @chi_tiet = 2
			BEGIN
				exec('SELECT ma_kh,
						tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu 
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH1 a
					WHERE 1 = 1 ' + @LqCmd + '
						--EXISTS(SELECT 1 FROM dmtk0 b WHERE b.tk0 LIKE (RTRIM(a.tk) + ''%'') AND dbo.InList(a.ma_kh, b.cac_ben_lq, '','') = 1)
				GROUP BY ma_kh, tk;')
			END
			BEGIN
				exec('SELECT ma_vv,
						tk,
						du_no00 as no_ck, du_no_nt00 as no_ck_nt,
						du_co00 as co_ck, du_co_nt00 as co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM tt133tmCkvv
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH1
				GROUP BY ma_vv, tk;')
		
			END
		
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
	
			IF @tang_giam = 1
			BEGIN
				if @chi_tiet = 0 OR @chi_tiet = 1
				BEGIN
					exec('INSERT INTO #ButruTH(tk,ps_no,ps_no_nt,ps_co,ps_co_nt)
					SELECT tk,
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt)
					FROM tt133tmCt00Tmp
					WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
					GROUP BY tk;')
					if @tk = '21711'
					begin
						print('INSERT INTO #ButruTH(tk,ps_no,ps_no_nt,ps_co,ps_co_nt)
					SELECT tk,
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt)
					FROM tt133tmCt00Tmp
					WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
					GROUP BY tk;')
					end
				END
				IF @chi_tiet = 2
				BEGIN
				PRINT 'Here 111'
					exec('INSERT INTO #ButruTH(key_field,tk,ps_no,ps_no_nt,ps_co,ps_co_nt)
					SELECT ma_kh, tk,
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt)
					FROM tt133tmCt00Tmp a
					WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
						' + @LqCmd + '
							--AND EXISTS(SELECT 1 FROM dmtk0 b WHERE b.tk0 LIKE (RTRIM(a.tk) + ''%'') AND dbo.InList(a.ma_kh, b.cac_ben_lq, '','') = 1)
					GROUP BY ma_kh, tk;')
				END
				IF @chi_tiet = 3
				BEGIN
					exec('INSERT INTO #ButruTH(key_field,tk,ps_no,ps_no_nt,ps_co,ps_co_nt)
					SELECT ma_vv, tk,
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt),
						0, 0,
						0, 0
					FROM tt133tmCt00Tmp
					WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
					GROUP BY ma_vv, tk;')
				END
				IF @chi_tiet = 4
				BEGIN
					exec('INSERT INTO #ButruTH(key_field,tk,ps_no,ps_no_nt,ps_co,ps_co_nt)
					SELECT ma_phi, tk,
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt),
						0, 0,
						0, 0
					FROM tt133tmCt00Tmp
					WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
					GROUP BY ma_phi, tk;')
				END
			END

		END
		IF @kind = 2
		BEGIN
			if @chi_tiet = 0 OR @chi_tiet = 1
			BEGIN

				exec('INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
								no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
				GROUP BY tk;')
				exec('INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
								no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)					
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY tk;')
			END
			IF @chi_tiet = 2
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp a
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
						' + @LqCmd + '
						--AND EXISTS(SELECT 1 FROM dmtk0 b WHERE b.tk0 LIKE (RTRIM(a.tk) + ''%'') AND dbo.InList(a.ma_kh, b.cac_ben_lq, '','') = 1)
				GROUP BY ma_kh, tk;')
				
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
				FROM tt133tmCt00Tmp0 a
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
						' + @LqCmd + '
						--AND EXISTS(SELECT 1 FROM dmtk0 b WHERE b.tk0 LIKE (RTRIM(a.tk) + ''%'') AND dbo.InList(a.ma_kh, b.cac_ben_lq, '','') = 1)
				GROUP BY ma_kh, tk;')
			END
			IF @chi_tiet = 3
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_vv, tk;')
				
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_vv, tk;')
			END
			IF @chi_tiet = 4
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_phi, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_phi, tk;')
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_phi, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)					
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_phi, tk;')

			END
		END
		exec [SetNullToDefaultValueOfTempDb] '#ButruTH'
		

		SELECT key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt,
				ps_no, ps_no_nt,
				ps_co, ps_co_nt
				INTO #Tongpsct
		FROM #ButruTH
		WHERE 1 = 0
		
		if @chi_tiet = 0
		BEGIN
			IF @kind = 1
				INSERT INTO #Tongpsct( 
					no_ck, no_ck_nt,
					co_ck, co_ck_nt,
					no_dn, no_dn_nt,
					co_dn, co_dn_nt,
					ps_no, ps_no_nt,
					ps_co, ps_co_nt)
				SELECT SUM(no_ck) - SUM(co_ck), SUM(no_ck_nt) - SUM(co_ck_nt),
						SUM(co_ck) - SUM(no_ck), SUM(co_ck_nt) - SUM(no_ck_nt),
						SUM(no_dn) - SUM(co_dn), SUM(no_dn_nt) - SUM(co_dn_nt),
						SUM(co_dn) - SUM(no_dn), SUM(co_dn_nt) - SUM(no_dn_nt),
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt)
				FROM #ButruTH
			IF @kind = 2
			BEGIN
				INSERT INTO #Tongpsct( 
					no_ck, no_ck_nt,
					co_ck, co_ck_nt,
					no_dn, no_dn_nt,
					co_dn, co_dn_nt,
					ps_no, ps_no_nt,
					ps_co, ps_co_nt)
				SELECT SUM(no_ck), SUM(no_ck_nt),
						SUM(co_ck), SUM(co_ck_nt),
						SUM(no_dn), SUM(no_dn_nt),
						SUM(co_dn), SUM(co_dn_nt),
						SUM(ps_no), SUM(ps_no_nt),
						SUM(ps_co), SUM(ps_co_nt)
				FROM #ButruTH
			END
		END
		if @chi_tiet = 1 -- theo tk
		BEGIN
			INSERT INTO #Tongpsct(key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt,
				ps_no, ps_no_nt,
				ps_co, ps_co_nt)
			SELECT tk, 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
			FROM #ButruTH
			GROUP BY tk
		END
		if @chi_tiet = 2 OR @chi_tiet = 3 OR @chi_tiet = 4-- theo ma_kh,ma_vv,ma_phi
		BEGIN
			INSERT INTO #Tongpsct(key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt,
				ps_no, ps_no_nt,
				ps_co, ps_co_nt)
			SELECT key_field, 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
			FROM #ButruTH
			GROUP BY key_field
			
			--SELECT * FROM #cal where no = @no
			--	SELECT * FROM #ButruTH
		END
					
		SELECT SUM(no_dn) no_dn, SUM(no_dn_nt) no_dn_nt,
				SUM(co_dn) co_dn, SUM(co_dn_nt) co_dn_nt,
				SUM(no_ck) no_ck, SUM(no_ck_nt) no_ck_nt,
				SUM(co_ck) co_ck, SUM(co_ck_nt) co_ck_nt,
				SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt,
				SUM(ps_co) as ps_co, SUM(ps_co_nt) as ps_co_nt
				INTO #Tongps
		FROM #Tongpsct

		
		IF ISNULL(@chi_tiet,0) > 0 
		BEGIN
			SELECT a.key_field, a.no_dn, a.no_dn_nt,
				a.co_dn, a.co_dn_nt,
				a.no_ck, a.no_ck_nt,
				a.co_ck, a.co_ck_nt,
				a.ps_no,a.ps_co,
				a.ps_no_nt,a.ps_co_nt
				INTO #chi_tiet
			FROM #Tongpsct a, #Tongps b
			--http://forum.fast.com.vn/showthread.php?t=13537
			WHERE (@no_co = 1 AND (a.no_ck > 0 OR @hien_chi_tiet = 0) AND a.no_ck >= (b.no_ck * @chi_tiet_tren_tong_tu / 100) AND a.no_ck <= (b.no_ck * @chi_tiet_tren_tong_den / 100)) 
				OR (@no_co = 2 AND (a.co_ck > 0 OR @hien_chi_tiet = 0) AND a.co_ck >= (b.co_ck * @chi_tiet_tren_tong_tu / 100) AND a.co_ck <= (b.co_ck * @chi_tiet_tren_tong_den / 100))
				OR (@no_co = 1 AND a.ps_no > 0 AND a.ps_no >= (b.ps_no * @chi_tiet_tren_tong_tu / 100) AND a.ps_no <= (b.ps_no * @chi_tiet_tren_tong_den / 100)) 
				OR (@no_co = 2 AND a.ps_co > 0 AND a.ps_co >= (b.ps_co * @chi_tiet_tren_tong_tu / 100) AND a.ps_co <= (b.ps_co * @chi_tiet_tren_tong_den / 100))
				
			--select * from #cal where no = @no
			--select * from #chi_tiet
			--Lấy thong tin dòng tong sau do insert chi tiet dua tren dong tong
			SELECT IDENTITY(INT,1,1) as id,*
					,CAST(NULL as NVARCHAR(MAX)) as ten
					,CAST(NULL as NVARCHAR(MAX)) as ten2
				INTO #tbchitiet
			FROM #Cal a, #chi_tiet b
			WHERE No = @No AND b.key_field not like '';
			--select '#Tongpstheokh',* from #Tongpstheokh
			--if @no = 45
			--select * from #chi_tiet
			SELECT @No_dn = SUM(a.no_dn), @No_dn_nt = SUM(a.no_dn_nt),
					@Co_dn = SUM(a.co_dn), @Co_dn_nt = SUM(a.co_dn_nt),
					@No_ck = SUM(a.no_ck), @No_ck_nt = SUM(a.no_ck_nt),
					@Co_ck = SUM(a.co_ck), @Co_ck_nt = SUM(a.co_ck_nt),
					@ps_no = SUM(a.ps_no), @ps_no_nt = SUM(a.ps_no_nt),
					@ps_co = SUM(a.ps_co), @ps_co_nt = SUM(a.ps_co_nt)
			FROM #chi_tiet a
				
			if (select count(1) from #tbchitiet) > 0 AND @hien_chi_tiet = 1
			BEGIN
				IF @chi_tiet = 1
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_tk,
						ten2 = ten_tk2
					FROM #tbchitiet a INNER JOIN dmtk b ON a.key_field = b.tk
				END
				IF @chi_tiet = 2
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_kh,
						ten2 = ten_kh2
					FROM #tbchitiet a INNER JOIN dmkh b ON a.key_field = b.ma_kh
				END
				IF @chi_tiet = 3
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_vv,
						ten2 = ten_vv2
					FROM #tbchitiet a INNER JOIN dmvv b ON a.key_field = b.ma_vv
				END
				IF @chi_tiet = 4
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_phi,
						ten2 = ten_phi2
					FROM #tbchitiet a INNER JOIN dmphi b ON a.key_field = b.ma_phi
				END
				
				UPDATE #tbchitiet
				SET no = @Count + id,
					chi_tieu = ten,
					chi_tieu2 = ten2,
					tien = CASE WHEN @no_co = 1 THEN no_ck ELSE co_ck END,
					tien_nt = CASE WHEN @no_co = 1 THEN no_ck_nt ELSE co_ck_nt END,
					tien0 = CASE WHEN @no_co = 1 THEN no_dn ELSE co_dn END,
					tien_nt0 = CASE WHEN @no_co = 1 THEN no_dn_nt ELSE co_dn_nt END,
					dong_chi_tiet = 1
						
						
				--select '#tbchitiet',@maxNo,* from #tbchitiet
				DECLARE @FieldsOut VARCHAR(4000)
				EXEC [GetMergeFields] '#tbchitiet','#Cal',@FieldsOut OUTPUT
		
				EXEC ('INSERT INTO #Cal ( ' + @FieldsOut + ')
				SELECT ' + @FieldsOut + '
				FROM #tbchitiet')

				--DELETE #Cal WHERE No = @No 

				--return;
			END
		END
		ELSE
		BEGIN
			SELECT @No_dn = no_dn, @No_dn_nt = no_dn_nt,
				@Co_dn = co_dn, @Co_dn_nt = co_dn_nt,
				@No_ck = no_ck, @No_ck_nt = no_ck_nt,
				@Co_ck = co_ck, @Co_ck_nt = co_ck_nt,
				@ps_no = ps_no, @ps_no_nt = ps_no_nt,
				@ps_co = ps_co, @ps_co_nt = ps_co_nt
			FROM #Tongps
			
		END
		--if @tk = '411'
		--begin
		--	select * from #Tongps
		--	select @No_dn , @No_dn_nt ,
		--		@Co_dn , @Co_dn_nt ,
		--		@No_ck , @No_ck_nt ,
		--		@Co_ck , @Co_ck_nt ,
		--		@ps_no , @ps_no_nt ,
		--		@ps_co , @ps_co_nt 
		--end
		
		IF @no_co = 1
			SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
				@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt,
				@ps_tang = @ps_no, @ps_tang_nt = @ps_no_nt,
				@ps_giam = @ps_co, @ps_giam_nt = @ps_co_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
				@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt,
				@ps_tang = @ps_co, @ps_tang_nt = @ps_co_nt,
				@ps_giam = @ps_no, @ps_giam_nt = @ps_no_nt

	
	SELECT @Tien = ISNULL(@Tien, 0), @Tien_nt = ISNULL(@Tien_nt, 0),
		@Tien0 = ISNULL(@Tien0, 0), @Tien_nt0 = ISNULL(@Tien_nt0, 0),
		@ps_tang = ISNULL(@ps_tang, 0), @ps_tang_nt = ISNULL(@ps_tang_nt, 0),
		@ps_giam = ISNULL(@ps_giam, 0), @ps_giam_nt = ISNULL(@ps_giam_nt, 0)
	
	UPDATE #Cal SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0,
		ps_tang = @ps_tang, ps_tang_nt = @ps_tang_nt,
		ps_giam = @ps_giam, ps_giam_nt = @ps_giam_nt
	WHERE No = @No AND ISNULL(dong_chi_tiet,0) = 0;

END 














-- ================= Tính các chỉ tiêu theo công thức












GO




CREATE PROCEDURE [dbo].[TT133GLTCTM2];3
	@No INT,@Ma_so udt_para_ma_dm,
	@no_co NUMERIC(1), @Cong_no NUMERIC(1),
	@Cong_thuc udt_cong_thuc,
	@tang_giam numeric(1),
	@Tien0 udt_tien OUTPUT,@Tien udt_tien OUTPUT,
	@Tien_nt0 udt_tien_nt OUTPUT,@Tien_nt udt_tien_nt OUTPUT,
	@ps_tang udt_tien OUTPUT, @ps_giam udt_tien OUTPUT, 
	@ps_tang_nt udt_tien_nt OUTPUT, @ps_giam_nt  udt_tien_nt OUTPUT,
	@Tien11 udt_tien OUTPUT, @Tien12 udt_tien OUTPUT, @Tien13 udt_tien OUTPUT,
	@Tien_01 udt_tien OUTPUT, @Tien02 udt_tien OUTPUT, @Tien03 udt_tien OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Tk0 udt_para_ma_dm,@Ma udt_para_ma_dm

	DECLARE @No1 INT,@Ma_so1 udt_para_ma_dm,@tang_giam1 NUMERIC(1),
		@no_co1 NUMERIC(1), @Cong_no1 NUMERIC(1),
		@Cong_thuc1 udt_cong_thuc, @Operator CHAR(1),@CurrentOperator CHAR(1)
	DECLARE @Tien01 udt_tien,@Tien1 udt_tien
	DECLARE @Tien_nt01 udt_tien_nt,@Tien_nt1 udt_tien_nt 
	
	DECLARE @Tien111 udt_tien,@Tien121 udt_tien,@Tien131 udt_tien
	DECLARE @Tien011 udt_tien,@Tien021 udt_tien,@Tien031 udt_tien
	
	DECLARE @ps_tang1 udt_tien,@ps_giam1 udt_tien
	DECLARE @ps_tang_nt1 udt_tien_nt,@ps_giam_nt1 udt_tien_nt 
	
	SELECT @Tien = 0, @Tien_nt = 0, @Tien0 = 0, @Tien_nt0 = 0,
		@ps_tang = 0, @ps_giam = 0, @ps_tang_nt = 0, @ps_giam_nt = 0,
		@Tien11 = 0, @Tien12 = 0, @Tien13 = 0,
		@Tien01 = 0, @Tien02 = 0, @Tien03 = 0
			
	SELECT IDENTITY(INT, 1, 1) AS ID, items code, operator
	INTO #CodeList
	FROM dbo.formulasplit(@Cong_thuc, '+-')
	
	DECLARE @Code VARCHAR(50)
	DECLARE @ID INT, @Count INT
	SELECT @Count = MAX(ID) FROM #CodeList
	SET @CurrentOperator = '+'
	
	--#MSG#
	PRINT '==================== ' + RTRIM(@Cong_thuc) + ' ==========================='
	--#MSG#
	PRINT N'Chỉ tiêu:' + 'No: ' + STR(@No) + '/' + @Ma_so + ': '
	
	--#MSG#
	PRINT N'Số phép toán cộng:' + STR(@Count)
	--select @Ma_so
	SET @ID = 1
	WHILE @ID <= @Count
	BEGIN
		SELECT @Code = RTRIM(code), @Operator = operator
		FROM #CodeList
		WHERE ID = @ID
		
		SELECT @Tien1 = 0, @Tien_nt1 = 0, @Tien01 = 0 , @Tien_nt01 = 0,
				@ps_tang1 = 0, @ps_giam1 = 0, @ps_tang_nt1 = 0, @ps_giam_nt1 = 0,
				@Tien111 = 0, @Tien121 = 0, @Tien131 = 0,
				@Tien011 = 0, @Tien021 = 0, @Tien031 = 0
		
		SELECT @No1 = MAX(No), @Ma_so1 = ma_so, @Cong_thuc1 = MAX(cach_tinh), @tang_giam1 = MAX(tang_giam),
			@no_co1 = MAX(no_co), @Cong_no1 = MAX(cong_no),
			@Tien1 = SUM(tien), @Tien_nt1 = SUM(tien_nt),
			@Tien01 = SUM(tien0), @Tien_nt01 = SUM(tien_nt0),
			@ps_tang1 = SUM(ps_tang), @ps_giam1 = SUM(ps_giam),
			@ps_tang_nt1 = SUM(ps_tang_nt), @ps_giam_nt1 = SUM(ps_giam_nt),
			@Tien111 = SUM(Tien11), @Tien121 = SUM(Tien12), @Tien131 = SUM(Tien13),
			@Tien011 = SUM(Tien01), @Tien021 = SUM(Tien02), @Tien031 = SUM(Tien03)
		FROM #Cal
		WHERE ma_so = @Code AND ISNULL(dong_chi_tiet,0) = 0
		GROUP BY ma_so
		
		IF RTRIM(@Cong_thuc1) = ''
		BEGIN
			IF @CurrentOperator = '+' 
				SELECT @Tien = @Tien + @Tien1, 
						@Tien_nt = @Tien_nt + @Tien_nt1, 
						@Tien0 = @Tien0 + @Tien01, 
						@Tien_nt0 = @Tien_nt0 + @Tien_nt01,
						@ps_tang = @ps_tang + @ps_tang1, 
						@ps_giam = @ps_giam + @ps_giam1,
						@ps_tang_nt = @ps_tang_nt + @ps_tang_nt1, 
						@ps_giam_nt = @ps_giam_nt + @ps_giam_nt1,
						@Tien11 = @Tien11 + @Tien111, 
						@Tien12 = @Tien12 + @Tien121, 
						@Tien13 = @Tien13 + @Tien131,
						@Tien_01 = @Tien_01 + @Tien011, 
						@Tien02 = @Tien02 + @Tien021, 
						@Tien03 = @Tien03 + @Tien031
			ELSE
				SELECT @Tien = @Tien - @Tien1, 
						@Tien_nt = @Tien_nt - @Tien_nt1, 
						@Tien0 = @Tien0 - @Tien01, 
						@Tien_nt0 = @Tien_nt0 - @Tien_nt01,
						@ps_tang = @ps_tang - @ps_tang1, 
						@ps_giam = @ps_giam - @ps_giam1,
						@ps_tang_nt = @ps_tang_nt - @ps_tang_nt1, 
						@ps_giam_nt = @ps_giam_nt - @ps_giam_nt1,
						@Tien11 = @Tien11 - @Tien111, 
						@Tien12 = @Tien12 - @Tien121, 
						@Tien13 = @Tien13 - @Tien131,
						@Tien_01 = @Tien_01 - @Tien011, 
						@Tien02 = @Tien02 - @Tien021, 
						@Tien03 = @Tien03 - @Tien031
			--Tính chỉ tiêu kế tiếp
			SET @ID = @ID + 1
			SET @CurrentOperator = @Operator
			CONTINUE
		END
		SELECT @Tien1 = 0, @Tien_nt1 = 0, @Tien01 = 0, @Tien_nt01 = 0,
				@ps_tang1 = 0, @ps_giam1 = 0, @ps_tang_nt1 = 0, @ps_giam_nt1 = 0,
				@Tien111 = 0, @Tien121 = 0, @Tien131 = 0,
				@Tien011 = 0, @Tien021 = 0, @Tien031 = 0
		
		EXEC dbo.TT133GLTCTM2;3 @No1, @Ma_so1, @no_co1, @Cong_no1, @Cong_thuc1,
			@tang_giam1,
			@Tien01 OUTPUT, @Tien1 OUTPUT, @Tien_nt01 OUTPUT, @Tien_nt1 OUTPUT,
			@ps_tang1 OUTPUT, @ps_giam1 OUTPUT, @ps_tang_nt1 OUTPUT, @ps_giam_nt1 OUTPUT,
			@Tien111 OUTPUT, @Tien121 OUTPUT, @Tien131 OUTPUT,
			@Tien011 OUTPUT, @Tien021 OUTPUT, @Tien031 OUTPUT
			
		IF @CurrentOperator = '+' 
			SELECT @Tien = @Tien + @Tien1, 
					@Tien_nt = @Tien_nt + @Tien_nt1, 
					@Tien0 = @Tien0 + @Tien01, 
					@Tien_nt0 = @Tien_nt0 + @Tien_nt01,
					@ps_tang = @ps_tang + @ps_tang1, 
					@ps_giam = @ps_giam + @ps_giam1,
					@ps_tang_nt = @ps_tang_nt + @ps_tang_nt1, 
					@ps_giam_nt = @ps_giam_nt + @ps_giam_nt1,
					@Tien11 = @Tien11 + @Tien111, 
					@Tien12 = @Tien12 + @Tien121, 
					@Tien13 = @Tien13 + @Tien131,
					@Tien_01 = @Tien_01 + @Tien011, 
					@Tien02 = @Tien02 + @Tien021, 
					@Tien03 = @Tien03 + @Tien031
		ELSE
			SELECT @Tien = @Tien - @Tien1, 
					@Tien_nt = @Tien_nt - @Tien_nt1, 
					@Tien0 = @Tien0 - @Tien01, 
					@Tien_nt0 = @Tien_nt0 - @Tien_nt01,
					@ps_tang = @ps_tang - @ps_tang1, 
					@ps_giam = @ps_giam - @ps_giam1,
					@ps_tang_nt = @ps_tang_nt - @ps_tang_nt1, 
					@ps_giam_nt = @ps_giam_nt - @ps_giam_nt1,
					@Tien11 = @Tien11 - @Tien111, 
					@Tien12 = @Tien12 - @Tien121, 
					@Tien13 = @Tien13 - @Tien131,
					@Tien_01 = @Tien_01 - @Tien011, 
					@Tien02 = @Tien02 - @Tien021, 
					@Tien03 = @Tien03 - @Tien031
		--Tính chỉ tiêu kế tiếp
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
	END
	--select @Ma_so
	PRINT '---------------No: ' + STR(@No) + '/' + @Ma_so + ': ' + STR(@Tien) + '/' + STR(@Tien0)
	UPDATE #Cal SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0,
		ps_tang = CASE WHEN @tang_giam = 1 THEN @ps_tang ELSE 0 END, ps_giam = CASE WHEN @tang_giam = 1 THEN @ps_giam ELSE 0 END,
		ps_tang_nt = CASE WHEN @tang_giam = 1 THEN @ps_tang_nt ELSE 0 END, ps_giam_nt = CASE WHEN @tang_giam = 1 THEN @ps_giam_nt ELSE 0 END,
		Tien11 = @Tien11, 
		Tien12 = @Tien12, 
		Tien13 = @Tien13,
		Tien01 = @Tien_01, 
		Tien02 = @Tien02, 
		Tien03 = @Tien03
		
	WHERE No = @No;
END













GO




CREATE PROCEDURE [dbo].[TT133GLTCTM2];4
	@No INT,@Tk udt_tk_list,
	@Tk_du udt_tk_list,
	@Tk_giam_tru udt_tk_list,
	@no_co NUMERIC(1), @Cong_no NUMERIC(1),
	@chi_tiet_tren_tong_tu numeric(5,2),
	@chi_tiet_tren_tong_den numeric(5,2),
	@Bu_tru INT, @kind numeric(1,0), @Count INT,
	@chi_tiet INT, @hien_chi_tiet INT,
	@dau_cuoi NUMERIC(1),
	@computername VARCHAR(50)= '',
	@processid VARCHAR(50)= ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	PRINT '======================'
	PRINT 'Chi tieu <;4>: ' + STR(@No) + ', Tk: ' + @Tk
	
	DECLARE @sqlCommand nvarchar(MAX), @sqlParameters nvarchar(MAX)
	DECLARE @Tk0 NVARCHAR(MAX),@Tk_du0 NVARCHAR(MAX),@Tk_giam_tru0 NVARCHAR(MAX)
	DECLARE @Tien0 udt_tien,@Tien udt_tien
	DECLARE @Tien_nt0 udt_tien_nt,@Tien_nt udt_tien_nt 
	
	SELECT @Tk0 = NULL,@Tk_du0 = NULL,@Tk_giam_tru0 = NULL
	SELECT @Tk0 = COALESCE(@Tk0 + ' OR tk LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk,',')
	
	SELECT @Tk_du0 = COALESCE(@Tk_du0 + ' OR tk_du LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk_du LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk_du,',')
	
	SELECT @Tk_giam_tru0 = COALESCE(@Tk_giam_tru0 + ' OR tk_du NOT LIKE '''+ LTRIM(RTRIM(items)) + '%''','tk_du NOT LIKE '''+ LTRIM(RTRIM(items)) + '%''')
	FROM dbo.split(@Tk_giam_tru,',')
	
	SELECT @Tk0='('+ISNULL(@Tk0,'1=1')+')',
		@Tk_du0='('+ISNULL(@Tk_du0,'1=1')+')',
		@Tk_giam_tru0='('+ISNULL(@Tk_giam_tru0,'1=1')+')'
	
	if @chi_tiet_tren_tong_tu = 0
		SET @chi_tiet_tren_tong_tu = 0.01
		
	if @chi_tiet_tren_tong_den = 0
		SET @chi_tiet_tren_tong_den = 100
	 
	DECLARE @No_dn udt_tien, @Co_dn udt_tien, @No_ck udt_tien, @Co_ck udt_tien;
	DECLARE @No_dn_nt udt_tien_nt, @Co_dn_nt udt_tien_nt, @No_ck_nt udt_tien_nt, @Co_ck_nt udt_tien_nt;

		SELECT (select udt_para_ma_dm from udt where 1 = 0) as key_field, 
			tk,
			no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
			INTO #ButruTH
		FROM TT133TmpSoDu
		WHERE 1 = 0

		IF @kind = 1
		BEGIN
			if @chi_tiet = 0 
			BEGIN								
				exec('SELECT 
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
					
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					0, 0,
					0, 0
				FROM #ButruTH1;
				ELSE
				INSERT INTO #ButruTH(no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT 
					SUM(no_dn), SUM(no_dn_nt),
					SUM(co_dn), SUM(co_dn_nt),
					0, 0,
					0, 0
				FROM #ButruTH1;')
				
				exec('SELECT 
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH10
					FROM TT133TmpSoDu0
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
					
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT 
					0, 0,
					0, 0,
					SUM(no_ck) as no_dn, SUM(no_ck_nt) as no_dn_nt,
					SUM(co_ck) as co_dn, SUM(co_ck_nt) as co_dn_nt
				FROM #ButruTH10;
				ELSE 
				INSERT INTO #ButruTH(no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT 
					0, 0,
					0, 0,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH10;')
				
			END
			IF @chi_tiet = 1
			BEGIN	
				exec('SELECT tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					0, 0,
					0, 0
				FROM #ButruTH1
				GROUP BY tk;
				ELSE
				INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					0,0,
					0,0
				FROM #ButruTH1
				GROUP BY tk;')
				
				exec('SELECT tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH10
					FROM TT133TmpSoDu0
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH10
					SET tk = b.items
					FROM #ButruTH10 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					0,0,
					0,0,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
				FROM #ButruTH10
				GROUP BY tk;
				ELSE
				INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					0,0,
					0,0,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH10
				GROUP BY tk;')
			END
			if @chi_tiet = 2
			BEGIN
				exec('SELECT ma_kh,
						tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM TT133TmpSoDu
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					0,0,
					0,0
				FROM #ButruTH1
				GROUP BY ma_kh, tk;
				ELSE
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					0,0,
					0,0
				FROM #ButruTH1
				GROUP BY ma_kh, tk;')
				
				exec('SELECT ma_kh,
						tk,
						no_ck, no_ck_nt,
						co_ck, co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH10
					FROM TT133TmpSoDu0
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH10
					SET tk = b.items
					FROM #ButruTH10 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					0,0,
					0,0,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
				FROM #ButruTH10
				GROUP BY ma_kh, tk;
				ELSE
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					0,0,
					0,0,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH10
				GROUP BY ma_kh, tk;')
			END
			IF @chi_tiet = 3
			BEGIN
				exec('SELECT ma_vv,
						tk,
						du_no00 as no_ck, du_no_nt00 as no_ck_nt,
						du_co00 as co_ck, du_co_nt00 as co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH1
					FROM tt133tmCkvv
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH1
					SET tk = b.items
					FROM #ButruTH1 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					0,0,
					0,0
				FROM #ButruTH1
				GROUP BY ma_vv, tk;
				ELSE
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt,
					0,0,
					0,0
				FROM #ButruTH1
				GROUP BY ma_vv, tk;')
		
				exec('SELECT ma_vv,
						tk,
						du_no00 as no_ck, du_no_nt00 as no_ck_nt,
						du_co00 as co_ck, du_co_nt00 as co_ck_nt,
						no_dn, no_dn_nt,
						co_dn, co_dn_nt
						 INTO #ButruTH10
					FROM tt133tmCkvv0
					WHERE '+@Tk0+' AND computername = '''+@computername+''' AND processid = '''+@processid+'''

				IF '+@Bu_tru+' = 2
				BEGIN
					UPDATE #ButruTH10
					SET tk = b.items
					FROM #ButruTH10 a INNER JOIN dbo.split('''+@Tk+''','','') b ON b.items LIKE ltrim(rtrim(a.tk)) + ''%'' 
				END
				IF '+@dau_cuoi+' = 2
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					0,0,
					0,0,
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
				FROM #ButruTH10
				GROUP BY ma_vv, tk;
				ELSE
				INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					0,0,
					0,0,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
				FROM #ButruTH10
				GROUP BY ma_vv, tk;')
			END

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
			--if @tk like '111             '
			--select * from #ButruTH
			
		END
		IF @kind = 2
		BEGIN
			if @chi_tiet = 0 OR @chi_tiet = 1
			BEGIN
				exec('INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
								no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+'''
				GROUP BY tk;')
				exec('INSERT INTO #ButruTH(tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
								no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)					
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' and '+@Tk_du0+' AND ' + @Tk_giam_tru0 + ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY tk;')
			END
			IF @chi_tiet = 2
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_kh, tk;')
				
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_kh, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_kh, tk;')
			END
			IF @chi_tiet = 3
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_vv, tk;')
				
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_vv, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_vv, tk;')
			END
			IF @chi_tiet = 4
			BEGIN
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_phi, tk,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt),
					0, 0,
					0, 0
				FROM tt133tmCt00Tmp
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_phi, tk;')
				exec('INSERT INTO #ButruTH(key_field,tk,no_ck,no_ck_nt,co_ck,co_ck_nt,
									no_dn,no_dn_nt,co_dn,co_dn_nt)
				SELECT ma_phi, tk,
					0, 0,
					0, 0,
					SUM(ps_no), SUM(ps_no_nt),
					SUM(ps_co), SUM(ps_co_nt)					
				FROM tt133tmCt00Tmp0
				WHERE '+@Tk0+' AND '+@Tk_du0+' AND ' + @Tk_giam_tru0+ ' AND computername = '''+@computername+''' AND processid = '''+@processid+''' 
				GROUP BY ma_phi, tk;')
			END
		END
		
		--select '#ButruTH',* from #ButruTH
		SELECT key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt
				INTO #Tongpsct
		FROM #ButruTH
		WHERE 1 = 0
		
		if @chi_tiet = 0
		BEGIN
			IF @kind = 1
				INSERT INTO #Tongpsct( 
					no_ck, no_ck_nt,
					co_ck, co_ck_nt,
					no_dn, no_dn_nt,
					co_dn, co_dn_nt)
				SELECT SUM(no_ck) - SUM(co_ck), SUM(no_ck_nt) - SUM(co_ck_nt),
						SUM(co_ck) - SUM(no_ck), SUM(co_ck_nt) - SUM(no_ck_nt),
						SUM(no_dn) - SUM(co_dn), SUM(no_dn_nt) - SUM(co_dn_nt),
						SUM(co_dn) - SUM(no_dn), SUM(co_dn_nt) - SUM(no_dn_nt)
				FROM #ButruTH
			IF @kind = 2
			BEGIN
				INSERT INTO #Tongpsct( 
					no_ck, no_ck_nt,
					co_ck, co_ck_nt,
					no_dn, no_dn_nt,
					co_dn, co_dn_nt)
				SELECT SUM(no_ck), SUM(no_ck_nt),
						SUM(co_ck), SUM(co_ck_nt),
						SUM(no_dn), SUM(no_dn_nt),
						SUM(co_dn), SUM(co_dn_nt)
				FROM #ButruTH
			END
		END
		if @chi_tiet = 1 -- theo tk
		BEGIN
			INSERT INTO #Tongpsct(key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt)
			SELECT tk, 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
			FROM #ButruTH
			GROUP BY tk
		END
		if @chi_tiet = 2 OR @chi_tiet = 3 OR @chi_tiet = 4-- theo ma_kh,ma_vv,ma_phi
		BEGIN
			INSERT INTO #Tongpsct(key_field, 
				no_ck, no_ck_nt,
				co_ck, co_ck_nt,
				no_dn, no_dn_nt,
				co_dn, co_dn_nt)
			SELECT key_field, 
					SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt,
					SUM(no_dn) as no_dn, SUM(no_dn_nt) as no_dn_nt,
					SUM(co_dn) as co_dn, SUM(co_dn_nt) as co_dn_nt
			FROM #ButruTH
			GROUP BY key_field
			
			--SELECT * FROM #cal where no = @no
			--	SELECT * FROM #ButruTH
		END
		
		SELECT SUM(no_dn) no_dn, SUM(no_dn_nt) no_dn_nt,
				SUM(co_dn) co_dn, SUM(co_dn_nt) co_dn_nt,
				SUM(no_ck) no_ck, SUM(no_ck_nt) no_ck_nt,
				SUM(co_ck) co_ck, SUM(co_ck_nt) co_ck_nt
				INTO #Tongps
		FROM #Tongpsct
		--152024728
		IF ISNULL(@chi_tiet,0) > 0
		BEGIN
			SELECT a.key_field, a.no_dn, a.no_dn_nt,
				a.co_dn, a.co_dn_nt,
				a.no_ck, a.no_ck_nt,
				a.co_ck, a.co_ck_nt
				INTO #chi_tiet
			FROM #Tongpsct a, #Tongps b
			WHERE (@no_co = 1 AND a.no_ck > 0 AND a.no_ck >= (b.no_ck * @chi_tiet_tren_tong_tu / 100) AND a.no_ck <= (b.no_ck * @chi_tiet_tren_tong_den / 100)) 
				OR (@no_co = 2 AND a.co_ck > 0 AND a.co_ck >= (b.co_ck * @chi_tiet_tren_tong_tu / 100) AND a.co_ck <= (b.co_ck * @chi_tiet_tren_tong_den / 100))
		
			--select * from #cal where no = @no
			--select * from #chi_tiet
			--Lấy thong tin dòng tong sau do insert chi tiet dua tren dong tong
			SELECT IDENTITY(INT,1,1) as id,*
					, CAST(NULL as NVARCHAR(MAX)) as ten
					, CAST(NULL as NVARCHAR(MAX)) as ten2
				INTO #tbchitiet
			FROM #Cal a, #chi_tiet b
			WHERE No = @No AND b.key_field not like '';
			--select '#Tongpstheokh',* from #Tongpstheokh
			SELECT @No_dn = SUM(a.no_dn), @No_dn_nt = SUM(a.no_dn_nt),
					@Co_dn = SUM(a.co_dn), @Co_dn_nt = SUM(a.co_dn_nt),
					@No_ck = SUM(a.no_ck), @No_ck_nt = SUM(a.no_ck_nt),
					@Co_ck = SUM(a.co_ck), @Co_ck_nt = SUM(a.co_ck_nt)
			FROM #chi_tiet a
				
			if (select count(1) from #tbchitiet) > 0 AND @hien_chi_tiet = 1
			BEGIN			
				IF @chi_tiet = 1
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_tk,
						ten2 = ten_tk2
					FROM #tbchitiet a INNER JOIN dmtk b ON a.key_field = b.tk
				END
				IF @chi_tiet = 2
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_kh,
						ten2 = ten_kh2
					FROM #tbchitiet a INNER JOIN dmkh b ON a.key_field = b.ma_kh
				END
				IF @chi_tiet = 3
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_vv,
						ten2 = ten_vv2
					FROM #tbchitiet a INNER JOIN dmvv b ON a.key_field = b.ma_vv
				END
				IF @chi_tiet = 4
				BEGIN
					UPDATE #tbchitiet
					SET ten = ten_phi,
						ten2 = ten_phi2
					FROM #tbchitiet a INNER JOIN dmphi b ON a.key_field = b.ma_phi
				END
												
				UPDATE #tbchitiet
				SET no = @Count + id,
					chi_tieu = ten,
					chi_tieu2 = ten2,
					tien = CASE WHEN @no_co = 1 THEN no_ck ELSE co_ck END,
					tien_nt = CASE WHEN @no_co = 1 THEN no_ck_nt ELSE co_ck_nt END,
					tien0 = CASE WHEN @no_co = 1 THEN no_dn ELSE co_dn END,
					tien_nt0 = CASE WHEN @no_co = 1 THEN no_dn_nt ELSE co_dn_nt END,
					dong_chi_tiet = 1
						
						
				--select '#tbchitiet',@maxNo,* from #tbchitiet
				DECLARE @FieldsOut VARCHAR(4000)
				EXEC [GetMergeFields] '#tbchitiet','#Cal',@FieldsOut OUTPUT
		
				EXEC ('INSERT INTO #Cal ( ' + @FieldsOut + ')
				SELECT ' + @FieldsOut + '
				FROM #tbchitiet')

				--DELETE #Cal WHERE No = @No 

				--return;
			END
		END
		ELSE
		BEGIN
			SELECT @No_dn = no_dn, @No_dn_nt = no_dn_nt,
				@Co_dn = co_dn, @Co_dn_nt = co_dn_nt,
				@No_ck = no_ck, @No_ck_nt = no_ck_nt,
				@Co_ck = co_ck, @Co_ck_nt = co_ck_nt
			FROM #Tongps
			
		END
		IF @no_co = 1
			SELECT @Tien = @No_ck, @Tien_nt = @No_ck_nt,
				@Tien0 = @No_dn, @Tien_nt0 = @No_dn_nt
		ELSE -- Tài khoản nguồn vốn
			SELECT @Tien = @Co_ck, @Tien_nt = @Co_ck_nt,
				@Tien0 = @Co_dn, @Tien_nt0 = @Co_dn_nt
	
	SELECT @Tien = ISNULL(@Tien, 0), @Tien_nt = ISNULL(@Tien_nt, 0),
		@Tien0 = ISNULL(@Tien0, 0), @Tien_nt0 = ISNULL(@Tien_nt0, 0)
	
	UPDATE #Cal SET tien = @Tien, tien_nt = @Tien_nt,
		tien0 = @Tien0, tien_nt0 = @Tien_nt0
	WHERE No = @No AND ISNULL(dong_chi_tiet,0) = 0;
END
