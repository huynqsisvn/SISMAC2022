IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Zcgtspdv' AND type = 'P')
 DROP PROCEDURE [Zcgtspdv]

GO
--Exec [dbo].[Zcgtspdv] '20100101','20130620', 'CTY', '', 'Zcgtspdv','1=1'
--select * from options	
--chi_tieu:250:H=Chỉ tiêu;t_154:130:H=Tổng số tiền:I0:N0;c331:H=C331:130:N0:IV;c621:H=C621:130:N0:IV;c622:H=C622:130:N0:IV;c623:H=C623:130:N0:IV;c627:H=C627:130:N0:IV
--select * from dmmaubcct where mau_bc like 'Zcgtspdv%'	
--select 0 as a into #tmp;Alter table #tmp Add c622 Decimal(16,4);drop table #tmp
CREATE PROCEDURE [dbo].[Zcgtspdv]
	@Ngay_ct char(8),
	@Ngay_ct2 char(8),
	@Ma_dvcs varchar(4000),
	@ma_vv udt_ma_vv,
	@Mau varchar(50),
	@condition varchar(8000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @StartDate udt_ngay_ct, @_cKey nvarchar(MAX), @cmd nvarchar(MAX)
	SET @StartDate = dbo.GetStartDate(@Ngay_ct)		
	set @ma_vv = @ma_vv + '%';
	set @_cKey = ' ma_dvcs Like ''' + @ma_dvcs + '%'' And ma_vv Like ''' + @ma_vv + '''  AND tk LIKE ''154%'' '; 
	set @condition = @condition + ' AND ' + @_cKey	
	
	select * into #tkqt from dmmaubcct where mau_bc like 'Zcgtspdv' order by stt
	--Select * from dmmaubcct where mau_bc like 'Zcgtspdv' order by stt
	
	--Xóa cột id là identity
	alter table #tkqt drop column id
	alter table #tkqt add t_154 decimal(16,4)
	alter table #tkqt add t_154_nt decimal(16,4)
	--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #tDauKyVv 
		FROM cdvv 
		WHERE 1 = 0	
	
	print (@condition)
	
	Declare @du_dau udt_tien, @du_dau_nt udt_tien_nt
	Declare @du_cuoi udt_tien, @du_cuoi_nt udt_tien_nt
	--Lấy số dư đầu kỳ		
	Exec [dbo].[GetSDTK_VV] 0, @Ngay_ct,@Ngay_ct2, @_cKey, 'Insert into #tDauKyVv(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
	
	Select @du_dau = SUM(du_no00) - SUM(du_co00), @du_dau_nt = SUM(du_no_nt00) - SUM(du_co_nt00)
		From #tDauKyVv
	
	--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #tCuoiKyVv 
		FROM cdvv 
		WHERE 1 = 0	
	
	--Lấy số dư cuối kỳ
	Exec [dbo].[GetSDTK_VV] 1, @Ngay_ct,@Ngay_ct2, @_cKey, 'Insert into #tCuoiKyVv(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'  
	
	Select @du_cuoi = SUM(du_no00) - SUM(du_co00), @du_cuoi_nt = SUM(du_no_nt00) - SUM(du_co_nt00)
		From #tCuoiKyVv	
			
	-----				
	Select 0 as a into #v_ct00	
	Set @cmd='		
		Select tk,
				tk_du,
				ps_no,
				ps_no_nt,
				ps_co,
				ps_co_nt
			into #v_ct00_tmp
			From v_ct00			
			Where ' + @condition + '
			;exec CopyColumnFromTable ''#v_ct00_tmp'', ''#v_ct00'' ;drop table #v_ct00_tmp;'
	print (@cmd)
	exec (@cmd)
		
	--Dựng cột theo tk chi phí
	Declare @ps udt_tien, @ps_nt udt_tien_nt, @KeyCP nvarchar(MAX)
	DEclare @tps_co udt_tien, @tps_co_nt udt_tien_nt
	
	Declare @tk udt_tk,@_tk udt_tk, @StringBrowse nvarchar(MAX),@StringBrowseNT nvarchar(MAX), @SelectCommand nvarchar(MAX), @SelectCommandNT nvarchar(MAX)
	
	Set @keyCP = ''
	Set @StringBrowse = N'chi_tieu:250:H=Chỉ tiêu:FL;t_154:130:H=Tổng số tiền:I0:N0:FL'
	Set @StringBrowseNT = N'chi_tieu:250:H=Chỉ tiêu:FL;t_154_nt:130:H=Tổng số tiền:I0:N1:FL'
	set @selectCommand = N't_154'
	set @selectCommandNT = N't_154_nt'
	Set @ps = 0
	Set @ps_nt = 0
	
	select identity(int,1,1) as stt, * into #tkcp from TKCP order by id
	Declare @stt int, @count int
	Select @count = COUNT(*) from #tkcp
	Set @stt = 1

	While @stt <= @count
	Begin
		select @tk = LTrim(RTrim(tk)),@_tk = LTrim(RTrim(tk)) + '%' From #tkcp where @stt = stt		
		Set @KeyCP = @KeyCP + @tk + ',';
		
		Set @StringBrowse = @StringBrowse + ';a_' + RTrim(@tk) + ':H=' + RTrim(@tk) + ':130:N0:I0';
		Set @StringBrowseNT = @StringBrowseNT + ';a_' + RTrim(@tk) + '_nt:H=' + RTrim(@tk) + '_n.tệ:130:N1:I0';
		Set @SelectCommand = @SelectCommand + ',a_' + RTrim(@tk)
		Set @SelectCommandNT = @SelectCommandNT + ',a_' + RTrim(@tk) + '_nt';
		Select @tps_co = SUM(ps_no), @tps_co_nt = SUM(ps_no_nt) From #v_ct00 WHERE RTrim(tk_du) LIKE @_tk

		Set @ps = @ps + @tps_co
		Set @ps_nt = @ps_nt + @tps_co_nt
		
		Set @cmd = 'Alter table #tkqt Add a_' + LTRim(Rtrim(@tk)) + ' Decimal(16,4)';
		Print (@cmd)
		exec (@cmd)
		
		Set @cmd = 'Alter table #tkqt Add a_' + LTrim(RTrim(@tk)) + '_nt Decimal(16,4)';
		print (@cmd)
		exec (@cmd)
		
		Set @cmd= 'Update #tkqt Set a_' + LTrim(RTrim(@tk)) + ' = @tps_co1, a_' + LTrim(RTrim(@tk)) + '_nt = @tps_co_nt1 where kind = 2';
		print (@cmd)
		EXECUTE sp_executesql @cmd, N'@tps_co1 decimal(16,5),@tps_co_nt1 decimal(16,4)',
                              @tps_co1=@tps_co,@tps_co_nt1=@tps_co_nt
                   
		Set @stt = @stt + 1
	End		

	Set @keyCP = SUBSTRING(@KeyCP,1,LEN(@KeyCP) - 1)
	
	--Lấy tổng phát sinh theo tk 154
	Update #tkqt Set t_154 = @du_dau, t_154_nt = @du_dau_nt Where kind = 1
	Update #tkqt Set t_154 = @ps, t_154_nt = @ps_nt Where kind = 2
	Update #tkqt Set t_154 = @du_cuoi, t_154_nt = @du_cuoi_nt Where kind = 3
	Update #tkqt Set t_154 = isnull(@du_dau,0) + isnull(@ps,0) - isnull(@du_cuoi,0), t_154_nt = isnull(@du_dau_nt,0) + isnull(@ps_nt,0) - isnull(@du_cuoi_nt,0) Where kind = 0
	
	select @StringBrowse as vbrowse,@StringBrowseNT ebrowse
	select * from #tkqt order by stt
	
	Set @cmd = 'Select ' + @SelectCommand + ' From #tkqt order by stt';
	print(@cmd)
	Exec (@cmd)
	
	Set @cmd = 'Select ' + @SelectCommandNT + ' From #tkqt order by stt'
	print(@cmd)
	Exec(@cmd)
END	


--select SubString('ABC',2,LEN('ABc')-1) + 'VVV'