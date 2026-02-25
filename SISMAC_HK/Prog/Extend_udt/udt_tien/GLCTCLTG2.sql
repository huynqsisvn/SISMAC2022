IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLCTCLTG2' AND type = 'P')
 DROP PROCEDURE [GLCTCLTG2]

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2]
	@Type AS VARCHAR(8),
	@Year AS udt_nam,
	@Period AS INT,
	@NumList VARCHAR(255),
	@User_id udt_user_id = 1
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT stt AS No,*
	INTO #DmcltgTmpMain
	FROM dmcltg
	WHERE 1 = 0
	DECLARE @Cmd NVARCHAR(4000)
	SET @Cmd= N'INSERT INTO #DmcltgTmpMain SELECT stt AS No, * FROM dmcltg' +
	' WHERE nam = ' + LTRIM(STR(@Year)) +
	' AND stt IN (' + @NumList + ')' +
	' ORDER BY stt'
	EXEC sp_ExecuteSql @Cmd
	----------
	--select * from #DmcltgTmp
	DECLARE @Stt INT
	SET @Stt = 0
	UPDATE #DmcltgTmpMain SET @Stt = @Stt + 1, No = @Stt
	IF @Type = 'New' --New
		EXEC dbo.[GLCTCLTG2];2 @Year, @Period, @User_id
	ELSE IF @Type = 'DEL' --Delete
		EXEC dbo.[GLCTCLTG2];3 @Year, @Period
	ELSE --Print
		IF @Type = 'PRINT'
			EXEC dbo.[GLCTCLTG2];4 @Year, @Period
		--ELSE --Check exist
		--	EXEC dbo.[GLCTCLTG2];30 @Year, @Period
END





--============== New ========================




 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];2 --Create new posting entries
	@Year AS udt_nam,
	@Period AS INT,
	@User_id udt_user_id
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Select *,0 as tk_cn Into #DmCltgTmp
	From #DmcltgTmpMain
	WHERE Isnull(tk_cltg, '') <> ''
	----------
	--Select * From #DmCltgTmp
	
	DECLARE @ngay_ct1 AS udt_ngay_ct,@ngay_ct2 AS udt_ngay_ct
	DECLARE @ngay_ct01 AS udt_ngay_ct,@ngay_ct02 AS udt_ngay_ct,@nam0 as int
	Select @ngay_ct1 = [dbo].[GetBOP] (@Year, @Period), 
		   @ngay_ct2 = [dbo].[GetEOP] (@Year, @Period)
		   
	Set @ngay_ct01 =  DateAdd(Month, -1, @ngay_ct1)
	Set @ngay_ct02 =  DateAdd(Day, -1, @ngay_ct1)
	Set @nam0 = Year(@ngay_ct01)
	
	Select stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc
	Into #ct00Add From ct00 Where 1=0
	
	Declare @stt_recF_STR as varchar(50), @stt_recD_STR  as varchar(50), @so_ctD_STR  as varchar(50),--dung de cong chuoi trong dynamic query
			@stt_rec as udt_stt_rec,@_stt_rec as udt_stt_rec,@stt_recF as udt_stt_rec,@stt_recD  as udt_stt_rec,@so_ctD  as udt_so_ct--gia tri
	Declare @tk as udt_para_ma_dm,@so_ct as udt_so_ct
	
	Set @stt_rec= ''
	Set @_stt_rec= ''
	Set @stt_recF_STR = ''
	Set @stt_recD_STR = ''
	Set @so_ctD_STR = ''
	Set @stt_recF = ''
	Set @stt_recD = ''
	Set @so_ctD = ''
	Set @so_ct = ''
	Set @tk = ''
	
	Select identity(int, 1, 1) as [index],* Into #DmcltgTmpIndex From #DmcltgTmp
	Declare @i as int, @rowcount as int
	Set @i = 1
	Select @rowcount = count([index]) From #DmcltgTmpIndex
	
	Declare @cmd as nvarchar(max)
	Set @cmd = ''
	Set @stt_recF_STR = 'stt_rec' + REPLACE(STR(@Period, 2), ' ', '0')
	Set @stt_recD_STR = 'stt_recd' + REPLACE(STR(@Period, 2), ' ', '0')
	Set @so_ctD_STR = 'so_ctd' + REPLACE(STR(@Period, 2), ' ', '0')
	
	SELECT stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc
	Into #CT00Tmp From ct00 Where 1=0
	--------------
	--select * from #DmcltgTmpIndex
	
	While @i <= @rowcount
	Begin
		--print 'Begin while @i=' + Cast(@i as varchar)
		Set @cmd = N'Select @tk=tk, @_stt_rec=' + @stt_recF_STR + ' From #DmcltgTmpIndex Where [index] = ' + Cast(@i as varchar)
		Exec sp_executesql @cmd , N'@tk varchar(50) OUTPUT, @_stt_rec varchar(50) OUTPUT', @tk OUTPUT, @_stt_rec OUTPUT
		
		Set @cmd = N'Update #DmcltgTmpIndex Set @so_ct = ' + @so_ctD_STR + ' Where [index] = ' + Cast(@i as varchar)
		Exec sp_executesql @cmd, N'@so_ct varchar(50) OUTPUT', @so_ct OUTPUT
		
		Set @cmd = N'Select  @stt_recD  = ' + @stt_recD_STR + ' From #DmcltgTmpIndex Where [index] = ' + Cast(@i as varchar)
		Exec sp_executesql @cmd, N'@stt_recD varchar(50) OUTPUT', @stt_recD OUTPUT
		
		if isnull(ltrim(rtrim(@stt_recD)),'') <> ''
		Begin
			Set @stt_rec = @stt_recD
		End
		else
		Begin
			Exec [dbo].[GLCTCLTG2];11 @Year, @Period, @stt_rec OUTPUT
			
			Set @cmd = 'Update #DmcltgTmpIndex Set ' + @stt_recD_STR + ' = ''' + @stt_rec + ''' Where [index] = ' + Cast(@i as varchar)
			Exec sp_executesql @cmd
			
			Set @cmd = 'Update dmcltg Set ' + @stt_recD_STR + ' = ''' + @stt_rec + ''' Where nam=' + Cast(@Year as varchar) + ' and tk like ''' + @tk + '%'''
			Exec sp_executesql @cmd
		End
		
		Delete ct00 Where stt_rec = @stt_rec
		----------
		--Select stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc
		--From ct00 
		--WHERE ngay_ct = @ngay_ct02 AND ma_ct = 'PK8' AND (tk = @tk OR tk_du = @tk)
		
		Insert Into #CT00Tmp (stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc)
		Select stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc
		From ct00 
		WHERE ngay_ct =  @ngay_ct02 AND ma_ct = 'PK8' AND (tk = @tk OR tk_du = @tk)
		
		Update a Set stt_rec = @stt_rec, ngay_ct = dateadd(day, 1, ngay_ct),
				so_ct = @so_ct, 
				[date] = c.date3,
				[time] = c.time3,
				[user_id] = c.User_id3,
				[date0] = c.date4,
				[time0] = c.time4,
				user_id0 = c.User_id4,
				sua_tggs = 1,
				ps_no = Case When ps_no = 0 Then ps_co Else 0 End,
				ps_co = Case When ps_no = 0 Then 0 Else ps_no End,
				ps_no_nt = Case When ps_no_nt = 0 Then ps_co_nt Else 0 End,
				ps_co_nt = Case When ps_no_nt = 0 Then 0 Else ps_no_nt End
			FROM #CT00Tmp a LEFT JOIN #DmcltgTmpIndex c ON c.[index] = @i
				
		Insert Into #ct00Add Select * From #CT00Tmp
		DELETE #CT00Tmp
		Set @i = @i + 1
	End--End while
	----------
	--Select * From #ct00Add
	
	DECLARE @size INT
	SET @size = dbo.FSize('ct00', 'so_ct')
	UPDATE #ct00Add SET so_ct = dbo.PadL(RTRIM(so_ct), @size, ' ')
	Insert Into ct00(stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc)
	Select stt_rec,stt_rec0,ma_ct,ma_nk,ma_gd,ngay_ct,ngay_lct,so_ct,so_dh,so_lo,ngay_lo,ong_ba,dien_giai,nh_dk,tk,tk_du,ps_no_nt,ps_co_nt,ma_nt,ty_gia,ty_gia_ht,ty_gia_ht2,ps_no,ps_co,ma_kh,ma_bp,ct_nxt,ma_vv,status,ma_dvcs,ma_td,ma_ku,so_ct0,so_seri0,ngay_ct0,date,time,user_id,date0,time0,user_id0,ma_td2,ma_td3,ngay_td1,ma_sp,sl_sp,so_lsx,ma_bpht,ma_phi,loai_ct,ma_hd,gc0,dien_giai0,ma_ns,ma_tb,ma_hdm,so_ct_tc,ngay_ct_tc,ma_px,ma_qs,sua_tggs,ty_giaf,ty_gia_htf,ty_giahtf2,ma_thck,stt_ctgs,nh_dkc
	From #ct00Add
	
