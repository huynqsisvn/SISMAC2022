IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDSD1CK' AND type = 'P')
 DROP PROCEDURE [COTDSD1CK]

GO
--exec [dbo].[COTDSD1CK] 1, '20140731','1=1 ',' 1=1  and tk like ''621%''', 1
--Đã sửa udt
CREATE PROCEDURE [dbo].[COTDSD1CK] 
(
	@du_kh_yn	int,
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max),
	@loaiTD		int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin

	if @loaiTD = 1
	Begin
		print '@loaiTD = 1'
		Exec [dbo].[COTDSD1CK];10 @du_kh_yn, @date, @filter, @condition, @loaiTD
	End
	
	if @loaiTD = 2
	Begin
		print '@loaiTD = 2'
		Exec [dbo].[COTDSD1CK];20 @du_kh_yn, @date, @filter, @condition, @loaiTD
	End
	
	if @loaiTD = 3
	Begin
		print '@loaiTD = 3'
		Exec [dbo].[COTDSD1CK];30 @du_kh_yn, @date, @filter, @condition, @loaiTD
	End
	
End






/*---------------------------------------Tu do 1---------------------------------------*/








GO
CREATE PROCEDURE [dbo].[COTDSD1CK];10 
(
	@du_kh_yn	int,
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
	Exec GetSDtd 1, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	Select a.ma_td, max(a.tk) as tk, (select udt_ma_kh from udt) as ma_kh, (select udt_ten_dien_giai from udt) as ten_kh,
		   (select udt_ten_dien_giai from udt) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	
	
	if @du_kh_yn = 1
	Begin
		print '@du_kh_yn = 1'
		Select a.ma_td, max(a.tk) as tk, a.ma_kh, max(c.ten_kh) as ten_kh,
		   max(c.ten_kh2) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '2' as fsort, space(128) as treesort
		Into #tarbcqtcdtdAdd		
		From #dk a LEFT OUTER JOIN dmtd b ON a.ma_td = b.ma_td LEFT OUTER JOIN  dmkh c
				ON a.ma_kh = c.ma_kh
		Group by a.ma_td, a.ma_kh
		Order by a.ma_td, a.ma_kh

		Insert Into #tarbcqtcdtd Select * From #tarbcqtcdtdAdd
	End --end if @du_kh_yn = 1
	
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

	Declare @Cmd as nvarchar(MAX)
	--Nhom theo khach hang
	if @du_kh_yn = 1
	Begin
		Set @Cmd = 'Select * From #tarbcqtcdtd_nhtd Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End --if @du_kh_yn = 1
	--Khong nhom theo khach hang
	else
	Begin
		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select * From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End
	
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
CREATE PROCEDURE [dbo].[COTDSD1CK];20 
(
	@du_kh_yn	int,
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
	Exec GetSDtd2 1, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	Select a.ma_td, max(a.tk) as tk, (select udt_ma_kh from udt ) as ma_kh, (select udt_ten_dien_giai from udt ) as ten_kh,
		   (select udt_ten_dien_giai from udt ) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd2 b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	
	
	if @du_kh_yn = 1
	Begin
		print '@du_kh_yn = 1'
		Select a.ma_td, max(a.tk) as tk, a.ma_kh, max(c.ten_kh) as ten_kh,
		   max(c.ten_kh2) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '2' as fsort, space(128) as treesort
		Into #tarbcqtcdtdAdd		
		From #dk a LEFT OUTER JOIN dmtd2 b ON a.ma_td = b.ma_td LEFT OUTER JOIN  dmkh c
				ON a.ma_kh = c.ma_kh
		Group by a.ma_td, a.ma_kh
		Order by a.ma_td, a.ma_kh
		
		Insert Into #tarbcqtcdtd Select * From #tarbcqtcdtdAdd
	End --end if @du_kh_yn = 1
	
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
	From #tarbcqtcdtd a, dmtd2 b
	Where a.ma_td = b.ma_td
	
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdtd Where fsort = '1'

	Declare @Cmd as nvarchar(MAX)
	--Nhom theo khach hang
	if @du_kh_yn = 1
	Begin
		Set @Cmd = 'Select * From #tarbcqtcdtd_nhtd Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End --if @du_kh_yn = 1
	--Khong nhom theo khach hang
	else
	Begin
		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select * From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End
	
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
CREATE PROCEDURE [dbo].[COTDSD1CK];30 
(
	@du_kh_yn	int,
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
		FROM cdtd3
		WHERE 1 = 0
		
	--Gọi store tính số dư
	Exec GetSDtd3 1, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	Select a.ma_td, max(a.tk) as tk, (select udt_ma_kh from udt ) as ma_kh, (select udt_ten_dien_giai from udt ) as ten_kh,
		   (select udt_ten_dien_giai from udt ) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort
	Into #tarbcqtcdtd		
	From #dk a, dmtd3 b
	Where a.ma_td = b.ma_td
	Group by a.ma_td
	Order by a.ma_td
	
	
	if @du_kh_yn = 1
	Begin
		print '@du_kh_yn = 1'
		Select a.ma_td, max(a.tk) as tk, a.ma_kh, max(c.ten_kh) as ten_kh,
		   max(c.ten_kh2) as ten_kh2, max(b.ten_td) as ten_td, max(b.ten_td2) as ten_td2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '2' as fsort, space(128) as treesort
		Into #tarbcqtcdtdAdd		
		From #dk a LEFT OUTER JOIN dmtd3 b ON a.ma_td = b.ma_td LEFT OUTER JOIN  dmkh c
				ON a.ma_kh = c.ma_kh
		Group by a.ma_td, a.ma_kh
		Order by a.ma_td, a.ma_kh
		
		Insert Into #tarbcqtcdtd Select * From #tarbcqtcdtdAdd
	End --end if @du_kh_yn = 1
	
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
	From #tarbcqtcdtd a, dmtd3 b
	Where a.ma_td = b.ma_td
	
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdtd Where fsort = '1'

	Declare @Cmd as nvarchar(MAX)
	--Nhom theo khach hang
	if @du_kh_yn = 1
	Begin
		Set @Cmd = 'Select * From #tarbcqtcdtd_nhtd Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End --if @du_kh_yn = 1
	--Khong nhom theo khach hang
	else
	Begin
		Select * Into #ttempxyz0 From #tarbcqtcdtd_nhtd Where ftage = '5'
		Set @Cmd = 'Select * From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_td, fsort, tk'
		Exec sp_executesql @Cmd
	End
	
	--table tong cong
	Set @Cmd = '
	Select sum(du_no) as du_no, sum(du_co) as du_co,
		   sum(du_no_nt) as du_no_nt, sum(du_co_nt) as du_co_nt
	Into #TongCong
	From #tarbcqtcdtd_nhtd Where fsort = ''1'' and ' + @filter + ';Select * From #TongCong'
	Exec sp_executesql @Cmd
	
End

