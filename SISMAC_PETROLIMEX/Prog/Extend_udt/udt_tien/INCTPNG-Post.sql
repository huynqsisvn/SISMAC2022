IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INCTPNG-Post' AND type = 'P')
 DROP PROCEDURE [INCTPNG-Post]

GO
CREATE PROCEDURE [dbo].[INCTPNG-Post]
	@Stt_rec udt_para_ma_dm,@Ap_gia INT = 0
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE 'PNG' AND stt_rec LIKE @Stt_rec
	If @Ap_gia = 0
	Begin
		--Xoa so du khach hang
		EXEC dbo.DeleteSdkh13 @Stt_rec
		--Xoa ton kho tuc thoi
		EXEC dbo.DeleteTon13 @Stt_rec
	End
	
	--Lay so lieu can luu
	SELECT * INTO #PH77Tmp FROM PH77 WHERE stt_rec = @Stt_rec
	SELECT a.*,b.dvt as dvt INTO #CT77Tmp FROm CT77 as a LEFT JOIN dmvt as b ON a.ma_vt = b.ma_vt WHERE a.stt_rec = @Stt_rec
	SELECT * INTO #CT77GTTmp FROm CT77GT WHERE stt_rec = @Stt_rec AND RTRIM(so_ct0) != ''
	
	DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PH77Tmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct

	--Gan gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#PH77Tmp', 'id;row_id; ngay_ct0'
	EXEC Setnulltodefaultvalueoftempdb '#CT77Tmp', 'id'
	EXEC Setnulltodefaultvalueoftempdb '#CT77GTTmp', 'id'

	DECLARE @Status CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
	SELECT @Status = Status, @Ma_ct = ma_ct FROM #PH77Tmp
	

	if @Ap_gia = 0
	Begin
		DELETE ct70 WHERE stt_rec = @Stt_rec OR stt_rec_pn = @stt_rec;
		DELETE ct00 WHERE stt_rec = @Stt_rec;
		DELETE ct00 WHERE stt_rec = Replace(@Stt_rec, 'PNG', 'PXG');
		DELETE CTGT30 WHERE stt_rec = @Stt_rec;
		DELETE CTTT30 WHERE stt_rec_pn = @Stt_rec;

		EXEC [INCTPNG-PostCTHHD] @Stt_rec
	End
	
	--Khong xu ly doi voi truong hop nay
	if ltrim(rtrim(@Status)) = '0'
	return;


	--Lay dong tien hach toan duoc khai bao trong tham so tuy chon
	SELECT TOP 1 @Ma_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
 
	IF dbo.GetPostStatus (@Ma_ct, @Status, 'CT70') = 1 and ltrim(rtrim(@Status)) <> '0' and @Ap_gia = 0
		EXEC [INCTPNG-Post];3 @Stt_rec, @Status, @Ma_nt0	--Post CT70
		
	IF dbo.GetPostStatus (@Ma_ct, @Status, 'CT00') = 1 and ltrim(rtrim(@Status)) = '2' and @Ap_gia = 0
	BEGIN
		EXEC [INCTPNG-Post];2 @Stt_rec, @Status, @Ma_nt0	--Post CT00
		EXEC [INCTPNG-Post];4 @Stt_rec, @Status, @Ma_nt0	--Post CTGT30
		EXEC [INCTPNG-Post];30 @Stt_rec, @Status, @Ma_nt0	--Post CTTT30
	END

	if @Ap_gia = 0
	Begin
		--Cap nhat so du khach hang
		EXEC dbo.UpdateSdkh13 @Stt_rec
		--Cap nhat ton kho tuc thoi
		EXEC dbo.UpdateTon13 @Stt_rec
	End
	
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] 'PNG', @Stt_rec
	END CATCH; 
END




GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];2 --Post CT00
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	--Lay danh sach tai khoan vat tu
	DECLARE @cTk_tk_vt udt_tk_list

	SELECT TOP 1 @cTk_tk_vt = Value
	FROM options
	WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	--Sql string
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
		INTO #HtTmp
	FROM #CT77Tmp
	WHERE 1 = 0;

	EXEC [Dbo].[PostTable] 'PNG', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[INCTPNG-Post];10 '#CT77Tmp', '#HtTmp','', @fieldCT 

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
	
	--Lay so lieu		
	exec('	SELECT ph.*,ct.tk_vt as tk,
			ct.Stt_rec0, ''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, 
		CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien_nt ELSE ct.Tien_nt0 END as ps_no_nt, 
			CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien ELSE ct.Tien0 END as ps_no, 
			0 as ps_co_nt, 0 as ps_co,
			cp_nt, cp,
			ph.ma_nx as tk_du,1 AS ct_nxt,''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc, 
			ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph77Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			WHERE dbo.InList0(Ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0;
			DELETE FROM #Tmp WHERE ps_no = 0 AND ps_no_nt = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
	IF(SELECT COUNT(1) FROM #CT00Tmp) >0
	BEGIN
		UPDATE #CT00Tmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)

		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

		--IF EXISTS (SELECT 1 FROM #Ct00Tmp WHERE (cp != 0 OR cp_nt != 0) 
		--		AND ((ISNULL(Ma_kh_i,'') NOT LIKE '' AND Ma_kh_i NOT LIKE Ma_kh))
		--			OR ((ISNULL(tk_i,'') NOT LIKE '' AND tk_i NOT LIKE ma_nx))
		--		)
		--		UPDATE #Ct00Tmp SET ps_no_nt = ps_no_nt - cp_nt, ps_no = ps_no - cp			
				
		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')

		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')

		IF EXISTS (SELECT 1 FROM #Ct00Tmp WHERE (cp != 0 OR cp_nt != 0) 
				AND ((ISNULL(Ma_kh_i,'') NOT LIKE '' AND Ma_kh_i NOT LIKE Ma_kh))
					OR ((ISNULL(tk_i,'') NOT LIKE '' AND tk_i NOT LIKE ma_nx))
				)
		BEGIN
			UPDATE #Ct00Tmp SET ps_co_nt = cp_nt, ps_co = cp,
								tk = CASE WHEN ISNULL(tk_i,'') = '' THEN tk ELSE tk_i END, ma_kh = ISNULL(ma_kh_i,Ma_kh),
								nh_dk = REPLACE(nh_dk, 'K', 'P')

			UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
			UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)

			--Luu so cai
			EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #Ct00Tmp')

			--Post dinh khoan dao
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

			EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #Ct00Tmp')
		END
		
	END
	
	DELETE #HtTmp
	DELETE #CT00Tmp
	EXEC [Dbo].[INCTPNG-Post];20 '#CT77Tmp', '#HtTmp','', @fieldCT 
	
	exec('	SELECT ph.*,ct.tk_nvl ,ct.tk_nvl as tk_du,
			ct.Stt_rec0, ''G'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.Tien_nt as ps_co_nt, ct.Tien as ps_co, 0 as ps_no_nt, 0 as ps_no,
			ct.tk_vt as tk,1 AS ct_nxt,''G'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc, ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph77Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			WHERE ct.tk_nvl != '''' AND dbo.InList0(tk_nvl,''' + @cTk_tk_vt+ ''', '','') = 0;
			--DELETE FROM #Tmp WHERE ps_co = 0 AND ps_co_nt = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

	IF(SELECT COUNT(1) FROM #CT00Tmp) >0
	BEGIN
	
	DELETE #CT00Tmp 
	WHERE dbo.InList0(tk, @cTk_tk_vt, ',') = 1 OR tk_du = tk OR tk IS NULL
	--151218100930
	UPDATE #CT00Tmp SET ps_co_nt = 0, ps_co = 0
	WHERE px_gia_dd = 0
	
	--Gan phat sinh va ngay gio
	UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
	UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	
	UPDATE #CT00Tmp SET ma_ct = 'PXG'
	UPDATE #CT00Tmp SET stt_rec = Replace(stt_rec, 'PNG', 'PXG')

	--Cap nhat thong tin truong tu do
	EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 

	--Lay cac cot luu
	SET @FieldsOut = ''
	EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00Tmp')

	--Post dinh khoan dao
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #Ct00Tmp')
	END
	
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
		INTO #HtGtTmp
	FROM #CT77GTTmp
	WHERE 1 = 0;

	DECLARE @cSqlstr VarChar(MAX)
	EXEC [Dbo].[INCTPNG-Post];11 '#CT77GTTmp', '#HtGtTmp','', @fieldGT

	--Khai bao bien
	DECLARE @fieldJoinGT NVARCHAR(MAX)
	SET @fieldJoinGT = '';

	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT * INTO #fieldGT
		FROM dbo.Split(@fieldGT,',');
		
		SELECT @fieldJoinGT = CASE WHEN LEN(@fieldJoinGT) = 0 THEN ', ' 
						ELSE @fieldJoinGT + ', '
						END + 'ctgt.' + dbo.TRIM(items)
		FROM #fieldGT;
		
	END

	--select @fieldJoin

	SELECT 0 as col1
		INTO #ThueTmp
	--151221194624 post them diengiai
	--Lay so lieuj
	exec('	SELECT ph.stt_rec, ctgt.stt_rec0, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.ma_ct,
			ph.ngay_ct, ph.so_ct, ph.ngay_lct, ctgt.ngay_ct0, ctgt.so_ct0, ctgt.so_seri0, 
			ctgt.ten_vt,
			ctgt.tk_du as tk, ctgt.tk_thue_no as tk_du, ph.ma_kh, ph.dien_giai/*ctgt.ten_vt*/ as dien_giai,
			ph.dien_giai as dien_giai0, ph.ong_ba, ph.ma_thck,
			Case When tk.tk_cn = 1 Then ctgt.ma_kh2 Else ph.ma_kh End as ma_kh2,
			''T'' + REPLACE(STR(0+ctgt.Nh_dk, 2), '' '', ''0'') Nh_dk, ''T'' + REPLACE(STR(0+ctgt.Nh_dk, 2), '' '', ''0'') as nh_dkc, ph.ma_nt, 
			0 as ps_no, ctgt.t_thue as ps_co, 0 as ps_no_nt, ctgt.t_thue_nt as ps_co_nt ,
			ph.ty_gia, ph.ty_giaf, ph.loai_ct,1 as ct_nxt, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0,
			ph.status ' + @fieldJoinGT + '
				INTO #Tmp
			FROM #Ph77Tmp ph JOIN #HtGtTmp ctgt ON ph.stt_rec = ctgt.stt_rec
							 LEFT JOIN dmtk tk ON ctgt.tk_thue_no = tk.tk
			WHERE (ctgt.t_thue <> 0 or ctgt.t_thue_nt <> 0) and dbo.InList0(ctgt.tk_du,''' + @cTk_tk_vt+ ''', '','') = 0
			 
			Exec CopyColumnFromTable ''#Tmp'', ''#ThueTmp''; ')
	Delete #ThueTmp Where IsNull(ngay_ct0, '') = ''

	--Cap nhat lai phat sinh va ngay gio
	UPDATE #ThueTmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
	UPDATE #ThueTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
					[time] = CONVERT(Char(10), GetDate(), 108),
					--http://forum.fast.com.vn/showthread.php?t=20436
					dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vt, '') != '' THEN ten_vt ELSE dien_giai0 END
					
	
	--Cap nhat lai thong tin truong tu do
	EXEC [ChangeFreeCodeInTable] '#ThueTmp', @fieldJoinGT, @fieldCT00 

	--Lay cac cot can luu
	EXEC [GetMergeFields] '#ThueTmp','CT00',@FieldsOut OUTPUT

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #ThueTmp')


	--Post dinh khoan dao
	print '----Post thue dinh khoan dao-----'
	exec [ChangeValueFieldsInTable] '#ThueTmp','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no_nt','ps_co_nt'
	exec [ChangeValueFieldsInTable] '#ThueTmp','ma_kh','ma_kh2'
	
	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #ThueTmp')
END



GO







--Luu the kho
CREATE PROCEDURE [dbo].[INCTPNG-Post];3
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'

	--Lay stt_rec phieu nhap
	DECLARE @Stt_rec_pn udt_para_ma_dm
	SET @Stt_rec_pn = LEFT(@Stt_rec, 1) + 'PXG' + SUBSTRING(@Stt_rec, 5, LEN(@Stt_rec) - 4)

	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNG', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	-- Tao bang tam
	SELECT 0 as col1
		INTO #ct70tmp

	EXEC ('SELECT ph.*, ct.Stt_rec0, ct.ma_kho_i as ma_kho,ct.ma_kho_i as ma_khon,ma_vt,tk_vt, so_luong, so_luong as sl_nhap,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE 
		(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN gia_nt ELSE gia_nt0 END) 
	END AS gia_nt,
	CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN gia ELSE gia0 END as gia, 
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE 
		(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN tien_nt ELSE tien_nt0 END) 
	END AS tien_nt_n, 
	CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN tien ELSE tien0 END as tien_nhap, 
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE gia_nt0 END AS gia_nt0,  gia0,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE tien_nt0 END AS tien_nt0, tien0,
	CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) AND
		ph.ma_nt <> '''+@Ma_nt0+''' THEN cp_nt ELSE 0 END as cp_nt,
	CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN cp ELSE 0 END as cp,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue, 
	1 AS nxt, 0 AS ct_dc ' + @fieldJoin + ',
	gia0 as gia_gom_thue, gia_nt0 as gia_cp_nt, gia0 as gia_cp,
	ct.dvt as dvt, ct.dvt1 as dvt1, ct.he_so1 as he_so1,
	ct.so_luong1 as so_luong1, ct.so_luong1*0 as sl_nhap1, ct.so_luong1*0 as sl_xuat1,
	ct.gia0*0 as gia01, ct.gia_nt0*0 as gia_nt01,
	ct.gia*0 as gia1, ct.gia_nt*0 as gia_nt1
		INTO #Tmp
	FROM #PH77Tmp ph INNER JOIN #CT77Tmp ct ON ph.stt_rec = ct.stt_rec;
	
	UPDATE #Tmp SET sl_nhap1 = so_luong, sl_nhap = so_luong1,
	gia1 = gia, gia_nt1 = gia_nt
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;
	
	Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp''; ')

	IF EXISTS (SELECT 1 FROM #ct70tmp WHERE (t_cp != 0 OR t_cp_nt != 0) AND (ISNULL(Ma_kh_i,'') NOT LIKE '' AND Ma_kh_i NOT LIKE Ma_kh))
		BEGIN
			--Cap nhat lai tien
			UPDATE #ct70tmp SET tien_nt_n = tien_nt0, tien_nhap = tien0,
					gia_nt = gia_nt0, --CASE WHEN sl_nhap = 0 THEN 0 ELSE ROUND(tien_nt0/sl_nhap, @Round_Gia_nt) END, 
					gia = gia0, --CASE WHEN sl_nhap = 0 THEN 0 ELSE ROUND(tien0/sl_nhap, @Round_Gia) END,
					gia_cp_nt = gia_nt0, --CASE WHEN sl_nhap = 0 THEN 0 ELSE ROUND(tien_nt0/sl_nhap, @Round_Gia_nt) END, 
					gia_cp = gia0 --CASE WHEN sl_nhap = 0 THEN 0 ELSE ROUND(tien0/sl_nhap, @Round_Gia) END
		END
		ELSE
			UPDATE #ct70tmp SET 
					gia_nt = ph.gia_nt0 + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
					gia = ph.gia0 + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
					gia_cp_nt = ph.gia_nt0 + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
					gia_cp = ph.gia0 + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END
				FROM #ct70tmp ph INNER JOIN #CT77Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
	
	
	UPDATE #ct70tmp SET gia1 = gia, gia_nt1 = gia_nt, gia01 = gia0, gia_nt01 = gia_nt0
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;
	UPDATE #ct70tmp SET gia = ROUND(gia1/he_so1, @Round_Gia), gia_nt = ROUND(gia_nt1/he_so1, @Round_Gia),
						gia0 = ROUND(gia01/he_so1, @Round_Gia), gia_nt0 = ROUND(gia_nt01/he_so1, @Round_Gia)
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0
	
	UPDATE #ct70tmp SET gia_nt0 = 0, gia_nt = 0, gia_nt1 = 0, gia_nt01 = 0 where ma_nt = @Ma_nt0
		
	UPDATE #ct70tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00 
	DECLARE @FieldsOut VARCHAR(4000)
	EXEC [GetMergeFields] '#ct70tmp','CT70',@FieldsOut OUTPUT

	--Luu the kho
	EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #ct70tmp')


	IF EXISTS (SELECT 1 FROM #ct70tmp WHERE (t_cp != 0 OR t_cp_nt != 0) AND (ISNULL(Ma_kh_i,'') NOT LIKE '' AND Ma_kh_i NOT LIKE Ma_kh))
	BEGIN
		declare @tong_thue_nt_cp udt_tien_nt,@tong_thue_cp udt_tien,@tong_thue_nt_cp_ct udt_tien_nt,@tong_thue_cp_ct udt_tien
		
	--170828160107
	--170823161630
	UPDATE #ct70tmp SET ma_nx = CASE WHEN ISNULL(ph.tk_i, '') = '' THEN ma_nx ELSE ph.tk_i END, 
			Ma_kh = ph.Ma_kh_i,
		gia_nt = CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN ph.gia_nt ELSE
						CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END
					END,
		gia = CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN ph.gia ELSE
						CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END
					END
	FROM #ct70tmp ph INNER JOIN #CT77Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0

		UPDATE #ct70tmp SET gia_nt = 0
			WHERE ma_nt = @Ma_nt0
	
		UPDATE #ct70tmp
		SET tien_nt_n = CASE WHEN ph.ma_nt LIKE @Ma_nt0 THEN 0 ELSE ct.cp_nt END,
			tien_nhap = ct.cp, cp_nt = CASE WHEN ph.ma_nt LIKE @Ma_nt0 THEN 0 ELSE ct.cp_nt END,
			cp = ct.cp,
			gia_cp_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
			gia_cp = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
			gia_gom_thue = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
			--170828160107
			--170823161630
			--gia_nt = 0,gia = 0,
			gia_nt0 = 0,gia0 = 0,
			sl_nhap = 0,tien_nt0 = 0,tien0=0		
		FROM #ct70tmp ph INNER JOIN #CT77Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
		--Tinh va phan bo lai tien thue cho chi phi
		SELECT @tong_thue_nt_cp = ISNULL(SUM(ctgt.t_thue_nt),0) ,
				@tong_thue_cp = ISNULL(SUM(ctgt.t_thue),0)
		FROM #CT77GTTmp ctgt
		WHERE EXISTS(SELECT 1 FROM #ct70tmp ph WHERE ISNULL(ph.Ma_kh_i,'''') NOT LIKE '' AND
						ph.Ma_kh_i = ctgt.ma_kh)
		--Tinh lai thue
		UPDATE #ct70tmp
		SET thue_nt = CASE WHEN ma_nt LIKE @Ma_nt0 OR t_cp_nt = 0 THEN 0 ELSE ROUND((cp_nt/t_cp_nt) * @tong_thue_nt_cp, @Round_nt) END,
			thue = CASE WHEN t_cp = 0 THEN 0 ELSE ROUND((cp/t_cp) * @tong_thue_cp, @Round) END

		
		SELECT @tong_thue_nt_cp_ct = SUM(thue_nt) ,@tong_thue_cp_ct = SUM(thue) FROM #ct70tmp
		
		UPDATE #ct70tmp SET thue_nt = thue_nt + CASE WHEN ma_nt LIKE @Ma_nt0 THEN 0 ELSE ROUND(@tong_thue_nt_cp - @tong_thue_nt_cp_ct, @Round_nt) END,
			thue = thue + ROUND(@tong_thue_cp - @tong_thue_cp_ct, @Round)
		WHERE stt_rec0 = 1
		
		
		--Luu so kho
		EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
				SELECT ' + @FieldsOut + '
				FROM #ct70tmp')
	END

	--Lay so lieu
	EXEC ('SELECT ph.*, ct.stt_rec as stt_rec_pn, ct.Stt_rec0, ct.ma_kho_i as ma_kho, ct.ma_kho_i as ma_khon,
	ma_vt,tk_vt,tk_nvl,so_luong as sl_xuat, CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE gia_nt END AS gia_nt, gia,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE tien_nt END AS tien_nt_x, tien as tien_xuat,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE gia_nt0 END AS gia_nt0, gia0,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE tien_nt0 END AS tien_nt0, tien0,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE cp_nt END AS cp_nt, cp,
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue,
	ct.dvt as dvt, ct.dvt1 as dvt1, ct.he_so1 as he_so1,
	ct.so_luong as so_luong, ct.so_luong1 as so_luong1, ct.so_luong1*0 as sl_nhap1, ct.so_luong1*0 as sl_xuat1,
	ct.gia0*0 as gia01, ct.gia_nt0*0 as gia_nt01,
	ct.gia*0 as gia1, ct.gia_nt*0 as gia_nt1,
	2 AS nxt, 0 AS ct_dc ' + @fieldJoin + '
		INTO #Tmp
	FROM #PH77Tmp ph INNER JOIN #CT77Tmp ct ON ph.stt_rec = ct.stt_rec;
	
	UPDATE #Tmp SET sl_xuat1 = so_luong, sl_xuat = so_luong1
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;
	
	Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp''; ')
	
	UPDATE #ct70tmp SET gia1 = gia, gia_nt1 = gia_nt, gia01 = gia0, gia_nt01 = gia_nt0
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;
	UPDATE #ct70tmp SET gia = ROUND(gia1/he_so1, @Round_Gia), gia_nt = ROUND(gia_nt1/he_so1, @Round_Gia),
						gia0 = ROUND(gia01/he_so1, @Round_Gia), gia_nt0 = ROUND(gia_nt01/he_so1, @Round_Gia)
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0
	UPDATE #ct70tmp SET gia_nt0 = 0, gia_nt = 0, gia_nt1 = 0, gia_nt01 = 0 where ma_nt = @Ma_nt0
	
	UPDATE #ct70tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	

	UPDATE a SET px_gia_dd = 1
	FROM #ct70tmp a JOIN dmvt b ON a.ma_vt = b.ma_vt 
	WHERE b.gia_ton = 3

	--133400245
	UPDATE #ct70tmp SET gia_nt = 0, gia = 0, tien_nt_x = 0, tien_xuat = 0, gia_nt0 = 0, gia0 = 0,
		tien_nt0 = 0, tien0 = 0,cp_nt = 0, cp = 0, thue_nt = 0, thue = 0
	WHERE px_gia_dd = 0
	EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00 
	SET @FieldsOut = ''
	EXEC [GetMergeFields] '#ct70tmp','CT70',@FieldsOut OUTPUT

	UPDATE #ct70Tmp SET ma_nx = tk_nvl, ma_ct = 'PXG', stt_rec = @Stt_rec_pn, stt_rec_pn = stt_rec

	--Luu the kho
	EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #ct70tmp')


END





GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];4
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Lay danh sach tai khoan vat tu
	DECLARE @cTk_tk_vt udt_tk_list

	SELECT TOP 1 @cTk_tk_vt = Value
	FROM options
	WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNG', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ctgt.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldGT,',');
	END

	SELECT 0 as col1
		INTO #ctgttmp

	--Lay so lieu
	EXEC ('SELECT ph.stt_rec, ctgt.stt_rec0, ph.ma_dvcs, ctgt.mau_bc, ph.ma_ct, ph.ngay_lct, ph.ngay_ct,gia_nt, gia, ctgt.thue_suat,
		   ph.so_ct, ctgt.ngay_ct0, ctgt.so_ct0, ctgt.so_seri0, ctgt.ma_kh, ctgt.ten_kh, ctgt.kh_mau_hd,
		   ma_qs,
		   ctgt.dia_chi, ctgt.ma_so_thue, ph.ma_nt, ph.ty_gia, ph.ty_giaf, ctgt.ten_vt, ctgt.so_luong,
		   CASE WHEN ph.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt END as t_tien_nt, ctgt.t_tien,
   		   CASE WHEN ph.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_thue_nt END as t_thue_nt, ctgt.t_thue,
		   ctgt.tk_thue_no, ctgt.ma_kh2, ctgt.tk_du, ctgt.ghi_chu, ctgt.ma_kho, ctgt.ma_thue,
		   ph.ma_gd, ctgt.ma_ms, ctgt.thue_suat as thue_suat0,
		   ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status 
		   ' + @fieldJoin + '
		INTO #Tmp
	FROM #PH77Tmp ph INNER JOIN #CT77GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec

	Exec CopyColumnFromTable ''#Tmp'', ''#ctgttmp''; ')

	--Cap nhat ngay gio
	UPDATE #ctgttmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	EXEC [ChangeFreeCodeInTable] '#ctgttmp', @fieldGT, @fieldCT00 
	DECLARE @FieldsOut VARCHAR(4000)
	EXEC [GetMergeFields] '#ctgttmp','CTGT30',@FieldsOut OUTPUT

	--Luu so thue
	EXEC ('INSERT INTO CTGT30 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #ctgttmp')

END




GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];10
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @cGroupBy varchar(1024)
	--Gan cac cot can nhom
	SET @cGroupBy = 'stt_rec, tk_vt'
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	--Tao cau lenh insert
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', tien_nt0, tien0 '
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', cp_nt, cp '
	SET @Sql = @Sql + ', tk_vt ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt0) tien_nt0, SUM(tien0) tien0'
	SET @Sql = @Sql + ', SUM(tien_nt) tien_nt, SUM(tien) tien'
	SET @Sql = @Sql + ', SUM(cp_nt) cp_nt, SUM(cp) cp'
	SET @Sql = @Sql + ', tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

	--Thuc thi va tra ket qua
	EXECUTE(@Sql)
END




GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];11
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cGroupBy varchar(1024)

	--Gan cac cot can nhom
	SET @cGroupBy = 'stt_rec, tk_thue_no,tk_du'
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', t_thue_nt, t_thue, tk_du'
	SET @Sql = @Sql + ', tk_thue_no, ten_vt, ma_kh2 ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', MAX(ngay_ct0), MAX(so_ct0), MAX(so_seri0)'
	SET @Sql = @Sql + ', SUM(t_thue_nt) t_thue_nt, SUM(t_thue) t_thue, tk_du'
	SET @Sql = @Sql + ', tk_thue_no, MAX(ten_vt), MAX(ma_kh2) '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	--Gan dieu kien loc
	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql + Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

	--Tra so lieu
	EXECUTE(@Sql)
END





GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];20
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	DECLARE @cGroupBy varchar(1024)
	--Gan cac cot can nhom
	SET @cGroupBy = 'stt_rec,tk_nvl, tk_vt'
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	--Tao cau sql dong
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ',tk_nvl, tk_vt ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt) tien_nt, SUM(tien) tien'
	SET @Sql = @Sql + ',tk_nvl, tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

	--Them dieu kien loc
	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

	--Thuc thi va tra ket qua
	EXECUTE(@Sql)
