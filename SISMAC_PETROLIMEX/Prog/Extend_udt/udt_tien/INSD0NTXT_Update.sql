IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INSD0NTXT_Update' AND type = 'P')
 DROP PROCEDURE [INSD0NTXT_Update]

GO


--exec [INSD0NTXT_Update] 'KHO_NG','THANH05',600,3200000,0,0,0,0,'20120403','08:48:51', '4'
CREATE PROCEDURE [dbo].[INSD0NTXT_Update]
	@ma_kho			udt_para_ma_dm,
	@ma_vt			udt_para_ma_dm,
	@so_luong		udt_so_luong,
	@tien			udt_tien,
	@tien_nt		udt_tien_nt,
	@so_luong_old	udt_so_luong,
	@tien_old		udt_tien,
	@tien_nt_old	udt_tien_nt,
	@date		udt_ngay_ct,
	@time		char(8),
	@user_id	udt_user_id
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	Declare @nam as char(4)
	Select TOP 1 @nam = dbo.GetYearOfDate(ngay_ky1) From dmstt

	SELECT @so_luong = SUM(so_luong), @tien = SUM(tien), @tien_nt = SUM(tien_nt) 
		FROM cdntxt Where ltrim(rtrim(nam)) + ltrim(rtrim(ma_kho)) + ltrim(rtrim(ma_vt)) = ltrim(rtrim(@nam)) + ltrim(rtrim(@ma_kho)) + ltrim(rtrim(@ma_vt))

	--Update cdvt--
	if(exists(Select 1 From cdvtvv Where ltrim(rtrim(nam)) + ltrim(rtrim(ma_kho)) + ltrim(rtrim(ma_vt)) = ltrim(rtrim(@nam)) + ltrim(rtrim(@ma_kho)) + ltrim(rtrim(@ma_vt))))
	begin
		print 'update cdvt'
		Update cdvtvv Set nam = @nam, ton00 = @so_luong, --ton00 - @so_luong_old + @so_luong, 
						du00 = @tien, --du00 - @tien_old + @tien, 
						du_nt00 = @tien_nt, --du_nt00 - @tien_nt_old + @tien_nt,
						[date] = @date,
						[time] = @time,
						[user_id] = @user_id
					Where nam = @nam and ma_kho = @ma_kho and ma_vt = @ma_vt	
	end
	else
	begin
		print 'Insert cdvt'
		Insert Into cdvtvv (nam, ma_kho, ma_vt, ton00, du00, du_nt00,[date],[time],[date0],[time0], [user_id], [user_id0])
		Select @nam, @ma_kho, @ma_vt, @so_luong, @tien, @tien_nt,@date,@time,@date,@time, @user_id, @user_id
	end
	
	DELETE FROM cdvtvv WHERE ma_vt in (select ma_vt from dmvt where gia_ton=3) 
	and isnull(du00,0)=0 and isnull(ton00,0)=0
	and ma_vt not in(select distinct ma_vt from cdntxt where ma_vt is not null)

	--Update cdvt11--
	Declare @NgayDauNam udt_ngay_ct;
	Declare @NgayKhoaSo udt_ngay_ct;
	Select @NgayKhoaSo = ngay_ks_ky From dmstt
	Select @NgayDauNam = dbo.GetStartDate(@NgayKhoaSo)

	delete from cdvtvv11 where dbo.GetYearOfDate(ngay_ks) = dbo.GetYearOfDate(@NgayKhoaSo)
	
	exec CalSdTonKho11 @NgayDauNam;
	exec CalSdTonKho11 @NgayKhoaSo;
	
	--update cdvt13--
	Exec INSD13 @ma_kho, @ma_vt, @nam
END

