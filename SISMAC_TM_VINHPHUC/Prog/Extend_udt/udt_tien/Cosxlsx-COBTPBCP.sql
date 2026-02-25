IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Cosxlsx-COBTPBCP' AND type = 'P')
 DROP PROCEDURE [Cosxlsx-COBTPBCP]

GO



--Exec [dbo].[Cosxlsx-COBTPBCP] 2015, 1, 'CTY', 1
CREATE procedure [dbo].[Cosxlsx-COBTPBCP]
(
	@nam int,
	@thang int,
	@ma_dvcs		udt_para_ma_dm,
	@User_id int
)
as
BEGIN

	declare @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @ma_ct udt_ma_ct, @Ma_nt0 udt_ma_nt
	set @ma_ct = 'CO1'
	set @Ngay_ct1 = dbo.GetBop(@nam, @thang)
	set @Ngay_ct2 = dbo.GetEop(@nam, @thang)
	
	SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE name = 'M_MA_NT0'
	
	
	SELECT DISTINCT a.nam, a.thang as ky, a.ma_dvcs, a.ma_ytcp, a.ma_sp, a.ma_bpht, a.so_lsx, ISNULL(a.ma_bpht_th, '') as ma_bpht_th, ISNULL(a.so_lsx_th, '') as so_lsx_th,
		ISNULL(CASE WHEN d.doi_tuong_gt IN (3, 4) THEN c.tk_dd ELSE d.tk_spdd END, '') as tk_no, b.tk_no as tk_co
	INTO #Pstmp
	FROM [Cosxlsx-thsphs] a LEFT JOIN [v_cosxlsx-dmytcp] b ON a.ma_ytcp = b.ma_ytcp
				LEFT JOIN dmbpht c ON a.ma_bpht = c.ma_bpht
				LEFT JOIN v_dmvt d ON a.ma_sp = d.ma_vt
				LEFT JOIN dmtk e ON b.tk_no = e.tk
	WHERE a.nam = @nam and a.thang = @thang 
			and a.ma_dvcs = @ma_dvcs	
			AND b.kc_ck = 1
			AND e.loai_tk = 1
	
	DELETE a 
	FROM #Pstmp a LEFT JOIN dmtk b ON a.tk_no = b.tk
	WHERE a.tk_no = '' OR b.loai_tk != 1
	
	--Xoa ph
	DELETE a
		FROM [cosxlsx-btpbcpph] a
		WHERE NOT EXISTS(SELECT b.ma_ytcp 
								FROM #Pstmp b
								WHERE a.nam = b.nam AND a.ky = b.ky
										AND a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp)
				AND a.nam = @nam and a.ky = @thang 
				AND a.ma_dvcs = @ma_dvcs
				AND a.status = '2' 
	--Luu ph
	INSERT INTO [cosxlsx-btpbcpph](nam, ky, ma_dvcs, ma_ytcp, status, ngay_ct, stt_rec)
		SELECT DISTINCT nam, ky, ma_dvcs, ma_ytcp, '0', @Ngay_ct2, ''
			FROM #Pstmp a
			WHERE NOT EXISTS(SELECT b.ma_ytcp 
								FROM [cosxlsx-btpbcpph] b
								WHERE a.nam = b.nam AND a.ky = b.ky
										AND a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp)
	
	--Xoa ct
	DELETE a
		FROM [cosxlsx-btpbcpct] a
		WHERE a.nam = @nam and a.ky = @thang 
				and a.ma_dvcs = @ma_dvcs
				
				--NOT EXISTS(SELECT b.ma_ytcp 
				--				FROM #Pstmp b
				--				WHERE a.nam = b.nam AND a.ky = b.ky
				--						AND a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp
				--						AND a.ma_sp = b.ma_sp AND a.ma_bpht = b.ma_bpht AND a.so_lsx = b.so_lsx
				--						AND a.tk_no = b.tk_no AND a.tk_co = b.tk_co)
				--AND NOT EXISTS(SELECT c.ma_ytcp 
				--				FROM [cosxlsx-btpbcpph] c
				--				WHERE a.nam = c.nam AND a.ky = c.ky
				--						AND a.ma_dvcs = c.ma_dvcs AND a.ma_ytcp = c.ma_ytcp)
				--AND 
				
	--Luu ct
	INSERT INTO [cosxlsx-btpbcpct](nam, ky, ma_dvcs, ma_ytcp, ma_sp, ma_bpht, so_lsx, ma_bpht_th, so_lsx_th,tk_no, tk_co, nh_dk, nh_dkc)
		SELECT DISTINCT a.nam, a.ky, a.ma_dvcs, a.ma_ytcp, a.ma_sp, a.ma_bpht, a.so_lsx, a.ma_bpht_th, a.so_lsx_th,a.tk_no, a.tk_co,
				n.nh_dk, ROW_NUMBER() OVER(PARTITION BY a.ma_dvcs, a.ma_ytcp, a.ma_bpht_th, a.so_lsx_th
									ORDER BY a.ma_dvcs, a.ma_ytcp, a.ma_bpht_th, a.so_lsx_th, a.tk_no, a.tk_co) as nh_dkc
			FROM #Pstmp a JOIN (
							SELECT ROW_NUMBER() OVER(PARTITION BY a.ma_dvcs, a.ma_ytcp 
									ORDER BY a.ma_dvcs, a.ma_ytcp, a.ma_bpht_th, a.so_lsx_th) as nh_dk,
									a.ma_dvcs, a.ma_ytcp, a.ma_bpht_th, a.so_lsx_th
								FROM #Pstmp a
								GROUP BY a.ma_dvcs, a.ma_ytcp, a.ma_bpht_th, a.so_lsx_th
							) n ON a.ma_dvcs = n.ma_dvcs AND a.ma_ytcp = n.ma_ytcp
										AND a.ma_bpht_th = n.ma_bpht_th AND a.so_lsx_th = n.so_lsx_th
			WHERE NOT EXISTS(SELECT b.ma_ytcp 
								FROM [cosxlsx-btpbcpct] b
								WHERE a.nam = b.nam AND a.ky = b.ky
										AND a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp
										AND a.ma_sp = b.ma_sp AND a.ma_bpht = b.ma_bpht AND a.so_lsx = b.so_lsx
										AND a.ma_bpht_th = b.ma_bpht_th AND a.so_lsx_th = b.so_lsx_th
										AND a.tk_no = b.tk_no AND a.tk_co = b.tk_co)
	
	--Ph
	SELECT ROW_NUMBER() OVER(ORDER BY a.ma_dvcs, a.ma_ytcp) as stt,
			a. *, RTRIM(a.ma_ytcp) + ' - ' + c.ten_ytcp as dien_giai,
			d.ten_post, d.ten_post2, d.ten_act, d.ten_act2,
			x.user_name, y.user_name as user_name0,
			@Ma_nt0 as m_ma_nt0,
			ISNULL((SELECT udt_tien FROM udt), 0) as t_tien
		INTO #Ph
		FROM [cosxlsx-btpbcpph] a LEFT JOIN [v_cosxlsx-dmytcp] c ON a.ma_ytcp = c.ma_ytcp 
									LEFT JOIN dmpost d ON a.status = d.ma_post AND d.ma_ct = @Ma_ct
									LEFT JOIN userinfo x ON a.user_id = x.user_id
									LEFT JOIN userinfo y ON a.user_id0 = y.user_id
		WHERE a.nam = @nam and a.ky = @thang 
				and a.ma_dvcs = @ma_dvcs
				AND c.kc_ck = 1
	--Ct
	SELECT  
			a.*, b.tien,
			c.ten_tk as ten_tk_no, c.ten_tk2 as ten_tk_no2,
			d.ten_tk as ten_tk_co, d.ten_tk2 as ten_tk_co2
		INTO #CtTmp
		FROM [cosxlsx-btpbcpct] a JOIN [Cosxlsx-thsphs] b ON a.nam = b.nam AND a.ky = b.thang
										AND a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp
										AND a.ma_sp = b.ma_sp AND a.ma_bpht = b.ma_bpht AND a.so_lsx = b.so_lsx
								JOIN dmtk c ON a.tk_no = c.tk
								JOIN dmtk d ON a.tk_co = d.tk
		WHERE EXISTS(SELECT b.ma_ytcp 
								FROM #Ph e
								WHERE a.nam = e.nam AND a.ky = e.ky
										AND a.ma_dvcs = e.ma_dvcs AND a.ma_ytcp = e.ma_ytcp)

	;WITH CTE
	AS
	(
		SELECT 0 as tag, tk_no as tk, ten_tk_no as ten_tk, ten_tk_no2 as ten_tk2, tien as ps_no, 0 * tien as ps_co, 
				nam,ky,ma_dvcs,ma_ytcp,ma_sp,ma_bpht,so_lsx,tk_no,tk_co,nh_dk,
				ma_bpht_th,so_lsx_th,nh_dkc
			FROM #CtTmp
		UNION ALL
		SELECT 1 as tag, tk_co as tk, MAX(ten_tk_co) as ten_tk, MAX(ten_tk_co2) as ten_tk2, 0 as ps_no, SUM(tien) as ps_co, 
				nam,ky,ma_dvcs,ma_ytcp, '' as ma_sp,'' as ma_bpht,'' as so_lsx,'' as tk_no,tk_co,nh_dk,
				ma_bpht_th,so_lsx_th,MAX(nh_dkc) as nh_dkc
			FROM #CtTmp
			GROUP BY nam,ky,ma_dvcs,ma_ytcp, nh_dk,ma_bpht_th,so_lsx_th, tk_co
			
	)
	SELECT ROW_NUMBER() OVER(PARTITION BY a.ma_dvcs, a.ma_ytcp 
							ORDER BY a.ma_dvcs, a.ma_ytcp, a.nh_dk, a.nh_dkc, a.tag, a.tk_no, a.tk_co, a.ma_sp, a.so_lsx, a.ma_bpht) as stt, a.* 
		INTO #Ct
		FROM CTE a
	
	UPDATE #Ct SET ma_bpht = ma_bpht_th, so_lsx = so_lsx_th WHERE tag = 1
	
	;WITH CTE
	AS
	(
		SELECT ma_dvcs, ma_ytcp, SUM(tien) as t_tien 
			FROM #CtTmp
			GROUP BY ma_dvcs, ma_ytcp
	)
	UPDATE a SET t_tien = b.t_tien
		FROM #Ph a JOIN CTE b ON a.ma_dvcs = b.ma_dvcs AND a.ma_ytcp = b.ma_ytcp
		
		
	--SELECT * FROM #Pstmp
		
	--Output
	SELECT CAST(0 as BIT) as tag, @Ma_ct as ma_ct0, * FROM #Ph a ORDER BY a.ma_dvcs, a.ma_ytcp
	SELECT * FROM #Ct a ORDER BY a.ma_dvcs, a.ma_ytcp, a.stt
END