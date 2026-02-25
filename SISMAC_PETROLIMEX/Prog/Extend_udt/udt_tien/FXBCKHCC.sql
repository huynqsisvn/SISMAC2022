IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'FXBCKHCC' AND type = 'P')
 DROP PROCEDURE [FXBCKHCC]

GO
--udt_para_ma_dm
 CREATE PROCEDURE [dbo].[FXBCKHCC]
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
	Select @nNam as Nam, @nKy1 as Ky, ma_cc, 
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * nguyen_gia) as nguyen_gia,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_da_kh) as gt_da_kh,					   
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_cl) as gt_cl,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_kh_ky) as gt_kh_ky
	Into #FaNg0
	From ctdmcc
	Where ngay_ct < @_Ngay1
	Group By ma_cc
	
	--Gia tri da khau hao cua cac ky truoc
	Select ma_cc,  Sum(gt_kh_ky) as gt_kh_ky
	Into #Fxdakh0
	From ctkhcc
	Where nam * 12 + ky < @nNam * 12 + @nKy1
	Group By ma_cc
	
	Update #FaNg0 Set gt_da_kh = gt_da_kh + #Fxdakh0.gt_kh_ky,
					  gt_cl = gt_cl - #Fxdakh0.gt_kh_ky
	From #Fxdakh0
	Where #FaNg0.ma_cc = #Fxdakh0.ma_cc
	
	--Gia tri khau hao trong ky
	Select ma_cc,  Sum(gt_kh_ky) as gt_kh_ky
	Into #Fxkh
	From ctkhcc
	Where nam * 12 + ky between @nNam * 12 + @nKy1 and @nNam * 12 + @nKy2
	Group By ma_cc
	
	--Gia tri cuoi ky
	Select ma_cc, 
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * nguyen_gia) as nguyen_gia,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_da_kh) as gt_da_kh,					   
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_cl) as gt_cl,
		   Sum((Case When tang_giam = 1 then 1 else -1 End) * gt_kh_ky) as gt_kh_ky
	Into #Fxkh1
	From ctdmcc
	Where ngay_ct <= @_Ngay2
	Group By ma_cc
	
	--Gia tri da khau hao cua cuoi ky
	Select ma_cc,  Sum(gt_kh_ky) as gt_kh_ky
	Into #Fxdakh1
	From ctkhcc
	Where nam * 12 + ky <= @nNam * 12 + @nKy2
	Group by ma_cc
	
	Update #Fxkh1 Set gt_da_kh = gt_da_kh + #Fxdakh1.gt_kh_ky,
					  gt_cl = gt_cl - #Fxdakh1.gt_kh_ky
	From #Fxdakh1
	Where #Fxkh1.ma_cc = #Fxdakh1.ma_cc
	
	print '**************'
	--Xet dieu kien loc
	Select 0 as a into #DkLoc

	Declare @cmd as nvarchar(max)
	Set @cmd = 'Select ma_cc 
				Into #DkLocTmp
				From dmcc
				Where (ngay_kh0 is not null or ngay_kh0 <> '''') and ngay_kh0 <= ''' + @_Ngay2 +  
				''' and (ngay_kh1 >= ''' + @_Ngay1 + ''' or (dbo.IsDateNull(ngay_kh1) = 1 or ngay_kh1 = '''') ) ' + 
				' and (ngay_giam >= ''' + @_Ngay1 + ''' or (dbo.IsDateNull(ngay_giam) = 1 or ngay_giam = '''') ) and ' + 
				@cKey + 
				' ;Exec CopyColumnFromTable ''#DkLocTmp'', ''#DkLoc'';'
	print @cmd
	Exec sp_executesql @cmd
	
	--Tao bang ket qua
	Select  ma_cc_me, ma_cc, 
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
	From ctdmcc
	Where ma_cc in (Select ma_cc From #DkLoc)
	Group by ma_cc_me, ma_cc
	
	Update #cFileOut Set nguyen_gia0 = #FaNg0.nguyen_gia, gt_da_kh0 = #FaNg0.gt_da_kh,
						 gt_cl0 = #FaNg0.gt_cl, gt_kh_cb = #FaNg0.gt_kh_ky
	From #FaNg0
	Where #cFileOut.ma_cc = #FaNg0.ma_cc
	
	Update #cFileOut Set gt_kh_ky = #Fxkh.gt_kh_ky
	From #Fxkh
	where #cFileOut.ma_cc = #Fxkh.ma_cc
	
	Update #cFileOut Set nguyen_gia1 = #Fxkh1.nguyen_gia,
						 gt_da_kh1 = #Fxkh1.gt_da_kh,
						 gt_cl1 = #Fxkh1.gt_cl
	From #Fxkh1
	Where #cFileOut.ma_cc = #Fxkh1.ma_cc
	
	if @cFileOut = ''
	Select * From #cFileOut
	ELSE
	Exec CopyColumnFromTable '#cFileOut', @cFileOut
	
	
END


