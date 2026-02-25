IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'POCTPNB-Post' AND type = 'P')
 DROP PROCEDURE [POCTPNB-Post]

GO
CREATE PROCEDURE [dbo].[POCTPNB-Post]
	@Stt_rec udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE 'PNB' AND stt_rec LIKE @Stt_rec
	--Xoa so du khach hang
	EXEC dbo.DeleteSdkh13 @Stt_rec
	--Xoa so du ton kho tuc thoi
	EXEC dbo.DeleteTon13 @Stt_rec

	SELECT * INTO #PH72Tmp FROM PH72 WHERE stt_rec = @Stt_rec
	SELECT a.*,b.dvt as dvt INTO #CT72Tmp FROm CT72 as a LEFT JOIN dmvt as b ON a.ma_vt = b.ma_vt WHERE a.stt_rec = @Stt_rec
	SELECT * INTO #CT72GTTmp FROm CT72GT WHERE stt_rec = @Stt_rec AND RTRIM(so_ct0) != ''
	
	DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PH72Tmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct
	
	--Cai dat gia tri mac dinh	
	EXEC Setnulltodefaultvalueoftempdb '#PH72Tmp', 'id;row_id;ngay_ct0'
	EXEC Setnulltodefaultvalueoftempdb '#CT72Tmp', 'id'
	EXEC Setnulltodefaultvalueoftempdb '#CT72GTTmp', 'id'
	
	DECLARE @cStatus CHAR(1),@cma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
	SELECT @cStatus = Status, @Ma_ct = ma_ct FROM #PH72Tmp
	
	SELECT TOP 1 @cMa_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @cMa_nt0 IS NULL SET @cMa_nt0 = 'VND'
	
	--Xu ly theo quan ly hoa don
	exec [POCTPNB-PostCTHHD] @Stt_rec	
	
	--Xoa so lieu cu
	DELETE ct00 WHERE stt_rec = @Stt_rec;
	DELETE ct70 WHERE stt_rec = @Stt_rec;
	DELETE CTGT30 WHERE stt_rec = @Stt_rec;
	DELETE CTTT30 WHERE stt_rec_pn = @Stt_rec
	
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT70') = 1
		EXEC [POCTPNB-Post];3 @Stt_rec, @cStatus, @cma_nt0	--Post CT70
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT00') = 1
	BEGIN
		EXEC [POCTPNB-Post];2 @Stt_rec, @cStatus, @cma_nt0	--Post CT00
		EXEC [POCTPNB-Post];4 @Stt_rec, @cStatus, @cma_nt0	--Post CTGT30
		EXEC [POCTPNB-Post];30 @Stt_rec, @cStatus, @cma_nt0	--Post CTTT30
	END

	--Cap nhat so du khach hang
	EXEC dbo.UpdateSdkh13 @Stt_rec
	--Cap nhat ton kho tuc thoi
	EXEC dbo.UpdateTon13 @Stt_rec
	
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] 'PNB', @Stt_rec
	END CATCH; 
END




GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];2 --Post CT00
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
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
	DECLARE @cSqlstr VarChar(MAX)
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	
	--Tao bang tam
	SELECT *, IDENTITY(INT,1,1) nh_dk, 0 AS Kind
		INTO #HtTmp
	FROM #CT72Tmp
	WHERE 1 = 0;
	
	EXEC [Dbo].[PostTable] 'PNB', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[POCTPNB-Post];10 '#CT72Tmp', '#HtTmp','', @fieldCT
	
	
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
	exec('SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.ma_nx as tk, ph.ma_ct, ph.Ngay_ct, 
		ph.So_ct, ph.Ngay_lct, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,
		ph.Ma_nt, ph.ty_gia, ph.ty_giaf,CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as [date], CONVERT(Char(10), GetDate(), 108) as [time], ph.user_id, 
		ph.date0, ph.time0, ph.user_id0, ph.status, ct.Stt_rec0, ''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, 
		CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien_nt ELSE ct.Tien_nt0 END as ps_co_nt, 
			CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien ELSE ct.Tien0 END as ps_co, 
		0 as ps_no_nt, 0 as ps_no,
		ct.tk_vt as tk_du,1 AS ct_nxt, ''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
			INTO #Tmp
		FROM #Ph72Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE ct.Kind = 0 AND dbo.InList0(ph.ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0
			  and (ct.Tien_nt0 <> 0 or ct.Tien0 <> 0)
		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
		
		if(Select Count(1) From #CT00Tmp) > 0
		Begin
 			UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @cMa_nt0
			
			--Cap nhat thong tin truong tu do
			EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
			--Lay cac thong tin truong can luu
			DECLARE @FieldsOut VARCHAR(4000)
			EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

			--Luu vao so cai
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
		End
	
	--Lay so lieu	
	exec('SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, CASE WHEN ISNULL(ph.tk_i,'''') LIKE '''' THEN ph.ma_nx ELSE ph.tk_i END as tk, 
		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,ph.date0, ph.time0, ph.user_id0, ph.status,
		CASE WHEN ISNULL(ph.Ma_kh_i,'''') LIKE '''' THEN ph.ma_kh ELSE ph.Ma_kh_i  END as ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,
		ph.Ma_nt, ph.ty_gia, ph.ty_giaf,CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as [date], CONVERT(Char(10), GetDate(), 108) as [time], ph.user_id, 
		ct.Stt_rec0, ''C'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.cp_nt as ps_co_nt, ct.cp as ps_co, 0 as ps_no_nt, 0 as ps_no,
		ct.tk_vt as tk_du,1 AS ct_nxt, ''C'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
			INTO #Tmp
		FROM #Ph72Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE ct.Kind = 0 
				AND ((ISNULL(ph.tk_i,'''') NOT LIKE '''' AND dbo.InList0(ph.tk_i,''' + @cTk_tk_vt+ ''', '','') = 0 AND ph.tk_i NOT LIKE ph.ma_nx) 
					OR (ISNULL(ph.Ma_kh_i,'''') NOT LIKE '''' AND ph.Ma_kh_i NOT LIKE ph.Ma_kh))
				and (ct.cp_nt <> 0 or ct.cp <> 0)
		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

		--Kiem tra xem co so lieu khong		
		if(Select Count(1) From #CT00Tmp) > 0
		Begin
 			UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @cMa_nt0
			--Cap nhat thong tin truong tu do			
			EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
			--Lay cac thong tin cot can luu
			DECLARE @FieldsOutCP VARCHAR(4000)
			EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOutCP OUTPUT

			--Luu so cai
			EXEC ('INSERT INTO CT00 ( ' + @FieldsOutCP + ')
			SELECT ' + @FieldsOutCP + '
			FROM #Ct00Tmp')
			
			--Post dinh khoan dao
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
			exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

			EXEC ('INSERT INTO CT00 ( ' + @FieldsOutCP + ')
			SELECT ' + @FieldsOutCP + '
			FROM #Ct00Tmp')
		End
	
	--Lay so lieu
	exec('SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.tk_thue_nk as tk, 
		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,
		ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,
		ph.Ma_nt, ph.ty_gia, ph.ty_giaf,CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as [date], CONVERT(Char(10), GetDate(), 108) as [time], ph.user_id, 
		ph.date0, ph.time0, ph.user_id0, ph.status,
		ct.Stt_rec0, ''N'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.nk_nt as ps_co_nt, ct.nk as ps_co, 0 as ps_no_nt, 0 as ps_no,
		ct.tk_vt as tk_du,1 AS ct_nxt, ''N'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
			INTO #Tmp
		FROM #Ph72Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE ct.Kind = 1 AND (ct.nk_nt <> 0 or ct.nk <> 0);
		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
	
	--Kiem tra xem co so lieu khong
	if(Select Count(1) From #CT00Tmp) > 0
	Begin
		--Gan phat sinh
 		UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @cMa_nt0
		
		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
		EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')
	End
	
	--Lay so lieu
	exec('SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, 
		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,
		ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,
		ph.Ma_nt, ph.ty_gia, ph.ty_giaf,CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as [date], CONVERT(Char(10), GetDate(), 108) as [time], ph.user_id, 
		ph.date0, ph.time0, ph.user_id0, ph.status, ph.tk_thue_db as tk,
		ct.Stt_rec0, ''D'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.db_nt as ps_co_nt, ct.db as ps_co, 0 as ps_no_nt, 0 as ps_no,
		ct.tk_vt as tk_du,1 AS ct_nxt,''D'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
			INTO #Tmp
		FROM #Ph72Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE ct.Kind = 2 AND (ct.db_nt <> 0 OR ct.db <> 0);
		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
		
	--Kiem tra xem co dong nao khong
	if(Select Count(1) From #CT00Tmp) > 0
	Begin
		--Gan phat sinh
 		UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @cMa_nt0
		
		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
		EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')
	End
	
	--Tao bang tam
	SELECT *, (SELECT udt_nk_dk FROM udt WHERE 1 = 0) nh_dk
		INTO #ThueTmp
	FROM #CT72GTTmp
	WHERE 1 = 0;

	EXEC [Dbo].[POCTPNB-Post];11 '#CT72GTTmp', '#ThueTmp','', @fieldGT

	DECLARE @fieldJoinGT NVARCHAR(MAX)
	SET @fieldJoinGT = '';
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT *
			INTO #fieldGT
		FROM dbo.Split(@fieldGT,',');
		
		SELECT @fieldJoinGT = CASE WHEN LEN(@fieldJoinGT) = 0 THEN ', ' 
						ELSE @fieldJoinGT + ', '
						END + 't.' + dbo.TRIM(items)
		FROM #fieldGT;
		
	END
	
	SELECT 0 AS COL1 
	INTO #CtgtTmp
	
	--Lay so lieu
	exec('SELECT ph.Stt_rec,ph.ma_dvcs,ph.ma_gd,ph.ma_qs, ph.ma_ct,ph.Ngay_ct,ph.Ngay_lct,ph.so_ct, t.Ma_kh, 
				t.ten_vt,
				ph.Dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,t.tk_thue_no as tk_du,
				ph.Ma_nt,ph.ty_gia, ph.ty_giaf,	ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status,
				t.stt_rec0, ''T'' + STR(0+Nh_dk,1) as nh_dk, ''T'' + STR(0+Nh_dk,1) as nh_dkc,
				t.t_thue_nt ps_co_nt, t.t_thue ps_co, 0 as ps_no_nt, 0 as Ps_no,t.ngay_ct0,
				t.tk_du as Tk, 1 as ct_nxt ' + @fieldJoinGT + '
			INTO #Tmp
		FROM #Ph72Tmp ph JOIN #ThueTmp t ON ph.stt_rec = t.stt_rec
			LEFT JOIN dmtk tk ON t.tk_thue_no = tk.tk
		WHERE (t.t_thue_nt <> 0 OR  t.t_thue <> 0)
		Exec CopyColumnFromTable ''#Tmp'', ''#CtgtTmp''; ')

	--Xoa so lieu khong hop le
	Delete #CtgtTmp Where IsNull(ngay_ct0, '') = ''
	
	if(Select Count(1) From #CtgtTmp) > 0
	Begin
		--Gan phat sinh va ngay gio
 		UPDATE #CtgtTmp SET ps_co_nt = 0 WHERE ma_nt = @cMa_nt0
		UPDATE #CtgtTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
							[time] = CONVERT(Char(10), GetDate(), 108),
 							--http://forum.fast.com.vn/showthread.php?t=20436
 							dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vt, '') != '' THEN ten_vt ELSE dien_giai0 END 	                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       
		
		--Cap nhat thong tin truong tu do
		EXEC [ChangeFreeCodeInTable] '#CtgtTmp', @fieldJoinGT, @fieldCT00 
		--Lay danh sach cot can luu
		EXEC [GetMergeFields] '#CtgtTmp','CT00',@FieldsOut OUTPUT
		
		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CtgtTmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#CtgtTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#CtgtTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#CtgtTmp','ps_no_nt','ps_co_nt'
		--exec [ChangeValueFieldsInTable] '#CtgtTmp','ma_kh','ma_kh2'

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CtgtTmp')
	End
END





GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];3
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
		
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNB', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
					ELSE @fieldJoin + ', '
					END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	--Tao bang tam
	SELECT 0 as col1
		INTO #ct70tmp
	
	--Chuan bi so lieu de luu
	exec ('SELECT ph.*,ct.Stt_rec0, ct.ma_kho_i as ma_kho, '''' as ma_khon,ma_vt,tk_vt, so_luong, so_luong as sl_nhap,
				CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE 
				(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN gia_nt ELSE gia_nt0 END)  END AS gia_nt,
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN gia ELSE gia0 END as gia,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE 
				(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN tien_nt ELSE tien_nt0 END) END AS tien_nt_n, 
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN tien ELSE tien0 END as tien_nhap, 
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE gia_nt2 END AS gia_gom_thue_nt, gia2 as gia_gom_thue,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE gia_nt0 END AS gia_nt0, gia0,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE tien_nt0 END AS tien_nt0, tien0,
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) AND
				ph.ma_nt <> '''+@cma_nt0+''' THEN cp_nt ELSE 0 END as cp_nt,
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN cp ELSE 0 END as cp,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE 
				(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) OR thue_nk_cp = 0 THEN nk_nt ELSE ROUND(tien_nt1 * ts_nk / 100,'+@Round_nt+') END)  END AS nk_nt,
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) OR thue_nk_cp = 0 THEN nk ELSE ROUND(ROUND(tien_nt1 * ts_nk / 100,'+@Round+') * ty_gia,'+@Round+') END as nk,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE 
				(CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) OR thue_nk_cp = 0 THEN db_nt ELSE ROUND((tien_nt1+ROUND(tien_nt1 * ts_nk / 100,'+@Round_nt+')) * ts_db / 100,'+@Round_nt+') END)  END AS db_nt,
			CASE WHEN (ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) OR thue_nk_cp = 0 THEN db ELSE ROUND(ROUND((tien_nt1+ROUND(tien_nt1 * ts_nk / 100,'+@Round+')) * ts_db / 100,'+@Round+') * ty_gia,'+@Round+') END as db,
			ct.ts_nk, ct.ts_db, 
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE ct.gia_nt1 END AS gia_nt1,ct.gia1,
			1 as nxt, 0 as ct_dc ' + @fieldJoin + ' , 
			gia_nt0 as gia_cp_nt, gia0 as gia_cp,
			ct.dvt as dvt, ct.dvt1 as dvt1, ct.he_so1 as he_so1,
			ct.so_luong1 as so_luong1, ct.so_luong1*0 as sl_nhap1,
			ct.gia0*0 as gia01, ct.gia_nt0*0 as gia_nt01
				INTO #tmp
		FROM #PH72Tmp ph INNER JOIN #CT72Tmp ct ON ph.stt_rec = ct.stt_rec;
		
		DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT;
		SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA'';
		SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA_NT'';
		SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND'';
		SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_NT'';
	
		UPDATE #Tmp SET sl_nhap1 = so_luong, sl_nhap = so_luong1,
		gia01 = gia0, gia_nt01 = gia_nt0
		WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

		UPDATE #Tmp SET gia0 = ROUND(gia01/he_so1, @Round_Gia), gia_nt0 = ROUND(gia_nt01/he_so1, @Round_Gia)
		WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

		UPDATE #tmp SET gia_nt0 = 0 where ma_nt = ''' + @cma_nt0 + ''' ;
	
		
		Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp''; ')

	--Kiem tra xem co so lieu khong		
	if(Select Count(1) From #ct70tmp) > 0
	Begin	
	UPDATE #ct70tmp SET 
			gia_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nt_n/so_luong, @Round_Gia_nt) END,
			gia = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nhap/so_luong, @Round_Gia) END,
			--170925140119
			gia_cp_nt = ph.gia_gom_thue_nt + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(cp_nt/ph.so_luong, @Round_Gia_nt) END,
			gia_cp = ph.gia_gom_thue + CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(cp/ph.so_luong, @Round_Gia) END
		FROM #ct70tmp ph 
	
		UPDATE #ct70tmp SET gia_nt = 0
			WHERE ma_nt = @cma_nt0
			
		IF EXISTS (SELECT 1 FROM #ct70tmp WHERE (t_cp != 0 OR t_cp_nt != 0) AND (ISNULL(Ma_kh_i,'') NOT LIKE '' AND Ma_kh_i NOT LIKE Ma_kh))
		BEGIN
			--Cap nhat lai tien
			UPDATE #ct70tmp SET tien_nt_n = tien_nt_n + nk_nt + db_nt, tien_nhap = tien_nhap + nk + db
			UPDATE #ct70tmp SET 
					gia_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nt_n/so_luong, @Round_Gia_nt) END,
					gia = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nhap/so_luong, @Round_Gia) END
				FROM #ct70tmp ph 
			
				UPDATE #ct70tmp SET gia_nt = 0
					WHERE ma_nt = @cma_nt0
		END
		--Cap nhat ngay gio
		UPDATE #ct70tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
		Update #ct70tmp Set nk_nt = 0, db_nt = 0 Where ma_nt = @cma_nt0
		EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00 
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#ct70tmp','CT70',@FieldsOut OUTPUT

		--Luu so kho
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
		FROM #ct70tmp ph INNER JOIN #CT72Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0


		UPDATE #ct70tmp SET gia_nt = 0
			WHERE ma_nt = @cma_nt0
	
			UPDATE #ct70tmp
			SET tien_nt_n = CASE WHEN ph.ma_nt LIKE @cma_nt0 THEN 0 ELSE ct.cp_nt END,
				tien_nhap = ct.cp, cp_nt = CASE WHEN ph.ma_nt LIKE @cma_nt0 THEN 0 ELSE ct.cp_nt END,
				cp = ct.cp,
				gia_cp_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
				gia_cp = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
				gia_gom_thue = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
				--170828160107
				--170823161630
				--gia_nt = 0,gia = 0,
				gia_nt0 = 0,gia0 = 0,
				--gia_gom_thue_nt = 0,gia_gom_thue = 0,
				sl_nhap = 0,tien_nt0 = 0,tien0=0		
			FROM #ct70tmp ph INNER JOIN #CT72Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
			--Tinh va phan bo lai tien thue cho chi phi
			SELECT @tong_thue_nt_cp = ISNULL(SUM(ctgt.t_thue_nt),0) ,
					@tong_thue_cp = ISNULL(SUM(ctgt.t_thue),0)
			FROM #CT72GTTmp ctgt
			WHERE EXISTS(SELECT 1 FROM #ct70tmp ph WHERE ISNULL(ph.Ma_kh_i,'''') NOT LIKE '' AND
							ph.Ma_kh_i = ctgt.ma_kh)
			--Tinh lai thue
			UPDATE #ct70tmp
			SET thue_nt = CASE WHEN ma_nt LIKE @cma_nt0 OR t_cp_nt = 0 THEN 0 ELSE ROUND((cp_nt/t_cp_nt) * @tong_thue_nt_cp, @Round_nt) END,
				thue = CASE WHEN t_cp = 0 THEN 0 ELSE ROUND((cp/t_cp) * @tong_thue_cp, @Round) END
	
			
			SELECT @tong_thue_nt_cp_ct = SUM(thue_nt) ,@tong_thue_cp_ct = SUM(thue) FROM #ct70tmp
			
			UPDATE #ct70tmp SET thue_nt = thue_nt + CASE WHEN ma_nt LIKE @cma_nt0 THEN 0 ELSE ROUND(@tong_thue_nt_cp - @tong_thue_nt_cp_ct, @Round_nt) END,
				thue = thue + ROUND(@tong_thue_cp - @tong_thue_cp_ct, @Round)
			WHERE stt_rec0 =
			 1
			--Tinh va phan bo lai tien thue nk, db
			UPDATE #ct70tmp
			SET	nk_nt = CASE WHEN ph.ma_nt LIKE @cma_nt0 THEN 0 ELSE ct.nk_nt - ph.nk_nt END, nk = ct.nk - ph.nk,
				db_nt = CASE WHEN ph.ma_nt LIKE @cma_nt0 THEN 0 ELSE ct.db_nt - ph.db_nt END, db = ct.db - ph.db
			FROM #ct70tmp ph inner join #CT72Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
			--WHERE ph.thue_nk_cp = 1;
			
			--Tính lại tiền
			UPDATE #ct70tmp SET tien_nt_n = tien_nt_n + nk_nt + db_nt,tien_nhap = tien_nhap + nk + db
			
			--Luu so kho
			EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
					SELECT ' + @FieldsOut + '
					FROM #ct70tmp')
		END
	End
END





GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];4
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNB', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
					ELSE @fieldJoin + ', '
					END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldGT,',');
	END	

	SELECT 0 as col1
		INTO #CTGT30tmp
	--127785260 sua tk du
	exec('SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_ct, ph.ngay_lct,ph.ngay_ct,  ph.so_ct,ct.so_luong, ct.thue_suat, 
		ma_qs,
			ct.ngay_ct0, ct.so_ct0, ct.so_seri0, ct.ma_kh, ct.dia_chi, ct.ma_so_thue, ct.ten_kh, ct.ten_vt,
			ct.Stt_rec0, ph.ma_nt, ph.ty_gia, ph.ty_giaf, ct.ma_kh2, ct.ma_thue, ct.ma_kho, ph.ma_gd,ct.kh_mau_hd,
			ct.mau_bc, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status,ct.tk_thue_no,
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE ct.gia_nt END AS gia_nt, ct.gia, 
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE ct.t_tien_nt END as t_tien_nt, ct.t_tien as t_tien, 
			CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE ct.t_thue_nt END as t_thue_nt, ct.t_thue as t_thue,
			ct.tk_du, ghi_chu, ma_ms, post_gt ' + @fieldJoin + ' 
			INTO #tmp
		FROM #PH72Tmp ph INNER JOIN #CT72GTTmp ct ON ph.stt_rec = ct.stt_rec
			 LEFT JOIN dmthue30 thue on ct.ma_thue = thue.ma_thue
		WHERE ct.loai_hd IN (''2'',''3'');
		
		Delete #tmp WHERE post_gt = 1 and t_thue_nt = 0 and t_thue = 0
		Exec CopyColumnFromTable ''#tmp'', ''#CTGT30tmp''; ')

	UPDATE #CTGT30tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	EXEC [ChangeFreeCodeInTable] '#CTGT30tmp', @fieldGT, @fieldCT00 
	--Lay thong tin cot can luu
	DECLARE @FieldsOut VARCHAR(4000)
	EXEC [GetMergeFields] '#CTGT30tmp','CTGT30',@FieldsOut OUTPUT

	--Luu so thue
	EXEC ('INSERT INTO CTGT30 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CTGT30tmp')
END





GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];10
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	--Gan cac cot can nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_vt'
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields
	--tiền hàng
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0, Kind' 
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tien_nt0, tien0 '
	SET @Sql = @Sql + ', cp_nt, cp '
	SET @Sql = @Sql + ', tk_vt '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0, 0'
	SET @Sql = @Sql + ', SUM(tien_nt0+cp_nt), SUM(tien0+cp)'
	SET @Sql = @Sql + ', SUM(tien_nt0), SUM(tien0)'
	SET @Sql = @Sql + ', SUM(cp_nt), SUM(cp)'
	SET @Sql = @Sql + ', tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	--Them dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	print(@Sql)
	EXECUTE(@Sql)
	
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0, Kind' 
	SET @Sql = @Sql + ', nk_nt, nk '
	SET @Sql = @Sql + ', tk_vt '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0, 1'
	SET @Sql = @Sql + ', SUM(nk_nt), SUM(nk)'
	SET @Sql = @Sql + ', tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	SET @Sql = @Sql + CHAR(13) + ' WHERE ts_nk <> 0 OR nk_nt <> 0 or nk <> 0'
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	
	EXECUTE(@Sql)
	
	--Tao sql dong
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0, Kind' 
	SET @Sql = @Sql + ', db_nt, db '
	SET @Sql = @Sql + ', tk_vt '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0, 2'
	SET @Sql = @Sql + ', SUM(db_nt), SUM(db)'
	SET @Sql = @Sql + ', tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	SET @Sql = @Sql + CHAR(13) + ' WHERE ts_db <> 0 OR db_nt <> 0 or db <> 0'
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	
	--Thuc thi va tra ve ket qua
	EXECUTE(@Sql)
	
