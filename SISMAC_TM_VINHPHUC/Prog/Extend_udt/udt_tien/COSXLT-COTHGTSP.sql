IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COTHGTSP' AND type = 'P')
 DROP PROCEDURE [COSXLT-COTHGTSP]

GO
CREATE PROCEDURE [dbo].[COSXLT-COTHGTSP]
           @Nam udt_nam,
           @thang numeric(2,0),
           @ma_px udt_para_ma_dm,
           @ma_sp udt_para_ma_dm,
           @filter nvarchar(16)
AS
BEGIN  
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	declare @key nvarchar(500), @cmd nvarchar(max), @key_filter nvarchar(max)
	set @key = ''
	if(ltrim(@ma_px) <> '')
	begin
		set @key =  @key + ' and rtrim(ltrim(ma_px)) = ''' + rtrim(ltrim(@ma_px)) + ''' '
	end
	if(ltrim(@ma_sp) <> '')
	begin
		set @key = @key + ' and rtrim(ltrim(ma_sp)) = ''' + rtrim(ltrim(@ma_sp)) + ''' '
	end
	
	set @key_filter = @filter + @key
--- 
	select ma_px into #tGtKy_nay from [cosxlt-cogtsp] where 1 = 0
	set @cmd = 'select ma_px, ma_sp, sum(isnull(sl_nk, 0)) as sl_nk, sum(isnull(gia,0)) as gia, sum(isnull(gia_nt,0)) as gia_nt
				into #tGtKy_nay_tmp
				from [cosxlt-cogtsp]
				where ((nam * 12 + thang) = (@nam * 12 + @thang)) ' + @key + ' 
				group by ma_px, ma_sp 
				order by ma_px, ma_sp;
				exec CopyColumnFromTable ''#tGtKy_nay_tmp'', ''#tGtKy_nay'' ;drop table #tGtKy_nay_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang

-- select * from [cosxlt-cogtsp] order by  nam, thang
	select ma_sp, ma_px into #tKy_nay from [v_cosxlt-cothgtsp] where 1 = 0
	set @cmd = 'select ma_px, ma_sp, ma_vt, ten_sp,ten_vt2 as ten_sp2,
					   sum(isnull(tien,0)) as tien, sum(isnull(tien_nt,0)) as tien_nt,
					   sum(isnull(tien_dd,0)) as tien_dd, sum(isnull(tien_dd_nt,0)) as tien_dd_nt,
					   sum(isnull(tien_ps,0)) as tien_ps, sum(isnull(tien_ps_nt,0)) as tien_ps_nt,
					   isnull((Select udt_so_luong From udt where 1=0),0) as sl_nk,
					   isnull((Select udt_gia From udt where 1=0),0) as gia,
					   isnull((Select udt_gia_nt From udt where 1=0),0) as gia_nt,
					   isnull((Select udt_tien From udt where 1=0),0) as dd_dk,
					   isnull((Select udt_tien_nt From udt where 1=0),0) as dd_dk_nt					   				
				into #tKy_nay_tmp
				from [v_cosxlt-cothgtsp]
				where ((nam * 12 + thang) = (@nam * 12 + @thang)) and ' + @key_filter + ' 
				group by ma_px, ma_sp, ma_vt, ten_sp,ten_vt2
				order by ma_px, ma_sp;
				exec CopyColumnFromTable ''#tKy_nay_tmp'', ''#tKy_nay'' ;drop table #tKy_nay_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang		
	

	delete from #tKy_nay where isnull(ma_sp,'') = '' or isnull(ma_px,'') = ''
--	
	declare @Round int, @Round_NT int
	
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	SELECT @Round_NT = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_NT'
	SET @Round_NT = ISNULL(@Round_NT, 0)
--	
	update #tKy_nay
	set tien_dd = Round(tien_dd,@Round),
		tien_dd_nt = Round(tien_dd_nt, @Round_NT)
	
	update #tKy_nay
	set dd_dk = Round(isnull(tien_dd,0) + isnull(tien,0) - isnull(tien_ps,0), @Round),
		dd_dk_nt = Round(isnull(tien_dd_nt,0) + isnull(tien_nt,0) - isnull(tien_ps_nt,0), @Round_NT)

	update #tKy_nay
	set gia = isnull(b.gia,0), gia_nt = isnull(b.gia_nt,0),
		sl_nk = isnull(b.sl_nk, 0)		
	from #tKy_nay , #tGtKy_nay b
	where #tKy_nay.ma_px = b.ma_px and #tKy_nay.ma_sp = b.ma_sp

	
	select identity(int,1,1) as stt,* into #output from #tKy_nay
	select * from #output
End

--exec [COSXLT-COTHGTSP] 2012, 1, '', '', '1=1'
--select * from [v_cosxlt-cothgtsp]

