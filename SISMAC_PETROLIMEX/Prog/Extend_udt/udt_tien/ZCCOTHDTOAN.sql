IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ZCCOTHDTOAN' AND type = 'P')
 DROP PROCEDURE [ZCCOTHDTOAN]

GO





--exec [ZCCOTHDTOAN] '20140101','20140131','%','%'
CREATE PROCEDURE [dbo].[ZCCOTHDTOAN]
(
	@ngay_ct2 varchar(8),
	@ma_vv udt_ma_vv ,
	@Ma_dvcs udt_ma_dvcs ,
	@filter nvarchar(4000) = '1=1'
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Lay thong tin so le
	DECLARE @Round_gia INT, @Round_gia_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_Round_gia'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_Round_gia_NT'

	--
	select identity(int, 1, 1) as id, ma_vv
		into #dmvv
	from dmvv
	WHERE 1 = 0
	
	EXEC ('INSERT INTO #dmvv(ma_vv) SELECT ma_vv FROM v_dmvv where rtrim(ltrim(ISNULL(ma_vv, ''''))) like RTRIM(ltrim(isnull('''+@ma_vv+''', ''''))) + ''%'' AND ' + @filter + ' order by ma_vv')

	select identity(int, 1, 1) as id, *, (sl_td1 * 0) as sl_tt, (tien * 0) as ps_tt, (tien_nt * 0) as ps_tt_nt, (sl_td1 * 0) as sl_cl, (tien * 0) as ps_cl,  (tien_nt * 0) as ps_cl_nt
	into #dmtdTmp_vv0
	from dmtd4
	where 1 = 0
	
	select identity(int, 1, 1) as id, *, (tien * 0) as tien_dt, (tien_nt * 0) as tien_dt_nt, (sl_td1 * 0) as sl_tt, (tien * 0) as ps_tt, (tien_nt * 0) as ps_tt_nt, (sl_td1 * 0) as sl_cl, (tien * 0) as ps_cl, (tien_nt * 0) as ps_cl_nt, CHAR(1) as bold
	into #dmtdTmp0
	from dmtd4
	where 1 = 0
	
	declare @i int, @count int, @ma_vv_info udt_ma_vv
	declare @j int, @count_j int, @ma_td_info udt_ma_td
	declare @ma_td udt_ma_td, @kieu_ct char(1), @sl_xuat udt_so_luong, @ps_no1 udt_tien, @ps_no2 udt_tien, @ps_co2 udt_tien, @ps_no_nt1 udt_tien_nt, @ps_no_nt2 udt_tien_nt, @ps_co_nt2 udt_tien_nt
	Set @i = 1
	Set @count = 0
	select @count = count(*) from #dmvv
	
	While(@i <= @count)
	Begin
	
		set @sl_xuat = 0
		set @ps_no1 = 0
		set @ps_no2 = 0
		set @ps_co2 = 0
		set @ps_no_nt1 = 0
		set @ps_no_nt2 = 0
		set @ps_co_nt2 = 0
		
		select @ma_vv_info = ma_vv from #dmvv where id = @i
		
		select *
		into #ct70_tmp
		from ct70
		where ngay_ct <= @ngay_ct2 and ma_vv like rtrim(ltrim(@ma_vv_info)) + '%' and rtrim(ltrim(ma_dvcs)) like rtrim(ltrim(@ma_dvcs)) + '%'
		
		select *
		into #ct00_tmp
		from ct00
		where ngay_ct <= @ngay_ct2 and ma_vv like rtrim(ltrim(@ma_vv_info)) + '%' and rtrim(ltrim(ma_dvcs)) like rtrim(ltrim(@ma_dvcs)) + '%'
		
		select identity(int, 1, 1) as id_j, * , (sl_td1 * 0) as sl_tt, (tien * 0) as ps_tt, (tien_nt * 0) as ps_tt_nt, (sl_td1 * 0) as sl_cl, (tien * 0) as ps_cl, (tien_nt * 0) as ps_cl_nt
		into #dmtdTmp
		from dmtd4
		where rtrim(ltrim(isnull(ma_vv,''))) = rtrim(ltrim(@ma_vv_info)) and rtrim(ltrim(isnull(ma_dvcs,''))) like rtrim(ltrim(@ma_dvcs)) + '%'
		order by ma_td4	

	
		--#BRW#
		--SELECT '#ct00_tmp' as '#ct00_tmp', ma_vv, ma_td4, * FROM #ct00_tmp
		--SELECT '#ct70_tmp' as '#ct70_tmp', ma_vv, ma_td4, * FROM #ct70_tmp
		--SELECT '#dmtdTmp' as '#ct00_tmp',@ma_vv_info as ma_vv_info, * FROM #dmtdTmp
		
		
		set @j = 1
		set @count_j = 0
		
		select @count_j = count(*) from #dmtdTmp
		while @j <= @count_j
		Begin
			
			select @ma_td_info = ma_td4, @kieu_ct = kieu_ct from #dmtdTmp where id_j = @j

			select top 1 *
			into #zcdmdt_tmp
			from zcdmdt
			where rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td_info, ''))) and
				  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%' and
				  ngay1 <= @ngay_ct2
			order by ngay1 desc
			if exists (select * from #zcdmdt_tmp)
			Begin
			
				update a
				set a.Sl_td1 = b.Sl_td1, a.Sl_td2 = b.Sl_td2, a.Sl_td3 = b.Sl_td3, a.Sl_td2_nt = b.Sl_td2_nt, a.Sl_td3_nt = b.Sl_td3_nt
				from #dmtdTmp as a, #zcdmdt_tmp as b
				where a.id_j = @j
				
			end
			
			
			select * into #tong_ps from (
			select ma_dvcs, ma_td4,-- max(ngay_ct) ngay_ct, max(ma_bpht) ma_bpht, max(ma_px) ma_px, max(ma_vt) ma_vt, max(tk_vt) tk_vt, max(ma_nx) ma_nx, max(ma_td) ma_td,
				sum(isnull(sl_xuat, 0)) sl_xuat, sum(isnull(tien_xuat, 0)) ps_no, sum(tien_nt_x) as ps_no_nt
			from #ct70_tmp
			where ngay_ct <= @ngay_ct2 and nxt = 2 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td_info, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%'
			group by ma_dvcs, ma_td4
				UNION ALL
			select ma_dvcs, ma_td4,-- max(ngay_ct) ngay_ct, max(ma_bpht) ma_bpht, max(ma_px) ma_px, max(ma_vt) ma_vt, max(tk_vt) tk_vt, max(ma_nx) ma_nx, max(ma_td) ma_td,
				-sum(isnull(sl_nhap, 0)) sl_nhap, -sum(isnull(tien_nhap, 0)) ps_no, -sum(tien_nt_n) as ps_no_nt
			from #ct70_tmp
			where ngay_ct <= @ngay_ct2 and nxt = 1 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td_info, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%' AND ma_ct = 'PND'
			group by ma_dvcs, ma_td4) as tmp
			
			
			select @sl_xuat = sum(isnull(sl_xuat, 0)), @ps_no1 = sum(isnull(ps_no, 0)), @ps_no_nt1 = sum(isnull(ps_no_nt, 0)) from #tong_ps
			---
			select ma_dvcs, ma_td4, tk, tk_du,
					sum(isnull(ps_no, 0)) as ps_no, sum(isnull(ps_no_nt, 0)) as ps_no_nt,
					sum(isnull(ps_co, 0)) as ps_co, sum(isnull(ps_co_nt, 0)) as ps_co_nt
			into #tong_ps_khac
			from #ct00_tmp
			where ngay_ct <= @ngay_ct2 and rtrim(ltrim(isnull(ma_td4, ''))) like rtrim(ltrim(isnull(@ma_td_info, ''))) + '%' and rtrim(ltrim(isnull(ma_vv, ''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%'
			group by ma_dvcs, tk, tk_du, ma_td4
			
			select @ps_no2 = sum(isnull(ps_no, 0)), @ps_no_nt2 = sum(isnull(ps_no_nt, 0)),
				   @ps_co2 = sum(isnull(ps_co, 0)), @ps_co_nt2 = sum(isnull(ps_co_nt, 0))
			from #tong_ps_khac
			
			
			if(@kieu_ct = '1')
			Begin
				update #dmtdTmp
				set sl_tt = isnull(@sl_xuat, 0) + isnull(sl_th, 0),
					ps_tt = isnull(@ps_no1, 0) + isnull(tien, 0),
					ps_tt_nt = isnull(@ps_no_nt1, 0) + isnull(tien_nt, 0)
				Where 	rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td_info, ''))) and
				  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%' 
			End
			else
			Begin
				update #dmtdTmp
				set ps_tt = isnull(@ps_no2, 0) + isnull(tien, 0),
					ps_tt_nt = isnull(@ps_no_nt2, 0) + isnull(tien_nt, 0)
				Where 	rtrim(ltrim(isnull(ma_td4,''))) = rtrim(ltrim(isnull(@ma_td_info, ''))) and
				  rtrim(ltrim(isnull(ma_vv,''))) like rtrim(ltrim(isnull(@ma_vv_info, ''))) + '%' 
			End
		----#BRW#
		--SELECT '#tong_ps' as '#tong_ps', @ma_vv_info as ma_vv, ma_td4, * FROM #tong_ps
		--SELECT '#tong_ps_khac' as '#tong_ps_khac', @ma_vv_info as ma_vv, ma_td4, * FROM #tong_ps_khac
		--	SELECT '#dmtdTmp' as '#dmtdTmp', @ma_vv_info as ma_vv, ma_td4, * FROM #dmtdTmp
	
	
			drop table #zcdmdt_tmp
			drop table #tong_ps
			drop table #tong_ps_khac
			set @j = @j + 1
		End

