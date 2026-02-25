IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Zcbcctlsvv' AND type = 'P')
 DROP PROCEDURE [Zcbcctlsvv]

GO
 
--EXEC Zcbcctlsvv 'DAANH01', '20130101', '20131231', 'CTY'
--EXEC Zcbcctlsvv 'DANHUNG01', '20130101', '20130131', 'NHUNG'
CREATE PROC [dbo].[Zcbcctlsvv]
	@ma_vv udt_para_ma_dm, 
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	SELECT CAST('' as nvarchar(254)) as ffilter,
		ngay_ct,
		'XXXXXXXXXXXX' as fsort,
		so_ct,
		ma_vv,
		tien_cdt as tien_ct,
		tien_cdt_nt as tien_ct_nt,
		tien_giu,
		tien_giu_nt,
		(tien_cdt - tien_giu) as tien_sd,
		(tien_cdt_nt - tien_giu_nt) as tien_sd_nt,
		tien_tu,
		tien_tu_nt,
		(N'Số dư cuối tháng ' + dbo.PadL(LTRIM(MONTH(ngay_ct)), 2, '0') + '/' + dbo.PadL(LTRIM(YEAR(ngay_ct)), 4, '0')) as dien_giai
	INTO #gldk_dn
	FROM zccdls
	WHERE ma_vv LIKE (RTRIM(@Ma_vv) + '%') AND ngay_ct BETWEEN DATEADD(DAY, -1, @Ngay_ct1) AND @Ngay_ct2
	
	DECLARE @Tk_no udt_tk, @Tk_co udt_tk
	DECLARE @Tl_gl udt_he_so_vt, @Tl_ls udt_he_so_vt
	DECLARE @Key nvarchar(MAX)
	
	SET @Tk_no = ''
	SET @Tk_co = ''
	SET @Tl_gl = 0.00
	SET @Tl_ls = 0.00
	SET @Key = ' 1= 1 '
	
	IF EXISTS(SELECT 1 FROM zcctls WHERE ten = 'TIEN_CT')
	BEGIN
		SELECT @Tk_no = REPLACE(tk_no, ' ', ''),
			@Tk_co = REPLACE(tk_co, ' ', '')
		FROM zcctls
		WHERE ten = 'TIEN_CT'
		
		SET @Key = @Key + ' AND ps_no != 0 AND (tk LIKE ''' + REPLACE(@Tk_no, ',', '%'' OR tk LIKE ''') + '%'')'
		SET @Key = @Key + ' AND (tk_du LIKE ''' + REPLACE(@Tk_co, ',', '%'' OR tk_du LIKE ''') + '%'')'
	END
	
	SET @Tl_gl = 0
	IF EXISTS(SELECT 1 FROM dmls WHERE (LTRIM(RTRIM(ma_vv)) + STR(nam)) = (LTRIM(RTRIM(@Ma_vv)) + STR(YEAR(@Ngay_ct2))))
	BEGIN
		SELECT TOP 1  @Tl_gl = tl_gl/100 FROM dmls WHERE (LTRIM(RTRIM(ma_vv)) + STR(nam)) = (LTRIM(RTRIM(@Ma_vv)) + STR(YEAR(@Ngay_ct2)))
	END
	SET @Tl_gl = ISNULL(@Tl_gl, 0)
	
	SELECT 0 tag intO #glNkcsc FROM ct00 WHERE 1 = 0
	DECLARE @Cmd nvarchar(MAX)
	SET @Cmd = 'SELECT SPACE(254) as ffilter,
						so_ct as fsort,
						stt_rec,
						stt_rec0,
						nh_dk,
						ngay_ct,
						so_ct,
						 ma_vv,
						 ps_no as tien_ct,
						 ps_no_nt as tien_ct_nt,
						 ps_no * ' + STR(@Tl_gl, 10, 5) + ' as tien_giu,' + '
						 ps_no_nt * ' + STR(@Tl_gl, 10, 5) + ' as tien_giu_nt,' +
						 'ps_no *0 as tien_tu,
						 ps_no_nt *0 as tien_tu_nt,
						 ps_no *0 as tien_sd,
						 ps_no_nt *0 as tien_sd_nt,
						 ps_no *0 as chenh_lech,
						 ps_no_nt *0 as chenh_lech_nt,
						 ps_no *0 as ls_nt,
						 CAST(0 as int) as so_ngay,
						 ps_no *0 as tien_lai,
						 ps_no_nt *0 as tien_lai_nt,
						 dien_giai,
						 ma_ct
						 ' +
					'INTO #Tmp1 
					FROM CT00
					WHERE ' + @Key + ' AND ngay_ct BETWEEN ''' + CONVERT(CHAR(10), @Ngay_ct1, 112) + ''' AND ''' + CONVERT(CHAR(10), @Ngay_ct2, 112) + '''' +
					' AND ma_vv = ''' + @Ma_vv + ''';' + CHAR(13) +
					'Exec CopyColumnFromTable ''#Tmp1'', ''#glNkcsc''; '
	
	----#BRW#
	--SELECT @Key, @Ngay_ct1, @Ngay_ct2, @Ma_vv
	
	PRint '------------ Get #glNkcsc -------------------'
	PRint @Cmd
	EXEC (@Cmd)
	
	
	----#BRW#
	--SELECT * FROM #glNkcsc
		
	SET @Tk_no = ''
	SET @Tk_co = ''
	SET @Tl_gl = 0.00
	SET @Tl_ls = 0.00
	SET @Key = ' 1= 1 '
	
	IF EXISTS(SELECT 1 FROM zcctls WHERE ten = 'TIEN_TU')
	BEGIN
		SELECT @Tk_no = REPLACE(tk_no, ' ', ''),
			@Tk_co = REPLACE(tk_co, ' ', '')
		FROM zcctls
		WHERE ten = 'TIEN_TU'
		
		SET @Key = @Key + ' AND ps_no != 0 AND (tk LIKE ''' + REPLACE(@Tk_no, ',', '%'' OR tk LIKE ''') + '%'')'
		SET @Key = @Key + ' AND (tk_du LIKE ''' + REPLACE(@Tk_co, ',', '%'' OR tk_du LIKE ''') + '%'')'
	END
	
	SET @Tl_gl = 0
	IF EXISTS(SELECT 1 FROM dmls WHERE (LTRIM(RTRIM(ma_vv)) + STR(nam)) = (LTRIM(RTRIM(@Ma_vv)) + STR(YEAR(@Ngay_ct2))))
	BEGIN
		SELECT  @Tl_gl = tl_gl/100 FROM dmls WHERE (LTRIM(RTRIM(ma_vv)) + STR(nam)) = (LTRIM(RTRIM(@Ma_vv)) + STR(YEAR(@Ngay_ct2)))
	END
	
	
	SELECT 0 tag intO #glNkcsc_tu FROM ct00 WHERE 1 = 0

	SET @Cmd = 'SELECT SPACE(254) as ffilter,
						so_ct as fsort,
						stt_rec,
						stt_rec0,
						nh_dk,
						ngay_ct,
						so_ct,
						 ma_vv,
						 ps_no * 0 as tien_ct,
						 ps_no_nt * 0 as tien_ct_nt,
						 ps_no * 0 as tien_giu,' + '
						 ps_no_nt * 0 as tien_giu_nt,' +
						 'ps_no as tien_tu,
						 ps_no_nt as tien_tu_nt,
						 ps_no *0 as tien_sd,
						 ps_no_nt *0 as tien_sd_nt,
						 ps_no *0 as chenh_lech,
						 ps_no_nt *0 as chenh_lech_nt,
						 ps_no *0 as ls_nt,
						 CAST(0 as int) as so_ngay,
						 ps_no *0 as tien_lai,
						 ps_no_nt *0 as tien_lai_nt,
						 dien_giai,
						 ma_ct
						 ' +
					'INTO #Tmp2 
					FROM CT00
					WHERE ' + @Key + ' AND ngay_ct BETWEEN ''' + CONVERT(CHAR(10), @Ngay_ct1, 112) + ''' AND ''' + CONVERT(CHAR(10), @Ngay_ct2, 112) + '''' +
					' AND ma_vv = ''' + @Ma_vv + ''';' + CHAR(13) +
					'Exec CopyColumnFromTable ''#Tmp2'', ''#glNkcsc_tu''; '
	
	PRint '*********** tien_tu ******************'
	PRint @Cmd		
	EXEC (@Cmd)
	
	----#BRW#
	--SELECT * FROM #glNkcsc_tu
	--SELECT * FROM #glNkcsc
	
	DECLARE @FieldsOut varchar(4000)
		
	EXEC [GetMergeFields] '#glNkcsc','#glNkcsc_tu',@FieldsOut OUTPUT
	PRint '----------- Fields -------------------------'
	PRint @FieldsOut

	EXEC ('INSERT intO #glNkcsc ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #glNkcsc_tu')
		
	EXEC [GetMergeFields] '#glNkcsc','#gldk_dn',@FieldsOut OUTPUT
	PRint '----------- Fields -------------------------'
	PRint @FieldsOut
	
	EXEC ('INSERT intO #glNkcsc ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #gldk_dn')

	EXEC Setnulltodefaultvalueoftempdb '#glNkcsc', 'id'
	
	
	UPDATE #glNkcsc SET tien_sd = tien_ct - tien_giu,
			chenh_lech = tien_ct - tien_giu - tien_tu,
			tien_sd_nt = tien_ct_nt - tien_giu_nt,
			chenh_lech_nt = tien_ct_nt - tien_giu_nt - tien_tu_nt
	
	SELECT DISTINCT IDENTITY(INT, 1,1) stt, ma_vv 
	INTO #glNkcsc_VV
	FROM #glNkcsc
	ORDER BY ma_vv
	
	ALTER TABLE #glNkcsc ADD Id int IDENTITY(1,1), num int
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.ma_vv 
								ORDER BY a.ma_vv, a.ngay_ct, 
									CASE WHEN a.fsort = 'XXXXXXXXXXXX' THEN 1 ELSE 0 END,
									b.stt_ct_nkc,a.so_ct,a.stt_rec,a.nh_dk,a.stt_rec0) as num,
				a.id
			FROM #glNkcsc a LEFT JOIN dmct b ON a.ma_ct = b.ma_ct
	)
	UPDATE a SET num = b.num
		FROM #glNkcsc a JOIN CTE b ON a.id = b.id
	
	DECLARE @Cmd1 nvarchar(MAX), @Para1 nvarchar(MAX)
	
	DECLARE @Ngay1 udt_ngay_ct, @Rec1 int, @fSort varchar(50)
	DECLARE @_Tl_thang udt_he_so_vt, @_Tl_ls udt_he_so_vt
	DECLARE @_so_ngay int, @Msg nvarchar(MAX)
	
	DECLARE @_Ma_vv udt_ma_vv
	DECLARE @_Cl udt_tien
	
	DECLARE @Num int, @Max int
	SET @Num = 1
	SELECT @Max = MAX(num) FROM #glNkcsc
	
	DECLARE @Stt int, @Count int
	SET @Stt = 1
	SELECT @Count = COUNT(1) FROM #glNkcsc_VV
	
	WHILE @Stt <= @Count
	BEGIN
		SELECT @_Ma_vv = ma_vv FROM #glNkcsc_VV WHERE stt = @Stt
		SET @_Cl = 0
		
		SET @Num = 1
		SELECT @Max = MAX(num) FROM #glNkcsc WHERE ma_vv = @_Ma_vv
		
		PRint '------------------ ' + @_Ma_vv + ' -----------------------'
		
		WHILE @Num <= @Max
		BEGIN
			SELECT @Ngay1 = ngay_ct,
					@Rec1 = id,
					@fSort = fsort
			FROM #glNkcsc
			WHERE ma_vv = @_Ma_vv AND num = @Num
			PRint '## ' + RTRIM(@Num) + ' -----------------------'
			
			SET @_Tl_thang = 0
			SET @_tl_ls = 0
			
			IF EXISTS(SELECT 1 FROM dmls WHERE (ma_vv + STR(nam)) = (@_Ma_vv + STR(YEAR(@Ngay1 + 1))))
			BEGIN
				SET @Cmd1 = 'SELECT @Out = tl_ls' + dbo.PadL(CASE WHEN @fSort = 'XXXXXXXXXXXX' THEN MONTH(@Ngay1 + 1) ELSE MONTH(@Ngay1) END, 2, '0') + ' FROM dmls WHERE (ma_vv + STR(nam)) = ''' + @_Ma_vv + STR(CASE WHEN @fSort = 'XXXXXXXXXXXX' THEN YEAR(@Ngay1 + 1) ELSE YEAR(@Ngay1) END) + ''''
				PRint @Cmd1
				EXEC sp_executesql @Cmd1, N'@Out numeric(16,2) OUTPUT', @Out = @_Tl_ls OUTPUT
			END
			
			UPDATE #glNkcsc SET chenh_lech = @_Cl + tien_sd - tien_tu,
								ls_nt = @_Tl_ls
				WHERE ma_vv = @_Ma_vv AND num = @Num
			
			----#BRW#
			--SELECT chenh_lech FROM #glNkcsc
			--	WHERE ma_vv = @_Ma_vv AND num = @Num
				
			UPDATE #glNkcsc SET @_Cl = chenh_lech
				WHERE ma_vv = @_Ma_vv AND num = @Num
			
			IF EXISTS(SELECT 1 FROM #glNkcsc WHERE ma_vv = @_Ma_vv AND num = @Num + 1 AND fSort = 'XXXXXXXXXXXX')
			BEGIN
				SET @_Cl = 0
			END

			----#BRW#
			--SELECT id, num, ngay_ct, @Ngay1  FROM #glNkcsc WHERE id = @Rec1 + 1
			--SELECT @Msg = 'Id = ' + RTRIM(id) + ', Num = ' + RTRIM(num)  FROM #glNkcsc WHERE num = @Num + 1
			--PRint @Msg
			
			IF EXISTS(SELECT 1 FROM #glNkcsc WHERE num = @Num + 1 AND ma_vv = @_Ma_vv)
				SELECT @_so_ngay = CAST((ngay_ct - @Ngay1) as int)  FROM #glNkcsc WHERE num = @Num + 1 AND ma_vv = @_Ma_vv
			ELSE
			BEGIN
				SELECT @_so_ngay = CAST((@Ngay_ct2 - @Ngay1) as int) --FROM #glNkcsc WHERE num = @Num + 1 AND ma_vv = @_Ma_vv
				
				----#BRW#
				--SELECT @Ngay_ct2,@Ngay1
			END
			
			UPDATE #glNkcsc SET so_ngay = @_so_ngay WHERE id = @Rec1
			UPDATE #glNkcsc SET tien_lai = CASE WHEN chenh_lech > 0 THEN 0 ELSE ABS(ROUND(chenh_lech*ls_nt/30*so_ngay/100, 0)) END WHERE id = @Rec1
			UPDATE #glNkcsc SET tien_lai_nt = CASE WHEN chenh_lech_nt > 0 THEN 0 ELSE ABS(ROUND(chenh_lech_nt*ls_nt/30*so_ngay/100, 0)) END WHERE id = @Rec1

			SET @Num = @Num + 1
		END
		
		SET @Stt = @Stt + 1
	END
	
	UPDATE #glNkcsc SET so_ngay = CASE WHEN so_ngay = 0 THEN NULL ELSE so_ngay END,
						ls_nt = CASE WHEN ls_nt = 0 THEN NULL ELSE ls_nt END
	
	SELECT a.* FROM #glNkcsc a LEFT JOIN dmct b ON a.ma_ct = b.ma_ct
		ORDER BY a.ngay_ct, CASE WHEN a.fsort = 'XXXXXXXXXXXX' THEN 1 ELSE 0 END, b.stt_ct_nkc,a.so_ct,a.stt_rec,a.nh_dk,a.stt_rec0
	
	--#BRW#
	SELECT @Tl_gl

END
