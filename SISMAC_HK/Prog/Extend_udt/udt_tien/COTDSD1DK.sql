IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDSD1DK' AND type = 'P')
 DROP PROCEDURE [COTDSD1DK]

GO
--exec [dbo].[COTDSD1DK] 0, '20110201','1=1 ','1=1 and tk like ''632A''', 1
--Đã sửa udt_para_ma_dm
CREATE PROCEDURE [dbo].[COTDSD1DK] 
(
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max),
	@loaiTD		int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	if @loaiTD = 0
	Begin
		print '@loaiTD = 1'
		Exec [dbo].[COTDSD1DK];10 @date, @filter, @condition, @loaiTD
	End
	
	if @loaiTD = 1
	Begin
		print '@loaiTD = 2'
		Exec [dbo].[COTDSD1DK];20 @date, @filter, @condition, @loaiTD
	End
	
	if @loaiTD = 2
	Begin
		print '@loaiTD = 3'
		Exec [dbo].[COTDSD1DK];30 @date, @filter, @condition, @loaiTD
	End
	
End






/*---------------------------------------Tu do 1---------------------------------------*/









GO
CREATE PROCEDURE [dbo].[COTDSD1DK];10 
(
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max),
	@loaiTD		int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	--Lấy cấu trúc của cdtd
	SELECT ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dk
		FROM cdtd 
		WHERE 1 = 0
		
	--Gọi store tính số dư
	Exec GetSDtd 0, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	Select a.ma_td, max(a.tk) as tk, space(8) as ma_kh, (SELECT udt_ten_dien_giai from udt) as ten_kh,
		   (SELECT udt_ten_dien_giai from udt) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	
	Update #tarbcqtcdtd Set du_no = du_no - du_co
	Update #tarbcqtcdtd Set du_no_nt = du_no_nt - du_co_nt
	
	Update #tarbcqtcdtd Set du_co = - du_no Where du_no <= 0
	Update #tarbcqtcdtd Set du_co_nt = - du_no_nt Where du_no_nt <= 0
	Update #tarbcqtcdtd Set du_no = 0 Where du_no < 0
	Update #tarbcqtcdtd Set du_no_nt = 0 Where du_no_nt < 0
	Update #tarbcqtcdtd Set du_co = 0 Where du_no > 0
	Update #tarbcqtcdtd Set du_co_nt = 0 Where du_no_nt > 0
	
	Select a.*, b.nh_td1, b.nh_td2, b.nh_td3
	Into #tarbcqtcdtd_nhtd
	From #tarbcqtcdtd a, dmtd b
	Where a.ma_td = b.ma_td
	
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdtd Where fsort = '1'

	Declare @Cmd as nvarchar(4000)

		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select ROW_NUMBER() OVER(ORDER BY ma_td, fsort, tk ) as stt, * From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd

	
	--table tong cong
	Set @Cmd = '
	Select sum(du_no) as du_no, sum(du_co) as du_co,
		   sum(du_no_nt) as du_no_nt, sum(du_co_nt) as du_co_nt
	Into #TongCong
	From #tarbcqtcdtd_nhtd Where fsort = ''1'' and ' + @filter + ';Select * From #TongCong'
	Exec sp_executesql @Cmd
	
End








/*---------------------------------------Tu do 2---------------------------------------*/









