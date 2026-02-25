IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TncnTinh_thuelt' AND type = 'P')
 DROP PROCEDURE [TncnTinh_thuelt]

GO
 CREATE PROCEDURE [dbo].[TncnTinh_thuelt]
	
AS
BEGIN
	Declare @i as int, @rowcount as int
	Set @i = 1
	
	Select identity(int,1,1) as id, (select udt_tien from udt) as thue_tmp,
		   (select udt_tien_nt from udt) as thue_nt_tmp, * 
	Into #dmthuelt_tmp
	From dmthuelt 
	Order By thue_suat
	
	Select @rowcount = count(id) From #dmthuelt_tmp
	
	Declare @pre_thue_suat as udt_thue_suat,@pre_tien as udt_tien ,@tien as udt_tien,
			@pre_tien_nt as udt_tien, @tien_nt as udt_tien
	Declare @thue_tmp as udt_tien,@thue_lt as udt_tien
	Declare @thue_nt_tmp as udt_tien_nt,@thue_lt_nt as udt_tien_nt
	
	Select @pre_thue_suat = 0, @pre_tien = 0, @tien = 0, @thue_tmp = 0, @thue_lt = 0,
		   @pre_tien_nt = 0, @tien_nt = 0, @thue_nt_tmp = 0, @thue_lt_nt = 0
	While @i < = @rowcount
	Begin
		Select @pre_thue_suat = thue_suat, @pre_tien = tien, @pre_tien_nt = tien_nt
		From #dmthuelt_tmp Where id = @i - 1
		
		Select @tien = tien, @tien_nt = tien_nt
		From #dmthuelt_tmp Where id = @i 
		
		Set @thue_tmp = @pre_thue_suat * (@tien - @pre_tien) / 100
		Set @thue_lt = @thue_lt + @thue_tmp
		
		Set @thue_nt_tmp = @pre_thue_suat * (@tien_nt - @pre_tien_nt) / 100
		Set @thue_lt_nt = @thue_lt_nt + @thue_nt_tmp
		
		Update #dmthuelt_tmp Set thue_tmp = @thue_tmp, thue_nt_tmp = @thue_nt_tmp 
		Where id = @i
		
		Update #dmthuelt_tmp Set thue_lt = @thue_lt, thue_lt_nt = @thue_lt_nt
		Where id = @i
		
		Set @i = @i + 1
	End
	
	Update a Set a.thue_lt = b.thue_lt, a.thue_lt_nt = b.thue_lt_nt 
	From dmthuelt a inner join #dmthuelt_tmp b on a.ma_thuelt = b.ma_thuelt
	
END