--------không phải tính lại số liệu các dòng có công thức (phần này chỉ tính lại khi xem chi tiêt)
	
		--update #dmtdTmp
		--set sl_cl = isnull(sl_td1, 0) - isnull(sl_tt, 0),
		--	ps_cl = isnull(sl_td3, 0) - isnull(ps_tt, 0),
		--	ps_cl_nt = isnull(sl_td3_nt, 0) - isnull(ps_tt_nt, 0)
	
		update #dmtdTmp
		set sl_cl = isnull(sl_tt, 0) - isnull(sl_td1, 0),
			ps_cl = isnull(ps_tt, 0) - isnull(sl_td3, 0),
			ps_cl_nt = isnull(ps_tt_nt, 0) - isnull(sl_td3_nt, 0)

	
		--select * from #dmtdTmp
		insert into #dmtdTmp0(ma_vv, ma_td4, sl_td1, sl_td2, sl_td3, sl_td3_nt, thue, thue_nt, 
			sl_tt, ps_tt, ps_tt_nt,sl_cl, ps_cl, ps_cl_nt, tien_dt, tien_dt_nt,
			ten_td, ten_td2, dvt,ma_dt_me)
		select @ma_vv_info, ma_td4, SUM(isnull(sl_td1, 0)), SUM(isnull(sl_td2, 0)), SUM(isnull(sl_td3, 0)), SUM(isnull(sl_td3_nt, 0)), 
		SUM(isnull(thue, 0)), SUM(isnull(thue_nt, 0)), 
		SUM(isnull(sl_tt, 0)), SUM(isnull(ps_tt, 0)), SUM(isnull(ps_tt_nt, 0)), 
		SUM(isnull(sl_cl, 0)), SUM(isnull(ps_cl, 0)), SUM(isnull(ps_cl_nt, 0)), SUM(isnull(sl_td3, 0)) + SUM(isnull(thue, 0)),
		 SUM(isnull(sl_td3_nt, 0)) + SUM(isnull(thue_nt, 0)),
			ten_td, ten_td2, dvt,ma_dt_me
		from #dmtdTmp
		where ISNULL(cong_thuc, '') = ''
		GROUP BY ma_td4,ten_td, ten_td2, dvt,ma_dt_me
		
		
		drop table #ct70_tmp
		drop table #ct00_tmp
		drop table #dmtdTmp
		
		set @i = @i + 1
	End	
	
	----#BRW#
	--SELECT '#dmtdTmp0' as '#dmtdTmp0', * FROM #dmtdTmp0

	
	select CAST(1 as INT) as tag, ROW_NUMBER()OVER(PARTITION BY a.ma_vv order by a.ma_vv, a.ma_td4) as stt, 
		a.sl_td1,  a.sl_td2, a.sl_td2_nt, a.sl_td3, a.sl_td3_nt, a.thue, a.thue_nt, a.tien_dt, a.tien_dt_nt, 
		a.sl_tt, a.ps_tt, a.ps_tt_nt, a.sl_cl, a.ps_cl, a.ps_cl_nt, a.ma_vv, b.ten_vv, b.ten_vv2, b.ma_vv_me, b.bac_vv,
		CASE WHEN a.sl_tt = 0 THEN 0 ELSE ROUND(a.ps_tt/a.sl_tt, @Round_gia) END as gia_tt,
		CASE WHEN a.sl_tt = 0 THEN 0 ELSE ROUND(a.ps_tt_nt/a.sl_tt, @Round_gia_nt) END as gia_tt_nt,
		CASE WHEN a.sl_cl = 0 THEN 0 ELSE ROUND(a.ps_cl/a.sl_cl, @Round_gia) END as gia_cl,
		CASE WHEN a.sl_cl = 0 THEN 0 ELSE ROUND(a.ps_cl_nt/a.sl_cl, @Round_gia_nt) END as gia_cl_nt,
		a.dvt, a.ma_td4, a.ten_td, a.ten_td2, a.ma_dt_me, 
		a.ma_td4 as ma_vv_td, a.ten_td as ten_vv_td, a.ten_td2 as ten_vv_td2
	into #Output
	from #dmtdTmp0 as a left join dmvv as b ON a.ma_vv = b.ma_vv
	where ISNULL(a.sl_td3, 0) + ISNULL(a.thue, 0) + ISNULL(a.ps_tt, 0) + ISNULL(a.ps_cl, 0) <> 0
	order by ma_vv, ma_td4
	
	select ma_vv, SUM(isnull(sl_td1, 0)) as sl_td1, SUM(isnull(sl_td2, 0)) as sl_td2, 
		SUM(isnull(sl_td3, 0)) as sl_td3, SUM(isnull(sl_td3_nt, 0)) as sl_td3_nt, 
		SUM(isnull(thue, 0)) as thue, SUM(isnull(thue_nt, 0)) as thue_nt, 
		SUM(isnull(sl_tt, 0)) as sl_tt, SUM(isnull(ps_tt, 0)) as ps_tt, SUM(isnull(ps_tt_nt, 0)) as ps_tt_nt, 
		SUM(isnull(sl_cl, 0)) as sl_cl, SUM(isnull(ps_cl, 0)) as ps_cl, SUM(isnull(ps_cl_nt, 0)) as ps_cl_nt, 
		SUM(isnull(sl_td3, 0)) + SUM(isnull(thue, 0)) as tien_dt, SUM(isnull(sl_td3_nt, 0)) + SUM(isnull(thue_nt, 0)) as tien_dt_nt,
			ten_vv, ten_vv2
	INTO #SumGroup
	from #Output
	GROUP BY ma_vv,ten_vv, ten_vv2

	insert into #Output(tag, ma_vv, ma_td4, sl_td1, sl_td2, sl_td3, sl_td3_nt, thue, thue_nt, 
			sl_tt, ps_tt, ps_tt_nt, sl_cl, ps_cl, ps_cl_nt, tien_dt, tien_dt_nt,
			ten_vv, ten_vv2,
			ma_vv_td, ten_vv_td, ten_vv_td2)
	select 0 as tag, ma_vv, '' as ma_td4, sl_td1, sl_td2, sl_td3, sl_td3_nt, thue, thue_nt, 
		sl_tt, ps_tt, ps_tt_nt, sl_cl, ps_cl, ps_cl_nt, tien_dt, tien_dt_nt,
			ten_vv, ten_vv2,
			ma_vv, ten_vv, ten_vv2
	from #SumGroup

	select * from #Output order by ma_vv, tag, ma_td4
	

End
--exec [ZCCOTHDTOAN] '20110101','20131231','' ,'cty',' 1=1 and ( nh_vv1 like N''%N01%'') AND( nh_vv2 like N''%N0%'') AND( nh_vv3 like N''%N0%'')'

