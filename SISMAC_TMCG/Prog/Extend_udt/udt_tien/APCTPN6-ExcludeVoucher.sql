IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'APCTPN6-ExcludeVoucher' AND type = 'P')
 DROP PROCEDURE [APCTPN6-ExcludeVoucher]

GO
 CREATE PROCEDURE [dbo].[APCTPN6-ExcludeVoucher]
	@Stt_rec udt_para_ma_dm,
	@Stt_rec_tt udt_para_ma_dm,
	@Ma_nt udt_para_ma_dm,
	@Tt_qd udt_tien,
	@Tt_dn udt_tien, 
	@Tt_dn_nt udt_tien, 
	@User_id INT = 1
AS
BEGIN
	DECLARE @Ma_nt0 udt_ma_nt
	
	SELECT TOP 1 @Ma_nt0 = Value FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'

	DECLARE @Date AS udt_ngay_ct, @Time AS CHAR(8)--, @User_id INT

	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	--SET @User_id = 1
	
	DECLARE @Ttc udt_tien,@Tt_qdc udt_tien,@Ma_ntc udt_para_ma_dm,@IsExists INT
	SELECT @Ttc = 0, @Tt_qdc = 0, @Ma_ntc = @Ma_nt 
	SELECT TOP 1 @Ttc = ISNULL(tt, 0), @Tt_qdc = ISNULL(tt_qd, 0), @Ma_ntc = ISNULL(ma_nt, @Ma_nt), 
			@IsExists = 1
		FROM cttt30
		WHERE stt_rec = @Stt_rec AND stt_rec_tt = @Stt_rec_tt
		
	SELECT TOP 1 ISNULL(tt, 0), ISNULL(tt_qd, 0), ISNULL(ma_nt, @Ma_nt)
	FROM cttt30
	WHERE stt_rec = @Stt_rec AND stt_rec_tt = @Stt_rec_tt


		
	DECLARE @Ngay_tt udt_ngay_ct,@Stt_rec_tt_max udt_para_ma_dm
	SELECT TOP 1 @Ngay_tt = ngay_ct, @Stt_rec_tt_max = stt_rec
	FROM cttt30
	WHERE stt_rec != @Stt_rec
	ORDER BY ngay_ct DESC
	
	SET @Ttc = - @Ttc
	SET @Tt_qdc = -@Tt_qdc

	SELECT @Tt_qdc = SUM(tt_qd)
	FROM cttt30
	WHERE stt_rec_tt = @Stt_rec_tt
	
	--Select @Tt_qdc, @Ttc, @Ngay_tt, @Stt_rec_tt_max

	UPDATE cttt30 SET t_tt_qd = ISNULL(t_tt_qd0, 0) + @Tt_qdc,
		t_tt_nt1 = ISNULL(t_tt_nt1, 0) + CASE WHEN ISNULL(@Ma_ntc, @Ma_nt0) = @Ma_nt0 THEN 0 ELSE @Tt_qdc END,
		t_tt1 = ISNULL(t_tt1, 0) + @Ttc,
		tat_toan = CASE WHEN 
						CASE WHEN ISNULL(ma_nt,@Ma_nt0) = @Ma_nt0 
							THEN ISNULL(t_tt0, 0) ELSE ISNULL(t_tt_nt0, 0) END <= ISNULL(t_tt_qd, 0)
					THEN 1 ELSE 0 END,
		ngay_tt = @Ngay_tt,
		stt_rec_tt = @Stt_rec_tt_max,
		date = @Date, time = @Time, user_id = @User_id
	WHERE stt_rec = @Stt_rec_tt
	
END
