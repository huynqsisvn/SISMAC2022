IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLSO11' AND type = 'P')
 DROP PROCEDURE [GLSO11]

GO
 CREATE PROCEDURE [dbo].[GLSO11]
(
	--cac bien bat buoc nhap
	@tk udt_para_ma_dm,
	@ngay_ct1 varchar(8),
	@ngay_ct2 varchar(8),
	@gop_tk int,
	@ma_dvcs udt_para_ma_dm
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @ngay_ct0 udt_ngay_ct-- Ngày đầu năm
	DECLARE @ky_mo_so udt_ngay_ct -- Kỳ mở sổ
	SELECT @ky_mo_so = ngay_ky1 FROM dmstt
	--Nếu kỳ mở sổ có year = year hiện tại thì ngày đầu năm(ngay_ct0) = ngay_mo_so(ky_mo_so)
	IF datepart(year,@ky_mo_so) = datepart(year,getdate())
		BEGIN
			SELECT @ngay_ct0 = @ky_mo_so
		END
	--Neu year cua ky mo so < year hien tai thi ngay_dau_nam la ngay 01/01/year_hientai
	ELSE
		BEGIN
			SELECT @ngay_ct0 = dbo.GetStartDate(getdate())
		END
	
	DECLARE @nam udt_nam
	SET @nam = YEAR(@ngay_ct0)
	
	DECLARE @tk_con udt_para_ma_dm
	SET @tk_con = @tk + '%'
	print @tk_con
	-- lay cau truc table #glso1 từ view v_glso11
	SELECT CAST(NULL AS INT) as stt, *, 
			(select udt_dtt from udt where 1 = 0) as trang, 
			(select udt_dtt from udt where 1 = 0) as dong
	INTO #glso11
	FROM v_GLSO11 where 1=0

	-- Xay dung cấu trúc table #glso11_dk_tk_ck 
	SELECT tk,
		   (select udt_tien from udt where 1 = 0) AS no_dk, (select udt_tien_nt from udt where 1 = 0) AS no_dk_nt,
		   (select udt_tien from udt where 1 = 0) AS co_dk, (select udt_tien_nt from udt where 1 = 0) AS co_dk_nt,
		   (select udt_tien from udt where 1 = 0) AS ps_no, (select udt_tien_nt from udt where 1 = 0) AS ps_no_nt,
		   (select udt_tien from udt where 1 = 0) AS ps_co, (select udt_tien_nt from udt where 1 = 0) AS ps_co_nt,
		   (select udt_tien from udt where 1 = 0) AS no_ck, (select udt_tien_nt from udt where 1 = 0) AS no_ck_nt,
		   (select udt_tien from udt where 1 = 0) AS co_ck, (select udt_tien_nt from udt where 1 = 0) AS co_ck_nt
	INTO #glso11_dk_tk_ck
	FROM v_GLSO11 where 1=0	

	Insert Into #glso11_dk_tk_ck Select @tk, 0,0,0,0,0,0,0,0,0,0,0,0
	
	IF @gop_tk = 0 --không gộp theo tk_du --select * from v_GLSO11
	BEGIN
		IF @ma_dvcs != '%'
		Begin
			INSERT INTO #glso11(stt_rec, stt_rec0, tk, ten_tk, ten_tk2, 
				  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh,ten_kh2, dia_chi,
				  ma_dvcs, dien_giai, tk_du,trang, dong, ten_tk_du,ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
				  ps_no, ps_co, ps_no_nt, ps_co_nt) 
			SELECT stt_rec, stt_rec0, tk, ten_tk, ten_tk2, 
				  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh,ten_kh2, dia_chi,
				  ma_dvcs, dien_giai, tk_du, 0 as trang, 0 as dong, ten_tk_du,ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
				  ps_no, ps_co, ps_no_nt, ps_co_nt
			FROM v_GLSO11 
			WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
				AND tk LIKE @tk_con AND ma_dvcs LIKE @ma_dvcs
		End
		ELSE
		Begin
			INSERT INTO #glso11(stt_rec, stt_rec0,tk, ten_tk, ten_tk2, 
				  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh, ten_kh2, dia_chi,
				  ma_dvcs, dien_giai, tk_du,trang, dong, ten_tk_du,ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
				  ps_no, ps_co, ps_no_nt, ps_co_nt) 
			SELECT stt_rec, stt_rec0, tk, ten_tk, ten_tk2, 
			  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh, ten_kh2, dia_chi,
			  ma_dvcs, dien_giai, tk_du, 0 as trang, 0 as dong, ten_tk_du,ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
			  ps_no, ps_co, ps_no_nt, ps_co_nt
			FROM v_GLSO11 
			WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
				AND tk LIKE @tk_con
		End
		
		--cap nhat so trang, so dong
		--Update a Set a.trang = b.trang, a.dong = b.dong
		--From #glso11 a LEFT OUTER JOIN dbo.ctnkc b 
		--				ON a.tk_du = b.tk AND a.stt_rec = b.stt_rec 
		--					AND a.stt_rec0 = b.stt_rec0
		--					AND a.tk = b.tk_du 
	END
	ELSE IF @gop_tk = 1 -- gộp theo tk_du
		BEGIN
			--Neu la gop khong quan tam stt_rec0
			IF @ma_dvcs != '%'
			Begin
				INSERT INTO #glso11(stt_rec, stt_rec0, tk_du,trang, dong, tk, ten_tk, ten_tk2, 
					  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh,ten_kh2,dia_chi,
					  ma_dvcs, dien_giai, ten_tk_du,ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
					  ps_no, ps_co, ps_no_nt, ps_co_nt) 
				SELECT stt_rec, MAX(stt_rec0), tk_du, 0 as trang, 0 as dong, MAX(tk), MAX(ten_tk) , MAX(ten_tk2), 
				  MAX(ma_qs), MAX(ngay_ct), MAX(ngay_lct), MAX(ma_ct_in), MAX(so_ct),MAX(stt_ct_nkc),MAX(nh_dk), MAX(ma_kh), MAX(ten_kh),MAX(ten_kh2), MAX(dia_chi),
				  MAX(ma_dvcs) as ma_dvcs, MAX(dien_giai0) as dien_giai, MAX(ten_tk_du),MAX(ten_tk_du2), MAX(ma_vv), max(ma_px),MAX(ma_ct), MAX(ma_nt), AVG(ty_gia), 
				  SUM(ps_no),
				  SUM(ps_co),
				  SUM(ps_no_nt),
				  SUM(ps_co_nt)
				FROM v_GLSO11
				WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
					AND tk LIKE @tk_con AND ma_dvcs LIKE @ma_dvcs
				GROUP BY stt_rec, tk_du
			End
			ELSE
			Begin
				INSERT INTO #glso11(stt_rec, stt_rec0, tk_du,trang, dong, tk, ten_tk, ten_tk2, 
					  ma_qs, ngay_ct, ngay_lct, ma_ct_in, so_ct,stt_ct_nkc,nh_dk, ma_kh, ten_kh, ten_kh2, dia_chi,
					  ma_dvcs, dien_giai, ten_tk_du, ten_tk_du2, ma_vv,ma_px, ma_ct, ma_nt, ty_gia, 
					  ps_no, ps_co, ps_no_nt, ps_co_nt) 
				SELECT stt_rec, MAX(stt_rec0), tk_du, 0 as trang, 0 as dong, MAX(tk), MAX(ten_tk) , MAX(ten_tk2), 
				  MAX(ma_qs), MAX(ngay_ct), MAX(ngay_lct), MAX(ma_ct_in), MAX(so_ct),MAX(stt_ct_nkc),MAX(nh_dk), MAX(ma_kh), MAX(ten_kh), MAX(ten_kh2),MAX(dia_chi),
				  MAX(ma_dvcs) as ma_dvcs, MAX(dien_giai0) as dien_giai, MAX(ten_tk_du), MAX(ten_tk_du2), MAX(ma_vv),MAX(ma_px), MAX(ma_ct), MAX(ma_nt), AVG(ty_gia), 
				  SUM(ps_no),
				  SUM(ps_co),
				  SUM(ps_no_nt),
				  SUM(ps_co_nt)
				FROM v_GLSO11
				WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2
					AND tk LIKE @tk_con 
				GROUP BY stt_rec, tk_du
			End
			
			--cap nhat so trang, so dong
			--Update a Set a.trang = b.trang, a.dong = b.dong
			--From #glso11 a LEFT OUTER JOIN dbo.ctnkc b 
			--	ON a.stt_rec = b.stt_rec AND 
			--	   a.stt_rec0 = CASE WHEN a.ma_ct LIKE 'PK1' THEN b.stt_rec0 ELSE a.stt_rec0 END
			--	   AND (a.tk_du = b.tk AND 
			--			   b.tk_du LIKE '%' + RTRIM(a.tk) + '%' OR
			--			   a.tk = b.tk AND NOT EXISTS
		   --                       (SELECT     1 AS Expr1
		   --                         FROM          dbo.ctnkc 
		   --                         WHERE      (stt_rec = a.stt_rec) AND (a.tk_du = RTRIM(tk)) AND (tk_du LIKE '%' + RTRIM(a.tk) + '%')
		   --                        ) 
		   --                     AND b.tk_du LIKE '%' + RTRIM(a.tk_du) + '%'
		   --                     )
                        
			--UPDATE #glso11
			--SET trang = b.trang,
			--	dong = b.dong
			--FROM #glso11 a INNER JOIN ctnkc b ON a.tk_du = b.tk AND a.stt_rec = b.stt_rec
			--WHERE a.ma_ct LIKE 'PK1'
			
		END;

	--Lưu số dư đầu, ps, số dư cuối vào #glso1_dk_tk_ck
	SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #dktk
		FROM cdtk 
		WHERE 1 = 0
			

	Declare @Condition as varchar(100)
	set @Condition = '1=1 and tk like ' + '''' + @tk_con + ''''
	IF @ma_dvcs != '%'
		SET @Condition = @Condition + ' AND ma_dvcs LIKE ''' + @ma_dvcs + ''''
	EXEC dbo.GetSDTK_dvcs 0, @ngay_ct1, @Condition, 'INSERT INTO #dktk(ma_dvcs,tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	Select Sum(du_no00) as du_no00, Sum(du_co00) as du_co00, Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00 
	Into #dktk_me From #dktk

	UPDATE #dktk_me
		SET du_no00 = du_no00 - du_co00,
		du_no_nt00 = du_no_nt00 - du_co_nt00
	
	UPDATE #dktk_me
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END

	Update #glso11_dk_tk_ck set no_dk = du_no00, co_dk = du_co00, no_dk_nt = du_no_nt00, co_dk_nt = du_co_nt00
	From #dktk_me

	----Lưu phát sinh trong ky (trk)
	Select Sum(ps_no) as ps_no_trk, Sum(ps_co) as ps_co_trk, Sum(ps_no_nt) as ps_no_nt_trk, Sum(ps_co_nt) as ps_co_nt_trk
	Into #trktk
	From #glso11 


	Update #glso11_dk_tk_ck set ps_no = ps_no_trk, ps_co = ps_co_trk, ps_no_nt = ps_no_nt_trk, ps_co_nt = ps_co_nt_trk
	From #trktk
	
	----Lưu số dư cuối kỳ (ck)
	SELECT ma_dvcs,tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #cktk
		FROM cdtk 
		WHERE 1 = 0

	set @Condition = '1=1 and tk like ' + '''' + @tk_con + ''''
	IF @ma_dvcs != '%'
		SET @Condition = @Condition + ' AND ma_dvcs LIKE ''' + @ma_dvcs + ''''
	EXEC dbo.GetSDTK_dvcs 1, @ngay_ct2, @Condition, 'INSERT INTO #cktk(ma_dvcs,tk, du_no00, du_co00, du_no_nt00, du_co_nt00)'

	Select Sum(du_no00) as du_no00, Sum(du_co00) as du_co00, Sum(du_no_nt00) as du_no_nt00, Sum(du_co_nt00) as du_co_nt00 
	Into #cktk_me From #cktk
 
	UPDATE #cktk_me
		SET du_no00 = du_no00 - du_co00,
		du_no_nt00 = du_no_nt00 - du_co_nt00
	
	UPDATE #cktk_me
		SET du_co00 = CASE WHEN du_no00 > 0 THEN 0 ELSE -du_no00 END,
		du_co_nt00 = CASE WHEN du_no_nt00 > 0 THEN 0 ELSE -du_no_nt00 END,
		du_no00 = CASE WHEN du_no00 > 0 THEN du_no00 ELSE 0 END,
		du_no_nt00 = CASE WHEN du_no_nt00 > 0 THEN du_no_nt00 ELSE 0 END
	
	
	Update #glso11_dk_tk_ck set no_ck = du_no00, co_ck = du_co00, no_ck_nt = du_no_nt00, co_ck_nt = du_co_nt00
	From #cktk_me
	
	DECLARE @Stt INT
	SET @Stt = 0
	UPDATE #glso11 SET @Stt = @Stt + 1, stt = @Stt

	;WITH CTE
	AS
	(
		Select DISTINCT ngay_ct,stt_ct_nkc, so_ct, stt_rec
		From  #glso11 
	)
	Select ROW_NUMBER() OVER(ORDER BY ngay_ct,stt_ct_nkc, so_ct, stt_rec) as stt, stt_rec
	INTO #NoTmp
	From  CTE
	
	;WITH CTE
	AS
	(
		Select ROW_NUMBER() OVER(PARTITION BY ngay_ct,stt_ct_nkc, so_ct, stt_rec
			ORDER BY ngay_ct,stt_ct_nkc, so_ct, stt_rec,nh_dk, stt_rec0, trang) as stt1, *
		From  #glso11 
	)
	UPDATE a SET stt = CASE WHEN c.stt1 = 1 THEN b.stt ELSE NULL END
		FROM #glso11 a JOIN #NoTmp b ON a.stt_rec = b.stt_rec
			JOIN CTE c ON a.stt = c.stt
		
		
		
	update #glso11 set ma_nt='', ty_gia=null where ma_nt = (select [value] from options where name = 'M_MA_NT0') --'VND'
	--Trả về kết quả
	SELECT *,
		--ROW_NUMBER() OVER(order by ngay_ct,stt_ct_nkc, so_ct, stt_rec,nh_dk, stt_rec0, trang) as stt,
	    isnull((Select Top 1 ps_no From ct00 where 1=0),0) as idu_no,
		isnull((Select Top 1 ps_no From ct00 where 1=0),0) as idu_co,
		isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as idu_no_nt,
		isnull((Select Top 1 ps_no_nt From ct00 where 1=0),0) as idu_co_nt
		
	FROM #glso11 order by ngay_ct,stt_ct_nkc, so_ct, stt_rec,nh_dk, stt_rec0, trang
	
	SELECT * FROM #glso11_dk_tk_ck
END

