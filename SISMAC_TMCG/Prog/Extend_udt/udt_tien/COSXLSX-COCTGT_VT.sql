IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COCTGT_VT' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COCTGT_VT]

GO
--exec [COSXLSX-COCTGT_VT] 2013,1,'SLSX','SPE','1=1'
CREATE PROCEDURE [dbo].[COSXLSX-COCTGT_VT]
(
	@Nam udt_nam,
	@thang numeric(2,0),
	@so_lsx udt_para_ma_dm,
	@ma_sp udt_para_ma_dm,	
	@filter nvarchar(max)
)

AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	declare @key nvarchar(max), @key_GTSP nvarchar(max), @key_GTSP0 nvarchar(max), 
	@max_time numeric(15,0), @count int, @i int, @value int, @malsx udt_so_lsx
	set @key = ''
	if(rtrim(@so_lsx) <> '')	
		set @key = ' and rtrim(so_lsx) like ''' + @so_lsx + '%'''
	if(rtrim(@ma_sp) <> '')
		set @key =  @key + ' and rtrim(ma_sp) like ''' + @ma_sp + '%'''
		
	set @key_GTSP = '((nam * 12) + thang) = ((@nam * 12) + @thang) ' + @key
	set @key_GTSP0 = '((nam * 12) + thang) < ((@nam * 12) + @thang) ' + @key
	
	--Lay thoi gian gan nhat
	declare @cmd nvarchar(max) 
	select so_lsx into #tTime from [cosxlsx-cdvtsx] where 1 = 0
	set @cmd = 'select distinct (nam * 12 + thang) as max_time, so_lsx
				into #tTime_tmp
				from [cosxlsx-cdvtsx]
				where ' + @key_GTSP0 +
				' order by so_lsx, max_time DESC ;
				exec CopyColumnFromTable ''#tTime_tmp'', ''#tTime'' ;drop table #tTime_tmp;'
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang

	delete from #tTime where isnull(so_lsx,'') = ''	

	select identity(int,1,1) as id, * into #tTime1 from #tTime
	select @count = count(*) from #tTime1	
	select so_lsx into #tTime2 from [cosxlsx-cdvtsx] where 1 = 0
	
	if(@count > 0)
	Begin
			set @cmd = 'select max(max_time) as max_time, so_lsx into #tTime2 from #tTime1 group by so_lsx'
			set @cmd = @cmd + ';exec CopyColumnFromTable ''#tTime2'', ''#tTime'' ;drop table #tTime2;'
			exec sp_executesql @cmd
	End
	--Lay YTCP ky truoc
	
	select so_lsx into #ytvt0 from [v_cosxlsx-coctgt_vt] where 1 = 0
	set @cmd = 'select (rtrim(ltrim(so_lsx)) + rtrim(ltrim(ma_sp)) + rtrim(ltrim(ma_vt))) as rec_id,  so_lsx, ma_sp, ma_vt, sum(tien_dd) as tien_dd, sum(tien_dd_nt) as tien_dd_nt
				into #ytvt0_tmp
				from [v_cosxlsx-coctgt_vt]
				where  rtrim(so_lsx) + cast((nam * 12 + thang) as char) in (select rtrim(so_lsx) + cast(max_time as char) from #tTime)' + @key + '
				group by so_lsx, ma_sp, ma_vt;
				exec CopyColumnFromTable ''#ytvt0_tmp'', ''#ytvt0'' ;drop table #ytvt0_tmp;'
	exec sp_executesql @cmd
	
--select * from [v_cosxlt-coctgt_vt]
	--Lay YTCP trong ky
	select so_lsx into #ytvt from [v_cosxlsx-coctgt_vt] where 1 = 0
	set @cmd = 'select (rtrim(ltrim(so_lsx)) + rtrim(ltrim(ma_sp)) + rtrim(ltrim(ma_vt))) as rec_id, so_lsx, ma_sp, ten_sp, ten_sp2, ma_vt, ten_vt, ten_vt2, ddck_ck, sum(tien_dd) as tien_dd, sum(tien_dd_nt) as tien_dd_nt, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
	sum(tien) as tien, sum(tien_nt) as tien_nt,
	isnull((Select udt_so_luong From udt where 1=0),0) as sl_ck,
	isnull((Select udt_so_luong From udt where 1=0),0) as sl_nk,
	isnull((Select udt_tien From udt where 1=0),0) as gt_ddck,	
	isnull((Select udt_tien_nt From udt where 1=0),0) as gt_ddck_nt,
	isnull((Select udt_tien From udt where 1=0),0) as gia_sx,
	isnull((Select udt_tien_nt From udt where 1=0),0) as gia_sx_nt,
	isnull((Select udt_tien From udt where 1=0),0) as gia,
	isnull((Select udt_tien_nt From udt where 1=0),0) as gia_nt,
	isnull((Select udt_tien From  udt where 1=0),0) as tien_dk,
	isnull((Select udt_tien_nt From  udt where 1=0),0) as tien_dk_nt
	into #ytvt_tmp
	from [v_cosxlsx-coctgt_vt]
	where ' + @key_GTSP + '
	group by so_lsx, ma_sp,ten_sp, ten_sp2, ma_vt,ten_vt, ten_vt2, ddck_ck;
	exec CopyColumnFromTable ''#ytvt_tmp'', ''#ytvt'' ;drop table #ytvt_tmp;'
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang
	print @cmd
	
	-- lay do dang dau ky

	update a
	set a.tien_dk = isnull(b.tien_dd,0), a.tien_dk_nt = isnull(b.tien_dd_nt,0)
	from #ytvt as a , #ytvt0 as b
	where a.rec_id = b.rec_id
	
	
	--Lay san pham do dang trong ky
	select so_lsx into #spdd_tk from [cosxlsx-cdspdd] where 1 = 0
	set @cmd = 'select identity(int,1,1) as id,  *
			into #spdd_tk_tmp
			from [cosxlsx-cdspdd]
			where ' + @key_GTSP + ';
			exec CopyColumnFromTable ''#spdd_tk_tmp'', ''#spdd_tk'' ;drop table #spdd_tk_tmp;'
			print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang
	--
	update a
	set a.sl_ck = isnull(b.sl_qd,0),
		a.sl_nk = isnull(b.sl_nk,0)
	from #ytvt as a , #spdd_tk as b
	where rtrim(a.so_lsx) = rtrim(b.so_lsx) and rtrim(a.ma_sp) = rtrim(b.ma_sp)

	delete from #ytvt where (sl_ck + sl_nk) = 0
	
	update #ytvt set gt_ddck = isnull(tien_dd, 0), gt_ddck_nt = isnull(tien_dd_nt, 0)
	update #ytvt set gia_sx = isnull(tien, 0), gia_sx_nt = isnull(tien_nt, 0)
	
	update #ytvt set gia = isnull(gia_sx/sl_nk, 0), gia_nt = isnull(gia_sx_nt/sl_nk,0) where sl_nk <> 0
	
	select identity(int,1,1) as id, null as stt, so_lsx, ma_sp, ten_sp, ten_sp2, ma_vt, ten_vt, ten_vt2, sum(tien_dk) as tien_dk, sum(tien_dk_nt) as tien_dk_nt,
													sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
													sum(gt_ddck) as gt_ddck, sum(gt_ddck_nt) as gt_ddck_nt,
													sum(gia_sx) as gia_sx, sum(gia_sx_nt) as gia_sx_nt,
													sum(gia) as gia, sum(gia_nt) as gia_nt
												into #nhom_yt
												from #ytvt
												group by so_lsx, ma_sp, ten_sp,ten_sp2, ma_vt, ten_vt,ten_vt2

	declare @ma_sp_cu udt_ma_vt, @stt int,@ma_sp_moi udt_ma_vt
	set @i = 1
	set @stt = 1
	select @count = count(*) from #nhom_yt
	select top(1) @ma_sp_cu = ma_sp from #nhom_yt
	while(@i <= @count)
	begin
		select @ma_sp_moi = ma_sp from #nhom_yt where id = @i
		if(@ma_sp_moi <> @ma_sp_cu)
		begin
			set @stt =  1
			set @ma_sp_cu = @ma_sp_moi
		end
		update #nhom_yt set stt = @stt where id = @i
		set @stt = @stt + 1
		set @i = @i + 1
	end
	alter table #nhom_yt drop column id
	--gom nhom theo ma_sp
	select so_lsx, ma_sp, ten_sp, ten_sp2, sum(tien_dk) as tien_dk, sum(tien_dk_nt) as tien_dk_nt,
								sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
								sum(gt_ddck) as gt_ddck, sum(gt_ddck_nt) as gt_ddck_nt,
								sum(gia_sx) as gia_sx, sum(gia_sx_nt) as gia_sx_nt,
								sum(gia) as gia, sum(gia_nt) as gia_nt
							into #sanpham
							from #nhom_yt
							group by so_lsx, ma_sp, ten_sp, ten_sp2
	
	select sum(tien_dk) as t_tien_dk, sum(tien_dk_nt) as t_tien_dk_nt,
			sum(tien_ps) as t_tien_ps, sum(tien_ps_nt) as t_tien_ps_nt,
			sum(gt_ddck) as t_gt_ddck, sum(gt_ddck_nt) as t_gt_ddck_nt,
			sum(gia_sx) as t_gia_sx, sum(gia_sx_nt) as t_gia_sx_nt,
			sum(gia) as t_gia, sum(gia_nt) as t_gia_nt
	INTO #TONG
	from #nhom_yt
	
	insert into #nhom_yt(so_lsx, ma_sp, ma_vt, ten_vt, ten_vt2, tien_dk, tien_dk_nt, tien_ps, tien_ps_nt, gt_ddck, gt_ddck_nt, gia_sx, gia_sx_nt, gia, gia_nt)
	select so_lsx, ma_sp, ma_sp, ten_sp, ten_sp2, tien_dk, tien_dk_nt, tien_ps, tien_ps_nt, gt_ddck, gt_ddck_nt, gia_sx, gia_sx_nt, gia, gia_nt
	from #sanpham
	
	select 0 as tag, * into #kp from #nhom_yt
	update #kp set tag = '1' where stt is null
	
	select * into #sapxep from #kp order by so_lsx, ma_sp, stt, ma_vt
	update #sapxep set ma_sp = '' where stt is null
	select * from #TONG
	select * from #sapxep
	
		
End

--exec [COSXLSX-COCTGT_VT] 2012, 4, '', '', '1 = 1'

