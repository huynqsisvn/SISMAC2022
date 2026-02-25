IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'POCTPNA-Post' AND type = 'P')
 DROP PROCEDURE [POCTPNA-Post]

GO
CREATE PROCEDURE [dbo].[POCTPNA-Post]
	@Stt_rec udt_para_ma_dm
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE 'PNA' AND stt_rec LIKE @Stt_rec
	
	--Xoa so du khach hang
	EXEC dbo.DeleteSdkh13 @Stt_rec
	
	EXEC dbo.DeleteTon13 @Stt_rec
	
	SELECT * INTO #PH71Tmp FROM PH71 WHERE stt_rec = @Stt_rec
	SELECT a.*,b.dvt as dvt INTO #CT71Tmp FROM CT71 as a LEFT JOIN DMVT as b ON a.ma_vt = b.ma_vt WHERE a.stt_rec = @Stt_rec
	SELECT * INTO #CT71GTTmp FROm CT71GT WHERE stt_rec = @Stt_rec AND RTRIM(so_ct0) != ''
	
	DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PH71Tmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct

	--Cai dat gia tri mac dinh	
	EXEC Setnulltodefaultvalueoftempdb '#PH71Tmp', 'id;row_id;ngay_ct0'
	EXEC Setnulltodefaultvalueoftempdb '#CT71Tmp', 'id'
	EXEC Setnulltodefaultvalueoftempdb '#CT71GTTmp', 'id'
	
	DECLARE @Status CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
	SELECT @Status = Status, @Ma_ct = ma_ct FROM #PH71Tmp

	--Xoa so lieu cu
	DELETE ct70 WHERE stt_rec = @Stt_rec;
	DELETE ct00 WHERE stt_rec = @Stt_rec;
	DELETE CTGT30 WHERE stt_rec = @Stt_rec;
	DELETE CTTT30 WHERE stt_rec_pn = @Stt_rec;

	--Xu ly theo quan ly hoa don
	EXEC [POCTPNA-PostCTHHD] @Stt_rec

	--Khong xu ly 
	if ltrim(rtrim(@Status)) = '0'
		return;
	
	--Lay dong tien hach toan
	SELECT TOP 1 @Ma_nt0 = Value FROM options WHERE RTRIM(name) = 'M_MA_NT0'

	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	IF dbo.GetPostStatus (@Ma_ct, @Status, 'CT70') = 1 and ltrim(rtrim(@Status)) <> '0'
		EXEC [POCTPNA-Post];3 @Stt_rec, @Status, @Ma_nt0	--Post CT70
	IF dbo.GetPostStatus (@Ma_ct, @Status, 'CT00') = 1 and ltrim(rtrim(@Status)) = '2'
	BEGIN

		EXEC [POCTPNA-Post];2 @Stt_rec, @Status, @Ma_nt0	--Post CT00
	
		EXEC [POCTPNA-Post];4 @Stt_rec, @Status, @Ma_nt0	--Post CTGT30
		
		EXEC [POCTPNA-Post];30 @Stt_rec, @Status, @Ma_nt0	--Post CTTT30
	END

	--Cap nhat so du khach hang
	EXEC dbo.UpdateSdkh13 @Stt_rec
	
	--Cap nhat ton kho tuc thoi
	EXEC dbo.UpdateTon13 @Stt_rec
	
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] 'PNA', @Stt_rec
	END CATCH; 
END






GO









 CREATE PROCEDURE [dbo].[POCTPNA-Post];2 --Post CT00
