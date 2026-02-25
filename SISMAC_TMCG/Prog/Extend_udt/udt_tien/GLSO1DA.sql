IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO1DA' AND type = 'P')
 DROP PROCEDURE [GLSO1DA]

GO
 CREATE PROCEDURE [dbo].[GLSO1DA]
(
	@CtTuNg udt_ngay_ct,
	@CtDenNg udt_ngay_ct,
	@Tk udt_para_ma_dm,
	@ma_dvcs udt_para_ma_dm
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SET @ma_dvcs = @ma_dvcs + '%';
	Declare @Ngay_dau_nam udt_ngay_ct,@M_NGAY_KY1 udt_ngay_ct
	
	SET @Ngay_dau_nam = [dbo].[GetStartDate](@CtTuNg)
	select @M_NGAY_KY1 = value from sysvar where name = 'M_NGAY_KY1'
	
-- Lấy số dư đầu kỳ
	select sum(isnull(du_no00, 0)) as _du_no00, sum(isnull(du_co00, 0)) as _du_co00,
		   sum(isnull(du_no_nt00, 0)) as _du_no_nt00, sum(isnull(du_co_nt00, 0)) as _du_co_nt00
	into #cdtk
	from cdtk
	where ma_dvcs LIKE @ma_dvcs and nam = year(@Ngay_dau_nam) and rtrim(ltrim(tk)) like rtrim(ltrim(@Tk)) + '%'

-- Tinh phat sinh den ngay @CtTuNg
	select sum(isnull(ps_no, 0)) as _ps_no, sum(isnull(ps_co, 0)) as _ps_co,
		   sum(isnull(ps_no_nt, 0)) as _ps_no_nt, sum(isnull(ps_co_nt, 0)) as _ps_co_nt
	into #ct00
	from ct00
	where ma_dvcs LIKE @ma_dvcs 
		  and (ngay_ct between @Ngay_dau_nam and (@CtTuNg - 1))
		  and ngay_ct >= @M_NGAY_KY1 and  rtrim(ltrim(tk)) like rtrim(ltrim(@Tk)) + '%'

-- So du dau
	select isnull(a._du_no00, 0) - isnull(a._du_co00, 0) + isnull(b._ps_no, 0) - isnull(b._ps_co, 0) as ndu_dau_ky,
		   isnull(a._du_no_nt00, 0) - isnull(a._du_co_nt00, 0) + isnull(b._ps_no_nt, 0) - isnull(b._ps_co_nt, 0) as ndu_dau_ky_nt		   
	into #dau_ky
	from #cdtk as a, #ct00 as b

-- Tao bang SumBrowse	
	select 0 as ftag, isnull((Select Top 1 dien_giai From ct70 where 1=0),'') as dien_giai_V,
		   isnull((Select Top 1 dien_giai From ct70 where 1=0),'') as dien_giai_E,
		   isnull((Select Top 1 ps_no From ct00 where 1=0),0) as ps_no,
		   isnull((Select Top 1 ps_co From ct00 where 1=0),0) as ps_co,
		   isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as ps_no_nt,
		   isnull((Select Top 1 ps_co_nt From ct00 where 1=0),0) as ps_co_nt
	into #SumBrowse
	where 1 = 0
	
	insert #SumBrowse(ftag,dien_giai_V, dien_giai_E, ps_no, ps_no_nt, ps_co, ps_co_nt)
	select 1,
			case when ndu_dau_ky = 0 then N'Số dư đầu kỳ:' else (case when ndu_dau_ky > 0 then N'Số dư nợ đầu kỳ:' else N'Số dư có đầu kỳ:' end) end,
			case when ndu_dau_ky = 0 then N'Opening balance:' else (case when ndu_dau_ky > 0 then N'Opening debit balance:' else N'Opening credit balance:' end) end,
			case when ndu_dau_ky > 0 then ndu_dau_ky else 0 end,
			case when ndu_dau_ky_nt > 0 then ndu_dau_ky_nt else 0 end,
			case when ndu_dau_ky < 0 then -ndu_dau_ky else 0 end,
			case when ndu_dau_ky_nt < 0 then -ndu_dau_ky_nt else 0 end
	from #dau_ky		

-- Tinh phat sinh trong ky
	
	select ROW_NUMBER() OVER(PARTITION BY ngay_ct , stt_ct_nkc , so_ct, ma_dvcs, stt_rec ORDER BY ngay_ct , stt_ct_nkc , so_ct, stt_rec,nh_dk, CASE WHEN ps_no > 0 THEN 0 ELSE 1 END) as rn, 
			ROW_NUMBER() OVER(ORDER BY ngay_ct , stt_ct_nkc , so_ct, ma_dvcs, stt_rec,nh_dk, CASE WHEN ps_no > 0 THEN 0 ELSE 1 END) as rn2,
			stt_rec, ma_ct0, stt_ct_nkc, ngay_ct, ngay_lct, ltrim(rtrim(so_ct)) as so_ct, ngay_lo, so_lo,
			ma_kh, ten_kh, ten_kh2, ma_vv, tk_du, ten_tk_du, ten_tk_du2, ps_no, ps_co,
			ma_nt, ty_gia, ps_no_nt, ps_co_nt, dien_giai, ong_ba, ma_ct,ma_qs, ma_dvcs,nh_dk,
			isnull((Select Top 1 ps_no From ct00 where 1=0),0) as so_ton,
		    isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as so_ton_nt
	into #tmp
	from v_GLSO1DA
	where ngay_ct between @CtTuNg and @CtDenNg and rtrim(ltrim(tk)) like rtrim(ltrim(@Tk)) + '%' and ma_dvcs LIKE @ma_dvcs;
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc,so_ct,ma_dvcs, stt_rec, nh_dk, CASE WHEN ps_no > 0 THEN 0 ELSE 1 END) as stt, *
		INTO #glnkcsc
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #glnkcsc
		SELECT * FROM #tmp2

