IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CheckChiAm' AND type = 'P')
 DROP PROCEDURE [CheckChiAm]

GO

--Exec CheckChiAm 'APK10000301', 'CTY', '20120928', 'PK1'
CREATE PROCEDURE [dbo].[CheckChiAm]
	@stt_rec as udt_para_ma_dm,
	@ma_dvcs as udt_para_ma_dm,
	@ngay_ct as udt_ngay_ct,
	@ma_ct	 as udt_para_ma_dm,
	@OutputInsert as nvarchar(max) = ''	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	
	Select 0 as warning, (select udt_para_ma_dm from udt) as tk Into #TkChiAm
	Truncate table #TkChiAm
	
	Declare @list_tk as varchar(max), @list_ps as nvarchar(max)
	Declare @t_ps_ct as udt_tien
	
	Set @t_ps_ct = 0
	Set @list_tk = ''
	Set @list_ps = ''
	
	Declare @cmd as nvarchar(max), @m_phdbf as varchar(50), @m_ctdbf as varchar(50)
	Set @cmd = ''
	Set @m_phdbf = ''
	Set @m_ctdbf = ''
	
	Select TOP 1 @m_phdbf = rtrim(m_phdbf), @m_ctdbf = rtrim(m_ctdbf)
	From dmct Where ma_ct = @ma_ct
	
	Select 0 as a Into #TablePH
	Select 0 as a Into #TableCT
	
	Set @cmd = 'Select * Into #TablePHTmp From ' + @m_phdbf + ' Where stt_rec = ''' + @stt_rec + '''
				; Exec CopyColumnFromTable ''#TablePHTmp'', ''#TablePH'' '
	Exec sp_executesql @cmd
	
	Set @cmd = 'Select * Into #TableCTTmp From ' + @m_ctdbf + ' Where stt_rec = ''' + @stt_rec + '''
				; Exec CopyColumnFromTable ''#TableCTTmp'', ''#TableCT'' '
	Exec sp_executesql @cmd

	Declare @i as int, @rowcount as int
	Set @i = 1
	Set @rowcount = 0
	
	if @ma_ct = 'PC1' or @ma_ct = 'BN1'
	Begin
		print '--Phieu thu chi--'
		--tk co (PH): su dung cot tien_tt
		--tk_no (CT): su dung cot tien
		Select @t_ps_ct = Sum(tien_tt) From #TableCT Where stt_rec = @stt_rec
		
		Select @list_tk = ltrim(rtrim(tk)), @list_ps = Cast(-(@t_ps_ct + t_thue) as varchar)
		From #TablePH a
		Where stt_rec = @stt_rec
				AND EXISTS(SELECT 1 FROM dmtkchk b WHERE a.tk LIKE (RTRIM(b.tk) + '%'))
				
		
		Select identity(int,1,1) as id, tk_i, Sum(tien) as tien Into #ctTmp 
		From #TableCT a
		Where stt_rec = @stt_rec
				AND EXISTS(SELECT 1 FROM dmtkchk b WHERE a.tk_i LIKE (RTRIM(b.tk) + '%'))
		Group by tk_i
		
		Select @rowcount = count(id) From #ctTmp
		
		While @i <= @rowcount
		Begin
			Select @list_tk = @list_tk + ';' + ltrim(rtrim(tk_i)),
				   @list_ps = @list_ps + ';' + Cast(tien as varchar)
			From #ctTmp  a
			Where id = @i
					AND EXISTS(SELECT 1 FROM dmtkchk b WHERE a.tk_i LIKE (RTRIM(b.tk) + '%'))
		
			Set @i = @i + 1
		End
	End
	else if @ma_ct = 'PK1' or @ma_ct = 'PN9' or @ma_ct = 'HD9'
	Begin
		print '--Phieu ke toan--'
		Select identity(int,1,1) as id, tk_i, Sum(ps_no - ps_co) as tien Into #ctTmp1 
		From #TableCT a 
		Where stt_rec = @stt_rec
				AND EXISTS(SELECT 1 FROM dmtkchk b WHERE a.tk_i LIKE (RTRIM(b.tk) + '%'))
		Group by tk_i
		
		Select @rowcount = count(id) From #ctTmp1
		
		While @i <= @rowcount
		Begin
			if @list_tk = ''
			Begin
				Select @list_tk = @list_tk + ltrim(rtrim(tk_i)),
					   @list_ps = @list_ps + Cast(tien as varchar)
				From #ctTmp1 Where id = @i
			End
			Else
			Begin
				Select @list_tk = @list_tk + ';' + ltrim(rtrim(tk_i)),
					   @list_ps = @list_ps + ';' + Cast(tien as varchar)
				From #ctTmp1 Where id = @i
			End
			Set @i = @i + 1
		End
	End
	

	Select identity(int,1,1) as id, items as tk Into #ListTk From dbo.Split(@list_tk, ';')
	Select identity(int,1,1) as id, items as ps Into #ListPs From dbo.Split(@list_ps, ';')
	
	Update #ListTk Set tk = b.tk
	From #ListTk a join dmtkchk b on ltrim(rtrim(a.tk)) like ltrim(rtrim(b.tk)) + '%'

	Exec [dbo].[CheckChiAm];10 @stt_rec, @ma_dvcs, @ngay_ct
	--Select * From #TkChiAm
	
	if @OutputInsert <> ''
	Begin
		DECLARE @OutCmd NVARCHAR(4000)
		SET @OutCmd = @OutputInsert +
			N' SELECT warning, tk From #TkChiAm'
		EXEC sp_ExecuteSql @OutCmd
	End
END


GO

CREATE PROCEDURE [dbo].[CheckChiAm];10
	@stt_rec as udt_para_ma_dm,
	@ma_dvcs as udt_para_ma_dm,
	@ngay_ct as udt_ngay_ct	
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @condition as nvarchar(max)
	
	Set @condition = ''
	
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00, 
		(select udt_para_ma_dm from udt where 1= 0) as tk0,
		(select udt_tien from udt where 1 = 0) as ps
	INTO #sd 
	FROM cdtk11 
	WHERE 1 = 0
		


	SET @condition = 'tk IN (SELECT d.tk FROM #ListTk a JOIN dmtk d ON d.tk LIKE (LTRIM(RTRIM(a.tk)) + ''%'') WHERE d.loai_tk = 1)' + ' AND ma_dvcs like ''' + @ma_dvcs + '%'''
	
	EXEC [dbo].GetSDTK_CHIAM 1, @ngay_ct, @stt_rec, @condition, 'INSERT INTO #sd(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	
	Insert Into #sd(ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)
	Select @ma_dvcs, tk, 0, 0, 0, 0 From #ListTk
	Where tk not in (Select tk From #sd)
	
	UPDATE #sd SET tk0 = d.tk , 
				ps =  CASE WHEN Isnumeric(c.ps) = 1 THEN CONVERT(DECIMAL(16,2),c.ps) END
		FROM #sd a JOIN #ListTk d ON RTRIM(LTRIM(a.tk)) LIKE (LTRIM(RTRIM(d.tk)) + '%')
			JOIN #ListPs c ON d.id = c.id

	Select ma_dvcs, tk0, max(ps) as ps, 
		   Cast(0 as int) as chktype, Cast(0 as int) as warning, 
		   (select udt_tien from udt) as tien_min, (select udt_tien from udt) as du_ck,
		   Sum(du_no00) as du_no00, Sum(du_co00) as du_co00,
		   Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00
	Into #sdSum
	From #sd
	Group by ma_dvcs, tk0
	
	
	
	Update #sdSum Set chktype = b.chktype, warning = b.warning, tien_min = b.tien_min
	From #sdSum a join dmtkchk b on a.tk0 = b.tk
	
	Update #sdSum Set du_no00 = du_no00 - du_co00, 
					  du_no_nt00 = du_no_nt00 - du_co_nt00
	Update #sdSum Set du_co00 = 0, du_co_nt00 = 0
	
	Update #sdSum Set du_ck = du_no00 + ps
	Where chktype = 1
	
	Update #sdSum Set du_ck = -du_no00 - ps
	Where chktype = 2 
	
	Insert Into #TkChiAm(warning, tk)
	Select warning, tk0 From #sdSum
	Where du_ck < tien_min

END
