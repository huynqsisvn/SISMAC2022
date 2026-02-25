IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glbtpb_taobt' AND type = 'P')
 DROP PROCEDURE [Glbtpb_taobt]

GO
-- Exec [dbo].[Glbtpb_taobt] '2022000020',1
CREATE PROCEDURE [dbo].[Glbtpb_taobt]
	@Stt_rec udt_para_ma_dm,
	@User_id udt_user_id
AS
BEGIN
	--Thuc hien xoa but toan
	EXEC Glbtpb_xoabt @Stt_rec
	EXEC Glbtpb_tinhs @Stt_rec
	
	
	DECLARE @Ngay_ct smalldatetime, @Ma_dvcs udt_para_ma_dm, @ma_qs udt_ma_qs, @so_ct udt_so_ct
	DECLARE @Ten_bt udt_ten_dien_giai, @Tk_no udt_tk
	DECLARE @Doi_tuong CHAR(1), @Ma_dt VARCHAR(64)
	DECLARE @Cach_pb CHAR(1), @Tien_pb udt_tien, @T_tien_pb udt_tien, @Tien_max udt_tien
	DECLARE @Cach_hs CHAR(1), @Ds_tk_no VARCHAR(MAX), @Ds_tk_co VARCHAR(MAX)
	DECLARE @Trang_thai CHAR(1), @Nam INT, @Ky Int, @Ky2 Int
	
	SELECT @Ngay_ct = ngay_ct, @Ma_dvcs = ma_dvcs, @Ma_qs = ma_qs, @So_ct = so_ct,
			@Ten_bt = ten_bt, @Tk_no = tk_no,
			@Doi_tuong = doi_tuong, @Ma_dt = ma_dt,
			@Cach_pb = cach_pb, @Tien_pb = tien_pb,
			@Cach_hs = cach_hs, @Ds_tk_no = ds_tk_no, @Ds_tk_co = ds_tk_co,
			@Trang_thai = trang_thai,
			@Nam = nam, @Ky = ky, @Ky2 = ky2
		FROM dmpbph
		WHERE stt_rec = @Stt_rec
	
	--Khong pb
	IF @Trang_thai != '1'
		RETURN
	
	SELECT *
		INTO #Dmpbct
		FROM dmpbct
		WHERE stt_rec = @Stt_rec
		
	-- Khai bao bien
	DECLARE @Ngay_ct1 AS udt_ngay_ct,@Ngay_ct2 AS udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@Nam, @Ky)
	SET @Ngay_ct2 = DATEADD(DAY, -1, DATEADD(MONTH, @Ky2 - @Ky + 1, @Ngay_ct1))

	SELECT IDENTITY(INT, 1, 1) as id, tk, (ps_no - ps_co) as tien_pb
			INTO #PsTmp
			FROM ct00 
			WHERE 1 = 0
			
	--Top hop tien pb
	IF @Cach_pb = '1'
	BEGIN
		----#BRW#
		--SELECT tk, (ps_no - ps_co) as tien_pb, ma_vv, ngay_ct, so_ct, ma_dvcs
		--	FROM ct00
		--	WHERE tk LIKE (RTRIM(@Tk_no) + '%')
		--		AND ma_dvcs = @Ma_dvcs 
		--		AND ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
		--		AND ISNULL(ma_bpht, '') = CASE WHEN @Doi_tuong = '1' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_bpht, '') END
		--		AND ISNULL(ma_vv, '') = CASE WHEN @Doi_tuong = '2' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_vv, '') END
		--		AND ISNULL(ma_phi, '') = CASE WHEN @Doi_tuong = '3' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_phi, '') END
		--		AND ISNULL(ma_td, '') = CASE WHEN @Doi_tuong = '4' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td, '') END
		--		AND ISNULL(ma_td2, '') = CASE WHEN @Doi_tuong = '5' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td2, '') END
		--		AND ISNULL(ma_td3, '') = CASE WHEN @Doi_tuong = '6' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td3, '') END
			
			
		INSERT INTO #PsTmp (tk, tien_pb)
		SELECT tk, SUM(ps_no - ps_co) as tien_pb
			FROM ct00
			WHERE tk LIKE (RTRIM(@Tk_no) + '%')
				AND ma_dvcs = @Ma_dvcs 
				AND ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND ISNULL(ma_bpht, '') = CASE WHEN @Doi_tuong = '1' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_bpht, '') END
				AND ISNULL(ma_vv, '') = CASE WHEN @Doi_tuong = '2' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_vv, '') END
				AND ISNULL(ma_phi, '') = CASE WHEN @Doi_tuong = '3' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_phi, '') END
				AND ISNULL(ma_td, '') = CASE WHEN @Doi_tuong = '4' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td, '') END
				AND ISNULL(ma_td2, '') = CASE WHEN @Doi_tuong = '5' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td2, '') END
				AND ISNULL(ma_td3, '') = CASE WHEN @Doi_tuong = '6' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_td3, '') END
				AND ISNULL(ma_px, '') = CASE WHEN @Doi_tuong = '7' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_px, '') END
			GROUP BY tk
	END
	ELSE
		INSERT INTO #PsTmp(tk, tien_pb)
			VALUES(@Tk_no, @Tien_pb)
	
	
	DELETE #PsTmp WHERE tien_pb = 0
	
	--Lay thong tin so le
	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	SELECT @Tien_pb = SUM(tien_pb) FROM #PsTmp

	SET @Tien_pb = ISNULL(@Tien_pb, 0)
	UPDATE #Dmpbct SET tien_pb = 0
	
		
	UPDATE dmpbph SET stt_pb = stt_rec, status = '2', tien_pb = @Tien_pb WHERE stt_rec = @Stt_rec
	
	----#BRW#
	--SELECT * FROM #PsTmp
	
	IF @Tien_pb = 0 --Khong co tien pb
	BEGIN
		UPDATE #Dmpbct SET tien_pb = 0
		UPDATE a SET tien_pb = b.tien_pb, he_so = CASE WHEN c.cach_hs = 2 THEN b.he_so ELSE a.he_so END
			FROM dmpbct a JOIN #Dmpbct b ON a.stt_rec = b.stt_rec AND a.stt_rec0 = b.stt_rec0
			JOIN dmpbph c ON a.stt_rec = c.stt_rec
	
		SELECT *, @tien_pb as tien_pb_ph FROM #Dmpbct
		RETURN
	END
	
	DECLARE @Tong_hs udt_he_so_vt
	SELECT @Tong_hs = SUM(ISNULL(he_so, 0)) FROM #Dmpbct
	
	--Lay ngay, gio hien tai
	DECLARE @Date AS udt_ngay_ct,@Time AS udt_time

	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	
	SELECT * INTO #Ct00 FROM ct00 WHERE 1 = 0
	
	DECLARE @Stt INT, @Count INT
	
	SELECT @Count = MAX(id) FROM #PsTmp
	SET @Stt = 1
	
	----#BRW#
	--SELECT '#PsTmp' as '#PsTmp', * FROM #PsTmp
	
	WHILE @Stt <= @Count
	BEGIN
		SELECT @Tk_no = tk, @Tien_pb = tien_pb
			FROM #PsTmp
			WHERE id = @Stt
	
		--Pb
		IF @Tong_hs != 0
			UPDATE #Dmpbct SET tien_pb = ROUND(@Tien_pb * he_so / @Tong_hs, @Round)
			
		-- Tính chênh lệch
			SELECT @T_tien_pb = SUM(tien_pb) FROM #Dmpbct
			if ( @T_tien_pb <> @Tien_pb)
			BEGIN
				DECLARE @Stt_recdc VARCHAR(50)
				SET @Tien_max = 0
				SELECT @Tien_max = MAX(tien_pb) FROM #Dmpbct
				SELECT @Stt_recdc = MAX(stt_rec0) FROM #Dmpbct WHERE tien_pb = @Tien_max
				Update #Dmpbct set tien_pb = tien_pb + @Tien_pb - @T_tien_pb WHERE stt_rec0 = @Stt_recdc
			END
	Print @Tk_no + '-' + str(@Tien_pb) + '-' + str(@T_tien_pb)
		--SELECT * FROM #Dmpbct
					
		INSERT INTO #Ct00 (stt_rec, stt_rec0, nh_dk, ngay_ct, ma_ct, ma_qs, so_ct,
				ma_dvcs, ma_bpht, ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
				tk, tk_du, dien_giai, dien_giai0,
				ps_no_nt, ps_no, ps_co_nt, ps_co,
				date, time, [user_id], date0, time0, [user_id0])
			SELECT stt_rec, stt_rec0, @Stt, @ngay_ct, 'PK4', @ma_qs, @so_ct,
				@ma_dvcs, ma_bpht, ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
				tk_no, @Tk_no, @Ten_bt as dien_giai,@Ten_bt as dien_giai0,
				0, tien_pb, 0, 0,
				@Date, @Time, @User_id, @Date, @Time, @User_id
			FROM #Dmpbct
				
		INSERT INTO #Ct00 (stt_rec, stt_rec0, nh_dk, ngay_ct, ma_ct, ma_qs, so_ct,
				ma_dvcs, ma_bpht, ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
				tk, tk_du, dien_giai, dien_giai0,
				ps_no_nt, ps_no, ps_co_nt, ps_co,
				date, time, [user_id], date0, time0, [user_id0])
		SELECT stt_rec, stt_rec0, @Stt, @ngay_ct, 'PK4', @ma_qs, @so_ct,
				@ma_dvcs, ma_bpht, CASE WHEN @Doi_tuong = '2' THEN ISNULL(@Ma_dt, '') ELSE ISNULL(ma_vv, '') END ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
				@Tk_no, tk_no, @Ten_bt as dien_giai,@Ten_bt as dien_giai0,
				0, 0, 0, tien_pb, 
				@Date, @Time, @User_id, @Date, @Time, @User_id
			FROM #Dmpbct		

		SET @Stt = @Stt + 1
	END
	
	SELECT stt_rec, stt_rec0, SUM(ps_no) as tien_pb
		INTO #TotalCt
		FROM #Ct00
		GROUP BY stt_rec, stt_rec0
	
	DECLARE @Stt_rec0 VARCHAR(50)
	
	--SELECT @Tien_max = MAX(ps_no) FROM #Ct00
	--SELECT @Stt_rec0 = MAX(stt_rec0) FROM #Ct00 where ps_no = @Tien_max
	SELECT @Stt_rec0 = MIN(stt_rec0) FROM #Ct00
	SELECT @T_tien_pb = SUM(tien_pb) FROM #TotalCt
	SELECT @Tien_pb = SUM(tien_pb) FROM #PsTmp
	

	UPDATE #Ct00 SET ps_no = CASE WHEN ps_no = 0 THEN 0 ELSE ps_no + @Tien_pb - @T_tien_pb END,
					ps_co = CASE WHEN ps_co = 0 THEN 0 ELSE ps_co + @Tien_pb - @T_tien_pb END
		WHERE stt_rec0 = @Stt_rec0

	UPDATE #TotalCt SET tien_pb = tien_pb + @Tien_pb - @T_tien_pb
		WHERE stt_rec0 = @Stt_rec0	
	
	INSERT INTO ct00 (stt_rec, stt_rec0, nh_dk, ngay_ct, ma_ct, ma_qs, so_ct,
			ma_dvcs, ma_bpht, ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
			tk, tk_du, dien_giai, dien_giai0,
			ps_no_nt, ps_no, ps_co_nt, ps_co,
			date, time, [user_id], date0, time0, [user_id0])
		SELECT stt_rec, stt_rec0, nh_dk, ngay_ct, ma_ct, ma_qs, so_ct,
			ma_dvcs, ma_bpht, ma_vv, ma_phi, ma_td, ma_td2, ma_td3, ma_sp, ma_px,
			tk, tk_du, dien_giai, dien_giai0,
			ps_no_nt, ps_no, ps_co_nt, ps_co,
			date, time, [user_id], date0, time0, [user_id0]
		FROM #Ct00 where ABS(ps_no_nt) + ABS(ps_no) + ABS(ps_co_nt) + ABS(ps_co) <> 0
			
	UPDATE a SET tien_pb = b.tien_pb
		FROM #Dmpbct a JOIN #TotalCt b ON a.stt_rec = b.stt_rec AND a.stt_rec0 = b.stt_rec0
		
	UPDATE a SET tien_pb = b.tien_pb,  he_so = CASE WHEN c.cach_hs = 2 THEN b.he_so ELSE a.he_so END,
			status = '2'
		FROM dmpbct a JOIN #Dmpbct b ON a.stt_rec = b.stt_rec AND a.stt_rec0 = b.stt_rec0
			JOIN dmpbph c ON a.stt_rec = c.stt_rec

	--SELECT * FROM ct00 WHERE stt_rec = @Stt_rec
	SELECT *, @tien_pb as tien_pb_ph FROM #Dmpbct

END
