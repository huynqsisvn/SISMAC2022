IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CACTPT1-Post' AND type = 'P')
 DROP PROCEDURE [CACTPT1-Post]

GO


CREATE PROCEDURE [dbo].[CACTPT1-Post]
	@Stt_rec udt_para_ma_dm, 
	@Ma_ct udt_para_ma_dm = 'PT1',
	@Ap_gia INT = 0,
	@Xl_cl_tggs INT = 1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
--SET NOCOUNT ON
BEGIN
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE @Ma_ct AND stt_rec LIKE @Stt_rec
	
	DECLARE @Ph nvarchar(50), @Ct nvarchar(50), @Ctgt nvarchar(50), @Cmd NVARCHAR(MAX)
	SELECT @Ph = m_phdbf, @Ct = m_ctdbf, @Ctgt = m_ctgtdbf
	FROM dmct
	WHERE ma_ct = @Ma_ct
	
	--Khong co thong tin chung tu
	IF @Ph IS NULL
	RETURN 

	SELECT *, CAST(NULL as INT) as xl_cl_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_sd_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_cl_tggs INTO #PHTmp FROM PH41 WHERE 1=0
	SELECT *, CAST(NULL as INT) as xl_cl_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_sd_tggs, (SELECT TOP 1 udt_tien FROM udt) as tien_cl_tggs, CAST(0 as INT) as stt_tggs INTO #CTTmp FROM CT41 WHERE 1=0


	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] @Ma_ct, @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	--Lay so lieu ph	
	SET @Cmd = N'SELECT stt_rec, ma_ct, ngay_ct, so_ct, ma_qs, dien_giai, ' +
	'ma_dvcs, ma_gd, ngay_lct, ma_nt, ty_gia, ty_giaf, tk,ong_ba,ma_kh,sua_tien,sua_tggs,' +
	't_tien_nt, t_tien, t_thue_nt, t_thue, t_tt_nt, t_tt, loai_ct, han_tt,' +
	'status, user_id, date0, time0, user_id0, stt_rec_hd,theo_doi_pt ' +
	' FROM ' + @Ph + N' WHERE stt_rec = ''' + @Stt_rec + N''''
	
	PRINT 'Get ph'
	INSERT INTO #PHTmp(stt_rec, ma_ct, ngay_ct, so_ct, ma_qs, dien_giai,
	ma_dvcs, ma_gd, ngay_lct, ma_nt, ty_gia, ty_giaf, tk,ong_ba,ma_kh,sua_tien,sua_tggs,
	t_tien_nt, t_tien, t_thue_nt, t_thue, t_tt_nt, t_tt, loai_ct, han_tt,
	status, user_id, date0, time0, user_id0, stt_rec_hd,theo_doi_pt
	) EXEC sp_executesql @Cmd


	UPDATE #PhTmp SET loai_ct = d.loai_ct
		FROM #PhTmp p JOIN dmmagd d ON p.ma_gd = d.ma_gd AND p.ma_ct = d.ma_ct
	
	if exists(select 1 from #PHTmp where ISNULL(stt_rec_hd,'') like '')
		EXEC dbo.DeleteSdkh13 @Stt_rec
	
	DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PHTmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct
	
	if len(ltrim(rtrim(@fieldCT))) > 0
		Set @fieldCT = ',' + @fieldCT 
	
	--Lay so lieu ct
	PRINT 'Get ct'
	SET @Cmd = N'SELECT stt_rec, stt_rec0, stt_rec_tt,dien_giaii, tk_i,ma_nt_i,' +
			'ROW_NUMBER() OVER (PARTITION BY tk_i ORDER BY tk_i) AS stt_tggs,' +
				'tien, tien_nt, tt_qd, tien_tt, tien_cltg, tt, tt_nt,ty_gia_ht2,ty_giahtf2,' +
				'ma_kh_i ' + @fieldCT +
				' FROM ' + @Ct + N' WHERE stt_rec = ''''' + @Stt_rec + N''''''

	EXEC ('INSERT INTO #CTTmp (stt_rec, stt_rec0, stt_rec_tt,dien_giaii, tk_i,ma_nt_i,
			stt_tggs,
			tien, tien_nt, tt_qd, tien_tt, tien_cltg, tt, tt_nt, ty_gia_ht2,ty_giahtf2,ma_kh_i ' + @fieldCT + '
			) EXEC (''' + @Cmd + ''')')


	--Cai dat gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#PHTmp', 'id;row_id'
	EXEC Setnulltodefaultvalueoftempdb '#CTTmp', 'id'

	DECLARE @cStatus CHAR(1), @Ma_nt0 udt_ma_nt
	SELECT @cStatus = [Status] FROM #PHTmp

	--Lay dong tien hach toan
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'

	IF @Ma_ct = 'BC1'
	    EXEC [CACTBC1-PostCTHHD] @Stt_rec
	ELSE IF @Ma_ct = 'PT1' 
	    EXEC [CACTPT1-PostCTHHD] @Stt_rec

	
	DELETE ct00 WHERE stt_rec = @Stt_rec
	--Xu ly truong hop ma giao dich = 1	
	IF EXISTS(SELECT stt_rec FROM #PHTmp WHERE ma_gd = '1')
		DELETE CTTT20 WHERE stt_rec = @Stt_rec
		
	if(@Ap_gia = 0)
	BEGIN
		DELETE CTTT30 WHERE stt_rec = @Stt_rec
	END
				
	if(@Ap_gia = 0)
	BEGIN
		EXEC [CACTPT1-Post];45 @Stt_rec
	END
	
	--Khong luu
	if @cStatus = '0'
	BEGIN
		Return
	END

	--Khong luu
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT00') = 0
	BEGIN
		--DELETE CTTT20 WHERE stt_rec = @Stt_rec
		Return
	END
	
	IF EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd IN (9))
	BEGIN
		UPDATE #PHTmp SET t_tien_cltg = 0
		UPDATE #CTTmp SET tien_tt = tien, tien_cltg = 0
	END
		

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
	
	IF @Xl_cl_tggs = 1 AND EXISTS(SELECT 1 FROM sysvar WHERE name = 'M_XL_CL_TGGS' AND value = '1')
						AND EXISTS(SELECT 1 FROM #PhTmp WHERE ma_nt != @Ma_nt0)
						AND EXISTS(SELECT 1 FROM #PhTmp WHERE ma_gd != '1')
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

		----#BRW#
		--SELECT tien, tien_tt, xl_cl_tggs, tien_sd_tggs, tien_cl_tggs, * FROM #CtTmp
		
		;WITH CTE
		AS
		(
			SELECT stt_rec, tk_i, SUM(tien_nt) as tien_nt, SUM(tien) as tien
				FROM #CtTmp
				GROUP BY stt_rec, tk_i
		)
		UPDATE a SET xl_cl_tggs = 1, tien_sd_tggs = c.du_no00 - c.du_co00, tien_cl_tggs = c.du_no00 - c.du_co00 - e.tien
			FROM #CtTmp a JOIN #PhTmp p ON a.stt_rec = p.stt_rec
				JOIN dmtk b ON a.tk_i = b.tk AND b.loai_cl_co = 4
				JOIN #TmpKhSdkc c ON a.tk_i = c.tk AND p.ma_kh = CASE WHEN b.tk_cn = 1 THEN c.ma_kh ELSE p.ma_kh END
				JOIN CTE e ON a.stt_rec = e.stt_rec AND a.tk_i = e.tk_i
			WHERE e.tien_nt - c.du_no_nt00 - c.du_co_nt00 = 0
				AND a.stt_tggs = 1
			
		UPDATE #CtTmp SET tien = tien + tien_cl_tggs
			WHERE xl_cl_tggs = 1

		----#BRW#
		--SELECT tien, tien_tt, xl_cl_tggs, tien_sd_tggs, tien_cl_tggs, * FROM #CtTmp
		--SELECT * FROM #TmpKhSdkc
		
		SET @Cmd = 'UPDATE a SET tien = b.tien, tien_tt = b.tien_tt' +
					' FROM ' + @Ct + ' a JOIN #CtTmp b ON a.stt_rec = b.stt_rec AND a.stt_rec0 = b.stt_rec0'
		
		EXEC(@Cmd)
	
		--SET @Cmd = 'UPDATE a SET t_tien = b.tien' +
		--			' FROM ' + @Ph + ' a JOIN (SELECT stt_rec, SUM(tien) as tien FROM #CtTmp GROUP BY stt_rec) b ON a.stt_rec = b.stt_rec'
		
		--EXEC(@Cmd)
	END	
	
	PRINT 'AI EM HERE'    
	EXEC [CACTPT1-Post];2 @Stt_rec, @cStatus, @Ma_nt0, @Ma_ct	--Luu CT00
    EXEC [CACTPT1-Post];20 @Stt_rec, @cStatus, @Ma_nt0, @Ma_ct, @Ap_gia	--Luu CTTT20
    
    if(@Ap_gia = 0)
    BEGIN
		EXEC [CACTPT1-Post];30 @Stt_rec, @cStatus, @Ma_nt0, @Ma_ct	--Luu CTTT30    
	END

	--Cap nhat so du khach hang
	if exists(select 1 from #PHTmp where ISNULL(stt_rec_hd,'') like '')
		EXEC dbo.UpdateSdkh13 @Stt_rec
		
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] @Ma_ct, @Stt_rec
	END CATCH; 
	
END













GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];2 --Post CT00
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

 	--Lay so le
	DECLARE @Round INT
	SELECT @Round = value FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)

	DECLARE @Tk_lai udt_para_ma_dm,@Tk_lo udt_para_ma_dm
	SELECT @Tk_lai = value FROM options WHERE RTRIM(name) = 'M_TK_CL_LAI'
	SELECT @Tk_lo = value FROM options WHERE RTRIM(name) = 'M_TK_CL_LO'
	SELECT @Tk_lai = ISNULL(@Tk_lai, '5152'), @Tk_lo = ISNULL(@Tk_lo, '6351')

	--Sql string
	DECLARE @Tien_cl udt_tien,@Ma_gd udt_para_ma_dm
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)


	Select *, (select udt_nk_dk from udt where 1 = 0) as nh_dk Into #HtTmp
	From #CTTmp Where 1=0

	--Lay so lieu luu	
	EXEC [Dbo].[PostTable] @Ma_ct, @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[CACTPT1-Post];10 '#CTTmp', '#HtTmp','', @fieldCT
	
	--#BRW#
	SELECT tien, tien_tt,tien_cltg, * FROM #HtTmp
	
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
		
	EXEC('	SELECT ph.stt_rec, ct.stt_rec0, ph.ma_dvcs, ph.ma_gd,  ph.ma_qs, ph.ma_ct, ph.ngay_ct, ph.so_ct, ph.ngay_lct,
				   '''' as so_seri0, ph.tk, ct.tk_i as tk_du,ph.loai_ct,
				   CASE WHEN ph.ma_gd = ''3'' THEN ct.ma_kh_i ELSE ph.ma_kh END as ma_kh,
				   CASE WHEN ph.ma_gd = ''3'' THEN ct.ma_kh_i ELSE ph.ma_kh END AS ma_kh_i, ct.dien_giaii as dien_giai,
				   ph.dien_giai as dien_giai0, ph.ong_ba, ''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk,
				   ''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') as nh_dkc, ph.ma_nt, 
				   CASE WHEN ct.tien > ct.tien_tt then ct.tien_tt ELSE ct.tien END as ps_no, 
				   0 as ps_co, ct.tien_nt as ps_no_nt, 0 as ps_co_nt,
				   ph.ty_gia, ph.ty_gia_ht, ct.ty_gia_ht2, ph.ty_giaf, ph.ty_gia_htf, 
				   ct.ty_giahtf2,0 as ct_nxt, ph.date, ph.time, ph.user_id, ma_nt_i,
				   ph.date0, ph.time0, ph.user_id0, ct.tien_tt, ph.ty_gia - ct.ty_gia_ht2 as ty_gia_cl,
				   tien_cltg as tien_cl, ph.sua_tien, ph.sua_tggs, ct.tien, ct.tien_nt,
				   ph.status ' + @fieldJoin + '
				INTO #Tmp
			FROM #PhTmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec;
			
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
		
	--#BRW#
	SELECT tien, tien_tt, tien_cl, ps_no, * FROM #CT00Tmp
			
	UPDATE #CT00Tmp SET tien_nt = 0, tien_cl = 0,ps_no_nt=0 WHERE ma_nt = @Ma_nt0
	UPDATE #CT00Tmp SET tien_cl = 0 FROM #CT00Tmp c JOIN dmtk d ON c.tk = d.tk WHERE (d.loai_cl_no = '5' OR d.loai_cl_co = '5')
	
	UPDATE #CT00Tmp SET ty_gia = CASE WHEN tien_cl > 0 and (ma_gd = '2' or ma_gd = '5') THEN ty_gia_ht2 ELSE ty_gia END
	
	UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	
	--update các trường tự do
	EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 

	--Lay thong tin cot can luu
	DECLARE @FieldsOut VARCHAR(4000)
	EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		   SELECT ' + @FieldsOut + '
		   FROM #Ct00Tmp ')
			
	--Post dinh khoan dao
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'
	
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
	
	--Tao bang #ct00 chenh lech truoc khi post dinh khoan dao
	SELECT 0 AS COL1 
		INTO #Ct00TmpCL
		
	IF @fieldJoin NOT LIKE '%ma_phi%'
		SET @fieldJoin = @fieldJoin + ', (select udt_ma_phi from udt ) as ma_phi'

	IF @fieldJoin NOT LIKE '%ma_bpht%'
		SET @fieldJoin = @fieldJoin + ', (select udt_ma_bp from udt ) as ma_bpht'

	IF @fieldJoin NOT LIKE '%ma_px%'
		SET @fieldJoin = @fieldJoin + ', (select udt_ma_px from udt) as ma_px'
	
	--Lay so lieu
	EXEC('Select Stt_rec, Stt_rec0, ma_dvcs,ma_gd, ma_qs,ma_ct, Ngay_ct, So_ct, Ngay_lct,ma_kh,loai_ct,
		  '''' as so_seri0,CASE WHEN tien_cl > 0 THEN tk_du ELSE '''+@Tk_lo+''' END as tk,
			CASE WHEN tien_cl > 0 THEN '''+@Tk_lai+''' ELSE tk END as tk_du,ma_kh_i, dien_giai, dien_giai0, ong_ba,
			''C'' + SUBSTRING(nh_dk, 2, LEN(nh_dk) - 1) as nh_dk, ''C'' + SUBSTRING(nh_dk, 2, LEN(nh_dk) - 1) as nh_dkc, ma_nt,
			tien_cl,ABS(Tien_cl) as ps_no, 0 as ps_co, 0 as ps_no_nt, 0 as ps_co_nt,
			0 as ty_gia, ty_gia_ht, ty_gia_ht2,0 as ty_giaf, ty_gia_htf, ty_giahtf2, sua_tggs,0 ct_nxt,
			date, time, user_id,date0, time0, user_id0, status ' + @fieldJoin + '
			Into #Tmp
		FROM #Ct00Tmp
		WHERE tien_cl != 0 AND ma_gd != ''3'';
			
		Exec CopyColumnFromTable ''#Tmp'', ''#Ct00TmpCL''; ')
		
	UPDATE #Ct00TmpCL SET ma_phi = b.ma_phi,ma_bpht = b.ma_bpht,ma_px = b.ma_px
		FROM #Ct00TmpCL a JOIN dmtk b ON a.tk = b.tk
		WHERE a.tien_cl < 0 
		
	UPDATE #Ct00TmpCL SET ma_phi = b.ma_phi,ma_bpht = b.ma_bpht,ma_px = b.ma_px
		FROM #Ct00TmpCL a JOIN dmtk b ON a.tk_du = b.tk
		WHERE a.tien_cl > 0 

	Set @FieldsOut = ''
	EXEC [GetMergeFields] '#Ct00TmpCL','CT00', @FieldsOut OUTPUT

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00TmpCL ')

	--Post dinh khoan dao
	exec [ChangeValueFieldsInTable] '#Ct00TmpCL','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#Ct00TmpCL','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#Ct00TmpCL','ps_no_nt','ps_co_nt'
	
	
	--Luu so cai	
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00TmpCL ')
END





































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];3
@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

--Luu
WITH vPost As
(
SELECT ph.*,ct.Stt_rec0,ct.ma_vv_i,tk_dt,
CASE WHEN ph.ma_nt = @Ma_nt0 THEN 0 ELSE tien_nt2 END AS tien_nt, tien2 AS tien
FROM #PHTmp ph INNER JOIN #CTTmp ct ON ph.stt_rec = ct.stt_rec
)
INSERT INTO CT70 (stt_rec, stt_rec0, ma_dvcs,ma_ct,ma_gd,ngay_ct,ngay_lct,so_ct,ma_kh,dien_giai,ma_nx,ma_nt,ty_gia,
		ma_bpht,ma_hdm, ma_vv,tk_dt,tien_nt_x,tien_xuat,nxt, ct_dc,date, time, user_id, date0, time0, user_id0, status
		)
	 SELECT stt_rec, stt_rec0, ma_dvcs,ma_ct,ma_gd,ngay_ct,ngay_lct,so_ct,ma_kh,dien_giai,ma_nx,ma_nt,ty_gia,
		ma_bpht,ma_hdm, ma_vv_i,tk_dt,tien_nt,tien,2, 0,
		CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), user_id, 
		date0, time0, user_id0, status
	 FROM vPost
END





















































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];4
@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Luu thue
INSERT INTO CTGT20 (stt_rec, stt_rec0, ma_dvcs, ma_ct, ngay_ct, so_ct, ngay_ct0, so_ct0, so_seri, 
		ma_kh, ten_kh, dia_chi, ma_so_thue, ma_nt, ty_gia, ma_vv, ten_vt, so_luong2, t_tien_nt2, t_tien2, 
		thue_suat, t_thue_nt, t_thue, tk_thue_co, tk_du, ma_kh2, gc_thue, ma_thue, ma_gd, ma_hd, ma_ku, ma_hdm,
		date, time, user_id, date0, time0, user_id0, status
	)
	 SELECT ph.stt_rec, '001', ph.ma_dvcs, ph.ma_ct, ph.ngay_ct, ph.so_ct, ph.ngay_ct, ph.so_ct, ph.so_seri, 
		ph.ma_kh, ten_kh, ph.dia_chi, ph.ma_so_thue, ph.ma_nt, ph.ty_gia, '', ph.ten_vtthue, 
		0, CASE WHEN ph.ma_nt = @Ma_nt0 THEN 0 ELSE ph.t_tien_nt2 END, ph.t_tien2, 
		ct.thue_suati, ph.t_thue_nt, ph.t_thue, ct.tk_thue_i,ph.tk_thue_no,  ct.ma_kh2_i, ph.gc_thue, 
		ct.ma_thue_i, ph.ma_gd, ph.ma_hd, ph.ma_ku, ph.ma_hdm, 
		CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), ph.user_id, 
		ph.date0, ph.time0, ph.user_id0, ph.status
	 FROM #PHTmp ph LEFT JOIN dmkh d ON ph.ma_kh = d.ma_kh
		LEFT JOIN #CTTmp ct ON ph.stt_rec = ct.stt_rec
	 
END












































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];10
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cGroupBy varchar(1024)

	SET @cGroupBy = 'stt_rec'
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	DECLARE @Sql VARCHAR(MAX)

	--Tao sql dong
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', tien_nt, tien,tien_tt,tien_cltg,ty_gia_ht2,ty_giahtf2 '
	SET @Sql = @Sql + ', ma_kh_i, dien_giaii, ma_nt_i'
	SET @Sql = @Sql + ', tk_i' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', tien_nt, tien, tien_tt,tien_cltg,ty_gia_ht2,ty_giahtf2'
	SET @Sql = @Sql + ', ma_kh_i, dien_giaii, ma_nt_i'
	SET @Sql = @Sql + ', tk_i'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere
	SET @Sql = @Sql + Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 as INT) '											
	
	--Tra ket qua
	EXEC (@Sql)
END











































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];11
@cFromTable VARCHAR(50),
@cOutTable VARCHAR(50),
@cWhere VARCHAR(1024),
@cResult VARCHAR(MAX) OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Chuan bi cac thong tin nhom
DECLARE @cGroupBy varchar(1024), @cFields VarChar(1024)
DECLARE @bIsGroupByMa_hdm_i int,
@bIsGroupByMa_vv_i int,
@bIsGroupByMa_td_i int,
@bIsGroupByMa_td2_i int,
@bIsGroupByMa_td3_i int

SET @bIsGroupByMa_hdm_i = 1
SET @bIsGroupByMa_vv_i = 1
SET @bIsGroupByMa_td_i = 0
SET @bIsGroupByMa_td2_i = 0
SET @bIsGroupByMa_td3_i = 0

SET @cFields = ''
SET @cGroupBy = 'stt_rec, tk_ck'
--Ma_hdm
IF @bIsGroupByMa_hdm_i = 1
BEGIN
SET @cFields = @cFields + ', ma_hdm_i'
SET @cGroupBy = @cGroupBy + ', ma_hdm_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_hdm_i) ma_hdm_i'

--Ma_vv
IF @bIsGroupByMa_vv_i = 1
BEGIN
SET @cFields = @cFields + ', ma_vv_i'
SET @cGroupBy = @cGroupBy + ', ma_vv_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_vv_i) ma_vv_i'

--ma_td1
IF @bIsGroupByMa_td_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td_i'
SET @cGroupBy = @cGroupBy + ', ma_td_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td_i) ma_td_i'

--ma_td2
IF @bIsGroupByMa_td2_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td2_i'
SET @cGroupBy = @cGroupBy + ', ma_td2_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td2_i) ma_td2_i'

--ma_td1
IF @bIsGroupByMa_td3_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td3_i'
SET @cGroupBy = @cGroupBy + ', ma_td3_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td3_i) ma_td3_i'

--Tao cau sql dong
DECLARE @Sql VARCHAR(MAX)
SET @Sql = 'INSERT ' + @cOutTable + '('
SET @Sql = @Sql + 'stt_rec, stt_rec0'
SET @Sql = @Sql + ', tien_nt, tien '
SET @Sql = @Sql + ', tk_ck ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
SET @Sql = @Sql + Char(13) + ' SELECT '
SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
SET @Sql = @Sql + ', SUM(ck_nt) tien_nt, SUM(ck) tien'
SET @Sql = @Sql + ', tk_ck'
SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

--Tao dieu kien loc
IF @cWhere != ''
SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy

SET @sql = @Sql + char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
SET @cResult = @Sql
END











































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];12
@cFromTable VARCHAR(50),
@cOutTable VARCHAR(50),
@cWhere VARCHAR(1024),
@cResult VARCHAR(MAX) OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
--Chuan bi cac cot nhom
DECLARE @cGroupBy varchar(1024), @cFields VarChar(1024)
DECLARE @bIsGroupByMa_hdm_i int,
@bIsGroupByMa_vv_i int,
@bIsGroupByMa_td_i int,
@bIsGroupByMa_td2_i int,
@bIsGroupByMa_td3_i int

SET @bIsGroupByMa_hdm_i = 0
SET @bIsGroupByMa_vv_i = 0
SET @bIsGroupByMa_td_i = 0
SET @bIsGroupByMa_td2_i = 0
SET @bIsGroupByMa_td3_i = 0

--Nhom theo stt_rec
SET @cFields = ''
SET @cGroupBy = 'stt_rec, tk_thue_i'
--Ma_hdm
IF @bIsGroupByMa_hdm_i = 1
BEGIN
SET @cFields = @cFields + ', ma_hdm_i'
SET @cGroupBy = @cGroupBy + ', ma_hdm_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_hdm_i) ma_hdm_i'

--Ma_vv
IF @bIsGroupByMa_vv_i = 1
BEGIN
SET @cFields = @cFields + ', ma_vv_i'
SET @cGroupBy = @cGroupBy + ', ma_vv_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_vv_i) ma_vv_i'

--ma_td1
IF @bIsGroupByMa_td_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td_i'
SET @cGroupBy = @cGroupBy + ', ma_td_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td_i) ma_td_i'

--ma_td2
IF @bIsGroupByMa_td2_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td2_i'
SET @cGroupBy = @cGroupBy + ', ma_td2_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td2_i) ma_td2_i'

--ma_td1
IF @bIsGroupByMa_td3_i = 1
BEGIN
SET @cFields = @cFields + ', ma_td3_i'
SET @cGroupBy = @cGroupBy + ', ma_td3_i'
END
ELSE
SET @cFields = @cFields + ', MAX(ma_td3_i) ma_td3_i'

--Tao sql dong
DECLARE @Sql VARCHAR(MAX)
SET @Sql = 'INSERT ' + @cOutTable + '('
SET @Sql = @Sql + 'stt_rec, stt_rec0'
SET @Sql = @Sql + ', tien_nt, tien '
SET @Sql = @Sql + ', tk_thue_i' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
SET @Sql = @Sql + Char(13) + ' SELECT '
SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
SET @Sql = @Sql + ', SUM(thue_nt) tien_nt, SUM(thue) tien'
SET @Sql = @Sql + ', tk_thue_i'
SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

--Tao dieu kien loc
IF @cWhere != ''
SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy

SET @Sql = @Sql + Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

SET @cResult = @Sql
END










































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];20
@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt, @Ma_ct udt_para_ma_dm,@Ap_gia int = 0
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	--Xu ly truong hop ma giao dich 2 va 9
	if EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd IN('2','9') AND ISNULL(stt_rec_hd,'') NOT LIKE '')
	BEGIN
		--151020111333
		RETURN

		declare @stt_rec_tt udt_para_ma_dm,@tk udt_para_ma_dm,@ma_nt udt_para_ma_dm,@user_id int
		declare @dien_giai udt_ten_dien_giai,@t_tien_nt udt_tien_nt,@t_tien udt_tien
		select @stt_rec = stt_rec,@stt_rec_tt = stt_rec_hd,@tk = tk,@dien_giai = dien_giai,@ma_nt = ma_nt,
				@t_tien_nt = CASE WHEN ma_nt LIKE @Ma_nt0 THEN t_tien ELSE t_tien_nt END,
				@t_tien = t_tien,@user_id = user_id
		FROM #PHTmp
		--151007133738
		--IF EXISTS(SELECT 1 FROM CT00 WHERE STT_rec like @stt_rec_tt)
		--BEGIN
			--select @stt_rec,@stt_rec_tt,@tk,@dien_giai,@ma_nt,@t_tien_nt,@t_tien,@user_id
			EXEC ArttpbF3 @stt_rec, @stt_rec_tt, @tk, @dien_giai, @Ma_ct, @t_tien_nt, 1, @user_id;
		--END
	END
	
	--Chi xu ly truong hop ma giao dich so 1
	IF NOT EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd IN('1'))
		RETURN

	DECLARE @Cmd NVARCHAR(MAX)

	DECLARE @Round INT
	SELECT @Round = value FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	SELECT * INTO #CTTT20Tmp FROM CTTT20 WHERE 1 = 0
	
	--Luu so thanh toan
	INSERT INTO #CTTT20Tmp (Stt_rec,Ma_tt,Ma_dvcs,Ma_ct,Ngay_ct, ngay_lct,So_ct, Dien_giai ,Tk ,tk_tt,Ma_kh ,Ma_nt,
				Stt_rec_tt ,loai_ct,ma_gd,han_tt,ma_vv,ma_phi,ma_qs,
				date, time, user_id, date0, time0, user_id0, status,tien_dt
		)
		 SELECT distinct a.Stt_rec,1, b.Ma_dvcs ,b.Ma_ct,b.Ngay_ct, b.ngay_lct,b.So_ct,a.Dien_giaii,a.Tk_i,b.Tk,b.Ma_kh,
				tk.Ma_nt,
				a.Stt_rec_tt,b.ma_gd,b.ma_gd,b.han_tt,a.ma_vv_i,a.ma_phi_i,b.ma_qs,
			CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), b.user_id, 
			b.date0, b.time0, b.user_id0, b.status,
			CASE WHEN tk.ma_nt = @Ma_nt0 THEN a.Tien ELSE a.Tien_nt END  as tien_dt
		 FROM #CTTmp a left join #PHTmp b ON a.stt_rec = b.stt_rec
				LEFT JOIN CTTT20 c ON  a.stt_rec_tt = c.stt_rec
				LEFT JOIN dmtk tk ON a.Tk_i = tk.tk

	--Cai dat gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#CTTT20Tmp', 'id'
	
	--Lay thong tin cot luu
	DECLARE @FieldsOut VARCHAR(4000)
	EXEC [GetMergeFields] '#CTTT20Tmp','CTTT20',@FieldsOut OUTPUT

	EXEC ('INSERT INTO CTTT20 ( ' + @FieldsOut + ')
		   SELECT ' + @FieldsOut + '
		   FROM #CTTT20Tmp ')
			
	SET @Cmd = ''/*
	if @Ap_gia = 0
	Begin
	
		SELECT @Cmd = @Cmd + CHAR(13) + 
				'EXEC dbo.[CACTPT1-Post];25 ''' + p.stt_rec + ''', ''' + c.stt_rec_tt + '''' +';'
		FROM #PhTmp p JOIN #CtTmp c ON p.stt_rec = c.stt_rec
		WHERE p.ma_gd = '1'
	End*/
	SELECT @Cmd = @Cmd + CHAR(13) + 'EXEC dbo.Arttpb;70 ''' + stt_rec + ''',''' + ma_ct + ''';'
	FROM #PhTmp
	
	--Thuc thi cau lenh
	EXEC (@Cmd)
	
END



















































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];25
	@Stt_rec udt_para_ma_dm,
	@Stt_rec_tt udt_para_ma_dm
AS
BEGIN
	
	--Cap nhat thanh toan
	SELECT stt_rec_tt,SUM(tien_dt) as tien_dt
		INTO #tmp
	FROM cttt20 
	WHERE stt_rec_tt = @Stt_rec_tt AND ma_tt = 1
	GROUP BY stt_rec_tt
	
	--Cap nhat tat toan	
    UPDATE cttt20 SET  tat_toan = CASE WHEN cttt20.tien_hd <= #tmp.tien_dt THEN 1 ELSE 0 END
	FROM cttt20 INNER JOIN #tmp ON cttt20.stt_rec = #tmp.stt_rec_tt
END











































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];30
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct as udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Dk INT
	SET @Dk = 0;
	DECLARE @cTk_tk_vt udt_tk_list

	--Lay danh sach tai khoan vat tu
	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	--Khong xu ly ma giao dich so 4
	IF NOT EXISTS(SELECT 1 FROM #PHTmp WHERE theo_doi_pt = 1 AND ma_gd = '2')
	RETURN
	
	SELECT stt_rec, stt_rec_pn, stt_rec_tt, ma_ct, ma_qs,ngay_lct, ngay_ct0, so_ct0, ngay_ct, so_ct, so_seri, dien_giai, 
		ma_kh,  tk, ma_nt, ty_gia, ty_giaf,t_tien_nt, t_tien, t_tien_nt0, t_tien0, t_thue_nt, t_thue, t_tt_nt, t_tt, 
		t_tt_nt1, t_tt1, t_tt_nt0, t_tt0, t_tt_qd0, t_tt_qd, ma_tt, tat_toan, han_tt,loai_ct,ma_gd,
		tien_hd0, tien_hd, tien_dt0, tien_dt,
		ma_vv,ma_phi,ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		ma_td, ma_td2, ma_td3,
		date, time, user_id, date0, time0, user_id0, status
	INTO #TmpCttt30
	FROM cttt30
	WHERE 1 = 0
	
	
	--Luu thanh toan
	INSERT INTO #TmpCttt30 (stt_rec, stt_rec_pn, stt_rec_tt, ma_ct, ma_qs,ngay_lct, ngay_ct0, so_ct0, ngay_ct, so_ct, so_seri, dien_giai, 
		ma_kh,  tk, ma_nt, ty_gia, ty_giaf,t_tien_nt, t_tien, t_tien_nt0, t_tien0, t_thue_nt, t_thue, t_tt_nt, t_tt, 
		t_tt_nt1, t_tt1, t_tt_nt0, t_tt0, t_tt_qd0, t_tt_qd, ma_tt, tat_toan, han_tt,loai_ct,ma_gd,
		tien_hd0, tien_hd, tien_dt0, tien_dt,
		ma_vv,ma_phi,ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		ma_td, ma_td2, ma_td3,
		date, time, user_id, date0, time0, user_id0, status
	)
	 SELECT stt_rec,stt_rec, '', ma_ct, ma_qs,ngay_lct, ngay_ct, so_ct, ngay_lct, so_ct, '',  
		dien_giai, ma_kh, (select max(tk_i) from #CTTmp where stt_rec=@Stt_rec) as tk, 
		ma_nt, ty_gia, ty_giaf,CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt END, t_tien, 
		CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt END, t_tien, CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_thue_nt END, t_thue, 
		CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt END, t_tien, CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tt_nt END, t_tt, 
		CASE WHEN ma_nt = @Ma_nt0 THEN 0 ELSE t_tien_nt END, t_tien, CASE WHEN @Dk = 0 THEN 0 ELSE t_tt_nt END, 
		CASE WHEN @Dk = 0 THEN 0 ELSE t_tt_nt END, 0, 0/*CASE WHEN @Dk = 0 THEN 0 ELSE 1 END*/, 
		han_tt, ma_gd, ma_gd,
		0, CASE WHEN ma_nt = @Ma_nt0 THEN t_tien ELSE t_tien_nt END as tien_hd,  0, 0,
		(select max(ma_vv_i) from #CTTmp where stt_rec=@Stt_rec) as ma_vv, 
		(select max(ma_phi_i) from #CTTmp where stt_rec=@Stt_rec) as ma_phi, ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		(select max(ma_td_i) from #CTTmp where stt_rec=@Stt_rec) as ma_td, 
		(select max(ma_td2_i) from #CTTmp where stt_rec=@Stt_rec) as ma_td2, 
		(select max(ma_td3_i) from #CTTmp where stt_rec=@Stt_rec) as ma_td3, 
		CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), CONVERT(Char(10), GetDate(), 108), user_id, 
		date0, time0, user_id0, status
	 FROM #PHTmp 
	
			
		UPDATE a SET ma_nt = b.ma_nt
		FROM #TmpCttt30 a JOIN dmtk b ON a.tk = b.tk



	--Luu thanh toan
	INSERT INTO CTTT30 (stt_rec, stt_rec_pn, stt_rec_tt, ma_ct, ma_qs,ngay_lct, ngay_ct0, so_ct0, ngay_ct, so_ct, so_seri, dien_giai, 
		ma_kh,  tk, ma_nt, ty_gia, ty_giaf,t_tien_nt, t_tien, t_tien_nt0, t_tien0, t_thue_nt, t_thue, t_tt_nt, t_tt, 
		t_tt_nt1, t_tt1, t_tt_nt0, t_tt0, t_tt_qd0, t_tt_qd, ma_tt, tat_toan, han_tt,loai_ct,ma_gd,
		tien_hd0, tien_hd, tien_dt0, tien_dt,
		ma_vv,ma_phi,ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		ma_td, ma_td2, ma_td3,
		date, time, user_id, date0, time0, user_id0, status
	)
	 SELECT stt_rec, stt_rec_pn, stt_rec_tt, ma_ct, ma_qs,ngay_lct, ngay_ct0, so_ct0, ngay_ct, so_ct, so_seri, dien_giai, 
		ma_kh,  tk, ma_nt, ty_gia, ty_giaf,t_tien_nt, t_tien, t_tien_nt0, t_tien0, t_thue_nt, t_thue, t_tt_nt, t_tt, 
		t_tt_nt1, t_tt1, t_tt_nt0, t_tt0, t_tt_qd0, t_tt_qd, ma_tt, tat_toan, han_tt,loai_ct,ma_gd,
		tien_hd0, tien_hd, tien_dt0, tien_dt,
		ma_vv,ma_phi,ma_hd, ma_ku, ma_hdm, ma_dvcs, 
		ma_td, ma_td2, ma_td3,
		date, time, user_id, date0, time0, user_id0, status
	 FROM #TmpCttt30 
	
END








































































GO





 CREATE PROCEDURE [dbo].[CACTPT1-Post];45
	@Stt_rec udt_para_ma_dm
AS
BEGIN
	IF EXISTS(SELECT 1 FROM #PHTmp WHERE ma_gd = '1')
		RETURN
		
	DECLARE @Cmd NVARCHAR(MAX)
	--Xoa phan bo
	SET @Cmd = ''
	SELECT @Cmd = @Cmd + CHAR(13) + 
			'EXEC dbo.ArttpbDel ''' + p.stt_rec + ''', ''' + p.ma_ct + '''' +
			',''' + p.tk + '''' + ',''' + p.ma_kh + '''' + ';'
	FROM cttt20 p
	WHERE stt_rec = @Stt_rec AND ma_tt = 1
	IF @Cmd = ''
		RETURN 
		
	SELECT @Cmd = @Cmd + CHAR(13) + 'EXEC dbo.Arttpb;70 ''' + stt_rec + ''',''' + ma_ct + ''';'
	FROM #PhTmp
	
	--Thuc thi cau lenh
	EXEC (@Cmd)

END