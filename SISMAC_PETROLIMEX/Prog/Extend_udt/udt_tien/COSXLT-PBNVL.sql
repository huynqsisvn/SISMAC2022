IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-PBNVL' AND type = 'P')
 DROP PROCEDURE [COSXLT-PBNVL]

GO


--EXEC [COSXLT-PBNVL] 2014, 4, 'L01'
CREATE PROC [dbo].[COSXLT-PBNVL]  
(
	 @Nam udt_nam,
	@thang int,
	@pLoai_yt varchar(50)
)
as
Begin
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
DECLARE @key nvarchar(max), @key_Ct nvarchar(max), @key_gtsp nvarchar(max)
DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct

SELECT @Ngay_ct1 = dbo.GetBOP(@nam, @thang), @Ngay_ct2 = dbo.GetEOP(@nam, @thang)

SELECT Ma_ytcp
	into #Dsytcp
	FROM [Cosxlt-Dmytcp]
	WHERE nhom IN ('01') and Loai_pb IN ('1', '0')
	
print '00.001'	
--Lay danh sach tai khoan no cua nguyen vat lieu
Select tk 
	INTO #DsTkNo
	FROM Dmtk a
	LEFT JOIN [Cosxlt-dmytcp] b ON a.tk like rtrim(b.tk_no) + '%' 
	Where b.nhom IN ('01') 
PRINT '00.01'
set @key_Ct = 'BETWEEN(ngay_ct, m.ngay_ct1, m.ngay_ct2) and ma_nx= ALLTRIM(m.tk_cpnvl) and '+ @key
set @key_gtsp = 'nam*13+ thang= m.nam2*13+ m.thang2 and ' + @key
PRINT '00.02'
EXEC [dbo].[COSXLT-PBNVL];2 @Ngay_ct1, @Ngay_ct2, @pLoai_yt, @Nam, @Thang
end 














GO


-----------------------------------------------------------

