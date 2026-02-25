IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Proc_GLTH1_SoDu' AND type = 'P')
 DROP PROCEDURE [Proc_GLTH1_SoDu]

GO
 CREATE PROCEDURE [dbo].[Proc_GLTH1_SoDu]
(
	@Tk udt_para_ma_dm,
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Ma_dvcs udt_para_ma_dm
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT ma_dvcs,TK, du_no00 as Du_no_dau_ky, du_co00 as Du_co_dau_ky,
		du_no_nt00 as Du_no_dau_ky_nt, du_co_nt00 as Du_co_dau_ky_nt,
		du_no00 as Du_no_cuoi_ky, du_co00 as Du_co_cuoi_ky, 
		du_no_nt00 as Du_no_cuoi_ky_nt, du_co_nt00 as Du_co_cuoi_ky_nt
		INTO #Cdkh11Tmp
	FROM dbo.cdkh11
	where 1=0

	DECLARE @SDate udt_ngay_ct,@EDate udt_ngay_ct,@Condition varchar(MAX);

	SELECT @SDate=CAST(@StartDate AS smalldatetime);
	SELECT @EDate=CAST(@EndDate AS smalldatetime);
	SET @Condition='ma_dvcs LIKE ''' + @Ma_dvcs + '''';
	IF @Tk != ''
		SET @Condition=@Condition + ' AND dbo.InList(tk, ''' + @Tk + ''', '','') = 1';
	
	print @Condition;
	EXEC [GetSDTK_DVCS] 0,@SDate,@Condition,'INSERT INTO #Cdkh11Tmp (ma_dvcs,TK,Du_no_dau_ky,Du_co_dau_ky,Du_no_dau_ky_nt,Du_co_dau_ky_nt)';
	
	EXEC [GetSDTK_DVCS] 1,@EDate,@Condition,'INSERT INTO #Cdkh11Tmp (ma_dvcs,TK,Du_no_cuoi_ky,Du_co_cuoi_ky,Du_no_cuoi_ky_nt,Du_co_cuoi_ky_nt)';
	
	exec SetNullToDefaultValueOfTempDb '#Cdkh11Tmp','';

	DECLARE @Du_no_dk udt_tien,@Du_co_dk udt_tien,@Du_no_dk_nt udt_tien_nt,@Du_co_dk_nt udt_tien_nt;
	DECLARE @Du_no_ck udt_tien,@Du_co_ck udt_tien,@Du_no_ck_nt udt_tien_nt,@Du_co_ck_nt udt_tien_nt;
	--Đầu kỳ
	Set @Du_no_dk=(Select SUM(Du_no_dau_ky)
					FROM #Cdkh11Tmp);
	Set @Du_co_dk=(Select SUM(Du_co_dau_ky)
					FROM #Cdkh11Tmp);
	Set @Du_no_dk_nt=(Select SUM(Du_no_dau_ky_nt)
						FROM #Cdkh11Tmp);
	Set @Du_co_dk_nt=(Select SUM(Du_co_dau_ky_nt)
						FROM #Cdkh11Tmp);
	--Cuối kỳ
	Set @Du_no_ck=(Select SUM(Du_no_cuoi_ky)
					FROM #Cdkh11Tmp);
	Set @Du_co_ck=(Select SUM(Du_co_cuoi_ky)
					FROM #Cdkh11Tmp);
	Set @Du_no_ck_nt=(Select SUM(Du_no_cuoi_ky_nt)
						FROM #Cdkh11Tmp);
	Set @Du_co_ck_nt=(Select SUM(Du_co_cuoi_ky_nt)
						FROM #Cdkh11Tmp);

	Select isnull(@Du_no_dk,0)-isnull(@Du_co_dk,0) as Du_dk,
			isnull(@Du_no_dk_nt,0)-isnull(@Du_co_dk_nt,0) as Du_dk_nt,
			isnull(@Du_no_ck,0)-isnull(@Du_co_ck,0) as Du_ck,
			isnull(@Du_no_ck_nt,0)-isnull(@Du_co_ck_nt,0) as Du_ck_nt,
			isnull(@Du_no_dk,0) as no_dk,
			isnull(@Du_co_dk,0) as co_dk,
			isnull(@Du_no_dk_nt,0) as no_dk_nt,
			isnull(@Du_co_dk_nt,0) as co_dk_nt,
			isnull(@Du_no_ck,0) as no_ck,
			isnull(@Du_co_ck,0) as co_ck,
			isnull(@Du_no_ck_nt,0) as no_ck_nt,
			isnull(@Du_co_ck_nt,0) as co_ck_nt
		INTO #Tmp
		
	UPDATE #Tmp SET no_dk = CASE WHEN du_dk > 0 THEN du_dk ELSE 0 END,
					co_dk = CASE WHEN du_dk < 0 THEN -du_dk ELSE 0 END,
					no_dk_nt = CASE WHEN du_dk_nt > 0 THEN du_dk_nt ELSE 0 END,
					co_dk_nt = CASE WHEN du_dk_nt < 0 THEN -du_dk_nt ELSE 0 END,
					no_ck = CASE WHEN du_ck > 0 THEN du_ck ELSE 0 END,
					co_ck = CASE WHEN du_ck < 0 THEN -du_ck ELSE 0 END,
					no_ck_nt = CASE WHEN du_ck_nt > 0 THEN du_ck_nt ELSE 0 END,
					co_ck_nt = CASE WHEN du_ck_nt < 0 THEN -du_ck_nt ELSE 0 END

	--SELECT * FROM  #Tmp
			
	Select SUM(Du_no_dau_ky) as no_dk,SUM(Du_no_dau_ky_nt) as no_dk_nt,
		SUM(Du_co_dau_ky) as co_dk,SUM(Du_co_dau_ky_nt) as co_dk_nt,
		SUM(Du_no_cuoi_ky) as no_ck,SUM(Du_no_cuoi_ky_nt) as no_ck_nt,
		SUM(Du_co_cuoi_ky) as co_ck,SUM(Du_co_cuoi_ky_nt) as co_ck_nt
		
FROM #Cdkh11Tmp

	SELECT * FROM  #Tmp
END


