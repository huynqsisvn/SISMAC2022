IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COCTGT_VT' AND type = 'P')
 DROP PROCEDURE [COSXLT-COCTGT_VT]

GO
CREATE PROCEDURE [dbo].[COSXLT-COCTGT_VT]
(
	@Nam udt_nam,
	@thang numeric(2,0),
	@ma_px udt_ma_px,
	@ma_sp udt_ma_vt,	
	@filter nvarchar(max)
)

AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	declare @key nvarchar(max), @key_gtsp nvarchar(max), @key_gtsp0 nvarchar(max), 
	@max_time numeric(15,0), @count int, @i int, @value int, @Mapx udt_ma_px
	set @key = ''
	if(rtrim(@ma_px) <> '')	
		set @key = ' and rtrim(ma_px) = ''' + @ma_px + ''''
	if(rtrim(@ma_sp) <> '')
		set @key = @key +  ' and rtrim(ma_sp) = ''' + @ma_sp + ''''
		
	set @key_gtsp = '((nam * 12) + thang) = ((@nam * 12) + @thang) ' + @key
	set @key_gtsp0 = '((nam * 12) + thang) < ((@nam * 12) + @thang) ' + @key
	
	--Lay thoi gian gan nhat
	declare @cmd nvarchar(max) 
	select ma_px into #tTime from [cosxlt-cdvtsx] where 1 = 0
	set @cmd = 'select distinct (nam * 12 + thang) as max_time, ma_px
				into #tTime_tmp
				from [cosxlt-cdvtsx]
				where ' + @key_gtsp0 +
				' order by ma_px, max_time DESC ;
				exec CopyColumnFromTable ''#tTime_tmp'', ''#tTime'' ;drop table #tTime_tmp;'
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang
	delete from #tTime where isnull(ma_px,'') = ''	

	select identity(int,1,1) as id, * into #tTime1 from #tTime
	select @count = count(*) from #tTime1	
	select ma_px into #tTime2 from [cosxlt-cdvtsx] where 1 = 0
	
	if(@count > 0)
	Begin
			set @cmd = 'select max(max_time) as max_time, ma_px into #tTime2 from #tTime1 group by ma_px'
			set @cmd = @cmd + ';exec CopyColumnFromTable ''#tTime2'', ''#tTime'' ;drop table #tTime2;'
			exec sp_executesql @cmd
	End
	--Lay YTCP ky truoc
	
	select ma_px into #ytvt0 from [v_cosxlt-coctgt_vt] where 1 = 0
	set @cmd = 'select (rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp)) + rtrim(ltrim(ma_vt))) as rec_id,  ma_px, ma_sp, ma_vt, sum(tien_dd) as tien_dd, sum(tien_dd_nt) as tien_dd_nt
				into #ytvt0_tmp
				from [v_cosxlt-coctgt_vt]
				where  rtrim(ma_px) + cast((nam * 12 + thang) as char) in (select rtrim(ma_px) + cast(max_time as char) from #tTime)' + @key + '
				group by ma_px, ma_sp, ma_vt;
				exec CopyColumnFromTable ''#ytvt0_tmp'', ''#ytvt0'' ;drop table #ytvt0_tmp;'
	exec sp_executesql @cmd

	--select * from  [v_cosxlt-coctgt_vt] where nam = 2011 and thang = 1 and ma_px =  'PXANHBTN01'
	
	--Lay YTCP trong ky
	select ma_px into #ytvt from [v_cosxlt-coctgt_vt] where 1 = 0
	set @cmd = 'select (rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp)) + rtrim(ltrim(ma_vt))) as rec_id, ma_px, ma_sp, ten_sp, ten_sp2, ma_vt, ten_vt, ten_vt2, ddck_ck, sum(tien_dd) as tien_dd, sum(tien_dd_nt) as tien_dd_nt, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
	sum(tien) as tien, sum(tien_nt) as tien_nt,
	isnull((Select udt_so_luong From udt where 1=0),0) as sl_ck,
	isnull((Select udt_so_luong From udt where 1=0),0) as sl_nk,
	isnull((Select udt_tien From udt where 1=0),0) as gt_ddck,	
	isnull((Select udt_tien_nt From udt where 1=0),0) as gt_ddck_nt,
	isnull((Select udt_tien From udt where 1=0),0) as gia_sx,
	isnull((Select udt_tien_nt From udt where 1=0),0) as gia_sx_nt,
	isnull((Select udt_tien From udt where 1=0),0) as gia,
	isnull((Select udt_tien_nt From udt where 1=0),0) as gia_nt,
	isnull((Select udt_tien From udt where 1=0),0) as tien_dk,
	isnull((Select udt_tien_nt From udt where 1=0),0) as tien_dk_nt
	into #ytvt_tmp
	from [v_cosxlt-coctgt_vt]
	where ' + @key_gtsp + '
	group by ma_px, ma_sp,ten_sp, ten_sp2, ma_vt,ten_vt, ten_vt2, ddck_ck;
	exec CopyColumnFromTable ''#ytvt_tmp'', ''#ytvt'' ;drop table #ytvt_tmp;'
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang
	print @cmd






	-- lay do dang dau ky

	update a
	set a.tien_dk = isnull(b.tien_dd,0),
		a.tien_dk_nt = isnull(b.tien_dd_nt,0)
	from #ytvt as a , #ytvt0 as b
	where a.rec_id = b.rec_id
	
	
	--Lay san pham do dang trong ky
	select ma_px into #spdd_tk from [cosxlt-cdspdd] where 1 = 0
	set @cmd = 'select identity(int,1,1) as id,  *
			into #spdd_tk_tmp
			from [cosxlt-cdspdd]
			where ' + @key_gtsp + ';
			exec CopyColumnFromTable ''#spdd_tk_tmp'', ''#spdd_tk'' ;drop table #spdd_tk_tmp;'
			print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang

	update a
	set a.sl_ck = isnull(b.sl_qd, 0),
		a.sl_nk = isnull(b.sl_nk, 0)
	from #ytvt as a , #spdd_tk as b
	where rtrim(a.ma_px) = rtrim(b.ma_px) and rtrim(a.ma_sp) = rtrim(b.ma_sp)

	delete from #ytvt where (sl_ck + sl_nk) = 0
	
	
 

	
	update #ytvt set gt_ddck = isnull(tien_dd, 0), 
	                 gt_ddck_nt = isnull(tien_dd_nt, 0)
	update #ytvt set gia_sx = isnull(tien, 0),
	                 gia_sx_nt = isnull(tien_nt, 0)
	update #ytvt set gia = isnull(gia_sx/sl_nk, 0),
	                 gia_nt = isnull(gia_sx_nt/sl_nk,0) where sl_nk <> 0

 
	select identity(int,1,1) as id, null as stt, ma_px, ma_sp, ten_sp, ten_sp2, ma_vt, ten_vt, ten_vt2, sum(tien_dk) as tien_dk, sum(tien_dk_nt) as tien_dk_nt,
													sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
													sum(gt_ddck) as gt_ddck, sum(gt_ddck_nt) as gt_ddck_nt,
													sum(gia_sx) as gia_sx, sum(gia_sx_nt) as gia_sx_nt,
													sum(gia) as gia, sum(gia_nt) as gia_nt
												into #nhom_yt
												from #ytvt
												group by ma_px, ma_sp, ten_sp, ten_sp2, ma_vt, ten_vt, ten_vt2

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
	select ma_px, ma_sp, ten_sp, ten_sp2, sum(tien_dk) as tien_dk, sum(tien_dk_nt) as tien_dk_nt,
								sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt,
								sum(gt_ddck) as gt_ddck, sum(gt_ddck_nt) as gt_ddck_nt,
								sum(gia_sx) as gia_sx, sum(gia_sx_nt) as gia_sx_nt,
								sum(gia) as gia, sum(gia_nt) as gia_nt
							into #sanpham
							from #nhom_yt
							group by ma_px, ma_sp, ten_sp, ten_sp2
	
	select sum(ISNULL(tien_dk,0)) as t_tien_dk, sum(ISNULL(tien_dk_nt,0)) as t_tien_dk_nt,
			sum(ISNULL(tien_ps,0)) as t_tien_ps, sum(ISNULL(tien_ps_nt,0)) as t_tien_ps_nt,
			sum(ISNULL(gt_ddck,0)) as t_gt_ddck, sum(ISNULL(gt_ddck_nt,0)) as t_gt_ddck_nt,
			sum(ISNULL(gia_sx,0)) as t_gia_sx, sum(ISNULL(gia_sx_nt,0)) as t_gia_sx_nt,
			AVG(ISNULL(gia,0)) as t_gia, AVG(ISNULL(gia_nt,0)) as t_gia_nt
	INTO #TONG
	from #nhom_yt
	
	DECLARE @Round_gia INT, @Round_gia_nt INT
	SELECT @Round_gia = CAST(value as INT) FROM sysvar WHERE name = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(value as INT) FROM sysvar WHERE name = 'M_ROUND_GIA_NT'

	UPDATE #Tong SET t_gia = ROUND(t_gia, @Round_gia), t_gia_nt = ROUND(t_gia_nt, @Round_gia_nt)

	insert into #nhom_yt(ma_px, ma_sp, ma_vt, ten_vt, ten_vt2, tien_dk, tien_dk_nt, tien_ps, tien_ps_nt, gt_ddck, gt_ddck_nt, gia_sx, gia_sx_nt, gia, gia_nt)
	select ma_px, ma_sp, ma_sp, ten_sp, ten_sp2, tien_dk, tien_dk_nt, tien_ps, tien_ps_nt, gt_ddck, gt_ddck_nt, gia_sx, gia_sx_nt, gia, gia_nt
	from #sanpham
	
	select 0 as tag, * into #kp from #nhom_yt
	update #kp set tag = '1' where stt is null
	
	select * into #sapxep from #kp order by ma_px, ma_sp, stt, ma_vt
	update #sapxep set ma_sp = '' where stt is null
	select * from #TONG
	select * from #sapxep
	
		
End

--exec [COSXLT-COCTGT_VT] 2012, 1, '', '', '1 = 1'
--select * from [cosxlt-cdspdd] where ma_px = 'PXANHBTN01'
--stt:50:fl:h=Stt;ma_px:100:fl:h=Mã phân xưởng;ma_vt:100:fl:h=Mã vật tư;ten_vt:200:h=Tên vật tư;tien_dk:150:N0:h=Tiền dk;tien_ps:150:N0:h=Tiền ps;gt_ddck:150:N0:h= GT DDCK;gia_sx:150:N0:h=Giá sx;gia:150:N0:h=Giá
