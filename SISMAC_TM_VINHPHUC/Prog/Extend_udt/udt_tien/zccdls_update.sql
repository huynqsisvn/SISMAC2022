IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'zccdls_update' AND type = 'P')
 DROP PROCEDURE [zccdls_update]

GO
 CREATE PROCEDURE [dbo].[zccdls_update]
	@mode		int,	--0: insert 1:update
	@ngay_ct udt_ngay_ct,
	@ngay_ct_old udt_ngay_ct,
	@so_ct udt_so_ct,
	@ma_vv udt_ma_vv,
	@ma_vv_old udt_ma_vv,
	@tien_cdt udt_tien,
	@tien_giu udt_tien,
	@tien_tu udt_tien,
	@user_id udt_user_id
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	if @mode = 0
	begin
		Insert Into zccdls (ngay_ct, so_ct, ma_vv, tien_cdt, tien_giu, tien_tu, [date], [time], [user_id], date0, time0, user_id0, [status])
		Values (@ngay_ct, @so_ct, @ma_vv, @tien_cdt, @tien_giu, @tien_tu, 
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id,
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id, '')
				
	end
	
	if @mode = 1
	begin
		Update zccdls Set ngay_ct = @ngay_ct, so_ct = @so_ct, ma_vv = @ma_vv,
						  tien_cdt = @tien_cdt, tien_giu = @tien_giu, tien_tu = @tien_tu,
						  [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
						  [time] = CONVERT(Char(10), GetDate(), 108),
						  [user_id] = @user_id
		Where ngay_ct = @ngay_ct_old and ma_vv = @ma_vv_old
	end
END


