IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FABCKHTS' AND type = 'P')
 DROP PROCEDURE [FABCKHTS]

GO
--udt_para_ma_dm
 CREATE PROCEDURE [dbo].[FABCKHTS]
	@nNam as udt_nam,
	@nKy1 as int,
	@nKy2 as int,
	@cKey as nvarchar(max),
	@cFileOut as nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	Declare @_Ngay1 as varchar(50), @_Ngay2 as varchar(50)
	Set @_Ngay1 = Convert(varchar, dbo.GetBOP(@nNam, @nKy1), 112)
	Set @_Ngay2 = Convert(varchar, dbo.GetEOP(@nNam, @nKy2), 112)
	print @_Ngay1
	print @_Ngay2
	
	--Gia tri dau ky
	Select @nNam as Nam, @nKy1 as Ky, so_the_ts, ma_nv,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * nguyen_gia) as nguyen_gia,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_da_kh) as gt_da_kh,					   
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_cl) as gt_cl,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_kh_ky) as gt_kh_ky
	Into #FaNg0
	From CTDMTS
	Where ngay_ct < @_Ngay1
	Group By so_the_ts, ma_nv
	
	--Gia tri da khau hao cua cac ky truoc
	Select so_the_ts, ma_nv, Sum(gt_kh_ky) as gt_kh_ky
	Into #FadaKh0
	From CTKHTS
	Where nam * 12 + ky < @nNam * 12 + @nKy1
	Group By so_the_ts, ma_nv
	
	Update #FaNg0 Set gt_da_kh = gt_da_kh + #FadaKh0.gt_kh_ky,
					  gt_cl = gt_cl - #FadaKh0.gt_kh_ky
	From #FadaKh0
	Where #FaNg0.so_the_ts + #FaNg0.ma_nv = #FadaKh0.so_the_ts + #FadaKh0.ma_nv
	
	--Gia tri khau hao trong ky
	Select so_the_ts, ma_nv, Sum(gt_kh_ky) as gt_kh_ky
	Into #FaKh
	From CTKHTS
	Where nam * 12 + ky between @nNam * 12 + @nKy1 and @nNam * 12 + @nKy2
	Group By so_the_ts, ma_nv
	
	--Gia tri cuoi ky
	Select so_the_ts, ma_nv,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * nguyen_gia) as nguyen_gia,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_da_kh) as gt_da_kh,					   
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_cl) as gt_cl,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_kh_ky) as gt_kh_ky
	Into #FaKh1
	From CTDMTS
	Where ngay_ct <= @_Ngay2
	Group By so_the_ts, ma_nv
	
	--Gia tri da khau hao cua cuoi ky
	Select so_the_ts, ma_nv, Sum(gt_kh_ky) as gt_kh_ky
	Into #FadaKh1
	From CTKHTS
	Where nam * 12 + ky <= @nNam * 12 + @nKy2
	Group by so_the_ts, ma_nv
	
	Update #FaKh1 Set gt_da_kh = gt_da_kh + #FadaKh1.gt_kh_ky,
					  gt_cl = gt_cl - #FadaKh1.gt_kh_ky
	From #FadaKh1
	Where #FaKh1.so_the_ts + #FaKh1.ma_nv = #FadaKh1.so_the_ts + #FadaKh1.ma_nv
	
	print '**************'
	--Xet dieu kien loc
	Select 0 as a into #DkLoc

	Declare @cmd as nvarchar(max)
	Set @cmd = 'Select so_the_ts 
				Into #DkLocTmp
				From dmts
				Where (ngay_kh0 is not null or ngay_kh0 <> '''') and ngay_kh0 <= ''' + @_Ngay2 +  
				''' and (ngay_kh1 >= ''' + @_Ngay1 + ''' or (dbo.IsDateNull(ngay_kh1) = 1 or ngay_kh1 = '''') ) ' + 
				' and (ngay_giam >= ''' + @_Ngay1 + ''' or (dbo.IsDateNull(ngay_giam) = 1 or ngay_giam = '''') ) and ' + 
				@cKey + 
				' ;Exec CopyColumnFromTable ''#DkLocTmp'', ''#DkLoc'';'
	print @cmd
	Exec sp_executesql @cmd
	
	--Tao bang ket qua
	Select  so_the_ts, ma_nv,
   (select udt_tien from udt) as nguyen_gia0, 
   (select udt_tien from udt) as gt_da_kh0,
   (select udt_tien from udt ) as gt_cl0, 
   (select udt_tien from udt ) as gt_kh_cb,
   (select udt_tien from udt ) as gt_kh_ky,
   (select udt_tien from udt ) as gt_tang,
   (select udt_tien from udt ) as gt_giam,
   (select udt_tien from udt ) as nguyen_gia1,
   (select udt_tien from udt ) as gt_da_kh1,
   (select udt_tien from udt ) as gt_cl1,
			SPACE(100) as ftag,
			identity(int,1,1) as stt,
			'5' as ftage
	Into #cFileOut
	From CTDMTS
	Where so_the_ts in (Select so_the_ts From #DkLoc)
	Group by so_the_ts, ma_nv
	
	Update #cFileOut Set nguyen_gia0 = #FaNg0.nguyen_gia, gt_da_kh0 = #FaNg0.gt_da_kh,
						 gt_cl0 = #FaNg0.gt_cl, gt_kh_cb = #FaNg0.gt_kh_ky
	From #FaNg0
	Where #cFileOut.so_the_ts + #cFileOut.ma_nv = #FaNg0.so_the_ts + #FaNg0.ma_nv
	
	Update #cFileOut Set gt_kh_ky = #FaKh.gt_kh_ky
	From #FaKh
	where #cFileOut.so_the_ts + #cFileOut.ma_nv = #FaKh.so_the_ts + #FaKh.ma_nv
	
	Update #cFileOut Set nguyen_gia1 = #Fakh1.nguyen_gia,
						 gt_da_kh1 = #Fakh1.gt_da_kh,
						 gt_cl1 = #Fakh1.gt_cl
	From #Fakh1
	Where #cFileOut.so_the_ts + #cFileOut.ma_nv = #Fakh1.so_the_ts + #Fakh1.ma_nv
	
	if @cFileOut = ''
	Select * From #cFileOut
	ELSE
	Exec CopyColumnFromTable '#cFileOut', @cFileOut
	
	
END


