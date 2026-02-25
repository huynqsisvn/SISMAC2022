IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCBCKQKD' AND type = 'P')
 DROP PROCEDURE [ZCBCKQKD]

GO

--Exec ZCBCKQKD 'zcltc1', '20160101', '20160131', N'', N'', N'',  N' 1=1'
CREATE PROC [dbo].[ZCBCKQKD]
	@Mau udt_mau_bc,
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@ma_vv udt_para_ma_dm,
	@Ma_dvcs udt_ma_dvcs ,
	@key_nh_vv nvarchar(max)
	
AS
BEGIN

	declare @ngay_dau_nam udt_ngay_ct, @Cmd nvarchar(MAX), @FieldsOut nvarchar(MAX),  @Nam udt_nam
	set @ngay_dau_nam = dbo.GetStartDate(@ngay_ct1)
	set @nam = YEAR(@ngay_ct1)
	
	DECLARE @Ngay_ky1 udt_ngay_ct
	SELECT @Ngay_ky1 = ngay_ky1 FROM dmstt
	declare @ngay_ct0 udt_ngay_ct
	
	SET @ngay_ct0 = @ngay_dau_nam
	IF @Ngay_ky1> @ngay_dau_nam
		SET @ngay_ct0 = @Ngay_ky1
	
--- Gen_key
	declare @key nvarchar(max), @key1 nvarchar(max), @key2 nvarchar(max), @key3 nvarchar(max), @keys nvarchar(max), @key1z nvarchar(max), @key99 nvarchar(max)
	if(rtrim(isnull(@ma_vv, '')) <> '')
		set @key = ' ma_vv like ''' + rtrim(ltrim(@ma_vv)) + '%'''
	else
		set @key = ' rtrim(isnull(ma_vv, '''')) <> '''''
		
	set @key = @key + ' AND ' + rtrim(@key_nh_vv)
	set @key1 = @key
	
	set @key = @key + ' AND rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key2 = ' rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key3 = ' rtrim(isnull(ma_dvcs, '''')) like ''' + rtrim(isnull(@ma_dvcs, '')) + '%'''
	set @key1z = ' nam = ' + cast(@nam as CHAR(4)) + ' AND ' + @key1
	set @key1 = ' nam = ' + cast(@nam as CHAR(4)) + ' AND ' + @key2 + ' AND ' + @key1
	
	select IDENTITY(int ,1, 1) as id, mau_bc, stt, field_name, chi_tieu, chi_tieu2, loai, tk_du, tk, field_type, replace
		into #zcltc
		from dmmaubcct
		where mau_bc = @Mau
		order by stt
	
	
	select tk
	into #Tk_du_dt
	from #zcltc
	where rtrim(isnull(tk, '')) <> ''
	group by tk
	
	
	set @key99 = ''
	select @key99 = @key99 + 'tk like ''' + rtrim(ltrim(tk)) + '%'' OR '
	from #Tk_du_dt
	
	if(len(rtrim(ltrim(@key99))) > 3)
		set @key99 = SUBSTRING(rtrim(ltrim(@key99)), 1, LEN(rtrim(ltrim(@key99))) - 3)
	
	select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3, b.ma_bpkd, b.ma_bpth, b.ma_vv_me
	into #table_1
	from ct00 as a left join dmvv as b ON a.ma_vv = b.ma_vv
	
	select ma_vv into #ctct from dmvv where 1 = 0
	SET @Cmd = 'SELECT max(ma_ct) ma_ct, ngay_ct, tk, tk_du, ma_vv, ma_dvcs,
						sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_co, 0)) as ps_co,
						sum(isnull(ps_no_nt, 0)) as ps_no_nt, sum(isnull(ps_co_nt, 0)) as ps_co_nt
				into #temp
				from #table_1
				where ' +  @key + '
				group by tk, tk_du, ngay_ct, ma_vv, ma_dvcs
				Exec CopyColumnFromTable ''#temp'', ''#ctct''; drop table #temp'
	
	EXEC sp_executesql @Cmd
	
-- Tính tổng phát sinh trong kỳ
	select max(ma_ct) as ma_ct, max(ngay_ct) as ngay_ct, tk, tk_du, ma_vv, sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_co, 0)) as ps_co, sum(isnull(ps_no_nt, 0)) as ps_no_nt, sum(isnull(ps_co_nt, 0)) as ps_co_nt
	into #Psdnck
	from #ctct
	where ngay_ct between @ngay_ct0 and @ngay_ct2
	group by ma_vv, tk, tk_du
	
	
