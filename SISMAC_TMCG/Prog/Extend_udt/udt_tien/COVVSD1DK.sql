IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COVVSD1DK' AND type = 'P')
 DROP PROCEDURE [COVVSD1DK]

GO

CREATE PROCEDURE [dbo].[COVVSD1DK] 
(
	@du_kh_yn	int,
	@date		varchar(12),
	@filter		nvarchar(max),
	@condition	nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
	
	
	--Lấy cấu trúc của cdvv
	SELECT ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
		INTO #dk
		FROM cdvv 
		WHERE 1 = 0
		
	--Gọi store tính số dư
	Exec GetSDVV 0, @date, @condition, 'INSERT INTO #dk(ma_kh, ma_vv, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	
	--Select * From #dk
	
	Select a.ma_vv, max(a.tk) as tk, max(b.ma_vv_me) as ma_vv_me, space(8) as ma_kh, (select udt_ten_dien_giai from udt) as ten_kh,
		   (select udt_ten_dien_giai from udt) as ten_kh2, max(b.ten_vv) as ten_vv, max(b.ten_vv2) as ten_vv2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '1' as fsort, space(128) as treesort, 
		   CAST(a.ma_vv as NVARCHAR(MAX)) as chacon, CAST(0 as BIT) as cadd
	Into #tarbcqtcdvv		
	From #dk a, dmvv b
	Where a.ma_vv = b.ma_vv
	Group by a.ma_vv
	Order by a.ma_vv
	
	--Select * From #tarbcqtcdvv
	
	if @du_kh_yn = 1
	Begin
		print '@du_kh_yn = 1'
		Select a.ma_vv, max(a.tk) as tk, max(b.ma_vv_me) as ma_vv_me, a.ma_kh, max(c.ten_kh) as ten_kh,
		   max(c.ten_kh2) as ten_kh2, max(b.ten_vv) as ten_vv, max(b.ten_vv2) as ten_vv2,
		   sum(a.du_no00) as du_no, sum(a.du_co00) as du_co, sum(a.du_no_nt00) as du_no_nt, sum(a.du_co_nt00) as du_co_nt,	
		   '5' as ftage, space(100) as ftag, '2' as fsort, space(128) as treesort, 
		   CAST(a.ma_vv as NVARCHAR(MAX)) as chacon, CAST(0 as BIT) as cadd
		Into #tarbcqtcdvvAdd		
		From #dk a LEFT OUTER JOIN dmvv b ON a.ma_vv = b.ma_vv LEFT OUTER JOIN  dmkh c
				ON a.ma_kh = c.ma_kh
		Group by a.ma_vv, a.ma_kh
		Order by a.ma_vv, a.ma_kh
		
		Insert Into #tarbcqtcdvv Select * From #tarbcqtcdvvAdd
		--select * From #tarbcqtcdvvAdd
	End --end if @du_kh_yn = 1
	
	Update #tarbcqtcdvv Set du_no = du_no - du_co
	Update #tarbcqtcdvv Set du_no_nt = du_no_nt - du_co_nt
	
	Update #tarbcqtcdvv Set du_co = - du_no Where du_no <= 0
	Update #tarbcqtcdvv Set du_co_nt = - du_no_nt Where du_no_nt <= 0
	Update #tarbcqtcdvv Set du_no = 0 Where du_no < 0
	Update #tarbcqtcdvv Set du_no_nt = 0 Where du_no_nt < 0
	Update #tarbcqtcdvv Set du_co = 0 Where du_no > 0
	Update #tarbcqtcdvv Set du_co_nt = 0 Where du_no_nt > 0
	
	Select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3
	Into #tarbcqtcdvv_nhvv
	From #tarbcqtcdvv a, dmvv b
	Where a.ma_vv = b.ma_vv
	
	--Select * From #tarbcqtcdvv_nhvv
	
	Declare @ntdu_no udt_tien, @ntdu_co udt_tien,
			@ntdu_no_nt udt_tien_nt, @ntdu_co_nt udt_tien_nt
			
	Select @ntdu_no = du_no, @ntdu_co = du_co, @ntdu_no_nt = du_no_nt, @ntdu_co_nt = du_co_nt
	From #tarbcqtcdvv Where fsort = '1'

	Declare @Cmd as nvarchar(MAX)
	SELECT 0 as a INTO #kqTmp
	--Nhom theo khach hang
	if @du_kh_yn = 1
	Begin
		--Select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3
		--Into #Result
		--From #tarbcqtcdvv a, dmvv b 
		--Where a.ma_vv = b.ma_vv
		--order by ma_vv, fsort, tk
		
		--Set @Cmd = 'Select * From #Result Where ' + @filter 
		--Exec sp_executesql @Cmd
		
		Set @Cmd = 'Select *, CAST(0 as INT) as bold INTO #kqTmp000 From #tarbcqtcdvv_nhvv Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_vv, fsort, tk'
					+';exec CopyColumnFromTable ''#kqTmp000'', ''#kqTmp'' ;drop table #kqTmp000;'
		Exec sp_executesql @Cmd
	End --if @du_kh_yn = 1
	--Khong nhom theo khach hang
	else
	Begin
		--Select * Into #ttempxyz0 From #tarbcqtcdvv Where ftage = '5'
		--Select a.*, b.nh_vv1, b.nh_vv2, b.nh_vv3 
		--Into #Result0
		--From #ttempxyz0 a, dmvv b
		--Where a.ma_vv = b.ma_vv
		
		--Set @Cmd = 'Select * From #Result0 Where ' + @filter 
		--Exec sp_executesql @Cmd
		Select * Into #ttempxyz0 From #tarbcqtcdvv_nhvv Where ftage = '5'
		Set @Cmd = 'Select *, CAST(0 as INT) as bold INTO #kqTmp000 From #ttempxyz0 Where ' + @filter 
					+ ' and abs(du_no) + abs(du_co) <> 0 Order by ma_vv, fsort, tk'
					+';exec CopyColumnFromTable ''#kqTmp000'', ''#kqTmp'' ;drop table #kqTmp000;'
					
		Exec sp_executesql @Cmd
	End
	if @du_kh_yn = 1
		UPDATE #kqTmp SET bold = CASE WHEN fsort = 1 THEN 1 ELSE 0 END
	SELECT 'Out', * FROM  #kqTmp
	

	--table tong cong
	Set @Cmd = '
	Select sum(du_no) as du_no, sum(du_co) as du_co,
		   sum(du_no_nt) as du_no_nt, sum(du_co_nt) as du_co_nt
	Into #TongCong
	From #tarbcqtcdvv_nhvv Where fsort = ''1'' and ' + @filter + ';Select * From #TongCong'
	Exec sp_executesql @Cmd

	;WITH CTE
	AS
	(
		SELECT CAST(0 as BIT) as cadd, a.ma_vv, ma_vv_me, CAST(ma_vv as NVARCHAR(MAX)) as chacon FROM dmvv a WHERE a.ma_vv IN (SELECT b.ma_vv FROM #kqTmp b)
		UNION ALL
		SELECT CAST(1 as BIT) as cadd, b.ma_vv, b.ma_vv_me, b.ma_vv + a.chacon FROM CTE a JOIN dmvv b ON a.ma_vv_me = b.ma_vv
	)
	SELECT * INTO #Listvvchacon FROM CTE
	
	INSERT INTO #kqTmp(ma_vv, ma_vv_me, cadd, du_no, du_co, du_no_nt, du_co_nt)
		SELECT DISTINCT a.ma_vv, a.ma_vv_me, a.cadd, 0, 0, 0, 0 FROM #Listvvchacon a LEFT JOIN #kqTmp b ON a.ma_vv = b.ma_vv WHERE b.ma_vv IS NULL
		
	;WITH CTE
	AS
	(
		SELECT ma_vv, ma_vv_me, CAST(ma_vv as NVARCHAR(MAX)) as chacon, 
			du_no, du_co, du_no_nt, du_co_nt FROM #kqTmp WHERE ISNULL(ma_vv_me, '') = ''
		UNION ALL
		SELECT b.ma_vv, b.ma_vv_me, b.ma_vv + a.chacon, 
			b.du_no, b.du_co, b.du_no_nt, b.du_co_nt FROM CTE a JOIN #kqTmp b ON a.ma_vv = b.ma_vv_me
	)
	SELECT * INTO #schacon FROM CTE

	UPDATE a SET du_no = a.du_no + b.du_no, du_co = a.du_co + b.du_co,
					du_no_nt = a.du_no_nt + b.du_no_nt, du_co_nt = a.du_co_nt + b.du_co_nt
		FROM #kqTmp a JOIN (
			SELECT b.ma_vv_me, 
				SUM(du_no) as du_no, SUM(du_co) as du_co, 
				SUM(du_no_nt) as du_no_nt, SUM(du_co_nt) as du_co_nt 
			FROM #schacon b WHERE ISNULL(b.ma_vv_me, '') != '' GROUP BY b.ma_vv_me) b ON a.ma_vv = b.ma_vv_me
		
	
	UPDATE a SET chacon = b.chacon, bold = CASE WHEN a.ma_vv_me = '' THEN 1 ELSE 0 END
		FROM #kqTmp a JOIN #schacon b ON a.ma_vv = b.ma_vv
		
	UPDATE a SET ten_vv = b.ten_vv, ten_vv2 = b.ten_vv2
		FROM #kqTmp a JOIN dmvv b ON a.ma_vv = b.ma_vv

	
	SELECT 'ChaCon', * FROM  #kqTmp	ORDER BY chacon
End

--exec [dbo].[COVVSD1DK] 0, '20110201','1=1 ','1=1 and tk like ''632A'''
