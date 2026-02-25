IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SmImexPNB' AND type = 'P')
 DROP PROCEDURE [SmImexPNB]

GO
CREATE PROCEDURE [dbo].[SmImexPNB]
	@User_id udt_user_id,
	@Ma_qs udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Xu_ly char(1) -- 0 - ko cho trùng chứng từ, 1 - ghi đè nếu trùng, 2 - cho trùng số chứng từ
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	EXEC dbo.SetNullToDefaultValue 'ImexPNB'	
	DECLARE @ErrorRowCount INT
	--1. Điều chỉnh dữ liệu
	EXEC dbo.SmImexPNB;2 @User_id, @Ma_qs, @Ma_dvcs
		
	--2. Kiểm tra dữ liệu
	EXEC @ErrorRowCount = dbo.SmImexPNB;3 @Xu_ly, @Ma_dvcs
	
	IF @ErrorRowCount > 0 --dữ liệu ko hợp lệ
	Begin
		SELECT 1, 'loi du lieu' as b
		--Xóa dữ liệu
		--delete from ImexPNB -- hủy số liệu
		--EXEC dbo.SmImexPNB;4
	End	
	Else
	Begin
		--3. Đánh stt_rec, stt_rec0
		EXEC dbo.SmImexPNB;4
	End
	--4. Trả về những c.từ bị trùng
	--SELECT so_ct as so_ct_trung, ma_qs as ma_qs_trung, stt_rec
	--FROM ph72 WHERE  rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs)) + rtrim(ltrim(ngay_ct))  in (select rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs))  + rtrim(ltrim(ngay_ct)) from ImexPNB)
	
	SELECT so_ct as so_ct_trung, ma_qs as ma_qs_trung, stt_rec
	FROM ph72 WHERE  rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs))  in (select rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs)) from ImexPNB)
		
			
		--5 Trả về table stt_rec để thực hiện post
	select distinct stt_rec, ma_qs, so_ct, ngay_ct from ImexPNB
END

--1. Điều chỉnh dữ liệu

GO
CREATE PROCEDURE [dbo].[SmImexPNB];2
	@User_id udt_user_id,
	@Ma_qs udt_ma_qs,
	@Ma_dvcs udt_ma_dvcs