-- Dua tong ps trong ky vào Sumbrowse	
	
	select N'Tổng phát sinh trong kỳ:' as dien_giai_V, N'Total arising amount:' as dien_giai_E, 
		isnull(sum(isnull(ps_no, 0)), 0) as ntk_ps_no, isnull(sum(isnull(ps_no_nt, 0)),0)as ntk_ps_no_nt,
		isnull(sum(isnull(ps_co, 0)), 0) as ntk_ps_co, isnull(sum(isnull(ps_co_nt, 0)), 0) as ntk_ps_co_nt
	into #trong_ky
	from #glnkcsc
	
	insert #SumBrowse(ftag, dien_giai_V, dien_giai_E, ps_no, ps_no_nt, ps_co, ps_co_nt)
	select 2, dien_giai_V, dien_giai_E, ntk_ps_no, ntk_ps_no_nt, ntk_ps_co, ntk_ps_co_nt
	from #trong_ky
	
-- Tinh so du cuoi ky

	select a.ndu_dau_ky + b.ntk_ps_no - b.ntk_ps_co as ndu_cuoi_ky,
			a.ndu_dau_ky_nt + b.ntk_ps_no_nt - b.ntk_ps_co_nt as ndu_cuoi_ky_nt
	into #cuoi_ky
	from #dau_ky as a, #trong_ky as b
	
	insert #SumBrowse(ftag, dien_giai_V, dien_giai_E, ps_no, ps_no_nt, ps_co, ps_co_nt)
	select 3,
			case when ndu_cuoi_ky = 0 then N'Số dư cuối kỳ:' else (case when ndu_cuoi_ky > 0 then N'Số dư nợ cuối kỳ:' else N'Số dư có cuối kỳ:' end) end,
			case when ndu_cuoi_ky = 0 then N'Closing balance:' else (case when ndu_cuoi_ky > 0 then N'Closing debit balance:' else N'Closing credit balance:' end) end,
			case when ndu_cuoi_ky > 0 then ndu_cuoi_ky else 0 end,
			case when ndu_cuoi_ky_nt > 0 then ndu_cuoi_ky_nt else 0 end,
			case when ndu_cuoi_ky < 0 then -ndu_cuoi_ky else 0 end,
			case when ndu_cuoi_ky_nt < 0 then -ndu_cuoi_ky_nt else 0 end
	from #cuoi_ky

-- Tính tồn cuối
	declare @ndu_dau_ky udt_tien, @ndu_dau_ky_nt udt_tien_nt
	select @ndu_dau_ky = ndu_dau_ky, @ndu_dau_ky_nt = ndu_dau_ky_nt
	from #dau_ky
	
	;WITH CTE
	as
	(
		SELECT ROW_NUMBER()OVER(ORDER BY ngay_ct , stt_ct_nkc , so_ct, ma_dvcs, stt_rec,nh_dk, rn) as row_num 
		FROM #glnkcsc 
	)

	UPDATE a 
	SET @ndu_dau_ky = a.so_ton = @ndu_dau_ky + a.ps_no - a.ps_co,
		@ndu_dau_ky_nt = a.so_ton_nt = @ndu_dau_ky_nt + a.ps_no_nt - a.ps_co_nt
	FROM #glnkcsc a INNER JOIN CTE b ON a.rn2 = b.row_num
				
	select * from #SumBrowse order by ftag
	select * from #glnkcsc ORDER BY ngay_ct , stt_ct_nkc , so_ct,ma_dvcs, stt_rec,nh_dk, rn;
End
--exec [GLSO1DA] '20120701', '20120830', '33311', ''




