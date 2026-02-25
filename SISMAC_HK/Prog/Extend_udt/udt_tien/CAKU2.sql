IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CAKU2' AND type = 'P')
 DROP PROCEDURE [CAKU2]

GO
 CREATE PROCEDURE [dbo].[CAKU2]
(
	@ma_dvcs udt_para_ma_dm,
	@ngay_ct1	udt_ngay_ct,
	@ngay_ct2	udt_ngay_ct,
	@ngay_ct3	udt_ngay_ct,
	@ngay_ct4	udt_ngay_ct,
	@ma_ku udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_vv udt_para_ma_dm,
	@ma_hd udt_para_ma_dm,
	@m_lan		varchar(50),
	@mau_bc		int
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN
	Declare @tonglai_nt as udt_tien_nt, @tonglaith_nt as udt_tien_nt, @tonglaiqh_nt as udt_tien_nt,
			@tonglait as udt_tien, @tonglaith as udt_tien, @tonglaiqh as udt_tien
	
	Declare @key as nvarchar(max), @keyku as nvarchar(max), 
			@keykuCK as nvarchar(max), @keykuLK as nvarchar(max)
			
	Declare @tinh_tra as int
	
	Declare @ngay_dau_nam as udt_ngay_ct,@ngay_ky1 as udt_ngay_ct

	Declare @cmd as nvarchar(max)
	
	Select @tonglai_nt = 0, @tonglaith_nt = 0, @tonglaiqh_nt = 0, 
		   @tonglait = 0, @tonglaith = 0, @tonglaiqh = 0
		   
		   

	Set @key = ' IsNull(ma_ku, '''') <> '''' '
	Set @keyku = ' IsNull(ma_ku, '''') <> '''' '
	Set @keykuCK = ' 1=1 '
	Set @keykuLK = ' 1=1 '
	
	--Gen key
	if ltrim(rtrim(@ma_ku)) <> ''
	Begin
		Set @key = @key + ' and ma_ku like ''' + @ma_ku + '%'''
	End 
	
	if ltrim(rtrim(@ma_vv)) <> ''
	Begin
		Set @key = @key + ' and ma_vv like ''' + @ma_vv + '%'''
	End 
	
	if ltrim(rtrim(@ma_hd)) <> ''
	Begin
		Set @key = @key + ' and ma_hd like ''' + @ma_hd + '%'''
	End 
	
	Select 0 as a Into #Listma_ku
	Set @cmd = 'SELECT ma_ku Into #Listma_kuTmp 
				FROM dmku 
				WHERE ' + @key + ' AND (ngay_ku1 between ''' + Convert(varchar, @ngay_ct3, 112) + ''' and ''' + Convert(varchar, @ngay_ct4, 112) + ''')
				;Exec CopyColumnFromTable ''#Listma_kuTmp'', ''#Listma_ku'' '
	Exec sp_Executesql @cmd
	
	Set @keyku = @keyku + ' and ma_ku IN (SELECT ma_ku FROM #Listma_ku)'
	Set @Key = @Key + ' and ma_ku IN (SELECT ma_ku FROM #Listma_ku)'
	
	if ltrim(rtrim(@tk)) <> ''
	Begin
		Set @key = @key + ' and tk like ''' + @tk + '%'''
	End 

	Set @key = @key + ' and ma_dvcs like ''' + @ma_dvcs + '%'''
	
	Set @tinh_tra = 0
	
	Select @ngay_dau_nam = dbo.getstartdate (@ngay_ct1)
	Select @ngay_ky1 = ngay_ky1 From dmstt
	
	Set @cmd = ''
	
	--Lay so lieu phat sinh tu ngay_ct1 --> ngay_ct2
	Select 0 as a Into #ct00Tmp
	
	
	Set @cmd = 'SELECT ma_dvcs, ma_ku, ngay_ct,
						SUM(ISNULL(ps_no,0))AS ps_no,	SUM(ISNULL(ps_no_nt,0))AS ps_no_nt,
						SUM(ISNULL(ps_co,0))AS ps_co,	SUM(ISNULL(ps_co_nt,0))AS ps_co_nt
				Into #ct00Tmp1
				FROM CT00 
				WHERE ' + @key + 'AND (ngay_ct between ''' + Convert(varchar, @ngay_ct1, 112) + ''' and ''' + Convert(varchar, @ngay_ct2, 112) + ''')
				GROUP BY ma_dvcs, ma_ku, ngay_ct;
				Exec CopyColumnFromTable ''#ct00Tmp1'', ''#ct00Tmp'' '
	Exec sp_executesql @cmd
	
	
	--Lay so du dau ky
	SELECT ma_ku, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dktmp
	FROM cdKU11 
	WHERE 1 = 0
	
	EXEC [dbo].GetSDKU 0, @ngay_ct1, @key, 'INSERT INTO #dktmp(ma_ku, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

	SELECT ma_ku,
		SUM(ISNULL(du_no00,0)) as du_no00, 
		SUM(ISNULL(du_co00,0)) AS du_co00,
		SUM(ISNULL(du_no_nt00,0)) as du_no_nt00, 
		SUM(ISNULL(du_co_nt00,0)) AS du_co_nt00
		into #dk
	FROM #dktmp
	Group by ma_ku
	
	Update #dk Set du_no00 = du_no00 - du_co00,
				   du_no_nt00 = du_no_nt00 - du_co_nt00
				   
	UPDATE #dk
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
	
	;WITH CTE
	AS
	(
	SELECT ngay_ct, ma_ku FROM #ct00Tmp
	UNION
	SELECT CASE WHEN @Ngay_ct1 < b.ngay_ku1 THEN b.ngay_ku1 ELSE @ngay_ct1 END, a.ma_ku FROM #dk a JOIN Dmku b ON a.ma_ku = b.ma_ku
	)
	SELECT b.ngay_ct, a.* INTO #Dmkups FROM dmku a LEFT JOIN (
		SELECT DISTINCT ngay_ct, ma_ku FROM CTE
	) b ON a.ma_ku = b.ma_ku
	
	
	--Lay danh sach khe uoc tu m.ngay_ct3 --> m.ngay_ct4
	Select 0 as a Into #List_ku
	Set @cmd = 'SELECT * Into #List_ku1 FROM #Dmkups a
				WHERE ' + @keyku + ' AND (ma_ku in (SELECT distinct ma_ku FROM #ct00Tmp) or 
					  ma_ku in (SELECT ma_ku FROM #dk));
					  Exec CopyColumnFromTable ''#List_ku1'', ''#List_ku'' '
	Exec sp_executesql @cmd		
	

	SELECT ma_ku, ngay_ku1, ngay_ku2, tien_nt0, tien0, so_ku, 
			IsNull((Select udt_ngay_ct From udt Where 1=0), null) as ngay1,
			IsNull((Select udt_ngay_ct From udt Where 1=0), null) as ngay2,
			0 as ngay_tong, 0 as ngay_th, 0 as ngay_qh, 
			lai_suat1, lai_suat2, 0 as fsort,
			(Select udt_tien From udt ) as datra,
			(Select udt_tien_nt From udt ) as datra_nt,
			(Select udt_tien From udt ) as sodu,
			(Select udt_tien_nt From udt ) as sodu_nt,
			(Select udt_tien From udt ) as laitong,
			(Select udt_tien_nt From udt ) as laitong_nt,
			(Select udt_tien From udt ) as laith,
			(Select udt_tien_nt From udt ) as laith_nt,
			(Select udt_tien From udt ) as laiqh,
			(Select udt_tien_nt From udt ) as laiqh_nt
	Into #ketqua1
	FROM #list_ku 
	
	--Scan #list_ku
	Declare @i as int, @rowcount_list_ku as int

	Select identity(int,1,1) as id, * Into #list_ku_stt From #list_ku
	Set @i = 1
	Select @rowcount_list_ku = count(id) From #list_ku_stt
	
	Declare @__ngay_ct1 as udt_ngay_ct,@ngay_ku1 as udt_ngay_ct,@ngay_ku2 as udt_ngay_ct,
			@__ngay_dh as udt_ngay_ct,@ngayTmp as udt_ngay_ct,
			@_ngay1 as udt_ngay_ct,@_ngay2 as udt_ngay_ct,
			@Ngay_ct udt_ngay_ct
	Declare @__du as udt_tien, @__du_nt as udt_tien_nt,
			@__datra as udt_tien, @__datra_nt as udt_tien_nt, @_lan as int,
			@lai_suat1 as udt_lai_suat, @lai_suat2 as udt_lai_suat, 
			@tien_nt0 as udt_tien_nt, @tien0 as udt_tien
	Declare @ma_ku_list_ku as udt_para_ma_dm,@so_ku as udt_para_ma_dm
	Declare @_ngay_th as int, @_ngay_qh as int, @_ngay_tong as int

	Select @_ngay_th = 0, @_ngay_qh = 0, @_ngay_tong = 0, @lai_suat1 = 0, @lai_suat2 = 0,
		   @tien_nt0 = 0, @tien0 = 0

	Select @ma_ku_list_ku = '', @so_ku = ''
	
	
	While @i <= @rowcount_list_ku
	Begin
		Select @ngay_ku1 = ngay_ku1, @ngay_ku2 = ngay_ku2, @tinh_tra = tinh_tra, @ma_ku_list_ku = ma_ku,
			   @lai_suat1 = lai_suat1, @lai_suat2 = lai_suat2, @tien_nt0 = tien_nt0, @tien0 = tien0,
			   @so_ku = so_ku,
			   @Ngay_ct = ngay_ct
		From #list_ku_stt Where id = @i
		
		Set @ngayTmp = Case When @ngay_ct1 < @ngay_ku1 Then @ngay_ku1 Else @ngay_ct1 End
		Set @__ngay_ct1 = @Ngay_ct --Case When @ngayTmp < @ngay_ky1 Then @ngay_ky1 Else @ngayTmp End
		Set @_ngay1 = @__ngay_ct1
		Set @_ngay2 = @ngay_ct2
		Select @__du = 0, @__du_nt = 0, @__datra = 0, @__datra_nt = 0, @_lan = 0
		
		Select @_ngay2 = ngay_ct  -- - 1
		From #list_ku_stt Where id = @i + 1 AND ma_ku = @ma_ku_list_ku
	
 
		--Lay cac phat sinh (Phieu Chi)
		SELECT identity(int,1,1) as id, * INTO #ku_tmp FROM #ct00Tmp 
		WHERE ma_ku like ltrim(rtrim(@ma_ku_list_ku)) AND (ps_no + ps_no_nt <> 0) 			
		ORDER BY ngay_ct
			
		if Exists(Select 1 From #ku_tmp) --Tinh cho moi Phieu Chi
		Begin
			-- Ngay dao han tinh cho 1 khe uoc			
			IF @ngay_ct2 <= @ngay_ku2
				Set @__ngay_dh = @ngay_ct2
			ELSE
				Set @__ngay_dh = @ngay_ku2
				
			Declare @i_ku_tmp as int, @rowcount_ku_tmp as int
			Set @i_ku_tmp = 1
			Select @rowcount_ku_tmp = Count(id) From #ku_tmp
			Select @rowcount_ku_tmp = 0
			
			While @i_ku_tmp <= @rowcount_ku_tmp
			Begin
				Select @_ngay2 = ngay_ct From #ku_tmp Where id = @i_ku_tmp
				Exec [dbo].[CAKU2];5 @ngay_ku1, @ngay_ku2, @_ngay1, @_ngay2, @_ngay_th OUTPUT, @_ngay_qh OUTPUT, @tinh_tra
				Set @_ngay_tong = @_ngay_th + @_ngay_qh
				Exec [dbo].[CAKU2];15 @ma_ku_list_ku, @_lan, @_ngay1, @_ngay2, @_ngay_th, @_ngay_qh, @tinh_tra, @lai_suat1, @lai_suat2, @ngay_ku1, @ngay_ku2, @tien_nt0, @tien0, @so_ku, @_ngay_tong, @__du_nt OUTPUT, @__du OUTPUT
				
				Set @_ngay1= Dateadd(day, Case When @tinh_tra = 1 then 1 else 0 end, @_ngay2) 
				Set @_lan = @_lan + 1
				
				Set @i_ku_tmp = @i_ku_tmp + 1 
			End--End while #ku_tmp
			
			--Neu ngay chi sau cung ma van nho hon m.ngay_ct2
			IF @_ngay2 < @ngay_ct2
			Begin
				Set @_ngay2 = @ngay_ct2
				Select @_ngay_th = 0, @_ngay_qh = 0
				Exec [dbo].[CAKU2];5 @ngay_ku1, @ngay_ku2, @_ngay1, @_ngay2, @_ngay_th OUTPUT, @_ngay_qh OUTPUT, @tinh_tra
				Set @_ngay_tong = @_ngay_th + @_ngay_qh
				Exec [dbo].[CAKU2];15 @ma_ku_list_ku, @_lan, @_ngay1, @_ngay2, @_ngay_th, @_ngay_qh, @tinh_tra, @lai_suat1, @lai_suat2, @ngay_ku1, @ngay_ku2, @tien_nt0, @tien0, @so_ku, @_ngay_tong, @__du_nt OUTPUT, @__du OUTPUT
			End 		
			--Drop Table #ku_tmp
		End --Exists(Select 1 From #ku_tmp)
		-- Neu chua co phieu chi nao	
		ELSE
		Begin
			Select @_ngay_th = 0, @_ngay_qh = 0
			--Set @_ngay1 = Case When @ngay_ct1 > @ngay_ku1 Then @ngay_ct1 else @ngay_ku1 end
			--Set @_ngay2 = @ngay_ct2				
			Exec [dbo].[CAKU2];5 @ngay_ku1, @ngay_ku2, @_ngay1, @_ngay2, @_ngay_th OUTPUT, @_ngay_qh OUTPUT, @tinh_tra
			Set @_ngay_tong = @_ngay_th + @_ngay_qh
			Exec [dbo].[CAKU2];15 @ma_ku_list_ku, @_lan, @_ngay1, @_ngay2, @_ngay_th, @_ngay_qh, @tinh_tra, @lai_suat1, @lai_suat2, @ngay_ku1, @ngay_ku2, @tien_nt0, @tien0, @so_ku, @_ngay_tong, @__du_nt OUTPUT, @__du OUTPUT
		End
		Drop Table #ku_tmp
		Set @i = @i + 1
	End --End while #list_ku_stt
	


	SELECT a.*, b.ma_hd, b.ma_vv, b.ten_ku, b.ten_ku2, 
			(Select udt_ten_dien_giai From udt ) as ten_hd,
			(Select udt_ten_dien_giai From udt ) as ten_hd2,
			(Select udt_ten_dien_giai From udt ) as ten_vv,
			(Select udt_ten_dien_giai From udt ) as ten_vv2,
			Case When @m_lan = 'V' Then N'Khế ước số: ' Else N'Loan contract no.: ' End + ltrim(rtrim(b.so_ku)) + 
			Case When @m_lan = 'V' Then N', ngày vay: ' Else ', loan date: ' End + Convert(varchar, b.ngay_ku1, 105) + 
			Case When @m_lan = 'V' Then N', ngày đáo hạn: ' Else ', due date: ' End + Convert(varchar, b.ngay_ku2, 105) +  
			Case When @mau_bc = 1 Then 
									Case When @m_lan = 'V' Then N', Tiền vay: ' Else N', loan amount: ' End 
								  Else 
									Case When @m_lan = 'V' Then N', tiền vay nt: ' Else N', loan amount: ' End
								  End + '{0}' as khe_uoc,
			--mã lỗi 130349928
			--Case When @mau_bc = 1 Then Cast(b.tien0 as varchar) Else Cast(b.tien_nt0 as varchar) End as khe_uoc,
			--Case When @mau_bc = 1 Then replace(replace(convert(varchar,cast(b.tien0 as money),1),'.00', ''),',','.') Else replace(replace(replace(convert(varchar,cast(b.tien_nt0 as money),1),'.', '*'),',','.'),'*',',') End as khe_uoc,
			Case When @mau_bc = 1 Then b.tien0 Else b.tien_nt0 End as tien_khe_uoc,
			a.ma_ku as ma_ku1
	Into #ketqua
	FROM #ketqua1 a inner join dmku b ON a.ma_ku= b.ma_ku
	Order by ma_ku1, ma_hd, ma_vv, fsort, ngay1
		
	Update #ketqua Set ten_hd = b.dien_giai, ten_hd2 = b.dien_giai2
	From #ketqua inner join dmhd b on #ketqua.ma_hd = b.ma_hd
	
	Update #ketqua Set ten_vv = b.ten_vv, ten_vv2 = b.ten_vv2
	From #ketqua inner join dmvv b on #ketqua.ma_vv = b.ma_vv	
	
	
	--Group theo ma_hd + ma_vv
	Select ma_ku, ma_hd, ma_vv, Max(ten_hd) as ten_hd, Max(ten_hd2) as ten_hd2, Max(ten_vv) as ten_vv,
		   Max(ten_vv2) as ten_vv2, Max(khe_uoc) as khe_uoc, '1' as fsort, Max(ma_ku1) as ma_ku1
	Into #ketqua2
	From #ketqua
	Group By ma_ku, ma_hd, ma_vv		
	
	Update #ketqua2 Set khe_uoc = Case When ltrim(rtrim(IsNull(ma_hd, ''))) = '' Then '' 
																				 Else ltrim(rtrim(ma_hd)) + ': ' + Case When @m_lan = 'V' Then ltrim(rtrim(ten_hd)) Else ltrim(rtrim(ten_hd2)) End 
																				 End + 
								  Case When ltrim(rtrim(IsNull(ma_hd, ''))) <> '' and ltrim(rtrim(IsNull(ma_vv, ''))) <> '' Then ';' Else '' End + 
								  Case When ltrim(rtrim(IsNull(ma_vv, ''))) = '' Then ''
																				 Else ltrim(rtrim(ma_vv)) + ': ' + Case When @m_lan = 'V' Then ltrim(rtrim(ten_vv)) Else ltrim(rtrim(ten_vv2)) End 
																				 End
	
	Insert Into #ketqua (ma_ku, ma_hd, ma_vv, ten_hd, ten_hd2, ten_vv, ten_vv2, khe_uoc, fsort, ma_ku1, ngay_tong, ngay_th, ngay_qh)
	Select ma_ku, ma_hd, ma_vv, ten_hd, ten_hd2, ten_vv, ten_vv2, khe_uoc, fsort, ma_ku1, 0, 0, 0 
	From #ketqua2

	;WITH CTE(stt, ma_ku, tien0, tien_nt0)
	AS
	(
		Select ROW_NUMBER() OVER(PARTITION BY ma_ku1 ORDER BY ma_ku1, ma_hd, ma_vv, fsort, ngay1) stt,
			ma_ku, tien0, tien_nt0 From #ketqua
		--Where ma_ku <> ''
	)
	Update #ketqua Set tien0 = b.tien0, tien_nt0 = b.tien_nt0
	From #ketqua inner join CTE b on #ketqua.ma_ku = b.ma_ku
	WHERE b.stt = 1
	
	Update #ketqua Set ma_ku = ' ', khe_uoc = ' ' 
	Where fsort = 2
	
	
	;WITH CTE
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY ma_ku, fsort ORDER BY ma_ku, fsort) as stt_del, * FROM #ketqua
	)
	DELETE CTE WHERE fsort = 0 AND stt_del > 1
	
	Update #ketqua Set ma_ku = ' '
	Where fsort = 1

	
	Select * From #ketqua
	order by ma_ku1, ma_hd, ma_vv, fsort ,ngay1 
END


 
GO
 CREATE PROCEDURE [dbo].[CAKU2];5--CalNgayVay
(
	@dNgay_ku1 as udt_ngay_ct,
	@dNgay_ku2 as udt_ngay_ct,
	@dNgay_ct1 as udt_ngay_ct,
	@dNgay_ct2 as udt_ngay_ct,
	@nNgay_th as int OUTPUT,
	@nNgay_qh as int OUTPUT,
	@tinh_tra as int
)
AS
Begin
	print '=====[dbo].[CAKU2];5--CalNgayVay====='
	Declare @nRow as int
		   
	Set @nRow = 4
	Select IsNull((Select udt_ngay_ct From udt Where 1=0), '') as col1,
		   Cast('' as varchar(50)) as col2,
		   Cast(0 as int) as col3
	Into #arrTmp
	
	Truncate Table #arrTmp
	
	Insert Into #arrTmp(col1, col2, col3) Values(@dNgay_ku1, 'K1', 0)
	Insert Into #arrTmp(col1, col2, col3) Values(@dNgay_ku2, 'K2', 0)
	Insert Into #arrTmp(col1, col2, col3) Values(@dNgay_ct1, 'D1', 0)
	Insert Into #arrTmp(col1, col2, col3) Values(@dNgay_ct2, 'D2', 0)

	Select identity(int,1,1) as id, * Into #arr From #arrTmp
	Order by col1
	
	Declare @_last as udt_ngay_ct
	Declare @flag as int, @i as int, @valueTmp as int
	
	Set @i = 1
	Set @valueTmp = 0
	Set @flag = 0
	Set @nNgay_th = 0
	Set @nNgay_qh = 0
	
	While @i<= @nRow
	Begin
		Update #arr Set col3 = 0 Where id = @i
		If IsNull(@_last, '') <> ''
		Begin
			Select @valueTmp = datediff(day, @_last, col1) From #arr Where id = @i
			Update #arr Set col3 = @valueTmp Where id = @i
			Select @_last = col1 From #arr Where id = @i
		End
		
		If Exists(Select 1 From #arr Where id = @i and col2 = 'K1')
		Begin
			Select @_last = col1 From #arr Where id = @i
		End
		
		Set @i = @i + 1
	End
	
	Declare @isqh as int
	
	Set @isqh = 0
	Set @flag = 0
	Set @i = 1
	
	While @i <= @nRow
	Begin
		if @flag = 1
		Begin
			if @isqh = 0
			Begin
				Select @nNgay_th = @nNgay_th + col3 From #arr Where id = @i
			End
			else
			Begin
				Select @nNgay_qh = @nNgay_qh + col3 From #arr Where id = @i
			End
		End
		
		if exists(Select 1 From #arr Where id = @i and col2 = 'D2')
		Begin
			break
		End
		
		if exists(Select 1 From #arr Where id = @i and col2 = 'D1')
		Begin
			Set @flag = 1
		End

		if exists(Select 1 From #arr Where id = @i and col2 = 'K2')
		Begin
			Set @isqh = 1
		End

		Set @i = @i + 1
	End
	

	if @nNgay_qh > 0 Or @dNgay_ku2 = @dNgay_ct2
	Begin
		Set @nNgay_qh = @nNgay_qh + Case When @tinh_tra = 1 Then 1 Else 0 End
	End
	else
	Begin
		Set @nNgay_th = @nNgay_th +  Case When @tinh_tra = 1 Then 1 Else 0 End
	End
	
End













--Lay so du dau ky cua cac khe uoc









 
GO
 CREATE PROCEDURE [dbo].[CAKU2];10 --Du_Dau_Ku
(
	@pkey		nvarchar(max),
	@pdu		udt_tien OUTPUT,
	@pdu_nt	udt_tien_nt OUTPUT,
	@plan		int,
	@_ngay1		udt_ngay_ct,
	@_ngay2		udt_ngay_ct,
	@tinh_tra	int, 
	@__datra	udt_tien OUTPUT,
	@__datra_nt	udt_tien_nt OUTPUT
)
AS
Begin
	print '=====[dbo].[CAKU2];10 --Du_Dau_Ku====='
	Declare @_ps_no as udt_tien, @_ps_no_nt as udt_tien_nt, 
			@_ps_co as udt_tien, @_ps_co_nt as udt_tien_nt
	Declare @_ngay1Tmp as udt_ngay_ct,@_ngay2Tmp as udt_ngay_ct
	Declare @cmd as nvarchar(max)
	
	Select @_ps_no = 0, @_ps_no_nt = 0, @_ps_co = 0, @_ps_co_nt = 0
	Set @_ngay1Tmp = dateadd(day, Case When @plan <> 0 and @tinh_tra = 1 Then -1 Else 0 End, @_ngay1)
	Set @_ngay2Tmp = dateadd(day, -1, @_ngay2) 
	Set @cmd = ''
	
	Select 0 as a Into #ct00Tmp_Sum
	Set @cmd = 'Select Sum(ps_no) as ps_no, Sum(ps_no_nt) as ps_no_nt,
					   Sum(ps_co) as ps_co, Sum(ps_co_nt) as ps_co_nt
				Into #ct00Tmp1
				From #ct00Tmp
				Where ' + @pkey + ' and (ngay_ct between ''' + Convert(varchar, @_ngay1Tmp, 112) + ''' and ''' + Convert(varchar, @_ngay2Tmp, 112) + ''');
				Exec CopyColumnFromTable ''#ct00Tmp1'', ''#ct00Tmp_Sum'' '
	Exec sp_executesql @cmd
	
	Select Top 1 @_ps_no = IsNull(ps_no, 0), @_ps_no_nt =  IsNull(ps_no_nt, 0),
				 @_ps_co = IsNull(ps_co, 0), @_ps_co_nt =  IsNull(ps_co_nt, 0)
	From #ct00Tmp_Sum
	
	
	--Tinh lan dau
	if @plan = 0
	Begin
		Declare @_du_no00 as udt_tien, @_du_no_nt00 as udt_tien_nt, 
				@_du_co00 as udt_tien, @_du_co_nt00 as udt_tien_nt
						
		Select @_du_no00 = 0, @_du_no_nt00 = 0, @_du_co00 = 0, @_du_co_nt00 = 0
		
		Select 0 as a Into #dk_sum
		Set @cmd = 'Select Sum(du_no00) as du_no00, Sum(du_no_nt00) as du_no_nt00, 
						   Sum(du_co00) as du_co00, Sum(du_co_nt00) as du_co_nt00
					Into #dk_sum1
					From #dk
					Where ' + @pkey + ';
					Exec CopyColumnFromTable ''#dk_sum1'', ''#dk_sum'' '
		Exec sp_executesql @cmd
		
		Select TOP 1 @_du_no00 = IsNull(du_no00, 0), @_du_no_nt00 = IsNull(du_no_nt00, 0), 
			   @_du_co00 = IsNull(du_co00, 0), @_du_co_nt00 = IsNull(du_co_nt00, 0)
		From #dk_sum
		

		Set @pdu = @_du_co00 + @_ps_co - (@_du_no00 + @_ps_no)
		Set @pdu_nt = @_du_co_nt00 + @_ps_co_nt - (@_du_no_nt00 + @_ps_no_nt)	
		Set	@__datra = @_du_no00 + @_ps_no
		Set @__datra_nt= @_du_no_nt00 + @_ps_no_nt				   
	End
	Else
	Begin--Cac lan sau cong don
		Set @__datra = @__datra + @_ps_no
		Set @__datra_nt = @__datra_nt + @_ps_no_nt
		Set @pdu = @pdu - @_ps_no
		Set @pdu_nt = @pdu_nt - @_ps_no_nt		

	End
End



















 
GO
 CREATE PROCEDURE [dbo].[CAKU2];15 --Tinh
(
	@ma_ku udt_para_ma_dm,
	@_lan		int,
	@_ngay1		udt_ngay_ct,
	@_ngay2		udt_ngay_ct,
	@nNgay_th	int,
	@nNgay_qh	int,
	@tinh_tra	int,
	@lai_suat1 udt_lai_suat,
	@lai_suat2 udt_lai_suat,
	@ngay_ku1	udt_ngay_ct,
	@ngay_ku2	udt_ngay_ct,
	@tien_nt0 udt_tien_nt,
	@tien0 udt_tien, 
	@so_ku udt_para_ma_dm,
	@_ngay_tong	int,
	@Du_nt udt_tien_nt OUTPUT,
	@Du	udt_tien OUTPUT
)
AS
Begin
	print '=====[dbo].[CAKU2];15 --Tinh====='
	Declare @key as nvarchar(max)
	Declare @__du udt_tien, @__du_nt udt_tien_nt, 
			@__datraTmp udt_tien, @__datra_ntTmp udt_tien_nt

	Set @key = ' ma_ku like ''' + ltrim(rtrim(@ma_ku)) + '%'''
	Select @__du = @Du, @__du_nt = @Du_nt, @__datraTmp = 0, @__datra_ntTmp = 0
	
	Exec  [dbo].[CAKU2];10 @key, @__du OUTPUT,  @__du_nt OUTPUT, @_lan, @_ngay1, @_ngay2, @tinh_tra, @__datraTmp OUTPUT,  @__datra_ntTmp OUTPUT
	
	
	Declare @_lai1 as udt_lai_suat, @_lai2 as udt_lai_suat,
			@_laith as udt_lai_suat, @_laith_nt as udt_lai_suat, 
			@_laiqh as udt_lai_suat, @_laiqh_nt as udt_lai_suat,
			@_laitong as udt_lai_suat, @_laitong_nt as udt_lai_suat
	DECLARE @Round as INT, @Round_nt as INT
	
	Select @_lai1 = 0, @_lai2 = 0, @_laith = 0, @_laith_nt = 0,
		   @_laiqh = 0, @_laiqh_nt = 0, @_laitong = 0, @_laitong_nt = 0,
		   @Round = 0, @Round_nt = 0

	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'
	SET @Round = ISNULL(@Round, 0)
	SET @Round_nt = ISNULL(@Round_nt, 2)
	
	Set @_lai1 = @lai_suat1 / 100
	Set @_lai2 = @lai_suat2 / 100
	
	Set @_laith = Round((@__du * @_lai1 * @nNgay_th) / 30,  @Round)
	Set @_laith_nt = Round((@__du_nt * @_lai1 * @nNgay_th) / 30,  @Round_nt)
	
	Set @_laiqh = Round((@__du * @_lai2 * @nNgay_qh) / 30,  @Round)
	Set @_laiqh_nt = Round((@__du_nt * @_lai2 * @nNgay_qh) / 30,  @Round_nt)

	Set @_laitong = @_laith + @_laiqh
	Set @_laitong_nt = @_laith_nt + @_laiqh_nt

	SET @__datraTmp = ISNULL(@__datraTmp, 0)
	SET @__datra_ntTmp = ISNULL(@__datra_ntTmp, 0)
	SET @__du = ISNULL(@__du, 0)
	SET @__du_nt = ISNULL(@__du_nt, 0)
	SET @_laitong = ISNULL(@_laitong, 0)
	SET @_laitong_nt = ISNULL(@_laitong_nt, 0)
	SET @_laith = ISNULL(@_laith, 0)
	SET @_laith_nt = ISNULL(@_laith_nt, 0)
	SET @_laiqh = ISNULL(@_laiqh, 0)
	SET @_laiqh_nt = ISNULL(@_laiqh_nt, 0)

	INSERT INTO #ketqua1(ma_ku, ngay_ku1, ngay_ku2, tien_nt0, tien0, so_ku, ngay1, ngay2, ngay_tong, 
						 ngay_th, ngay_qh, lai_suat1, lai_suat2, datra,	datra_nt, sodu,	sodu_nt, 
						 laitong, laitong_nt, laith, laith_nt, laiqh, laiqh_nt, fsort)
		VALUES(@ma_ku, @ngay_ku1, @ngay_ku2, @tien_nt0, @tien0, @so_ku, @_ngay1, @_ngay2, @_ngay_tong, 
					   @nNgay_th, @nNgay_qh, @lai_suat1, @lai_suat2, @__datraTmp, @__datra_ntTmp, @__du, @__du_nt,
					   @_laitong, @_laitong_nt, @_laith , @_laith_nt, @_laiqh, @_laiqh_nt, 2)

	SET @Du_nt = @__du_nt
	SET @Du = @__du
End