-- Tính tổng phát sinh trong kỳ
	select max(ma_ct) as ma_ct, max(ngay_ct) as ngay_ct, tk, tk_du, ma_vv, sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_co, 0)) as ps_co, sum(isnull(ps_no_nt, 0)) as ps_no_nt, sum(isnull(ps_co_nt, 0)) as ps_co_nt
	into #Pstk
	from #ctct
	where ngay_ct between @ngay_ct1 and @ngay_ct2
	group by ma_vv, tk, tk_du
	
	--SELECT * FROM #Psdk
	--SELECT * FROM #Pstk

	--tạo table #qttmp0
	select ma_vv into #qttmp0 from dmvv where 1 = 0
	
	set @Cmd = 'CREATE TABLE [dbo].[#qttmp0_tmp]('
	
	select @Cmd = @Cmd + field_name + ' ' + field_type + ',' + CHAR(13)
	from #zcltc
	
	set @Cmd = SUBSTRING(rtrim(ltrim(@Cmd)), 1, LEN(rtrim(ltrim(@Cmd))) - 2)	
	set @Cmd = @Cmd + ')' + CHAR(13)	
	set @Cmd = @Cmd + 'Exec CopyColumnFromTable ''#qttmp0_tmp'', ''#qttmp0''; drop table #qttmp0_tmp'
	set @Cmd = LOWER(@Cmd)
	
	
	EXEC sp_executesql @Cmd
	
	--Các công trình
	insert into #qttmp0(ma_vv, ten_vv, ten_vv2) 
	select distinct a.ma_vv, b.ten_vv, b.ten_vv2 
	from #ctct as a left join dmvv as b ON a.ma_vv = b.ma_vv
	order by ma_vv

	EXEC [dbo].[ZCBCKQKD];2 @nam, @Ma_dvcs
 
	--Trong kỳ và lũy kế từ đầu năm đến cuối kỳ

	declare @i int, @count int, @field varchar(50), @loai varchar(50), @tk_du udt_para_ma_dm, @tk udt_para_ma_dm, @key_du nvarchar(257), @key_lk nvarchar(257)
	declare @j int, @count_j int, @m_ps udt_tien, @ma_vv_info udt_para_ma_dm

	declare @replace nvarchar(200)
	set @j = 1
	select @count_j = COUNT(*) from #zcltc

	While @j <= @count_j
	Begin
		set @replace = ''
		if exists (select 1 from #zcltc where rtrim(ltrim(isnull(loai, ''))) = 'SUM' and id = @j)
		Begin
			select @replace = [replace] from #zcltc where rtrim(ltrim(isnull(loai, ''))) = 'SUM' and id = @j
			set @Cmd = 'update #qttmp0 set ' + rtrim(ltrim(@replace))
			
			EXEC sp_executesql @Cmd
		End
		set @j = @j + 1
	End
		
	select ROW_NUMBER()OVER(order by a.ma_vv) as stt, a.*,			
			CAST('5' as char(1)) as ftage,
			CAST(null as int) as treeSort,
			 b.ma_vv_me, b.nh_vv1, b.nh_vv2, b.nh_vv3,
			CAST('' as nvarchar(100)) as ftag,
			b.bac_vv
			--CAST(1 as int) as node_type
			
	into #Ketqua
	from #qttmp0 as a left join dmvv as b ON rtrim(isnull(a.ma_vv,'')) = rtrim(isnull(b.ma_vv,''))
	where ABS(gia_tb) + ABS(doanh_thu) + ABS(gia_tb_lk) + ABS(dt_lk) <> 0
	order by ma_vv
	
	

	select * 
	from #Ketqua 
	order by ma_vv
	
	SELECT * FROM #zcltc ORDER BY stt

END

GO

CREATE PROC [dbo].[ZCBCKQKD];2
	@nam INT,
	@Ma_dvcs udt_ma_dvcs 
AS
BEGIN
	DECLARE @CmdTk NVARCHAR(MAX), @CmdPsLk NVARCHAR(MAX), @CmdLkdn NVARCHAR(MAX), @CmdLkkc NVARCHAR(MAX)
	SELECT @CmdTk = '', @CmdPsLk = '', @CmdLkdn = '', @CmdLkkc = ''
	
	SELECT @CmdTk = @CmdTk + 
			 CASE WHEN loai NOT IN ('PSNO', 'PSCO') THEN '' ELSE CASE WHEN @CmdTk = '' THEN '' ELSE ',' END + ' SUM(' +
									CASE WHEN loai = 'PSNO' THEN 
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  ps_no ELSE 0 END' 
									WHEN loai = 'PSCO' THEN
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  ps_co ELSE 0 END' 
									ELSE '0'
									END + ') as ' + RTRIM(field_name)
							END,
			@CmdPsLk = @CmdPsLk + 
			 CASE WHEN loai NOT IN ('NOLK', 'COLK', 'LKNO', 'LKCO', 'LKCONO', 'CTCONO') THEN '' ELSE CASE WHEN @CmdPsLk = '' THEN '' ELSE ',' END + ' SUM(' +
									CASE WHEN  loai IN ('NOLK', 'LKNO') THEN 
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  ps_no ELSE 0 END' 
									WHEN  loai IN ('COLK', 'LKCO') THEN
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  ps_co ELSE 0 END' 
									WHEN  loai IN ('LKCONO', 'CTCONO') THEN
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  isnull(ps_co, 0) - isnull(ps_no, 0) ELSE 0 END' 
									ELSE '0'
									END + ') as ' + RTRIM(field_name)
							END,
			@CmdLkdn = @CmdLkdn + 
			 CASE WHEN loai NOT IN ('NOLK', 'COLK', 'LKCONO') THEN '' ELSE CASE WHEN @CmdLkdn = '' THEN '' ELSE ',' END + ' SUM(' +
									CASE WHEN  loai IN ('NOLK') THEN 
											'CASE WHEN tk_du LIKE ''' + RTRIM(tk) + '%'' AND tk LIKE ''' + RTRIM(tk_du) + '%'' THEN  lk_no1 ELSE 0 END' 
									WHEN  loai IN ('COLK', 'LKCONO') THEN
											'CASE WHEN tk_du LIKE ''' + RTRIM(tk) + '%'' AND tk LIKE ''' + RTRIM(tk_du) + '%'' THEN  lk_co1 ELSE 0 END' 
									ELSE '0'
									END + ') as ' + RTRIM(field_name)
							END,
			@CmdLkkc = @CmdLkkc + 
			 CASE WHEN loai NOT IN ('LKNO', 'LKCO', 'CTCONO') THEN '' ELSE CASE WHEN @CmdLkkc = '' THEN '' ELSE ',' END + ' SUM(' +
									CASE WHEN  loai IN ('LKNO') THEN 
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  lk_no ELSE 0 END' 
									WHEN  loai IN ('LKCO', 'CTCONO') THEN
											'CASE WHEN tk LIKE ''' + RTRIM(tk) + '%'' AND tk_du LIKE ''' + RTRIM(tk_du) + '%'' THEN  lk_co ELSE 0 END' 
									ELSE '0'
									END + ') as ' + RTRIM(field_name)
							END
		FROM #zcltc
		WHERE loai IN ('PSNO', 'PSCO', 'NOLK', 'COLK', 'LKNO', 'LKCO', 'LKCONO', 'CTCONO')
		
	exec SetNullToDefaultValueOfTempDb #qttmp0
	
	select '' as ma_vv into #TinhTmp  
	
	DECLARE @Cmd NVARCHAR(MAX)
	SET @Cmd = 'SELECT ma_vv, ' + @CmdTk +'
				into #temp
				from #Pstk
				group by ma_vv
				Exec CopyColumnFromTable ''#temp'', ''#TinhTmp ''; drop table #temp'
	--print @cmd
	EXEC sp_executesql @Cmd
	
	UPDATE a SET GiaVon = b.GiaVon, CP_BH = b.CP_BH, 
				CP_QL = b.CP_QL, Doanh_Thu = b.Doanh_Thu
		FROM #qttmp0 a JOIN #TinhTmp  b ON a.ma_vv = b.ma_vv
 
	SET @Cmd = 'SELECT ma_vv, ' + @CmdPsLk +'
				into #temp
				from #Psdnck
				group by ma_vv
				Exec CopyColumnFromTable ''#temp'', ''#TinhTmp ''; drop table #temp'
				
	--print @cmd
	EXEC sp_executesql @Cmd
	
	UPDATE a SET GiaVon_LK = b.GiaVon_LK, CPBH_LK = b.CPBH_LK, 
				CPQL_LK = b.CPQL_LK, DT_LK = b.DT_LK,
				LK_GiaVon = b.LK_GiaVon, LK_CPBH = b.LK_CPBH,
				LK_CPQL = b.LK_CPQL,
				Lk_DT = b.Lk_DT
		FROM #qttmp0 a JOIN #TinhTmp  b ON a.ma_vv = b.ma_vv
 
	SET @Cmd = 'SELECT ma_vv, ' + @CmdLkdn +'
				into #temp
				from lkvv
				WHERE nam = ' + LTRIM(STR(@nam)) + '
					AND ma_dvcs = ''' + @Ma_dvcs + '''
				group by ma_vv
				Exec CopyColumnFromTable ''#temp'', ''#TinhTmp ''; drop table #temp'
	--print @cmd
	EXEC sp_executesql @Cmd
	
	UPDATE a SET GiaVon_LK = a.GiaVon_LK + b.GiaVon_LK, CPBH_LK = a.CPBH_LK + b.CPBH_LK, 
				CPQL_LK = a.CPQL_LK + b.CPQL_LK, DT_LK = a.DT_LK + b.DT_LK
		FROM #qttmp0 a JOIN #TinhTmp  b ON a.ma_vv = b.ma_vv
 
	SET @Cmd = 'SELECT ma_vv, ' + @CmdLkkc +'
				into #temp
				from lkvv
				WHERE nam = ' + LTRIM(STR(@nam)) +  + '
					AND ma_dvcs = ''' + @Ma_dvcs + '''
				group by ma_vv
				Exec CopyColumnFromTable ''#temp'', ''#TinhTmp ''; drop table #temp'
	
	--print @cmd
	EXEC sp_executesql @Cmd
		
	UPDATE a SET LK_GiaVon = a.LK_GiaVon + b.LK_GiaVon, LK_CPBH = a.LK_CPBH + b.LK_CPBH,
				LK_CPQL = a.LK_CPQL + b.LK_CPQL,
				Lk_DT = a.Lk_DT + b.Lk_DT
		FROM #qttmp0 a JOIN #TinhTmp  b ON a.ma_vv = b.ma_vv
 
END