@Stt_rec VARCHAR(50), @Status CHAR(1), @Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	--Lay thong tin danh sach tai khoan vat tu
	DECLARE @cTk_tk_vt udt_tk_list

	SELECT TOP 1 @cTk_tk_vt = Value
	FROM options
	WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	--Sql string
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	SELECT *, (SELECT udt_nk_dk FROM udt WHERE 1 = 0) nh_dk
		INTO #HtTmp
	FROM #CT71Tmp
	WHERE 1 = 0;

	EXEC [Dbo].[PostTable] 'PNA', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[POCTPNA-Post];10 '#CT71Tmp', '#HtTmp','', @fieldCT 

	DECLARE @fieldJoin VarChar(MAX), @fieldJoinGT VarChar(MAX)
	SET @fieldJoin = '';
	SET @fieldJoinGT = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	
	--Tam bang tam
	SELECT 0 AS COL1 
		INTO #CT00Tmp
		
	--Lay so lieu
	exec('	SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.ma_ct, ph.ma_nx, 
				   ph.ngay_ct, ph.so_ct, ph.ngay_lct, ph.ngay_ct0, ph.so_ct0, ph.so_seri0,
				   ph.ma_nx as tk, ph.ma_kh, ph.dien_giai, ph.dien_giai as dien_giai0, ph.ong_ba,
				   ph.ma_nt, ph.ty_gia, ph.ty_giaf, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status, 
			ct.Stt_rec0, ''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, 
			CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien_nt ELSE ct.Tien_nt0 END as ps_co_nt, 
			CASE WHEN (ISNULL(ph.tk_i,'''') LIKE '''' OR ph.tk_i LIKE ph.ma_nx) AND
						(ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i LIKE ph.Ma_kh) THEN ct.Tien ELSE ct.Tien0 END as ps_co, 
			0 as ps_no_nt, 0 as ps_no,
			ct.tk_vt as tk_du, 1 AS ct_nxt,''A'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph71Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			Where dbo.InList0(ph.ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

		
	if(Select count(1) From #CT00Tmp) > 0
	Begin
		--Cap nhat phat sinh va ngay gio
		UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)

		--Cap nhat thong tin truong tu do
		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 

		--Lay cac cot can luu
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

		--Luu
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')

		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#Ct00Tmp','ps_no_nt','ps_co_nt'

		--Luu
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #Ct00Tmp')
	End

	--Lay so lieu
	exec('	SELECT ph.stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.ma_ct, ph.ma_nx,
				   ph.ngay_ct, ph.so_ct, ph.ngay_lct, ph.ngay_ct0, ph.so_ct0, ph.so_seri0,
				   CASE WHEN ISNULL(ph.tk_i,'''') LIKE '''' THEN ph.ma_nx ELSE ph.tk_i END as tk, CASE WHEN ISNULL(ph.Ma_kh_i,'''') LIKE '''' THEN ph.ma_kh ELSE ph.Ma_kh_i  END as ma_kh, ph.dien_giai, ph.dien_giai as dien_giai0, ph.ong_ba,
				   ph.ma_nt, ph.ty_gia, ph.ty_giaf, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status, 
			ct.Stt_rec0, ''C'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.cp_nt as ps_co_nt, ct.cp as ps_co, 0 as ps_no_nt, 0 as ps_no,
			ct.tk_vt as tk_du, 1 AS ct_nxt,''C'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph71Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			Where ((ISNULL(ph.tk_i,'''') NOT LIKE '''' AND dbo.InList0(ph.tk_i,''' + @cTk_tk_vt+ ''', '','') = 0 AND ph.tk_i NOT LIKE ph.ma_nx)
					OR (ISNULL(ph.Ma_kh_i,'''') NOT LIKE '''' AND ph.Ma_kh_i NOT LIKE ph.Ma_kh))
					and (ct.cp_nt != 0 or ct.cp != 0);
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

	
	if(Select count(1) From #CT00Tmp) > 0
	Begin
		--Cap nhat phat sinh va ngay gio
		UPDATE #CT00Tmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)

		--Cap nhat thong tin truong tu do
		EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 

		--Lay thong tin cac cot can luu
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
 
	SELECT *, (SELECT udt_nk_dk FROM udt WHERE 1 = 0) nh_dk
		INTO #HtGtTmp
	FROM #CT71GTTmp
	WHERE 1 = 0;
	select * from #CT71GTTmp
	DECLARE @cSqlstr VarChar(MAX)
	EXEC [Dbo].[POCTPNA-Post];11 '#CT71GTTmp', '#HtGtTmp','', @fieldGT

	--Khai bao bien
	SET @fieldJoinGT = '';

	IF LEN(dbo.TRIM(@fieldGT)) <> 0
	BEGIN
		SELECT *
			INTO #fieldGT
		FROM dbo.Split(@fieldGT,',');
		
		SELECT *
			INTO #fieldCT
		FROM dbo.Split(@fieldCT,',')
		
		SELECT @fieldJoinGT = CASE WHEN LEN(@fieldJoinGT) = 0 THEN ', ' 
						ELSE @fieldJoinGT + ', '
						END + 'ctgt.' + dbo.TRIM(items)
		FROM #fieldGT;
		
		declare  @fieldJoinGTQuery nvarchar(max)
		set @fieldJoinGTQuery =''
		
		;WITH CTE
		AS
		(
			SELECT DISTINCT CASE WHEN b.items IS NULL THEN 'ctgt.' + dbo.TRIM(a.items) 
					ELSE 'CASE WHEN ISNULL(ctgt.' + dbo.TRIM(a.items)+','''') LIKE '''' THEN '''' ELSE ctgt.' 
							+ dbo.TRIM(a.items) + ' END as ' + dbo.TRIM(a.items) END as cmd
			FROM #fieldGT a LEFT JOIN #fieldCT b ON dbo.TRIM(b.items) LIKE dbo.TRIM(a.items) + '%'
		)
		SELECT @fieldJoinGTQuery = CASE WHEN LEN(@fieldJoinGTQuery) = 0 THEN ', ' 
				ELSE @fieldJoinGTQuery + ', '
				END + cmd
		FROM CTE
	
	END

	--Tao bang tam
	SELECT 0 as col1
		INTO #ThueTmp
	
	--Lay so lieu
	--151208201823

	print @fieldJoinGTQuery
	exec('	SELECT ph.stt_rec, ctgt.stt_rec0, ph.ma_dvcs, ph.ma_gd, ph.ma_qs, ph.ma_ct, ph.ma_thck,
			ph.ngay_ct, ph.so_ct, ph.ngay_lct, ctgt.ngay_ct0, ctgt.so_ct0, ctgt.so_seri0, 
			CASE WHEN ISNULL(ph.tk_i,'''') NOT LIKE '''' AND ph.Ma_kh_i = ctgt.ma_kh AND ph.ma_kh <> ph.ma_kh_i THEN ph.tk_i ELSE ph.ma_nx END as tk, ctgt.tk_thue_no as tk_du,
			CASE WHEN ISNULL(ph.Ma_kh_i,'''') LIKE '''' OR ph.Ma_kh_i != ctgt.ma_kh THEN ph.Ma_kh ELSE ctgt.ma_kh END ma_kh, 
			ctgt.ten_vt, ctgt.ten_vt as dien_giai,
			ph.dien_giai as dien_giai0, ph.ong_ba, 
			Case When tk.tk_cn = 1 Then ctgt.ma_kh2 Else ph.ma_kh End as ma_kh2,
			''T'' + REPLACE(STR(ctgt.Nh_dk, 2), '' '', ''0'') Nh_dk, ''T'' + REPLACE(STR(ctgt.Nh_dk, 2), '' '', ''0'') as nh_dkc, ph.ma_nt, 
			0 as ps_no, ctgt.t_thue as ps_co, 0 as ps_no_nt, ctgt.t_thue_nt as ps_co_nt ,
			ph.ty_gia,ph.ty_giaf, 1 as ct_nxt, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0,
			ph.status ' + @fieldJoinGTQuery + @fieldJoin + '
				INTO #Tmp
			FROM #Ph71Tmp ph JOIN #HtGtTmp ctgt ON ph.stt_rec = ctgt.stt_rec
				 LEFT JOIN dmtk tk ON ctgt.tk_thue_no = tk.tk
				 LEFT JOIN (SELECT TOP 1 * FROM #CT71Tmp ct ) ct ON ph.stt_rec = ct.stt_rec
			Where (ctgt.t_thue <> 0 or ctgt.t_thue_nt <> 0) and dbo.InList0(ph.ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#ThueTmp''; ')
	

	Delete #ThueTmp Where IsNull(ngay_ct0, '') = ''
	if(Select Count(1) From #ThueTmp) > 0
	Begin
		--Gan gia tri va cap nhat ngay gio
		UPDATE #ThueTmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #ThueTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
							[time] = CONVERT(Char(10), GetDate(), 108),
 							--http://forum.fast.com.vn/showthread.php?t=20436
 							dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vt, '') != '' THEN ten_vt ELSE dien_giai0 END
 								

		--Cap nhat thong tin truong tu do
		EXEC [ChangeFreeCodeInTable] '#ThueTmp', @fieldJoinGT, @fieldCT00 
		--Lay thong tin cac cot can luu
		EXEC [GetMergeFields] '#ThueTmp','CT00', @FieldsOut OUTPUT

	--update #ThueTmp set dien_giai = dien_giai0
	--select dien_giai,dien_giai0,* from #ThueTmp
		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ThueTmp')


		--Post dinh khoan dao
		
		exec [ChangeValueFieldsInTable] '#ThueTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no_nt','ps_co_nt'
		--exec [ChangeValueFieldsInTable] '#ThueTmp','ma_kh','ma_kh2'
		
		--Luu
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ThueTmp')
		
	End
	
END






GO









 CREATE PROCEDURE [dbo].[POCTPNA-Post];3
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
		--Lay thong tin so le
		DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
		SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
		SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
		SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
		SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
		

	
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNA', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	
	SELECT 0 as col1
		INTO #ct70tmp
	
	EXEC ('SELECT ph.*, ct.Stt_rec0, ct.ma_kho_i as ma_kho, '''' as ma_khon, ma_vt,tk_vt, so_luong, so_luong as sl_nhap,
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
	CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue, 1 AS nxt, 0 AS ct_dc ' + @fieldJoin + ',
	gia0 as gia_gom_thue, gia_nt0 as gia_cp_nt, gia0 as gia_cp,
	ct.dvt as dvt, ct.dvt1 as dvt1, ct.he_so1 as he_so1, 
	ct.so_luong1 as so_luong1, ct.so_luong1*0 as sl_nhap1,
	ct.gia0*0 as gia01, ct.gia_nt0*0 as gia_nt01,
	ct.gia*0 as gia1, ct.gia_nt*0 as gia_nt1
		INTO #Tmp
	FROM #PH71Tmp ph INNER JOIN #CT71Tmp ct ON ph.stt_rec = ct.stt_rec;
	
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT;
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA'';
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA_NT'';
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND'';
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_NT'';
	
	UPDATE #Tmp SET sl_nhap1 = so_luong, sl_nhap = so_luong1,
	gia1 = gia, gia_nt1 = gia_nt,
	gia01 = gia0, gia_nt01 = gia_nt0
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

	UPDATE #Tmp SET gia = ROUND(gia1/he_so1, @Round_Gia), gia_nt = ROUND(gia_nt1/he_so1, @Round_Gia),
	gia0 = ROUND(gia01/he_so1, @Round_Gia), gia_nt0 = ROUND(gia_nt01/he_so1, @Round_Gia)
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

	UPDATE #tmp SET gia_nt = 0, gia_nt0 = 0 where ma_nt = ''' + @Ma_nt0 + ''' ;
	
	Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp''; ')
	
	--UPDATE #ct70tmp SET 
	--		gia_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nt_n/so_luong, @Round_Gia_nt) END,
	--		gia = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(tien_nhap/so_luong, @Round_Gia) END
	--	FROM #ct70tmp ph 
		
	UPDATE #ct70tmp SET 
			gia_cp_nt = ph.gia_nt0 + CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END ELSE
							0
						END,
			gia_cp = ph.gia0 + CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END ELSE
							0
						END
		FROM #ct70tmp ph INNER JOIN #CT71Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
	
	UPDATE #ct70tmp SET gia_nt = gia_cp_nt, gia = gia_cp
	
		UPDATE #ct70tmp SET gia_nt = 0
			WHERE ma_nt = @Ma_nt0
					
	UPDATE #ct70tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
	EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00 
	--Lay thong tin truong can luu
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
		UPDATE #ct70tmp SET ma_nx = CASE WHEN ISNULL(ph.tk_i, '') = '' THEN ma_nx ELSE ph.tk_i END, Ma_kh = ph.Ma_kh_i,
			gia_nt = CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN ph.gia_nt ELSE
							CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END
						END,
			gia = CASE WHEN ISNULL(ph.ma_kh_i, '') = '' OR ph.ma_kh = ph.ma_kh_i THEN ph.gia ELSE
							CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END
						END
		FROM #ct70tmp ph INNER JOIN #CT71Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
	
		UPDATE #ct70tmp SET gia_nt = 0
			WHERE ma_nt = @Ma_nt0
					
		UPDATE #ct70tmp SET tien_nt_n = CASE WHEN ph.ma_nt LIKE @Ma_nt0 THEN 0 ELSE ct.cp_nt END,
			tien_nhap = ct.cp, cp_nt = CASE WHEN ph.ma_nt LIKE @Ma_nt0 THEN 0 ELSE ct.cp_nt END,
			cp = ct.cp, 
			--gia_nt0 = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
			--gia0 = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
			gia_gom_thue = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
			gia_cp_nt = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp_nt/ph.so_luong, @Round_Gia_nt) END,
			gia_cp = CASE WHEN ISNULL(ph.so_luong, 0) = 0 THEN 0 ELSE ROUND(ct.cp/ph.so_luong, @Round_Gia) END,
			--170828160107
			--170823161630
			gia_nt0 = 0, gia0 = 0, 
			--gia_nt = 0, gia = 0,
			sl_nhap = 0, tien_nt0 = 0, tien0=0
		FROM #ct70tmp ph INNER JOIN #CT71Tmp ct ON ph.stt_rec = ct.stt_rec AND ph.stt_rec0 = ct.stt_rec0
		
		--Tinh va phan bo lai tien thue cho chi phi
		SELECT @tong_thue_nt_cp = ISNULL(SUM(ctgt.t_thue_nt),0) ,
				@tong_thue_cp = ISNULL(SUM(ctgt.t_thue),0)
		FROM #CT71GTTmp ctgt
		WHERE EXISTS(SELECT 1 FROM #ct70tmp ph WHERE ISNULL(ph.Ma_kh_i,'''') NOT LIKE '' AND
			ph.Ma_kh_i = ctgt.ma_kh)
		
		--Cap nhat lai thue	
		UPDATE #ct70tmp
		SET thue_nt = CASE WHEN ma_nt LIKE @Ma_nt0 OR t_cp_nt = 0 THEN 0 ELSE ROUND((cp_nt/t_cp_nt) * @tong_thue_nt_cp, @Round_nt) END,
			thue = CASE WHEN t_cp = 0 THEN 0 ELSE ROUND((cp/t_cp) * @tong_thue_cp, @Round) END

		
		SELECT @tong_thue_nt_cp_ct = SUM(thue_nt) ,
				@tong_thue_cp_ct = SUM(thue)
		FROM #ct70tmp
		
		--Tinh lai thue
		UPDATE #ct70tmp
		SET thue_nt = thue_nt + CASE WHEN ma_nt LIKE @Ma_nt0 THEN 0 ELSE ROUND(@tong_thue_nt_cp - @tong_thue_nt_cp_ct, @Round_nt) END,
			thue = thue + ROUND(@tong_thue_cp - @tong_thue_cp_ct, @Round)
		WHERE stt_rec0 = 1
		
		--Luu so kho
		EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
				SELECT ' + @FieldsOut + '
				FROM #ct70tmp')
	END
END





GO








 CREATE PROCEDURE [dbo].[POCTPNA-Post];4
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNA', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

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


	EXEC ('SELECT ph.stt_rec, ctgt.stt_rec0, ph.ma_dvcs, ph.ma_ct, ph.ngay_lct,ph.ngay_ct,gia_nt, gia,
		   ph.so_ct, ctgt.ngay_ct0, ctgt.so_ct0, ctgt.so_seri0, ctgt.ma_kh, ctgt.ten_kh, 
		   ctgt.dia_chi, ctgt.ma_so_thue, ph.ma_nt, ph.ty_gia,ph.ty_giaf, ctgt.ten_vt, ctgt.so_luong,
		   CASE WHEN ph.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_tien_nt END as t_tien_nt, ctgt.t_tien,
   		   CASE WHEN ph.ma_nt = ''' + @Ma_nt0 + '''  THEN 0 ELSE ctgt.t_thue_nt END as t_thue_nt, ctgt.t_thue,
		   ctgt.tk_thue_no, ctgt.ma_kh2, ctgt.tk_du, ctgt.ghi_chu, ctgt.ma_kho, ctgt.ma_thue, ctgt.kh_mau_hd,
		   ph.ma_gd, ctgt.ma_ms, ctgt.thue_suat as thue_suat,
		   ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status, thue.post_gt, ph.ma_qs
		   ' + @fieldJoin + '
		   INTO #Tmp
		   FROM #PH71Tmp ph INNER JOIN #CT71GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec
				Left Join dmthue30 thue on ctgt.ma_thue = thue.ma_thue;
		   Delete #Tmp Where post_gt = 1 and t_thue_nt = 0 and t_thue = 0
		   Exec CopyColumnFromTable ''#Tmp'', ''#ctgttmp''; ')

		   if(Select count(1) From #ctgttmp) > 0
		   Begin
			   UPDATE #ctgttmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
			   EXEC [ChangeFreeCodeInTable] '#ctgttmp', @fieldGT, @fieldCT00 
			   --Lay cac thong tin truong can luu
			   DECLARE @FieldsOut VARCHAR(4000)
			   EXEC [GetMergeFields] '#ctgttmp','CTGT30',@FieldsOut OUTPUT

			   --Luu so thue
			   EXEC ('INSERT INTO CTGT30 ( ' + @FieldsOut + ')
			   SELECT ' + @FieldsOut + '
			   FROM #ctgttmp')
		   End
	END





GO









 CREATE PROCEDURE [dbo].[POCTPNA-Post];10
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

	--Tao cao sql dong
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tien_nt0, tien0 '
	SET @Sql = @Sql + ', cp_nt, cp '
	SET @Sql = @Sql + ', tk_vt ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt) tien_nt, SUM(tien) tien'
	SET @Sql = @Sql + ', SUM(tien_nt0) tien_nt0, SUM(tien0) tien0'
	SET @Sql = @Sql + ', SUM(cp_nt) cp_nt, SUM(cp) cp'
	SET @Sql = @Sql + ', tk_vt'
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

	--Tao dieu kien loc
	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql+ Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '

	--Thuc hien va tra ket qua
	EXECUTE(@Sql)
END





GO








 CREATE PROCEDURE [dbo].[POCTPNA-Post];11
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX) 
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	DECLARE @cGroupBy varchar(1024)
	--Gan cac cot can nhom
	SET @cGroupBy = 'stt_rec, tk_thue_no, ma_kh,tk_du'
	
	IF LEN(@cFields) <> 0
		SET @cGroupBy = @cGroupBy + ', ' + @cFields

	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0'
	SET @Sql = @Sql + ', ngay_ct0, so_ct0, so_seri0'
	SET @Sql = @Sql + ', t_thue_nt, t_thue, tk_du '
	SET @Sql = @Sql + ', tk_thue_no, ten_vt, ma_kh2, ma_kh ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', MAX(ngay_ct0), MAX(so_ct0), MAX(so_seri0)'
	SET @Sql = @Sql + ', SUM(t_thue_nt) t_thue_nt, SUM(t_thue) t_thue, tk_du'
	SET @Sql = @Sql + ', tk_thue_no, MAX(ten_vt), MAX(ma_kh2), ma_kh '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

	IF @cWhere != ''
	SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

	SET @Sql = @Sql + Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + Char(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
	print @sql
	--Thuc thi va tra ket qua
	EXECUTE(@Sql)
END






GO









 CREATE PROCEDURE [dbo].[POCTPNA-Post];30
	@Stt_rec udt_para_ma_dm,@Status CHAR(1),@Ma_nt0 udt_ma_nt
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Dk char(1)
	SET @Dk = '0';
	DECLARE @cTk_tk_vt udt_tk_list

	--Lay danh sach tai khoan vat tu
	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	--Tao bang tam
	SELECT @Dk = CASE WHEN dbo.InList0(ma_nx, @cTk_tk_vt, ',') = 0 THEN '0' ELSE '1' END
	FROM #PH71Tmp


	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PNA', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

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
	From #PH71Tmp ph INNER JOIN #CT71GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec
	

		--Lay so lieu
		EXEC ('SELECT IDENTITY(int, 1,1) AS id,  dbo.GetStt_rec_tt(ph.ma_ct, 30) as stt_rec, ph.stt_rec as stt_rec_pn, '''' as stt_rec_tt, ph.ma_ct, ph.ma_qs,
			   ph.ngay_ct, ph.so_ct, ctgt.ngay_ct0, ph.ngay_lct, ctgt.so_ct0, ctgt.so_seri0 as so_seri,
			   ph.dien_giai, CASE WHEN ctgt.ma_kh = ph.ma_kh_i AND ISNULL(ph.ma_kh_i,'''') NOT LIKE '''' THEN ctgt.ma_kh ELSE ph.ma_kh END as ma_kh, 
			   /*CASE WHEN ctgt.ma_kh = ph.ma_kh_i AND ISNULL(ph.ma_kh_i,'''') NOT LIKE '''' AND ISNULL(ph.tk_i,'''') NOT LIKE '''' THEN ph.tk_i ELSE ph.ma_nx END*/ ctgt.tk_du as tk, ph.ty_gia,ph.ty_giaf, tk.ma_nt, 
			   CASE WHEN tk.ma_nt = '''+@Ma_nt0+''' THEN ctgt.t_tt ELSE ctgt.t_tt_nt END  as tien_hd, 
				0 as ma_tt,
   			   0 as tat_toan, ctgt.han_tt, ph.ma_gd, ph.ma_dvcs, ctgt.ma_thck,
   			   ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0, ph.status 
			   ' + @fieldJoin + '
			INTO #Tmp
		FROM #PH71Tmp ph INNER JOIN #CT71GTTmp ctgt ON ph.stt_rec = ctgt.stt_rec
				LEFT JOIN dmtk tk ON ctgt.tk_du = tk.tk;
		Exec CopyColumnFromTable ''#Tmp'', ''#ctgttmp'' ')
		---0
		--select ngay_ct0,* From #ctgttmp where id = @i

		Delete #ctgttmp Where IsNull(ngay_ct, '') = ''
		
		UPDATE #ctgttmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
		[time] = CONVERT(Char(10), GetDate(), 108),
		stt_rec = dbo.[GetStt_rec_tt#2](ma_ct, 30,id - 1)
		
		EXEC [ChangeFreeCodeInTable] '#ctgttmp', @fieldGT, @fieldCT00 
		--Lay cac cot can luu
		DECLARE @FieldsOut VARCHAR(4000)
		EXEC [GetMergeFields] '#ctgttmp','CTTT30',@FieldsOut OUTPUT
		
		--Luu so thanh toan
		EXEC ('INSERT INTO CTTT30 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ctgttmp') 


END
