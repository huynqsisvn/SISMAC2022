IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glgsctctgs_Reg' AND type = 'P')
 DROP PROCEDURE [Glgsctctgs_Reg]

GO
CREATE PROCEDURE [dbo].[Glgsctctgs_Reg]
	@Entries VARCHAR(MAX)
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	SELECT 00000 as No, *
		INTO #CtgsTmp
		FROM ctgs
		WHERE 1 = 0

	DECLARE @Cmd NVARCHAR(4000)
	SET @Cmd = N'INSERT INTO #CtgsTmp SELECT ROW_NUMBER() OVER(ORDER By uu_tien), * FROM ctgs WHERE  dbo.InList(stt_ctgs, ''' + @Entries + ''', '','') = 1 ORDER BY uu_tien'
	PRINT @Cmd
	EXEC sp_executesql @Cmd

	DECLARE @Ngay_lo udt_ngay_ct,@So_lo udt_para_ma_dm,
		@Dien_giai udt_ten_dien_giai,@Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm,
		@No_co udt_para_ma_dm,
		@Tien udt_tien,@Tien_nt udt_tien_nt,
		@Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct,
		@Stt udt_para_ma_dm, @Stt_ctgs udt_para_ma_dm,
		@Ma_ct_gs udt_para_ma_dm,@Loai udt_para_ma_dm,
		@Ngay_ctgs1 udt_ngay_ct,@Ngay_ctgs2 udt_ngay_ct,
		@Uu_tien NUMERIC(3),@So_tu_dong NUMERIC(1),
		@Ma_bpht udt_para_ma_dm,@Ma_vv udt_para_ma_dm,@Ma_dvcs udt_para_ma_dm,
		@Loc udt_para_ma_dm

	DECLARE @No INT, @Count INT
	SELECT @Count = MAX(No) FROM #CtgsTmp

	PRINT STR(@Count)
	
	----#BRW#
	--SELECT * FROM #CtgsTmp

	SET @No = 1
	WHILE @No <= @Count
	BEGIN

		SELECT @Stt_ctgs = RTRIM(stt_ctgs),
				@Ngay_lo = ngay_lo, @So_lo = so_lo,
				@Ngay_ct1 = ngay_ct1, @Ngay_ct2 = ngay_ct2,
				@Ma_ct_gs = RTRIM(ma_ct_gs),
				@Tk = RTRIM(tk), @Tk_du = RTRIM(tk_du),
				@Ma_vv = RTRIM(ma_vv), @Ma_bpht = RTRIM(ma_bpht),
				@Ma_dvcs = RTRIM(ma_dvcs),
				@No_co = no_co,
				@Loc = loc
			FROM #CtgsTmp
			WHERE No = @No

		SET @Cmd = N'UPDATE ct00 SET stt_ctgs=''' + @Stt_ctgs + '''' +
			', ngay_lo = ''' + CONVERT(char(8), @Ngay_lo, 112) + '''' +
			', so_lo=''' + @So_lo + ''''
			
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
		IF RTRIM(@Tk) != ''
			SET @Cmd = @Cmd + N' AND tk LIKE ''' + @Tk + '%'''
		ELSE
			SET @No_co = '*'

		
		IF RTRIM(@Tk_du) != ''
			SET @Cmd = @Cmd + N' AND (tk_du LIKE ''' + REPLACE(REPLACE(@Tk_du, ' ', ''), ',', '%'' OR tk_du LIKE ''') + '%'')'
		IF RTRIM(@Ma_ct_gs) != ''
			SET @Cmd = @Cmd + N' AND ma_ct IN (''' + REPLACE(REPLACE(@Ma_ct_gs, ' ', ''), ',', ''',''') + ''')'

		IF RTRIM(@Ma_bpht) != ''
			SET @Cmd = @Cmd + N' AND ma_bpht = ''' + @Ma_bpht + ''''
		IF RTRIM(@Ma_vv) != ''
			SET @Cmd = @Cmd + N' AND ma_vv = ''' + @Ma_vv + ''''
		IF RTRIM(@Ma_dvcs) != ''
			SET @Cmd = @Cmd + N' AND ma_dvcs = ''' + @Ma_dvcs + ''''

	/*
		IF RTRIM(@Loc) = '2'
			SET @Cmd = @Cmd + N' AND (stt_ctgs = '''' OR stt_ctgs IS NULL)'
		ELSE
			IF RTRIM(@Loc) = '3'
				SET @Cmd = @Cmd + N' AND stt_ctgs != '''''
	*/
		SET @Cmd = @Cmd + N' AND ISNULL(stt_ctgs, '''') = '''''
		
		IF RTRIM(@No_co) = '1'
			SET @Cmd = @Cmd + N' AND ABS(ps_no) + ABS(ps_no_nt) > 0'
		ELSE
			IF RTRIM(@No_co) = '2'
				SET @Cmd = @Cmd + N' AND ABS(ps_co) + ABS(ps_co_nt) > 0'
	
		PRINT @Cmd
		EXEC sp_executesql @Cmd

		--Update Ä‘á»‹nh khoáº£n Ä‘áº£o
		SET @Cmd = N'UPDATE ct00 SET stt_ctgs=''' + @Stt_ctgs + '''' +
			', ngay_lo = ''' + CONVERT(char(8), @Ngay_lo, 112) + '''' +
			', so_lo=''' + @So_lo + ''''
		SET @Cmd = @Cmd + N' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
			' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
		IF RTRIM(@Tk) != ''
			SET @Cmd = @Cmd + N' AND tk_du LIKE ''' + @Tk + '%'''
		IF RTRIM(@Tk_du) != ''
			SET @Cmd = @Cmd + N' AND (tk LIKE ''' + REPLACE(REPLACE(@Tk_du, ' ', ''), ',', '%'' OR tk LIKE ''') + '%'')'
		IF RTRIM(@Ma_ct_gs) != ''
			SET @Cmd = @Cmd + N' AND ma_ct IN (''' + REPLACE(REPLACE(@Ma_ct_gs, ' ', ''), ',', ''',''') + ''')'

		IF RTRIM(@Ma_bpht) != ''
			SET @Cmd = @Cmd + N' AND ma_bpht = ''' + @Ma_bpht + ''''
		IF RTRIM(@Ma_vv) != ''
			SET @Cmd = @Cmd + N' AND ma_vv = ''' + @Ma_vv + ''''
		IF RTRIM(@Ma_dvcs) != ''
			SET @Cmd = @Cmd + N' AND ma_dvcs = ''' + @Ma_dvcs + ''''
	/*
		IF RTRIM(@Loc) = '2'
			SET @Cmd = @Cmd + N' AND (stt_ctgs = '''' OR stt_ctgs IS NULL)'
		ELSE
			IF RTRIM(@Loc) = '3'
				SET @Cmd = @Cmd + N' AND stt_ctgs != '''''
	*/
		SET @Cmd = @Cmd + N' AND ISNULL(stt_ctgs, '''') = '''''

		IF RTRIM(@No_co) = '1'
			SET @Cmd = @Cmd + N' AND ABS(ps_co) + ABS(ps_co_nt) > 0'
		ELSE
			IF RTRIM(@No_co) = '2'
				SET @Cmd = @Cmd + N' AND ABS(ps_no) + ABS(ps_no_nt) > 0'
		
		PRINT @Cmd
		EXEC sp_executesql @Cmd

		--TĂ­nh chá»‰ tiĂªu káº¿ tiáº¿p
		SET @No = @No + 1
	END
	SELECT * FROM #CtgsTmp
END
