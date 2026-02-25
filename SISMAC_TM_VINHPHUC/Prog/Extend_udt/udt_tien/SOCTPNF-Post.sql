IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'SOCTPNF-Post' AND type = 'P')
 DROP PROCEDURE [SOCTPNF-Post]

GO



CREATE PROCEDURE [dbo].[SOCTPNF-Post]
	@Stt_rec udt_para_ma_dm,@Ap_gia INT = 0
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE 'PNF' AND stt_rec LIKE @Stt_rec
	
	--Xoa so lieu
	IF @Ap_gia = 0 
	BEGIN
		EXEC dbo.DeleteSdkh13 @Stt_rec
		EXEC dbo.DeleteTon13 @Stt_rec
	END

	--Xu ly lai so chung tu
	DECLARE @size INT
	SET @size = dbo.FSize('PH76', 'so_ct')
	UPDATE PH76 SET so_ct = dbo.PadL(LTRIM(RTRIM(so_ct)), @size, ' '),
					so_ct0 = dbo.PadL(LTRIM(RTRIM(so_ct0)), @size, ' ')
			 WHERE stt_rec = @Stt_rec
	
	--Lay so lieu can xu ly
	SELECT * INTO #PH76Tmp FROM PH76 WHERE stt_rec = @Stt_rec
	SELECT a.*,b.dvt as dvt INTO #CT76Tmp FROm CT76 as a LEFT JOIN dmvt as b ON a.ma_vt = b.ma_vt WHERE a.stt_rec = @Stt_rec
	
		DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PH76Tmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct
		
	--Cai dat gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#PH76Tmp', 'id;row_id;ngay_ct0'
	EXEC Setnulltodefaultvalueoftempdb '#CT76Tmp', 'id'

	DECLARE @cStatus CHAR(1),@Ma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
	SELECT @cStatus = Status, @Ma_ct = ma_ct FROM #PH76Tmp
	
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	
	--Xoa so lieu
	IF @Ap_gia = 0
	BEGIN
		DELETE ct00 WHERE stt_rec = @Stt_rec;
		DELETE ct70 WHERE stt_rec = @Stt_rec;
		DELETE CTGT20 WHERE stt_rec = @Stt_rec
		DELETE CTGT30 WHERE stt_rec = @Stt_rec
		EXEC [SOCTPNF-PostCTHHD] @Stt_rec
	END
	ELSE
	BEGIN
		DELETE ct00 FROM ct00 c JOIN #CT76Tmp t ON c.stt_rec = t.stt_rec
			WHERE c.stt_rec = @Stt_rec AND (c.tk = t.tk_gv OR c.tk_du = t.tk_gv)
	END
	
	--Bat dau luu
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT00') = 1
	BEGIN
		EXEC [SOCTPNF-Post];2 @Stt_rec, @cStatus, @Ma_nt0, @Ap_gia	--Post CT00
		IF @Ap_gia = 0
		BEGIN
			EXEC [SOCTPNF-Post];4 @Stt_rec, @cStatus, @Ma_nt0	--Post CTGT20	
		END
	END
	
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT70') = 1 AND @Ap_gia = 0
		EXEC [SOCTPNF-Post];3 @Stt_rec, @cStatus, @Ma_nt0	--Post CT70

	--Cap nhat so du
	IF @Ap_gia = 0
	BEGIN
		EXEC dbo.UpdateSdkh13 @Stt_rec
		EXEC dbo.UpdateTon13 @Stt_rec
	END
	
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] 'PNF', @Stt_rec
	END CATCH; 
END
























































































GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];2 --Post CT00
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt,@Ap_gia INT = 0
AS
BEGIN 
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	DECLARE @cThue_km_ck udt_para_ma_dm

	--Lay thong tin khuyen mai
	SELECT TOP 1 @cThue_km_ck = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_THUE_KM_CK')
	IF @cThue_km_ck IS NULL SET @cThue_km_ck = '0'
	
	--Lay danh sach tai khoan vat tu	
	DECLARE @cTk_tk_vt udt_para_ma_dm

	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''
	
	--Sql string
	DECLARE @cSqlstr VarChar(MAX), @Nh_dk INT
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
	INTO #HtTmp
	FROM #CT76Tmp
	WHERE 1 = 0;
	
	--Lay so lieu
	EXEC [Dbo].[PostTable] 'PNF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[SOCTPNF-Post];10 '#CT76Tmp', '#HtTmp','Exists (select 1 from dmvt where vt_ton_kho = 1 and dmvt.ma_vt = #CT76Tmp.ma_vt)', @fieldCT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', '  ELSE @fieldJoin + ', ' END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END

	SELECT 0 AS COL1  INTO #CT00Tmp

   	exec('SELECT ph.Stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_bp, ph.ma_qs, ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct, 
   		ph.ngay_ct0, ph.so_ct0, ph.so_seri0,ph.ty_giaf, ct.Stt_rec0, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,  
		0 as ps_co_nt, 0 as ps_co, ph.user_id,ph.date,ph.time, ph.user_id0,ph.date0,ph.time0, ph.status,
		ct.Tien_nt as ps_no_nt, ct.Tien as ps_no, ct.Tk_vt as tk, tk_gv as tk_du, ph.Ma_nt, ph.ty_gia,
		 1 as ct_nxt, ''A'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') Nh_dk, ct.nh_dk nh_dk_i, ''A'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as nh_dkc ' + @fieldJoin + '
		INTO #Tmp
		FROM #Ph76Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE dbo.TRIM(ISNULL(tk_gv,'''')) NOT LIKE '''';

		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

	--Cap nhat lai phat sinh no ngoai te
 	UPDATE #CT00Tmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
 	
	SELECT @Nh_dk = MAX(nh_dk_i) FROM #CT00Tmp
	UPDATE #CT00Tmp 
	SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
		[time] = CONVERT(Char(10), GetDate(), 108)
	EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 	
	DECLARE @FieldsOut VARCHAR(4000)
 	EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT
 	
	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CT00Tmp')
	
	--Post dinh khoan dao
	exec [ChangeValueFieldsInTable] '#CT00Tmp','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#CT00Tmp','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#CT00Tmp','ps_no_nt','ps_co_nt'

	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CT00Tmp')
	
	--Khong xu ly truong hop nay
	IF @Ap_gia != 0
		return 
		
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk INTO #HttlTmp
	FROM #CT76Tmp
	WHERE 1 = 0;
	
	EXEC [Dbo].[SOCTPNF-Post];11 '#CT76Tmp', '#HttlTmp','RTRIM(tk_km_i) = '''' ', @fieldCT

	SELECT 0 AS COL1  INTO #CT00tlTmp

	--Chuan bị so lieu
   	exec('SELECT ph.Stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_bp, ph.ma_qs,0 as ps_co_nt, 0 as ps_co,
   		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,  ph.ngay_ct0, ph.so_ct0, ph.so_seri0,ph.ty_giaf,
		ct.Stt_rec0, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,   ph.user_id,ph.date,ph.time,
		ph.user_id0,ph.date0,ph.time0, ph.status, ct.Tien_nt as ps_no_nt, ct.Tien as ps_no, Tk_tl as tk,ph.ma_nx as tk_du, ph.Ma_nt, ph.ty_gia,
		 1 as ct_nxt, ''B'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as Nh_dk,ct.Nh_dk as Nh_dk_i, ''B'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as nh_dkc ' + @fieldJoin + '
		INTO #Tmp
		FROM #Ph76Tmp ph JOIN #HttlTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE dbo.InList0(Ma_nx, '''+@cTk_tk_vt+''', '','') = 0 AND (ct.Tien_nt !=0 OR ct.Tien !=0) AND dbo.TRIM(ISNULL(Tk_tl,'''')) NOT LIKE '''';

		Exec CopyColumnFromTable ''#Tmp'', ''#CT00tlTmp''; ')

	--Kiem tra xem co dong nao khong
	IF(SELECT COUNT(1) FROM #CT00tlTmp) >0
	BEGIN
		--Cap nhat phat sinh
 		UPDATE #CT00tlTmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
		SELECT @Nh_dk = MAX(Nh_dk_i) FROM #CT00tlTmp
		
		--Cap nhat ngay gio
		UPDATE #CT00tlTmp
		SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
			[time] = CONVERT(Char(10), GetDate(), 108)

		PRINT '#1'
		EXEC [ChangeFreeCodeInTable] '#CT00tlTmp', @fieldCT, @fieldCT00 
		
		
		--Lay thong tin cac cot can luu
 		EXEC [GetMergeFields] '#CT00tlTmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00tlTmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#CT00tlTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#CT00tlTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#CT00tlTmp','ps_no_nt','ps_co_nt'

		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00tlTmp')
	END
	
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
		INTO #HtCkTmp
	FROM #CT76Tmp
	WHERE 1 = 0;

	EXEC [Dbo].[SOCTPNF-Post];12 '#CT76Tmp', '#HtCkTmp','RTRIM(tk_km_i) = '''' ', @fieldCT


	SELECT 0 AS COL1  INTO #CT00CkTmp
	
	--Qui dinh khong kiem tra khu trung cho ckhau và khmai
   	exec('SELECT ph.Stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_bp, ph.ma_qs, ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct, 
   		ph.ngay_ct0, ph.so_ct0, ph.so_seri0,ph.ty_giaf, ct.Stt_rec0, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,  
		0 as ps_no_nt, 0 as ps_no, 		ph.user_id,ph.date,ph.time, ph.user_id0,ph.date0,ph.time0, ph.status,
		ct.Tien_nt as ps_co_nt, ct.Tien as ps_co, 		ct.tk_ck as tk,ph.ma_nx as tk_du, ph.Ma_nt, ph.ty_gia,
		 1 as ct_nxt, ''C'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as Nh_dk, ''C'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as nh_dkc, ct.Nh_dk as nh_dk_i ' + @fieldJoin + '
		INTO #Tmp
		FROM #Ph76Tmp ph JOIN #HtCkTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE (ct.Tien_nt!=0 OR ct.Tien!=0);

		Exec CopyColumnFromTable ''#Tmp'', ''#CT00CkTmp''; ')

	IF(SELECT COUNT(1) FROM #CT00CkTmp) >0
	BEGIN
 		UPDATE #CT00CkTmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0
		SELECT @Nh_dk = MAX(nh_dk_i) FROM #CT00CkTmp
		
		--Cpa nhat ngay gio		
		UPDATE #CT00CkTmp
		SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
			[time] = CONVERT(Char(10), GetDate(), 108)
			
		PRINT '#2'                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      
		EXEC [ChangeFreeCodeInTable] '#CT00CkTmp', @fieldCT, @fieldCT00 
		
		
		--Lay danh sach tai khoan can luu
 		EXEC [GetMergeFields] '#CT00CkTmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00CkTmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#CT00CkTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#CT00CkTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#CT00CkTmp','ps_no_nt','ps_co_nt'

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00CkTmp')
	END

	--Lay thong tin so le
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	
	
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
		INTO #HtKmTmp
	FROM #CT76Tmp
	WHERE 1 = 0;

	EXEC [Dbo].[SOCTPNF-Post];13 '#CT76Tmp', '#HtKmTmp','RTRIM(tk_km_i) != '''' ', @fieldCT

	SELECT 0 AS COL1  INTO #CT00KmTmp
	
	--Qui dinh khong kiem tra khu trung cho ckhau và khmai
   	exec('SELECT ph.Stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_bp, ph.ma_qs,
   		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,  ph.ngay_ct0, ph.so_ct0, ph.so_seri0,ph.ty_giaf,
		ct.Stt_rec0, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,   0 as ps_co_nt, 0 as ps_co,
		ph.user_id,ph.date,ph.time,ph.user_id0,ph.date0,ph.time0, ph.status,
		ct.Tien_nt as ps_no_nt, ct.Tien as ps_no, 		Tk_tl as tk,tk_km_i as tk_du, ph.Ma_nt, ph.ty_gia,
		 1 as ct_nxt,''M'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as Nh_dk, ct.Nh_dk as Nh_dk_i, ''M'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as nh_dkc ' + @fieldJoin + '
		INTO #Tmp
		FROM #Ph76Tmp ph JOIN #HtKmTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE (ct.Tien_nt!=0 OR ct.Tien!=0) AND dbo.TRIM(ISNULL(Tk_tl,'''')) NOT LIKE '''';

		Exec CopyColumnFromTable ''#Tmp'', ''#CT00KmTmp''; ')
	IF(SELECT COUNT(1) FROM #CT00KmTmp) >0
	BEGIN
		--Gán tiền nt = 0 nếu là đồng tiền hạch toán
 		UPDATE #CT00KmTmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
		SELECT @Nh_dk = MAX(Nh_dk_i) FROM #CT00KmTmp
		UPDATE #CT00KmTmp
		SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
			[time] = CONVERT(Char(10), GetDate(), 108)
			
		PRINT '#3'                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  
		EXEC [ChangeFreeCodeInTable] '#CT00KmTmp', @fieldCT, @fieldCT00 
		
		
		--Lay thong tin so le
 		EXEC [GetMergeFields] '#CT00KmTmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00KmTmp')
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#CT00KmTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#CT00KmTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#CT00KmTmp','ps_no_nt','ps_co_nt'

		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #CT00KmTmp')
	END

	SELECT 0 AS COL1 
		INTO #ThueTmp
		
	SELECT * 
		INTO #CT76Tmp1 
	FROM #CT76Tmp
	
	--Chuan bi so lieu	
	exec('SELECT ph.Stt_rec, MAX(ct.stt_rec0) as stt_rec0, ph.ma_dvcs,  ph.ma_gd, ph.ma_bp, ph.ma_qs,
			ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.so_seri0, ph.Ngay_lct,  MAX(ph.Ngay_ct0) as Ngay_ct0,MAX(ph.so_ct0) as so_ct0,ph.ty_giaf,
			CASE WHEN tk.tk_cn = 1 AND ph.ma_kh2 != '''' THEN ph.ma_kh2 ELSE ph.Ma_kh END as ma_kh2,
		  ph.ten_vtthue,
			ph.tk_thue_co as tk,ph.tk_thue_no as tk_du, ph.Ma_kh, ph.dien_giai, ph.dien_giai as Dien_giai0, ph.Ong_ba, 
			ph.Ma_nt,  ph.ty_gia,  ph.date, ph.time, ph.user_id,  ph.date0, ph.time0, ph.user_id0, ph.status,
			SUM(ct.thue) AS ps_co, SUM(ct.thue_nt) AS ps_co_nt, 0 as ps_no, 0 as ps_no_nt,  1 as ct_nxt,
			1 AS nh_dk_i, MAX(ct.stt_rec0) as nh_dk, MAX(ct.stt_rec0) as nh_dkc ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph76Tmp ph LEFT JOIN dmtk tk on ph.tk_thue_no = tk.tk
							JOIN #CT76Tmp1 ct ON ph.stt_rec = ct.stt_rec
			WHERE RTRIM(tk_km_i) = '''' and dbo.InList0(Ma_nx, '''+@cTk_tk_vt+''', '','') = 0
			GROUP BY ph.Stt_rec, ph.ma_dvcs, ph.Ma_nt, ph.ty_gia, ph.ty_giaf, 
				ph.ma_gd, ph.ma_bpht, ph.ma_bp, ph.ma_qs,tk.tk_cn,ph.date, ph.time, ph.user_id, 
				ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.so_seri0, ph.Ngay_lct, 
		  ph.ten_vtthue,
				ph.Ma_nx, ph.tk_thue_no, ph.tk_thue_co, ph.ma_kh2, ph.Ma_kh, ph.dien_giai, ph.Ong_ba, 
				ph.date0, ph.time0, ph.user_id0, ph.status ' + @fieldJoin+';
			DELETE #Tmp WHERE ps_co = 0 AND ps_co_nt = 0;
			
			Exec CopyColumnFromTable ''#Tmp'', ''#ThueTmp''; ')
	drop table #CT76Tmp1
	--Kiem tra xem co dong nao khong
	IF(SELECT COUNT(1) FROM #ThueTmp) >0
	BEGIN
		DELETE #ThueTmp WHERE ps_co = 0 AND ps_co_nt = 0;
 		UPDATE #ThueTmp SET ps_co_nt = 0 WHERE ma_nt = @Ma_nt0;
	 	
 		SET @Nh_dk = 0
		UPDATE #ThueTmp SET @Nh_dk = nh_dk_i = @Nh_dk + 1;
		
		--Cap nhat lai ngay gio
 		UPDATE #ThueTmp
 		SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
			[time] = CONVERT(Char(10), GetDate(), 108),
			nh_dk = 'T' + REPLACE(STR(0+nh_dk_i, 2), ' ', '0'),
 							--http://forum.fast.com.vn/showthread.php?t=20436
 							dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vtthue, '') != '' THEN ten_vtthue ELSE dien_giai0 END 
			
		PRINT '#4'
		EXEC [ChangeFreeCodeInTable] '#ThueTmp', @fieldCT, @fieldCT00 
 		EXEC [GetMergeFields] '#ThueTmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ThueTmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#ThueTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#ThueTmp','ps_no_nt','ps_co_nt'
		exec [ChangeValueFieldsInTable] '#ThueTmp','Ma_kh','ma_kh2'
		
		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
			   SELECT ' + @FieldsOut + '
			   FROM #ThueTmp')
	END
	
	--Khong xu ly truong hop nay
	IF @cThue_km_ck = '0'
		RETURN 
	
	SELECT * INTO #CT76Tmp2 FROM #CT76Tmp
	
	UPDATE c SET thue_nt = ROUND(tien_nt2 * p.thue_suat/100, @ROUND_NT), thue = ROUND(tien2 * p.thue_suat/100, @ROUND)
		FROM #PH76Tmp p JOIN #CT76Tmp2 c ON p.stt_rec = c.stt_rec
		WHERE c.km_ck = '1'
	
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', '  ELSE @fieldJoin + ', ' END + 'MAX(ct.' + dbo.TRIM(items)+') as ' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	
	SELECT 0 AS COL1 INTO #ThuekmTmp
	
	--Chuan bi so lieu
	exec('SELECT ph.Stt_rec, ph.ma_dvcs,  ph.ma_gd, ph.ma_qs, ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct, ph.so_seri0,
		  MAX(ph.so_ct0) as so_ct0, MAX(ph.ngay_ct0) as ngay_ct0,ph.ty_giaf,
		  ph.ten_vtthue,
			ct.tk_km_i as Tk_du, ph.tk_thue_no as tk, ph.Ma_kh, ph.dien_giai, ph.dien_giai as Dien_giai0, ph.Ong_ba, 
			ph.Ma_nt, ph.ma_bp, ph.ty_gia,  ph.date, ph.time, ph.user_id,  ph.date0, ph.time0, ph.user_id0, ph.status,
			SUM(ct.thue) AS Ps_no, SUM(ct.thue_nt) AS ps_no_nt, 0 AS Ps_co, 0 AS ps_co_nt,
			''V'' + REPLACE(STR(0+cast(max(stt_rec0) as int), 2), '' '', ''0'') AS nh_dk, ''V'' + REPLACE(STR(0+cast(max(stt_rec0) as int), 2), '' '', ''0'') AS nh_dkc,
			REPLACE(STR(0+'+@Nh_dk+' + 1, 3), '' '', ''0'') AS stt_rec0 ' + @fieldJoin + '
				INTO #tmp
		FROM #PH76Tmp ph JOIN #CT76Tmp2 ct ON ph.stt_rec = ct.stt_rec
		WHERE RTRIM(tk_km_i) != ''''
		GROUP BY ph.Stt_rec, ph.ma_dvcs,  ph.ma_gd, ph.ma_bpht, ph.ma_qs,ph.ty_gia, ph.ty_giaf, 
				ph.ma_ct, ph.Ngay_ct, ph.So_ct,  ph.Ngay_lct, ph.so_seri0,ph.Ma_nt, ph.ma_bp,
		  ph.ten_vtthue,
				ct.tk_km_i, ph.tk_thue_no, ph.Ma_kh, ph.dien_giai, ph.Ong_ba,  ph.date, ph.time, ph.user_id, 
				ph.date0, ph.time0, ph.user_id0, ph.status;
		DELETE #Tmp WHERE Ps_no = 0 AND ps_no_nt = 0;
		Exec CopyColumnFromTable ''#Tmp'', ''#ThuekmTmp''; ')
	drop table #CT76Tmp2
	--Kiem tra xem co dong nao khong
	IF(SELECT COUNT(1) FROM #ThuekmTmp) >0
	BEGIN
		--Cap nhat phat sinh va ngay gio
 		UPDATE #ThuekmTmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
		UPDATE #ThuekmTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
							[time] = CONVERT(Char(10), GetDate(), 108),
 							--http://forum.fast.com.vn/showthread.php?t=20436
 							dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) THEN ten_vtthue ELSE dien_giai0 END 
;
			
		EXEC [ChangeFreeCodeInTable] '#ThuekmTmp', @fieldCT, @fieldCT00 
 		EXEC [GetMergeFields] '#ThuekmTmp','CT00',@FieldsOut OUTPUT

		--Luu so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ThuekmTmp')
		
		--Post dinh khoan dao
		exec [ChangeValueFieldsInTable] '#ThuekmTmp','tk','tk_du'
		exec [ChangeValueFieldsInTable] '#ThuekmTmp','ps_no','ps_co'
		exec [ChangeValueFieldsInTable] '#ThuekmTmp','ps_no_nt','ps_co_nt'

		--Cap nhat so cai
		EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
		SELECT ' + @FieldsOut + '
		FROM #ThuekmTmp')
	END
END



GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];3 
  @Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
 AS 
 SET TRANSACTION ISOLATION LEVEL SNAPSHOT 
 BEGIN  
  --Khai bao bien
  DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX) 
  EXEC [Dbo].[PostTable] 'PNF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT 
  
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

	--Chuan bi so lieu    
  exec('SELECT ph.stt_rec, ph.ma_dvcs, ct.Stt_rec0, ct.Stt_rec_px, ct.Stt_rec0px,  
    ph.ma_ct,ph.ma_gd,ph.ngay_ct,ph.ngay_lct,ph.so_ct,  ph.ngay_ct0, ph.so_ct0, ph.so_seri0,   ph.pn_gia_tb, 
    ph.ma_kh,ph.dien_giai,ph.ma_nx,ph.ma_nt,ph.ty_gia,ph.ty_giaf,  ph.ma_bp, ph.ma_qs, ct.km_ck,
    ct.ma_kho_i as ma_kho, '''' as ma_khon, dvt1, ma_vt,tk_vt,tk_gv, tk_km_i as tk_km, ct.tk_ck, tk_tl, 
   CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE tien_nt2 END AS tien_nt2, tien2, 
   CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE ck_nt END AS ck_nt, ck, 
   CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE gia_nt2 END AS gia_nt2, gia2, so_luong as sl_nhap, 
    ph.thue_suat, ph.tk_thue_no, ph.tk_thue_co, 1 as nxt, 0 as ct_dc, 
    CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue, date0, time0, user_id0, status, 
    CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as date, CONVERT(Char(10), GetDate(), 108) as time, user_id,  
    CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE gia_nt END AS gia_nt, gia,
    ct.dvt as dvt, ct.he_so1 as he_so1, ct.so_luong as so_luong, ct.so_luong1 as so_luong1,ct.so_luong1*0 as sl_nhap1,
    ct.gia2*0 as gia21, ct.gia_nt2*0 as gia_nt21,
	ct.gia2*0 as gia1, ct.gia_nt2*0 as gia_nt1,
    CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE tien_nt END AS tien_nt_n, tien as tien_nhap ' + @fieldJoin + ' 
    INTO #Tmp 
   FROM #PH76Tmp ph INNER JOIN #CT76Tmp ct ON ph.stt_rec = ct.stt_rec; 
   
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT;
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA'';
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA_NT'';
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND'';
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_NT'';

	UPDATE #Tmp SET sl_nhap1 = so_luong, sl_nhap = so_luong1,
	gia1 = gia, gia_nt1 = gia_nt,
	gia21 = gia2, gia_nt21 = gia_nt2
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

	UPDATE #Tmp SET gia = ROUND(gia1/he_so1, @Round_Gia), gia_nt = ROUND(gia_nt1/he_so1, @Round_Gia),
	gia2 = ROUND(gia21/he_so1, @Round_Gia), gia_nt2 = ROUND(gia_nt21/he_so1, @Round_Gia)
	WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

	UPDATE #tmp SET gia_nt = 0, gia_nt2 = 0, gia_nt1 = 0, gia_nt21 = 0 where ma_nt = ''' + @Ma_nt0 + ''' ;

   Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp'';') 
  
  --Cap nhat truong tu do va lay cac cot can luu  
  EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00  
  DECLARE @FieldsOut VARCHAR(4000) 
  EXEC [GetMergeFields] '#ct70tmp','CT70',@FieldsOut OUTPUT 
  
  --Luu the kho
  EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ') 
  SELECT ' + @FieldsOut + ' 
  FROM #ct70tmp') 
 
END 
  
  





























GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];4 
  @Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@Ma_nt0 udt_ma_nt
 AS 
 SET TRANSACTION ISOLATION LEVEL SNAPSHOT 
 BEGIN  
 --Lay thong tin khuyen mai
  DECLARE @Thue_km_ck CHAR(1) 
  SELECT TOP 1 @Thue_km_ck = Value  
   FROM options  
   WHERE Upper(RTRIM(name)) = upper('M_THUE_KM_CK') 
  IF @Thue_km_ck IS NULL SET @Thue_km_ck = '0' 
   
   --Lay thong tin chiet khau
  DECLARE @Thue_ck0 udt_tien,@thue_dau_vao udt_tien 
  SELECT @Thue_ck0 = thue_ck0, @thue_dau_vao = thue_dau_vao FROM #Ph76Tmp 
  
   
  DECLARE @Ma_kho udt_para_ma_dm
  DECLARE @Thue_nt udt_tien_nt,@Thue udt_tien, 
   @Tien_nt2 udt_tien_nt,@Tien2 udt_tien 
   
   --Lay tien va thue phat sinh
  DECLARE @Ten_vt udt_ten_dien_giai 
  SELECT @Ma_kho = MAX(ma_kho_i), 
   @Tien_nt2 = SUM(CASE WHEN RTRIM(tk_km_i) = '' OR (@Thue_km_ck = '1' AND RTRIM(tk_km_i) != '') THEN tien_nt2 - CASE WHEN @Thue_ck0 = 0 THEN ck_nt ELSE 0 END ELSE 0 END), 
   @Tien2 = SUM(CASE WHEN RTRIM(tk_km_i) = '' OR (@Thue_km_ck = '1' AND RTRIM(tk_km_i) != '') THEN tien2 - CASE WHEN @Thue_ck0 = 0 THEN ck ELSE 0 END ELSE 0 END), 
   @Thue_nt = SUM(CASE WHEN RTRIM(tk_km_i) = '' OR (@Thue_km_ck = '1' AND RTRIM(tk_km_i) != '') THEN thue_nt ELSE 0 END), 
   @Thue = SUM(CASE WHEN RTRIM(tk_km_i) = '' OR (@Thue_km_ck = '1' AND RTRIM(tk_km_i) != '') THEN thue ELSE 0 END),
   @Ten_vt = REPLACE(MAX(d.ten_vt),'''', '''''')
  FROM #Ct76Tmp c JOIN dmvt d ON c.ma_vt = d.ma_vt 

  DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX) 
  EXEC [Dbo].[PostTable] 'PNF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT 

  DECLARE @fieldJoin VarChar(MAX) 
  SET @fieldJoin = ''; 
  IF LEN(dbo.TRIM(@fieldCT)) <> 0 
  BEGIN 
   SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', '  
      ELSE @fieldJoin + ', ' 
      END + 'MAX(ct.' + dbo.TRIM(items) + ') as ' + dbo.TRIM(items) 
   FROM dbo.Split(@fieldCT,','); 
  END 
   
  DECLARE @FieldsOut VARCHAR(4000) 

  IF @thue_dau_vao = 0 
  BEGIN 
   SELECT 0 as col1 
    INTO #ctgt20tmp 
	--155864827 , ph.ngay_ct0 as ngay_lct
	--Lay so lieu
   Exec('SELECT ph.stt_rec, '''' as stt_rec0, ph.ma_dvcs, ph.kh_mau_hd, ph.ma_kh, ten_kh, ph.dia_chi, ph.ma_so_thue,  
   ph.ma_ct, ph.ngay_ct, ph.ngay_lct, ph.so_ct as so_ct,  ph.tk_thue_no  as tk_thue_co, ma_nx as tk_du, 
   ph.ngay_ct0, ph.so_ct0, ph.so_seri0,  ph.so_seri0 as so_seri, ph.ma_kh2, ph.gc_thue as ghi_chu, ph.gc_thue, ma_bp, 
   ph.ma_nt, ph.ty_gia, ph.ty_giaf,'''+@Ma_kho+''' as ma_kho,     ph.ma_thue, ph.ma_gd, 
   CASE WHEN RTRIM(ph.ten_vtthue) = '''' THEN  N'''+@Ten_vt+''' ELSE ph.ten_vtthue END as ten_vt,   
   ph.t_so_luong as so_luong2, CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE -1 * '+@Tien_nt2+' END as t_tien_nt2, -1 * '+@Tien2+' as t_tien2,  
   ph.thue_suat,  CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE -1 * '+@Thue_nt+' END as t_thue_nt, -1 * '+@Thue+' as t_thue, 
   CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as date, CONVERT(Char(10), GetDate(), 108) as time, ph.user_id,  
   ph.date0, ph.time0, ph.user_id0, ph.status, thue.post_gt, ph.ma_qs ' + @fieldJoin + ' 
   INTO #tmp 
   FROM #Ph76Tmp ph JOIN #Ct76Tmp ct ON ph.stt_rec = ct.stt_rec 
    LEFT JOIN dmthue thue ON ph.ma_thue = thue.ma_thue 
    GROUP BY ph.stt_rec,ph.ma_dvcs,ph.kh_mau_hd,ph.ma_ct, ph.ngay_ct, ph.ngay_lct, ph.ma_qs, ph.so_ct, ph.ngay_ct0, ph.so_ct0, ph.so_seri0,  
    ph.ma_kh, ten_kh, ph.dia_chi, ph.ma_so_thue,   ph.ma_nt, ph.ty_gia, ph.ten_vtthue,ph.ty_giaf, 
    ph.t_so_luong,  ph.thue_suat,  ph.tk_thue_no, ma_nx,  ph.ma_kh2, ph.gc_thue, ph.gc_thue, ma_bp, 
    ph.ma_thue, ph.ma_gd,  ph.user_id,   ph.date0, ph.time0, ph.user_id0, ph.status, thue.post_gt; 
     
    DELETE FROM #tmp WHERE post_gt = 1 AND t_thue_nt = 0 AND t_thue = 0; 
     
    Exec CopyColumnFromTable ''#tmp'', ''#ctgt20tmp'';') 

	--Kiem tra xem co dong nao khong	
   IF(SELECT COUNT(1) FROM #Ctgt20tmp)>0 
   BEGIN 
    EXEC [ChangeFreeCodeInTable] '#ctgt20tmp', @fieldCT, @fieldCT00  
    EXEC [GetMergeFields] '#ctgt20tmp','CTGT20',@FieldsOut OUTPUT 
    EXEC ('INSERT INTO CTGT20 ( ' + @FieldsOut + ') 
    SELECT ' + @FieldsOut + ' 
    FROM #ctgt20tmp') 
   END 
  END 
  ELSE 
 BEGIN 
  SELECT 0 as col1  INTO #ctgt30tmp 
  
  --Lay so lieu
   Exec('SELECT ph.stt_rec, '''' as stt_rec0, ph.ma_dvcs, ph.ma_ms, ph.kh_mau_hd,
   ph.ma_ct, ph.ngay_ct, ph.ngay_lct, ph.so_ct as so_ct,  ph.ngay_ct0, ph.so_ct0, ph.so_seri0,  ph.so_seri0 as so_seri, 
   ph.ma_kh, ten_kh, ph.dia_chi, ph.ma_so_thue,   ph.ma_nt, ph.ty_gia, ph.ty_giaf,'''+@Ma_kho+''' as ma_kho,  
   CASE WHEN RTRIM(ph.ten_vtthue) = '''' THEN  N'''+@Ten_vt+''' ELSE ph.ten_vtthue END as ten_vt,   
   ph.t_so_luong as so_luong2, CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE '+@Tien_nt2+' END as t_tien_nt, '+@Tien2+' as t_tien,  
   ph.thue_suat,  CASE WHEN ph.ma_nt = '''+@Ma_nt0+''' THEN 0 ELSE '+@Thue_nt+' END as t_thue_nt, '+@Thue+' as t_thue, 
   ph.tk_thue_no, ma_nx as tk_du,  ph.ma_kh2, ph.gc_thue as ghi_chu, ph.gc_thue, ma_bp,  ph.ma_thue, ph.ma_gd, 
   CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103) as date, CONVERT(Char(10), GetDate(), 108) as time, ph.user_id,  
   ph.date0, ph.time0, ph.user_id0, ph.status, thue.post_gt, ph.ma_qs ' + @fieldJoin + ' 
   INTO #tmp 
   FROM #Ph76Tmp ph JOIN #Ct76Tmp ct ON ph.stt_rec = ct.stt_rec 
    LEFT JOIN dmthue thue ON ph.ma_thue = thue.ma_thue 
    GROUP BY ph.stt_rec,ph.ma_dvcs,ph.kh_mau_hd,ph.ma_ct, ph.ngay_ct, ph.ngay_lct, ph.so_ct, ph.ma_qs, ph.ngay_ct0, ph.so_ct0, ph.so_seri0,  
    ph.ma_kh, ten_kh, ph.dia_chi, ph.ma_so_thue,  ph.ma_nt, ph.ty_gia, ph.ten_vtthue,ph.ty_giaf, 
    ph.t_so_luong, ph.thue_suat,ph.ma_ms, ph.tk_thue_no, ma_nx, ph.ma_kh2, ph.gc_thue, ph.gc_thue, ma_bp, 
    ph.ma_thue, ph.ma_gd, ph.user_id,  ph.date0, ph.time0, ph.user_id0, ph.status, thue.post_gt; 
     
    DELETE FROM #tmp WHERE post_gt = 1 AND t_thue_nt = 0 AND t_thue = 0; 
     
    Exec CopyColumnFromTable ''#tmp'', ''#ctgt30tmp'';') 
    
    --Kiem tra xem co dong nao khong
   IF(SELECT COUNT(1) FROM #ctgt30tmp)>0 
   BEGIN 
    EXEC [ChangeFreeCodeInTable] '#ctgt30tmp', @fieldCT, @fieldCT00  
    EXEC [GetMergeFields] '#ctgt30tmp','CTGT30',@FieldsOut OUTPUT 
    EXEC ('INSERT INTO CTGT30 ( ' + @FieldsOut + ') 
    SELECT ' + @FieldsOut + ' 
    FROM #ctgt30tmp') 
   END 
 END 
END 





















GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];10
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	--Gan cot can nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_gv, tk_vt '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0' 
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tk_gv, tk_vt ' + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt) tien_nt, SUM(tien) tien'
	SET @Sql = @Sql + ', tk_gv, tk_vt '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	--Them dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + CHAR(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
	
	--Tra ket qua
	EXECUTE(@Sql)
END


















































































GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];11
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	--Gan nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_tl '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0' 
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tk_tl '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt2) tien_nt, SUM(tien2) tien'
	SET @Sql = @Sql + ', tk_tl '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	--Dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + CHAR(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
	
	--THuc thi lenh
	EXECUTE(@Sql)
END





































































GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];12
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
	--Gan nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_ck '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0' 
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tk_ck '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(ck_nt) tien_nt, SUM(ck) tien'
	SET @Sql = @Sql + ', tk_ck '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	
	--Dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE RTRIM(tk_ck) != '''' AND ' + @cWhere
	ELSE
		SET @Sql = @Sql + CHAR(13) + ' WHERE RTRIM(tk_ck) != '''''
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + CHAR(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
	
	--Tra ket qua
	EXECUTE(@Sql)
END

















































































GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];13
	@cFromTable VARCHAR(50),
	@cOutTable VARCHAR(50),
	@cWhere VARCHAR(1024),
	@cFields VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN 
--Gan nhom
	DECLARE @cGroupBy varchar(1024)
	SET @cGroupBy = 'stt_rec, tk_tl, tk_km_i '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	
	DECLARE @Sql VARCHAR(MAX)
	SET @Sql = 'INSERT ' + @cOutTable + '('
	SET @Sql = @Sql + 'stt_rec, stt_rec0' 
	SET @Sql = @Sql + ', tien_nt, tien '
	SET @Sql = @Sql + ', tk_tl, tk_km_i '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
	SET @Sql = @Sql + Char(13) + ' SELECT '
	SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
	SET @Sql = @Sql + ', SUM(tien_nt2) tien_nt, SUM(tien2) tien'
	SET @Sql = @Sql + ', tk_tl, tk_km_i '
	SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
	SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
	--Them dieu kien loc
	IF @cWhere != ''
		SET @Sql = @Sql + CHAR(13) + ' WHERE RTRIM(tk_km_i) != '''' AND ' + @cWhere
	ELSE
		SET @Sql = @Sql + CHAR(13) + ' WHERE RTRIM(tk_km_i) != '''''
	
	SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
	SET @Sql = @Sql + CHAR(13) + ' UPDATE ' + @cOutTable + ' SET nh_dk = CAST(stt_rec0 AS INT) '
	
	--Tra ket qua
	EXECUTE(@Sql)
END





























GO



 CREATE PROCEDURE [dbo].[SOCTPNF-Post];22 --Post CT00
	@lstStt_rec VARCHAR(MAX)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	--Danh sach tai khoan vat tu
	DECLARE @cTk_tk_vt udt_para_ma_dm

	SELECT TOP 1 @cTk_tk_vt = Value 
		FROM options 
		WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''
	DECLARE @Ma_nt0 udt_ma_nt
  SELECT @Ma_nt0 = value
  FROM options
  WHERE name like 'M_MA_NT0'
	SELECT * INTO #lststt_rec FROM dbo.SPLIT#2(@lstStt_rec,';')
	
 --Lay thong tin cac phieu post lai dk gia von
 SELECT * INTO #PH76Tmp FROM PH76 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = PH76.stt_rec )
 SELECT * INTO #CT76Tmp FROm CT76 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = CT76.stt_rec )
 
 --xoa het cac dk gia von trong ct00
 DELETE FROM ct00 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = ct00.stt_rec ) AND ma_ct LIKE 'PNF' AND nh_dk LIKE 'A%'
 
 --Cai dat gia tri mac dinh
 EXEC Setnulltodefaultvalueoftempdb '#PH76Tmp', 'id;row_id'  
 EXEC Setnulltodefaultvalueoftempdb '#CT76Tmp', 'id' 
 
	--Sql string
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	SELECT *, (select udt_nk_dk from udt where 1 = 0) nh_dk
	INTO #HtTmp
	FROM #CT76Tmp
	WHERE 1 = 0;
	
	EXEC [Dbo].[PostTable] 'PNF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[SOCTPNF-Post];10 '#CT76Tmp', '#HtTmp','', @fieldCT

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
	SELECT 0 AS COL1 INTO #CT00Tmp

   	exec('SELECT ph.Stt_rec, ph.ma_dvcs, ph.ma_gd, ph.ma_bp, ph.ma_qs,ct.Tien_nt as ps_no_nt, ct.Tien as ps_no,
   		ph.ma_ct, ph.Ngay_ct, ph.So_ct, ph.Ngay_lct,  ph.ngay_ct0, ph.so_ct0, ph.so_seri0,ph.ty_giaf,
		ct.Stt_rec0, ph.Ma_kh, ph.dien_giai, ph.Dien_giai as dien_giai0, ph.Ong_ba,  ct.Tk_vt as tk, tk_gv as tk_du, ph.Ma_nt, 
		0 as ps_co_nt, 0 as ps_co, ph.user_id,ph.date,ph.time, ph.user_id0,ph.date0,ph.time0, ph.status,ph.ty_gia,
		 1 as ct_nxt, ''A'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') Nh_dk, ct.nh_dk nh_dk_i, ''A'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') as nh_dkc ' + @fieldJoin + '
		INTO #Tmp
		FROM #Ph76Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
		WHERE dbo.TRIM(ISNULL(tk_gv,'''')) NOT LIKE '''';

		Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')

	--Cap nhat phat sinh va ngay gio
 	UPDATE #CT00Tmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
	UPDATE #CT00Tmp  SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
		[time] = CONVERT(Char(10), GetDate(), 108)

	EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 	
	DECLARE @FieldsOut VARCHAR(4000)
 	EXEC [GetMergeFields] '#CT00Tmp','CT00',@FieldsOut OUTPUT

	--Luu so cai 	
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CT00Tmp')
	
	--Post dinh khoan dao
	exec [ChangeValueFieldsInTable] '#CT00Tmp','tk','tk_du'
	exec [ChangeValueFieldsInTable] '#CT00Tmp','ps_no','ps_co'
	exec [ChangeValueFieldsInTable] '#CT00Tmp','ps_no_nt','ps_co_nt'

	--Luu so cai
	EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
	SELECT ' + @FieldsOut + '
	FROM #CT00Tmp')
END
