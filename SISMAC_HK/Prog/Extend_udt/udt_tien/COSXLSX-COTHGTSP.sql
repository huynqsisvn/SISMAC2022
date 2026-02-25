IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COTHGTSP' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COTHGTSP]

GO

--exec [COSXLsx-COTHGTSP] 2014,1,'',''
CREATE PROCEDURE [dbo].[COSXLSX-COTHGTSP]
           @Nam udt_nam,
           @thang numeric(2,0),
           @so_lsx udt_para_ma_dm,
           @ma_sp udt_para_ma_dm
AS
BEGIN  
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	declare @key nvarchar(max), @cmd nvarchar(max), @key_ct nvarchar(max)
	set @key = ''
	if(rtrim(@so_lsx) <> '')
	begin
		set @key =   ' and rtrim(ltrim(so_lsx)) = ''' + rtrim(ltrim(@so_lsx)) + ''' '
	end
	if(rtrim(@ma_sp) <> '')
	begin
		set @key = @key + ' and rtrim(ltrim(ma_sp)) = ''' + rtrim(ltrim(@ma_sp)) + ''' '
	end
	
	set @key_ct =  @key + ' and (nam * 13 + thang = @nam * 13 + @thang) '
--- 
	select so_lsx into #tGtKy_nay from [cosxlsx-cogtsp] where 1 = 0
	set @cmd = 'select so_lsx, ma_sp, sum(isnull(sl_nk, 0)) as sl_nk, sum(isnull(gia,0)) as gia, sum(isnull(gia_nt,0)) as gia_nt
				into #tGtKy_nay_tmp
				from [cosxlsx-cogtsp]
				where ((nam * 12 + thang) = (@nam * 12 + @thang)) ' + @key + ' 
				group by so_lsx, ma_sp 
				order by so_lsx, ma_sp;
				exec CopyColumnFromTable ''#tGtKy_nay_tmp'', ''#tGtKy_nay'' ;drop table #tGtKy_nay_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang

--
	select ma_sp, so_lsx into #tKy_nay from [v_cosxlsx-cothgtsp] where 1 = 0
	set @cmd = 'select so_lsx, ma_sp, max(ma_vt) as ma_vt, max(ten_sp) as ten_sp, max(ten_sp2) as ten_sp2,
					   sum(isnull(tien,0)) as tien, sum(isnull(tien_nt,0)) as tien_nt,
					   sum(isnull(tien_dd,0)) as tien_dd, sum(isnull(tien_dd_nt,0)) as tien_dd_nt,
					   sum(isnull(tien_ps,0)) as tien_ps, sum(isnull(tien_ps_nt,0)) as tien_ps_nt,
					   isnull((Select udt_so_luong From udt where 1=0),0) as sl_nk,
					   isnull((Select udt_gia From udt where 1=0),0) as gia,
					   isnull((Select udt_gia_nt From udt where 1=0),0) as gia_nt,
					   isnull((Select udt_tien From udt where 1=0),0) as dd_dk,
					   isnull((Select udt_tien_nt From udt where 1=0),0) as dd_dk_nt					   				
				into #tKy_nay_tmp
				from [v_cosxlsx-cothgtsp]
				where ((nam * 12 + thang) = (@nam * 12 + @thang)) ' + @key + ' 
				group by so_lsx, ma_sp
				order by so_lsx, ma_sp;
				exec CopyColumnFromTable ''#tKy_nay_tmp'', ''#tKy_nay'' ;drop table #tKy_nay_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang		
	

	delete from #tKy_nay where isnull(ma_sp,'') = '' or isnull(so_lsx,'') = ''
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

	update a
	set a.gia = isnull(b.gia,0),
		a.gia_nt = isnull(b.gia_nt,0),
		a.sl_nk = isnull(b.sl_nk, 0)
	from #tKy_nay as a, #tGtKy_nay b
	where rtrim(ltrim(a.so_lsx)) = rtrim(ltrim(b.so_lsx)) and rtrim(ltrim(a.ma_sp)) = rtrim(ltrim(b.ma_sp))
	
	
	update #tKy_nay
	set dd_dk = Round(isnull(tien_dd,0) + isnull(tien,0) - isnull(tien_ps,0), @Round),
		dd_dk_nt = Round(isnull(tien_dd_nt,0) + isnull(tien_nt,0) - isnull(tien_ps_nt,0), @Round_NT)
	from #tKy_nay 
	
	select identity(int,1,1) as stt,* into #output from #tKy_nay
	select * from #output
End

