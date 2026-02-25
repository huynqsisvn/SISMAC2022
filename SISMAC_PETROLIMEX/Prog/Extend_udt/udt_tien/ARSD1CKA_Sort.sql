IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARSD1CKA_Sort' AND type = 'P')
 DROP PROCEDURE [ARSD1CKA_Sort]

GO
--exec [dbo].[ARSD1CKA_Sort] '20111101', '1=1', '1=1', 1, 2, 0, 1, ''
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[ARSD1CKA_Sort] 
(
	@EndDate	varchar(12),
	@Filter		nvarchar(max),
	@Condition	nvarchar(max),
	@Group1		int,
	@Group2		int,
	@Group3		int,
	@Order		int,
	@NumFilter	nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
	
	Select Cast(0 as int) stt, 
		   (select udt_ma_kh From udt ) as ma_kh,
		   (select udt_ten_dien_giai From udt ) as ten_kh, 
		   (select udt_ten_dien_giai From udt ) as ten_kh2, 
		   (select udt_tien From udt ) as du_no,
		   (select udt_tien From udt ) as du_co,
		   (select udt_tien_nt From udt ) as du_no_nt,
		   (select udt_tien_nt From udt ) as du_co_nt,
		   (select udt_nhom_kh From udt ) as nh_kh1, 
		   (select udt_nhom_kh From udt ) as nh_kh2, 
		   (select udt_nhom_kh From udt ) as nh_kh3
	Into #ARSD1CKA_Sort
	
	DELETE #ARSD1CKA_Sort
	
	Exec [dbo].[ARSD1CKA] @EndDate, @Filter, @Condition, 'INSERT #ARSD1CKA_Sort(stt, ma_kh, ten_kh,ten_kh2, du_no, du_co, du_no_nt, du_co_nt, nh_kh1, nh_kh2, nh_kh3)'
	
	Select Cast(1 as int) as ftag, Cast('G01' as nvarchar(50)) as fsort,'' as loai_nh,*
	Into #ARSD1CKA From #ARSD1CKA_Sort
	
	Declare @cmd as nvarchar(max)
	Set @cmd = ''
	
	If @Group1 <> 0
	Begin
		Insert Into #ARSD1CKA(ftag, fsort, loai_nh, ma_kh, ten_kh, ten_kh2, du_no, du_co, du_no_nt, du_co_nt, nh_kh1, nh_kh2, nh_kh3)
		Select 0, 'G01', loai_nh, ma_nh, ten_nh, ten_nh2, 0, 0, 0, 0, '', '', '' 
		From dmnhkh Where loai_nh = @Group1
		
		Insert Into #ARSD1CKA(ftag, fsort, loai_nh, ma_kh, ten_kh, ten_kh2, du_no, du_co, du_no_nt, du_co_nt, nh_kh1, nh_kh2, nh_kh3)
		Values(0, 'G01', '', '', N'<Chưa phân nhóm>', N'<Not grouping>', 0,0,0,0,'','','')
		
		Set @cmd = 'Update #ARSD1CKA Set fsort = ''G01''  Where EXISTS (Select 1 From dmnhkh WHERE #ARSD1CKA.nh_kh' + Cast(@Group1 as nvarchar) + ' LIKE dmnhkh.ma_nh)'
		Exec sp_executesql @cmd
		
		Set @cmd = 'Update #ARSD1CKA Set nh_kh' + Cast(@Group1 as nvarchar) + '= ma_kh Where loai_nh <> '''''
		Exec sp_executesql @cmd
		
		Set @cmd = 'Select * From #ARSD1CKA
			Order by fsort + nh_kh' + Cast(@Group1 as nvarchar) + ' + Cast(ftag as nvarchar)'
		Exec sp_executesql @cmd		
	End
	
	Declare @i as int, @rowcount as int
	Set @i = 1
	Set @rowcount = 0
	
	If @Group2 <> 0
	Begin
		Select identity(int, 1, 1) as [rowcount], nh_kh1, nh_kh2
		Into #ARSD1CKA_Group2
		From #ARSD1CKA
		Group By nh_kh1, nh_kh2
		
		Select @rowcount = count([rowcount]) From #ARSD1CKA_Group2
		Select * From #ARSD1CKA_Group2
		
		While @i <= @rowcount
		Begin
			Insert Into #ARSD1CKA(ftag, fsort, loai_nh, ma_kh, ten_kh, ten_kh2, du_no, du_co, du_no_nt, du_co_nt, nh_kh1, nh_kh2, nh_kh3)
			Select 0, 'G02', loai_nh, ma_nh, ten_nh, ten_nh2, 0, 0, 0, 0, '', '', '' 
			From dmnhkh Where loai_nh = @Group2
			
			Insert Into #ARSD1CKA(ftag, fsort, loai_nh, ma_kh, ten_kh, ten_kh2, du_no, du_co, du_no_nt, du_co_nt, nh_kh1, nh_kh2, nh_kh3)
			Values(0, 'G02', '', '', N'<Chưa phân nhóm>', N'<Not grouping>', 0,0,0,0,'','','')
			
			Set @i = @i + 1
		End
		
		Set @cmd = 'Select * From #ARSD1CKA
		Order by fsort + nh_kh' + Cast(@Group2 as nvarchar) + ' + Cast(ftag as nvarchar)'
		Exec sp_executesql @cmd		

	End
	
	
	
	
End
