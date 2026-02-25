IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOTH6' AND type = 'P')
 DROP PROCEDURE [SOTH6]

GO
 CREATE PROCEDURE [dbo].[SOTH6]
	@ngay_ct1	char(8),
	@ngay_ct2	char(8),
	@advance	nvarchar(max),
	@ma_dvcs udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @cmd as nvarchar(max)
	Set @cmd = ''
	
	Select 0 as a into #tInbcnxthnx
	
	if @ma_dvcs <> '' and @ma_dvcs is not null
	Begin
		print 'Co ma_dvcs'
		Set @advance = @advance + ' and ma_dvcs like ''' + @ma_dvcs + '%'' and ma_kho in (Select ma_kho From dmkho where ma_dvcs like ''' + @ma_dvcs + '%'' ) '
	End
	print @advance
	--select * from v_SOTH6
	Set @cmd = 'Select ma_kho,ma_dvcs,ma_vt, max(ten_vt) as ten_vt, max(ten_vt2) as ten_vt2, max(dvt) as dvt, (select udt_ty_le from udt) as ty_le,
		   sum(sl_xuat) as so_luong, max(gia2) as gia2, max(gia_nt2) as gia_nt2,
		   sum(tien2) as tien2, sum(tien_nt2) as tien_nt2
	Into #tInbcnxthnx_tmp	   
	From v_SOTH6
	Where nxt = 2 and (ma_ct like ''HDA'' or ma_ct like ''HDX'') and ngay_ct between ''' + Convert(char(8), @ngay_ct1, 112) + ''' and ''' + Convert(char(8), @ngay_ct2, 112) +
	''' and ' + @advance + 
	' Group by ma_kho,ma_dvcs,ma_vt, gia2
	 Order by ma_vt, gia2;
	 Exec CopyColumnFromTable ''#tInbcnxthnx_tmp'',''#tInbcnxthnx'' '
	
	print @cmd 
	Exec sp_executesql @cmd
	
	Declare @ntTien2 udt_tien
	Declare @ty_le  udt_ty_le
	
	Set @ntTien2 = 0
	Set @ty_le = 0
	Select @ntTien2 = Sum(tien2) From #tInbcnxthnx
	
	Update #tInbcnxthnx
	Set ty_le = (tien2 / @ntTien2) * 100
	Where @ntTien2 <> 0
	
	Select identity(int, 1, 1) as stt, a.*, b.nh_vt1, b.nh_vt2, b.nh_vt3
	Into #result
	From #tInbcnxthnx a
	LEFT JOIN dmvt b on a.ma_vt = b.ma_vt
	
	Select * From #result
	
END