AS
BEGIN
	DECLARE @Today udt_ngay_ct, @Now VARCHAR(8), @Ma_nt udt_ma_nt
	
	SET @Today = CAST(CONVERT(VARCHAR(11), GETDATE(), 113) AS SmallDateTime)
	SET @Now = CONVERT(VARCHAR(8), GETDATE(), 114)

	SELECT TOP 1 @Ma_nt = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt IS NULL SET @Ma_nt = 'VND'
	
	DECLARE @tk_thue_nk udt_tk, @tk_thue_co udt_tk
	SELECT TOP 1 @tk_thue_nk = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_TK_THUENK'
	SELECT TOP 1 @tk_thue_co = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_TK_THUE_GTGTNK'
	
	DECLARE @round INT, @round_nt INT, @round_gia INT, @round_gia_nt INT
	SELECT TOP 1 @round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT TOP 1 @round_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	SELECT TOP 1 @round_gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT TOP 1 @round_gia_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	
	UPDATE ImexPNB 
	SET ma_qs = CASE WHEN isnull(ma_qs, '' ) = '' THEN @Ma_qs ELSE rtrim(ltrim(upper(ma_qs))) END,
		ma_kh = CASE WHEN ma_kh IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_kh))) END,
		ma_kh2 = CASE WHEN ma_kh2 IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_kh2))) END,
		ma_kh_thue = CASE WHEN ma_kh_thue IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_kh_thue))) END,
		ma_vv_i = CASE WHEN ma_vv_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_vv_i))) END,
		ma_vt = CASE WHEN ma_vt IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_vt))) END,
		ma_phi_i = CASE WHEN ma_phi_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_phi_i))) END,
		ma_px_i = CASE WHEN ma_px_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_px_i))) END,
		ma_bpht_i = CASE WHEN ma_bpht_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_bpht_i))) END,
		ma_td_i = CASE WHEN ma_td_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td_i))) END,
		ma_td2_i = CASE WHEN ma_td2_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td2_i))) END,
		ma_td3_i = CASE WHEN ma_td3_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td3_i))) END,
		ma_td4_i = CASE WHEN ma_td4_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td4_i))) END,
		ma_gd = CASE WHEN isnull(ma_gd, '') = ''  THEN '1' ELSE ma_gd END,
		ma_nt = CASE WHEN isnull(ma_nt, '') = '' THEN @Ma_nt ELSE rtrim(ltrim(upper(ma_nt))) END,
		loai_ct = CASE WHEN isnull(loai_ct, '') = '' THEN '1' ELSE loai_ct END,
		cp_thue_ck = CASE WHEN isnull(cp_thue_ck, '') = '' THEN '1' ELSE cp_thue_ck END,
		ma_dvcs = CASE WHEN isnull(ma_dvcs, '') = '' THEN @Ma_dvcs ELSE rtrim(ltrim(Upper(ma_dvcs))) END,
		so_ct = dbo.PadL(LTRIM(RTRIM(so_ct)), dbo.Fsize('ct00', 'so_ct'), ' '),
		so_ct0 = dbo.PadL(LTRIM(RTRIM(so_ct0)), dbo.Fsize('ct00', 'so_ct0'), ' '),
		--ma_thue_i = CASE WHEN ma_thue_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_thue_i))) END,
		ma_thue = CASE WHEN ma_thue IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_thue))) END,
		ngay_lct = ngay_ct,
		--dien_giaii = CASE WHEN isnull(dien_giaii, '') = '' THEN '' ELSE dien_giaii END,
		dien_giai = CASE WHEN isnull(dien_giai, '') = '' THEN '' ELSE dien_giai END,
		loai_pb = CASE WHEN isnull(loai_pb, '') = ''  THEN '' ELSE loai_pb END,
		ma_ct = 'PNB',
		[date] = @Today,
		[date0] = @Today,
		[time] = @Now,
		[time0] = @Now,
		[user_id] = @User_id,
		[user_id0] = @User_id,
		tk_thue_nk = @tk_thue_nk,
		tk_thue_co = @tk_thue_co
	
	UPDATE a
		SET a.tk_thue_no=b.tk_thue_no
		FROM ImexPNB as a inner join dmthue30 as b on a.ma_thue = b.ma_thue
	
	UPDATE Imexpnb SET gia_nt = ROUND(tien_nt/so_luong, @round_gia_nt) ,
					   gia = ROUND(tien/so_luong, @round_gia)
	WHERE so_luong <> 0
					   
	SELECT DISTINCT LTRIM(so_ct) as so_ct,LTRIM(ma_nt) as ma_nt
	INTO #Tmp_nt
	FROM ImexPNB
	
	UPDATE a
	SET a.ma_nt = (SELECT TOP 1 ma_nt FROM #Tmp_nt b WHERE LTRIM(a.so_ct) = b.so_ct)
	FROM ImexPNB a
	
	UPDATE ImexPNB SET ten_kh = d.ten_kh, dia_chi = d.dia_chi
	FROM ImexPNB i JOIN dmkh d ON i.ma_kh = d.ma_kh

	UPDATE ImexPNB SET ong_ba = d.ong_ba
	FROM ImexPNB i JOIN dmkh d ON i.ma_kh = d.ma_kh
	WHERE isnull(i.ong_ba, '') = ''

	--UPDATE ImexPNB SET thue_suati = d.thue_suat
	--FROM ImexPNB i JOIN dmthue d ON i.ma_thue = d.ma_thue

	UPDATE ImexPNB SET ten_vt = d.ten_vt, dvt = d.dvt
	FROM ImexPNB i JOIN dmvt d ON i.ma_vt = d.ma_vt
	
	UPDATE ImexPNB Set ty_gia = 1, 
						gia_nt = gia 
	WHERE ma_nt = @Ma_nt
						
	--Cập nhật đơn vị tính 1
	UPDATE i SET i.dvt1 = d.dvt
	FROM ImexPNB i JOIN dmvt d ON i.ma_vt = d.ma_vt
	Where ltrim(rtrim(isnull(i.dvt1,''))) = ''
	
	--Cập nhật he_so1, so_luong1
	UPDATE i SET i.he_so1 = case when d.sx = 0 then 0 else d.hs_qd END
	FROM ImexPNB i JOIN v_dmvtdvt d ON i.ma_vt = d.ma_vt and ltrim(rtrim(i.dvt1)) = ltrim(rtrim(d.dvt1))
	DECLARE @Round_SL INT
	SELECT @Round_SL = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_SL'
	
	UPDATE ImexPNB SET so_luong1 = round(isnull(he_so1,0)*isnull(so_luong,0),@Round_SL)

END

--Kiểm tra dữ liệu

GO
CREATE PROCEDURE [dbo].[SmImexPNB];3
	@Xu_ly char(1),
	@Ma_dvcs udt_ma_dvcs
AS
BEGIN
	
	DECLARE @Tally INT
	SET @Ma_dvcs =(SELECT TOP(1) ma_dvcs FROM ImexPNB)
	--SELECT DISTINCT rtrim(ma_kh) as ma_kh,@Ma_dvcs as ma_dvcs FROM ImexPNB where ma_kh not in (select rtrim(ma_kh) from dmkh where ma_dvcs like @Ma_dvcs)
	--SET @Tally = @@RowCount
	SELECT DISTINCT rtrim(ma_kh) as ma_kh FROM ImexPNB where ma_kh not in (select rtrim(ma_kh) from dmkh)
	SET @Tally = @@RowCount
	/*
	SELECT DISTINCT rtrim(a.ma_kh) as ma_kh1, @Ma_dvcs as ma_dvcs 
		FROM ImexPNB a JOIN dmkh b ON rtrim(a.ma_kh) = b.ma_kh
		--where ISNULL(b.ma_dvcs, '') != '' AND b.ma_dvcs != @Ma_dvcs
	SET @Tally = @Tally + @@RowCount
*/

	DECLARE @check_so_ct0 [char](12)
	DECLARE @ma_kh_thue [char](16)
	SET @check_so_ct0 =(select top(1) so_ct0 from ImexPNB)
	SET @check_so_ct0 =ltrim(rtrim(@check_so_ct0))
	SET @ma_kh_thue =(select top(1) ma_kh_thue from ImexPNB)
	SET @ma_kh_thue =ltrim(rtrim(@ma_kh_thue))
	IF(@check_so_ct0='')
		SELECT ma_kh_thue,ma_dvcs FROM ImexPNB WHERE 1=0
	ELSE
	BEGIN
		IF(@ma_kh_thue='')
			UPDATE ImexPNB SET ma_kh_thue = ma_kh
		ELSE
		BEGIN
			--SELECT DISTINCT rtrim(ma_kh_thue) as ma_kh_thue,@Ma_dvcs as ma_dvcs FROM ImexPNB where ma_kh_thue not in (select rtrim(ma_kh) from dmkh where ma_dvcs like @Ma_dvcs)
			SELECT DISTINCT rtrim(ma_kh_thue) as ma_kh_thue FROM ImexPNB where ma_kh_thue not in (select rtrim(ma_kh) from dmkh)
			--where ISNULL(a.ma_dvcs, '') !='' AND a.ma_dvcs != b.ma_dvcs
			SET @Tally = @Tally + @@RowCount
			/*
			SELECT DISTINCT rtrim(ma_kh) as ma_kh FROM ImexPNB where ma_kh not in (select rtrim(ma_kh) from dmkh)
			SET @Tally = @@RowCount
	
			SELECT DISTINCT rtrim(a.ma_kh_thue) as ma_kh_thue, @Ma_dvcs as ma_dvcs 
			FROM ImexPNB a JOIN dmkh b ON rtrim(a.ma_kh_thue) = b.ma_kh
			where ISNULL(b.ma_dvcs, '') != '' AND b.ma_dvcs != @Ma_dvcs
			SET @Tally = @Tally + @@RowCount
			*/
		END	
	END
	
	SELECT i.ma_nx, d.ten_tk FROM ImexPNB i LEFT JOIN dmtk d ON i.ma_nx = d.tk
	EXCEPT
	SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1

	SET @Tally = @Tally + @@RowCount


	UPDATE a
	SET a.loai_pb = 1
	FROM ImexPNB as a
	WHERE ABS(a.t_cp) + ABS(a.t_cp_nt) = 0
	
	DECLARE @loai_pb char(1)
	SET @loai_pb=''
	SET @loai_pb=(SELECT TOP(1) ltrim(rtrim(loai_pb)) FROM ImexPNB)
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.so_ct ORDER BY a.so_ct) stt_hd_thue, a.* 
		FROM ImexPNB a
	)
	UPDATE a SET loai_pb =(select top(1)loai_pb from CTE b where b.stt_hd_thue =1 AND a.so_ct = b.so_ct)
	FROM ImexPNB a
	
	;WITH CTA
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.so_ct ORDER BY a.so_ct) stt_hd_thue, a.* 
		FROM ImexPNB a
	)
	UPDATE a SET ma_kh2 =(select top(1)ma_kh2 from CTA b where b.stt_hd_thue =1 AND a.so_ct = b.so_ct)
	FROM ImexPNB a
	
	IF(@loai_pb='')
	BEGIN
		SELECT DISTINCT loai_pb FROM ImexPNB WHERE ISNULL(loai_pb,'')=''
	END
	ELSE
	IF(@loai_pb!='1' OR @loai_pb!='2')
	BEGIN
		SELECT DISTINCT loai_pb FROM ImexPNB WHERE loai_pb NOT IN('1','2')
		SET @Tally = @Tally + @@RowCount
	END
	
	---cp_thue_ck
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY a.so_ct ORDER BY a.so_ct) cp_thue_ck_stt, a.* 
		FROM ImexPNB a
	)
	UPDATE a SET cp_thue_ck =(SELECT TOP 1 cp_thue_ck FROM CTE b WHERE b.cp_thue_ck_stt =1 AND a.so_ct = b.so_ct)
	FROM ImexPNB a
	
	SELECT cp_thue_ck FROM ImexPNB WHERE cp_thue_ck not in('0','1')
	SET @Tally = @Tally + @@RowCount
	
	--SELECT i.tk_ck, d.ten_tk FROM ImexPNB i Left JOIN dmtk d ON i.tk_ck = d.tk WHERE isnull(ck, 0) <> 0
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
	--SELECT i.tk_thue_no, d.ten_tk FROM ImexPNB i Left JOIN dmtk d ON i.tk_thue_no = d.tk WHERE isnull(ABS(t_thue_nt) + ABS(t_thue) + ABS(ma_ms), 0) <> 0
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
	DECLARE @ma_thck udt_ma_thck
	SET @ma_thck=''
	SET @ma_thck =(SELECT TOP(1) ma_thck FROM ImexPNB)
	SET @ma_thck =ltrim(rtrim(@ma_thck))
	IF(@ma_thck='')
	BEGIN
		SELECT ma_thck FROM dmthck WHERE 1=0
	END
	ELSE
	BEGIN
		SELECT DISTINCT ltrim(rtrim(ma_thck)) as ma_thck FROM ImexPNB WHERE ltrim(rtrim(ma_thck)) !='' and ma_thck NOT IN (SELECT ltrim(rtrim(ma_thck)) FROM dmthck)
		SET @Tally = @Tally + @@RowCount
	END
	SELECT DISTINCT ma_kho, ma_dvcs 
	FROM ImexPNB 
	WHERE   rtrim(ltrim(ma_kho)) + rtrim(ltrim(ma_dvcs)) not in (SELECT rtrim(ltrim(ma_kho)) + rtrim(ltrim(ma_dvcs)) FROM dmkho)
	SET @Tally = @Tally + @@RowCount
	
	SELECT DISTINCT ma_kho_thue, ma_dvcs 
	FROM ImexPNB 
	WHERE ltrim(rtrim(ma_kho_thue)) !='' AND  rtrim(ltrim(ma_kho_thue)) + rtrim(ltrim(ma_dvcs)) NOT IN (SELECT rtrim(ltrim(ma_kho)) + rtrim(ltrim(ma_dvcs)) FROM dmkho)
	SET @Tally = @Tally + @@RowCount
	
	SELECT DISTINCT ma_qs FROM ImexPNB
	EXCEPT
	SELECT ma_qs FROM dmqs WHERE ma_cts LIKE '%PNB%'
	SET @Tally = @Tally + @@RowCount
	/*
	--Những c.từ có ngày khác nhau
	select ngay_ct, so_ct, ma_qs
	into #tb_tmp__A
	from ImexPNB
	group by ngay_ct, so_ct, ma_qs
	
	select so_ct as so_ct_khac_ngay, ma_qs, COUNT(*) as lan
	from #tb_tmp__A
	group by so_ct, ma_qs
	having COUNT(*) > 1
	SET @Tally = @Tally + @@RowCount
	*/
	IF(@Xu_ly = '0') --ko cho trùng số c.từ --> Phải kiểm tra c.từ đã có chưa rồi đưa ra cảnh báo
	BEGIN
		SELECT DISTINCT i.so_ct, i.ma_qs, i.ngay_ct
		FROM ImexPNB i JOIN ph72 p ON i.ma_qs = p.ma_qs AND rtrim(ltrim(i.so_ct)) = rtrim(ltrim(p.so_ct)) AND rtrim(ltrim(i.ngay_ct)) = rtrim(ltrim(p.ngay_ct))
		SET @Tally = @Tally + @@RowCount
	END
	SELECT DISTINCT ma_gd FROM ImexPNB 
		WHERE 1 = 0 
			--AND ma_gd not in (select ma_gd from dmmagd where [status] <> 0 and ma_ct LIKE '%PNB%')
	SET @Tally = @Tally + @@RowCount

	SELECT ngay_ct FROM ImexPNB WHERE ngay_ct < (SELECT ngay_ky1 FROM dmstt)
	SET @Tally = @Tally + @@RowCount
	
	
	---------CỤC THUẾ
				--PRINT N'CỤC THUẾ'
				SELECT i.tk_thue_no, d.ten_tk into #Tmp_tk_thue_no FROM ImexPNB i Left JOIN dmtk d ON i.tk_thue_no = d.tk WHERE isnull(ABS(t_thue_nt) + ABS(t_thue) + ABS(ma_ms), 0) <> 0
				EXCEPT
				SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
				--SET @Tally = @Tally + @@RowCount
				DECLARE @count_tk_thue_no int
				SET @count_tk_thue_no=(select COUNT(*) from #Tmp_tk_thue_no)
				IF(@count_tk_thue_no=0)
				BEGIN
					DECLARE @tk_cong_no int
					SET @tk_cong_no = (SELECT tk_cn FROM dmtk WHERE tk=(SELECT TOP(1) tk_thue_no FROM ImexPNB))
					IF(@tk_cong_no=1)
						BEGIN
							SELECT DISTINCT rtrim(ma_kh2) as ma_kh2 FROM ImexPNB where ma_kh2 not in (select rtrim(ma_kh) from dmkh)
							SET @Tally = @Tally + @@RowCount
						END
				END	
							
	--	end
	------MẪU HĐ
	DECLARE @kh_mau_hd udt_ky_hieu_mau_hd
	SET @kh_mau_hd=''
	SET @kh_mau_hd =(select top(1) kh_mau_hd from ImexPNB)
	SET @kh_mau_hd =ltrim(rtrim(@kh_mau_hd))
	IF(@kh_mau_hd='')
	BEGIN
		SELECT kh_mau_hd FROM dmmauhd30 WHERE 1=0
		SET @Tally = @Tally + @@RowCount
	END
	ELSE
	BEGIN
		SELECT DISTINCT rtrim(kh_mau_hd) as kh_mau_hd FROM ImexPNB where kh_mau_hd not in (select rtrim(kh_mau_hd) from dmmauhd30)
		SET @Tally = @Tally + @@RowCount
	END
	
	--Kiểm tra thuế đầu vào (Tab thuế)- Option 0&1 - Không kiểm tra | 2 - Kiểm tra không cho lưu
	DECLARE @check_thue nvarchar(1)
	SET @check_thue=(select value from options where name='M_CHK_HD_VAO')
	DECLARE @ma_ms [char](8)
	SET @ma_ms=(select top(1) ma_ms from ImexPNB)
	SET @ma_ms =(ltrim(rtrim(@ma_ms)))
	IF(@ma_ms='')
	BEGIN
		SELECT so_ct0 FROM ImexPNB WHERE 1=0
		SET @Tally = @Tally + @@RowCount
		BEGIN
			IF EXISTS(SELECT 1 from ImexPNB where isnull(so_ct0,'')<>'')
			BEGIN
				SELECT so_ct0,ma_ms into #Tmp1 from ImexPNB WHERE 1=0
				INSERT INTO #Tmp1
				SELECT DISTINCT so_ct0,ma_ms FROM ImexPNB WHERE isnull(ltrim(ma_ms),'')='' and LTRIM(so_ct0) in(SELECT DISTINCT LTRIM(so_ct0) FROM ImexPNB)
				SELECT ma_ms from #Tmp1
				SET @Tally = @Tally + @@RowCount
			END
		END
	END
	ELSE
		BEGIN
			IF @check_thue='2'
				BEGIN
					BEGIN
						SELECT so_ct, so_ct0,ngay_ct0
						INTO #tb_tmpHD
						FROM ImexPNB
						GROUP BY so_ct, so_ct0,ngay_ct0
						;WITH CTE
						AS
						(
							SELECT ROW_NUMBER() OVER(PARTITION BY a.so_ct0 ORDER BY a.so_ct,a.so_ct0,a.ngay_ct0) stt_hd_thue, a.* 
							FROM #tb_tmpHD a
							WHERE ltrim(a.so_ct0)<>''
						)
						SELECT * FROM CTE WHERE stt_hd_thue > 1
						SET @Tally = @Tally + @@RowCount
					END
					SELECT DISTINCT i.so_ct0
					FROM ImexPNB i JOIN ct72GT p ON rtrim(ltrim(i.so_ct0)) = rtrim(ltrim(p.so_ct0)) AND rtrim(ltrim(i.ngay_ct0)) = rtrim(ltrim(p.ngay_ct0))
					SET @Tally = @Tally + @@RowCount
				END
	END
	IF(@ma_ms!='')
	BEGIN
		SELECT DISTINCT rtrim(ma_ms) as ma_ms FROM ImexPNB where ma_ms not in (SELECT rtrim(ma_ms) FROM dmms) and ma_ms !=''
		SET @Tally = @Tally + @@RowCount
	END
	--SET @Tally = @Tally + @@RowCount
	
	--SELECT i.tk_thue_i, d.ten_tk FROM ImexPNB i LEFT JOIN dmtk d ON i.tk_thue_i = d.tk
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
	
	--SET @Tally = @Tally + @@RowCount
	SELECT DISTINCT ma_nt FROM ImexPNB where rtrim(ma_nt) not in (select rtrim(ma_nt) from dmnt)
	SET @Tally = @Tally + @@RowCount	
	
	SELECT DISTINCT ma_vt FROM ImexPNB where rtrim(ma_vt) not in (select rtrim(ma_vt) from dmvt)
	SET @Tally = @Tally + @@RowCount	
	
	SELECT ma_dvcs FROM ImexPNB where rtrim(ltrim(ma_dvcs)) not in (select rtrim(ltrim(ma_dvcs)) from dmdvcs)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_vv_i FROM ImexPNB where rtrim(ma_vv_i) <> '' and rtrim(ma_vv_i) not in (select rtrim(ma_vv) from dmvv)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_phi_i FROM ImexPNB where rtrim(ma_phi_i) <> '' and rtrim(ma_phi_i) not in (select rtrim(ma_phi) from dmphi)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_px_i FROM ImexPNB where rtrim(ma_px_i) <> '' and rtrim(ma_px_i) not in (select rtrim(ma_px) from dmpx)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_bpht_i FROM ImexPNB where rtrim(ma_bpht_i) <> '' and rtrim(ma_bpht_i) not in (select rtrim(ma_bpht) from dmbpht)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_td_i FROM ImexPNB where rtrim(ma_td_i) <> '' and rtrim(ma_td_i) not in (select rtrim(ma_td_i) from dmtd)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_td2_i FROM ImexPNB where rtrim(ma_td2_i) <> '' and rtrim(ma_td2_i) not in (select rtrim(ma_td) from dmtd2)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_td3_i FROM ImexPNB where rtrim(ma_td3_i) <> '' and rtrim(ma_td3_i) not in (select rtrim(ma_td) from dmtd3)
	SET @Tally = @Tally + @@RowCount
	
	SELECT ma_thue FROM ImexPNB where rtrim(ma_thue) <> '' and rtrim(ma_thue) not in (select rtrim(ma_thue) from dmthue30)
	SET @Tally = @Tally + @@RowCount
	
	SELECT DISTINCT ngay_ct as ngay_ct_ks FROM ImexPNB 
	WHERE ngay_ct <= (select ngay_ks from dmstt) or ngay_ct <= (select ngay_ks from dmct where ma_ct = 'PNB')
	SET @Tally = @Tally + @@RowCount
	
	--Kiểm tra dvt1 không nằm trong danh mục vật tư
	SELECT dvt1, ma_vt FROM ImexPNB where ltrim(rtrim(dvt1)) <> '' AND ltrim(rtrim(ma_vt)) + ltrim(rtrim(dvt1)) not in (select ltrim(rtrim(ma_vt)) + ltrim(rtrim(dvt1)) from dbo.v_dmvtdvt)
	SET @Tally = @Tally + @@RowCount
	
	SELECT @Tally
	RETURN @Tally
END

--Đánh stt_rec

GO
CREATE PROCEDURE [dbo].[SmImexPNB];4
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Ws_Id varchar(3)
	SELECT TOP 1 @Ws_Id = RTRIM(Value)
	FROM options
	WHERE RTRIM(name) = 'M_WS_ID'

	SET @Ws_Id = 'B'
	
	SELECT DISTINCT identity(int, 1, 1) as stt, ma_qs, rtrim(ltrim(so_ct)) as so_ct
	INTO #ImexPNB_tmp
	FROM ImexPNB
	ORDER BY so_ct
	select * from  #ImexPNB_tmp
	SELECT udt_stt_rec as stt_rec INTO #Tmp FROM udt

	DECLARE @Count INT, @No INT, @Stt_rec udt_para_ma_dm, @so_ct_1 udt_para_ma_dm, @ma_qs_1 udt_para_ma_dm, @ngay_ct_1 udt_ngay_ct
	SELECT @Count = count(*) FROM #ImexPNB_tmp
	SET @No = 1
	WHILE @No <= @Count
	BEGIN
		DELETE #Tmp
		
		SELECT @so_ct_1 = so_ct, @ma_qs_1 = ma_qs
		FROM #ImexPNB_tmp
		WHERE stt = @No
		
		INSERT INTO #Tmp EXEC dbo.GetSttRec 'PNB', @Ws_Id
		SELECT @Stt_rec = Stt_rec FROM #Tmp
		
		DELETE FROM ph72 WHERE stt_rec = @stt_rec
		UPDATE ImexPNB SET stt_rec = @stt_rec where rtrim(ltrim(so_ct)) = rtrim(ltrim(@so_ct_1)) and rtrim(ltrim(ma_qs)) = rtrim(ltrim(@ma_qs_1))
		
		SET @No = @No + 1
		
	END
	DECLARE @max_length int;
	SELECT @max_length = character_maximum_length
	FROM information_schema.columns
	where domain_name = 'udt_stt_rec0'
	
	;WITH CTE21
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION by ma_qs, so_ct ORDER by stt) AS stt0,
		   stt_rec, stt_rec0, ma_qs, so_ct
	FROM ImexPNB
	)
	UPDATE CTE21 SET Stt_rec0 = dbo.PadL(LTRIM(STR(Stt0)), 4, '0')
	
	DROP TABLE #Tmp
	DROP TABLE #ImexPNB_tmp

