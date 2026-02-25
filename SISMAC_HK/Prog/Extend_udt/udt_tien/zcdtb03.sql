IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'zcdtb03' AND type = 'P')
 DROP PROCEDURE [zcdtb03]

GO
-- =============================================
-- Author:		<PhuNP>
-- Create date: <30/05/2013>
-- Description:	EXEC [zcdtb03] 'DTB03', '20130101', '20130101', '20130701', '' 
-- =============================================
CREATE PROCEDURE [dbo].[zcdtb03] 
	@file_maubc varchar(100),
	@ngay_ct0 char(8),
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@Ma_dvcs udt_ma_dvcs 
AS 
BEGIN
	SELECT ma_vv, tk, tk_du, max(ma_ct) as ma_ct, ma_phi, ngay_ct, SUM(ps_no) AS ps_no, 
		SUM(ps_co) AS ps_co, SUM(ps_no_nt) AS ps_no_nt, SUM(ps_co_nt) AS ps_co_nt, max(ma_dvcs) as ma_dvcs
	INTO #k_PsTk FROM ct00
	WHERE (ngay_ct BETWEEN @ngay_ct0 AND @ngay_ct2) AND ma_ct not in ('PK3', 'PK4')
	GROUP BY ma_vv, tk, tk_du, ma_phi, ngay_ct
	
	select * into #rKqt from dmmaubcct where mau_bc = @file_maubc
	
	SELECT *, tien0 as kh_nam, ps_no as tien_dn, ps_no as tien_ps, ps_no as lk_kcth, ps_no as tien_bg, ps_no as lk_kcbg, ps_no as con_lai, 
		tien_nt0 as kh_nam_nt, ps_no_nt as tien_dn_nt, ps_no_nt as tien_ps_nt, ps_no_nt as lk_kcth_nt, ps_no_nt as tien_bg_nt, ps_no_nt as lk_kcbg_nt, ps_no_nt as con_lai_nt,
		SPACE(8) as fsort, cast(0 as int) as bac, isnull((select ma_vv from dmvv where 1 = 0), '') AS ma_vv
	into #tKqt from #rKqt
	order by ma_so + cast(stt as char)
	
	update #tKqt set tien_dn = 0, tien_ps = 0, lk_kcth = 0, tien_bg = 0, lk_kcbg = 0, con_lai = 0
	where tien_dn is null
	update #tKqt set tien_dn_nt = 0, tien_ps_nt = 0, lk_kcth_nt = 0, tien_bg_nt = 0, lk_kcbg_nt = 0, con_lai_nt = 0
	where tien_dn_nt is null
	update #tKqt set kh_nam = 0, kh_nam_nt = 0
	update a set a.kh_nam = isnull(b.tien0,0), a.kh_nam_nt = isnull(b.tien_nt0,0)
	from #tKqt a join dmmaubckq b on a.mau_bc = b.mau_bc and a.ma_so = b.ma_so
	where a.mau_bc = @file_maubc and b.date0 = @ngay_ct1 and b.[date] = @ngay_ct2 and b.kind = '0'
	
	SELECT ma_so, kh_nam, tien_dn, tien_ps, lk_kcth, tien_bg, lk_kcbg, 
		kh_nam_nt, tien_dn_nt, tien_ps_nt, lk_kcth_nt, tien_bg_nt, lk_kcbg_nt, fsort, bac, ma_vv, in_ck
	into #kqvv from #tKqt WHERE 1 = 0

	declare @cach_tinhs udt_cong_thuc, @tk_nos nvarchar(max), @tk_cos nvarchar(max), @ma_phis nvarchar(max), 
		@ma_sos nvarchar(max), @giam_trus nvarchar(max), @in_cks varchar(1000)
	declare @cach_tinh udt_cong_thuc, @tk_no udt_tk, @tk_co udt_tk, @ma_phi udt_ma_phi, 
		@ma_so nvarchar(100), @giam_tru nvarchar(100), @in_ck varchar(1)
	declare @key nvarchar(1000), @key_ma_phi nvarchar(1000), @keyNo nvarchar(1000), @keylkKh nvarchar(1000), @key_gt nvarchar(1000)
	select @cach_tinhs = '', @tk_nos = '', @tk_cos = '', @ma_phis = '', @ma_sos = '', @giam_trus = '', @in_cks = ''
	select @cach_tinhs = @cach_tinhs + cach_tinh + ';', @tk_nos = @tk_nos + tk_no + ';', 
		@tk_cos = @tk_cos + tk_co + ';', @ma_phis = @ma_phis + ma_phis + ';', @ma_sos = @ma_sos + ma_so + ';', 
		@giam_trus = @giam_trus + cast(giam_tru as char) + ';', @in_cks = @in_cks + isnull(cast(in_ck as varchar),'0') + ';'
	from #rKqt

	declare @tien_dn udt_tien, @tien_ps udt_tien, @lk_kcth udt_tien
	declare @tien_dn_nt udt_tien_nt, @tien_ps_nt udt_tien_nt, @lk_kcth_nt udt_tien_nt
	while @cach_tinhs != ''
	begin
		set @cach_tinh = replace(rtrim(substring(@cach_tinhs, 1, charindex(';', @cach_tinhs) - 1)),' ','')
		set @cach_tinhs = substring(@cach_tinhs, charindex(';', @cach_tinhs) + 1, len(@cach_tinhs))
		set @tk_no = replace(rtrim(substring(@tk_nos, 1, charindex(';', @tk_nos) - 1)),' ','')
		set @tk_nos = substring(@tk_nos, charindex(';', @tk_nos) + 1, len(@tk_nos))
		set @tk_co = replace(rtrim(substring(@tk_cos, 1, charindex(';', @tk_cos) - 1)),' ','')
		set @tk_cos = substring(@tk_cos, charindex(';', @tk_cos) + 1, len(@tk_cos))
		set @ma_phi = replace(rtrim(substring(@ma_phis, 1, charindex(';', @ma_phis) - 1)),' ','')
		set @ma_phis = substring(@ma_phis, charindex(';', @ma_phis) + 1, len(@ma_phis))
		set @ma_so = replace(rtrim(substring(@ma_sos, 1, charindex(';', @ma_sos) - 1)),' ','')
		set @ma_sos = substring(@ma_sos, charindex(';', @ma_sos) + 1, len(@ma_sos))
		set @giam_tru = replace(rtrim(substring(@giam_trus, 1, charindex(';', @giam_trus) - 1)),' ','')
		set @giam_trus = substring(@giam_trus, charindex(';', @giam_trus) + 1, len(@giam_trus))
		set @in_ck = replace(rtrim(substring(@in_cks, 1, charindex(';', @in_cks) - 1)),' ','')
		set @in_cks = substring(@in_cks, charindex(';', @in_cks) + 1, len(@in_cks))
		
		if (@cach_tinh != '' or (@tk_no = '' and @tk_co = ''))
			continue
		
		select @key = '', @key_ma_phi = '', @keyNo = '', @keylkKh = ''
		if @ma_dvcs <> ''
		begin
			set @keyNo = 'AND ma_dvcs = ''' + @ma_dvcs + ''''
			set @keylkKh = 'AND ma_dvcs = ''' + @ma_dvcs + ''''
		end
				
		IF @ma_phi != ''
			set @key_ma_phi = @key_ma_phi + ' AND (ma_phi = ''' + replace(@ma_phi, ',', ''' OR Ma_phi = ''') + ''')'
		IF @tk_co != ''
			set @key = @key + ' AND (tk_du like ''' + replace(@tk_co, ',' , '%'' OR tk_du like ''') + '%'')'
		IF @tk_no != ''
			set @keyNo = @keyNo + ' AND (tk like ''' + replace(@tk_no, ',' , '%'' OR tk like ''') + '%'')'

		set @key = @key + @keyNo + @key_ma_phi
		set @key_gt = @keyNo  + @key_ma_phi

		select @ma_so AS ma_so, ma_vv, lk_no as tien_dn, lk_no_nt as tien_dn_nt, cast(1 as int) as bac, @in_ck as in_ck  
		into #Psvv_lk from lkvv where 1 = 0

		declare @cmd nvarchar(max)
		set @cmd = ('insert #Psvv_lk SELECT ''' + @ma_so + ''' AS ma_so, ma_vv, 
			SUM(lk_no - lk_co) as tien_dn, SUM(lk_no_nt - lk_co_nt) as tien_dn_nt, 1 as bac, ' + @in_ck + ' as in_ck
		FROM lkvv
		WHERE nam = YEAR(''' + @ngay_ct0 + ''')' + @key + ' AND ISNULL(ma_vv, '''') != '''' AND ISNULL(ma_phi, '''') != ''''
		GROUP BY ma_vv')

		exec (@cmd)
		
		SELECT @ma_so AS ma_so, ma_vv, ps_no as tien_ps, ps_no_nt as tien_ps_nt, cast(1 as int) as bac, @in_ck as in_ck  
		into #Psvv from #k_PsTk where 1 = 0
		exec ('insert #Psvv SELECT ''' + @ma_so + ''' AS ma_so, ma_vv, 
			SUM(ps_no) as tien_ps, SUM(ps_no_nt) as tien_ps_nt, 1 as bac, ' + @in_ck + ' as in_ck
		FROM #k_PsTk
		WHERE (ngay_ct BETWEEN ''' + @ngay_ct1 + ''' and ''' + @ngay_ct2 + ''') ' + @key + ' AND ISNULL(ma_vv, '''') != '''' AND ISNULL(ma_phi, '''') != ''''
		GROUP BY ma_vv ORDER BY ma_vv')

		if @giam_tru = 1
		begin
			select ps_co, ps_co_nt, ma_vv into #Giam_tru from #k_PsTk where 1 = 0
			exec ('INSERT #Giam_tru SELECT SUM(ps_co) AS ps_co, SUM(ps_co_nt) AS ps_co_nt, ma_vv
			FROM #k_PsTk
			WHERE (ngay_ct BETWEEN ''' + @ngay_ct1 + ''' AND ''' + @ngay_ct2 + ''')' + @key_gt + ' AND ISNULL(ma_vv, '''') != '''' ' + '
			GROUP BY ma_vv')
		
			update a set tien_ps = tien_ps - b.ps_co, tien_ps_nt = tien_ps_nt - b.ps_co_nt
			from #Psvv a join #Giam_tru b on a.ma_vv = b.ma_vv
			insert #Psvv select @ma_so, ma_vv, -ps_co, -ps_co_nt, 1, @in_ck 
			from #Giam_tru where ma_vv not in (select ma_vv from #Psvv)
			drop table #Giam_tru
		end
		
		SELECT @ma_so AS ma_so, ma_vv, ps_no as lk_kcth, ps_no_nt as lk_kcth_nt, cast(1 as int) as bac, @in_ck as in_ck  
		into #Lkvvkc from #k_PsTk where 1 = 0
		exec ('insert #Lkvvkc SELECT ''' + @ma_so + ''' AS ma_so, ma_vv, 
			SUM(ps_no) as lk_kcth, SUM(ps_no_nt) as lk_kcth_nt, 1 as bac, ' + @in_ck + ' as in_ck
		FROM #k_PsTk
		WHERE (ngay_ct BETWEEN ''' + @ngay_ct0 + ''' and ''' + @ngay_ct2 + ''') ' + @key + ' AND ISNULL(ma_vv, '''') != '''' AND ISNULL(ma_phi, '''') != ''''
		GROUP BY ma_vv ORDER BY ma_vv')
		
		if @giam_tru = 1
		begin
			select ps_co, ps_co_nt, ma_vv into #Giam_tru2 from #k_PsTk where 1 = 0
			exec ('INSERT #Giam_tru2 SELECT SUM(ps_co) AS ps_co, SUM(ps_co_nt) AS ps_co_nt, ma_vv
			FROM #k_PsTk
			WHERE (ngay_ct BETWEEN ''' + @ngay_ct0 + ''' AND ''' + @ngay_ct2 + ''')' + @key_gt + ' AND ISNULL(ma_vv, '''') != '''' ' + '
			GROUP BY ma_vv')
			
			update a set lk_kcth = lk_kcth - b.ps_co, lk_kcth_nt = lk_kcth_nt - b.ps_co_nt
			from #Lkvvkc a join #Giam_tru2 b on a.ma_vv = b.ma_vv
			insert #Lkvvkc select @ma_so, ma_vv, -ps_co, -ps_co_nt, 1, @in_ck 
			from #Giam_tru2 where ma_vv not in (select ma_vv from #Psvv)
			drop table #Giam_tru2
		end

		insert #kqvv(ma_so, ma_vv, lk_kcth, lk_kcth_nt, bac, in_ck) select * from #Lkvvkc 
		insert #kqvv(ma_so, ma_vv, tien_ps, tien_ps_nt, bac, in_ck) select * from #Psvv 
		insert #kqvv(ma_so, ma_vv, tien_dn, tien_dn_nt, bac, in_ck) select * from #Psvv_lk 
		
		select @tien_dn = sum(isnull(tien_dn, 0)), @tien_ps = sum(isnull(tien_ps, 0)), @lk_kcth = sum(isnull(lk_kcth, 0)),
			@tien_dn_nt = sum(isnull(tien_dn_nt, 0)), @tien_ps_nt = sum(isnull(tien_ps_nt, 0)), @lk_kcth_nt = sum(isnull(lk_kcth_nt, 0))
		from #kqvv where ma_so = @ma_so
		
		update #tKqt set tien_dn = @tien_dn, tien_ps = @tien_ps, lk_kcth = @lk_kcth,
			tien_dn_nt = @tien_dn_nt, tien_ps_nt = @tien_ps_nt, lk_kcth_nt = @lk_kcth_nt
		where ma_so = @ma_so
		drop table #Psvv_lk
		drop table #Psvv
		drop table #Lkvvkc
	end
	
	SELECT ma_so, max(isnull(kh_nam,0)) as kh_nam, SUM(isnull(tien_dn, 0)) AS tien_dn, SUM(isnull(tien_ps, 0)) AS tien_ps, 
		SUM(isnull(lk_kcth, 0)) AS lk_kcth, SUM(isnull(tien_bg, 0)) AS tien_bg, SUM(isnull(lk_kcbg, 0)) AS lk_kcbg, 
		max(kh_nam_nt) as kh_nam_nt, SUM(isnull(tien_dn_nt, 0)) AS tien_dn_nt, SUM(isnull(tien_ps_nt, 0)) AS tien_ps_nt, 
		SUM(isnull(lk_kcth_nt, 0)) AS lk_kcth_nt, SUM(isnull(tien_bg_nt, 0)) AS tien_bg_nt, SUM(isnull(lk_kcbg_nt, 0)) AS lk_kcbg_nt, 
		max(bac) as bac, ma_vv, max(in_ck) as in_ck
	into #kqvvTmp from #kqvv
	GROUP BY ma_so, ma_vv
	order by ma_so, bac, ma_vv
	
	update #kqvvTmp set lk_kcth = lk_kcth + tien_dn, lk_kcth_nt = lk_kcth_nt + tien_dn_nt
	select @tien_dn = sum(isnull(tien_dn, 0)), @tien_ps = sum(isnull(tien_ps, 0)), @lk_kcth = sum(isnull(lk_kcth, 0)),
		@tien_dn_nt = sum(isnull(tien_dn_nt, 0)), @tien_ps_nt = sum(isnull(tien_ps_nt, 0)), @lk_kcth_nt = sum(isnull(lk_kcth_nt, 0))
	from #kqvvTmp
	
	insert #tKqt(ma_so, kh_nam, tien_dn, tien_ps, lk_kcth, tien_bg, lk_kcbg, kh_nam_nt, tien_dn_nt, tien_ps_nt, 
		lk_kcth_nt, tien_bg_nt, lk_kcbg_nt, bac, ma_vv, in_ck, mau_bc) select *, @file_maubc from #kqvvTmp
	update #tKqt set lk_kcth = lk_kcth + tien_dn where bold = 1
	
	declare @stt int
	set @stt = 0
	update #tKqt set @stt = @stt + 1, stt = @stt where bold = 1
	set @stt = 0
	update #tKqt set @stt = @stt + 1, stt = @stt, bold = 0 where bold is null
	
	update a set chi_tieu = space(2*bac) + b.ten_vv, chi_tieu2 = space(2*bac) + b.ten_vv2
	from #tKqt a join dmvv b on a.ma_vv = b.ma_vv
	where bold = 0
	
	update a set kh_nam = isnull(b.tien0,0), kh_nam_nt = isnull(b.tien_nt0,0)
	from #tKqt a join dmmaubckq b on a.mau_bc = b.mau_bc and a.ma_so = b.ma_so 
		and a.ma_vv = b.cell01 and b.date0 = @ngay_ct1 and b.[date] = @ngay_ct2 and b.kind = '1'
		
	-- Tính toán các dòng có cách tính - begin
	select identity(int,1,1) as id, ma_so, cach_tinh into #temp 
	from #tKqt where cach_tinh is not null and cach_tinh != ''
	declare @id int, @count int
	select @id = 1, @count = max(id) from #temp
	while @id <= @count
	begin
	print @id
		select @cach_tinh = cach_tinh, @ma_so = ma_so from #temp where id = @id
		SELECT @tien_dn = sum(tien_dn), @tien_ps = sum(tien_ps), @lk_kcth = sum(lk_kcth),			@tien_dn_nt = sum(tien_dn_nt), @tien_ps_nt = sum(tien_ps_nt), @lk_kcth_nt = sum(lk_kcth_nt)		FROM #tKqt
		where exists (select 1 from dbo.split(@cach_tinh, '+') b where ma_so = ltrim(b.items))
			and bac = 0
		
		update #tKqt set tien_dn = @tien_dn, tien_ps = @tien_ps, lk_kcth = @lk_kcth,
			tien_dn_nt = @tien_dn_nt, tien_ps_nt = @tien_ps_nt, lk_kcth_nt = @lk_kcth_nt
		where ma_so = @ma_so
		set @id = @id + 1
	end
	-- Tính toán các dòng có cách tính - end
	
	select * from #tKqt order by ma_so, bac, stt
END



