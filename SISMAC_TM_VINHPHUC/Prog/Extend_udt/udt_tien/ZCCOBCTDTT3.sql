IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOBCTDTT3' AND type = 'P')
 DROP PROCEDURE [ZCCOBCTDTT3]

GO


--exec [ZCCOBCTDTT3] '20131231', 'thanh04', ' 1 = 1 and ma_dvcs = ''thanh01'''
CREATE PROCEDURE [dbo].[ZCCOBCTDTT3]
(
	@ngay_ct2 varchar(8),
	@ma_vv udt_ma_vv ,
	@Filter nvarchar(max) = ''
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	IF @Filter = ''
		SET @Filter = ' AND 1 = 1 '
	--
	select ma_vv, sum(gia_tri) as tien, sum(gia_tri_nt) as tien_nt,
		   isnull((Select Top 1 tien0 From ct70 where 1=0),0) as tien_hd,
		   isnull((Select Top 1 tien_nt0 From ct70 where 1=0),0) as tien_hd_nt,
		   isnull((Select Top 1 tien0 From ct70 where 1=0),0) as tien_tt,
		   isnull((Select Top 1 tien_nt0 From ct70 where 1=0),0) as tien_tt_nt,
		   isnull((Select Top 1 tien0 From ct70 where 1=0),0) as tien_cl,
		   isnull((Select Top 1 tien_nt0 From ct70 where 1=0),0) as tien_cl_nt
	into #tlnhtktkht
	from dmklvv
	where rtrim(ltrim(ma_vv)) like rtrim(ltrim(@ma_vv)) + '%' and (ngay_ct <= @ngay_ct2 or ngay_ct is null)
	group by ma_vv
	order by ma_vv
---------------TIEN_HD
		declare @tk udt_tk, @tk_du udt_tk, @ten_ct udt_ten_dien_giai, @tien_hd udt_tien,  @tien_hd_nt udt_tien_nt, @key_tk nvarchar(400), @key_tk_du nvarchar(400), @cmd nvarchar(max)
		select @tk = tk_no, @tk_du = tk_co, @ten_ct = ten2
		from dmtdtt
		where ten = 'TIEN_HD'
		set @tk = replace(@tk, ' ', '')
		set @tk_du = replace(@tk_du, ' ', '')
		if(isnull(@tk, '') = '' and isnull(@tk_du, '') <> '')
		Begin
			--select ma_vv, sum(isnull(ps_co, 0)) as tien_hd, sum(isnull(ps_co_nt, 0)) tien_hd_nt
			--into #ct00_tmp
			--from ct00
			--where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''))) <> '' and
			--	  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv,''))) + '%' and 
			--	  left(rtrim(ltrim(tk)), 3) in (select rtrim(ltrim(items)) from  Split(@tk_du, ','))
			--group by ma_vv
			
			set @key_tk = '(tk like ''' + REPLACE(@tk_du, ',', '%'' OR tk like ''') + '%'')'		
			select ma_vv into #ct00_tmp from ct00 where 1 = 0
			set @Cmd = 'select ma_vv, sum(isnull(ps_co, 0)) as tien_hd, sum(isnull(ps_co_nt, 0)) tien_hd_nt
						into #ct00_tmp0
						from ct00
						where  ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''''))) <> '''' and
							  rtrim(ltrim(isnull(ma_vv,''''))) like ''' + rtrim(ltrim(isnull(@ma_vv,''))) + '%'' and ' + @key_tk  + ' ' + @Filter+ '
						group by ma_vv;
						Exec CopyColumnFromTable ''#ct00_tmp0'', ''#ct00_tmp''; drop table #ct00_tmp0'
			print @cmd
			
			EXEC sp_executesql @Cmd, N'@Ngay_ct2 udt_ngay_ct', @ngay_ct2 = @ngay_ct2
			--143351389
			DELETE FROM #tlnhtktkht WHERE NOT EXISTS(SELECT 1 FROM #ct00_tmp WHERE #ct00_tmp.ma_vv = #tlnhtktkht.ma_vv)
			insert into #tlnhtktkht(ma_vv, tien, tien_nt, tien_hd, tien_hd_nt, tien_tt, tien_tt_nt, tien_cl, tien_cl_nt)
							 select ma_vv,0,0, tien_hd, tien_hd_nt, 0, 0, 0, 0 from #ct00_tmp

		End
		if(isnull(@tk, '') <> '' and isnull(@tk_du, '') <> '')
		Begin
			--select ma_vv, sum(isnull(ps_co, 0)) as tien_hd, sum(isnull(ps_co_nt, 0)) tien_hd_nt
			--into #ct00_tmp1
			--from ct00
			--where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''))) <> '' and
			--	  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv,''))) + '%' and 
			--	  left(rtrim(ltrim(tk)), 3) in (select rtrim(ltrim(items)) from  Split(@tk_du, ',')) and
			--	  left(rtrim(ltrim(tk_du)), 3) in (select rtrim(ltrim(items)) from  Split(@tk, ',')) 
			--group by ma_vv
			
			
			set @key_tk = '(tk like ''' + REPLACE(@tk_du, ',', '%'' OR tk like ''') + '%'')'		
			set @key_tk_du = '(tk_du like ''' + REPLACE(@tk, ',', '%'' OR tk_du like ''') + '%'')'
					
			select ma_vv into #ct00_tmp1 from ct00 where 1 = 0
			set @Cmd = 'select ma_vv, sum(isnull(ps_co, 0)) as tien_hd, sum(isnull(ps_co_nt, 0)) tien_hd_nt
						into #ct00_tmp1_0
						from ct00
						where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''''))) <> '''' and
							  rtrim(ltrim(isnull(ma_vv,''''))) like ''' + rtrim(ltrim(isnull(@ma_vv,''))) + '%'' and ' + @key_tk + ' and ' + @key_tk_du  + ' ' + @Filter + '
						group by ma_vv;
						Exec CopyColumnFromTable ''#ct00_tmp1_0'', ''#ct00_tmp1''; drop table #ct00_tmp1_0'
			print @cmd
			EXEC sp_executesql @Cmd, N'@Ngay_ct2 udt_ngay_ct', @ngay_ct2 = @ngay_ct2
			--143351389
			DELETE FROM #tlnhtktkht WHERE NOT EXISTS(SELECT 1 FROM #ct00_tmp1 WHERE #ct00_tmp1.ma_vv = #tlnhtktkht.ma_vv)
			insert into #tlnhtktkht(ma_vv, tien, tien_nt, tien_hd, tien_hd_nt, tien_tt, tien_tt_nt, tien_cl, tien_cl_nt)
							 select ma_vv,0,0, tien_hd, tien_hd_nt, 0, 0, 0, 0 from #ct00_tmp1
		End
	
--insert into #tlnhtktkht(ma_vv, tien, tien_nt, tien_hd, tien_hd_nt, tien_tt, tien_tt_nt, tien_cl, tien_cl_nt)		
	
--------------TIEN_TT
		declare @tien_tt udt_tien,  @tien_tt_nt udt_tien_nt
		select @tk = tk_no, @tk_du = tk_co, @ten_ct = ten2
		from dmtdtt
		where ten = 'TIEN_TT'
		
		set @tk = replace(@tk, ' ', '')
		set @tk_du = replace(@tk_du, ' ', '')
		if(isnull(@tk, '') = '' and isnull(@tk_du, '') <> '')
		Begin
			--select ma_vv, sum(isnull(ps_co, 0)) as tien_tt, sum(isnull(ps_co_nt, 0)) tien_tt_nt
			--into #ct00_tmp2
			--from ct00
			--where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''))) <> '' and 
			--	  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv,''))) + '%' and 
			--	  left(rtrim(ltrim(tk)), 3) in (select rtrim(ltrim(items)) from  Split(@tk_du, ','))
			--group by ma_vv
			set @key_tk = '(tk like ''' + REPLACE(@tk_du, ',', '%'' OR tk like ''') + '%'')'		
			select ma_vv into #ct00_tmp2 from ct00 where 1 = 0
			set @Cmd = 'select ma_vv, sum(isnull(ps_co, 0)) as tien_tt, sum(isnull(ps_co_nt, 0)) tien_tt_nt
						into #ct00_tmp2_0
						from ct00
						where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''''))) <> '''' and
							  rtrim(ltrim(isnull(ma_vv,''''))) like ''' + rtrim(ltrim(isnull(@ma_vv,''))) + '%'' and ' + @key_tk  + ' ' + @Filter + '
						group by ma_vv;
						Exec CopyColumnFromTable ''#ct00_tmp2_0'', ''#ct00_tmp2''; drop table #ct00_tmp2_0'
						
			EXEC sp_executesql @Cmd, N'@Ngay_ct2 udt_ngay_ct', @ngay_ct2 = @ngay_ct2
			--DELETE FROM #tlnhtktkht WHERE NOT EXISTS(SELECT 1 FROM #ct00_tmp2 WHERE #ct00_tmp2.ma_vv = #tlnhtktkht.ma_vv)
			insert into #tlnhtktkht(ma_vv, tien, tien_nt, tien_hd, tien_hd_nt, tien_tt, tien_tt_nt, tien_cl, tien_cl_nt)
							 select ma_vv, 0, 0, 0, 0, tien_tt, tien_tt_nt, 0, 0 from #ct00_tmp2
							 
							 
			
		End
		if(isnull(@tk, '') <> '' and isnull(@tk_du, '') <> '')
		Begin
			--select ma_vv, sum(isnull(ps_co, 0)) as tien_tt, sum(isnull(ps_co_nt, 0)) tien_tt_nt
			--into #ct00_tmp3
			--from ct00
			--where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''))) <> '' and
			--	  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv,''))) + '%' and 
			--	  left(rtrim(ltrim(tk)), 3) in (select rtrim(ltrim(items)) from  Split(@tk_du, ',')) and
			--	  left(rtrim(ltrim(tk_du)), 3) in (select rtrim(ltrim(items)) from  Split(@tk, ',')) 
			--group by ma_vv
			
			set @key_tk = '(tk like ''' + REPLACE(@tk_du, ',', '%'' OR tk like ''') + '%'')'		
			set @key_tk_du = '(tk_du like ''' + REPLACE(@tk, ',', '%'' OR tk_du like ''') + '%'')'
					
			select ma_vv into #ct00_tmp3 from ct00 where 1 = 0
			set @Cmd = 'select ma_vv, sum(isnull(ps_co, 0)) as tien_tt, sum(isnull(ps_co_nt, 0)) tien_tt_nt
						into #ct00_tmp3_0
						from ct00
						where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv, ''''))) <> '''' and
							  rtrim(ltrim(isnull(ma_vv,''''))) like ''' + rtrim(ltrim(isnull(@ma_vv,''))) + '%'' and ' + @key_tk + ' and ' + @key_tk_du  + ' ' + @Filter + '
						group by ma_vv;
						Exec CopyColumnFromTable ''#ct00_tmp3_0'', ''#ct00_tmp3''; drop table #ct00_tmp3_0'
			print @cmd
			EXEC sp_executesql @Cmd, N'@Ngay_ct2 udt_ngay_ct', @ngay_ct2 = @ngay_ct2
			--DELETE FROM #tlnhtktkht WHERE NOT EXISTS(SELECT 1 FROM #ct00_tmp3 WHERE #ct00_tmp3.ma_vv = #tlnhtktkht.ma_vv)
			insert into #tlnhtktkht(ma_vv, tien, tien_nt, tien_hd, tien_hd_nt, tien_tt, tien_tt_nt, tien_cl, tien_cl_nt)
							 select ma_vv, 0, 0, 0, 0, tien_tt, tien_tt_nt, 0, 0 from #ct00_tmp3
		End
		
		select  ma_vv,
				sum(isnull(tien, 0)) as tien,
				sum(isnull(tien_nt, 0)) as tien_nt,
				sum(isnull(tien_hd, 0)) as tien_hd,
				sum(isnull(tien_hd_nt, 0)) as tien_hd_nt,
				sum(isnull(tien_tt, 0)) as tien_tt,
				sum(isnull(tien_tt_nt, 0)) as tien_tt_nt,
				sum(isnull(tien_cl, 0)) as tien_cl,
				sum(isnull(tien_cl_nt, 0)) as tien_cl_nt
		into #tlnhtktkht_Kp
		from #tlnhtktkht
		group by ma_vv
		order by ma_vv

--------------TIEN_CL
		update #tlnhtktkht_Kp
		set tien_cl = isnull(tien, 0) - isnull(tien_tt, 0),
			tien_cl_nt = isnull(tien_nt, 0) - isnull(tien_tt_nt, 0)
		
-----------KET QUA
		select 	sum(isnull(tien, 0)) as t_tien,
				sum(isnull(tien_nt, 0)) as t_tien_nt,
				sum(isnull(tien_hd, 0)) as t_tien_hd,
				sum(isnull(tien_hd_nt, 0)) as t_tien_hd_nt,
				sum(isnull(tien_tt, 0)) as t_tien_tt,
				sum(isnull(tien_tt_nt, 0)) as t_tien_tt_nt,
				sum(isnull(tien_cl, 0)) as t_tien_cl,
				sum(isnull(tien_cl_nt, 0)) as t_tien_cl_nt,
				CAST(CONVERT(varchar(11), @ngay_ct2, 113) as smalldatetime)  as ngay_loc
		from #tlnhtktkht_Kp

		
		select identity(int,1, 1) as stt, a.* , b.ten_vv, b.ten_vv2, b.ma_kh
		into #tlnhtktkht_Kp1
		from  #tlnhtktkht_Kp a LEFT JOIN dmvv b ON a.ma_vv = b.ma_vv
		
		select a.stt, a.* , b.ten_kh, b.ten_kh2
		from  #tlnhtktkht_Kp1 a LEFT JOIN dmkh b ON a.ma_kh = b.ma_kh
		
End






