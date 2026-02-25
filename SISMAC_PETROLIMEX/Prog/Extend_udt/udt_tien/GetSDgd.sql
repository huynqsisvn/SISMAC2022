IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GetSDgd' AND type = 'P')
 DROP PROCEDURE [GetSDgd]

GO
CREATE PROCEDURE [dbo].[GetSDgd]
	@Type AS TINYINT, -- 0: Đầu kỳ, 1: Cuối kỳ
	@Ngay_ct AS udt_ngay_ct,-- Ngày tính số dư đầu kỳ
	@Advance AS VARCHAR(8000) = '', -- Điều kiện lọc danh mục khách hàng
	@OutputInsert VARCHAR(4000) = '' --Tên bảng nhận dữ liệu ra
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	--Lấy năm, kỳ của ngày chứng từ
	DECLARE @Year udt_nam,@Period int,@Ngay_ct0 udt_ngay_ct,@LastNgayKs as udt_ngay_ct
	
	SET @Ngay_ct0 = [dbo].[GetStartDate](@Ngay_ct)
	
	
	--Lấy cấu trúc của cdvvgd
	SELECT ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt
		INTO #TmpSdgd001 
		FROM cdvvgd 
		WHERE 1 = 0
		
	--Lay dau ky
	DECLARE @Cmd NVARCHAR(4000)
	SET @Cmd = 'INSERT INTO #TmpSdgd001(ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt)
				SELECT ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt' +
			' FROM dbo.v_cdvvgd '+
			' WHERE (dk_ck_kc = 0 OR dk_ck_kc = 2) AND nam = ' + LTRIM(STR(year(@Ngay_ct0)))
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	
	PRINT @Cmd
	EXEC sp_ExecuteSql @Cmd	
	
	--Lay gia tri nghiem thu
	SET @Cmd = 'INSERT INTO #TmpSdgd001(ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt)
				SELECT ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, 0, 0' +
			' FROM dbo.v_cdvvgd '+
			' WHERE dk_ck_kc = 1 AND nam = ' + LTRIM(STR(year(@Ngay_ct0)))
	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	
	PRINT @Cmd
	EXEC sp_ExecuteSql @Cmd	


	Declare @tk udt_para_ma_dm, @tk_du udt_para_ma_dm
	
	Select @tk = LTRIM(RTRIM(tk_no)), @tk_du = LTRIM(RTRIM(tk_co))	
		From dmtdtt
		Where ten like 'TIEN_HD%'
	set @tk = isnull(@tk,'')
	set @tk_du = isnull(@tk_du,'')

	--Lay gia tri hoa don
	SET @Cmd = 'INSERT INTO #TmpSdgd001(ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt)
				SELECT ma_dvcs, ma_vv, '''' as ma_gd, 0, ps_co, 0' +
		' FROM v_ct00 ' +
		' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct0, 112) + '''' +
			' AND ''' + CONVERT(char(8), 
			CASE WHEN @Type = 1 THEN @Ngay_ct ELSE @Ngay_ct - 1 END, 112) + '''' +
			' AND ISNULL(ma_vv, '''') != '''' ' +
			' AND dbo.InList(tk,''' + @tk_du + ''','','') = 1 AND dbo.InList(tk_du,''' + @tk + ''','','') = 1'

	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	PRINT @Cmd
	EXEC sp_ExecuteSql @Cmd	

	Select @tk = LTRIM(RTRIM(tk_no)), @tk_du = LTRIM(RTRIM(tk_co))
		From dmtdtt
		Where ten like 'TIEN_TT%'
	set @tk = isnull(@tk,'')
	set @tk_du = isnull(@tk_du,'')

	--Lay gia tri thanh toan
	SET @Cmd = 'INSERT INTO #TmpSdgd001(ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt)
				SELECT ma_dvcs, ma_vv, '''' as ma_gd, 0, 0, ps_co' +
		' FROM v_ct00 ' +
		' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct0, 112) + '''' +
			' AND ''' + CONVERT(char(8), 
			CASE WHEN @Type = 1 THEN @Ngay_ct ELSE @Ngay_ct - 1 END, 112) + '''' +
			' AND ISNULL(ma_vv, '''') != '''' ' +
			' AND dbo.InList(tk,''' + @tk_du + ''','','') = 1 AND dbo.InList(tk_du,''' + @tk + ''','','') = 1'

	IF @Advance != '' AND @Advance != '1=1'
		SET @Cmd = @Cmd + ' AND ' + @Advance
	PRINT @Cmd
	EXEC sp_ExecuteSql @Cmd	

	EXEC Setnulltodefaultvalueoftempdb '#TmpSdgd001', 'id'

	DECLARE @Count_vv INT, @Num_vv INT, @Count_gd INT, @Num_gd INT
	DECLARE @Ma_vv udt_para_ma_dm, @Ma_dvcs udt_para_ma_dm
	DECLARE @Tien_hd udt_tien, @Tien_tt udt_tien, @Tien_nthu udt_tien
	DECLARE @Tien_hd_ky udt_tien, @Tien_tt_ky udt_tien
	
	SELECT ROW_NUMBER() OVER(PARTITION BY ma_dvcs, ma_vv ORDER BY ma_dvcs, ma_vv, ma_gd) as stt, 
			ma_dvcs, ma_vv, ma_gd, 
			SUM(gia_tri_ngthu) as gia_tri_ngthu, 
			SUM(gia_tri_hd) as gia_tri_hd, 
			SUM(gia_tri_tt) as gia_tri_tt 
		INTO #Totalngthu 
		FROM #TmpSdgd001
		WHERE ISNULL(ma_gd, '') != ''
		GROUP BY ma_dvcs, ma_vv, ma_gd

	SELECT IDENTITY(int, 1, 1) as stt, ma_dvcs, ma_vv, 
			SUM(gia_tri_hd) as gia_tri_hd, 
			SUM(gia_tri_tt) as gia_tri_tt 
		INTO #Totalhdtt
		FROM #TmpSdgd001
		GROUP BY ma_dvcs, ma_vv
		
	SET @Count_vv = @@ROWCOUNT
	SET @Num_vv = 1
	

	UPDATE #Totalngthu SET gia_tri_hd = 0, gia_tri_tt = 0
		
	WHILE @Num_vv <= @Count_vv
	BEGIN
		SET @Count_gd = 0
		SET @Num_gd = 1

		SELECT @Ma_dvcs = ma_dvcs, @Ma_vv = ma_vv,
				@Tien_hd = gia_tri_hd, @Tien_tt = gia_tri_tt
			FROM #Totalhdtt WHERE stt = @Num_vv
			
		SELECT @Num_gd = MIN(stt), @Count_gd = MAX(stt) 
			FROM #Totalngthu 
			WHERE ma_dvcs = @Ma_dvcs AND ma_vv = @Ma_vv
			
			
		WHILE @Num_gd <= @Count_gd
		BEGIN
			SELECT @Tien_nthu = gia_tri_ngthu 
				FROM #Totalngthu
				WHERE ma_dvcs = @Ma_dvcs AND ma_vv = @Ma_vv
					AND stt = @Num_gd
			
			IF(@Tien_hd >= @Tien_nthu)
			BEGIN			
				SET @Tien_hd_ky = @Tien_nthu
				Set @Tien_hd = @Tien_hd - @Tien_nthu
			END
			ELSE
			BEGIN
				SET @Tien_hd_ky = @Tien_hd
				SET @Tien_hd = 0
			END
			
			IF(@Tien_tt >= @Tien_nthu)
			BEGIN			
				SET @Tien_tt_ky = @Tien_nthu
				Set @Tien_tt = @Tien_tt - @Tien_nthu
			END
			ELSE
			BEGIN
				SET @Tien_tt_ky = @Tien_tt
				SET @Tien_tt = 0
			END
			
			UPDATE #Totalngthu SET gia_tri_hd = @Tien_hd_ky, gia_tri_tt = @Tien_tt_ky
				WHERE ma_dvcs = @Ma_dvcs AND ma_vv = @Ma_vv
					AND stt = @Num_gd
			
			SET @Num_gd = @Num_gd + 1
		END
		
		
		
		SET @Num_vv = @Num_vv + 1
	END
	
	IF @OutputInsert = ''
		SELECT * FROM #Totalngthu ORDER BY ma_dvcs, ma_vv, ma_gd
	IF @OutputInsert != '' AND @OutputInsert LIKE '%INSERT%'
		BEGIN
			DECLARE @OutCmd NVARCHAR(4000)
			SET @OutCmd = @OutputInsert +
				N' SELECT  ma_dvcs, ma_vv, ma_gd, gia_tri_ngthu, gia_tri_hd, gia_tri_tt 
					FROM #Totalngthu';
			
			EXEC sp_ExecuteSql @OutCmd
		END
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED
END
