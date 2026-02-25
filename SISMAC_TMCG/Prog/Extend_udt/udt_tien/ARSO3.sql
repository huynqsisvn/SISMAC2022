IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARSO3' AND type = 'P')
 DROP PROCEDURE [ARSO3]

GO
 CREATE PROCEDURE [dbo].[ARSO3]
(
	@tk udt_para_ma_dm,
	@ma_kh udt_para_ma_dm,
	@tu_ngay varchar(8),
	@den_ngay varchar(8),
	@ma_dvcs udt_para_ma_dm,
	@filter nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
	
	Declare @condition as nvarchar(max)
	Set @condition = ' 1=1 '
	Set @condition = @condition + ' and tk like ''' + @tk + '%'' and ma_kh like ''' + @ma_kh + '%'' and ma_dvcs like ''' + @ma_dvcs + '%'''
	

	--Lấy cấu trúc cdkh11
	SELECT ma_dvcs,ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
	INTO #dk 
	FROM cdkh11 
	WHERE 1 = 0
	
	--Gọi store tính số dư
	Exec [GetSDKH_DVCS] 0, @tu_ngay, @condition, 'INSERT INTO #dk(ma_dvcs,ma_kh, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'
	
	Select Sum(du_no00) as du_no_dau_ky, Sum(du_co00) as du_co_dau_ky,
		   Sum(du_no_nt00) as du_no_dau_ky_nt, Sum(du_co_nt00) as du_co_dau_ky_nt
	Into #sddk
	From #dk

	Update #sddk Set du_no_dau_ky = du_no_dau_ky - du_co_dau_ky, 
					 du_co_dau_ky = 0,
					 du_no_dau_ky_nt = du_no_dau_ky_nt - du_co_dau_ky_nt,
					 du_co_dau_ky_nt = 0
					 
	--Tinh phat sinh trong ky
	SELECT  stt_rec, stt_rec0, stt_rec + stt_rec0 AS rec_id,
			ma_ct_in   as ma_ct0,
			stt_ct_nkc,
			ngay_ct0, so_ct0, ngay_ct, ngay_lct, ma_thck, so_ct, ma_vv, tk_du, 
			ps_no, ps_co, v_ct00.ma_nt, ty_gia, ty_gia_ht2, ps_no_nt, ps_co_nt, dien_giai, 
			ong_ba, ma_ct,nh_dk,
			dmtk.ten_tk as ten_tk_du, dmtk.ten_tk2 as ten_tk_du2, 
			(Select udt_so_luong From udt ) as so_luong,
			(Select udt_gia From udt ) as gia,
			(Select udt_gia_nt From udt ) as gia_nt,
			(Select udt_tien From udt ) as tien,
			(Select udt_tien_nt From udt ) as tien_nt,
			(Select udt_tien From udt ) as so_du_no,
			(Select udt_tien_nt From udt ) as so_du_co,
			(Select udt_tien From udt ) as so_du_no_nt,
			(Select udt_tien_nt From udt ) as so_du_co_nt,
			ct_nxt,
			ma_dvcs
	INTO #glNkcsc		 
	FROM v_ct00 LEFT JOIN dmtk ON v_ct00.tk_du = dmtk.tk
	WHERE (ngay_ct between @tu_ngay and @den_ngay) and v_ct00.tk like @tk + '%' and ma_kh like @ma_kh + '%' and ma_dvcs like @ma_dvcs + '%'
	ORDER BY ngay_ct, stt_ct_nkc,stt_rec, so_ct,nh_dk
	
	
	Select Sum(ps_no) as ps_no, Sum(ps_co) as ps_co,
		   Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt
	Into #pstk
	From #glNkcsc
	
	Update #glNkcsc Set ngay_ct0 = b.ngay_ct0, so_ct0 = b.so_ct0
	From #glNkcsc a left join ctgt30 b on a.stt_rec = b.stt_rec
	
	
									
	--Update #glNkcsc Set ma_ct0 = b.ma_ct_in, stt_ct_nkc = b.stt_ct_nkc
	--From #glNkcsc a left join dmct b on a.ma_ct = b.ma_ct
	
	--Tao cau truc bang chua thong tin so du
	Select ps_no as du_no_dau_ky, ps_no as du_co_dau_ky, 
		   ps_no_nt as du_no_dau_ky_nt, ps_no_nt as du_co_dau_ky_nt, 
		   ps_no, ps_co, ps_no_nt, ps_co_nt,
		   ps_no as du_no_cuoi_ky, ps_no as du_co_cuoi_ky, 
		   ps_no_nt as du_no_cuoi_ky_nt, ps_no_nt as du_co_cuoi_ky_nt
	Into #SoDu
	From ct00
	Where 1=0
	
	--Them so du dau ky
	Insert Into #SoDu(du_no_dau_ky,du_co_dau_ky,du_no_dau_ky_nt,du_co_dau_ky_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,du_no_cuoi_ky,du_co_cuoi_ky,du_no_cuoi_ky_nt,du_co_cuoi_ky_nt)
	Select du_no_dau_ky, du_co_dau_ky, du_no_dau_ky_nt, du_co_dau_ky_nt,
		   0, 0, 0, 0, 0, 0, 0, 0 
	From #sddk
	
	--Them phat sinh trong ky
	Insert Into #SoDu(du_no_dau_ky,du_co_dau_ky,du_no_dau_ky_nt,du_co_dau_ky_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,du_no_cuoi_ky,du_co_cuoi_ky,du_no_cuoi_ky_nt,du_co_cuoi_ky_nt)
	Select 0, 0, 0, 0, ps_no,ps_co,ps_no_nt,ps_co_nt,
		   0, 0, 0, 0
	From #pstk
	
	Select Sum(du_no_dau_ky) as du_no_dau_ky, Sum(du_co_dau_ky) as du_co_dau_ky,
		   Sum(du_no_dau_ky_nt) as du_no_dau_ky_nt, Sum(du_co_dau_ky_nt) as du_co_dau_ky_nt,
		   Sum(ps_no) as ps_no, Sum(ps_co) as ps_co, Sum(ps_no_nt) as ps_no_nt, Sum(ps_co_nt) as ps_co_nt,
		   Sum(du_no_cuoi_ky) as du_no_cuoi_ky, Sum(du_co_cuoi_ky) as du_co_cuoi_ky,
		   Sum(du_no_cuoi_ky_nt) as du_no_cuoi_ky_nt, Sum(du_co_cuoi_ky_nt) as du_co_cuoi_ky_nt
	Into #SumSoDu
	From #SoDu	
	
	UPDATE #SumSoDu
	SET du_no_dau_ky = Case When du_no_dau_ky >= 0 Then du_no_dau_ky Else 0 End,
				 	    du_co_dau_ky = Case When du_no_dau_ky >= 0 Then 0 Else -du_no_dau_ky End,
						du_no_dau_ky_nt = Case When du_no_dau_ky_nt >= 0 Then du_no_dau_ky_nt Else 0 End,
						du_co_dau_ky_nt = Case When du_no_dau_ky_nt >= 0 Then 0 Else -du_no_dau_ky_nt End		
	--Phucmh sửa đoạn sum số dư cuối kỳ
	UPDATE #SumSoDu Set du_no_cuoi_ky = (du_co_dau_ky - du_no_dau_ky) + ps_co - ps_no,
						du_no_cuoi_ky_nt = (du_co_dau_ky_nt - du_no_dau_ky_nt) + ps_co_nt - ps_no_nt;
						
	   Update #SumSoDu Set du_no_cuoi_ky = Case When du_no_cuoi_ky <= 0 Then -du_no_cuoi_ky Else 0 End,
				 	    du_co_cuoi_ky = Case When du_no_cuoi_ky >= 0 Then du_no_cuoi_ky Else 0 End,
						du_no_cuoi_ky_nt = Case When du_no_cuoi_ky_nt <= 0 Then -du_no_cuoi_ky_nt Else 0 End,
						du_co_cuoi_ky_nt = Case When du_no_cuoi_ky_nt >= 0 Then du_no_cuoi_ky_nt Else 0 End						   			
	--Update #SumSoDu Set du_no_cuoi_ky = du_no_dau_ky + ps_no - ps_co,
	-- 				    du_no_cuoi_ky_nt = du_no_dau_ky_nt + ps_no_nt - ps_co_nt 

 --   Update #SumSoDu Set du_no_cuoi_ky = Case When du_no_cuoi_ky >= 0 Then du_no_cuoi_ky Else 0 End,
	--			 	    du_co_cuoi_ky = Case When du_no_cuoi_ky >= 0 Then 0 Else -du_no_cuoi_ky End,
	--					du_no_cuoi_ky_nt = Case When du_no_cuoi_ky_nt >= 0 Then du_no_cuoi_ky_nt Else 0 End,
	--					du_co_cuoi_ky_nt = Case When du_no_cuoi_ky_nt >= 0 Then 0 Else -du_no_cuoi_ky_nt End						   
						
	Declare @du_dau_ky as udt_tien
	Declare @du_dau_ky_nt as udt_tien_nt
	Set @du_dau_ky = 0
	Set @du_dau_ky_nt = 0
	
	Select @du_dau_ky = du_no_dau_ky - du_co_dau_ky ,
		   @du_dau_ky_nt = du_no_dau_ky_nt - du_co_dau_ky_nt 	
	From #SumSoDu
	
	
	Update #glNkcsc Set   @du_dau_ky = so_du_no = ps_no - ps_co + @du_dau_ky,
						  @du_dau_ky_nt = so_du_no_nt = ps_no_nt - ps_co_nt + @du_dau_ky_nt
	
	
	Update #glNkcsc Set so_du_no = Case When so_du_no >=0 Then so_du_no Else 0 End,
						so_du_co = Case When so_du_no >=0 Then 0 Else -so_du_no End,
						so_du_no_nt = Case When so_du_no_nt >=0 Then so_du_no_nt Else 0 End,
						so_du_co_nt = Case When so_du_no_nt >=0 Then 0 Else -so_du_no_nt End
	
	Select *,(select udt_ma_nt from udt) AS ma_nt From #SumSoDu
	
	Select ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct, stt_ct_nkc,stt_rec, so_ct,nh_dk) as rn, * 
		INTO #tmp 
	From #glNkcsc 
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc,stt_rec, so_ct,nh_dk) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	SELECT * FROM #result ORDER BY ngay_ct, stt_ct_nkc,stt_rec, so_ct,nh_dk, rn;
End



