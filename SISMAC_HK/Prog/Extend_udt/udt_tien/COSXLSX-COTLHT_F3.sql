IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COTLHT_F3' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COTLHT_F3]

GO

CREATE PROCEDURE [dbo].[COSXLSX-COTLHT_F3]
	@ma_dvcs udt_ma_dvcs,
	@ma_bpht udt_ma_bp,
	@so_lsx udt_so_lsx,
	@ma_sp udt_ma_vt,
	@loai_yt udt_para_ma_dm,
	@sl_dd udt_so_luong,
	@tl_ht udt_tien,
	@sl_qd udt_so_luong,
	@Nam udt_nam,
	@thang NUMERIC(2,0),
	@user_id udt_user_id,
	@seek VARCHAR(300),
	@moi_sua CHAR(1)
AS
BEGIN
	IF(@moi_sua = 'M')
		BEGIN
			INSERT INTO [cosxlsx-cdspdd] 
			(
				ma_dvcs,
				ma_bpht,
				so_lsx,
				ma_sp,
				loai_yt,
				sl_dd,
				sl_dk,
				sl_ck,
				tl_ht,
				sl_qd,
				nam,
				thang,
				date0,
				time0,
				user_id0,
				date2,
				time2,
				user_id2
			)
			VALUES
			(
				@ma_dvcs,
				@ma_bpht,
				@so_lsx,
				@ma_sp,
				@loai_yt,
				@sl_dd,
				@sl_qd,
				@sl_qd,
				@tl_ht,
				@sl_qd,
				@nam,
				@thang,
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id,
				CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				CONVERT(Char(10), GetDate(), 108),
				@user_id
			)
		END
	ELSE
		BEGIN
			UPDATE [cosxlsx-cdspdd] 
			SET ma_bpht = @ma_bpht,
				so_lsx = @so_lsx,
				ma_sp = @ma_sp,
				loai_yt = @loai_yt,
				sl_dd = @sl_dd,
				sl_dk = @sl_dd,
				tl_ht = @tl_ht,
				sl_qd = @sl_qd,
				sl_ck = @sl_qd,
				date2 = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103),
				time2 = CONVERT(Char(10), GetDate(), 108),
				user_id2 = @user_id
			WHERE CAST(nam AS VARCHAR) + CAST(thang AS VARCHAR) + RTRIM(ma_bpht) + RTRIM(so_lsx) + RTRIM(ma_sp) + RTRIM(loai_yt) = @seek AND
			ma_dvcs = @ma_dvcs;
		END
END

--- EXEC [COSXLSX-COTLHT_F3] 'PXANHBTN','TP01', '120','80','96','2011','0','','S'


