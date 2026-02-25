IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'POCTPXF-Post' AND type = 'P')
 DROP PROCEDURE [POCTPXF-Post]

GO
CREATE PROCEDURE [dbo].[POCTPXF-Post]
	@Stt_rec udt_para_ma_dm
AS
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	BEGIN TRY
	DELETE [PostErrlog] WHERE ma_ct LIKE 'PXF' AND stt_rec LIKE @Stt_rec
	set nocount on
	--Xoa so lieu
	EXEC dbo.DeleteSdkh13 @Stt_rec
	EXEC dbo.DeleteTon13 @Stt_rec

	SELECT * INTO #PH86Tmp FROM PH86 WHERE stt_rec = @Stt_rec
	SELECT a.*,b.dvt as dvt INTO #CT86Tmp FROm CT86 as a LEFT JOIN dmvt as b ON a.ma_vt = b.ma_vt  WHERE a.stt_rec = @Stt_rec
	
		DECLARE @Ma_qs udt_ma_qs, @So_ct udt_so_ct
	SELECT @Ma_qs = ma_qs, @So_ct = so_ct FROM #PH86Tmp
	EXEC AddDmqssoct @Stt_rec, @Ma_qs, @So_ct

	--Cai dat gia tri mac dinh
	EXEC Setnulltodefaultvalueoftempdb '#PH86Tmp', 'id;row_id;ngay_ct0'
	EXEC Setnulltodefaultvalueoftempdb '#CT86Tmp', 'id'

	DECLARE @cStatus CHAR(1),@cma_nt0 udt_ma_nt,@Ma_ct udt_para_ma_dm
	SELECT @cStatus = [status], @Ma_ct = ma_ct FROM #PH86Tmp

	SELECT TOP 1 @cMa_nt0 = Value
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @cMa_nt0 IS NULL SET @cMa_nt0 = 'VND'

	--Xu ly theo quan ly hoa don
	EXEC [POCTPXF-PostCTHHD] @Stt_rec

	--Xoa so lieu
	DELETE ct00 WHERE stt_rec = @Stt_rec;
	DELETE CTGT30 WHERE stt_rec = @Stt_rec
	DELETE CTGT20 WHERE stt_rec = @Stt_rec
	DELETE ct70 WHERE stt_rec = @Stt_rec;
	
	IF @cStatus IN ('6', '4', '5')
	BEGIN		
		EXEC [POCTPXF-Post];4 @Stt_rec, @cStatus, @cma_nt0	--Post CTGT20
		RETURN
	END
	
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT00') = 1
	BEGIN
	
	EXEC [POCTPXF-Post];2 @Stt_rec, @cStatus, @cma_nt0	--Luu CT00
	EXEC [POCTPXF-Post];4 @Stt_rec, @cStatus, @cma_nt0	--Luu CTGT30
	END
	
	IF dbo.GetPostStatus (@Ma_ct, @cStatus, 'CT70') = 1
	EXEC [POCTPXF-Post];3 @Stt_rec, @cStatus, @cma_nt0	--Luu CT70

	--Cap nhat lai so du
	EXEC dbo.UpdateSdkh13 @Stt_rec
	EXEC dbo.UpdateTon13 @Stt_rec
	
	END TRY
	BEGIN CATCH
		EXEC [00_PostErrorLog] 'PXF', @Stt_rec
	END CATCH; 
END










