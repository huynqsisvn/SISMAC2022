IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COSSDMTT' AND type = 'P')
 DROP PROCEDURE [COSXLT-COSSDMTT]

GO


--exec [COSXLT-COSSDMTT] 2012,1,'','', '', '2'
CREATE PROCEDURE [dbo].[COSXLT-COSSDMTT]
           @Nam udt_nam,
           @thang numeric(2,0),
           @ma_px udt_ma_px,
           @ma_sp udt_ma_vt,
           @nhom_bc char(16)
AS
BEGIN  
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	declare @key nvarchar(max), @cmd nvarchar(max), @key_filter nvarchar(max)
	set @key = 'and nam = @nam and thang = @thang '
	
	declare @Round_gia int, @Round_gia_nt int
	
	SELECT @Round_gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA'
	SET @Round_gia = ISNULL(@Round_gia, 0)
	
	SELECT @Round_gia_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA_NT'
	SET @Round_gia_nt = ISNULL(@Round_gia_nt, 0)
	
	--select ma_px into #lsxph from lsxph	
	--if(rtrim(@ma_px) <> '')
	--	delete from #lsxph where rtrim(ltrim(ma_px)) <> rtrim(ltrim(@ma_px))
	
	if(rtrim(@ma_px) <> '')
	begin
		set @key = @key + ' and rtrim(ltrim(ma_px)) = ''' + rtrim(ltrim(@ma_px)) + ''' '
	end	
		
	if(rtrim(@ma_sp) <> '')
	begin
		set @key = @key + ' and rtrim(ltrim(ma_sp)) = ''' + rtrim(ltrim(@ma_sp)) + ''' '
	end

	select 2 as ftag into #Cossdmtt from [cosxlt-cdvtsx] where 1 = 0
	set @cmd = 'select 2 as ftag, thang, nam, ma_sp, ma_vt, ma_ytcp, isnull(sl, 0) as sl_ps, isnull(tien_ps, 0) as tien_ps, isnull(tien_ps_nt, 0) as tien_ps_nt,
						ten_vt, ten_vt2, ten_sp, ten_sp2, ma, ten, ten2
				into #Cossdmtt_tmp
				from [v_cosxlt-cossdmtt]
				where 1 = 1 ' + @key + ' 
				exec CopyColumnFromTable ''#Cossdmtt_tmp'', ''#Cossdmtt'' ;drop table #Cossdmtt_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang		

	select *,
		isnull((Select udt_gia From udt where 1=0), 0) as gia,
		isnull((Select udt_gia_nt From udt where 1=0), 0) as gia_nt,
		isnull((Select udt_so_luong From udt where 1=0), 0) as sl_sx,
		isnull((Select udt_so_luong From udt where 1=0), 0) as sl_dm,
		isnull((Select udt_tien From udt where 1=0), 0) as tien_dm,
		isnull((Select udt_tien_nt From udt where 1=0), 0) as tien_dm_nt,
		isnull((Select udt_so_luong From udt where 1=0), 0) as sl_cl,
		isnull((Select udt_tien From udt where 1=0), 0) as tien_cl,
		isnull((Select udt_tien_nt From udt where 1=0), 0) as tien_cl_nt
	into #Cossdmtt0
	from #Cossdmtt
--
	select ma_sp, ma_vt, sl_dm
	into #sldm
	from [cosxlt-dmdmvtct]
	where (dbo.GetYearOfDate(ngay_hl1) * 13 + dbo.GetPeriodOfDate(ngay_hl1) <= @nam * 13 + @thang) AND
		  ((dbo.GetYearOfDate(ngay_hl2) * 13 + dbo.GetPeriodOfDate(ngay_hl2) >= @nam * 13 + @thang) OR (isnull(ngay_hl2, '') = '')) AND
		  (rtrim(ma_sp) like rtrim(@ma_sp) + '%') AND (rtrim(ma_px) like rtrim(@ma_px) + '%')
	
	update #Cossdmtt0
	set gia = Round(tien_ps/sl_ps, @Round_gia),
		gia_nt = Round(tien_ps_nt/sl_ps, @Round_gia_nt)
	where isnull(sl_ps, 0) <> 0
	
	update a
	set a.sl_sx = isnull(b.sl_sx, 0)
	from #Cossdmtt0 as a, [cosxlt-cdspdd] as b
	where a.nam = b.nam and a.thang = b.thang and rtrim(ltrim(a.ma_sp)) = rtrim(ltrim(b.ma_sp))
	
	update a
	set a.sl_dm = b.sl_dm * a.sl_sx
	from #Cossdmtt0 as a, #sldm as b
	where rtrim(ltrim(a.ma_sp)) = rtrim(ltrim(b.ma_sp)) and rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_vt))
	

	update #Cossdmtt0
	set tien_dm = sl_dm * gia,
		tien_dm_nt = sl_dm * gia_nt,
		sl_cl = sl_dm - sl_ps
		
	
	update #Cossdmtt0
	set tien_cl = tien_dm - tien_ps,
		tien_cl_nt = tien_dm_nt - tien_ps_nt

	
	select sum(sl_ps) as sl_ps, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
			sum(sl_sx) as sl_sx, sum(sl_dm) as sl_dm, sum(tien_dm) as tien_dm, sum(tien_dm_nt) as tien_dm_nt, 
			sum(sl_cl) as sl_cl, sum(tien_cl) as tien_cl,
			 sum(tien_cl_nt) as tien_cl_nt
	from #Cossdmtt0
	
	---- nhom theo ma_sp
	if(rtrim(ltrim(@nhom_bc)) = '1') 
	Begin
		select ma_sp, ten_sp, ten_sp2, sum(sl_ps) as sl_ps, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
			sum(sl_sx) as sl_sx, sum(sl_dm) as sl_dm, sum(tien_dm) as tien_dm, sum(tien_dm_nt) as tien_dm_nt, 
			sum(sl_cl) as sl_cl, sum(tien_cl) as tien_cl,
			 sum(tien_cl_nt) as tien_cl_nt
		into #Total_sp
		from #Cossdmtt0
		group by ma_sp, ten_sp, ten_sp2
		
		insert #Cossdmtt0(ftag, ma_sp, ma, ten, ten2, sl_ps, tien_ps, tien_ps_nt, sl_sx, sl_dm, tien_dm, tien_dm_nt, sl_cl, tien_cl, tien_cl_nt, gia, gia_nt) 
		select 1,ma_sp, ma_sp, ten_sp, ten_sp2, sl_ps, tien_ps, tien_ps_nt, sl_sx, sl_dm, tien_dm, tien_dm_nt, sl_cl, tien_cl, tien_cl_nt, 0 , 0
		from #Total_sp
		
		
		update a
		set a.ten = b.ten_vt, a.ten2 = b.ten_vt2
		from #Cossdmtt0 as a, dmvt as b
		where rtrim(ltrim(a.ma_sp)) = rtrim(ltrim(b.ma_vt)) and nam is null
		
		select null as stt, *, identity(int, 1, 1) as id
		into #Kp
		from #Cossdmtt0 order by ma_sp, ma_vt, nam
		
		--Danh stt
		declare @i int, @ma_sp_cu udt_ma_vt, @ma_sp_moi udt_ma_vt, @count int, @stt int
		set @stt = 0
		set @i = 2
		select top 1 @ma_sp_cu = ma_sp from #Kp
		select @count = count(*) from #Kp
		
		while( @i <= @count)
		Begin
			select @ma_sp_moi = ma_sp from #Kp where id = @i
			if(@ma_sp_moi = @ma_sp_cu)
			begin
				set @stt = @stt + 1
				update #kp set stt = @stt where id = @i
			end
			else
				set @stt = 0
			set @ma_sp_cu = @ma_sp_moi
			set @i = @i + 1
			
		End
		select * from #kp
	End
	
	
	-- nhom theo ma_vt
	if(rtrim(ltrim(@nhom_bc)) = '2') 
	Begin
		select ma_vt, ten_vt, sum(sl_ps) as sl_ps, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
			sum(sl_sx) as sl_sx, sum(sl_dm) as sl_dm, sum(tien_dm) as tien_dm, sum(tien_dm_nt) as tien_dm_nt, 
			sum(sl_cl) as sl_cl, sum(tien_cl) as tien_cl,
			 sum(tien_cl_nt) as tien_cl_nt
		into #Total_vt
		from #Cossdmtt0
		group by ma_vt, ten_vt
	
		update #Cossdmtt0
		set ma = ma_sp, ten = ten_sp, ten2 = ten_sp2
		
		insert #Cossdmtt0(ftag, ma_vt, ten_vt, ma, sl_ps, tien_ps, tien_ps_nt, sl_sx, sl_dm, tien_dm, tien_dm_nt, sl_cl, tien_cl, tien_cl_nt, gia, gia_nt)
		select 1, ma_vt, ten_vt ,ma_vt, sl_ps, tien_ps, tien_ps_nt, sl_sx, sl_dm, tien_dm, tien_dm_nt, sl_cl, tien_cl, tien_cl_nt, 0 , 0
		from #Total_vt
		
		update a
		set a.ten = b.ten_vt, a.ten2 = b.ten_vt2
		from #Cossdmtt0 as a, dmvt as b
		where rtrim(ltrim(a.ma_vt)) = rtrim(ltrim(b.ma_vt)) and nam is null
		
		
		
		select  null as stt, *, identity(int, 1, 1) as id
		into #Kp_vt
		from #Cossdmtt0 order by ma_vt, ma_sp, nam
		
		--Danh stt
		declare @j int, @ma_vt_cu udt_ma_vt, @ma_vt_moi udt_ma_vt, @n int, @stt_vt int
		set @stt_vt = 0
		set @j = 2
		select top 1 @ma_vt_cu = ma_vt from #Kp_vt
		select @n = count(*) from #Kp_vt
		
		while( @j <= @n)
		Begin
			select @ma_vt_moi = ma_vt from #Kp_vt where id = @j
			
			if(@ma_vt_moi = @ma_vt_cu)
			begin
				set @stt_vt = @stt_vt + 1
				update #Kp_vt set stt = @stt_vt where id = @j
			end
			else
				set @stt_vt = 0
			set @ma_vt_cu = @ma_vt_moi
			set @j = @j + 1
		End
		
		
		select * from #Kp_vt
		
	End
	
End
--	exec [COSXLT-COSSDMTT] 2014,1,'','', '', '1'	



