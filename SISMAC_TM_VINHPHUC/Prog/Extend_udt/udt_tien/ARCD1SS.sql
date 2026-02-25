IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARCD1SS' AND type = 'P')
 DROP PROCEDURE [ARCD1SS]

GO
 CREATE PROCEDURE [dbo].[ARCD1SS]
	@ngay_ct11 varchar(8),
	@ngay_ct12 varchar(8),
	@ngay_ct21 varchar(8),
	@ngay_ct22 varchar(8),
	@condition as nvarchar(max)
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	declare @ngay_ct3 udt_ngay_ct,@ngay_ct4 udt_ngay_ct,@Key nvarchar(max),@cmd nvarchar(max),@StrNgay1 nvarchar(50),@StrNgay2 nvarchar(50)

	select 	(Select Top 1 udt_ma_kh From udt ) as ma_kh,
			
			(Select Top 1 udt_tien From udt ) as ps_no1,
			(Select Top 1 udt_tien_nt From udt ) as ps_no_nt1,
			(Select Top 1 udt_tien From udt ) as ps_co1,
			(Select Top 1 udt_tien_nt From udt ) as ps_co_nt1,
			
			(Select Top 1 udt_tien From udt ) as ps_no2,
			(Select Top 1 udt_tien_nt From udt ) as ps_no_nt2,
			(Select Top 1 udt_tien From udt ) as ps_co2,
			(Select Top 1 udt_tien_nt From udt ) as ps_co_nt2
	into #Output_tmp
	where 1 = 0
	
	-- lấy nhóm ngày thứ 1
	select ma_kh into #tKpTmp1 from v_ct00 where 1 = 0
	set @cmd = 'select ma_kh,
						sum(isnull(ps_no, 0)) as ps_no1,
						sum(isnull(ps_no_nt, 0)) as ps_no_nt1,
						sum(isnull(ps_co, 0)) as ps_co1,
						sum(isnull(ps_co_nt, 0)) as ps_co_nt1
				into #tKpTmp1_1
				from v_ct00
				where isnull(ma_kh,'''') <> '''' and ngay_ct between ''' + @ngay_ct11 + ''' and ''' + @ngay_ct12 + ''' and '  +  @condition + '
				group by ma_kh;
				exec CopyColumnFromTable ''#tKpTmp1_1'', ''#tKpTmp1'' ;drop table #tKpTmp1_1;'

	print @cmd
	Exec sp_executesql @cmd
	
	insert into #Output_tmp(ma_kh, ps_no1, ps_no_nt1, ps_co1, ps_co_nt1, ps_no2, ps_no_nt2, ps_co2, ps_co_nt2)
	select ma_kh, ps_no1, ps_no_nt1, ps_co1, ps_co_nt1, 0     , 0        , 0     , 0 
	from #tKpTmp1
					 
	-- lấy  nhóm ngày thứ 2
	select ma_kh into #tKpTmp2 from v_ct00 where 1 = 0
	set @cmd = 'select ma_kh,
						sum(isnull(ps_no, 0)) as ps_no2,
						sum(isnull(ps_no_nt, 0)) as ps_no_nt2,
						sum(isnull(ps_co, 0)) as ps_co2,
						sum(isnull(ps_co_nt, 0)) as ps_co_nt2
				into #tKpTmp1_1
				from v_ct00
				where isnull(ma_kh,'''') <> '''' and ngay_ct between ''' + @ngay_ct21 + ''' and ''' + @ngay_ct22 + ''' and '  +  @condition + '
				group by ma_kh;
				exec CopyColumnFromTable ''#tKpTmp1_1'', ''#tKpTmp2'' ;drop table #tKpTmp1_1;'

	print @cmd
	Exec sp_executesql @cmd
	
	insert into #Output_tmp(ma_kh, ps_no1, ps_no_nt1, ps_co1, ps_co_nt1, ps_no2, ps_no_nt2, ps_co2, ps_co_nt2)
	select ma_kh, 0     , 0        , 0     , 0        , ps_no2, ps_no_nt2, ps_co2, ps_co_nt2 
	from #tKpTmp2

	--
	select identity(int, 1, 1) as stt, ma_kh, sum(isnull(ps_no1, 0)) as ps_no1, sum(isnull(ps_no_nt1, 0)) as ps_no_nt1,
				  sum(isnull(ps_co1, 0)) as ps_co1, sum(isnull(ps_co_nt1, 0)) as ps_co_nt1,
				  sum(isnull(ps_no2, 0)) as ps_no2, sum(isnull(ps_no_nt2, 0)) as ps_no_nt2,
				  sum(isnull(ps_co2, 0)) as ps_co2, sum(isnull(ps_co_nt2, 0)) as ps_co_nt2,
				  (Select Top 1 udt_tien From udt ) as t_ps_no,
				  (Select Top 1 udt_tien_nt From udt) as t_ps_no_nt,
				  (Select Top 1 udt_tien From udt ) as t_ps_co,
				  (Select Top 1 udt_tien_nt From udt ) as t_ps_co_nt,
					(Select Top 1 udt_tien From udt ) as cl_no,
					(Select Top 1 udt_tien_nt From udt ) as cl_no_nt,
					(Select Top 1 udt_tien From udt ) as cl_co,
					(Select Top 1 udt_tien_nt From udt ) as cl_co_nt,
					(Select Top 1 udt_he_so_vt From udt ) as tl_no,
					(Select Top 1 udt_he_so_vt From udt ) as tl_no_nt,
					(Select Top 1 udt_he_so_vt From udt ) as tl_co,
					(Select Top 1 udt_he_so_vt From udt ) as tl_co_nt
	into #Output
	from #Output_tmp
	group by ma_kh
	order by ma_kh
	
	
	update #Output
	set	t_ps_no = ps_no1 + ps_no2,
		t_ps_no_nt = ps_no_nt1 + ps_no_nt2,
		t_ps_co = ps_co1 + ps_co2,
		t_ps_co_nt = ps_co_nt1 + ps_co_nt2,
		cl_no = ps_no2 - ps_no1,
		cl_no_nt = ps_no_nt2 - ps_no_nt1,
		cl_co = ps_co2 - ps_co1,
		cl_co_nt = ps_co_nt2 - ps_co_nt1,
		tl_no = CASE WHEN ps_no1 = 0 THEN 0 ELSE ROUND(ps_no2/ps_no1 * 100, 2) END,
		tl_no_nt = CASE WHEN ps_no_nt1 = 0 THEN 0 ELSE ROUND(ps_no_nt2/ps_no_nt1 * 100, 2) END,
		tl_co = CASE WHEN ps_co1 = 0 THEN 0 ELSE ROUND(ps_co2/ps_co1 * 100, 2) END,
		tl_co_nt = CASE WHEN ps_co_nt1 = 0 THEN 0 ELSE ROUND(ps_co_nt2/ps_co_nt1 * 100, 2) END

		
	select a.*, b.ten_kh, b.ten_kh2, b.nh_kh1, b.nh_kh2, b.nh_kh3 
	from #Output a LEFT JOIN dmkh b ON a.ma_kh = b.ma_kh
		
	
END
----exec [ARCD1SS] '', '20120630', '20120101', '20120731', ' 1=1 '