GO





 CREATE PROCEDURE [dbo].[POCTPXF-Post];2 --Post CT00
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
AS
BEGIN
	--Lay danh sach tai khoan vat tu theo khai bao trong tham so tuy chon
	DECLARE @cTk_tk_vt udt_tk_list
	SELECT TOP 1 @cTk_tk_vt = Value
	FROM options
	WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''

	--Sql string
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	SELECT *, (SELECT udt_nk_dk FROM udt WHERE 1 = 0) nh_dk
		INTO #HtTmp
	FROM #CT86Tmp
	WHERE 1 = 0;

	EXEC [Dbo].[PostTable] 'PXF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	EXEC [Dbo].[POCTPXF-Post];10 '#CT86Tmp', '#HtTmp','', @fieldCT

	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', '  ELSE @fieldJoin + ', ' END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END

	SELECT 0 AS COL1 INTO #CT00Tmp
	
	--Lay so lieu
	exec('	SELECT ph.*,ph.ma_nx as tk,
			ct.Stt_rec0, ''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.Tien_nt as ps_no_nt, ct.Tien as ps_no, 0 as ps_co_nt, 0 as ps_co,
			ct.tk_vt as tk_du,2 AS ct_nxt,''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc, ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph86Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			WHERE (ct.tien_nt <> 0 OR ct.tien <> 0);
			UPDATE #Tmp SET loai_ct = ct_nxt
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
		
		If(Select Count(1) From #CT00Tmp) > 0
		Begin
			--Cap nhat phat sinh va ngay gio
			UPDATE #CT00Tmp SET ps_no_nt = 0 WHERE ma_nt = @cMa_nt0
			UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
			
			--Cap nhat truong tu do
			EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
			DECLARE @FieldsOut VARCHAR(4000)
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
		End
	
	--Xoa so lieu
	delete from #HtTmp

	EXEC [Dbo].[POCTPXF-Post];11 '#CT86Tmp', '#HtTmp','', @fieldCT

	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', '  ELSE @fieldJoin + ', ' END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END

	SELECT 0 as col1 INTO #ThueTmp
	
	--Lay so lieu
	exec('	SELECT ph.Stt_rec,ct.stt_rec0, ph.ma_dvcs, ma_gd,ma_qs,ph.date0, ph.time0, ph.user_id0, ph.status,
			ph.ma_ct, ph.Ngay_ct, ph.So_ct, so_seri, Ngay_lct, dien_giai, Ong_ba, ph.ma_kh,
			Case When tk.tk_cn = 1 Then ph.ma_kh2 Else ph.ma_kh End as ma_kh2, ph.ma_kh as ma_kh_tmp,
			ph.ten_vtthue,
			ph.ma_nt, ph.ty_gia, ph.ty_giaf, ph.ma_nx as tk, ph.[date], ph.[time], ph.user_id, 
			''T'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') Nh_dk, ct.tien_nt as ps_no_nt, ct.tien as ps_no, 0 as ps_co_nt, 0 as ps_co,
			ph.tk_thue_co as tk_du,2 AS ct_nxt, 2 AS loai_ct,''T'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') AS nh_dkc,ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph86Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
				 LEFT JOIN dmtk tk ON ph.tk_thue_co = tk.tk
			WHERE (ct.tien_nt <> 0 OR ct.tien <> 0) and dbo.InList0(ph.ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#ThueTmp''; ')

		If(Select Count(1) From #ThueTmp) > 0
		Begin	
			--Xoa so lieu			
			DELETE #ThueTmp WHERE ps_no_nt = 0 AND ps_no = 0
			UPDATE #ThueTmp SET ps_no_nt = 0 WHERE ma_nt = @cMa_nt0
			UPDATE #ThueTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), 
								[time] = CONVERT(Char(10), GetDate(), 108),
 								--http://forum.fast.com.vn/showthread.php?t=20436
 									dien_giai = CASE WHEN EXISTS(SELECT stt FROM Options WHERE name = 'M_DC_THUE_CK' AND value IN ('2', '3')) AND ISNULL(ten_vtthue, '') != '' THEN  ten_vtthue  ELSE dien_giai0 END

			--Cap nhat thong tin truong tu do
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
			exec [ChangeValueFieldsInTable] '#ThueTmp','ma_kh','ma_kh2'

			--Luu so cai
			EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #ThueTmp')
		End
END











GO





 CREATE PROCEDURE [dbo].[POCTPXF-Post];3
@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
AS
BEGIN

DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
EXEC [Dbo].[PostTable] 'PXF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT

DECLARE @fieldJoin VarChar(MAX)
SET @fieldJoin = '';
IF LEN(dbo.TRIM(@fieldCT)) <> 0
BEGIN
	SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' ELSE @fieldJoin + ', ' END + 'ct.' + dbo.TRIM(items)
	FROM dbo.Split(@fieldCT,',');
END

SELECT 0 as col1 INTO #ct70tmp
--Lay so lieu
--post them gia b�n tien b�n 151221154245
exec ('SELECT ph.*, ct.Stt_rec0, ct.ma_kho_i as ma_kho, '''' as ma_khon, ma_vt,tk_vt, so_luong as sl_xuat,
CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE gia_nt END AS gia_nt, gia,
CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE gia_nt END AS gia_nt2, gia as gia2,
CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE tien_nt END AS tien_nt2, tien as tien2,
CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE thue_nt END AS thue_nt, thue,
CASE WHEN ph.ma_nt = '''+@cma_nt0+''' THEN 0 ELSE tien_nt END AS tien_nt_x, tien as tien_xuat,
ct.dvt as dvt, ct.dvt1 as dvt1, ct.he_so1 as he_so1,
ct.so_luong as so_luong, ct.so_luong1 as so_luong1, ct.so_luong1*0 as sl_xuat1,
ct.gia*0 as gia1, ct.gia_nt*0 as gia_nt1,
ct.gia*0 as gia21, ct.gia_nt*0 as gia_nt21,
2 AS nxt, 0 AS ct_dc ' + @fieldJoin + '
	INTO #Tmp
FROM #PH86Tmp ph INNER JOIN #CT86Tmp ct ON ph.stt_rec = ct.stt_rec;
UPDATE #Tmp SET loai_ct = nxt;

DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT;
SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA'';
SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_GIA_NT'';
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND'';
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = ''M_ROUND_NT'';
	
UPDATE #tmp SET sl_xuat1 = so_luong, sl_xuat = so_luong1,
gia1 = gia, gia_nt1 = gia_nt,
gia21 = gia2, gia_nt21 = gia_nt2
WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

UPDATE #tmp SET gia = ROUND(gia1/he_so1, @Round_Gia), gia_nt = ROUND(gia_nt1/he_so1, @Round_Gia),
gia2 = ROUND(gia21/he_so1, @Round_Gia), gia_nt2 = ROUND(gia_nt21/he_so1, @Round_Gia)
WHERE ltrim(rtrim(dvt)) <> ltrim(rtrim(dvt1)) and he_so1 <> 0;

UPDATE #tmp SET gia_nt = 0, gia_nt2 = 0, gia_nt1 = 0, gia_nt21 = 0 WHERE ma_nt = ''' + @cma_nt0 + ''';

Exec CopyColumnFromTable ''#Tmp'', ''#ct70tmp''; ')

--Cap nhat ngay gio
UPDATE #ct70tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108), px_gia_dd = 1
EXEC [ChangeFreeCodeInTable] '#ct70tmp', @fieldCT, @fieldCT00 
DECLARE @FieldsOut VARCHAR(4000)
EXEC [GetMergeFields] '#ct70tmp','CT70',@FieldsOut OUTPUT

--Luu so kho
EXEC ('INSERT INTO CT70 ( ' + @FieldsOut + ')
SELECT ' + @FieldsOut + '
FROM #ct70tmp')

END






GO





 CREATE PROCEDURE [dbo].[POCTPXF-Post];4
	@Stt_rec udt_para_ma_dm,@cStatus CHAR(1),@cma_nt0 udt_ma_nt
AS
BEGIN
	
	DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)
	EXEC [Dbo].[PostTable] 'PXF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	
	DECLARE @fieldJoin VarChar(MAX)
	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END
	--Khai bao bien
	DECLARE @Ma_kh udt_para_ma_dm,@Ten_kh udt_ten_dien_giai,@thue_dau_ra udt_tien,@FieldsOut VARCHAR(4000)
	Declare @ten_vt udt_ten_dien_giai
	Select TOP 1 @ten_vt =REPLACE(ten_vt,'''','''''') From #CT86Tmp inner join dmvt on #CT86Tmp.ma_vt = dmvt.ma_vt WHERE stt_rec = @Stt_rec
	SELECT @Ma_kh = ma_kh,@thue_dau_ra = thue_dau_ra FROM #PH86Tmp
	SELECT @Ten_kh = ten_kh FROM dmkh WHERE ma_kh = @Ma_kh
	IF @thue_dau_ra = 0
	BEGIN
		SELECT 0 as col1 INTO #Ctgt30tmp
		--Lay so lieu
		exec ('SELECT TOP 1 ph.stt_rec,ph.so_ct_hddt,ph.so_seri_hddt,ph.mau_hddt,ph.tinh_trang_hddt, ph.ma_dvcs, ph.ma_ct, ph.ngay_lct, ph.ngay_ct, ph.so_ct, ph.kh_mau_hd,0 AS so_luong,
		ct.Stt_rec0, ph.ma_kh, ph.dia_chi,  ph.ma_so_thue, ph.ma_nt,  ph.ty_gia,ph.ty_giaf,ph.status,  ph.ma_thue, ph.ma_gd,ph.ma_ms,
		ph.ma_kh2, ph.thue_suat, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0,
		ph.ma_qs,
		CASE WHEN '+@cStatus+' IN (''6'', ''5'') THEN post.ten_act ELSE ph.ghi_chu end as ghi_chu,
		ph.ngay_ct as ngay_ct0, ph.so_ct as so_ct0, ph.so_seri as so_seri0,0 AS gia_nt, 0 AS gia, 2 as loai_ct,
		CASE WHEN '+@cStatus+' IN (''6'', ''5'') THEN post.ten_act ELSE N'''+@Ten_kh+''' END as ten_kh, ct.ma_kho_i as ma_kho,
		CASE WHEN '+@cStatus+' IN (''6'', ''5'') THEN N'''' ELSE CASE WHEN ph.ten_vtthue IS NULL OR ph.ten_vtthue = '''' THEN N'''+@ten_vt+''' ELSE ten_vtthue END END as ten_vt,
		CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE -t_tien_nt END as t_tien_nt,
		CASE WHEN '+@cStatus+' IN (''6'', ''5'') THEN 0 ELSE -t_tien END as t_tien,
		CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE -t_thue_nt END as t_thue_nt,
		CASE WHEN '+@cStatus+' IN (''6'', ''5'') THEN 0 ELSE -t_thue END as t_thue,
		ph.tk_thue_co as tk_thue_no, ma_nx as tk_du, thue30.post_gt ' + @fieldJoin + '
			INTO #Tmp
		FROM #PH86Tmp ph left JOIN #CT86Tmp ct ON ph.stt_rec = ct.stt_rec
			 LEFT JOIN dmthue30 thue30 on ph.ma_thue = thue30.ma_thue
			 LEFT JOIN dmpost post ON ph.status = post.ma_post and ph.ma_ct = post.ma_ct;
		Delete #Tmp Where post_gt = 1 AND t_thue_nt = 0 AND t_thue = 0
		Exec CopyColumnFromTable ''#Tmp'', ''#Ctgt30tmp''; ')

		--Kiem tra xem co dong nao khong
		If (Select Count(1) From #Ctgt30tmp) > 0
		Begin
			--Cap nhat ngay gio
			UPDATE #Ctgt30tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
			EXEC [ChangeFreeCodeInTable] '#Ctgt30tmp', @fieldCT, @fieldCT00 
			EXEC [GetMergeFields] '#Ctgt30tmp','CTGT30',@FieldsOut OUTPUT
			
			--Luu so thue
			EXEC ('INSERT INTO CTGT30 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #Ctgt30tmp')
		End
	END
	ELSE
	BEGIN
		SELECT 0 as col1 INTO #Ctgt20tmp
		--151221101808
		--Chuan bi so lieu
		/*
		exec ('SELECT TOP 1 ph.stt_rec, ph.ma_dvcs, ph.ma_ct, ph.ngay_ct, ph.so_ct, ph.kh_mau_hd,
		ct.Stt_rec0, ph.ma_kh, ph.dia_chi,  ph.ma_so_thue, ph.ma_nt,  ph.ty_gia,ph.ty_giaf,
		ph.ma_kh2,  ph.ghi_chu,  ph.ghi_chu as gc_thue, ph.thue_suat, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0,
		ph.status,  ph.ma_thue, ph.ma_gd,ph.ma_ms,ph.ngay_lct,0 AS so_luong,
		ph.ma_qs,
		ph.ngay_ct as ngay_ct0, ph.so_ct as so_ct0, ph.so_seri as so_seri0,ph.so_seri,
		N'''+@Ten_kh+''' as ten_kh, ct.ma_kho_i as ma_kho,0 AS gia_nt, 0 AS gia, 2 as loai_ct,
		CASE WHEN ten_vtthue IS NULL OR ten_vtthue = '''' THEN N'''+@ten_vt+''' ELSE ten_vtthue END as ten_vt,
		CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE t_tien_nt END as t_tien_nt2, t_tien as t_tien2,
		CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE t_thue_nt END as t_thue_nt, t_thue as t_thue,
		ph.tk_thue_co as tk_thue_co, ma_nx as tk_du, thue30.post_gt ' + @fieldJoin + '
			INTO #Tmp
		FROM #PH86Tmp ph left JOIN #CT86Tmp ct ON ph.stt_rec = ct.stt_rec
			 LEFT JOIN dmthue30 thue30 on ph.ma_thue = thue30.ma_thue;
		Delete #Tmp Where post_gt = 1 AND t_thue_nt = 0 AND t_thue = 0
		Exec CopyColumnFromTable ''#Tmp'', ''#Ctgt20tmp''; ')
		*/
		declare @sql nvarchar(max)
	SET @sql ='SELECT TOP 1 ph.stt_rec,ph.so_ct_hddt,ph.so_seri_hddt,ph.mau_hddt,ph.tinh_trang_hddt, ph.ma_dvcs, ph.ma_ct, ph.ngay_ct, ph.so_ct, ph.kh_mau_hd,
		ct.Stt_rec0, ph.ma_kh, ph.dia_chi, ph.ma_nt,  ph.ty_gia,ph.ty_giaf,
		ph.ma_kh2, ph.thue_suat, ph.date, ph.time, ph.user_id, ph.date0, ph.time0, ph.user_id0,
		ph.status,  ph.ma_thue, ph.ma_gd,ph.ma_ms,ph.ngay_lct,
		ph.ngay_ct as ngay_ct0, ph.so_ct as so_ct0, ph.so_seri as so_seri0,ph.so_seri,ph.ma_qs,
		
		CASE WHEN @cStatus IN (''6'', ''5'') THEN post.ten_act ELSE N'''+@Ten_kh+''' END as ten_kh, 
		CASE WHEN @cStatus IN (''6'', ''5'') THEN N'''' ELSE ph.ma_so_thue END as ma_so_thue, 
		CASE WHEN @cStatus IN (''6'', ''5'') THEN 0 
			ELSE CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE t_tien_nt END END as t_tien_nt2,
		CASE WHEN @cStatus IN (''6'', ''5'') THEN 0 
			ELSE CASE WHEN ph.ma_nt = ''' + @cma_nt0 + '''  THEN 0 ELSE t_thue_nt END END as t_thue_nt,
		CASE WHEN @cStatus IN (''6'', ''5'') THEN 0 
			ELSE t_tien END as t_tien2, 
		CASE WHEN @cStatus IN (''6'', ''5'') THEN 0 ELSE ph.t_thue END as t_thue,
		CASE WHEN @cStatus IN (''6'', ''5'') THEN N'''' ELSE CASE WHEN ph.ten_vtthue IS NULL OR ph.ten_vtthue = '''' THEN N'''+@ten_vt+''' ELSE ten_vtthue END END as ten_vt,
		CASE WHEN @cStatus IN (''6'', ''5'') THEN post.ten_act ELSE ph.ghi_chu END as ghi_chu,
		CASE WHEN @cStatus IN (''6'', ''5'') THEN post.ten_act ELSE ph.ghi_chu END as gc_thue,
		ct.ma_kho_i as ma_kho,
		0 AS so_luong,
		0 AS gia_nt, 0 AS gia, 2 as loai_ct,
		thue.post_gt,
		ph.tk_thue_co as tk_thue_co, ma_nx as tk_du ' + @fieldJoin + '
			INTO #Tmp
		FROM #PH86Tmp ph left JOIN #CT86Tmp ct ON ph.stt_rec = ct.stt_rec
		LEFT JOIN dmthue thue ON ph.ma_thue = thue.ma_thue
			 LEFT JOIN dmpost post ON ph.status = post.ma_post and ph.ma_ct = post.ma_ct;
			 
		Delete #Tmp Where t_thue_nt = 0 AND t_thue = 0 and post_gt = 1;
		Exec CopyColumnFromTable ''#Tmp'', ''#Ctgt20tmp''; '
		PRINT @Sql
		exec sp_executesql  @sql, N'@cStatus CHAR(1)', @cStatus = @cStatus
		--Kiem tra xem co dong nao khong
		
		If (Select Count(1) From #Ctgt20tmp) > 0
		Begin
			--Cap nhat ngay gio
			UPDATE #Ctgt20tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
			EXEC [ChangeFreeCodeInTable] '#Ctgt20tmp', @fieldCT, @fieldCT00 
			EXEC [GetMergeFields] '#Ctgt20tmp','CTGT20',@FieldsOut OUTPUT
			
			--Luu so thue
			EXEC ('INSERT INTO CTGT20 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #Ctgt20tmp')
		End
	END
END




















GO





 CREATE PROCEDURE [dbo].[POCTPXF-Post];10
@cFromTable VARCHAR(50),
@cOutTable VARCHAR(50),
@cWhere VARCHAR(1024),
@cFields VARCHAR(MAX)
AS
BEGIN
--Gan cac cot can nhom
DECLARE @cGroupBy varchar(1024)
SET @cGroupBy = 'stt_rec, tk_vt'

IF LEN(@cFields) <> 0
	SET @cGroupBy = @cGroupBy + ', ' + @cFields

DECLARE @Sql VARCHAR(MAX)
SET @Sql = 'INSERT ' + @cOutTable + '('
SET @Sql = @Sql + 'stt_rec, stt_rec0'
SET @Sql = @Sql + ', tien_nt, tien '
SET @Sql = @Sql + ', tk_vt '+ CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
SET @Sql = @Sql + Char(13) + ' SELECT '
SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
SET @Sql = @Sql + ', SUM(tien_nt) tien_nt, SUM(tien) tien'
SET @Sql = @Sql + ', tk_vt'
SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable
--Them dieu kien loc
IF @cWhere != ''
SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
SET @Sql = @Sql+ Char(13) + ' UPDATE  ' + @cOutTable + ' SET nh_dk = CAST(Stt_rec0 AS INT)' 

--Thuc thi va tra ve ket qua
EXECUTE(@Sql)
END

















































GO





 CREATE PROCEDURE [dbo].[POCTPXF-Post];11
@cFromTable VARCHAR(50),
@cOutTable VARCHAR(50),
@cWhere VARCHAR(1024),
@cFields VARCHAR(MAX)
AS
BEGIN

--Gan cac cot can nhom
DECLARE @cGroupBy varchar(1024)
SET @cGroupBy = 'stt_rec'

IF LEN(@cFields) <> 0
	SET @cGroupBy = @cGroupBy + ', ' + @cFields

DECLARE @Sql VARCHAR(MAX)
SET @Sql = 'INSERT ' + @cOutTable + '('
SET @Sql = @Sql + 'stt_rec, stt_rec0'
SET @Sql = @Sql + ', tien_nt, tien '
SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
									ELSE ', ' + @cFields
									END +')'
SET @Sql = @Sql + Char(13) + ' SELECT '
SET @Sql = @Sql + 'stt_rec, MAX(stt_rec0) stt_rec0'
SET @Sql = @Sql + ', SUM(thue_nt), SUM(thue)'
SET @Sql = @Sql + CASE WHEN LEN(@cFields) = 0 THEN @cFields 
						ELSE ', ' + @cFields
						END
SET @Sql = @Sql + Char(13) + ' FROM ' + @cFromTable

IF @cWhere != ''
SET @Sql = @Sql + CHAR(13) + ' WHERE ' + @cWhere

SET @Sql = @Sql+ Char(13) + ' Group By ' + @cGroupBy
SET @Sql = @Sql+ Char(13) + ' UPDATE  ' + @cOutTable + ' SET nh_dk = CAST(Stt_rec0 AS INT)' 

--Thuc thi va tra ket qua
EXECUTE(@Sql)
END












GO






CREATE PROCEDURE [dbo].[POCTPXF-Post];22 
		@lstStt_rec VARCHAR(max) 
	AS  
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT  
	BEGIN    
	 DECLARE @fieldCT VarChar(MAX), @fieldGT VarChar(MAX),@fieldCT00 VarChar(MAX)  
	  declare @Ma_nt0 udt_ma_nt
	  SELECT @Ma_nt0 = value
	  FROM options
	  WHERE name like 'M_MA_NT0'
	  
	  DECLARE @cTk_tk_vt udt_tk_list

	--Lay danh sach cac tai khoan vat tu
	SELECT TOP 1 @cTk_tk_vt = Value
	FROM options
	WHERE Upper(RTRIM(name)) = upper('M_TK_TK_VT')
	IF @cTk_tk_vt IS NULL SET @cTk_tk_vt = ''
	
	SELECT *
		INTO #lststt_rec
	FROM dbo.SPLIT#2(@lstStt_rec,';')
	 --Lay thong tin cac phieu post lai dk gia von
	 SELECT * INTO #PH86Tmp FROM PH86 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = PH86.stt_rec )
	 SELECT * INTO #CT86Tmp FROm CT86 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = CT86.stt_rec )
	 --xoa het cac dk gia von trong ct00
	 DELETE FROM ct00 WHERE EXISTS(SELECT 1 FROM #lststt_rec WHERE #lststt_rec.items = ct00.stt_rec ) AND ma_ct LIKE 'PXF'

	--Cai dat gia tri mac dinh
	 EXEC Setnulltodefaultvalueoftempdb '#PH86Tmp', 'id;row_id'  
	 EXEC Setnulltodefaultvalueoftempdb '#CT86Tmp', 'id'  

	SELECT *, (SELECT udt_nk_dk FROM udt WHERE 1 = 0) nh_dk
		INTO #HtTmp
	FROM #CT86Tmp
	WHERE 1 = 0;
	 
	 EXEC [Dbo].[PostTable] 'PXF', @fieldCT OUT, @fieldGT OUT, @fieldCT00 OUT
	 EXEC [Dbo].[POCTPXF-Post];10 '#CT86Tmp', '#HtTmp','', @fieldCT
	  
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
		exec('	SELECT ph.*,ph.ma_nx as tk,
			ct.Stt_rec0, ''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') Nh_dk, ct.Tien_nt as ps_no_nt, ct.Tien as ps_no, 0 as ps_co_nt, 0 as ps_co,
			ct.tk_vt as tk_du,2 AS ct_nxt,''K'' + REPLACE(STR(0+ct.Nh_dk, 2), '' '', ''0'') AS nh_dkc, ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph86Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
			WHERE (ct.tien_nt <> 0 OR ct.tien <> 0);
			UPDATE #Tmp SET loai_ct = ct_nxt
			Exec CopyColumnFromTable ''#Tmp'', ''#CT00Tmp''; ')
		
		If(Select Count(1) From #CT00Tmp) > 0
		Begin
			--Cap nhat phat sinh va ngay gio
			UPDATE #CT00Tmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
			UPDATE #CT00Tmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)
			
			--Cap nhat thong tin truong tu do
			EXEC [ChangeFreeCodeInTable] '#CT00Tmp', @fieldCT, @fieldCT00 
			DECLARE @FieldsOut VARCHAR(4000)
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
		End
		delete from #HtTmp
	
	--Lay so lieu
	EXEC [Dbo].[POCTPXF-Post];11 '#CT86Tmp', '#HtTmp','', @fieldCT

	SET @fieldJoin = '';
	IF LEN(dbo.TRIM(@fieldCT)) <> 0
	BEGIN
		SELECT @fieldJoin = CASE WHEN LEN(@fieldJoin) = 0 THEN ', ' 
						ELSE @fieldJoin + ', '
						END + 'ct.' + dbo.TRIM(items)
		FROM dbo.Split(@fieldCT,',');
	END

	SELECT 0 as col1
		INTO #ThueTmp
	
	--Lay so lieu	
	exec('	SELECT ph.Stt_rec,ct.stt_rec0, ph.ma_dvcs, ma_gd,ma_qs,dien_giai, Ong_ba,ph.ma_kh,
			ph.ma_ct, ph.Ngay_ct, ph.So_ct, so_seri, Ngay_lct,ph.ma_kh as ma_kh_tmp,ph.ma_nt,
			Case When tk.tk_cn = 1 Then ph.ma_kh2 Else ph.ma_kh End as ma_kh2, ph.ty_gia, ph.ty_giaf,
			ph.ma_nx as tk, ph.[date], ph.[time], ph.user_id,  ph.date0, ph.time0, ph.user_id0, ph.status,
			''T'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') Nh_dk, ct.tien_nt as ps_no_nt, ct.tien as ps_no, 0 as ps_co_nt, 0 as ps_co,
			ph.tk_thue_co as tk_du,2 AS ct_nxt, 2 AS loai_ct,''T'' + REPLACE(STR(0+Nh_dk, 2), '' '', ''0'') AS nh_dkc,ph.Dien_giai as dien_giai0 ' + @fieldJoin + '
				INTO #Tmp
			FROM #Ph86Tmp ph JOIN #HtTmp ct ON ph.stt_rec = ct.stt_rec
				 LEFT JOIN dmtk tk ON ph.tk_thue_co = tk.tk
			WHERE (ct.tien_nt <> 0 OR ct.tien <> 0) and dbo.InList0(ph.ma_nx,''' + @cTk_tk_vt+ ''', '','') = 0;
			Exec CopyColumnFromTable ''#Tmp'', ''#ThueTmp''; ')
			
		If(Select Count(1) From #ThueTmp) > 0
		Begin	
			
			--Xoa so lieu
			DELETE #ThueTmp WHERE ps_no_nt = 0 AND ps_no = 0
			UPDATE #ThueTmp SET ps_no_nt = 0 WHERE ma_nt = @Ma_nt0
			UPDATE #ThueTmp SET [date] = CONVERT(smalldatetime, CONVERT(char(10), GetDate(), 103), 103), [time] = CONVERT(Char(10), GetDate(), 108)

			--Cap nhat thong tin truong tu do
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
			exec [ChangeValueFieldsInTable] '#ThueTmp','ma_kh','ma_kh2'

			--Luu so cai
			EXEC ('INSERT INTO CT00 ( ' + @FieldsOut + ')
			SELECT ' + @FieldsOut + '
			FROM #ThueTmp')
		End
	end
