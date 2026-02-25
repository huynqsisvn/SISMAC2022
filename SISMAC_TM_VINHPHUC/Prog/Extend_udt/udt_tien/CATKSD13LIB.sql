IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CATKSD13LIB' AND type = 'P')
 DROP PROCEDURE [CATKSD13LIB]

GO
 CREATE PROCEDURE [dbo].[CATKSD13LIB] 
	@ma_dvcs as udt_para_ma_dm,
	@stt_rec as udt_para_ma_dm,
	@isDel	as int,
	@isWarning as int
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Select * Into #t_cdtk13 From cdtk13 Where 1=0
	
	Select identity(int,1,1) as id, tk, ma_bpht, ma_phi, ps_no, ps_no_nt, ps_co, ps_co_nt 
	Into #ct00Tmp 
	From ct00 
	Where stt_rec = @stt_rec
	
	Declare @i as int, @rowcount as int
	Set @i = 1
	Select @rowcount = count(id) From #ct00Tmp
	
	Declare @chkType as int, -- 1 la no; 2 la co
			@chkMa_bpht as int,
			@chkMa_Phi as int,
			@warning as int,
			@tk as udt_para_ma_dm,
			@ma_Bpht as udt_para_ma_dm,
			@ma_phi as udt_para_ma_dm,
			@ps_no as udt_tien,
			@ps_no_nt as udt_tien_nt,
			@ps_co as udt_tien,
			@ps_co_nt as udt_tien_nt,
			@phep_toan as char(1)
	
	Set @chkType = 0
	Set @chkMa_bpht = 0
	Set @chkMa_Phi = 0
	Set @warning = 0
	Set @tk = ''
	Set @ma_Bpht = ''
	Set @ma_phi = ''
	Set @ps_no = 0
	Set @ps_no_nt = 0
	Set @ps_co = 0
	Set @ps_co_nt = 0
	Set @phep_toan = ''
	
	if @isDel = 1
		Set @phep_toan = '-'
	else
		Set @phep_toan = '+'
		
	While @i <= @rowcount
	Begin
		
		Select @tk = tk From #ct00Tmp Where id = @i
		if (Select count(1) From dmtkchk Where tk like @tk + '%') > 0
		Begin
			Select Top 1 @chkType = chktype, @chkMa_bpht = chkma_bpht, @chkMa_Phi = chkma_phi,
						 @warning = warning
			From dmtkchk Where tk like @tk + '%'
			
			Select @ma_bpht = ma_bpht, @ma_phi = ma_phi, @ps_no = ps_no, @ps_no_nt = ps_no_nt,
				   @ps_co = ps_co, @ps_co_nt = ps_co_nt
			From #ct00Tmp
			Where id = @i
			
			Exec [dbo].[CATKSD13LIB];5 @ma_dvcs, @phep_toan, @chkType, @chkMa_bpht, @chkMa_Phi,
									   @warning, @tk, @ma_bpht, @ma_phi, @ps_no, @ps_no_nt, @ps_co, @ps_co_nt
			
		End
		
		Set @i = @i + 1
	End
	
	if @isWarning = 1 and (Select count(1) From #t_cdtk13) > 0
	Begin
		Select * From #t_cdtk13
	End

END










--sPheptoan, sChkType, sChkMa_bpht, sChkMa_Phi, sWarning, sTk, sMa_Bpht, sMa_phi, nPs_No, nPs_no_nt, nPs_co, nPs_co_nt

GO
 CREATE PROCEDURE [dbo].[CATKSD13LIB];5 --SetTkSd13
	@ma_dvcs as udt_para_ma_dm,
	@sPheptoan as char(1), -- 0 la tru; 1 la cong
	@sChkType as int, -- 1 la no; 2 la co
	@sChkMa_bpht as int,
	@sChkMa_Phi as int,
	@sWarning as int,
	@sTk as udt_para_ma_dm,
	@sMa_Bpht as udt_para_ma_dm,
	@sMa_phi as udt_para_ma_dm,
	@nPs_no as udt_tien,
	@nPs_no_nt as udt_tien_nt,
	@nPs_co as udt_tien,
	@nPs_co_nt as udt_tien_nt
	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @_sKeyValue as nvarchar(max), @_sKey as nvarchar(max), 
			@_sKeyInsert as nvarchar(max), @cmd as nvarchar(max),
			@_sMa_bpht as udt_para_ma_dm,@_sMa_Phi as udt_para_ma_dm
	
	Set @cmd = ''		
	Set @_sKeyValue = ''
	Set @_sKey = ''
	Set @_sKeyInsert = ''
	
	Set @_sMa_bpht = @sMa_Bpht
	Set @_sMa_Phi = @sMa_phi
	
	Set @_sKeyValue = rtrim(@ma_dvcs) + rtrim(@sTk)
	
	if @sChkMa_bpht = 1 and @sChkMa_Phi = 1
	Begin
		Set @_sKeyValue = @_sKeyValue + rtrim(@sMa_Bpht) + rtrim(@sMa_phi)
		Set @_sKey = ' rtrim(ma_dvcs) + rtrim(tk) + rtrim(ma_bpht) + rtrim(ma_phi) = '
	End
	else if @sChkMa_bpht = 1
	Begin
		Set @_sKeyValue = @_sKeyValue + rtrim(@sMa_Bpht) 
		Set @_sKey = ' rtrim(ma_dvcs) + rtrim(tk) + rtrim(ma_bpht)  = '
		Set @_sMa_Phi = ''
	End
	else if @sChkMa_Phi = 1
	Begin
		Set @_sKeyValue = @_sKeyValue + rtrim(@sMa_phi) 
		Set @_sKey = ' rtrim(ma_dvcs) + rtrim(tk) + rtrim(ma_phi) = '
		Set @_sMa_bpht = ''
	End
	else
	Begin
		Set @_sKey = ' rtrim(ma_dvcs) + rtrim(tk) = '
		Set @_sMa_Phi = ''
		Set @_sMa_bpht = ''
	End
	
	--Kiem tra so du co chua
	Declare @rowcount as int
	Set @rowcount = 0
	Set @cmd = 'Select @rowcount = count(1) From cdtk13 Where ' + @_sKey + '''' + @_sKeyValue + ''''
	Exec sp_executesql @cmd, N'@rowcount as int OUTPUT', @rowcount=@rowcount OUTPUT
	
	if @rowcount = 0
	Begin
		Insert Into cdtk13 (ma_dvcs, tk, ma_bpht, ma_phi)
		Select @ma_dvcs, @sTk, @_sMa_bpht, @_sMa_Phi
		
		Set @_sKeyInsert = ' rtrim(ma_dvcs) + rtrim(tk) + rtrim(ma_bpht) + rtrim(ma_phi) = ''' + rtrim(@ma_dvcs) + rtrim(@sTk) + rtrim(@_sMa_bpht) + rtrim(@_sMa_Phi) + ''''
	End
	
	if @sChkType = 1
	Begin
		Declare @du_no as udt_tien,@du_no_nt as udt_tien_nt
		Set @du_no = 0
		Set @du_no_nt = 0
		
		if @rowcount = 0
		Begin
			Set @cmd = 'Update cdtk13 Set @du_no = du_no = IsNull(du_no, 0) ' + @sPheptoan + '(' + Cast(@nPs_no as nvarchar) + ' - ' + Cast(@nPs_Co as nvarchar) + ')' + 
									   ', @du_no_nt = du_no_nt = IsNull(du_no_nt, 0) ' + @sPheptoan + '(' + Cast(@nPs_no_nt as nvarchar) + ' - ' + Cast(@nPs_co_nt as nvarchar) + ')' + 
									   ', du_co = 0, du_co_nt = 0 ' +
					   ' Where ' + @_sKeyInsert
			print @cmd
			Exec sp_executesql @cmd, N'@du_no as numeric(16,2) OUTPUT, @du_no_nt as numeric(16,2) OUTPUT', @du_no = @du_no OUTPUT, @du_no_nt = @du_no_nt OUTPUT
		End
		else
		Begin
			Set @cmd = 'Update cdtk13 Set @du_no = du_no = IsNull(du_no, 0) ' + @sPheptoan + '(' + Cast(@nPs_no as nvarchar) + ' - ' + Cast(@nPs_Co as nvarchar) + ')' + 
										  ', @du_no_nt = du_no_nt = IsNull(du_no_nt, 0) ' + @sPheptoan + '(' + Cast(@nPs_no_nt as nvarchar) + ' - ' + Cast(@nPs_co_nt as nvarchar) + ')' +
										  ', du_co = 0, du_co_nt = 0 ' +
					   ' Where ' + + @_sKey + '''' + @_sKeyValue + '''' 
			print @cmd
			Exec sp_executesql @cmd, N'@du_no as numeric(16,2) OUTPUT, @du_no_nt as numeric(16,2) OUTPUT', @du_no = @du_no OUTPUT, @du_no_nt = @du_no_nt OUTPUT
		End
		
		if @sWarning = 1 and @du_no < 0
		Begin
			Insert Into #t_cdtk13(ma_dvcs, tk, ma_bpht, ma_phi, du_no, du_no_nt, du_co, du_co_nt)
			Select @ma_dvcs, @sTk, @_sMa_bpht, @_sMa_Phi, @du_no, @du_no_nt, 0, 0
		End
	End
	Else --@sChkType <> 1 
	Begin
		Declare @du_co as udt_tien,@du_co_nt as udt_tien_nt
		Set @du_co = 0
		Set @du_co_nt = 0
		
		if @rowcount = 0
		Begin
			Set @cmd = 'Update cdtk13 Set @du_co = du_co = IsNull(du_co, 0) ' + @sPheptoan + '(' + Cast(@nPs_Co as nvarchar) + ' - ' + Cast(@nPs_no as nvarchar) + ')' +
									   ', @du_co_nt = du_co_nt = IsNull(du_co_nt, 0) ' + @sPheptoan + '(' + Cast(@nPs_co_nt as nvarchar) + ' - ' + Cast(@nPs_no_nt as nvarchar) + ')' +
									   ', du_no = 0, du_no_nt = 0 ' +
					   ' Where ' + @_sKeyInsert
			print @cmd
			Exec sp_executesql @cmd, N'@du_co as numeric(16,2) OUTPUT, @du_co_nt as numeric(16,2) OUTPUT', @du_co = @du_co OUTPUT, @du_co_nt = @du_co_nt OUTPUT
		End
		else
		Begin
			Set @cmd = 'Update cdtk13 Set @du_co = du_co = IsNull(du_co, 0) ' + @sPheptoan + '(' + Cast(@nPs_Co as nvarchar) + ' - ' + Cast(@nPs_no as nvarchar) + ')' + 
										  ', @du_co_nt = du_co_nt = IsNull(du_co_nt, 0) ' + @sPheptoan + '(' + Cast(@nPs_co_nt as nvarchar) + ' - ' + Cast(@nPs_no_nt as nvarchar) + ')' + 
										  ', du_no = 0, du_no_nt = 0 ' +
					   ' Where ' + + @_sKey + '''' + @_sKeyValue + '''' 
			print @cmd
			Exec sp_executesql @cmd, N'@du_co as numeric(16,2) OUTPUT, @du_co_nt as numeric(16,2) OUTPUT', @du_co = @du_co OUTPUT, @du_co_nt = @du_co_nt OUTPUT
		End
		
		if @sWarning = 1 and @du_co < 0
		Begin
			Insert Into #t_cdtk13(ma_dvcs, tk, ma_bpht, ma_phi, du_no, du_no_nt, du_co, du_co_nt)
			Select @ma_dvcs, @sTk, @_sMa_bpht, @_sMa_Phi, 0, 0, @du_co, @du_co_nt
		End
	End
	
	
	
	
	
	
	
END