GO
CREATE PROCEDURE [dbo].[COTDSD1DK];20 
(
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max),
	@loaiTD		int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	--Lấy cấu trúc của cdtd2
	SELECT ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dk
		FROM cdtd2 
		WHERE 1 = 0
		
	--Gọi store tính số dư
	Exec GetSDtd2 0, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	
	Select a.ma_td, max(a.tk) as tk, space(8) as ma_kh, (SELECT udt_ten_dien_giai from udt) as ten_kh,
		   (SELECT udt_ten_dien_giai from udt) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd2 b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	


	Update #tarbcqtcdtd Set du_no = du_no - du_co
	Update #tarbcqtcdtd Set du_no_nt = du_no_nt - du_co_nt
	
	Update #tarbcqtcdtd Set du_co = - du_no Where du_no <= 0
	Update #tarbcqtcdtd Set du_co_nt = - du_no_nt Where du_no_nt <= 0
	Update #tarbcqtcdtd Set du_no = 0 Where du_no < 0
	Update #tarbcqtcdtd Set du_no_nt = 0 Where du_no_nt < 0
	Update #tarbcqtcdtd Set du_co = 0 Where du_no > 0
	Update #tarbcqtcdtd Set du_co_nt = 0 Where du_no_nt > 0
	
	Select a.*, b.nh_td1 as nh_td_21,b.nh_td2 as nh_td_22,b.nh_td3 as nh_td_23
	Into #tarbcqtcdtd_nhtd
	From #tarbcqtcdtd a, dmtd2 b
	Where a.ma_td = b.ma_td
	
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdtd Where fsort = '1'

	Declare @Cmd as nvarchar(4000)
	--Nhom theo khach hang

		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select ROW_NUMBER() OVER(ORDER BY ma_td, fsort, tk ) as stt,* From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	
	--table tong cong
	Set @Cmd = '
	Select sum(du_no) as du_no, sum(du_co) as du_co,
		   sum(du_no_nt) as du_no_nt, sum(du_co_nt) as du_co_nt
	Into #TongCong
	From #tarbcqtcdtd_nhtd Where fsort = ''1'' and ' + @filter + ';Select * From #TongCong'
	Exec sp_executesql @Cmd
	
End










/*---------------------------------------Tu do 3---------------------------------------*/









GO
CREATE PROCEDURE [dbo].[COTDSD1DK];30 
(
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max),
	@loaiTD		int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	--Lấy cấu trúc của cdtd3
	SELECT ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dk
		FROM cdtd2 
		WHERE 1 = 0
		
	--Gọi store tính số dư
	Exec GetSDtd3 0, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	Select a.ma_td, max(a.tk) as tk, space(8) as ma_kh, (SELECT udt_ten_dien_giai from udt) as ten_kh,
		   (SELECT udt_ten_dien_giai from udt) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd3 b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	
	

	
	Update #tarbcqtcdtd Set du_no = du_no - du_co
	Update #tarbcqtcdtd Set du_no_nt = du_no_nt - du_co_nt
	
	Update #tarbcqtcdtd Set du_co = - du_no Where du_no <= 0
	Update #tarbcqtcdtd Set du_co_nt = - du_no_nt Where du_no_nt <= 0
	Update #tarbcqtcdtd Set du_no = 0 Where du_no < 0
	Update #tarbcqtcdtd Set du_no_nt = 0 Where du_no_nt < 0
	Update #tarbcqtcdtd Set du_co = 0 Where du_no > 0
	Update #tarbcqtcdtd Set du_co_nt = 0 Where du_no_nt > 0
	
	Select a.*, b.nh_td1 as nh_td_31,b.nh_td2 as nh_td_32,b.nh_td3 as nh_td_33
	Into #tarbcqtcdtd_nhtd
	From #tarbcqtcdtd a, dmtd3 b
	Where a.ma_td = b.ma_td
	
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdtd Where fsort = '1'

	Declare @Cmd as nvarchar(4000)
	--Nhom theo khach hang
	
		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select ROW_NUMBER() OVER(ORDER BY ma_td, fsort, tk ) as stt,* From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	
	--table tong cong
	Set @Cmd = '
	Select sum(du_no) as du_no, sum(du_co) as du_co,
		   sum(du_no_nt) as du_no_nt, sum(du_co_nt) as du_co_nt
	Into #TongCong
	From #tarbcqtcdtd_nhtd Where fsort = ''1'' and ' + @filter + ';Select * From #TongCong'
	Exec sp_executesql @Cmd
	
End