CREATE PROC [dbo].[COSXLT-PBNVL];2  
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@pLoai_yt varchar(50),
	 @Nam udt_nam,
	@thang int
)
as
Begin
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
--set @key_Ct = (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and ma_nx IN (SELECT tk FROM #DsTkNo)
Declare @thang1 int, @nam1 int, @thang2 int, @nam2 int, @tk_vt udt_para_ma_dm, @M_Round_he_so int, @M_Round_SL INT, @M_Round_NT INT, @M_Round INT
SELECT @thang1 = @Thang, @nam1 = @Nam, @thang2 = @Thang, @nam2 = @Nam, 
	@tk_vt = '%'
SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 
	--#region Phat sinh trong ky loai tru giam tru
PRINT '02.02'	

SELECT @thang2 as thang, @nam2 as nam, Ma_dvcs, ma_bpht, Ma_px, Ma_sp, ma_vt, SUM(Sl_xuat) as Sl_xuat, 
			sum(tien_xuat) as ps_no, sum(tien_nt_x) as ps_no_nt, MAX(tk_vt) as tk_vt, ma_nx, 
			SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'ma_ytcp')) as ma_ytcp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_yt')) as loai_yt,
			SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_cp')) as Loai_cp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_pb')) as Loai_pb, 
			SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'nhom')) as nhom, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'Ddck_ck')) as Ddck_ck
		INTO #Tong_PS
		FROM Ct70
		WHERE (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and ma_nx IN (SELECT tk FROM #DsTkNo)
			AND nxt=2 AND tk_vt like @Tk_vt AND ABS(ISNULL(tien_xuat, 0)) + ABS(ISNULL(tien_nt_x, 0)) <> 0
		GROUP BY Ma_dvcs, ma_bpht, Ma_px, Ma_sp, ma_vt, Ma_nx
		UNION ALL --Doan giam tru 
			SELECT @thang2 as thang, @nam2 as nam, a.Ma_dvcs, a.ma_bpht, a.Ma_px, a.Ma_sp, a.ma_vt, -SUM(a.Sl_Nhap) as Sl_Xuat,
					-sum(a.tien_nhap) as ps_no, -sum(a.tien_nt_n) as ps_no_nt, max(a.tk_vt), 
					a.ma_nx, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'ma_ytcp')) as ma_ytcp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_yt')) as loai_yt,
					' ', ' ', ' ', 0
				FROM Ct70 a
				INNER JOIN [Cosxlt-dmytcp] b ON a.Ma_nx LIKE (RTRIM(b.Tk_no) + '%') and (ISNULL(b.Tk_dd, '') = '' OR a.tk_vt NOT LIKE (RTRIM(b.Tk_dd) + '%'))
				WHERE (a.ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and b.ma_ytcp IN (SELECT ma_ytcp from #dsytcp)
					AND a.nxt=1 AND ABS(ISNULL(a.tien_nhap, 0)) + ABS(ISNULL(a.tien_nt_n, 0)) <> 0
				GROUP BY a.Ma_dvcs, a.ma_bpht, a.Ma_px, a.Ma_sp, a.ma_vt, a.Ma_nx

PRINT '02.03'
--#endregion
PRINT '02.04'
	--#region Cong them phan phieu dieu chuyen cong doan
	SELECT @thang2 as thang, @nam2 as nam, Ma_dvcs, ma_bpht, Ma_px, Ma_sp, ma_vt, SUM(Sl_xuat) as Sl_xuat, 
				sum(tien_xuat) as ps_no, sum(tien_nt_x) as ps_no_nt, MAX(tk_vt) as Tk_vt, 
				ma_nx, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'ma_ytcp')) as ma_ytcp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_yt')) as loai_yt,
				SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_cp')) as Loai_cp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'loai_pb')) as Loai_pb, 
				SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'nhom')) as nhom, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'Ddck_ck')) as Ddck_ck
			INTO #tongpsAdd
			FROM [Cosxlt-Ct60]
			WHERE (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and ma_nx IN (SELECT tk FROM #DsTkNo)
				AND nxt=2 AND tk_vt like @Tk_vt AND LTRIM(tien_xuat+ tien_nt_x) <> ''
			GROUP BY Ma_dvcs, ma_bpht, Ma_px, Ma_sp, ma_vt, Ma_nx
PRINT '02.05'	
	Insert #Tong_Ps Select * from #TongpsAdd
	
--#endregion
PRINT '02.06'
	--#region Xac dinh xuat theo ytcp nao
Update #Tong_PS Set ma_ytcp  =  b.ma_ytcp,
						Loai_yt  =  b.Loai_yt,
						Loai_cp  =  b.Loai_cp,
						Loai_pb  =  b.Loai_pb,
						Nhom	 =  b.Nhom,
						Ddck_ck  =  b.Ddck_ck
					from #Tong_PS left join [Cosxlt-dmytcp] b ON #Tong_PS.ma_nx = b.tk_no and #Tong_PS.tk_vt like (rtrim(b.tk_co) + '%')
		
	DELETE FROM #Tong_PS WHERE NOT ma_ytcp IN (Select Ma_ytcp from #Dsytcp)

--#endregion
	--#region Lay so luong sp
	DECLARE @M_Gt_px_Dd_yt varchar(8)
	SELECT @M_Gt_px_Dd_yt = value from options where name = 'M_Gt_px_Dd_yt'
	
	--Lay thong tin SL_NK, SL_Sx . . .
	SELECT *
		INTO #dmsl
		FROM [Cosxlt-Cdspdd] WHERE nam*13+ thang= @nam2 * 13 + @thang2 AND ((@M_Gt_px_Dd_yt  = '0' and Loai_yt = '') OR (@M_Gt_px_Dd_yt  <> '0' and Loai_yt = @pLoai_yt))
		
	SELECT a.*
		INTO #Sdytcp
		FROM [Cosxlt-Cdspytcp] a LEFT JOIN [Cosxlt-dmytcp] b ON a.Ma_ytcp = b.Ma_ytcp
		WHERE nam*13+ thang = @nam2 * 13 + @thang2 AND b.Loai_yt = @pLoai_yt;

--#endregion
	--#region Lay dinh muc vat tu trong DMDMVTCT
	SELECT *, isnull((select udt_tien from udt where 1=0), 0) as tien, isnull((select udt_tien_nt from udt where 1=0), 0) as tien_nt, isnull((select udt_gia from udt where 1=0), 0) * 0 as he_so
			INTO #Dmdmnvl
			FROM [Cosxlt-dmdmvtct] 
			WHERE YEAR(ngay_hl1)* 13+ MONTH(ngay_hl1)<= YEAR(@Ngay_ct1)* 13+ MONTH(@Ngay_ct1)
				AND (dbo.IsdateNull(ngay_hl2) = 1 OR YEAR(ngay_hl2)* 13+ MONTH(ngay_hl2)>= YEAR(@Ngay_ct2)* 13+ MONTH(@Ngay_ct2) ) AND 
				Ma_sp in (select Ma_sp FROM #dmsl)
--#endregion
	
	--#region Cac dinh muc chuan theo px
	SELECT a.Ma_px, a.Ma_sp, b.Ma_vt, ROUND(a.Sl_sx * b.Sl_dm, @M_Round_he_so) as Tu, ROUND(a.Sl_nk * b.Sl_dm, @M_Round_he_so) as Tu0dd,
			b.He_so * 0 as Mau, b.He_so * 0 as He_so
		INTO #dmnvl
		from #Dmsl a, #Dmdmnvl b
		WHERE a.Ma_px + a.ma_sp = b.Ma_px + b.ma_sp
	
	Insert #dmnvl
		SELECT a.Ma_px, a.Ma_sp, b.Ma_vt, ROUND(a.Sl_sx * b.Sl_dm, @M_Round_he_so) as Tu, 0, 0, 0
			FROM #Dmsl a, #Dmdmnvl b
			WHERE NOT a.Ma_px IN (SELECT Ma_px FROM #Dmdmnvl) AND 
				LTRIM(ISNULL(b.Ma_px, '')) = '' AND a.Ma_sp = b.Ma_sp
--#endregion
	SELECT @Nam2 as nam, @Thang2 as thang, Ma_px, Ma_sp, Ma_vt, Ma_ytcp,
			Ps_no_nt as Tu, Ps_no_nt as Mau, ISNULL((Select udt_gia from udt where 1=0), 0) as He_so,
			Sl_xuat as Sl, Ps_no_nt as Tien_nt, Ps_no as Tien, Ddck_ck
		INTO #Hsvt
		FROM #Tong_ps
		WHERE 1=0
	SELECT @Nam2 as nam, @Thang2 as thang, Ma_px, Ma_sp, Ma_ytcp,
			Ps_no_nt as Tu, Ps_no_nt as Mau, ISNULL((Select udt_gia from udt where 1=0), 0) as He_so,
			Sl_xuat as Sl, Ps_no_nt as Tien_nt, Ps_no as Tien, Ddck_ck
		INTO #Hsyt
		FROM #Tong_ps
		WHERE 1=0

	--Call doan tinh he so
	print '11'
	EXEC [dbo].[COSXLT-PBNVL];11 @Ngay_ct1, @Ngay_ct2, @pLoai_yt, @Nam, @Thang
	print '12'
	EXEC [dbo].[COSXLT-PBNVL];12 @Ngay_ct1, @Ngay_ct2, @pLoai_yt, @Nam, @Thang
	print '13'
	EXEC [dbo].[COSXLT-PBNVL];13 @Ngay_ct1, @Ngay_ct2, @pLoai_yt, @Nam, @Thang
-----------------------------------------------------------------------------------------------------
--Cau truc file cdspytcp : 
--	Nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tk154, Tien_dk_nt, Tien_dk, Tien_ps, Tien_ps_nt, Stt_rec
--Cau truc file cdvtsx
--	 Thang, Nam, Ma_px, Ma_sp, Ma_vt, Sl, Tien_dd, Tien_dd_nt, Tien, Tien_nt, So_dh
-----------------------------------------------------------------------------------------------------
--#region Code Fox
	print '21.00'
	SELECT * 
		INTO #vtsxKy0
		FROM [Cosxlt-Cdvtsx]
		WHERE ISNULL(tien_dd+ tien_dd_nt, 0) <> 0 AND 
			Nam*13+ thang = (SELECT MAX(nam*13+ thang) from [Cosxlt-Cdvtsx] WHERE nam*13+ thang< @nam1*13+ @thang1) 
			
	--select '#vtsxKy0',*
	--from #vtsxKy0
--#endregion	
	print '22.00'
	SELECT @Nam2 as Nam, @Thang2 as Thang, Ma_px, Ma_sp, Ma_vt, Ma_ytcp,
			Sl, Tien_nt as Tien_ps_nt, Tien as Tien_ps,
			ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien,
			ISNULL((SELECT udt_so_luong from udt where 1=0), 0) AS Sl_dd, ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_dd_nt, ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien_dd, 
			Ddck_ck
		INTO #PsVtsxTmp
		FROM #Hsvt
	print '22.00'
	DELETE FROM #PsVtsxTmp WHERE ABS(Tien_dd) + ABS(Tien_dd_nt) + ABS(Tien_ps) + ABS(Tien_Ps_nt) =0
	
	print '23.00'
	SELECT @Nam2 as Nam, @Thang2 as Thang, Ma_px, Ma_sp, Ma_vt, Ma_ytcp,
			Sl,Tien_ps_nt,Tien_ps,Tien_nt,Tien,Sl_dd,Tien_dd_nt,Tien_dd
		INTO #Psvt0Add
		FROM #vtsxKy0
		WHERE NOT Ma_px + Ma_sp + Ma_vt IN (SELECT Ma_px + Ma_sp + Ma_vt + ISNULL(Ma_ytcp,'') FROM #PsVtsxTmp)
	--select '''#vtsxKy0',* from #vtsxKy0
	--select '''#PsVtsxTmp',* from #PsVtsxTmp
	--select '''#Psvt0Add',* from #Psvt0Add
	
	print '24.00'
	--Exec GetFieldlist '#PsVtsxTmp'
	INSERT #PsVtsxTmp(Nam,Thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Sl,Tien_ps_nt,Tien_ps,Tien_nt,Tien,Sl_dd,Tien_dd_nt,Tien_dd) 
		SELECT Nam,Thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Sl, 0, 0,Tien_nt,Tien,Sl_dd,Tien_dd_nt,Tien_dd
		FROM #Psvt0Add
		
	SELECT @Nam1 as nam, @thang1 as thang, Ma_px, Ma_sp, Ma_vt, Ma_ytcp, Sum(Sl) as Sl, 
		Sum(Tien_ps_nt) as Tien_ps_nt, SUM(Tien_ps) as Tien_ps, SUM(Tien_nt) as Tien_nt, SUM(Tien) as Tien, 
		SUM(Sl_dd) as Sl_dd, SUM(Tien_dd_nt) as Tien_dd_nt, SUM(Tien_dd) as Tien_dd, MAX(Ddck_ck) as Ddck_ck
		INTO #PsVtsx
		FROM #PsVtsxTmp
		GROUP BY Ma_px, Ma_sp, Ma_vt, Ma_ytcp

	--Update lai cot check co do dang ko
	Update #Psvtsx
		SET Ddck_ck = b.Ddck_ck
		FROM #Psvtsx a LEFT JOIN [COSXLT-DMYTCP] b ON a.Ma_ytcp = b.Ma_ytcp
	print '25.00'
	
	print '25.00'
	UPDATE #PsVtsx SET
				Sl_dd = CASE WHEN ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0) <> 0 THEN 
					ROUND(ISNULL(c.Sl_qd, 0) * (ISNULL(b.Sl, 0) + ISNULL(a.Sl, 0)) / (ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0)), @M_Round_Sl) ELSE 0 END,
				Tien_dd_nt = CASE WHEN ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0) <> 0 THEN 
					ROUND(ISNULL(c.Sl_qd, 0) * (ISNULL(b.Tien_dd_nt, 0) + ISNULL(a.Tien_Ps_nt, 0)) / (ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0)), @M_Round_nt) ELSE 0 END,
				Tien_dd = CASE WHEN ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0) <> 0 THEN 
					ROUND(ISNULL(c.Sl_qd, 0) * (ISNULL(b.Tien_dd, 0) + ISNULL(a.Tien_ps, 0)) / (ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0)), @M_Round) ELSE 0 END
			FROM #PsVtsx a
			LEFT JOIN #vtsxKy0 b ON a.Ma_px + a.Ma_sp + a.Ma_vt + a.Ma_ytcp = b.Ma_px + b.Ma_sp + b.Ma_vt + b.Ma_ytcp
			LEFT JOIN #Dmsl c ON a.Ma_px + a.Ma_sp = c.Ma_px + c.Ma_sp
			WHERE Ddck_ck > 0 OR c.Sl_nk = 0
	print '26.00'
	UPDATE #PsVtsx SET
				Tien = ISNULL(b.Tien_dd, 0) + a.Tien_ps - ISNULL(a.Tien_dd, 0),
				Tien_nt = ISNULL(b.Tien_dd_nt, 0) + a.Tien_ps_nt - ISNULL(a.Tien_dd_nt, 0)
			FROM #PsVtsx a 
			LEFT JOIN #vtsxKy0 b ON a.Ma_px + a.Ma_sp + a.Ma_vt + a.Ma_ytcp = b.Ma_px + b.Ma_sp + b.Ma_vt + b.Ma_ytcp
	
	print '27.00'
	DELETE FROM [Cosxlt-Cdvtsx] WHERE Nam * 13 + thang = @nam2 * 13 + @thang2
		AND  ma_ytcp IN (Select Ma_ytcp from #Dsytcp)
	print '28.00'
	--Exec GetFieldlist '[Cosxlt-Cdvtsx]'
	--select '#PsVtsx',* from #PsVtsx
	INSERT [Cosxlt-Cdvtsx](Thang,Nam,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Sl_dd,Tien_dd,Tien_dd_nt,Sl,Tien_ps,Tien_ps_nt,Tien,Tien_nt)
		SELECT Thang,Nam,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Sl_dd,Tien_dd,Tien_dd_nt,Sl,Tien_ps,Tien_ps_nt,Tien,Tien_nt
		FROM #PsVtsx
	
	--Dua vao file [Cosxlt-Cdspytcp]
--	* Group phat sinh theo ma_bpht, ma_vt, ma_ytcp
	print '29.00'
	SELECT * 
		INTO #ytsxKy0
		FROM [Cosxlt-Cdspytcp]
		WHERE ISNULL(tien_dd, 0) + ISNULL(tien_dd_nt, 0) <> 0 AND 
			Nam*13+ thang = (SELECT MAX(nam*13+ thang) from [Cosxlt-Cdspytcp]
			WHERE nam*13+ thang< @nam1*13+ @thang1) AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp)
		
--SELECT Ma_ytcp FROM #Dsytcp
SELECT '#ytsxKy0 29.00', * FROM #ytsxKy0			
	print '30.00'
	SELECT @Nam2 as Nam, @Thang2 as Thang, Ma_px, Ma_sp, Ma_ytcp,
			Tien_nt as Tien_ps_nt, Tien as Tien_ps,
			ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_dd_nt, ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien_dd, 
			ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien, 
			Ddck_ck
		INTO #PsytsxTmp
		FROM #Hsyt
	print '31.00'
	
	SELECT @Nam2 as Nam, @Thang2 as Thang, Ma_px, Ma_sp, Ma_ytcp, Tien_ps_nt, Tien_ps,Tien_dd_nt,Tien_dd,Tien_nt,Tien, 0 as Ddck_ck
		INTO #Psyt0Add
		FROM #ytsxKy0
		WHERE NOT Ma_px + Ma_sp + Ma_ytcp IN (SELECT Ma_px + Ma_sp + Ma_ytcp FROM #PsytsxTmp)
	print '32.00'
	UPDATE #Psyt0Add
		SET Ddck_ck = b.Ddck_ck
		FROM #Psyt0Add LEFT JOIN [Cosxlt-dmytcp] b ON #Psyt0Add.Ma_Ytcp = b.Ma_Ytcp
	print '33.00'
	--Exec GetFieldlist '#PsytsxTmp'
	INSERT #PsytsxTmp(Nam,Thang,Ma_px,Ma_sp,Ma_ytcp,Tien_ps_nt,Tien_ps,Tien_dd_nt,Tien_dd,Tien_nt,Tien,Ddck_ck) 
		SELECT Nam,Thang,Ma_px,Ma_sp,Ma_ytcp,Tien_ps_nt, 0, 0,Tien_dd,Tien_nt,Tien,Ddck_ck 
		FROM #Psyt0Add
	
	UPDATE #PsytsxTmp SET 
			Tien_dd_nt = ROUND(CASE WHEN c.Sl_nk + c.Sl_qd <> 0 THEN 
				ISNULL(c.Sl_qd, 0) * (ISNULL(b.Tien_dd_nt, 0) + ISNULL(a.Tien_Ps_nt, 0)) / (ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0)) ELSE 0 END, @M_ROUND_NT),
			Tien_dd = ROUND(CASE WHEN c.Sl_nk + c.Sl_qd <> 0 THEN 
				ISNULL(c.Sl_qd, 0) * (ISNULL(b.Tien_dd, 0) + ISNULL(a.Tien_ps, 0)) / (ISNULL(c.Sl_nk, 0) + ISNULL(c.Sl_qd, 0)) ELSE 0 END, @M_ROUND)
		FROM #PsytsxTmp a
		LEFT JOIN #ytsxKy0 b ON a.Ma_px + a.Ma_sp + a.Ma_ytcp = b.Ma_px + b.Ma_sp + b.Ma_ytcp
		LEFT JOIN #Dmsl c ON a.Ma_px + a.Ma_sp = c.Ma_px + c.Ma_sp
		WHERE Ddck_ck > 0 OR c.Sl_nk = 0
	print '35.00'
	UPDATE #PsytsxTmp SET 
			Tien = ISNULL(b.Tien_dd, 0) + a.Tien_ps - ISNULL(a.Tien_dd, 0),
			Tien_nt = ISNULL(b.Tien_dd_nt, 0) + a.Tien_ps_nt - ISNULL(a.Tien_dd_nt, 0)
		FROM #PsytsxTmp a
		LEFT JOIN #ytsxKy0 b ON a.Ma_px + a.Ma_sp + a.Ma_ytcp = b.Ma_px + b.Ma_sp + b.Ma_ytcp
		
	print '36.00'
	DELETE FROM [cosxlt-cdspytcp] WHERE Nam * 13 + thang = @nam2 * 13 + @thang2
		AND  ma_ytcp IN (Select Ma_ytcp from #Dsytcp)
	print '37.00'
	--Exec GetFieldList '[cosxlt-cdspytcp]'
	SELECT '#PsytsxTmp' as PsytsxTmp,nam,thang,ma_px,ma_sp,ma_ytcp, '', tien_dd_nt,tien_dd,tien_ps,tien_ps_nt,tien,tien_nt 
		FROM #PsytsxTmp
	INSERT [cosxlt-cdspytcp](nam,thang,ma_px,ma_sp,ma_ytcp, tk154, tien_dd_nt,tien_dd,tien_ps,tien_ps_nt,tien,tien_nt)
		SELECT nam,thang,ma_px,ma_sp,ma_ytcp, '', tien_dd_nt,tien_dd,tien_ps,tien_ps_nt,tien,tien_nt 
		FROM #PsytsxTmp
	print '38.00'
	--Tra ve ket qua cua vat tu phan bo cho san pham
	--EXEC [ChangeColumnNameToLower] '#PsVtsx'
	SELECT thang,nam,ma_px,ma_sp,ma_vt,ma_ytcp,sl_dd,tien_dd,tien_dd_nt,sl,tien_ps,tien_ps_nt,tien,tien_nt
		FROM #PsVtsx
		Order by ma_px, ma_sp, ma_vt
	
	--Tra ve ket qua gia phan bo cho san pham (theo yeu to chi phi)
	SELECT nam, thang, ma_px,ma_sp,ma_ytcp, tien_dd_nt,tien_dd,tien_ps,tien_ps_nt,tien,tien_nt 
		FROM #PsytsxTmp
		order by ma_px, ma_sp, ma_ytcp
end 














GO


-----------------------------------------------------------------------------------------------
--Kieu tap hop nguyen vat lieu truc tiep

CREATE PROCedure [dbo].[COSXLT-PBNVL];11  
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@pLoai_yt varchar(50),
	 @Nam udt_nam,
	@thang int
)
as
begin
	print '11.0'
	
	Declare @M_Round_he_so int, @thang2 int, @nam2 int
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @thang2 = @Thang, @nam2 = @Nam
	print '11.1'
	----#region 1.1 Tinh he so truc tiep cho vat tu
	--nam,thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Tu,Mau,He_so,Sl,Tien_nt,Tien,Ddck_ck
	SELECT @Nam2 as nam, @thang2 as thang, Ma_px, Ma_sp, ma_vt, Ma_ytcp, 1 as Tu, 1 as Mau, SUM(SL_Xuat) as SL, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			isnull((select udt_gia from udt where 1=0), 0) * 0 as he_so, SUM(Ddck_ck) as Ddck_ck
		INTO #HsvtAdd
		FROM #Tong_ps
		WHERE LTRIM(ISNULL(Ma_px, '')) <> '' AND LTRIM(ISNULL(Ma_sp, '')) <> ''
		GROUP BY Ma_px, Ma_sp, Ma_vt, Ma_ytcp

	print '11.2'
	UPDATE #HsvtAdd Set He_so = ROUND(Tu / Mau, @M_Round_he_so)
	print '11.3'
	INSERT #Hsvt(nam, thang, Ma_px, Ma_sp, ma_vt, Ma_ytcp, Tu, Mau, SL, Tien, Tien_nt, he_so, Ddck_ck) 
		Select nam, thang, Ma_px, Ma_sp, ma_vt, Ma_ytcp, Tu, Mau, SL, Tien, Tien_nt, he_so, Ddck_ck 
		from #HsvtAdd	
	--#endregion		
	print '11.4'
	--#region 1.2 Tinh he so yeu to truc tiep
	SELECT @Nam2 as nam, @thang2 as Thang, Ma_px, Ma_sp, Ma_ytcp, 0 as SL, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			1 as Tu, 1 as Mau, 1 as He_so, SUM(Ddck_ck) as Ddck_ck
		INTO #HsytAdd
		FROM #Tong_ps
		WHERE Loai_cp = '1' AND LTRIM(ISNULL(Ma_px, '')) <> '' AND LTRIM(ISNULL(Ma_sp, '')) <> ''
		GROUP BY Ma_px, Ma_Sp, Ma_ytcp
	
	print '11.05'
	--Exec GetFieldList '#Hsyt'
--SELECT * FROM #HsytAdd	
	INSERT #Hsyt(nam,thang,Ma_px,Ma_sp,Ma_ytcp,Tu,Mau,He_so,Sl,Tien_nt,Tien,Ddck_ck) 
		Select nam,thang,Ma_px,Ma_sp,Ma_ytcp,Tu,Mau,He_so,Sl,Tien_nt,Tien,Ddck_ck from #HsytAdd
	print '11.06'
	--#endregion
return 0
end














GO


-------------------------------------------------------------------------------------------------
--Kieu tap hop px + dinh muc

CREATE PROCedure [dbo].[COSXLT-PBNVL];12  
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@pLoai_yt varchar(50),
	 @Nam udt_nam,
	@thang int
)
as
begin
	print '12.01'
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int, @thang2 int, @nam2 int
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 
	SELECT @thang2 = @Thang, @nam2 = @Nam
	print '12.02'
--	_KeyPs = [!EMPTY(Ma_px) AND EMPTY(Ma_sp)]
	SELECT MAX(Nam) as Nam, MAX(thang) as Thang, Ma_px, ma_vt, Ma_ytcp,
			SUM(Sl_xuat) as Sl_Xuat, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			SUM(Ddck_ck) as Ddck_ck
		INTO #PsTh
		FROM #Tong_ps
		WHERE LTRIM(ISNULL(Ma_px, '')) <> '' AND LTRIM(ISNULL(Ma_sp, '')) = '' --AND LTRIM(ISNULL(Ma_ytcp, '')) <> ''
		GROUP BY Ma_px, Ma_vt, Ma_ytcp
	print '12.03'
	--#region He so theo vat
	SELECT @Nam2 as Nam, @thang2 as Thang, a.Ma_px, b.Ma_sp, a.Ma_vt, a.Ma_ytcp,
				a.Sl_xuat as T_Sl, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt, CASE WHEN a.Ddck_ck = 1 THEN b.Tu ELSE b.Tu0dd END as Tu,
			ISNULL((SELECT udt_so_luong from udt where 1=0), 0) as Sl, ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien,
			b.Tu * 0 as Mau, a.Ddck_ck
		INTO #HsvtAdd
		FROM #Psth a INNER JOIN #Dmnvl b ON a.Ma_px = b.Ma_px and a.Ma_vt = b.Ma_vt
select '#Psth', * from #Psth
select '#Dmnvl', * from #Dmnvl
	print '12.04'
--	*Tinh tong luong sp sx cua tung lenh
	SELECT Ma_px, Ma_vt, Ma_ytcp, SUM(Tu) as Mau
		INTO #TongSpvt
		FROM #HsvtAdd
		GROUP BY Ma_px, Ma_vt, Ma_ytcp
	print '12.05'	
	Update #HsvtAdd 
		SET Sl = CASE WHEN #Tongspvt.Mau <> 0 THEN ROUND(T_Sl * Tu / #Tongspvt.Mau, @M_Round_Sl) ELSE 0 END,
			Tien_nt = CASE WHEN #Tongspvt.Mau <> 0 THEN ROUND(T_Tien_nt * Tu / #Tongspvt.Mau, @M_Round_nt) ELSE 0 END,
			Tien = CASE WHEN #Tongspvt.Mau <> 0 THEN ROUND(T_Tien * Tu / #Tongspvt.mau, @M_Round) ELSE 0 END,
			Mau = #Tongspvt.Mau
		FROM #HsvtAdd LEFT JOIN #Tongspvt ON #HsvtAdd.Ma_px + #HsvtAdd.Ma_vt + #HsvtAdd.Ma_ytcp = #Tongspvt.Ma_px + #Tongspvt.Ma_vt + #Tongspvt.Ma_ytcp
	print '12.06'
	--*Tinh tong lai lan nua xem cong chenh lech va dong dau
	EXEC DeltaTab2Tab '#Psth', '#HsvtAdd', 'Ma_px; Ma_vt; Ma_ytcp', 'Sl_xuat; Tien_nt; Tien', 'Sl; Tien_nt; Tien'
	print '12.07'
	--EXEC GetFieldlist '#HsvtAdd'
	
	INSERT #Hsvt SELECT nam,thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Tu, Mau,0,Sl,Tien_nt,Tien,Ddck_ck FROM #HsvtAdd
	--#endregion
	print '12.08'
--	--#region He so theo yeu to
	SELECT @Nam2 as nam, @Thang2 as thang, Ma_px, Ma_sp, Ma_ytcp, SUM(ddck_ck) as ddck_ck, 0 as SL,
			SUM(Tien) as Tien, SUM(Tien_nt) as Tien_nt
		INTO #hsYtAdd
		FROM #HsvtAdd
		GROUP BY Ma_px, Ma_sp, Ma_ytcp
	--EXEC GetFieldlist '#Hsyt'
	INSERT #Hsyt SELECT nam,thang,Ma_px,Ma_sp,Ma_ytcp, 0, 0, 0,Sl,Tien_nt,Tien,Ddck_ck FROM #hsYtAdd
--	--#endregion
--	print '12.05'
end














GO


-----------------------------------------------------------------------------------------------
--Kieu tap hop Ma_bpht + dinh muc + Dmbppx

CREATE PROCedure [dbo].[COSXLT-PBNVL];13  
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@pLoai_yt varchar(50),
	 @Nam udt_nam,
	@thang int
)
as
begin
	Print '13.00'
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int, @thang2 int, @nam2 int
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 
	SELECT @thang2 = @Thang, @nam2 = @Nam
	
	Print '13.01'
--	_KeyPs = [EMPTY(Ma_px) AND EMPTY(Ma_sp) AND !EMPTY(Ma_bpht)]
	SELECT MAX(Nam) as Nam, MAX(thang) as Thang, Ma_bpht, ma_vt, Ma_ytcp,
			SUM(Sl_xuat) as Sl_Xuat, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			SUM(Ddck_ck) as Ddck_ck
		INTO #PsTh
		FROM #Tong_ps
		WHERE LTRIM(ISNULL(Ma_px, '')) = '' AND LTRIM(ISNULL(Ma_sp, '')) = '' AND LTRIM(ISNULL(Ma_bpht, '')) <> ''
		GROUP BY Ma_bpht, Ma_vt, Ma_ytcp
--*Thuat toan Dua vao phat sinh cua mot yeu to. chia lai cho Ma_px, San pham, Ma_vt trong bang he so
	Print '13.02'
	SELECT a.Ma_px, a.Ma_sp, a.Ma_vt, a.Tu, a.Tu0dd as Tu2, b.Ma_bpht
		INTO #HsTuofpx
		FROM #Dmnvl a JOIN Dmbppx b ON a.Ma_px = b.Ma_px
	Print '13.03'
	SELECT @nam2 as Nam, @Thang2 as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_vt, a.Ma_ytcp,
			a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
			CASE WHEN a.Ddck_ck = 1 THEN b.Tu ELSE b.Tu2 END as Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so, a.Ddck_ck,
			ISNULL((SELECT udt_tien from udt where 1=0), 0) as Tien, ISNULL((SELECT udt_tien_nt from udt where 1=0), 0) as Tien_nt
		INTO #HsvtAdd
		FROM #PsTh a JOIN #HsTuofpx b ON a.Ma_bpht + a.Ma_vt = b.Ma_bpht + b.Ma_vt
	
	Print '13.04'
	SELECT Ma_bpht, Ma_vt, Ma_ytcp, SUM(Tu) as Mau
		INTO #HsMauofpx
		FROM #HsvtAdd
		GROUP BY Ma_bpht, Ma_vt, Ma_ytcp
	Print '13.05'
	
	
	UPDATE #HsvtAdd SET Mau = #HsMauofpx.Mau
		FROM #HsvtAdd 
		LEFT JOIN #HsMauofpx ON #HsvtAdd.Ma_bpht = #HsMauofpx.Ma_bpht and #HsvtAdd.Ma_vt = #HsMauofpx.Ma_vt and #HsvtAdd.Ma_ytcp = #HsMauofpx.Ma_ytcp
	Print '13.05A'
	UPDATE #HsvtAdd SET Tien = CASE WHEN Mau <> 0 THEN ROUND(T_Tien * Tu / Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN Mau <> 0 THEN ROUND(T_Tien_nt * Tu / Mau, @M_Round_nt) ELSE 0 END
		--FROM #HsvtAdd 
		--LEFT JOIN #HsMauofpx ON #HsvtAdd.Ma_bpht = #HsMauofpx.Ma_bpht and #HsvtAdd.Ma_vt = #HsMauofpx.Ma_vt and #HsvtAdd.Ma_ytcp = #HsMauofpx.Ma_ytcp
	Print '13.06'
	
	----Dieu chinh chenh lech
	EXEC DeltaTab2Tab '#Psth', '#HsvtAdd', 'Ma_bpht; Ma_vt; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
	Print '13.07'
	--Exec Getfieldlist '#Hsvt'
	INSERT #Hsvt(nam,thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Tu,Mau,He_so, Tien_nt,Tien,Ddck_ck) 
		SELECT nam,thang,Ma_px,Ma_sp,Ma_vt,Ma_ytcp,Tu,Mau,He_so, Tien_nt,Tien,Ddck_ck 
			FROM #hsvtAdd
	
	--Tinh he so theo yeu to
	Print '13.08'
	SELECT @Nam2 as nam, @Thang2 as thang, Ma_px, Ma_sp, Ma_ytcp, SUM(ddck_ck) as ddck_ck,
			SUM(Tien) as Tien, SUM(Tien_nt) as Tien_nt
		INTO #hsYtAdd
		FROM #HsvtAdd
		GROUP BY Ma_px, Ma_sp, Ma_ytcp
	Print '13.09'
	--Exec Getfieldlist '#Hsyt'
	INSERT #Hsyt(nam,thang,Ma_px,Ma_sp,Ma_ytcp, Tien_nt,Tien,Ddck_ck)
		SELECT nam,thang,Ma_px,Ma_sp,Ma_ytcp, Tien_nt,Tien,Ddck_ck 
		FROM #hsytAdd
	Print '13.10'
END