END










--============== Delete ========================




 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];3 --Delete posted entries
	@Year AS udt_nam,
	@Period AS INT
AS
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Select * Into #DmCltgTmp
	From #DmcltgTmpMain
	
	DECLARE @ngay_ct1 AS udt_ngay_ct,@ngay_ct2 AS udt_ngay_ct
	Select @ngay_ct1 = [dbo].[GetBOP] (@Year, @Period), 
		   @ngay_ct2 = [dbo].[GetEOP] (@Year, @Period)
		   
	--Lay cac Stt_Rec cua cac ban ghi tuong ung voi cac but toan da chon
	SELECT stt_recd01  AS stt_Rec
	Into #Ct00Tmp
	FROM #DmCltgTmp
	WHERE 1=0
	
	Declare @stt_rec_STR as varchar(50), @cmd as nvarchar(max)
	Set @stt_rec_STR = ''
	Set @cmd = ''
	
	Set @stt_rec_STR = 'stt_recd' + REPLACE(STR(@Period, 2), ' ', '0')
	Select 0 as a Into #Tmp
	Set @cmd = 'Select ' + @stt_rec_STR + ' as stt_rec Into #Tmp1 From #DmCltgTmp;
				Exec CopyColumnFromTable ''#Tmp1'',''#Tmp'' '
	Exec sp_executesql @cmd	
	
	Insert Into #Ct00Tmp (stt_rec) Select stt_rec From #Tmp
				
	--Danh dau va xoa cac ban ghi cua cac but toan da chon
				
	DELETE FROM ct00
	WHERE (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) AND 
		  stt_rec IN (SELECT stt_rec FROM #Ct00Tmp) AND ma_ct = 'PK8'
END










--============== Print ========================







 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];4 --Print posted entries
	@Year AS udt_nam,
	@Period AS INT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	Select *,0 as tk_cn Into #DmCltgTmp
	From #DmcltgTmpMain
	WHERE Isnull(tk_cltg, '') <> ''
	
	DECLARE @ngay_ct1 AS udt_ngay_ct,@ngay_ct2 AS udt_ngay_ct
	Select @ngay_ct1 = [dbo].[GetBOP] (@Year, @Period), 
		   @ngay_ct2 = [dbo].[GetEOP] (@Year, @Period)
		   
	Select * Into #CT00tmp
	From ct00
	where (ngay_ct between @ngay_ct1 and @ngay_ct2) and ma_ct = 'PK8'
	--*----------
	--Select * From #CT00tmp
	--Lay cac Stt_Rec cua cac ban ghi tuong ung voi cac but toan da chon
	SELECT stt, stt_recd01  AS stt_Rec
	Into #Stt_recInTmp
	FROM #DmCltgTmp
	WHERE 1=0
	
	Declare @stt_rec_STR as varchar(50), @cmd as nvarchar(max)
	Set @stt_rec_STR = ''
	Set @cmd = ''
	
	Set @stt_rec_STR = 'stt_recd' + REPLACE(STR(@Period, 2), ' ', '0')
	Select 0 as a Into #Tmp
	Set @cmd = 'Select stt, ' + @stt_rec_STR + ' as stt_rec Into #Tmp1 From #DmCltgTmp;
				Exec CopyColumnFromTable ''#Tmp1'',''#Tmp'' '
	Exec sp_executesql @cmd	
	
	--*----------
	--select * from #tmp
	
	Insert Into #Stt_recInTmp(stt, stt_rec) Select stt, stt_rec From #Tmp
	
	SELECT * 
	INTO #But_toan
	FROM #Ct00tmp 
	WHERE stt_rec IN (SELECT stt_rec FROM #Stt_recInTmp) 
	
	--*----------
	--Select * From #But_toan
	
	--SELECT CAST(0 AS INT) AS stt, 
	--		CAST(0 AS INT) AS nam, 
	--		CAST(0 AS INT) AS ky, 
	--		stt_rec01 stt_rec
	--INTO #Tmp
	--FROM dmcltg
	--WHERE 1=0
	--DECLARE @Period INT, @cmd NVARCHAR(400)
	--SET @Period = @Period1
	--WHILE @Period <= @Period2
	--BEGIN
	--SET @cmd = N'INSERT INTO #Tmp(stt, nam, ky, stt_rec) ' +
	--N' SELECT stt, @Nam, @Ky, stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') +
	--N' FROM #dmcltgTmp WHERE nam = ' + LTRIM(STR(@Year)) +
	--' AND RTRIM(stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ') != ''''' +
	--' AND stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ' IS NOT NULL'
	----#MSG#
	--PRINT @cmd
	--EXEC sp_ExecuteSql @cmd, N'@Nam INT, @Ky INT', @Nam = @Year, @Ky = @Period
	--SET @Period = @Period + 1
	--END
	SELECT id, c.stt_rec, stt_rec0, nh_dk, nh_dkc, ngay_ct, so_ct, tk, tk_du, dien_giai,
	ps_no, ps_co, ps_no_nt, ps_co_nt,
	ma_vv, ma_bpht,
	CASE WHEN ABS(ps_no) > 0 THEN 0 ELSE 1 END fsort
	FROM #But_toan c JOIN #Stt_recInTmp t ON c.stt_rec = t.stt_rec
	ORDER BY t.stt, ngay_ct, so_ct, nh_dk, nh_dkc, stt_rec, fsort
END

















 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];11 --GetStt_rec
	@Year AS udt_nam,
	@Period AS INT,
	@Stt_rec AS udt_stt_rec OUTPUT
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Ws_id CHAR(1)
	
	SELECT @Ws_id = SUBSTRING(value, 1, 1)
	FROM Options
	WHERE RTRIM(name) = 'M_WS_ID'
	
	IF @Ws_id IS NULL
		SET @Ws_id = 'A'
	DECLARE @Max INT, @Cmd NVARCHAR(4000)
	SET @Cmd =N'SELECT @MaxOut = MAX(CAST(SUBSTRING(stt_recd' + REPLACE(STR(@Period, 2), ' ', '0') + ', 6, 3) AS INT))' +
	' FROM dmcltg' +
	' WHERE ' + REPLACE(STR(@Period, 2), ' ', '0') + ' IS NOT NULL AND nam = ' + LTRIM(STR(@Year))
	PRINT @Cmd
	EXEC sp_ExecuteSql @Cmd, N'@MaxOut INT OUTPUT', @MaxOut = @Max OUTPUT
	SET @Max = ISNULL(@Max, 0) + 1
	SET @Stt_rec = @Ws_id + RIGHT(STR(@Year,4), 2) +
	REPLACE(STR(@Period, 2), ' ', '0') +
	REPLACE(STR(@Max, 3), ' ', '0') +
	'CLD'
	print @Stt_rec
	print '-End [GLCTCLTG2];11-'
END













--============== Delete ========================




 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];12 --Láº¥y danh sÃ¡ch tÃ i khoáº£n káº¿t chuyá»ƒn
AS
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	WITH dsTk
	AS
	(
	SELECT tk_no AS tk FROM #dmcltgTmp
	UNION
	SELECT tk_co FROM #dmcltgTmp
	)
	SELECT DISTINCT CAST(0 AS INT) AS stt, tk
	INTO #DsTkTmp
	FROM DsTk
	DECLARE @Stt INT, @Count INT, @Tk udt_tk
	SET @Stt = 0
	UPDATE #DsTkTmp SET @Stt = @Stt + 1, stt = @Stt
	SET @Count = @Stt
	SET @Stt = 1
	WHILE @Stt <= @Count
	BEGIN
	SELECT @Tk = RTRIM(tk) + '%' FROM #DsTkTmp WHERE stt = @Stt
	INSERT INTO #DsTkKc (tk, loai_tk)
	SELECT tk, loai_tk FROM dmtk d
	WHERE tk LIKE @Tk
	SET @Stt = @Stt + 1
	END
END
















 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];20 --Post
	@Year udt_nam,
	@Period INT,
	@Ngay_ct2 udt_ngay_ct
AS
BEGIN
	--#MSG#
	PRINT 'Begin post'
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	DECLARE @CmdPs NVARCHAR(4000), @CmdBt NVARCHAR(4000)
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec, @Stt_kc udt_stt_rec, @Ten_bt AS udt_ten_dien_giai, @So_ct udt_so_ct
	DECLARE @Nh_dk udt_stt_rec0
	DECLARE @Field_Stt_rec VARCHAR(50), @Field_So_ct VARCHAR(50)
	DECLARE @Tk_loc udt_para_ma_dm,@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm
	DECLARE @Stt INT, @Loai_kc INT, @Kc_vv INT, @SttDk INT
	DECLARE @NoBt INT, @CountBt INT, @NoTk INT, @CountTk INT
	DECLARE @Stt_rec0 udt_stt_rec0
	DECLARE @Tk udt_para_ma_dm,@Tk_du udt_para_ma_dm,@TkLeaf udt_para_ma_dm
	DECLARE @Ma_nt udt_para_ma_dm,@Dien_giai udt_ten_dien_giai,@Dien_giai0 udt_ten_dien_giai
	DECLARE @Ma_vv udt_para_ma_dm
	DECLARE @TkLen INT
	DECLARE @Ps_no udt_tien,@Ps_no_nt udt_tien_nt
	DECLARE @Ps_co udt_tien,@Ps_co_nt udt_tien_nt
	DECLARE @Loai_tk INT
	DECLARE @Date AS udt_ngay_ct,@Time AS udt_time,@User_id udt_user_id
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	SET @SttDk = 0
	--#BRW#
	--SELECT @Date, @Time, @User_id
	--Table cÃ¡c bÃºt toÃ¡n káº¿t chuyá»ƒn
	SELECT *, stt_rec01 AS stt_rec, so_ct01 AS so_ct
	INTO #dmcltgTmp1
	FROM #dmcltgTmp
	WHERE 1 = 0
	--Table táº¡m cá»§a cÃ¡c phÃ¡t sinh trong ká»³
	SELECT CAST(0 AS INT) AS stt,
	tk, ma_vv,
	ps_no, ps_co,
	ps_no_nt, ps_co_nt
	INTO #PsTmp1
	FROM #PsTmp
	WHERE 1 = 0
	--Table táº¡m cá»§a cÃ¡c but toÃ¡n post trong ká»³
	SELECT *
	INTO #Ct00Tmp
	FROM ct00
	WHERE 1= 0
	--#MSG#
	PRINT 'Posting'
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0')
	SET @Field_So_ct = 'so_ct' +  REPLACE(STR(@Period, 2), ' ', '0')
	--Báº¯t Ä‘áº§u post theo tá»«ng bÃºt toÃ¡n
	SELECT @CountBt = MAX(No) FROM #dmcltgTmp
	SET @NoBt = 1
	WHILE @NoBt <= @CountBt --Posting
	BEGIN
	SET @CmdBt = N'INSERT INTO #dmcltgTmp1 SELECT *' +
	', ' + @Field_Stt_rec + ' AS stt_rec' +
	', ' + @Field_So_ct + ' AS so_ct' +
	' FROM #dmcltgTmp' +
	' WHERE No = ' + LTRIM(STR(@NoBt))
	PRINT @CmdBt
	EXEC sp_ExecuteSql @CmdBt
	SELECT
	@Stt_kc = stt_kc,
	@Stt_rec = stt_rec,
	@Stt = stt,
	@So_ct = so_ct,
	@Ten_bt = ten_bt,
	@Tk_no = tk_no,
	@Tk_co = tk_co,
	@Loai_kc = loai_kc,
	@Kc_vv = kc_vv_yn
	FROM #dmcltgTmp1
	--SELECT @Stt_rec Bc
	--Kiá»ƒm tra stt_rec vÃ  update stt_rec vÃ o dmcltg
	IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
	BEGIN
	--Láº¥y stt_rec má»›i
	EXEC [dbo].[GLCTCLTG2];11 @Year, @Period, @Stt_rec OUT
	SET @CmdUpdate = N'UPDATE dmcltg SET ' +
	@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
	' WHERE stt = ' + LTRIM(STR(@Stt)) +
	' AND nam = ' + LTRIM(STR(@Year))
	BEGIN TRANSACTION
	--SELECT @Stt_rec Stt_rec, @CmdUpdate Cmd
	--PRINT @CmdUpdate
	EXEC sp_ExecuteSql @CmdUpdate
	COMMIT
	----#MSG#
	--PRINT 'CmdUpdate'
	--PRINT @CmdUpdate
	END
	--1:CÃ³->Ná»£, 2:Ná»£-CÃ³, 3:LÃ£i lá»—
	IF @Loai_kc = 1
	SET @Tk_loc = RTRIM(@Tk_co) + '%'
	ELSE
	SET @Tk_loc = RTRIM(@Tk_no) + '%';
	--Gá»™p phÃ¡t sinh vÃ  cÃ¡c bÃºt toÃ¡n Ä‘Ã£ post cá»§a tÃ i khoáº£n káº¿t chuyá»ƒn
	WITH Ps_Kc
	AS
	(
	SELECT tk, ma_vv, ps_no, ps_co, ps_no_nt, ps_co_nt
	FROM #PsTmp
	WHERE tk LIKE @Tk_loc
	UNION ALL
	SELECT tk, ma_vv, ps_no, ps_co, ps_no_nt, ps_co_nt
	FROM #Ct00Tmp
	WHERE tk LIKE @Tk_loc
	)
	SELECT *
	INTO #Pstk_kc
	FROM Ps_Kc
	--Láº¥y phÃ¡t sinh trong ká»³ theo tÃ i khoáº£n káº¿t chuyá»ƒn
	SET @CmdPs = N'INSERT INTO #PsTmp1(tk, ma_vv, ps_no, ps_co, ps_no_nt, ps_co_nt)' +
	N' SELECT tk, ' +
	CASE WHEN @Kc_vv = '0' THEN '''''' ELSE 'ma_vv' END +
	N', SUM(ps_no), SUM(ps_co), SUM(ps_no_nt), SUM(ps_co_nt)' +
	N' FROM #Pstk_kc' +
	N' WHERE 1=1'
	IF @Kc_vv = '2'
	SET @CmdPs = @CmdPs + ' AND RTRIM(ma_vv) != '''''
	ELSE
	IF @Kc_vv = '3'
	BEGIN
	IF EXISTS(SELECT ma_vv FROM dmcltgvv WHERE stt_kc = @Stt_kc)
	SET @CmdPs = @CmdPs + ' AND ma_vv IN (SELECT ma_vv FROM dmcltgvv WHERE stt_kc = ''' + @Stt_kc + ''')'
	END
	SET @CmdPs = @CmdPs + ' GROUP BY tk'
	IF @Kc_vv != '0'
	SET @CmdPs = @CmdPs + ', ma_vv'
	PRINT @CmdPs
	EXEC sp_ExecuteSql @CmdPs
	--XoÃ¡ table táº¡m gá»™p phÃ¡t sinh vÃ  káº¿t chuyá»ƒn
	DROP TABLE #Pstk_kc
	SET @Stt = 0
	UPDATE #PsTmp1 SET @Stt = @Stt + 1, stt = @Stt
	----#BRW#
	--SELECT * FROM #PsTmp1
	--XÃ¡c Ä‘á»‹nh loáº¡i tÃ i khoáº£n (tá»•ng há»£p hay chi tiÃªt)
	--1:CÃ³->Ná»£, 2:Ná»£-CÃ³, 3:LÃ£i lá»—
	IF @Loai_kc = 1
	SET @Tk_loc = RTRIM(@Tk_no)
	ELSE
	SET @Tk_loc = RTRIM(@Tk_co)
	SELECT @Loai_tk = Loai_tk
	FROM dmtk
	WHERE tk = @Tk_loc
	SET @SttDk = 0 --Reset láº¡i nhÃ³m Ä‘á»‹nh khoáº£n
	--Báº¯t Ä‘áº§u post theo tá»«ng tÃ i khoáº£n káº¿t chuyá»ƒn
	SELECT @CountTk = MAX(stt) FROM #PsTmp1
	SET @NoTk = 1
	WHILE @NoTk <= @CountTk --Posting
	BEGIN
	--Láº¥y giÃ¡ trá»‹ phÃ¡t sinh
	SELECT @Tk = tk,
	@Ma_vv = ma_vv,
	@Ps_no = ps_co - ps_no,
	@Ps_no_nt = ps_co_nt - ps_no_nt,
	@Ps_co = ps_no - ps_co,
	@Ps_co_nt = ps_no_nt - ps_co_nt
	FROM #PsTmp1
	WHERE stt = @NoTk
	--TÄƒng nhÃ³m Ä‘á»‹nh khoáº£n
	SET @SttDk = @SttDk + 1
	SET @Nh_dk = replace(STR(@SttDk, 3), ' ', '0')
	SET @Stt_rec0 = @Nh_dk
	--XÃ¡c Ä‘á»‹nh tÃ i khoáº£n Ä‘á»‘i á»©ng
	SET @Tk_du = RTRIM(@Tk_loc)
	SET @TkLen = LEN(@Tk_du)
	SELECT @Tk, @Tk_du, @TkLen
	SET @TkLeaf = CASE WHEN LEN(RTRIM(@Tk)) > @TkLen THEN RIGHT(@Tk_du, LEN(RTRIM(@Tk)) - @TkLen) ELSE '' END
	IF @Loai_tk = 0 --Náº¿u lÃ  tÃ i khoáº£n tá»•ng há»£p thÃ¬ + thÃªm tiá»ƒu khoáº£n
	SET @Tk_du = RTRIM(@Tk_du) + @TkLeaf
	SET @Dien_giai0 = RTRIM(@Ten_bt)
	SET @Dien_giai = RTRIM(@Ten_bt) + ' ' + RTRIM(@TK) + '->' + RTRIM(@Tk_du)
	--Kiá»ƒm tra Ps ná»£ khÃ¡c ps cÃ³ vÃ  lÃ  tÃ i khoáº£n chi tiáº¿t
	IF (ABS(@Ps_no) + ABS(@Ps_no_nt) + ABS(@Ps_co) + ABS(@Ps_co_nt)) = 0
	OR NOT EXISTS(SELECT tk FROM dmtk WHERE tk = @Tk_du AND loai_tk = 1)
	BEGIN
	------------------------
	--Post tÃ i khoáº£n káº¿t chuyá»ƒn tiáº¿p theo
	SET @NoTk = @NoTk + 1
	CONTINUE
	END
	SET @Ma_nt = CASE WHEN @Ps_no_nt + @Ps_co_nt = 0 THEN '' ELSE 'K/C' END
	IF @Loai_kc = 1 -- Káº¿t chuyá»ƒn tá»« CÃ³ -> Ná»£
	BEGIN
	SELECT @Ps_no = 0, @Ps_no_nt = 0
	END
	ELSE
	IF @Loai_kc = 2 --Káº¿t chuyá»ƒn tá»« Ná»£ -> CÃ³
	BEGIN
	SELECT @Ps_co = 0, @Ps_co_nt = 0
	END
	ELSE
	IF @Loai_kc = 3 --Káº¿t chuyá»ƒn lÃ£i lá»—
	BEGIN
	----#BRW#
	--SELECT @ps_no, @Ps_co
	--SELECT @Ps_no = @ps_no - @Ps_co,
	--	@Ps_no_nt = @ps_no_nt - @Ps_co_nt
	IF @Ps_no < 0
	BEGIN
	--SELECT @Ps_co = ABS(@Ps_no), @Ps_co_nt = ABS(@Ps_no_nt)
	SELECT @Ps_no = 0, @Ps_no_nt = 0
	END
	ELSE
	BEGIN
	SELECT @Ps_co = 0, @Ps_co_nt = 0
	END
	END
	SET @Ma_nt = 'K/C'
	--Post
	INSERT INTO #Ct00Tmp (
	stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,
	dien_giai, dien_giai0, nh_dk, nh_dkc,
	tk, tk_du,
	ma_vv, ma_nt,
	ps_no, ps_co, ps_no_nt, ps_co_nt)
	VALUES(
	@Stt_rec, @Stt_rec0, @Ngay_ct2, @Ngay_ct2, @So_ct,
	@Dien_giai, @Dien_giai0, @Nh_dk, @Nh_dk,
	@Tk, @Tk_du,
	@Ma_vv, @Ma_nt,
	@Ps_no, @Ps_co, @Ps_no_nt, @Ps_co_nt)
	--Äá»‹nh khoáº£n Ä‘áº£o
	INSERT INTO #Ct00Tmp (
	stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,
	dien_giai, dien_giai0, nh_dk, nh_dkc,
	tk, tk_du,
	ma_vv, ma_nt,
	ps_no, ps_co, ps_no_nt, ps_co_nt)
	VALUES(
	@Stt_rec, @Stt_rec0, @Ngay_ct2, @Ngay_ct2, @So_ct,
	@Dien_giai, @Dien_giai0, @Nh_dk, @Nh_dk,
	@Tk_du, @Tk,
	@Ma_vv, @Ma_nt,
	@Ps_co, @Ps_no, @Ps_co_nt, @Ps_no_nt)
	------------------------
	--Post tÃ i khoáº£n káº¿t chuyá»ƒn tiáº¿p theo
	SET @NoTk = @NoTk + 1
	END --Post theo tÃ i khoáº£n
	------------------------
	--Post tiáº¿p bÃºt toÃ¡n sau
	SET @NoBt = @NoBt + 1
	--XoÃ¡ cÃ¡c sá»‘ liá»‡u táº¡m
	DELETE FROM #PsTmp1
	DELETE FROM #dmcltgTmp1
	END --Posting
	----#BRW#
	--SELECT * FROM #Ct00Tmp
	INSERT INTO ct00 (
	stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,
	ma_ct,
	dien_giai, dien_giai0, nh_dk, nh_dkc,
	tk, tk_du,
	ma_vv, ma_nt,
	ps_no, ps_co, ps_no_nt, ps_co_nt,
	date, time, [user_id], date0, time0, [user_id0])
	SELECT
	stt_rec, stt_rec0, ngay_ct, ngay_lct, so_ct,
	'PK3',
	dien_giai, dien_giai0, nh_dk, nh_dkc,
	tk, tk_du,
	ma_vv, ma_nt,
	ps_no, ps_co, ps_no_nt, ps_co_nt,
	@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #Ct00Tmp
	--#BRW#
	--SELECT * FROM Ct00 WHERE stt_rec IN (SELECT stt_rec FROM #Ct00Tmp)
END







--============== Delete ========================







 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];30 --Check posted entries
	@Year AS udt_nam,
	@Period AS INT
AS
BEGIN
	print '-----[GLCTCLTG2];30-----'
	--SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	--SELECT CAST(0 AS NUMERIC(5)) AS stt, stt_rec01 stt_rec
	--INTO #Tmp
	--FROM dmcltg
	--WHERE 1=0
	--DECLARE @Period INT, @cmd NVARCHAR(400)
	--SET @Period = @Period1
	--WHILE @Period <= @Period2
	--BEGIN
	--SET @cmd = N'INSERT INTO #Tmp(stt_rec) ' +
	--N' SELECT stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') +
	--N' FROM #dmcltgTmp WHERE nam = ' + LTRIM(STR(@Year)) +
	--' AND RTRIM(stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0') + ') != '''''
	--EXEC sp_ExecuteSql @cmd
	--SET @Period = @Period + 1
	--END
	--IF EXISTS(SELECT 1 FROM ct00 WHERE stt_rec IN (SELECT stt_rec FROM #Tmp))
	--SELECT 1 EXIST
	--ELSE
	--SELECT 0 EXIST
END




 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];40
	@Year AS udt_nam,
	@Period INT,
	@Ngay_ct2 udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT stt, stt_rec as stt_pb, (select udt_stt_rec0 from udt) as stt_rec0, ten_bt, tk, tien_nt, tien, ma_dvcs, tien_nt as tonghs, 
		CASE WHEN @Period = 1 THEN stt_rec01
			WHEN @Period = 2 THEN stt_rec02
			WHEN @Period = 3 THEN stt_rec03
			WHEN @Period = 4 THEN stt_rec04
			WHEN @Period = 5 THEN stt_rec05
			WHEN @Period = 6 THEN stt_rec06
			WHEN @Period = 7 THEN stt_rec07
			WHEN @Period = 8 THEN stt_rec08
			WHEN @Period = 9 THEN stt_rec09
			WHEN @Period = 10 THEN stt_rec10
			WHEN @Period = 11 THEN stt_rec11
			WHEN @Period = 12 THEN stt_rec12
			ELSE stt_rec01 END as stt_rec,
		CASE WHEN @Period = 1 THEN so_ct01
			WHEN @Period = 2 THEN so_ct02
			WHEN @Period = 3 THEN so_ct03
			WHEN @Period = 4 THEN so_ct04
			WHEN @Period = 5 THEN so_ct05
			WHEN @Period = 6 THEN so_ct06
			WHEN @Period = 7 THEN so_ct07
			WHEN @Period = 8 THEN so_ct08
			WHEN @Period = 9 THEN so_ct09
			WHEN @Period = 10 THEN so_ct10
			WHEN @Period = 11 THEN so_ct11
			WHEN @Period = 12 THEN so_ct12
			ELSE so_ct01 END as so_ct
	INTO #phTmp1
	FROM #dmcltgTmp WHERE tien != 0
	IF @@ROWCOUNT = 0
		RETURN
		
	SELECT p.stt_rec as stt_pb, p.tien, p.tien_nt,
		tk, ma_vv, ma_bpht, ma_phi,
		CASE WHEN @Period = 1 THEN heso01
			WHEN @Period = 2 THEN heso02
			WHEN @Period = 3 THEN heso03
			WHEN @Period = 4 THEN heso04
			WHEN @Period = 5 THEN heso05
			WHEN @Period = 6 THEN heso06
			WHEN @Period = 7 THEN heso07
			WHEN @Period = 8 THEN heso08
			WHEN @Period = 9 THEN heso09
			WHEN @Period = 10 THEN heso10
			WHEN @Period = 11 THEN heso11
			WHEN @Period = 12 THEN heso12
			ELSE heso01 END as hehs
	INTO #CtTmp1
	FROM #dmcltg1Tmp c JOIN #dmcltgTmp p ON c.stt_rec = p.stt_pb
	
	DECLARE @Stt INT
	SET @Stt = 0
	UPDATE #phTmp1 SET @Stt = @Stt + 1, stt = @Stt, stt_rec0 = replace(STR(@Stt + 1, 3), ' ', '0')
	DECLARE @Ma_nt0 VARCHAR(50)
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec, @Stt_pb CHAR(11)
	DECLARE @Field_Stt_rec VARCHAR(50)
	DECLARE @Count INT
	DECLARE @Pb_vv_yn CHAR(1)
	DECLARE @Date AS udt_ngay_ct,@Time AS udt_time,@User_id udt_user_id
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0')
	
	SELECT @Count = MAX(stt) FROM #phTmp1
	SET @Stt = 1
	WHILE @Stt <= @Count
	BEGIN
		SELECT
			@Stt_pb = stt_rec,
			@Stt_rec = hehs
		FROM #phTmp1
		IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
		BEGIN
			EXEC [dbo].[GLCTCLTG2];11 @Year, @Period, @Stt_rec OUT
			SET @CmdUpdate = N'UPDATE dmcltg SET ' +
				@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
				' WHERE stt_rec = ''' + @Stt_pb + ''''
		END
	END
	
	;WITH CTE
	AS
	(
		SELECT stt_pb, 
			SUM(hehs) as tonghs
		FROM #ctTmp1
		GROUP BY so_ct
	)
	UPDATE #phTmp1 SET tonghs = c.tonghs
	FROM #phTmp1 p JOIN CTE c ON p.stt_pb = c.stt_pb
	
	UPDATE #ctTmp1 SET tien = p.tien * (CASE WHEN p.tonghs = 0 THEN 0 ELSE c.hehs END)
	FROM #ctTmp1 c JOIN #phTmp1 p ON c.stt_pb = p.stt_pb
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, 
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		c.tk, p.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt) + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, c.tien, 0, 0,
		c.ma_vv, c.ma_bpht, c.ma_phi,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb

	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, 
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		p.tk, c.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt) + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, 0, 0, c.tien, 
		c.ma_vv, c.ma_bpht, c.ma_phi,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb
		
END





 
  

GO
 CREATE PROCEDURE [dbo].[GLCTCLTG2];41
	@Year AS udt_nam,
	@Period INT,
	@Ngay_ct2 udt_ngay_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT stt, stt_rec as stt_pb, (select udt_stt_rec0 from udt) as stt_rec0, ten_bt, tk, tien_nt, tien, ma_dvcs, tien_nt as tonghs, 
		CASE WHEN @Period = 1 THEN stt_rec01
			WHEN @Period = 2 THEN stt_rec02
			WHEN @Period = 3 THEN stt_rec03
			WHEN @Period = 4 THEN stt_rec04
			WHEN @Period = 5 THEN stt_rec05
			WHEN @Period = 6 THEN stt_rec06
			WHEN @Period = 7 THEN stt_rec07
			WHEN @Period = 8 THEN stt_rec08
			WHEN @Period = 9 THEN stt_rec09
			WHEN @Period = 10 THEN stt_rec10
			WHEN @Period = 11 THEN stt_rec11
			WHEN @Period = 12 THEN stt_rec12
			ELSE stt_rec01 END as stt_rec,
		CASE WHEN @Period = 1 THEN so_ct01
			WHEN @Period = 2 THEN so_ct02
			WHEN @Period = 3 THEN so_ct03
			WHEN @Period = 4 THEN so_ct04
			WHEN @Period = 5 THEN so_ct05
			WHEN @Period = 6 THEN so_ct06
			WHEN @Period = 7 THEN so_ct07
			WHEN @Period = 8 THEN so_ct08
			WHEN @Period = 9 THEN so_ct09
			WHEN @Period = 10 THEN so_ct10
			WHEN @Period = 11 THEN so_ct11
			WHEN @Period = 12 THEN so_ct12
			ELSE so_ct01 END as so_ct
	INTO #phTmp1
	FROM #dmcltgTmp WHERE tien != 0
	IF @@ROWCOUNT = 0
		RETURN
		
	SELECT p.stt_rec as stt_pb, p.tien, p.tien_nt,
		tk, ma_vv, ma_bpht, ma_phi,
		CASE WHEN @Period = 1 THEN heso01
			WHEN @Period = 2 THEN heso02
			WHEN @Period = 3 THEN heso03
			WHEN @Period = 4 THEN heso04
			WHEN @Period = 5 THEN heso05
			WHEN @Period = 6 THEN heso06
			WHEN @Period = 7 THEN heso07
			WHEN @Period = 8 THEN heso08
			WHEN @Period = 9 THEN heso09
			WHEN @Period = 10 THEN heso10
			WHEN @Period = 11 THEN heso11
			WHEN @Period = 12 THEN heso12
			ELSE heso01 END as hehs
	INTO #CtTmp1
	FROM #dmcltg1Tmp c JOIN #dmcltgTmp p ON c.stt_rec = p.stt_pb
	
	DECLARE @Stt INT
	SET @Stt = 0
	UPDATE #phTmp1 SET @Stt = @Stt + 1, stt = @Stt, stt_rec0 = replace(STR(@Stt + 1, 3), ' ', '0')
	DECLARE @Ma_nt0 udt_para_ma_dm
	SELECT TOP 1 @Ma_nt0 = Value 
		FROM options 
		WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt0 IS NULL SET @Ma_nt0 = 'VND'
	
	DECLARE @CmdUpdate NVARCHAR(4000)
	DECLARE @Stt_rec udt_stt_rec, @Stt_pb CHAR(11)
	DECLARE @Field_Stt_rec VARCHAR(50)
	DECLARE @Count INT
	DECLARE @Pb_vv_yn CHAR(1)
	DECLARE @Date AS udt_ngay_ct,@Time AS udt_time,@User_id udt_user_id
	SET @Date = CONVERT(SMALLDATETIME, CONVERT(CHAR(10), GETDATE(), 112), 103)
	SET @Time = CONVERT(CHAR(8), GETDATE(), 108)
	SET @User_id = 1
	SET @Field_Stt_rec = 'stt_rec' +  REPLACE(STR(@Period, 2), ' ', '0')
	SELECT *
	INTO #Ct00Tmp
	FROM ct00
	WHERE 1= 0
	
	SELECT @Count = MAX(stt) FROM #phTmp1
	SET @Stt = 1
	WHILE @Stt <= @Count
	BEGIN
		SELECT
			@Stt_pb = stt_rec,
			@Stt_rec = stt_rec
		FROM #phTmp1
		IF @Stt_rec IS NULL OR RTRIM(@Stt_rec) = ''
		BEGIN
			EXEC [dbo].[GLCTCLTG2];11 @Year, @Period, @Stt_rec OUT
			SET @CmdUpdate = N'UPDATE dmcltg SET ' +
				@Field_Stt_rec + ' = ''' + @Stt_rec + '''' +
				' WHERE stt_rec = ''' + @Stt_pb + ''''
		END
	END
	
	
	UPDATE #ctTmp1 SET tien = p.tien * (CASE WHEN p.tonghs = 0 THEN 0 ELSE c.hehs END)
	FROM #ctTmp1 c JOIN #phTmp1 p ON c.stt_pb = p.stt_pb
	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, 
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		c.tk, p.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt) + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, c.tien, 0, 0,
		c.ma_vv, c.ma_bpht, c.ma_phi,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb

	INSERT INTO CT00(stt_rec, stt_rec0, ngay_ct, ngay_lct, ma_ct, so_ct,
		tk, tk_du, nh_dk, nh_dkc, ma_nt, ty_gia, 
		dien_giai, dien_giai0,
		ps_no_nt, ps_no, ps_co_nt, ps_co,
		ma_vv, ma_bpht, ma_phi, 
		date, time, [user_id], date0, time0, [user_id0])
	SELECT p.stt_rec, p.stt_rec0, @Ngay_ct2, @Ngay_ct2, 'PK4', p.so_ct,
		p.tk, c.tk, p.stt_rec0, p.stt_rec0, @Ma_nt0, 1,
		p.ten_bt, RTRIM(p.ten_bt) + ' ' + RTRIM(p.tk) + ' -> ' + RTRIM(c.tk),
		0, 0, 0, c.tien, 
		c.ma_vv, c.ma_bpht, c.ma_phi,
		@Date, @Time, @User_id, @Date, @Time, @User_id
	FROM #phTmp1 p JOIN #ctTmp1 c ON p.stt_pb = c.stt_pb
		
END


