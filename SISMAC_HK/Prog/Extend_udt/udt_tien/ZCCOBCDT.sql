IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOBCDT' AND type = 'P')
 DROP PROCEDURE [ZCCOBCDT]

GO

CREATE PROCEDURE [dbo].[ZCCOBCDT]
(
	@ngay_ct2 varchar(8),
	@ma_vv udt_para_ma_dm ,
	@Filter nvarchar(max) = ''
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	--
	select identity(int, 1, 1) as id, ma_vv
		into #dmvv
	from dmvv
	WHERE 1 = 0
	
	EXEC ('INSERT INTO #dmvv(ma_vv) SELECT ma_vv FROM v_dmvv where rtrim(ltrim(ISNULL(ma_vv, ''''))) like RTRIM(ltrim(isnull('''+@ma_vv+''', ''''))) + ''%'' AND ' + @filter + ' order by ma_vv')

	--
	select *
	into #ct70_tmp
	from ct70 
	where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%'
	
	select *
	into #ct00_tmp
	from ct00 
	where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%'

	--select * from dmtd4
	select identity(int, 1, 1) as id, *, (sl_td1 * 0) as sl_tt, (tien * 0) as ps_tt, (tien_nt * 0) as ps_tt_nt, (sl_td1 * 0) as sl_cl, (tien * 0) as ps_cl, (tien_nt * 0) as ps_cl_nt
	into #dmtd_tmp
	from dmtd4
	where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(isnull(@ma_vv, '')))
	
	declare @i int, @count int, @ma_td udt_ma_td, @kieu_ct char(1), @sl_xuat udt_so_luong, @ps_no1 udt_tien, @ps_no2 udt_tien, @ps_co2 udt_tien, @ps_no_nt1 udt_tien_nt, @ps_no_nt2 udt_tien_nt, @ps_co_nt2 udt_tien_nt
	Set @i = 1
	Set @count = 0
	select @count = count(*) from #dmtd_tmp
	
	While(@i <= @count)
	Begin
		set @sl_xuat = 0
		set @ps_no1 = 0
		set @ps_no2 = 0
		set @ps_co2 = 0
		set @ps_no_nt1 = 0
		set @ps_no_nt2 = 0
		set @ps_co_nt2 = 0
		
		select @kieu_ct = kieu_ct, @ma_td = ma_td4 from #dmtd_tmp where id = @i

		select top 1 *
		into #zcdmdt_tmp
		from zcdmdt
		where rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td, ''))) and
			  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%' and
			  ngay1 <= @ngay_ct2
		order by ngay1 desc
		if exists (select * from #zcdmdt_tmp)
		Begin
			delete from #dmtd_tmp where id = @i
			insert into #dmtd_tmp(ma_td4,  ma_nt,  ghi_chu, ma_vv, ma_td1, ma_td2, ma_td3, ngay_td1, ngay_td2, ngay_td3, sl_td1, sl_td2, sl_td3, gc_td1, gc_td2, gc_td3, du_kh_yn, sl_td2_nt, sl_td3_nt, ngay1, kieu_ct)
			select ma_td4,  ma_nt,  ghi_chu, ma_vv, ma_td1, ma_td2, ma_td3, ngay_td1, ngay_td2, ngay_td3, sl_td1, sl_td2, sl_td3, gc_td1, gc_td2, gc_td3, du_kh_yn, sl_td2_nt, sl_td3_nt, ngay1, @kieu_ct
			from #zcdmdt_tmp
		end
		
		print 'aaaaaaaaa'
		
		select * into #tong_ps from (
		select ma_dvcs, ma_td4,-- max(ngay_ct) ngay_ct, max(ma_bpht) ma_bpht, max(ma_px) ma_px, max(ma_vt) ma_vt, max(tk_vt) tk_vt, max(ma_nx) ma_nx, max(ma_td) ma_td,
			sum(isnull(sl_xuat, 0)) sl_xuat, sum(isnull(tien_xuat, 0)) ps_no, sum(tien_nt_x) as ps_no_nt
		from #ct70_tmp
		where ngay_ct <= @ngay_ct2 and nxt = 2 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%'
		group by ma_dvcs, ma_td4
			UNION ALL
		select ma_dvcs, ma_td4,-- max(ngay_ct) ngay_ct, max(ma_bpht) ma_bpht, max(ma_px) ma_px, max(ma_vt) ma_vt, max(tk_vt) tk_vt, max(ma_nx) ma_nx, max(ma_td) ma_td,
			-sum(isnull(sl_nhap, 0)) sl_nhap, -sum(isnull(tien_nhap, 0)) ps_no, -sum(tien_nt_n) as ps_no_nt
		from #ct70_tmp
		where ngay_ct <= @ngay_ct2 and nxt = 1 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%' AND ma_ct = 'PND'
		group by ma_dvcs, ma_td4) as tmp
		print 'aaaaaaaaa'
		
		select @sl_xuat = sum(isnull(sl_xuat, 0)), @ps_no1 = sum(isnull(ps_no, 0)), @ps_no_nt1 = sum(isnull(ps_no_nt, 0)) from #tong_ps
		---
		select ma_dvcs, ma_td4, tk, tk_du,
				sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_no_nt, 0)) as ps_no_nt,
				sum(isnull(ps_co, 0)) as ps_co, sum(isnull(ps_co_nt, 0)) as ps_co_nt
		into #tong_ps_khac
		from #ct00_tmp
		where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%'
		group by ma_dvcs, tk, tk_du, ma_td4
		select @ps_no2 = sum(isnull(ps_no, 0)), @ps_no_nt2 = sum(isnull(ps_no_nt, 0)),
			   @ps_co2 = sum(isnull(ps_co, 0)), @ps_co_nt2 = sum(isnull(ps_co_nt, 0))
		from #tong_ps_khac
		
		
		if(@kieu_ct = '1')
		Begin
			update #dmtd_tmp
			set sl_tt = isnull(@sl_xuat, 0) + isnull(sl_th, 0),
				ps_tt = isnull(@ps_no1, 0) + isnull(tien, 0),
				ps_tt_nt = isnull(@ps_no_nt1, 0) + isnull(tien_nt, 0)
			Where 	rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td, ''))) and
			  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%' 
		End
		else
		Begin
			update #dmtd_tmp
			set ps_tt = isnull(@ps_no2, 0) + isnull(tien, 0),
				ps_tt_nt = isnull(@ps_no_nt2, 0) + isnull(tien_nt, 0)
			Where 	rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td, ''))) and
			  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv, ''))) + '%' 
		End
		
		drop table #zcdmdt_tmp
		drop table #tong_ps
		drop table #tong_ps_khac
		Set @i = @i + 1
	End
		
	--------Tính lại số liệu các dòng có công thức
	--1. lấy các dòng có công thức
	alter table #dmtd_tmp drop column id
	update #dmtd_tmp
	set cach_tinh = rtrim(ltrim(cong_thuc)) 
	where rtrim(ltrim(isnull(cong_thuc, ''))) <> '' and rtrim(ltrim(isnull(ma_vv, ''))) like @ma_vv + '%'

	select IDENTITY(int, 1, 1) as id, * 
	into #cong_thuc 
	from #dmtd_tmp 
	where rtrim(ltrim(isnull(cong_thuc, ''))) <> '' and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
	order by ma_td4

	declare @ma_td_info udt_ma_td, @cong_thuc udt_cong_thuc, @ma_td_dau udt_ma_td, @ma_td_cuoi udt_ma_td
	declare @t_sl_td3 udt_so_luong, @t_ps_tt udt_tien, @t_sl_tt udt_so_luong, @t_ps_tt_nt udt_tien_nt
	set @count = 0
	set @i = 1
	
	select @count = count(*) from #cong_thuc

	select ma_td4, cong_thuc into #cong_thuc_sai from #dmtd_tmp where 1 = 0
	
	while(@i <= @count)
	Begin
		select @ma_td_info = ma_td4, @cong_thuc = replace(cong_thuc, ' ', '') 
		from #cong_thuc 
		where id = @i
		order by ma_td4
		--1. Nếu công thức có dấu cộng (+)
		if(CHARINDEX('+', @cong_thuc, 1) > 0)
		Begin
			select * into #Items_cong_thuc  from dbo.SPLIT(@cong_thuc, '+')
		--Kiểm tra các thành phần của công thức có trong dmtd không
			select items, @cong_thuc as cong_thuc into #cong_thuc_sai_tmp from #Items_cong_thuc where rtrim(ltrim(items)) not in (select rtrim(ltrim(ma_td4)) from #dmtd_tmp where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
			if (exists(select * from #cong_thuc_sai_tmp))
			Begin
				insert into #cong_thuc_sai(ma_td4, cong_thuc) select @ma_td_info, @cong_thuc
			End
			else
			Begin
				select @t_sl_td3 = sum(sl_td3) , @t_ps_tt = sum(ps_tt) , @t_ps_tt_nt = sum(ps_tt_nt) 
				from #dmtd_tmp
				where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)) and rtrim(ltrim(ma_td4)) in (select rtrim(ltrim(items)) from #Items_cong_thuc)
				
				update #dmtd_tmp
				set sl_td3 = @t_sl_td3, ps_tt = @t_ps_tt, ps_tt_nt = @t_ps_tt_nt
				where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_info)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
			End
		
			drop table #Items_cong_thuc
			drop table #cong_thuc_sai_tmp
		End
		
		--1. Nếu công thức có dấu 2 chấm (:)
		if(CHARINDEX(':', @cong_thuc, 1) > 0)
		Begin
			select identity(int, 1, 1) as dau_cuoi, * into #Items_cong_thuc_2  from dbo.SPLIT(@cong_thuc, ':')
			if exists(select count(*) from #Items_cong_thuc_2 having count(*) = 2)
			Begin
		--Kiểm tra các thành phần của công thức có trong dmtd không
				select @ma_td_dau = items from #Items_cong_thuc_2 where dau_cuoi = 1
				select @ma_td_cuoi = items from #Items_cong_thuc_2 where dau_cuoi = 2
				if (not exists(select * from #dmtd_tmp where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_dau)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
					or
					not exists(select * from #dmtd_tmp where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_cuoi)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
					)
				Begin
					insert into #cong_thuc_sai(ma_td4, cong_thuc) select @ma_td_info, @cong_thuc
				End
				else
				Begin
					select @t_sl_td3 = sum(sl_td3) , @t_ps_tt = sum(ps_tt) , @t_ps_tt_nt = sum(ps_tt_nt) 
					from #dmtd_tmp
					where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)) and rtrim(ltrim(@ma_td_dau)) <= rtrim(ltrim(ma_td4)) and rtrim(ltrim(ma_td4)) <= rtrim(ltrim(@ma_td_cuoi))
					
					update #dmtd_tmp
					set sl_td3 = @t_sl_td3, ps_tt = @t_ps_tt, ps_tt_nt = @t_ps_tt_nt
					where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_info)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
				End
		
			End

			drop table #Items_cong_thuc_2
			
		End
		set @i = @i + 1
	End
	update #dmtd_tmp
	set sl_cl = isnull(sl_td1, 0) - isnull(sl_tt, 0),
		ps_cl = isnull(sl_td3, 0) - isnull(ps_tt, 0),
		ps_cl_nt = isnull(sl_td3_nt, 0) - isnull(ps_tt_nt, 0)
	
	update a
	set a.ten_td = b.ten_td,
		a.ten_td2 = b.ten_td2,
		a.ma_tra_cuu = b.ma_tra_cuu
	from #dmtd_tmp as a, dmtd4 as b
	where a.ma_td4 = b.ma_td4 and a.ma_vv = b.ma_vv
	
	DELETE a
		FROM #dmtd_tmp a 
		WHERE EXISTS(SELECT 1 FROM dmvv b WHERE a.ma_vv = b.ma_vv)
		
	--select * from #dmtd_tmp order by ma_td
	select  case when isnull(cong_thuc, '') = '' then 0 else 1 end as ftags, * , 
		cast(isnull(ma_tra_cuu, '0') as int) as stt
	from #dmtd_tmp order by cast(ma_tra_cuu as int)
	
	--select *  from #Output
	--select ma_td, cong_thuc as cong_thuc_sai from #cong_thuc_sai
End



--exec [ZCCOBCDT] '20130131','THANH01' ,' and 1=1 and ma_dvcs Like ''THANH01%'''