END




GO







CREATE PROCEDURE [dbo].[INCTPNG-Post];30
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @Dk char(1)
	SET @Dk = '0';
	DECLARE @cTk_tk_vt udt_tk_list
	
	--La danh sach tai khoan vat tu
	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	SELECT @Dk = CASE WHEN dbo.InList0(ma_nx, @cTk_tk_vt, ',') = 0 THEN '0' ELSE '1' END
	FROM #PH77Tmp


	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNG', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ctgt.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldGT,',');
	END

	SELECT 0 as col1
		INTO #ctgttmp
		
	Select ph.*
	Into #ctttRow --dung de tao stt_rec khi co nhieu dong
	FROM #PH77Tmp ph INNER JOIN #CT77GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec
	

		--Lay so lieu can luu
		EXEC ('SELECT IDENTITY(int, 1,1) AS id, ph.stt_rec, ph.stt_rec as stt_rec_pn, '''' as stt_rec_tt, ph.ma_ct, ph.ma_qs,
			   ph.ngay_ct, ph.so_ct, ctgt.ngay_ct0, ctgt.so_ct0, ctgt.so_seri0 as so_seri,
			   ph.dien_giai, ph.ma_kh, ph.ma_nx, ph.ty_gia, ph.ty_giaf, tk.ma_nt, ctgt.tk_du as tk,
			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt END as t_tien_nt, ctgt.t_tien,
			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt END as t_tien_nt0, ctgt.t_tien as t_tien0,
   			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_thue_nt END as t_thue_nt, ctgt.t_thue,
   			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt + ctgt.t_thue_nt END as t_tt_nt, ctgt.t_tien + ctgt.t_thue as t_tt,
   			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt + ctgt.t_thue_nt END as t_tt_nt0, ctgt.t_tien + ctgt.t_thue as t_tt0,
			   CASE WHEN tk.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ph.t_cp_nt END as t_cp_nt, ph.t_cp as t_cp,
   			   CASE WHEN tk.ma_nt = '''+@Ma_nt0+''' THEN ctgt.t_tien + ctgt.t_thue ELSE ctgt.t_tien_nt + ctgt.t_thue_nt END  as tien_hd,
   			   0 as ma_tt, ph.loai_ct, ctgt.ma_thck,
   			   0 as tat_toan,ctgt.han_tt, ph.ma_gd, ph.ma_dvcs, 
   			   ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status 
			   ' + @fieldJoin + '
			INTO #Tmp
		FROM #PH77Tmp ph INNER JOIN #CT77GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec
				LEFT JOIN dmtk tk ON ctgt.tk_du = tk.tk;
		Exec CopyColumnFromTable ''#Tmp'', ''#ctgttmp''; ')

		---0
		--select * From #ctgttmp where id = @i
		Delete #ctgttmp Where IsNull(ngay_ct, '') = ''
		
		UPDATE #ctgttmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
		[time] = CONVERT(Char(10), GetDate(), 108),
		stt_rec = dbo.[GetStt_rec_tt#2](ma_ct, 30,id - 1)
		
		EXEC [ChangeFreeCodeInTable] '#ctgttmp', @fieldGT, @fieldCT00 
		--Lay cac cot can luu
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#ctgttmp','CTTT30',@FieldsOut OUTPUT

		--Luu thanh toan
		EXEC ('INSERT INTO CTTT30 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ctgttmp')

END
