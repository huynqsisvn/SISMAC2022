IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARSD13' AND type = 'P')
 DROP PROCEDURE [ARSD13]

GO
 CREATE PROCEDURE [dbo].[ARSD13]
	@ma_kh AS udt_para_ma_dm,
	@nam AS varchar(50)
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT

	Declare @M_NgayDauNam as varchar(50),@M_NgayCuoiNam as varchar(50)
	set @M_NgayDauNam = @nam + '0101'
	set @M_NgayCuoiNam = @nam + '1231'

	Select * Into #M_Dmtk From dmtk Order by tk

	Delete cdkh13 where ma_kh like @ma_kh

	---Tinh so du dau---
	Select * Into #k_cdkh From cdkh
	Select ma_kh, sum(du_no00) as du_no00, sum(du_co00) as du_co00,
			sum(du_no_nt00) as du_no_nt00, sum(du_co_nt00) as du_co_nt00,
			(select udt_tien from udt) as ps_no, (select udt_tien from udt) as ps_co,
			(select udt_tien_nt from udt) as ps_no_nt, (select udt_tien_nt from udt) as ps_co_nt,
			(select udt_tien from udt) as du_cuoi, (select udt_tien_nt from udt) as du_cuoi_nt
	Into #Du_Dau
	From #k_cdkh
	Where ma_kh like @ma_kh  and nam = @nam
	Group by ma_kh
	Order by ma_kh

	--Select * From #Du_Dau
	---Tinh phat sinh---
	--Select * Into #k_ct00 From ct00 Order by ngay_ct

	Select ma_kh, sum(ps_no) as ps_no, sum(ps_co) as ps_co,
			sum(ps_no_nt) as ps_no_nt, sum(ps_co_nt) as ps_co_nt
	Into #PS
	From ct00 a
	Where (ngay_ct between @M_NgayDauNam and @M_NgayCuoiNam) and ma_kh like @ma_kh and
	 Exists (Select 1 From #M_Dmtk b Where tk_cn = 1 AND a.tk LIKE b.tk)
	Group by ma_kh
	Order by ma_kh

	--Select * From #PS

	---Tinh so du cuoi---
	Insert Into #Du_Dau
	Select ma_kh, 0 as du_no00, 0 as du_co00,
			0 as du_no_nt00, 0 as du_co_nt00, ps_no, ps_co, ps_no_nt, ps_co_nt,
			0 as du_cuoi, 0 as du_cuoi_nt
	From #PS
	
	Select ma_kh, Sum(du_no00) as du_no00, Sum(du_co00) as du_co00,
			Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00,
			Sum(ps_no) as ps_no, Sum(ps_co) as ps_co, Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt,
			Sum(du_cuoi) as du_cuoi, Sum(du_cuoi_nt) as du_cuoi_nt
	Into #Du_Cuoi
	From #Du_Dau
	Group By ma_kh
	Order by ma_kh

	Update #Du_Cuoi Set du_cuoi = du_no00 - du_co00 + ps_no - ps_co,
						du_cuoi_nt = du_no_nt00 - du_co_nt00 + ps_no_nt - ps_co_nt

	---Cap_Nhat_DuHT---
	Update cdkh13 Set du13 = #Du_Cuoi.du_cuoi, du_nt13 = #Du_Cuoi.du_cuoi_nt
	From #Du_Cuoi
	Where cdkh13.ma_kh = #Du_Cuoi.ma_kh

	Insert Into cdkh13 (ma_kh, du13, du_nt13)
	Select ma_kh, du_cuoi, du_cuoi_nt From #Du_Cuoi a
	Where not exists(Select 1 From cdkh13 b WHERE a.ma_kh LIKE b.ma_kh)

	--Select * From cdkh13
END

--exec ARSD13 '%', '2010'
