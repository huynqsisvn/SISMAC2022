IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Du_dauky_cuoiky_KH' AND type = 'P')
 DROP PROCEDURE [Du_dauky_cuoiky_KH]

GO
 CREATE PROCEDURE [dbo].[Du_dauky_cuoiky_KH] 
(
	@StartDate	varchar(12),
	@EndDate	varchar(12),
	@Condition	nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
	--Tao cau truc bang tra ve
/*
	CREATE TABLE #du_dau_ky_cuoiky(ma_kh VARCHAR(50), ten_kh NVARCHAR(250),
			Du_no_dau_ky NUMERIC(16, 2), Du_co_dau_ky NUMERIC(16, 2),
			Du_no_dau_ky_nt NUMERIC(16, 2), Du_co_dau_ky_nt NUMERIC(16, 2),
			Ps_no_trong_ky NUMERIC(16, 2), Ps_co_trong_ky NUMERIC(16, 2),
			Ps_no_trong_ky_nt NUMERIC(16, 2), Ps_co_trong_ky_nt NUMERIC(16, 2),
			Du_no_cuoi_ky NUMERIC(16, 2), Du_co_cuoi_ky NUMERIC(16, 2),
			Du_no_cuoi_ky_nt NUMERIC(16, 2), Du_co_cuoi_ky_nt NUMERIC(16, 2))
*/	
	SELECT (SELECT udt_ma_kh from udt) as ma_kh,
                           (SELECT udt_ten_dien_giai from udt) as ten_kh,
                           (SELECT udt_tien from udt ) as Du_no_dau_ky,
                           (SELECT udt_tien from udt) as Du_co_dau_ky,
                           (SELECT udt_tien_nt from udt ) as Du_no_dau_ky_nt,
                           (SELECT udt_tien_nt from udt ) as Du_co_dau_ky_nt,
                           (SELECT udt_tien from udt ) as Ps_no_trong_ky,
                           (SELECT udt_tien from udt ) as Ps_co_trong_ky,
                           (SELECT udt_tien_nt from udt ) as Ps_no_trong_ky_nt,
                           (SELECT udt_tien_nt from udt ) as Ps_co_trong_ky_nt,
                           (SELECT udt_tien from udt ) as Du_no_cuoi_ky,
                           (SELECT udt_tien from udt ) as Du_co_cuoi_ky,
                           (SELECT udt_tien_nt from udt ) as Du_no_cuoi_ky_nt,
                           (SELECT udt_tien_nt from udt ) as Du_co_cuoi_ky_nt
                 INTO #du_dau_ky_cuoiky
              WHERE 1 = 0
	-----------dau ky------------

	--Lấy cấu trúc cdkh11
	SELECT ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk 
	FROM cdkh11 
	WHERE 1 = 0
	
	--Gọi store tính số dư đầu kỳ
	Exec GetSDKH 0, @StartDate, @Condition, 'INSERT INTO #dk(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	--Nhóm lại theo khách hàng để tính số dư tài khoản cha
	select ma_kh, sum(ISNULL(du_no00,0)) as Du_no_dau_ky, sum(isnull(du_co00,0)) as Du_co_dau_ky,
				  sum(isnull(du_no_nt00,0)) as Du_no_dau_ky_nt, sum(isnull(du_co_nt00,0)) as Du_co_dau_ky_nt
	Into #dktmp_dk	From #dk Group By ma_kh

	--select * from #dktmp_dk

	UPDATE #dktmp_dk
		SET Du_no_dau_ky = Du_no_dau_ky - Du_co_dau_ky,
		Du_no_dau_ky_nt = Du_no_dau_ky_nt - Du_co_dau_ky_nt
	
	UPDATE #dktmp_dk
		SET Du_co_dau_ky = CASE WHEN Du_no_dau_ky > 0 THEN 0 ELSE -Du_no_dau_ky END,
		Du_co_dau_ky_nt = CASE WHEN Du_no_dau_ky_nt > 0 THEN 0 ELSE -Du_no_dau_ky_nt END,
		Du_no_dau_ky = CASE WHEN Du_no_dau_ky > 0 THEN Du_no_dau_ky ELSE 0 END,
		Du_no_dau_ky_nt = CASE WHEN Du_no_dau_ky_nt > 0 THEN Du_no_dau_ky_nt ELSE 0 END

	--Thêm cột stt và tên khách hàng
	Select a.ma_kh,b.ten_kh, a.Du_no_dau_ky, 
	a.Du_co_dau_ky, a.Du_no_dau_ky_nt, a.Du_co_dau_ky_nt  
	Into #tmp_dk From #dktmp_dk a, dmkh b where a.ma_kh=b.ma_kh 
	
	Insert Into #du_dau_ky_cuoiky Select ma_kh, ten_kh, Du_no_dau_ky, Du_co_dau_ky, Du_no_dau_ky_nt, Du_co_dau_ky_nt,0,0,0,0,0,0,0,0 From #tmp_dk
	
	-----------trong ky------------
	--Lay cau truc
	Select ma_kh, ps_no as Ps_no_trong_ky, ps_no_nt as Ps_no_trong_ky_nt, ps_co as Ps_co_trong_ky, ps_co_nt as Ps_co_trong_ky_nt Into #tktmp_tk From ct00 where 1=0
	
	DECLARE @cmd NVARCHAR(max)

	set @cmd = 'Insert Into #tktmp_tk Select  ma_kh, sum(ps_no) as Ps_no_trong_ky, sum(ps_no_nt) as Ps_no_trong_ky_nt,
				   sum(ps_co) as Ps_co_trong_ky, sum(ps_co_nt) as Ps_co_trong_ky_nt
				   From ct00 Where ngay_ct between ''' + @StartDate + ''' and ''' +  @EndDate 
				   + ''' and ' + @Condition	+	 
				' Group By ma_kh '
	print @cmd
	Exec sp_executesql @cmd
	
	UPDATE #tktmp_tk
		SET Ps_no_trong_ky = Ps_no_trong_ky - Ps_co_trong_ky,
		Ps_no_trong_ky_nt = Ps_no_trong_ky_nt - Ps_co_trong_ky_nt
	
	UPDATE #tktmp_tk
		SET Ps_co_trong_ky = CASE WHEN Ps_no_trong_ky > 0 THEN 0 ELSE -Ps_no_trong_ky END,
		Ps_co_trong_ky_nt = CASE WHEN Ps_no_trong_ky_nt > 0 THEN 0 ELSE -Ps_no_trong_ky_nt END,
		Ps_no_trong_ky = CASE WHEN Ps_no_trong_ky > 0 THEN Ps_no_trong_ky ELSE 0 END,
		Ps_no_trong_ky_nt = CASE WHEN Ps_no_trong_ky_nt > 0 THEN Ps_no_trong_ky_nt ELSE 0 END

	--Thêm cột stt và tên khách hàng
	Select a.ma_kh,b.ten_kh, a.Ps_no_trong_ky, 
	a.Ps_co_trong_ky, a.Ps_no_trong_ky_nt, a.Ps_co_trong_ky_nt  
	Into #tmp_tk From #tktmp_tk a, dmkh b where a.ma_kh=b.ma_kh 

	Insert Into #du_dau_ky_cuoiky Select ma_kh, ten_kh, 0, 0, 0, 0, Ps_no_trong_ky, Ps_co_trong_ky, Ps_no_trong_ky_nt, Ps_co_trong_ky_nt, 0, 0, 0, 0 From #tmp_tk

	-----------cuoi ky------------
	
	--Lấy cấu trúc cdkh11
	SELECT ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #ck 
	FROM cdkh11 
	WHERE 1 = 0
	
	--Gọi store tính số dư cuối kỳ
	Exec GetSDKH 1, @EndDate, @Condition, 'INSERT INTO #ck(ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	--Nhóm lại theo khách hàng để tính số dư tài khoản cha
	select ma_kh, sum(du_no00) as Du_no_cuoi_ky, sum(du_co00) as Du_co_cuoi_ky,
				  sum(du_no_nt00) as Du_no_cuoi_ky_nt, sum(du_co_nt00) as Du_co_cuoi_ky_nt
	Into #cktmp_ck	From #ck Group By ma_kh

	UPDATE #cktmp_ck
		SET Du_no_cuoi_ky = Du_no_cuoi_ky - Du_co_cuoi_ky,
		Du_no_cuoi_ky_nt = Du_no_cuoi_ky_nt - Du_co_cuoi_ky_nt
	
	UPDATE #cktmp_ck
		SET Du_co_cuoi_ky = CASE WHEN Du_no_cuoi_ky > 0 THEN 0 ELSE -Du_no_cuoi_ky END,
		Du_co_cuoi_ky_nt = CASE WHEN Du_no_cuoi_ky_nt > 0 THEN 0 ELSE -Du_no_cuoi_ky_nt END,
		Du_no_cuoi_ky = CASE WHEN Du_no_cuoi_ky > 0 THEN Du_no_cuoi_ky ELSE 0 END,
		Du_no_cuoi_ky_nt = CASE WHEN Du_no_cuoi_ky_nt > 0 THEN Du_no_cuoi_ky_nt ELSE 0 END

	--Thêm cột stt và tên khách hàng
	Select a.ma_kh,b.ten_kh, a.Du_no_cuoi_ky, 
	a.Du_co_cuoi_ky, a.Du_no_cuoi_ky_nt, a.Du_co_cuoi_ky_nt
	Into #tmp_ck From #cktmp_ck a, dmkh b where a.ma_kh=b.ma_kh 

	Insert Into #du_dau_ky_cuoiky Select ma_kh, ten_kh,0,0,0,0,0,0,0,0, Du_no_cuoi_ky, Du_co_cuoi_ky, Du_no_cuoi_ky_nt, Du_co_cuoi_ky_nt From #tmp_ck
	
	Declare @count as int
	select @count = count(*) From #du_dau_ky_cuoiky
	
	If (@count > 0)
	Begin
		Select ma_kh, ten_kh, Sum(Du_no_dau_ky) as Du_no_dau_ky, Sum(Du_co_dau_ky) as Du_co_dau_ky,
						  Sum(Du_no_dau_ky_nt) as Du_no_dau_ky_nt, Sum(Du_co_dau_ky_nt) as Du_co_dau_ky_nt,
						  Sum(Ps_no_trong_ky) as Ps_no_trong_ky, Sum(Ps_co_trong_ky) as Ps_co_trong_ky, Sum(Ps_no_trong_ky_nt) as Ps_no_trong_ky_nt, Sum(Ps_co_trong_ky_nt) as Ps_co_trong_ky_nt,
						  sum(Du_no_cuoi_ky) as Du_no_cuoi_ky, Sum(Du_co_cuoi_ky) as Du_co_cuoi_ky,
						  Sum(Du_no_cuoi_ky_nt) as Du_no_cuoi_ky_nt, Sum(Du_co_cuoi_ky_nt) as Du_co_cuoi_ky_nt
		From #du_dau_ky_cuoiky Group by ma_kh, ten_kh
	End
	Else
	Begin
		Insert Into #du_dau_ky_cuoiky Select  '','',0,0,0,0,0,0,0,0,0,0,0,0
		Select * From #du_dau_ky_cuoiky
	End
End



