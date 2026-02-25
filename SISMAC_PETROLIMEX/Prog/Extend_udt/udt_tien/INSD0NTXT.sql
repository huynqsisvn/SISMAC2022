IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INSD0NTXT' AND type = 'P')
 DROP PROCEDURE [INSD0NTXT]

GO
 CREATE PROCEDURE [dbo].[INSD0NTXT]
	@ptype		int,--0: insert, 1: update
	@stt_rec_nt udt_stt_rec,
	@ngay_ct	udt_ngay_ct,
	@so_ct		udt_so_ct,
	@ma_kho		udt_ma_kho,
	@ma_vt		udt_ma_vt,
	@ma_nt		udt_ma_nt,
	@so_luong	udt_so_luong,
	@tien		udt_tien,
	@tien_nt	udt_tien_nt,
	@date		udt_ngay_ct,
	@time		char(8),
	@user_id	udt_user_id
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	Declare @ngay_ky1 as udt_ngay_ct
	Select TOP 1 @ngay_ky1 = ngay_ky1 From dmstt
	
	if @ptype = 0
	begin
		print 'Insert'
		
		--Select stt_rec Into #tmp From ct00 Where 1 = 0
		--Insert Into #tmp Exec [GetSttRec] 'PNZ', 'A'
		
		--Select TOP 1 @stt_rec_nt = stt_rec From #tmp
		
		Update cdntxt Set nam = dbo.GetYearOfDate(@ngay_ky1), stt_rec_nt = @stt_rec_nt, stt_rec0 = '', pn_co_gia = 1, ngay = day(@ngay_ct), ngay_ct = @ngay_ct,
				  so_ct = @so_ct, ma_kho = @ma_kho, ma_vt = @ma_vt, so_luong = @so_luong,
				  ma_nt = @ma_nt, tien = @tien, tien_nt = @tien_nt, 
				  ton_kho01 = @so_luong, so_du01 = @tien, so_du_nt01 = @tien_nt,
				  ton_kho02 = @so_luong, so_du02 = @tien, so_du_nt02 = @tien_nt,
				  ton_kho03 = @so_luong, so_du03 = @tien, so_du_nt03 = @tien_nt,
				  ton_kho04 = @so_luong, so_du04 = @tien, so_du_nt04 = @tien_nt,
				  ton_kho05 = @so_luong, so_du05 = @tien, so_du_nt05 = @tien_nt,
				  ton_kho06 = @so_luong, so_du06 = @tien, so_du_nt06 = @tien_nt,
				  ton_kho07 = @so_luong, so_du07 = @tien, so_du_nt07 = @tien_nt,
				  ton_kho08 = @so_luong, so_du08 = @tien, so_du_nt08 = @tien_nt,
				  ton_kho09 = @so_luong, so_du09 = @tien, so_du_nt09 = @tien_nt,
				  ton_kho10 = @so_luong, so_du10 = @tien, so_du_nt10 = @tien_nt,
				  ton_kho11 = @so_luong, so_du11 = @tien, so_du_nt11 = @tien_nt,
				  ton_kho12 = @so_luong, so_du12 = @tien, so_du_nt12 = @tien_nt,
				  ton_kho13 = @so_luong, so_du13 = @tien, so_du_nt13 = @tien_nt,
				  [date] = @date, [time] = @time, [user_id] = @user_id,
				  [date0] = @date, [time0] = @time, [user_id0] = @user_id,
				  [status] = '', ngay_sd = @ngay_ky1
			 Where stt_rec = @stt_rec_nt
	end
	
	if @ptype = 1
	begin
		print 'update'
		Update cdntxt Set nam = dbo.GetYearOfDate(@ngay_ky1), ngay = day(@ngay_ct), ngay_ct = @ngay_ct,
						  so_ct = @so_ct, ma_kho = @ma_kho, ma_vt = @ma_vt, so_luong = @so_luong,
						  ma_nt = @ma_nt, tien = @tien, tien_nt = @tien_nt, 
						  ton_kho01 = @so_luong, so_du01 = @tien, so_du_nt01 = @tien_nt,
						  ton_kho02 = @so_luong, so_du02 = @tien, so_du_nt02 = @tien_nt,
						  ton_kho03 = @so_luong, so_du03 = @tien, so_du_nt03 = @tien_nt,
						  ton_kho04 = @so_luong, so_du04 = @tien, so_du_nt04 = @tien_nt,
						  ton_kho05 = @so_luong, so_du05 = @tien, so_du_nt05 = @tien_nt,
						  ton_kho06 = @so_luong, so_du06 = @tien, so_du_nt06 = @tien_nt,
						  ton_kho07 = @so_luong, so_du07 = @tien, so_du_nt07 = @tien_nt,
						  ton_kho08 = @so_luong, so_du08 = @tien, so_du_nt08 = @tien_nt,
						  ton_kho09 = @so_luong, so_du09 = @tien, so_du_nt09 = @tien_nt,
						  ton_kho10 = @so_luong, so_du10 = @tien, so_du_nt10 = @tien_nt,
						  ton_kho11 = @so_luong, so_du11 = @tien, so_du_nt11 = @tien_nt,
						  ton_kho12 = @so_luong, so_du12 = @tien, so_du_nt12 = @tien_nt,
						  ton_kho13 = @so_luong, so_du13 = @tien, so_du_nt13 = @tien_nt,
						  [date] = @date, [time] = @time, [user_id] = @user_id, ngay_sd = @ngay_ky1
					 Where stt_rec_nt = @stt_rec_nt
	end
	
END

