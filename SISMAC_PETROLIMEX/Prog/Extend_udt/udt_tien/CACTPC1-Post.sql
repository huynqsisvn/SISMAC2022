IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CACTPC1-Post' AND type = 'P')
 DROP PROCEDURE [CACTPC1-Post]

GO






CREATE PROCEDURE [dbo].[CACTPC1-Post]
	@Stt_rec udt_para_ma_dm, 
	@Ma_ct udt_para_ma_dm = 'PC1',
	@Ap_gia INT = 0,
	@Xl_cl_tggs INT = 1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec

	--Lay thong tin so le
	DECLARE @Round INT, @Round_ty_gia INT
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
		
	--Tao bien luu thong tin cua chung tu
	DECLARE @Ph nvarchar(50), @Ct nvarchar(50), @Ctgt nvarchar(50), @Cmd NVARCHAR(MAX)
	SELECT @Ph = m_phdbf, @Ct = m_ctdbf, @Ctgt = m_ctgtdbf
	FROM dmct
	WHERE ma_ct = @Ma_ct
	
	--Khong tim thay thong tin chung tu
	IF @Ph IS NULL
	RETURN 
	EXEC dbo.DeleteSdkh13 @Stt_rec

	--Tao bang tam
	SELECT *, CAST(NULL as INT) as xl_cl_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_sd_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_cl_tggs INTO #PHTmp FROM PH46 WHERE 1=0
	SELECT *, CAST(NULL as INT) as xl_cl_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_sd_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_cl_tggs, CAST(0 as INT) as stt_tggs INTO #CTTmp FROM CT46 WHERE 1=0
	SELECT * INTO #CTGTTmp FROM CT46GT WHERE 1=0

	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] @Ma_ct, @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	--Lay du lieu ph
	SET @Cmd = N'SELECT stt_rec, ma_ct, ngay_ct, so_ct, ma_qs, ma_kh,dien_giai,sua_tien, loai_cl_no,' +
	'ong_ba,sua_tggs,tk, ma_dvcs, ma_gd, ngay_lct, ma_nt, ty_gia, ty_giaf, ty_gia_ht, ty_gia_htf,' +
	't_tien_nt, t_tien, t_thue_nt, t_thue, t_tt_nt, t_tt,han_tt,status, date, time, user_id, date0, time0, user_id0, ' +
	'theo_doi_pt' +
	' FROM ' + @Ph + N' WHERE stt_rec = ''' + @Stt_rec + N''''
	INSERT INTO #PHTmp(
	stt_rec, ma_ct, ngay_ct, so_ct, ma_qs, ma_kh,dien_giai,sua_tien,loai_cl_no,
	ong_ba,sua_tggs,tk, ma_dvcs, ma_gd, ngay_lct, ma_nt, ty_gia, ty_giaf, ty_gia_ht, ty_gia_htf,
	t_tien_nt, t_tien, t_thue_nt, t_thue, t_tt_nt, t_tt,han_tt,
	status, date, time, user_id, date0, time0, user_id0,
	theo_doi_pt
	) EXEC sp_executesql @Cmd

	UPDATE #PhTmp SET loai_ct = d.loai_ct
		FROM #PhTmp p JOIN dmmagd d ON p.ma_gd = d.ma_gd AND p.ma_ct = d.ma_ct

		DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PhTmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct
	
	if len(ltrim(rtrim(@fieldCT))) > 0
			Set @fieldCT = ',' + @fieldCT 
	if len(ltrim(rtrim(@fieldGT))) > 0
			Set @fieldGT = ',' + @fieldGT 
	
	--Lay du lieu ct
	SET @Cmd = N'SELECT ' +
	'stt_rec, stt_rec0, stt_rec_tt, dien_giaii, tk_i, ma_nt_i, ma_ct, ngay_ct0, so_ct0, so_seri0, ' + 
			'ROW_NUMBER() OVER (PARTITION BY tk_i ORDER BY tk_i) AS stt_tggs,' +
			'tien, tien_nt, tien_tt, thue_nt, thue, tien_cltg, tt, tt_nt,ty_gia_ht2,ty_giahtf2,tt_qd,' +
	' ma_kh_i' + @fieldCT +
	' FROM ' + @Ct + N' WHERE stt_rec = ''''' + @Stt_rec + N''''''
	
	EXEC('INSERT INTO #CTTmp (stt_rec, stt_rec0, stt_rec_tt, dien_giaii, tk_i, ma_nt_i,ma_ct, ngay_ct0, so_ct0, so_seri0, 
			stt_tggs,
			tien, tien_nt, tien_tt, thue_nt, thue, tien_cltg, tt, tt_nt,ty_gia_ht2,ty_giahtf2,tt_qd,ma_kh_i' + @fieldCT + '
	) EXEC (''' + @Cmd + ''')')

	
	UPDATE #CTTmp SET ngay_ct0 = CASE WHEN ngay_ct0 = CONVERT(SmallDateTIme, 0)THEN NULL ELSE ngay_ct0 END
	
	SELECT a.*, c.ma_thck, c.han_tt
	INTO #CtTmp30
	FROM #CtTmp a LEFT JOIN cttt30 c ON a.stt_rec_tt = c.stt_rec
	WHERE EXISTS(SELECT 1 FROM #PhTmp b WHERE a.stt_rec = b.stt_rec AND b.ma_gd = 1)
	
	SET @Cmd = N'SELECT ' +
	' stt_rec, stt_rec0, ma_ct, ngay_ct, so_ct, ngay_ct0, so_ct0, so_seri0, mau_bc, ' + 
			' ma_kh, ten_kh, dia_chi, ma_so_thue, ma_nt, ty_gia, ma_kho, ten_vt, so_luong, gia_nt, gia, t_tien_nt, t_tien, ' + 
			' thue_suat, t_thue_nt, t_thue, t_tt, t_tt_nt, tk_thue_no, ma_kh2, tk_du, ghi_chu, kh_mau_hd,' + 
			' date, time, user_id, date0, time0, user_id0, status, ' + 
			' ma_thue, loai_ct, ma_gd, ma_ms' + @fieldGT +
			' FROM ' + @Ctgt + N' WHERE stt_rec = ''' + @Stt_rec + N'''' 
	
	EXEC('INSERT INTO #CTGTTmp (
	 stt_rec, stt_rec0, ma_ct, ngay_ct, so_ct, ngay_ct0, so_ct0, so_seri0, mau_bc, ' + 
			' ma_kh, ten_kh, dia_chi, ma_so_thue, ma_nt, ty_gia, ma_kho, ten_vt, ' + 
			' so_luong, gia_nt, gia, t_tien_nt, t_tien, thue_suat, t_thue_nt, t_thue, ' + 
			' t_tt, t_tt_nt, tk_thue_no, ma_kh2, tk_du, ghi_chu,kh_mau_hd,date, time, user_id, date0, time0, user_id0, status, ' + 
			' ma_thue, loai_ct, ma_gd, ma_ms' + @fieldGT +
	')' + @Cmd)
	
		
		delete #CTGTTmp where t_tien+t_tien_nt+thue_suat+t_thue+t_thue_nt=0

	--Cai dat gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#PHTmp', 'id;row_id'
	EXEC Setnulltodefaultvalueoftempdb '#CTTmp', 'id'
	EXEC Setnulltodefaultvalueoftempdb '#CTGTTmp', 'id'
		
	
	DECLARE @cStatus CHAR(1), @Ma_nt0 udt_ma_nt
	SELECT @cStatus = Status FROM #PHTmp
		
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'

	IF @Ma_ct = 'BN1' EXEC [CACTBN1-PostCTHHD] @Stt_rec
	ELSE IF @Ma_ct = 'PC1' EXEC [CACTPC1-PostCTHHD] @Stt_rec
	
	
	--Xoa so lieu truoc do
	DELETE ct00 WHERE stt_rec = @Stt_rec
	DELETE CTGT30 WHERE stt_rec = @Stt_rec;
	DELETE CTTT30 WHERE stt_rec = @Stt_rec
			
		
	if @Ap_gia = 0
	BEGIN
		Update CTTT30 SET stt_rec_tt = '' WHERE stt_rec_tt = @Stt_rec
		EXEC [CACTPC1-Post];45 @Stt_rec
	END

	if @Ap_gia = 0
	begin
		DELETE CTTT20 WHERE stt_rec = @Stt_rec
	end
	
	--Khong luu	
	if @cStatus = '0'
		REturn
	
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT00') = 0
	RETURN
		
	--Lay thong tin so du
	SELECT ma_dvcs, ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, CAST(1 AS INT) as tk_cn
		INTO #TmpKhSdkc
		FROM cdkh 
		WHERE 1 = 0
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #TmpTkSdkc
		FROM cdtk 
		WHERE 1 = 0

	DECLARE @Loai_cl CHAR(1), @Ngay_ct udt_ngay_ct, @Ma_dvcs udt_para_ma_dm, @Loc NVARCHAR(MAX)
	UPDATE #PHTmp SET xl_cl_tggs = 0
	UPDATE #CTTmp SET xl_cl_tggs = 0
	-------------------------
    --ALTER TABLE #PhTmp ALTER COLUMN ma_nt udt_ma_nt
	--------------------------
	IF @Xl_cl_tggs = 1 AND EXISTS(SELECT 1 FROM sysvar WHERE name = 'M_XL_CL_TGGS' AND value = '1')
						AND EXISTS(SELECT 1 FROM #PhTmp WHERE ma_nt != @Ma_nt0)
	BEGIN
		SELECT @Ngay_ct = ngay_ct, @Ma_dvcs = ma_dvcs FROM #PhTmp
		SET @Loc = 'ma_dvcs = ''' + @Ma_dvcs + ''''
		EXEC [dbo].GetSDkh_tggs 1, @Ngay_ct, @Stt_rec, @Loc, 'INSERT INTO #TmpKhSdkc(ma_dvcs,ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
		EXEC [dbo].GetSDtk_tggs 1, @Ngay_ct, @Stt_rec, @Loc, 'INSERT INTO #TmpTkSdkc(ma_dvcs,tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
		DELETE a 
			FROM #TmpTkSdkc a 
			WHERE EXISTS(SELECT 1 FROM #TmpKhSdkc b WHERE a.tk = b.tk)
		
		UPDATE #TmpKhSdkc SET tk_cn = 1
		
		INSERT INTO #TmpKhSdkc(ma_dvcs,ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, tk_cn)
			SELECT ma_dvcs,'', tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 0
				FROM #TmpTkSdkc
		
		DELETE #TmpKhSdkc WHERE du_no_nt00 = 0 AND du_co_nt00 = 0 AND du_no00 = 0 AND du_co00 = 0
		
		
		;WITH CTE
		AS
		(
			SELECT stt_rec, SUM(tien_tt) as tien_tt 
						FROM #CtTmp 
						GROUP BY stt_rec
		)
		UPDATE a SET xl_cl_tggs = 1, tien_sd_tggs = c.du_no00 - c.du_co00, tien_cl_tggs = c.du_no00 - c.du_co00 - e.tien_tt
			FROM #PhTmp a JOIN dmtk b ON a.tk = b.tk AND b.loai_cl_co = 4
				JOIN #TmpKhSdkc c ON a.tk = c.tk AND a.ma_kh = CASE WHEN b.tk_cn = 1 THEN c.ma_kh ELSE a.ma_kh END
				JOIN CTE e ON a.stt_rec = e.stt_rec
			WHERE a.t_tt_nt - c.du_no_nt00 - c.du_co_nt00 = 0

		;WITH CTE
		AS
		(
			SELECT stt_rec, tk_i, SUM(tien_nt) as tien_nt, SUM(tien) as tien
				FROM #CtTmp
				GROUP BY stt_rec, tk_i
		)
		UPDATE a SET xl_cl_tggs = 1, tien_sd_tggs = c.du_co00 - c.du_no00, tien_cl_tggs = c.du_co00 - c.du_no00 - e.tien
			FROM #CtTmp a JOIN #PhTmp p ON a.stt_rec = p.stt_rec
				JOIN dmtk b ON a.tk_i = b.tk AND b.loai_cl_no = 4
				JOIN #TmpKhSdkc c ON a.tk_i = c.tk AND p.ma_kh = CASE WHEN b.tk_cn = 1 THEN c.ma_kh ELSE p.ma_kh END
				JOIN CTE e ON a.stt_rec = e.stt_rec AND a.tk_i = e.tk_i
			WHERE e.tien_nt - c.du_co_nt00 - c.du_no_nt00 = 0
				AND a.stt_tggs = 1
		
		
		--Xu ly CL TGGS khi sd n.te = 0
		;WITH CTE
		AS
		(
			SELECT ROW_NUMBER() OVER(ORDER BY stt_rec0) AS stt_update, * FROM #CtTmp
		)
		UPDATE a SET tien_tt = a.tien_tt - b.t_thue - (ROUND(b.t_thue_nt * b.ty_gia_ht, @Round) - b.t_thue)  + b.tien_cl_tggs
			FROM CTE a JOIN #PhTmp b ON a.stt_rec = b.stt_rec
			WHERE b.xl_cl_tggs = 1 AND stt_update = 1
			
		UPDATE #CtTmp SET tien = tien + tien_cl_tggs
			WHERE xl_cl_tggs = 1
			

		
		SET @Cmd = 'UPDATE a SET tien = b.tien, tien_tt = b.tien_tt' +
					' FROM ' + @Ct + ' a JOIN #CtTmp b ON a.stt_rec = b.stt_rec AND a.stt_rec0 = b.stt_rec0'
		
		EXEC(@Cmd)
	
		SET @Cmd = 'UPDATE a SET t_tien = b.tien, t_tt = b.tien + a.t_thue' +
					' FROM ' + @Ph + ' a ' +
					'JOIN (SELECT stt_rec, SUM(tien) as tien, SUM(thue) as thue , SUM(tien + thue) as tien_tt ' +
					' FROM #CtTmp GROUP BY stt_rec) b ON a.stt_rec = b.stt_rec'
		
	
		PRINT @Cmd
		EXEC(@Cmd)
	END
	EXEC [CACTPC1-Post];2 @Stt_rec, @cStatus, @Ma_nt0, @Ma_ct	--Luu CT00
	
	EXEC [CACTPC1-Post];4 @Stt_rec, @cStatus, @Ma_nt0	--Luu CTGT30
	
	if @Ap_gia = 0
	begin
		EXEC [CACTPC1-Post];20 @Stt_rec, @cStatus, @Ma_nt0	--Post CTTT20
		EXEC [CACTPC1-Post];30 @Stt_rec, @cStatus, @Ma_nt0	--Luu CTTT30
	end
	
	
	EXEC dbo.UpdateSdkh13 @Stt_rec
	
	--END TRY
	--BEGIN CATCH
		--EXEC [00_PostErrorLog] @Ma_ct, @Stt_rec
	--END CATCH; 
END



GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];2 --Luu CT00
 --sua---
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct as udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Gd_2Tg_List VARCHAR(50)
	SELECT @Gd_2Tg_List = value FROM sysvar WHERE RTRIM(name) = 'M_GD_2TG_LIST'
	SET @Gd_2Tg_List = ISNULL(@Gd_2Tg_List, '4,5,6,7,8,9')

	--Cap nhat lai ty gia
	UPDATE #CtTmp SET ty_gia_ht2 = p.ty_gia
		FROM #CtTmp c JOIN #PhTmp p ON c.stt_rec = p.stt_rec
		WHERE dbo.InList0(p.ma_gd, @Gd_2Tg_List, ',') = 1
		
	UPDATE #PhTmp SET ty_gia = ty_gia_ht, ty_gia_ht = ty_gia, ty_gia_htf = 0
		WHERE dbo.InList0(ma_gd, @Gd_2Tg_List, ',') = 1
	
	--Ap ty gia	
	UPDATE #PhTmp SET ty_gia_htf = 0
		WHERE ma_gd = '1'
	
	--Lay thong tin so le
	DECLARE @Round INT, @Round_ty_gia INT
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)

	SELECT @Round_ty_gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_TY_GIA'
	SET @Round_ty_gia = ISNULL(@Round_ty_gia, 0)

	DECLARE @Tk_lai udt_para_ma_dm,@Tk_lo udt_para_ma_dm
	SELECT @Tk_lai = value FROM options WHERE RTRIM(name) = 'M_TK_CL_LAI'
	SELECT @Tk_lo = value FROM options WHERE RTRIM(name) = 'M_TK_CL_LO'
	SELECT @Tk_lai = ISNULL(@Tk_lai, '5152'), @Tk_lo = ISNULL(@Tk_lo, '6351')

	--Sql string
	DECLARE @cSqlstr VarChar(MAX), @nh_dk as varchar(50)
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	

	Select *, (select udt_nk_dk from udt where 1 = 0) as nh_dk
	Into #HtTmp	From #CTTmp Where 1 = 0
	
	EXEC [Dbo].[PostTable] @Ma_ct, @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[CACTPC1-Post];10 '#CTTmp', '#HtTmp','', @fieldCT
	 
	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	
	SELECT 0 AS COL1 
		INTO #CT00Tmp
	
	Update ht Set ht.tien_tt = ROUND(ph.ty_gia_ht * ht.tien_nt, @Round)--,
				--ht.tien_cltg = ht.tien - ROUND(ph.ty_gia_ht * ht.tien_nt, @Round) 
	From #HtTmp ht JOIN #PHTmp ph ON ph.stt_rec = ht.stt_rec
	Where ph.ma_gd = '8' --AND ht.tien_cltg != 0 AND ph.sua_tien != 1
	
	--Cap nhat lai so chung tu
	UPDATE #HtTmp SET so_ct0 = dbo.PadL(RTRIM(so_ct0), dbo.FSize('#HtTmp', 'so_ct0'), ' ')

	--Lay so lieu
	EXEC('	SELECT ph.stt_rec, ct.stt_rec0, ph.ma_dvcs, ph.ma_gd,  ph.ma_qs, ph.ma_ct, ct.ma_bpht_i as ma_bpht,
				   ph.ngay_ct, ph.so_ct, ph.ngay_lct, ct.ngay_ct0, ct.so_ct0,ct.so_seri0, ct.tk_i as tk, ph.tk as tk_du,
				   CASE WHEN ph.ma_gd = ''3'' THEN ct.ma_kh_i ELSE ph.ma_kh END AS ma_kh, ct.dien_giaii as dien_giai,
				   ph.dien_giai as dien_giai0, ph.ong_ba, ''A'' + REPLACE(STR(0+ct.nh_dk, 2), '' '', ''0'') Nh_dk,
				   ''A'' + REPLACE(STR(0+ct.nh_dk, 2), '' '', ''0'') as nh_dkc, ph.ma_nt, 
				   CASE WHEN ct.tien > ct.tien_tt then ct.tien_tt ELSE ct.tien END as ps_no, 
				   0 as ps_co, ct.tien_nt as ps_no_nt, 0 as ps_co_nt,ph.ty_gia, ph.ty_gia_ht, ct.ty_gia_ht2, ph.ty_giaf, ph.ty_gia_htf, ct.ty_giahtf2,
				   0 as ct_nxt, ph.date, ph.time, ph.user_id, ma_nt_i,
				   ph.date0, ph.time0, ph.user_id0, (ph.ty_gia - ct.ty_gia_ht2) as ty_gia_cl,
				   ct.tien_cltg as tien_cl, ct.tien_nt, ct.tien, ct.tien_tt, ph.sua_tien,
				   ct.thue_nt, ct.thue,
				   ph.loai_ct,ph.sua_tggs,ph.status ' + @fieldJoin + '
				INTO #Tmp
			FROM #PhTmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

		UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
		
		UPDATE #CT00Tmp SET ty_gia = CASE WHEN tien_cl > 0 THEN ty_gia_ht2 ELSE ty_gia END
		
		IF EXISTS(SELECT 1 FROM #PhTmp  WHERE ma_gd = '8' AND ma_nt != @Ma_nt0)
		BEGIN
			UPDATE a SET tien_cl = tien_cl - (a.thue  -ROUND(b.ty_gia_ht * a.thue_nt, @Round))
				FROM #Ct00Tmp a JOIN #PhTmp b ON a.stt_rec = b.stt_rec
		END


	--Xu ly doi voi truong hop ma giao dich 1
	IF EXISTS(SELECT 1 FROM #PhTmp  WHERE ma_nt = @Ma_nt0)
		UPDATE #CT00Tmp SET ps_no_nt = 0, ps_co_nt = 0 WHERE ma_nt = @Ma_nt0

		SELECT @Nh_dk = MAX(nh_dk) FROM #CT00Tmp
		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

		--Luu so cai		
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp ')

		SET @fieldJoin = '';
		IF LEN(dbo.TRIM(@fieldCT00)) <> 0
		BEGIN
			SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
							ELSE @fieldJoin + ', '
							END + dbo.TRIM(items)
			FROM dbo.Split(@fieldCT00,',');
		END
		
		--Tao bang tam #Ct00TmpCLTH post chenh lech tien hang truoc khi post dinh khoan dao
		select 0 as a into #Ct00TmpCLTH
		
		EXEC('SELECT Stt_rec, Stt_rec0, ma_dvcs,ma_gd, ma_qs,ma_ct, ngay_ct, so_ct, ngay_lct,ngay_ct0, so_ct0, so_seri0,
				CASE WHEN tien_cl < 0 THEN ''' + @Tk_lo + ''' ELSE tk END as tk,ma_kh, dien_giai, dien_giai0, ong_ba,
				CASE WHEN tien_cl < 0 THEN tk_du ELSE ''' + @Tk_lai + ''' END as tk_du,
				''B'' + SUBSTRING(nh_dk, 2, LEN(nh_dk) - 1) as nh_dk, ''B'' + SUBSTRING(nh_dk, 2, LEN(nh_dk) - 1) as nh_dkc, ma_nt,
				ABS(tien_cl) as ps_no, 0 as ps_co, 0 as ps_no_nt, 0 as ps_co_nt,
				ty_gia_ht, ty_gia_ht2, 0 as ty_giaf, ty_gia_htf, ty_giahtf2,0 as ty_gia, 0 as ct_nxt,
				loai_ct,sua_tggs,date, time ,user_id, date0, time0, user_id0, status ' + @fieldJoin + '
		Into #tmp
		FROM #Ct00Tmp
		WHERE tien_cl != 0 AND ma_gd != ''3'';
		Exec CopyColumnFromTable ''#Tmp'', ''#Ct00TmpCLTH'';')
		
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'
		
				
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp ')

	

	Set @FieldsOut = ''
	EXEC [GetMergeFields] '#Ct00TmpCLTH', 'CT00', @FieldsOut OUTPUT

	--Luu so cai	
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00TmpCLTH ')

	--Post dinh khoan dao
	print '-----Post dinh khoan dao chenh lech tien hang-----'
	exec [ChangeValueFieldsInTable] '#Ct00TmpCLTH','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#Ct00TmpCLTH','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#Ct00TmpCLTH','ps_no_nt','ps_co_nt'
	
	
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00TmpCLTH ')
	
	--Khai bao bien
	Set @fieldCT = ''
	Set @fieldGT = ''
	Set @fieldCT00 = ''
	
	--Tao bang tam
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk, ty_gia ty_gia_ht2, t_thue thue_tt 
	INTO #GtTmp
	FROM #CTGTTmp
	Where 1 = 0

	EXEC [Dbo].[PostTable] @Ma_ct, @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[CACTPC1-Post];11 '#CTGTTmp', '#GtTmp','', @fieldGT 
	
	DELETE #GtTmp WHERE t_thue = 0
	
	DECLARE @fieldJoinGT NVARCHAR(MAX)
	SET @fieldJoinGT = '';
	
	--Kiem tra do rong truong thue
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT *
			INTO #fieldGT
		FROM dbo.Split(@fieldGT,',');
		
		SELECT @fieldJoinGT = CASE WHEN LEN(@fieldJoinGT) = 0 THEN ', ' 
						ELSE @fieldJoinGT + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM #fieldGT;
	END
	
	SELECT 0 AS COL1 
		INTO #CtgtTmp1
	
	UPDATE #GtTmp SET ty_gia_ht2 = CASE WHEN dbo.InList0(ph.ma_gd, @Gd_2Tg_List, ',') = 1 THEN ph.ty_gia_ht ELSE ht.ty_gia_ht2 END,
						ty_gia = ph.ty_gia_ht, 
						thue_tt = ROUND(ph.ty_gia_ht * ht.t_thue_nt, @Round)
	FROM #GtTmp ht JOIN #PHTmp ph ON ph.stt_rec = ht.stt_rec
	
	Update ht Set ht.thue_tt = ht.t_thue 
	From #GtTmp ht JOIN #PHTmp ph ON ph.stt_rec = ht.stt_rec
	Where ph.ty_gia = ph.ty_gia_ht OR ph.loai_cl_no != '0'
	declare @M_DC_THUE_CK int
	SELECT TOP 1 @M_DC_THUE_CK = Value
	FROM options
	WHERE RTRIM(name) = 'M_DC_THUE_CK'
	
	UPDATE #GtTmp SET so_ct0 = dbo.PadL(RTRIM(so_ct0), dbo.FSize('#GtTmp', 'so_ct0'), ' ')
	
	EXEC('	SELECT ph.stt_rec, ct.stt_rec0, ph.ma_dvcs, ph.ma_gd,  ph.ma_qs, ph.ma_ct, 
				   ph.ngay_ct, ph.so_ct, ph.ngay_lct, ct.ngay_ct0, ct.so_ct0,
				   ct.so_seri0, ct.tk_thue_no as tk, ph.tk as tk_du,ct.ten_vt,
				   CASE WHEN tk.tk_cn = 1 THEN ct.ma_kh2 ELSE ph.Ma_kh END as ma_kh2,
				   ph.ma_kh, ph.dien_giai as dien_giai,
				   ph.dien_giai as dien_giai0, ph.ong_ba, ''C'' + REPLACE(STR(0+ct.nh_dk, 2), '' '', ''0'') Nh_dk,
				   ct.nh_dk as stt_dk,
				   ''C'' + REPLACE(STR(0+ct.nh_dk, 2), '' '', ''0'') as nh_dkc, ph.ma_nt, ct.t_thue as ps_no, 0 as ps_co, ct.t_thue_nt as ps_no_nt, 0 as ps_co_nt,
				   ph.ty_gia, ph.ty_giaf, ph.ty_gia_ht, ph.ty_gia_htf, ct.ty_gia_ht2, ct.ty_gia_ht2 as ty_giahtf2,
				   0 as ct_nxt, ph.date, ph.time, ph.user_id, 
				   ph.date0, ph.time0, ph.user_id0, ph.ty_gia as ty_gia_cl,
				   (ct.thue_tt - ct.t_thue) as tien_cl,
				   ph.loai_ct,ph.sua_tggs,
				   ph.sua_tien, ct.thue_tt,
				   ph.status ' + @fieldJoinGT + '
				INTO #Tmp
			FROM #PhTmp ph JOIN #GtTmp ct ON ph.stt_rec = ct.stt_rec
						LEFT JOIN dmtk tk on ct.tk_thue_no = tk.tk
			Exec CopyColumnFromTable ''#Tmp'', ''#CtgtTmp1''; ')
	
	IF EXISTS(SELECT * FROM tempdb..syscolumns where id = object_id('tempdb..#CtgtTmp1') and name = 'ma_phi_i')
		Update #CtgtTmp1 Set ma_phi_i = ''
		UPDATE #CtgtTmp1 SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
		UPDATE #CtgtTmp1 SET ty_gia_ht = ty_gia,tien_cl = CASE WHEN dbo.InList0(ma_gd, '1,2,' + @Gd_2Tg_List, ',') = 0 THEN 0 ELSE ROUND(tien_cl, @Round) END
		UPDATE #CtgtTmp1 SET ty_gia = CASE WHEN tien_cl > 0 THEN ROUND(CASE WHEN ps_no_nt = 0 THEN ty_gia ELSE ps_no/ps_no_nt END, @Round_ty_gia) ELSE ty_gia END
		UPDATE #CtgtTmp1 SET ty_gia = CASE WHEN tien_cl > 0 THEN ty_gia_ht2 ELSE ty_gia END
		UPDATE #CtgtTmp1 SET ps_no_nt = 0, tien_cl = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #CtgtTmp1 SET ps_no = CASE WHEN tien_cl >= 0 THEN ps_no ELSE thue_tt END
		
			UPDATE #CtgtTmp1 SET dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vt, '') != '' THEN ten_vt ELSE dien_giai0 END

	--Cap nhat truong tu do
	EXEC [ChangeFreeCodeInTable] '#CtgtTmp1', @fieldJoinGT, @fieldCT00 
	
	--Lay thong tin cot can luu
	Set @FieldsOut = ''
	EXEC [GetMergeFields] '#CtgtTmp1', 'CT00', @FieldsOut OUTPUT

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CtgtTmp1 ')
	
	
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT00)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT00,',');
	END
	Select 0 as a Into #CtgtTmp1CLThue
	
	--Tao bang tam post chenh lech thue
	Exec('SELECT Stt_rec, Stt_rec0, ma_dvcs, ma_gd, ma_qs, loai_ct, ma_ct, Ngay_ct, Ngay_lct, So_ct,
		ngay_ct0, so_ct0, so_seri0, CASE WHEN tien_cl > 0 THEN ''' + @Tk_lo + ''' ELSE tk END as tk,
		CASE WHEN tien_cl > 0 THEN tk_du ELSE ''' + @Tk_lai + ''' END as tk_du, ma_kh, dien_giai, dien_giai0, ong_ba,
		''D'' + REPLACE(STR(0+stt_dk, 2), '' '', ''0'') nh_dk,''D'' + REPLACE(STR(0+stt_dk, 2), '' '', ''0'') as nh_dkc, Ma_nt, 
		ABS(Tien_cl) as ps_no, 0 as ps_co, 0 as ps_no_nt, 0 as ps_co_nt,
		0 as ty_gia, 0 as ty_giaf, ty_gia_ht, ty_gia_htf,  ty_gia_ht2, ty_giahtf2,  0 as ct_nxt,sua_tggs,
		date, time ,user_id, date0, time0, user_id0, status ' + @fieldJoin + '
	Into #tmp
	FROM #CtgtTmp1
	WHERE tien_cl != 0 AND ma_gd != ''3'';
	Exec CopyColumnFromTable ''#Tmp'', ''#CtgtTmp1CLThue''; ')

	
	--Cap nhat thong tin tu do
	exec [ChangeValueFieldsInTable] '#CtgtTmp1','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#CtgtTmp1','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#CtgtTmp1','ps_no_nt','ps_co_nt'
	exec [ChangeValueFieldsInTable] '#CtgtTmp1','ma_kh','ma_kh2'

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CtgtTmp1 ')

	--Post dinh khoan chenh lech tien thue
	Set @FieldsOut = ''
	EXEC [GetMergeFields] '#CtgtTmp1CLThue', 'CT00', @FieldsOut OUTPUT
		

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CtgtTmp1CLThue ')
	
	--Cap nhat thong tin truong tu do
	exec [ChangeValueFieldsInTable] '#CtgtTmp1CLThue','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#CtgtTmp1CLThue','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#CtgtTmp1CLThue','ps_no_nt','ps_co_nt'
	
	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CtgtTmp1CLThue ')

END



GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];3
@cStt_rec udt_para_ma_dm,@cStatus CHAR(1)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
DELETE ct70 WHERE stt_rec = @cStt_rec;

--Chuan bi so lieu luu
WITH vPost As
(
SELECT ph.*,ct.Stt_rec0,ct.ma_kho_i,ma_vt,tk_i,so_luong,gia_nt,gia,tien_nt,tien,
gia_nt0,gia0,tien_nt0,tien0,cp_nt,cp,thue_nt,thue
FROM #PHTmp ph INNER JOIN #CTTmp ct ON ph.stt_rec = ct.stt_rec
WHERE ph.Stt_rec = @cStt_rec
)
--Luu

INSERT INTO CT70 (stt_rec, stt_rec0, ma_dvcs,ma_ct,ma_gd,ngay_ct,ngay_lct,so_ct,
		ma_kh,dien_giai,tk,ma_nt,ty_gia,ma_bpht,ma_hdm, ma_kho, ma_khon,ma_vt,tk_i,sl_nhap,gia_nt,gia,
		tien_nt_n,tien_nhap,gia_nt0,gia0,tien_nt0,tien0,cp_nt,cp,thue_nt,thue,
		nxt, ct_dc,date, time, user_id, date0, time0, user_id0, status
		)
	 SELECT stt_rec, stt_rec0, ma_dvcs,ma_ct,ma_gd,ngay_ct,ngay_lct,so_ct,ma_kh,dien_giai,tk,ma_nt,ty_gia,
		ma_bpht,ma_hdm, ma_kho_i, ma_kho_i,ma_vt,tk_i,so_luong,gia_nt,gia,tien_nt,tien,gia_nt0,gia0,tien_nt0,tien0,
		cp_nt,cp,thue_nt,thue, 1, 0, GetDate(), CONVERT(Char(10), GetDate(), 108), user_id, 
		date0, time0, user_id0, status
	 FROM vPost
END





GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];4
@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

--Khai bao ma phi
DECLARE @Ma_phi udt_para_ma_dm
SELECT @Ma_phi = MAX(ma_phi_i)
FROM #CtTmp;

--Chuan bi so lieu luu
;WITH vPost As
(
SELECT ph.*,ct.Stt_rec0,ct.mau_bc,ct.ngay_ct0 As ngay_hd, ct.so_ct0 as so_hd, ct.so_seri0 as so_seri,
ct.tk_thue_no as tk_thue,ct.dia_chi dia_chi_i,ct.ma_so_thue, ct.ma_thue, ct.ma_phi, ct.kh_mau_hd,ct.so_luong,
CASE WHEN ph.ma_nt = @Ma_nt0 THEN 0 ELSE ct.gia_nt END AS gia_nt, ct.gia,
CASE WHEN ph.ma_nt = @Ma_nt0 THEN 0 ELSE ct.t_tien_nt END as tien_nt, ct.t_tien as tien,
ct.thue_suat as thue_suat0,CASE WHEN ph.ma_nt = @Ma_nt0 THEN 0 ELSE ct.t_thue_nt END as thue_nt, ct.t_thue as thue,
ct.ma_kh ma_kh_t,ct.ma_kh2 cuc_thue, ct.ten_kh, ct.ma_vv, ct.ten_vt,tk_du, ghi_chu, ma_ms
FROM #PHTmp ph INNER JOIN #CTGTTmp ct ON ph.stt_rec = ct.stt_rec
)
--Luu
INSERT INTO CTGT30 (stt_rec, stt_rec0, ma_dvcs, mau_bc,ma_ct, ngay_ct, so_ct, ngay_ct0, so_ct0, so_seri0, 
		ma_qs,
		ma_kh, ten_kh, dia_chi, ma_so_thue, ma_nt, ma_vv, ten_vt, ty_gia, ty_giaf, so_luong, gia_nt, gia, t_tien_nt, t_tien, 
		thue_suat, t_thue_nt, t_thue, tk_thue_no, tk_du, ma_phi,ma_kh2, ghi_chu, kh_mau_hd,
		ma_thue, ma_gd, ma_hd, ma_ku, ma_hdm, ma_ms,date, time, user_id, date0, time0, user_id0, status
	)
	 SELECT stt_rec, stt_rec0, ma_dvcs, mau_bc,ma_ct, ngay_ct, so_ct, ngay_hd, so_hd, so_seri, 
		ma_qs,
		ma_kh_t, ten_kh, dia_chi_i, ma_so_thue, ma_nt, ma_vv, ten_vt, 
		CASE WHEN ma_gd IN('8', '9') THEN ty_giaf ELSE ty_gia END, 
		CASE WHEN ma_gd IN('8', '9') THEN ty_giaf ELSE ty_gia END, 
		so_luong, gia_nt, gia, tien_nt, tien, thue_suat0, thue_nt, thue, tk_thue, tk, ma_phi,
		cuc_thue, ghi_chu, kh_mau_hd,ma_thue, ma_gd, ma_hd, ma_ku, ma_hdm, ma_ms,
		CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), user_id, 
		date0, time0, user_id0, status
	 FROM vPost
END








GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];10
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cGroupBy varchar(1024)
	DECLARE @bIsGroupByMa_kh_i int


	DECLARE @Ma_gd udt_para_ma_dm
	SELECT @Ma_gd = ma_gd FROM #PHTmp

	SET @bIsGroupByMa_kh_i = CASE WHEN @Ma_gd = '3' THEN 1 ELSE 0 END

	SET @cGroupBy = 'stt_rec, tk_i, dien_giaii'

	--Ma_kh_i
	IF @bIsGroupByMa_kh_i = 1
	BEGIN
		SET @cGroupBy = @cGroupBy + ', ma_kh_i'
	END
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	--Tao cau sql dong
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', tien_nt, tien, tien_tt, tien_cltg,ty_gia_ht2,ty_giahtf2 '
	SET @Sql = @Sql + ', thue_nt, thue'
	SET @Sql = @Sql + ', tk_i, ma_nt_i,dien_giaii, ma_kh_i ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', tien_nt, tien, tien_tt, tien_cltg,ty_gia_ht2,ty_giahtf2'
	SET @Sql = @Sql + ', thue_nt, thue'
	SET @Sql = @Sql + ', tk_i, ma_nt_i, dien_giaii, ma_kh_i'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	--Them dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

	--Tra ve gia tri
	PRINT '------------------------- 10 -----------------'
	PRINT @Sql
	EXEC(@Sql)
END





GO








CREATE PROCEDURE [dbo].[CACTPC1-Post];11
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cGroupBy varchar(1024)

	--Them cac cot nhom
	SET @cGroupBy = 'stt_rec, tk_thue_no, ma_kh2 '
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', t_tien_nt, t_tien '
	SET @Sql = @Sql + ', thue_suat '
	SET @Sql = @Sql + ', t_thue_nt, t_thue '
	SET @Sql = @Sql + ', tk_thue_no , ma_kh2 , ten_vt' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', t_tien_nt, t_tien '
	SET @Sql = @Sql + ', thue_suat '
	SET @Sql = @Sql + ', t_thue_nt, t_thue'
	SET @Sql = @Sql + ', tk_thue_no , ma_kh2, ten_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 as INT) '

	--Tra ve gia tri
	EXEC(@Sql)
END

GO


CREATE PROCEDURE [dbo].[CACTPC1-Post];20
@Stt_rec VARCHAR(50), @cStatus CHAR(1), @Ma_nt0 char(3)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

DECLARE @Dk TINYINT
SET @Dk = 0;

IF NOT EXISTS(SELECT stt_rec FROM #PHTmp WHERE theo_doi_pt = 1 AND ma_gd = '2')
RETURN

SELECT *,
ngay_ct  ngay_ct0, so_ct so_ct0, dbo.PadL(so_ct, 12, ' ') so_seri0,
CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt END as tien_nt, t_tien as tien,
CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_thue_nt END as thue_nt, t_thue as thue,
CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt + t_thue_nt END AS t_tt_nt0, t_tien + t_thue AS t_tt0
INTO #CTTTTmp
FROM #PHTmp

UPDATE #CTTTTmp SET ngay_ct0 = t.ngay_ct0, so_ct0 = t.so_ct0,
so_seri0 = t.so_seri0
FROM #CTTTTmp c JOIN #CTGTTmp t ON c.stt_rec = t.stt_rec

DECLARE @Ma_vv VARCHAR(50), @Ma_phi VARCHAR(50)
DECLARE @Ma_td VARCHAR(50), @Ma_td2 VARCHAR(50), @Ma_td3 VARCHAR(50)
SELECT TOP 1 @Ma_vv = ma_vv_i, @Ma_phi = ma_phi_i, 
	@Ma_td = ma_td_i, @Ma_td2 = ma_td2_i, @Ma_td3 = ma_td3_i 
FROM #CtTmp

UPDATE p SET tk = c.tk_i
FROM #CTTTTmp p JOIN #CtTmp c ON p.stt_rec = c.stt_rec

UPDATE a SET ma_nt = b.ma_nt
FROM #CTTTTmp a JOIN dmtk b ON a.tk = b.tk


INSERT INTO CTTT20 (
		stt_rec,
		stt_rec_tt, 
		ma_ct, ma_qs,
		ngay_ct0, so_ct0, 
		ngay_ct, so_ct, so_seri, 
		ngay_lct,
		dien_giai, 
		ma_kh, ma_vv, ma_phi,
		ma_td, ma_td2, ma_td3,
		tk, 
		ma_nt, ty_gia, ty_giaf,
		t_ck, t_ck_nt,
		t_tien_nt2, t_tien2, 
		t_thue_nt, t_thue, 
		t_tt_nt, t_tt, 
		t_tt_nt1, 
		t_tt1, 
		t_tt_nt0, t_tt0, 
		t_tt_qd0, 
		t_tt_qd, 
		ma_tt, 
		tat_toan, 
		han_tt, 
		ma_gd, ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		tien_hd0, tien_hd, tien_dt0, tien_dt,
		date, time, user_id, 
		date0, time0, user_id0, status
	)
	 SELECT stt_rec, --Stt_rec_pn
		'', --Stt_rec_tt
		ma_ct, ma_qs,
		ngay_ct, so_ct, --ngay_ct0, so_ct0
		ngay_ct0, so_ct0, so_seri0,  --ngay_ct, so_ct
		ngay_lct,
		dien_giai, 
		ma_kh,  @Ma_vv, @Ma_phi,
		@Ma_td,@Ma_td2,@Ma_td3,
		tk,
		ma_nt, ty_gia_ht, ty_gia_ht,
		0, 0,
		tien_nt, tien, 
		t_thue_nt, t_thue, 
		t_tt_nt0, t_tt0, 
		0, 0, --t_tt_nt1, --t_tt1, 
		t_tt_nt0, t_tt0, --=t_tt_nt0, t_tt0, 
		CASE WHEN @Dk = 0 THEN 0 ELSE t_tt_nt END, --t_tt_qd0, 
		CASE WHEN @Dk = 0 THEN 0 ELSE t_tt_nt END, --t_tt_qd, 
		0, --ma_tt
		CASE WHEN @Dk = 0 THEN 0 ELSE 1 END, --tat_toan, 
		han_tt, 
		ma_gd, ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		0, CASE WHEN ma_nt = @Ma_nt0 THEN tien ELSE tien_nt END as tien_hd,  0, 0,
		CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), user_id, 
		date0, time0, user_id0, status
	 FROM #CTTTTmp
END


GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];30
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	--Khong xu ly doi voi ma giao dich 1
	IF NOT EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd = '1')
		RETURN
		
	DECLARE @Cmd NVARCHAR(MAX)
	
	SELECT c.tk, SUM(c.ps_no) as tt_cn
	INTO #tcn
	FROM ct00 c JOIN #CtTmp t ON c.stt_rec = t.stt_rec
	WHERE c.tk = t.tk_i
	GROUP BY c.tk
	
	--Luu so thanh toan
	INSERT INTO CTTT30(stt_rec, ma_tt, ma_dvcs, ma_ct, ma_gd,ngay_ct, ngay_lct, so_ct,ngay_ct0, so_ct0,
		dien_giai, tk, tk_tt, ma_kh, ma_nt, ma_phi,ma_qs,ty_gia, ty_giaf, tt_nt, tt, tt_qd, tt_cn,
		tien_dt,
		stt_rec_tt, ma_thck, han_tt,
		date, time, user_id, date0, time0, user_id0, status)
	SELECT p.stt_rec, 1, p.ma_dvcs, p.ma_ct,  ma_gd,p.ngay_ct, p.ngay_lct, p.so_ct, c.ngay_ct0, c.so_ct0,
		c.dien_giaii, c.tk_i, p.tk , p.ma_kh, p.ma_nt, c.ma_phi_i,p.ma_qs,p.ty_gia, p.ty_gia, 
		CASE WHEN p.ma_nt = @Ma_nt0 THEN 0 ELSE c.tien_nt END, c.tien, c.tt_qd, t.tt_cn,
		c.tien_nt,
		c.stt_rec_tt, c.ma_thck, c.han_tt,
		p.date, p.time, p.user_id,p.date0, p.time0, p.user_id0, p.status
	FROM #PhTmp p JOIN #CtTmp30 c ON p.stt_rec = c.stt_rec
		LEFT JOIN #tcn t ON c.tk_i = t.tk
	WHERE p.ma_gd = '1'
	
	--Thanh toan
	SET @Cmd = ''
	
	--Goi phan bo
	SELECT @Cmd = @Cmd + CHAR(13) + 'EXEC dbo.Apttpb;70 ''' + stt_rec + ''',''' + ma_ct + ''';'
	FROM #PhTmp
	WHERE ma_gd = '1'
	
	--Thuc thi lenh
	EXEC (@Cmd)
	
END




GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];40
	@Stt_rec udt_para_ma_dm
AS
BEGIN
	--Tam bang tam
	SELECT stt_rec, ma_gd, tt_nt, tt, tk 
	INTO #Tmpx
	FROM cttt30
	WHERE stt_rec = @Stt_rec
	
	
END





GO









CREATE PROCEDURE [dbo].[CACTPC1-Post];45
	@Stt_rec udt_para_ma_dm
AS
BEGIN
	--Khong xu ly ma giao dich 1
	IF EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd = '1')
		RETURN
		
	DECLARE @Cmd NVARCHAR(MAX)
	
	--Xoa phan bo
	SET @Cmd = ''
	SELECT @Cmd = @Cmd + CHAR(13) + 
			'EXEC dbo.ApttpbDel ''' + p.stt_rec + ''', ''' + p.ma_ct + '''' +
			',''' + p.tk + '''' +',''' + p.ma_kh + ''''+ ';'
	FROM cttt30 p
	WHERE stt_rec = @Stt_rec AND ma_tt = 1
	IF @Cmd = ''
		RETURN 
	
	--Goi phan bo
	SELECT @Cmd = @Cmd + CHAR(13) + 'EXEC dbo.Apttpb;70 ''' + stt_rec + ''',''' + ma_ct + ''';'
	FROM #PhTmp
	
	--Thuc th
	EXEC (@Cmd)

END