END

--Tạo phiếu: insert ph, ct rồi POST

GO
CREATE PROCEDURE [dbo].[SmImexPNB];10
	@Stt_rec udt_para_ma_dm
AS
BEGIN
	-- 1.PH
	DECLARE @Ma_nt udt_ma_ct, @Ma_nt2 udt_ma_ct
	
	SELECT TOP 1 @Ma_nt = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt IS NULL SET @Ma_nt = 'VND'
	
	DECLARE @round INT, @round_nt INT, @round_gia INT, @round_gia_nt INT
	SELECT TOP 1 @round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT TOP 1 @round_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	SELECT TOP 1 @round_gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT TOP 1 @round_gia_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	
	SELECT @Ma_nt2 = ma_nt from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	UPDATE ImexPNB
	SET t_cp=(select top(1) t_cp from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))),
	t_cp_nt=(select top(1) t_cp_nt from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))),
	loai_pb=(select top(1) loai_pb from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	INSERT INTO ph72(stt_rec, ngay_ct, ngay_lct, so_ct, so_ct0, so_seri0, tk_i,
					ma_kh, ong_ba, dia_chi, ma_qs, ma_gd, loai_pb,
					ma_nx, ma_nt, ty_gia, ty_giaf,
					dien_giai, ma_dvcs,
					t_so_luong,
					t_tien_nt0,t_tien0,
					t_tien_nt, t_tien,
					t_nk_nt, t_nk,	
					t_cp_nt, t_cp,
					t_tt_nt, t_tt, 
					tk_thue_nk,
					t_thue_nt, t_thue,
					tk_thue_no,cp_thue_ck,
					tk_thue_co,					
					ma_ct, [status],
					sua_tien,ma_thck,
					date, time, [user_id], date0, time0, [user_id0],
					tk_thue_db, t_db, t_db_nt)
	SELECT stt_rec, max(ngay_ct), max(ngay_ct), max(so_ct), max(so_ct0), max(so_seri0), max(ma_nx),
			MAX(ma_kh), MAX(ong_ba), max(dia_chi), MAX(ma_qs), '1', MAX(loai_pb),
			MAX(ma_nx), MAX(ma_nt), Max(ty_gia), Max(ty_gia),
			MAX(dien_giai), MAX(ma_dvcs),
			SUM(so_luong),
			SUM(CASE WHEN ma_nt = @Ma_nt THEN tien0 ELSE tien_nt0 END),SUM(tien0), 
			SUM(CASE WHEN ma_nt = @Ma_nt THEN tien ELSE tien_nt END),SUM(tien), 	
			SUM(CASE WHEN ma_nt = @Ma_nt THEN nk ELSE nk_nt END),SUM(nk),			
			MAX(CASE WHEN ma_nt = @Ma_nt THEN t_cp ELSE t_cp_nt END),MAX(t_cp), 
			SUM(CASE WHEN ma_nt = @Ma_nt THEN t_tt ELSE t_tt_nt END),SUM(t_tt), 
			MAX(tk_thue_nk),
			SUM(CASE WHEN ma_nt = @Ma_nt THEN t_thue ELSE t_thue_nt END),SUM(t_thue), 
			MAX(tk_thue_no),MAX(cp_thue_ck),
			MAX(tk_thue_co),
			max(ma_ct), '2',
			1,MAX(ma_thck),
			MAX([date]), MAX([time]), MAX([user_id]), MAX(date0), MAX(time0), MAX([user_id0]),
			MAX(tk_thue_db), SUM(db), 0
	FROM ImexPNB
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	GROUP BY stt_rec
	
	
	--TEST
	--172107101256 Nếu tab thuế không có mã ms không có số hđ xóa luôn tiền tab thuế
	IF EXISTS(SELECT 1 FROM ImexPNB WHERE abs(ma_ms)>0 and isnull(so_ct0,'')!='' AND rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	BEGIN
		PRINT 'FFFF'
	END
	ELSE
	BEGIN
		UPDATE ph72
		SET t_thue=0,t_thue_nt=0
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	END

		 
	-- 2.CT
	INSERT INTO ct72 (
			so_ct, ngay_ct, ma_vt, ma_kho_i, so_luong, 
			thue, thue_nt,
			ts_nk, nk, nk_nt,	
			gia0,gia_nt0,
			tien,tien_nt,
			tien0,tien_nt0,
			ma_vv_i, ma_phi_i,tk_thue_i,
			ma_px_i, ma_bpht_i, ma_td_i, ma_td2_i, ma_td3_i,
			dvt1, he_so1, so_luong1,
			stt_rec, stt_rec0,
			ma_ct,
			gia1, gia_nt1,tien1,tien_nt1, ts_db, db, db_nt)
	SELECT so_ct, ngay_ct, ma_vt, ma_kho, so_luong,
			thue,CASE WHEN ma_nt = @Ma_nt THEN thue ELSE thue_nt END,
			ts_nk,
		    nk,CASE WHEN ma_nt = @Ma_nt THEN nk ELSE nk_nt END,
			gia0,CASE WHEN ma_nt = @Ma_nt THEN gia0 ELSE gia_nt0 END,
			tien,CASE WHEN ma_nt = @Ma_nt THEN tien ELSE tien_nt END,
			tien0,CASE WHEN ma_nt = @Ma_nt THEN tien0 ELSE tien_nt0 END,
			ma_vv_i, ma_phi_i,tk_thue_i,
			ma_px_i, ma_bpht_i, ma_td_i, ma_td2_i, ma_td3_i,
			dvt1, he_so1, so_luong1,
			stt_rec, stt_rec0, 
			'PNB',
			gia1, gia1, tien1, tien1, ts_db, db, db*0 as db_nt
		 FROM ImexPNB 
	
	UPDATE CT72
		SET gia_nt2 = isnull(gia_nt0,0) + CASE WHEN isnull(so_luong,0) = 0 THEN 0 ELSE ROUND((nk_nt + db_nt)/so_luong,@round_gia_nt) END,
			gia2 = isnull(gia0,0) + CASE WHEN isnull(so_luong,0) = 0 THEN 0 ELSE ROUND((nk + db)/so_luong,@round_gia) END
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	UPDATE CT72	SET gia2 = gia_nt2 
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND ISNULL(@Ma_nt2,@Ma_nt) = @Ma_nt
		
	-- THUẾ
	DECLARE @MAX_STT_REC CHAR(4)
	SET @MAX_STT_REC=(SELECT MAX(stt_rec0) from ImexPNB where rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	
	
	--update ct72
	--	SET tien_nt = tien_nt + cp_nt,
	--		tien  = tien + cp
	--	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	
	
	INSERT INTO ct72GT(mau_bc,stt_rec,stt_rec0, ma_nt, ty_gia, ty_giaf
	,ma_ct,ngay_ct,so_ct,ngay_ct0,so_ct0,so_seri0,
	ten_vt,
	kh_mau_hd,ma_kho,ma_kh2,
	so_luong,
	gia_nt,
	gia,
	ma_kh,ma_vv,
	t_tien_nt,t_tien,
	ma_thue,thue_suat,t_thue_nt,t_thue,
	--t_tt,t_tt_nt,
	tk_thue_no,ma_ms,ten_kh,ghi_chu,loai_hd, tk_du)
	SELECT '0',stt_rec,dbo.PadL(LTRIM(STR(@MAX_STT_REC+1)), 4, '0'), ma_nt, ty_gia, ty_gia,
	'PNB',ngay_ct,so_ct,ngay_ct0,so_ct0,so_seri0,
	(select ten_vt from dmvt where ma_vt =(select top(1) ma_vt from ct72 where RTRIM(stt_rec0)='0001' AND rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))),
	kh_mau_hd,ma_kho_thue,ma_kh2,
	CASE WHEN (SELECT hd_ck from dmms where ma_ms=(select top(1) ma_ms from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))))=0 THEN so_luong_hdthue ELSE 0 END,
	CASE WHEN (SELECT hd_ck from dmms where ma_ms=(select top(1) ma_ms from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))))=0 THEN CASE WHEN ma_nt = @Ma_nt THEN gia_hdthue ELSE gia_hdthue_nt END ELSE 0 END,
	CASE WHEN (SELECT hd_ck from dmms where ma_ms=(select top(1) ma_ms from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))))=0 THEN gia_hdthue ELSE 0 END, 
	ma_kh_thue,ma_vv_i,
	CASE WHEN ma_nt = @Ma_nt THEN t_tien ELSE t_tien_nt END,t_tien,
	ma_thue_thue,thue_suat_thue,CASE WHEN ma_nt = @Ma_nt THEN t_thue_thue ELSE 0 END, t_thue_thue,
	--t_tt,CASE WHEN ma_nt = @Ma_nt THEN t_tt ELSE t_tt_nt END,
	tk_thue_no_thue,ma_ms,ten_kh_thue,ghi_chu,loai_hd, tk_du_thue
	FROM ImexPNB 
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))

	
	--Sửa chi phí
	UPDATE ImexPNB
	SET t_cp_nt=CASE WHEN ma_nt = @Ma_nt THEN t_cp ELSE t_cp_nt END,
	tien_nt0=CASE WHEN ma_nt = @Ma_nt THEN tien0 ELSE tien_nt0 END,
	gia_nt0=CASE WHEN ma_nt = @Ma_nt THEN gia0 ELSE gia_nt0 END

	UPDATE a
	SET
	a.ma_so_thue=b.ma_so_thue,
	a.ten_kh=b.ten_kh,
	a.dia_chi=b.dia_chi
	from ct72GT as a inner join dmkh as b on a.ma_kh=b.ma_kh
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE a
	SET
	a.ma_so_thue=b.ma_so_thue
	FROM ph72 as a inner join dmkh as b on a.ma_kh=b.ma_kh
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE a
	SET a.tk_thue_no = b.tk_thue_no
	FROM ct72GT as a inner join dmthue30 as b on a.ma_thue=b.ma_thue
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	--ma_kho_thue
	IF EXISTS( select 1 from ImexPNB where abs(ma_ms)>0 and isnull(so_ct0,'')!='' AND rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	BEGIN
		PRINT 'FFFF'
		DECLARE @ma_kho_thue [char](16)
		SET @ma_kho_thue=(SELECT TOP(1) ma_kho_thue from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
		IF(ISNULL(@ma_kho_thue,'')='')
		BEGIN
		update a
		SET a.ma_kho=(select top(1) ma_kho from ImexPNB)
		FROM ct72gt as a
		WHERE rtrim(ltrim(a.stt_rec))=rtrim(ltrim(@Stt_rec))
		END
	END
	
	--UPDATE ct72GT
	--SET tk_du=(select top(1) ma_nx from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	
	DECLARE @han_tt [numeric](3, 0)
	DECLARE @han_tt1 [numeric](3, 0)
	SET @han_tt = 0
	SET @han_tt1 = 0
	SET @han_tt = (select top(1) han_tt from ImexPNB)
	SET @han_tt1 = (select top(1) han_tt from ImexPNB)
	IF(@han_tt=0)
	BEGIN
		--Xét mã thck
		IF EXISTS(select ma_thck from dmthck where ma_thck=(select top(1) ma_thck from ImexPNB))
		BEGIN
			--Nếu tồn tại thck
			SET @han_tt = (select han_tt from dmthck where ma_thck =(select top(1) ma_thck from ImexPNB))
		END
	END
	IF(@han_tt1=0 AND @han_tt <>0)
	BEGIN
		UPDATE ct72gt
		SET han_tt=@han_tt
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
		
		UPDATE ph72
		SET han_tt=@han_tt
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	END
	ELSE IF(@han_tt1<>0)
	BEGIN
		UPDATE ct72gt
		SET han_tt=@han_tt1
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	END

	UPDATE ct72GT
	SET ma_so_thue = CASE WHEN isnull(ltrim(rtrim(ma_so_thue)), '') = ''  THEN (select top(1) ma_so_thue from ImexPNB where ma_kh_thue=(select top(1) ma_kh_thue from ImexPNB where rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))) ELSE ma_so_thue END
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec));
	
	SELECT max(stt_rec) as stt_rec,sum(t_tien_nt) as t_tien_nt,sum(t_tien) as t_tien,sum(t_thue_nt) as t_thue_nt,sum(t_thue) as t_thue--,sum(t_tt_nt) as t_tt_nt,sum(t_tt) as t_tt
	INTO #tmpct72GT
	FROM ct72GT as a
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE a
	SET
	a.t_tien_nt=b.t_tien_nt,
	a.t_tien=b.t_tien,
	a.t_thue_nt = b.t_thue_nt,
	a.t_thue = b.t_thue--,
	--a.t_tt_nt = b.t_tt_nt,
	--a.t_tt = b.t_tt
	FROM ct72GT as a inner join #tmpct72GT as b on a.stt_rec=b.stt_rec
	
	--tk_vt
	UPDATE a
	SET a.tk_vt=b.tk_vt
	FROM ct72 as a inner join dmvt as b on rtrim(ltrim(a.ma_vt))=rtrim(ltrim(b.ma_vt))
	
	--PHÂN BỔ TAB CHI PHÍ	
		DECLARE @tong_cp udt_tien = 0,
		@tong_cp_nt udt_tien_nt = 0,
		@tong_sl udt_so_luong = 0,
		@tong_tien udt_tien = 0, @tong_tien_nt udt_tien_nt = 0,
		@cp_temp udt_tien = 0,@cp_nt_temp udt_tien_nt = 0,
		@cp udt_tien = 0,@cp_nt udt_tien_nt = 0,
		@ty_gia udt_ty_gia = 0,
		@loai_pb [char](1)=1
	
		select @loai_pb=(select top(1) loai_pb from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
		select @tong_cp=(select top(1) t_cp from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
		select @tong_cp_nt=(select top(1) t_cp_nt from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
		select @ty_gia=(select top(1) ty_gia from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	
		DECLARE @M_ROUND_NT int,
		@M_ROUND int,
		@M_ROUND_GIA int,
		@M_ROUND_GIA_NT int
	
		SELECT @M_ROUND_NT=(SELECT value from sysvar where name='M_ROUND_NT')
		SELECT @M_ROUND=(SELECT value from sysvar where name='M_ROUND')
	
		SELECT @M_ROUND_GIA=(SELECT value from sysvar where name='M_ROUND_GIA')
		SELECT @M_ROUND_GIA_NT=(SELECT value from sysvar where name='M_ROUND_GIA_NT')
		print '========>>@loai_pb'+ str(@loai_pb)
		IF(@loai_pb=1)
		BEGIN
			select @tong_tien=(select SUM(tien0) from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
			select @tong_tien_nt=(select SUM(tien_nt0) from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
			DECLARE
			@tien udt_tien = 0,
			@tien_nt udt_tien_nt = 0,
			@gia0 udt_gia = 0,
			@gia_nt0 udt_gia_nt = 0,
			@so_luong udt_so_luong = 0
			DECLARE @i_index INT
			SET @i_index=1
			WHILE(@i_index<=(select COUNT(stt_rec0) from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))))
			BEGIN
				select @tien=(select top(1) tien0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END)
				select @tien_nt=(select top(1) tien_nt0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END)
				--select @gia0=(select top(1) gia0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END)
				--select @gia_nt0=(select top(1) gia_nt0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END)
				--select @so_luong=(select top(1) so_luong from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END)
            
            IF((SELECT top(1) ma_nt from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))) != @Ma_nt)
            BEGIN
				IF(@tien_nt=0)
					IF(@tong_tien=0)
						SET @cp_nt=0
					ELSE
					BEGIN
						SET @cp_nt=	ROUND((@tien/@tong_tien)*@tong_cp_nt,@M_ROUND_NT)
					END
				ELSE
				BEGIN
					SET @cp_nt=	ROUND((@tien_nt/@tong_tien_nt)*@tong_cp_nt,@M_ROUND_NT)
				END	
            END
            ELSE
            BEGIN
				IF(@tong_tien_nt=0)
					SET @cp_nt=0
				ELSE
				BEGIN
					SET @cp_nt=	ROUND((@tien_nt/@tong_tien_nt)*@tong_cp_nt,@M_ROUND_NT)
				END
            END
            IF(@cp_nt!=0)
            BEGIN
				SET @cp=ROUND(@cp_nt*@ty_gia,@M_ROUND)
            END
            ELSE
            BEGIN
				IF(@tong_tien_nt!=0)
					set @cp=ROUND((@tien_nt/@tong_tien_nt)*@tong_cp,@M_ROUND)
				ELSE IF(@tong_tien != 0)
					set @cp=ROUND((@tien/@tong_tien)*@tong_cp,@M_ROUND)
				ELSE
					SET @cp=0	
            END
            
            UPDATE a set a.cp=@cp, a.cp_nt=@cp_nt
			FROM ct72 as a
			WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(a.stt_rec0))=CASE WHEN @i_index <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index)))) END	
			
			IF(@cp IS NOT NULL)
			SET @cp_temp = @cp_temp+@cp
			
			IF(@cp_nt IS NOT NULL)
            SET @cp_nt_temp =@cp_nt_temp+ @cp_nt
            
			SET @i_index = @i_index + 1
		END		
	END
	IF(@loai_pb=2)
	BEGIN
		select @tong_sl=(select SUM(so_luong) from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
		DECLARE
		@sl udt_so_luong = 0,
		@gia0_1 udt_gia = 0,
		@gia_nt0_1 udt_gia_nt = 0,
		@tien_1 udt_tien = 0,
		@tien_nt_1 udt_tien_nt = 0
		
		DECLARE @i_index_ INT
		SET @i_index_=1
		WHILE(@i_index_<=(select COUNT(stt_rec0) from imexPNB))
		BEGIN
			select @sl=(select top(1) so_luong from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index_ <10 THEN CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END)
			select @gia0_1=(select top(1) gia0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END)
			select @gia_nt0_1=(select top(1) gia_nt0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END)
			select @tien_1=(select top(1) tien0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END)
			select @tien_nt_1=(select top(1) tien_nt0 from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END)
			
			SET @cp_nt= CASE WHEN @tong_sl =0 THEN 0 ELSE ROUND((@sl/@tong_sl)*@tong_cp_nt,@M_ROUND_NT) END
			IF(@cp_nt = 0)
				SET @cp= ROUND((@sl/@tong_sl)*@tong_cp,@M_ROUND)
			ELSE
				SET @cp= ROUND(@cp_nt*@ty_gia,@M_ROUND)
				
			IF(@sl!=0)
			BEGIN
				IF(@sl IS NOT NULL AND @cp IS NOT NULL)
				UPDATE a
				SET
				a.cp=@cp,
				a.cp_nt=@cp_nt
				FROM ct72 as a
				WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(a.stt_rec0))=CASE WHEN @i_index_ <10 THEN ('00'+LTRIM(RTRIM(STR(@i_index_)))) ELSE ('0'+LTRIM(RTRIM(STR(@i_index_)))) END
			END	
			
			if(@cp IS NOT NULL)
			set @cp_temp = @cp_temp+@cp
			
			IF(@cp_nt IS NOT NULL)
            SET @cp_nt_temp =@cp_nt_temp+ @cp_nt
            
			SET @i_index_ = @i_index_ + 1
		END	
	END
	IF(@loai_pb=2 OR @loai_pb=1)
	BEGIN
		UPDATE a
		SET a.cp=a.cp+(@tong_cp-@cp_temp),
		a.cp_nt=a.cp_nt+(@tong_cp_nt-@cp_nt_temp)
		FROM ct72 as a
		WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) AND ltrim(stt_rec0)='0001'
		
		UPDATE ct72
		SET tien=cp+tien0,
		tien_nt=cp_nt+tien_nt0,
		gia=gia0,
		gia_nt=gia_nt0
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))

	END
	--END
	--TIỀN THUẾ CT72
	DECLARE @M_ROUND_NT_ int,
	@M_ROUND_ int,
	@M_ROUND_GIA_NT_ int,
	@M_ROUND_GIA_ int
	
	DECLARE @cp_thue_ck_ char(1)
	SET @cp_thue_ck_ =(select top(1)cp_thue_ck from ImexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	SELECT @M_ROUND_NT_=(SELECT value from sysvar where name='M_ROUND_NT')
	SELECT @M_ROUND_=(SELECT value from sysvar where name='M_ROUND')
	
	SELECT @M_ROUND_GIA_NT_=(SELECT value from sysvar where name='M_ROUND_GIA_NT')
	SELECT @M_ROUND_GIA_=(SELECT value from sysvar where name='M_ROUND_GIA')
	
	
	DECLARE
	@x_tong_thue_nt udt_tien_nt = 0,@x_tong_thue udt_tien = 0,
	@x_tong_tien_nt0 udt_tien_nt = 0,@x_tong_tien0 udt_tien = 0,
	@x_tong_cp_nt udt_tien_nt = 0,@x_tong_cp udt_tien = 0,
	@x_cp_nt [numeric](16, 2)=0,@x_cp udt_tien = 0,
	@x_tien_nt0 [numeric](16, 2)=0,@x_tien0 udt_tien = 0,
	@x_thue_nt [numeric](16, 2)=0,@x_thue udt_tien = 0,
	@x_thue_nt_temp [numeric](16, 2)=0,@x_thue_temp udt_tien = 0,
	@x_ty_gia udt_ty_gia = 0
	
	select @x_ty_gia=(select top(1) ty_gia FROM imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	select @x_tong_thue_nt=(select top(1) t_thue_nt FROM ph72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	select @x_tong_thue=(select top(1) t_thue FROM ph72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	
	select @x_tong_tien_nt0=(select SUM(tien_nt0) FROM ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	select @x_tong_tien0=(select SUM(tien0) FROM ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	select @x_tong_cp_nt=(select SUM(cp_nt) FROM ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	select @x_tong_cp=(select SUM(cp) FROM ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	DECLARE @x_index INT
		SET @x_index=1

	WHILE(@x_index<=(select COUNT(stt_rec0) from imexPNB WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))))
	BEGIN
		select @x_tien_nt0=(select top(1) tien_nt0 from ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @x_index <10 THEN ('00'+LTRIM(RTRIM(STR(@x_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@x_index)))) END)
		select @x_tien0=(select top(1) tien0 from ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @x_index <10 THEN ('00'+LTRIM(RTRIM(STR(@x_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@x_index)))) END)
		
		select @x_cp_nt=(select top(1) cp_nt from ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @x_index <10 THEN ('00'+LTRIM(RTRIM(STR(@x_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@x_index)))) END)
		select @x_cp=(select top(1) cp from ct72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(stt_rec0))=CASE WHEN @x_index <10 THEN ('00'+LTRIM(RTRIM(STR(@x_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@x_index)))) END)
		IF((SELECT TOP(1)ma_nt FROM ph72  WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))= @Ma_nt)
		BEGIN
			IF(@x_tien_nt0=0)
				SET @x_thue_nt=0
			ELSE
			begin
				if(@cp_thue_ck_='1')
				set @x_thue_nt=CASE WHEN @x_tong_tien_nt0=0 THEN 0 ELSE ROUND(((@x_tien_nt0+@x_cp_nt)/(@x_tong_tien_nt0+@x_tong_cp_nt))*@x_tong_thue_nt,@M_ROUND_NT_) END
				else
				set @x_thue_nt=CASE WHEN @x_tong_tien_nt0=0 THEN 0 ELSE ROUND(((@x_tien_nt0)/(@x_tong_tien_nt0))*@x_tong_thue_nt,@M_ROUND_NT_) END
			end
			IF(@x_tien0=0)
				SET @x_thue=0
			ELSE
			begin
				if(@cp_thue_ck_='1')
					SET @x_thue=CASE WHEN @x_tong_tien0=0 THEN 0 ELSE ROUND(((@x_tien0+@x_cp)/(@x_tong_tien0+@x_tong_cp))*@x_tong_thue,@M_ROUND_) END
				else
					SET @x_thue=CASE WHEN @x_tong_tien0=0 THEN 0 ELSE ROUND(((@x_tien0)/(@x_tong_tien0))*@x_tong_thue,@M_ROUND_) END
			end
		END
		ELSE
		BEGIN
		if(@cp_thue_ck_='1')
		begin
			SET @x_thue_nt=CASE WHEN @x_tong_tien_nt0=0 THEN 0 ELSE ROUND(((@x_tien_nt0+@x_cp_nt)/(@x_tong_tien_nt0+@x_tong_cp_nt))*@x_tong_thue_nt,@M_ROUND_NT_) END
			SET @x_thue=CASE WHEN @x_tong_tien0=0 THEN 0 ELSE ROUND(((@x_tien0+@x_cp)/(@x_tong_tien0+@x_tong_cp))*@x_tong_thue,@M_ROUND_) END
		END
		ELSE
		BEGIN
			SET @x_thue_nt=CASE WHEN @x_tong_tien_nt0=0 THEN 0 ELSE ROUND(((@x_tien_nt0)/(@x_tong_tien_nt0))*@x_tong_thue_nt,@M_ROUND_NT_) END
			SET @x_thue=CASE WHEN @x_tong_tien0=0 THEN 0 ELSE ROUND(((@x_tien0)/(@x_tong_tien0))*@x_tong_thue,@M_ROUND_) END
		END
		END
		UPDATE a
		SET a.thue_nt=@x_thue_nt,
		a.thue=@x_thue
		FROM ct72 as a
		WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) AND rtrim(ltrim(a.stt_rec0))=CASE WHEN @x_index <10 THEN ('00'+LTRIM(RTRIM(STR(@x_index)))) ELSE ('0'+LTRIM(RTRIM(STR(@x_index)))) END
		SET @x_thue_nt_temp=@x_thue_nt_temp+@x_thue_nt
		SET @x_thue_temp=@x_thue_temp+@x_thue
		
		SET @x_index=@x_index+1
	END
	
	UPDATE ct72
		SET tien_nt = tien_nt0 + nk_nt + cp_nt + db_nt,
			tien  = tien0 + nk + cp + db
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE ct72 SET gia_nt = ROUND(tien_nt/so_luong, @m_round_gia_nt_) ,
					   gia = ROUND(tien/so_luong, @m_round_gia_)
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) and  so_luong <> 0
	
	UPDATE a
	SET a.thue_nt=a.thue_nt+(@x_tong_thue_nt-@x_thue_nt_temp),
	a.thue=a.thue+(@x_tong_thue-@x_thue_temp)
	FROM ct72 as a
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) AND stt_rec0='0001'
	
	UPDATE a SET thue_nt = ROUND(tien_nt*thue_suat/100, @m_round_nt),
					thue = ROUND(tien*thue_suat/100, @m_round)
	FROM ct72 as a, ct72GT b 
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec)) and  rtrim(ltrim(b.stt_rec)) = rtrim(ltrim(@Stt_rec)) 
	
	UPDATE ct72
	SET
	cp_nt=CASE WHEN (select top(1) ma_nt from ImexPNB) = @Ma_nt THEN cp ELSE cp_nt END,
	gia_nt=CASE WHEN (select top(1) ma_nt from ImexPNB) = @Ma_nt THEN gia ELSE gia_nt END,
	tien_nt=CASE WHEN (select top(1) ma_nt from ImexPNB) = @Ma_nt THEN tien ELSE tien_nt END
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	BEGIN
		WITH CTE
		AS
		(
		 SELECT ROW_NUMBER() OVER(PARTITION BY a.stt_rec ORDER BY a.stt_rec0) hd_thue, a.* 
		 FROM ct72GT a 
		 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
		)
		DELETE FROM CTE WHERE hd_thue>1
	END
	
	UPDATE a
	SET a.ngay_ct0=b.ngay_ct0
	FROM ph72 AS a INNER JOIN ct72gt as b on a.stt_rec=b.stt_rec
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	IF EXISTS(select 1 from ph72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)) AND isnull(ma_thck,'')='')
	BEGIN
		UPDATE a
		SET a.ma_thck=b.ma_thck
		FROM ph72 as a inner join dmkh as b on a.ma_kh=b.ma_kh
		WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	END
	
	UPDATE a
	SET a.han_tt=b.han_tt
	FROM ph72 as a inner join dmthck as b on a.ma_thck=b.ma_thck
	WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE ct72gt
	SET han_tt=(select top(1) han_tt from ph72 WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec)))
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE a SET t_thue_nt = (select SUM(thue_nt) from ct72 where rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))) ,
				t_thue = (select SUM(thue) from ct72 where rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))) 
	FROM ph72 AS a WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))

	UPDATE a SET t_tien_nt = t_tien_nt0 + t_nk_nt + t_cp_nt,
				t_tien = t_tien0 + t_nk + t_cp
	FROM ph72 AS a WHERE rtrim(ltrim(a.stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE ph72
		SET t_tt_nt = t_tien_nt0 + t_cp_nt,
			t_tt  = t_tien0 + t_cp
		WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	UPDATE a
	SET t_tien_nt=b.t_tien_nt,
		t_tien = b.t_tien,
		t_thue_nt =b.t_thue_nt,
		t_thue = b.t_thue,
		tien_cn_nt = b.t_tt_nt,
		tien_cn = b.t_tt
	FROM ct72GT AS a INNER JOIN ph72 as b on a.stt_rec=b.stt_rec
	
	DELETE FROM ct72GT WHERE ltrim(isnull(so_ct0, '')) = ''
	--3. post
	EXEC dbo.[POCTPNB-Post] @Stt_rec
	
END