END




GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];11
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS  
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	--Gan nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_thue_no, tk_du,ma_kh'
	
	IF LEN(@cFields) <> 0
	SET @cGroupBy = @cGroupBy + ', ' + @cFields
	
	--Tao sql dong
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0, ngay_ct0' 
	SET @Sql = @Sql + ', t_thue_nt, t_thue, ma_kh '
	SET @Sql = @Sql + ', tk_thue_no, ten_vt, tk_du '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0, MAX(ngay_ct0) ngay_ct0'
	SET @Sql = @Sql + ', SUM(t_thue_nt) t_thue_nt, SUM(t_thue) t_thue, ma_kh'
	SET @Sql = @Sql + ', tk_thue_no, MAX(ten_vt), tk_du'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	--Tao dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk =  CAST(stt_rec0 AS INT) '
	
	--Thuc thi va tra ket qua
	EXECUTE(@Sql)
END




GO






 CREATE PROCEDURE [dbo].[POCTPNB-Post];30
@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNB', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
					ELSE @fieldJoin + ', '
					END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldGT,',');
	END	

	--Tao bang tam luu so lieu
	SELECT 0 as col1 INTO #CTGT30tmp
		
	DECLARE @Dk char(1)
	SET @Dk = '0';
	
	DECLARE @cTk_tk_vt udt_tk_list

	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''
	
	SELECT @Dk = CASE WHEN dbo.InList0(ma_nx, @cTk_tk_vt, ',') = 0 THEN '0' ELSE '1' END
	FROM #PH72Tmp
	SELECT 0 as col1 INTO #CTTTTmp
	
	Select ph.*
	Into #ctttRow --dung de tao sttrec khi co nhieu dong
	FROM #PH72Tmp ph INNER JOIN #CT72GTTmp ct ON ph.stt_rec = ct.stt_rec
	
	--Declare @i as int, @rowcount as int
	--Set @i = 1
	--Select @rowcount = Count(1) From #ctttRow
	--While @i <=  @rowcount
	--Begin
		--Lay so lieu
		update #PH72Tmp
		SET tk_i  = ma_nx
		where ISNULL(tk_i,'') like ''
		exec ('SELECT IDENTITY(int, 1,1) AS id, ph.stt_rec, ph.stt_rec as stt_rec_pn, ct.ma_thck,
					'''' as stt_rec_tt, ph.ma_ct, ph.ma_qs, ph.ngay_ct, ph.so_ct,
					0 as ma_tt,ct.han_tt,ph.date, ph.time, ph.user_id, 
					ct.ngay_ct0, ph.ngay_lct, ct.so_ct0, ct.so_seri0 as so_seri,
					CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END as ma_nt, 
					ph.ty_gia, ph.ty_giaf, 
					ph.dien_giai,
					
					CASE WHEN ct.ma_kh = '''' THEN ph.ma_kh ELSE ct.ma_kh END  as ma_kh,  
					CASE WHEN ct.loai_hd = ''1'' THEN tk.tk 
					ELSE tk1.tk 
					END as tk, 
					
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ct.tien_cn_nt END as t_tien_nt, ct.tien_cn as t_tien, 
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ct.tien_cn_nt END as t_tien_nt0, ct.tien_cn as t_tien0, 
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ct.t_thue_nt END as t_thue_nt, ct.t_thue as t_thue,
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ph.t_cp_nt END as t_cp_nt, ph.t_cp as t_cp,
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ph.t_nk_nt END as t_nk_nt, ph.t_nk as t_nk,
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
					ELSE tk1.ma_nt 
					END = '''+@Ma_nt0+''' THEN 0 ELSE ph.t_db_nt END as t_db_nt, ph.t_db as t_db,
					ph.ma_gd, ph.ma_dvcs, 
					ct.loai_hd ,
					CASE WHEN CASE WHEN ct.loai_hd = ''1'' THEN tk.ma_nt 
							ELSE tk1.ma_nt 
							END = '''+@Ma_nt0+''' THEN 
						ct.tien_cn 
					ELSE 
						ct.tien_cn_nt
					END as tien_hd,      
					ph.date0, ph.time0, ph.user_id0, ph.status
					' + @fieldJoin + '
					INTO #Tmp
			FROM #PH72Tmp ph INNER JOIN #CT72GTTmp ct ON ph.stt_rec = ct.stt_rec
				LEFT JOIN dmtk tk ON ph.ma_nx = tk.tk
				LEFT JOIN dmtk tk1 ON ph.tk_i = tk1.tk
			WHERE ct.loai_hd IN (''1'',''3'');
			Exec CopyColumnFromTable ''#Tmp'', ''#CTTTTmp''; ')
	
		---0
	
		Delete #CTTTTmp Where IsNull(ngay_ct, '') = ''
		
		UPDATE #CTTTTmp 
		SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
		[time] = CONVERT(Char(10), GetDate(), 108),
		stt_rec = dbo.[GetStt_rec_tt#2](ma_ct, 30,id - 1)
		--WHERE id = @i

		--Cap nhat cac truong tu do
		EXEC [ChangeFreeCodeInTable] '#CTTTTmp', @fieldGT, @fieldCT00 

		--Lay danh sach cot can luu
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#CTTTTmp','CTTT30',@FieldsOut OUTPUT

		--Luu so thanh toan
		EXEC ('INSERT INTO CTTT30 ( ' + @FieldsOut + ')
				SELECT ' + @FieldsOut + '
				FROM #CTTTTmp ')
				
	--	Set @i = @i + 1
	--End
END
