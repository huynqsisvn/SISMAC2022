IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-PBCPK' AND type = 'P')
 DROP PROCEDURE [COSXLSX-PBCPK]

GO



--EXEC [COSXLSX-PBCPK] 2015, 1,'%','ANHBTN01'
CREATE PROC [dbo].[COSXLSX-PBCPK]
(
	@Nam udt_nam,
	@Thang INT,
	@ma_ytcp udt_para_ma_dm,
	@ma_dvcs udt_ma_dvcs
)
as
Begin
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	declare @key nvarchar(max), @key_Ct nvarchar(max), @key_gtsp nvarchar(max)
	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	SELECT @Ngay_ct1 = dbo.GetBOP(@nam, @thang), @Ngay_ct2 = dbo.GetEOP(@nam, @thang)

	SELECT Identity(int, 1, 1) as stt, ma_ytcp,ten_ytcp, tk_no,tk_co, tk_dd, nhom, loai_cp, loai_pb, loai_yt, kc_ck
		into #Dsytcp
		FROM [Cosxlsx-dmytcp]
		WHERE NOT (ytcp_nvl = 1 and loai_pb IN ('0', '1')) AND ma_ytcp LIKE @ma_ytcp
		ORDER BY tk_no--chay tuan tu 621,622,627

	set @key_Ct = 'BETWEEN(ngay_ct, m.ngay_ct1, m.ngay_ct2) and ma_nx= ALLTRIM(m.tk_cpnvl) and '+ @key
	set @key_gtsp = 'nam*13+ thang= m.nam2*13+ m.thang2 and ' + @key

	EXEC [dbo].[COSXLSX-PBCPK];2 @Ngay_ct1, @Ngay_ct2, @Nam, @Thang, @ma_ytcp, @ma_dvcs

end 


GO


CREATE PROC [dbo].[COSXLSX-PBCPK];2
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Nam udt_nam,
	@Thang INT,
	@ma_ytcp udt_ma_ytcp,
	@ma_dvcs udt_ma_dvcs
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
Begin
	SET NOCOUNT ON

	--set @key_Ct = (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and ma_nx like @tk_cpnvl
	Declare @thang1 int, @nam1 int, @thang2 int, @nam2 int, @tk_cpnvl udt_tk, @tk_vt udt_tk, @M_Round_he_so int, 
	@M_Round_SL INT, @M_Round_NT INT, @M_Round INT
	SELECT @thang1 = @Thang, @nam1 = @Nam, @thang2 = @Thang, @nam2 = @Nam, 
		@tk_cpnvl = '621', @tk_vt = '15%'
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	SELECT Ma_dvcs, ma_bpht, So_lsx, Ma_sp, Tk, Tk_du,
				sum(Ps_no) as ps_no, sum(Ps_no_nt) as ps_no_nt,
				sum(Ps_co) as ps_co, sum(Ps_co_nt) as ps_co_nt
			INTO #Ct00Tmp
			FROM Ct00
			WHERE Ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 /*AND (ISNULL(Ma_bpht, '') + ISNULL(So_lsx, '') + ISNULL(Ma_sp, '') <> '')*/ AND
				ma_dvcs = @ma_dvcs
			GROUP BY Ma_dvcs, ma_bpht, So_lsx, Ma_sp, Tk, Tk_du

	SELECT * , 0000 as nam, 00 as Thang,
			SPACE(dbo.FSIZE('Cosxlsx-dmytcp', 'ma_ytcp')) as ma_ytcp, SPACE(dbo.FSIZE('Cosxlsx-dmytcp', 'Loai_yt')) as loai_yt,
			ISNULL((Select Loai_cp from [Cosxlsx-dmytcp] where 1=0), 0) as Loai_cp, ISNULL((Select Loai_pb from [Cosxlsx-dmytcp] where 1=0), 0) as Loai_pb, 
			ISNULL((Select Stt from #dsytcp where 1=0), 0) as Stt,
			(select udt_tien from udt) as tien,(select udt_tien_nt from udt) as tien_nt,
			(select udt_tien from udt) as tien_gt,(select udt_tien_nt from udt) as tien_gt_nt
		INTO #Tong_ps
		FROM #Ct00Tmp
		WHERE 1=0
	

	SELECT @thang2 as thang, @nam2 as nam, a.Ma_dvcs, a.ma_bpht, a.So_lsx, a.Ma_sp, a.Tk, a.Tk_du,
			sum(a.Ps_no) as ps_no, sum(a.Ps_no_nt) as ps_no_nt
		INTO #PsAdd
		FROM #Ct00Tmp a 
		INNER JOIN  #Dsytcp b ON a.Tk  LIKE (RTRIM(b.Tk_no) + '%') and (ISNULL(b.Tk_co, '') = '' OR a.Tk_du LIKE (RTRIM(b.Tk_co) + '%'))
		WHERE (ABS(a.Ps_no) + ABS(a.ps_no_nt) <> 0)
		GROUP BY Ma_dvcs, ma_bpht, So_lsx, Ma_sp, Tk, Tk_du		

	SELECT @thang2 as thang, @nam2 as nam, a.Ma_dvcs, a.ma_bpht, a.So_lsx, a.Ma_sp, a.Tk, '' as Tk_du,
			-SUM(a.Ps_co) as Ps_no, -SUM(a.Ps_co_nt) as Ps_no_nt
		INTO #PsGtAdd
		FROM #Ct00Tmp a INNER JOIN #Dsytcp b ON a.Tk = b.Tk_no and ((ISNULL(b.Tk_dd, '') != '' AND a.Tk_du NOT LIKE (RTRIM(b.Tk_dd) + '%')) OR (ISNULL(b.Tk_co, '') != '' AND a.Tk_du LIKE (RTRIM(b.Tk_co) + '%')))
		WHERE ABS(a.Ps_co) + ABS(a.ps_co_nt) <> 0
		GROUP BY Ma_dvcs, ma_bpht, So_lsx, Ma_sp, Tk	
	
	INSERT #Tong_ps(Nam, Thang, Ma_dvcs, Ma_bpht, So_lsx, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt,tien,tien_nt,tien_gt,tien_gt_nt,ma_ytcp,Loai_yt, Loai_pb, Loai_cp, stt)
		SELECT Nam, Thang, Ma_dvcs, Ma_bpht, So_lsx, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt, Ps_no, Ps_no_nt,0,0,b.ma_ytcp,b.Loai_yt, b.Loai_pb, b.Loai_cp, 0
			FROM #PsAdd inner join [Cosxlsx-dmytcp] b ON #PsAdd.Tk LIKE (RTRIM(b.tk_no) + '%') and #PsAdd.tk_du like (rtrim(b.tk_co) + '%')

	INSERT #Tong_ps(Nam, Thang, Ma_dvcs, Ma_bpht, So_lsx, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt,tien,tien_nt,tien_gt,tien_gt_nt,ma_ytcp,Loai_yt, Loai_pb, Loai_cp, stt)
		SELECT Nam, Thang, Ma_dvcs, Ma_bpht, So_lsx, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt,0,0,-Ps_no,-Ps_no_nt,b.ma_ytcp,b.Loai_yt, b.Loai_pb, b.Loai_cp, 0
			FROM #PsGtAdd inner join [Cosxlsx-dmytcp] b ON #PsGtAdd.Tk LIKE (RTRIM(b.tk_no) + '%')
	exec SetNullToDefaultValueOfTempDb '#Tong_ps'


	-- Lay so luong sp
	SELECT a.*, b.doi_tuong_gt
		INTO #dmsl
		FROM [Cosxlsx-Cdspdd] a LEFT JOIN dmvt b ON a.ma_sp = b.ma_vt 
			WHERE (a.nam*13+ a.thang= @nam2*13+ @thang2) AND a.ma_dvcs = @ma_dvcs
		
	UPDATE #dmsl
	SET sl_qd = 0
	WHERE sl_qd IS NULL


	--Lay he so tu nhap theo lsx, Sp
	SELECT *, ISNULL((Select udt_loai_yt FROm udt WHERE 1=0), '') as Loai_yt, 
			ISNULL((Select udt_tien from udt where 1=0), 0) as tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as tien_nt 
		INTO #Dmdmhs
		FROM [cosxlsx-dmpbct]
		WHERE dbo.GetYearOfDate(ngay_hl1)* 13+ dbo.GetPeriodOfDate(ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
			AND (dbo.IsdateNull(ngay_hl2) = 1 OR dbo.GetYearOfDate(ngay_hl2)* 13+ dbo.GetPeriodOfDate(ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )


	UPDATE #Dmdmhs
		SET Loai_yt = ISNULL(b.Loai_yt, 0)
		FROM #Dmdmhs LEFT JOIN [Cosxlsx-dmytcp] b ON #Dmdmhs.Ma_ytcp = b.Ma_ytcp


	--Tu dong tich decac ma_ytcp va he so, theo dinh muc cung chung 1 phan xuong	
	SELECT a.ma_bpht,a.So_lsx, a.Ma_sp, a.Loai_yt, b.Ma_ytcp, ROUND(b.He_so * a.Sl_sx, @M_Round_he_so) as Tu,
			b.He_so * 0 as Mau, b.He_so * 0 as He_so, b.so_lsx2, b.ma_bpht2
		INTO #dmhs
		from #Dmsl a 
		INNER JOIN #Dmdmhs b ON ISNULL(a.ma_bpht , '')+ ISNULL(a.So_lsx , '') + ISNULL(a.ma_sp , '') = ISNULL(b.ma_bpht , '')+ ISNULL(b.So_lsx , '') + ISNULL(b.ma_sp , '')
	--select 2

	--Cac san pham con lai khong co dinh muc
	SELECT a.ma_bpht,a.So_lsx, a.Ma_sp, a.Loai_yt, b.Ma_ytcp, ROUND(b.He_so * a.Sl_sx, @M_Round_he_so) as Tu, b.so_lsx2, b.ma_bpht2
		INTO #dmhsAdd
		FROM #Dmsl a LEFT JOIN #Dmdmhs b ON a.Ma_sp = b.Ma_sp and a.loai_yt = b.loai_yt
		WHERE NOT ISNULL(b.ma_bpht , '')+ ISNULL(b.So_lsx , '') + ISNULL(b.ma_sp , '') IN (SELECT ISNULL(ma_bpht , '')+ ISNULL(So_lsx , '') + ISNULL(ma_sp , '') FROM #dmhs)


	INSERT #dmhs (ma_bpht,So_lsx, Ma_sp, Loai_yt, Ma_ytcp, Tu, so_lsx2, ma_bpht2)
		SELECT ma_bpht,So_lsx, Ma_sp, Loai_yt, Ma_ytcp, Tu, so_lsx2, ma_bpht2
			FROM #dmhsAdd
			
	exec SetNullToDefaultValueOfTempDb '#dmhs'


	SELECT @Nam2 as nam, @Thang2 as thang, ma_bpht, So_lsx, Ma_ytcp, 
			Ps_no_nt as Tien_nt, Ps_no as Tien, ma_sp,
			Ps_no_nt as Tien_ps_nt, Ps_no as Tien_ps,
			Ps_no_nt as Tien_gt_nt, Ps_no as Tien_gt
		INTO #CtHscpyt
		FROM #Tong_ps
		WHERE 1=0
		
	SELECT @Nam2 as nam, @Thang2 as thang,ma_bpht as ma_bpht_th,So_lsx as So_lsx_th, ma_bpht, So_lsx, Ma_sp, Ma_ytcp, Ma_ytcp as Ma_ytcp0,
			(Select udt_he_so_vt from udt)  as Tu, (Select udt_he_so_vt from udt)  as Mau, (Select udt_gia from udt) as He_so,
			ISNULL((Select udt_so_luong from udt where 1=0), NULL) as sl_sx,
			Ps_no_nt as t_tien_nt, Ps_no as t_tien, 
			Ps_no_nt as Tien_nt, Ps_no as Tien--, 
			--Ps_no_nt as Tien_ps_nt, Ps_no as Tien_ps,
			--Ps_no_nt as Tien_gt_nt, Ps_no as Tien_gt
		INTO #CtHsspyt
		FROM #Tong_ps
		WHERE 1=0
		--select '#Dsytcp0',* from #Dsytcp0
	--Lay do dang cuoi ky truoc
	SELECT Ma_bpht,So_lsx, Ma_sp, Ma_ytcp, Tien_dd_nt as Tien_nt0, Tien_dd as Tien0,
			ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien
		INTO #PsytsxTmp
		FROM [Cosxlsx-cdspytcp]
		WHERE ABS(ISNULL(tien_dd, 0)) + ABS(ISNULL(tien_dd_nt, 0)) <> 0
			AND Nam*13+ thang = (SELECT MAX(nam*13+ thang) from [Cosxlsx-cdspytcp] WHERE nam*13+ thang< @nam2*13+ @thang2) 		
			AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp) 
			AND ma_dvcs = @ma_dvcs
			--OR (@ma_ytcp NOT LIKE '' AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp0))) --'0', 
			
	--	SELECT Dsytcp
	Declare @stt int, @Loai_Cp varchar(50), @Ma_ytcptinh udt_ma_ytcp
	Select @Stt = Min(Stt) FROM #Dsytcp

	--select '#Dsytcp',* from #Dsytcp order by stt

	While @stt IS NOT NULL
	BEGIN
		SELECT @Loai_Cp = Loai_cp, @Ma_ytcptinh = Ma_ytcp
			FROM #Dsytcp
			WHERE Stt = @stt
		PRINT '=============== ----- ' + STR(@stt) + ' ----------- =================='
		
		IF @Loai_Cp = '1' --Trực tiếp
		BEGIN
			PRINT '-------------- 1'
			EXEC [dbo].[COSXLSX-PBCPK];11 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		ELSE IF @Loai_Cp = '2' --bpht trực tiếp
		BEGIN
			PRINT '-------------- 2'
			EXEC [dbo].[COSXLSX-PBCPK];13 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		ELSE IF @Loai_Cp = '3' --Lsx
		BEGIN
			PRINT '-------------- 3'
			EXEC [dbo].[COSXLSX-PBCPK];12 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		ELSE IF @Loai_Cp = '4' --bpht gián tiếp
		BEGIN
			PRINT '-------------- 4'
			EXEC [dbo].[COSXLSX-PBCPK];14 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		ELSE IF @Loai_Cp = '5' --theo tk
		BEGIN
			PRINT '-------------- 5'
			EXEC [dbo].[COSXLSX-PBCPK];15 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		ELSE IF @Loai_Cp = '6' --theo lsx và bpht trực tiếp
		BEGIN
			PRINT '-------------- 6'
			EXEC [dbo].[COSXLSX-PBCPK];16 @Ngay_ct1, @Ngay_ct2, @Ma_ytcptinh, @Nam, @Thang, @ma_dvcs
		END
		
		Select @Stt = Min(Stt) FROM #Dsytcp WHERE Stt > @stt
	END

	--'Here' ;2
	
	Declare @M_Round_hs int
	SELECT @M_Round_hs = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 


	UPDATE #CtHscpyt
	SET ma_bpht = ISNULL(ma_bpht,''),
		So_lsx = ISNULL(So_lsx,''),
		ma_sp = ISNULL(ma_sp,'')

	DELETE [Cosxlsx-thcphs] WHERE Nam * 13 + Thang = @Nam2 * 13 + @Thang2 AND ma_dvcs = @ma_dvcs AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp) and tap_hop = 2

	INSERT INTO [Cosxlsx-thcphs](nam, thang,ma_dvcs, ma_bpht, So_lsx, Ma_ytcp, Tien_nt, Tien, Tien_gt_nt, Tien_gt, Tien_tt_nt, Tien_tt,tap_hop)
		SELECT nam, thang,@ma_dvcs,
			 ISNULL(ma_bpht,''), ISNULL(So_lsx,''), ISNULL(Ma_ytcp,''), 
			 tien_ps_nt, tien_ps, tien_gt_nt, tien_gt,Tien_nt, Tien,2
		FROm #CtHscpyt

	--Exec GetFieldList '#CtHsspyt'
	SELECT a.nam, a.thang, a.Ma_bpht, a.So_lsx, a.Ma_sp, a.Ma_ytcp, a.Tien_nt, a.Tien, b.Loai_yt
		INTO #Hsyt
		FROM #CtHsspyt a 
		LEFT JOIN #Dsytcp b ON a.Ma_ytcp = b.Ma_ytcp
			WHERE a.Nam * 13 + a.Thang = @Nam2 * 13 + @Thang2
		
	UPDATE a SET sl_sx = ISNULL(b.sl_sx, 0)
		FROM #CtHsspyt a LEFT JOIN #Dmsl b
		ON ISNULL(a.ma_sp , '') = ISNULL(b.ma_sp , '')
			AND ISNULL(a.ma_bpht , '') = CASE WHEN b.doi_tuong_gt IN (3, 4) THEN ISNULL(b.ma_bpht , '') ELSE ISNULL(a.ma_bpht , '') END
			AND ISNULL(a.So_lsx , '') = CASE WHEN b.doi_tuong_gt IN (2, 4) THEN ISNULL(b.So_lsx , '') ELSE ISNULL(a.So_lsx , '') END
			where a.ma_ytcp IN (SELECT ma_ytcp from [cosxlsx-dmytcp] where loai_yt = b.loai_yt)
			
			
	DELETE [Cosxlsx-thsphs] WHERE Nam * 13 + Thang = @Nam2 * 13 + @Thang2 AND ma_dvcs = @ma_dvcs AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp) AND tap_hop = 2

	INSERT INTO [Cosxlsx-thsphs]([nam],[thang]
			   ,[ma_dvcs],[ma_bpht_th],[ma_bpht],[so_lsx_th],[so_lsx],[ma_sp]
			   ,[ma_ytcp],[sl_sx]
			   ,[t_tien],[t_tien_nt],[tu],[mau],[he_so]
			   ,[tien_nt],[tien],[tap_hop])
	SELECT a.[nam],a.[thang]
			   ,@ma_dvcs,ISNULL(a.[ma_bpht_th],''),ISNULL(a.[ma_bpht],'')
			   ,ISNULL(a.[so_lsx_th],ISNULL(a.[so_lsx],'')),ISNULL(a.[so_lsx],'')
			   ,ISNULL(a.[ma_sp],''),ISNULL(a.[ma_ytcp],''),a.sl_sx
			   ,a.[t_tien],a.[t_tien_nt],a.[tu],a.[mau]
			   ,CASE WHEN a.mau = 0 THEN 0 ELSE ROUND(a.tu/a.mau,@M_Round_hs) END
			   ,a.[tien_nt],a.[tien],2
	FROM #CtHsspyt a --LEFT JOIN #Dmsl b
		--ON ISNULL(a.ma_sp , '') = ISNULL(b.ma_sp , '')
			--AND ISNULL(a.ma_bpht , '') = CASE WHEN b.doi_tuong_gt IN (3, 4) THEN ISNULL(b.ma_bpht , '') ELSE ISNULL(a.ma_bpht , '') END
			--AND ISNULL(a.So_lsx , '') = CASE WHEN b.doi_tuong_gt IN (2, 4) THEN ISNULL(b.So_lsx , '') ELSE ISNULL(a.So_lsx , '') END
		--ON ISNULL(a.ma_bpht , '')+ ISNULL(a.So_lsx , '') + ISNULL(a.ma_sp , '') = ISNULL(b.ma_bpht , '')+ ISNULL(b.So_lsx , '') + ISNULL(b.ma_sp , '')           
			--where a.ma_ytcp IN (SELECT ma_ytcp from [cosxlsx-dmytcp] where loai_yt = b.loai_yt)


	--Tap hop ps trong kỳ và do dang dau kỳ
	INSERT #PsytsxTmp(Ma_bpht,So_lsx, Ma_sp, Ma_ytcp, Tien_nt0, Tien0, Tien_nt, Tien)
		SELECT Ma_bpht,So_lsx, Ma_sp, Ma_ytcp, 0, 0, Tien_nt, Tien
		FROM #Hsyt
		
	UPDATE #PsytsxTmp
	SET Ma_bpht = ISNULL(Ma_bpht,''),
		So_lsx = ISNULL(So_lsx,''),
		Ma_sp = ISNULL(Ma_sp,''),
		Ma_ytcp = ISNULL(Ma_ytcp,'')

	--Nhóm lại theo Ma_bpht,So_lsx, Ma_sp, Ma_ytcp
	SELECT @Nam2 as Nam, @Thang2 as Thang,a.Ma_bpht, a.So_lsx, a.Ma_sp, a.Ma_ytcp, 
			MAX(c.Loai_yt) as Loai_yt, MAX(b.Sl_nk) as Sl_nk, MAX(b.Sl_qd) as Sl_qd, MAX(b.Sl_sx) as Sl_sx,MAX(b.Sl_dk) as Sl_dk,
			SUM(a.Tien0) as Tien0, SUM(a.Tien_nt0) as Tien_nt0,
			SUM(a.Tien) as Tien_ps, SUM(a.Tien_nt) as Tien_ps_nt,
			ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_dd_nt, ISNULL((Select udt_tien from udt where 1=0), 0) as Tien_dd,
			ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((Select udt_tien from udt where 1=0), 0) as Tien
		INTO #Psytsx
		FROM #PsytsxTmp a LEFT JOIN [COSXLSX-Dmytcp] c ON a.Ma_ytcp = c.Ma_ytcp
			LEFT JOIN #Dmsl b ON (a.Ma_bpht + a.So_lsx + a.Ma_sp = b.Ma_bpht + b.So_lsx + b.Ma_sp and c.loai_yt = b.loai_yt)
		GROUP BY a.Ma_bpht,a.So_lsx, a.Ma_sp, a.Ma_ytcp

	UPDATE #Psytsx
		SET	Tien_dd_nt = ROUND(CASE WHEN isnull(a.Sl_nk, 0) + isnull(a.Sl_qd, 0) <> 0 THEN isnull(a.Sl_qd, 0) * (a.Tien_nt0 + a.Tien_ps_nt) / (isnull(a.Sl_nk, 0) + isnull(a.Sl_qd, 0)) ELSE a.Tien_nt0 END,  @M_ROUND_NT),
			Tien_dd = ROUND(CASE WHEN isnull(a.Sl_nk, 0) + isnull(a.Sl_qd, 0) <> 0 THEN isnull(a.Sl_qd, 0) * (a.Tien0 + a.Tien_ps) / (isnull(a.Sl_nk, 0) + isnull(a.Sl_qd, 0)) ELSE a.Tien0 END, @M_ROUND)
		FROM #Psytsx a 
		--WHERE a.Ddck_ck > 0

	UPDATE #Psytsx 
		SET Tien = Tien0 + Tien_ps - Tien_dd,
			Tien_nt = Tien_nt0 + Tien_ps_nt - Tien_dd_nt


	DELETE FROM [Cosxlsx-cdspytcp]
		WHERE Nam * 13 + thang = @nam2 * 13 + @thang2
		AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp)
		AND ma_dvcs = @ma_dvcs
		

	INSERT [Cosxlsx-cdspytcp](Nam, Thang, ma_dvcs, Ma_bpht,So_lsx, Ma_sp, Ma_ytcp, Tien_ps_nt, Tien_ps, Tien_dd_nt, Tien_dd, Tien_nt, Tien, Tien_dd_dk_nt, Tien_dd_dk,sl_nk,sl_dd,sl_sx,Sl_dk)
		SELECT Nam, Thang, @ma_dvcs, Ma_bpht,So_lsx, Ma_sp, Ma_ytcp, Tien_ps_nt, Tien_ps, Tien_dd_nt, Tien_dd, Tien_nt, Tien, Tien_nt0, Tien0,sl_nk,sl_qd,Sl_sx,Sl_dk
			FROM #Psytsx
			
	SELECT ROW_NUMBER() OVER(ORDER BY So_lsx, Ma_bpht,Ma_sp, Ma_ytcp) as stt, nam, thang,  ma_bpht,so_lsx, ma_sp, ma_ytcp, tien_ps_nt, tien_ps, tien_dd_nt tien_dd_ck_nt, tien_dd as tien_dd_ck, tien_nt, tien, tien_nt0 tien_dd_dk_nt, tien0 tien_dd_dk,sl_nk,sl_qd,sl_sx,sl_dk
			FROM #Psytsx
			ORDER BY So_lsx, Ma_bpht,Ma_sp, Ma_ytcp
END 


GO


CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];11
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp varchar(50),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_ma_dvcs
)
as
begin
	Declare @M_Round_he_so int, @thang2 int, @nam2 int
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @thang2 = @Thang, @nam2 = @Nam
	
	
	--Tinh he so theo yeu to
	SELECT @Nam2 as nam, @thang2 as Thang, ma_bpht, So_lsx, Ma_sp, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			1 as Tu, 1 as Mau, 1 as He_so, SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #HsytAdd
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY ma_bpht,So_lsx, Ma_Sp, Ma_ytcp
	

	INSERT INTO #CtHscpyt(nam, Thang, ma_bpht,So_lsx, Ma_ytcp, Tien, Tien_nt, ma_sp,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang, ma_bpht,So_lsx, Ma_ytcp, Tien, Tien_nt, ma_sp,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
			from #HsytAdd
	INSERT #CtHsspyt(nam, Thang, ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
		Select nam, Thang, ma_bpht,So_lsx, ma_bpht,So_lsx, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tien, Tien_nt, Tu, Mau, He_so
		from #HsytAdd
	
	--#endregion
return 0
end



GO


-------------------------------------------------------------------------------------------------
--Kieu tap hop lsx
CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];12
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp as varchar(64),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_ma_dvcs
)
as
begin
	
	
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt udt_loai_yt
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, So_lsx, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY So_lsx, Ma_ytcp

	INSERT INTO #CtHscpyt(nam, Thang,So_lsx, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang,So_lsx, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
		from #PsTh
	
	SELECT @Loai_pb = Loai_pb, @Loai_yt = loai_yt
		FROM [Cosxlsx-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp
		
--Thuat toan Dua vao phat sinh cua mot yeu to. chia lai cho So_lsx, San pham, Ma_vt trong bang he so
	If @Loai_pb = '2' --Phan bo theo he so
	BEGIN
		
		SELECT So_lsx, Ma_sp, SUM(Tu) as Tu
			INTO #HsTuoflsx
		FROM #Dmhs 
		WHERE Ma_ytcp = @Ma_ytcp and loai_yt = @Loai_yt AND ISNULL(So_lsx,'') NOT LIKE ''
		GROUP BY So_lsx, Ma_sp
			
		
		SELECT So_lsx, SUM(Tu) as Mau
			INTO #HsMauoflsx
			FROM #HsTuoflsx
			GROUP BY So_lsx
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuoflsx b ON a.So_lsx = b.So_lsx
		
		Update #HsytAdd
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			From #HsytAdd a
			Left Join #HsMauoflsx b on a.So_lsx = b.So_lsx

		
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'So_lsx; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang, ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,'',So_lsx,'', So_lsx, Ma_sp, Ma_ytcp,T_Tien,T_Tien_nt, Tien, Tien_nt, Tu, Mau, 0
				FROM #HsytAdd
	END
	If @Loai_pb = '3' --Phan bo theo gia thanh cua yeu to chi phi khac
	BEGIN
		
		--trường hợp chạy riêng 1 ytcp thì lấy trức tiếp từ [Cosxlsx-thsphs]
		--lấy lại hệ số từ lan tính truoc do
		--tu = (tien pb + tien dd dk) * sl_sx / (sl_dk + sl_sx)
		SELECT @Nam as nam, @thang as thang, a.So_lsx, a.Ma_sp, @Ma_ytcp as Ma_ytcp, CASE WHEN (SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) = 0 THEN 0 ELSE ((SUM(a.Tien) + SUM(ISNULL(d.Tien0,0))) * 1)/(SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) END as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				c.Ma_ytcp0, SUM(ISNULL(e.Sl_sx,0)) as Sl_sx, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_tu, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_mau
			INTO #HsspTmp4
			FROM #CtHsspyt a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				LEFT JOIN #PsytsxTmp d ON a.Ma_ytcp + a.So_lsx + a.Ma_sp = d.Ma_ytcp + d.So_lsx + d.Ma_sp
				LEFT JOIN #Dmsl e ON (a.So_lsx + a.Ma_sp = e.So_lsx + e.Ma_sp and e.loai_yt = @Loai_yt)
			WHERE c.Ma_ytcp = @Ma_ytcp
			GROUP BY a.So_lsx, a.Ma_sp,c.Ma_ytcp0
		
			
		IF(select count(1) from #HsspTmp4) = 0
		BEGIN
			INSERT INTO #HsspTmp4(nam,thang,so_lsx,ma_sp,ma_ytcp,tu,mau,Ma_ytcp0,sl_sx,hs_tu,hs_mau)
				SELECT @Nam,@thang,a.so_lsx,a.ma_sp,@Ma_ytcp,case when SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0)) = 0 then 0 else (SUM(ISNULL(a.tien_ps,0)) + SUM(ISNULL(a.tien_dd_dk,0))) * 1/(SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0))) end,0,c.Ma_ytcp0,
					SUM(ISNULL(a.sl_sx,0)),0,0
				FROm [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
					
				where a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and ma_dvcs = @ma_dvcs
				GROUP BY a.So_lsx, a.Ma_sp,c.Ma_ytcp0
		END
		
		UPDATE #HsspTmp4
		SET hs_tu = tu * sl_sx
		
		
		SELECT So_lsx, SUM(Tu) as Mau, SUM(hs_Tu) as hs_Mau
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY So_lsx
		
		
		Update #HsspTmp4
			SET Mau = b.Mau,
				hs_Mau = b.hs_Mau
		FROM #HsspTmp4 a 
		LEFT JOIN #TongHs4 b ON a.So_lsx = b.So_lsx

		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, b.hs_Tu, b.hs_Mau,b.ma_ytcp0,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.So_lsx = b.So_lsx
		
		
		Update #HsytAdd4 SET
			Tien = CASE WHEN hs_Mau <> 0 THEN ROUND(ISNULL(T_Tien, 0) * ISNULL(hs_Tu, 0) / hs_Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN hs_Mau <> 0 THEN ROUND(ISNULL(T_Tien_nt, 0) * ISNULL(hs_Tu, 0) / hs_Mau, @M_Round_nt) ELSE 0 END

		--*Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'So_lsx; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,  ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so,ma_ytcp0) 
			SELECT nam, Thang,'',So_lsx,'', So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 ,ma_ytcp0
				FROM #HsytAdd4
	END
	
	If @Loai_pb = '4' --Phan bo theo So luong SX
	BEGIN
		
		SELECT So_lsx, Ma_sp, SUM(ISNULL(Sl_sx, 0)) AS Tu
			INTO #HsTuoflsx5
			FROM [Cosxlsx-Cdspdd]
			WHERE nam * 13 + thang = @Nam * 13 + @Thang  AND ISNULL(So_lsx,'') NOT LIKE ''
				 and loai_yt = @loai_yt AND ma_dvcs = @ma_dvcs
			GROUP BY So_lsx, Ma_sp
		
		SELECT So_lsx, SUM(Tu) as Mau
			INTO #HsMauoflsx5
			FROM #HsTuoflsx5
			GROUP BY So_lsx
		
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuoflsx5 b ON a.So_lsx = b.So_lsx
		
		
		Update #HsytAdd5
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd5 a
			LEFT JOIN #HsMauoflsx5 b ON a.So_lsx = b.So_lsx
		
		--*Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'So_lsx; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,  ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, '',So_lsx,'',So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so 
				FROM #HsytAdd5
	END
	
	
	If @Loai_pb = '5' --Phan bo theo So luong nk
	BEGIN
		
		SELECT So_lsx, Ma_sp, SUM(ISNULL(Sl_nk, 0)) AS Tu
			INTO #HsTuoflsx6
			FROM [Cosxlsx-Cdspdd]
			WHERE nam * 13 + thang = @Nam * 13 + @Thang  AND ISNULL(So_lsx,'') NOT LIKE ''
				 and loai_yt = @loai_yt AND ma_dvcs = @ma_dvcs
			GROUP BY So_lsx, Ma_sp
		
		SELECT So_lsx, SUM(Tu) as Mau
			INTO #HsMauoflsx6
			FROM #HsTuoflsx6
			GROUP BY So_lsx
		
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuoflsx6 b ON a.So_lsx = b.So_lsx
		
		
		Update #HsytAdd6
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd6 a
			LEFT JOIN #HsMauoflsx6 b ON a.So_lsx = b.So_lsx
		
		--*Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'So_lsx; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,  ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, '',So_lsx,'',So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so 
				FROM #HsytAdd6
	END
	
end


GO



-----------------------------------------------------------------------------------------------
--Kieu tap hop ma_px + Dmbplsx
CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];13
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp varchar(50),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_ma_dvcs
)
as
begin
	
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt udt_loai_yt
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang,  ma_bpht, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt
			,SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY ma_bpht, Ma_ytcp

	INSERT INTO #CtHscpyt(nam, Thang, ma_bpht, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang, ma_bpht, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
			from #PsTh
	
	SELECT @Loai_pb = Loai_pb, @Loai_yt = Loai_yt
		FROM [Cosxlsx-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp

	--Xu ly 2 truong hop phan bo: theo he so, theo ytcp khac
	If @Loai_pb = '2'	--Phan bo theo he so
	BEGIN
		SELECT a.Ma_sp, SUM(a.Tu) as Tu, a.ma_bpht
			INTO #HsTuoflsx
			FROM #Dmhs a 
			WHERE a.Ma_ytcp = @ma_ytcp and loai_yt = @Loai_yt AND ISNULL(ma_bpht,'') NOT LIKE ''
		GROUP BY a.Ma_sp,a.ma_bpht

		
		SELECT ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx
			FROM #HsTuoflsx
			GROUP BY ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.ma_bpht, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuoflsx b ON a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd a
		Left Join #HsMauoflsx b on a.ma_bpht = b.ma_bpht
		
		--*Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang, ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,ma_bpht,'', ma_bpht,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd

	END 
	
	IF @Loai_pb = '3' --Phan bo theo yeu to chi phi khac
	BEGIN
		--tu = (tien pb + tien dd dk) * sl_sx / (sl_dk + sl_sx)
		SELECT @Nam as nam, @thang as thang,a.Ma_sp, MAX(a.so_lsx) as so_lsx,
				@Ma_ytcp as Ma_ytcp, CASE WHEN (SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) = 0 THEN 0 ELSE ((SUM(a.Tien) + SUM(ISNULL(d.Tien0,0))) * 1)/(SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) END as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				a.ma_bpht,c.ma_ytcp0, SUM(ISNULL(e.Sl_sx,0)) as Sl_sx, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_tu, 
					ISNULL((Select udt_tien from udt where 1=0), 0) as hs_mau
			INTO #HsspTmp4
			FROM [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				LEFT JOIN #PsytsxTmp d ON a.Ma_ytcp + a.ma_bpht + a.Ma_sp = d.Ma_ytcp + d.ma_bpht + d.Ma_sp
				LEFT JOIN #Dmsl e ON (a.ma_bpht + a.Ma_sp = e.ma_bpht + e.Ma_sp and e.loai_yt = @Loai_yt)
			WHERE c.Ma_ytcp = @Ma_ytcp
					--and a.Nam * 13 + a.Thang = @nam * 13 + @thang AND ISNULL(Ma_px,'') NOT LIKE ''
					AND a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and a.ma_dvcs = @ma_dvcs
			GROUP BY a.ma_bpht, a.Ma_sp,c.ma_ytcp0
	

		--IF(select count(1) from #HsspTmp4) = 0
		--BEGIN
		--	INSERT INTO #HsspTmp4(nam,thang,ma_bpht,ma_sp,ma_ytcp,tu,mau,Ma_ytcp0,sl_sx,hs_tu,hs_mau)
		--		SELECT @Nam,@thang,a.ma_bpht,a.ma_sp,@Ma_ytcp,case when SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0)) = 0 then 0 else (SUM(ISNULL(a.tien_ps,0)) + SUM(ISNULL(a.tien_dd_dk,0))) * 1/(SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0))) end,0,c.Ma_ytcp0,
		--		SUM(ISNULL(a.sl_sx,0)),0,0
		--		FROm [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
		--		where a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and ma_dvcs = @ma_dvcs
		--		GROUP BY a.ma_bpht, a.Ma_sp,c.Ma_ytcp0
		--END
		UPDATE #HsspTmp4
		SET hs_tu = tu * Sl_sx
		
		SELECT ma_bpht, SUM(Tu) as Mau , SUM(hs_tu) as hs_mau
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY ma_bpht
		
		
		UPDATE #HsspTmp4
			SET Mau = b.Mau,
				hs_mau = ISNULL(b.hs_mau,0)
			FROM #HsspTmp4 a LEFT JOIN #TongHs4 b ON a.ma_bpht = b.ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.ma_bpht, b.so_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau,b.hs_Tu, b.hs_Mau,b.ma_ytcp0,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a, #HsSpTmp4 b 
			WHERE a.ma_bpht = b.ma_bpht OR ISNULL(b.ma_bpht, '') = ''
		
		--'Here' ;13
		
		Update #HsytAdd4
			SET Tien = CASE WHEN ISNULL(hs_Mau, 0) <> 0 THEN ROUND(T_Tien * hs_Tu / hs_Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(hs_Mau, 0) <> 0 THEN ROUND(T_Tien_nt * hs_Tu / hs_Mau, @M_Round_nt) ELSE 0 END
		
		
		--Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		INSERT #CtHsspyt(nam, Thang, ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so,ma_ytcp0) 
			SELECT nam, Thang, ma_bpht,So_lsx, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0,ma_ytcp0
				FROM #HsytAdd4
	
	END
	
	IF @Loai_pb = '4'		--Phan bo theo Sl_sx
	BEGIN
		
		SELECT a.Ma_sp, SUM(a.Sl_sx) AS Tu, a.ma_bpht
			INTO #HsTuoflsx5
			FROM [Cosxlsx-Cdspdd] a 

			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					ISNULL(a.ma_bpht,'') not like '' and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
		GROUP BY a.Ma_sp, a.ma_bpht
		
		
		SELECT ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx5
			FROM #HsTuoflsx5
			GROUP BY ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.ma_bpht, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuoflsx5 b ON a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd5
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd5 a
		Left Join #HsMauoflsx5 b on a.ma_bpht = b.ma_bpht
		
		--Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		INSERT #CtHsspyt(nam, Thang,  ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, ma_bpht,'', ma_bpht,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd5
		
	END

	IF @Loai_pb = '5'		--Phan bo theo Sl_sx
	BEGIN
		
		SELECT a.Ma_sp, SUM(a.Sl_nk) AS Tu, a.ma_bpht
			INTO #HsTuoflsx6
			FROM [Cosxlsx-Cdspdd] a 

			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					ISNULL(a.ma_bpht,'') not like '' and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
		GROUP BY a.Ma_sp, a.ma_bpht
		
		
		SELECT ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx6
			FROM #HsTuoflsx6
			GROUP BY ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.ma_bpht, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuoflsx6 b ON a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd6
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd6 a
		Left Join #HsMauoflsx6 b on a.ma_bpht = b.ma_bpht
	
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,  ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, ma_bpht,'', ma_bpht,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd6
		
	END
	
	return 0
END

-------End 13 ----------------

GO


CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];14
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp varchar(50),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_para_ma_dm
)
as
begin
	
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt udt_loai_yt
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, ma_bpht, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt
			,SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY ma_bpht,Ma_ytcp


		INSERT INTO #CtHscpyt(nam, Thang, ma_bpht, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang, ma_bpht, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
			from #PsTh
	
	SELECT @Loai_pb = Loai_pb, @Loai_yt = Loai_yt
		FROM [Cosxlsx-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp

	--Xu ly 2 truong hop phan bo: theo he so, theo ytcp khac
	If @Loai_pb = '2'	--Phan bo theo he so
	BEGIN
		SELECT a.Ma_bpht2 as Ma_bpht, a.So_lsx2 as So_lsx, a.Ma_sp, SUM(a.Tu) as Tu, b.Ma_bpht as Ma_bpht_th
			INTO #HsTuoflsx
		FROM #Dmhs a 
			 JOIN dmbppx b ON a.ma_bpht = b.ma_bpht2 AND a.So_lsx = b.So_lsx and (ISNULL(b.ma_sp,'') = '' OR a.ma_sp = b.ma_sp)
		WHERE a.Ma_ytcp = @ma_ytcp and loai_yt = @Loai_yt and
			dbo.GetYearOfDate(b.ngay_hl1)* 13+ dbo.GetPeriodOfDate(b.ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
			AND (dbo.IsdateNull(b.ngay_hl2) = 1 OR dbo.GetYearOfDate(b.ngay_hl2)* 13+ dbo.GetPeriodOfDate(b.ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )--and b.ky = @Thang and b.nam = @Nam
		GROUP BY a.Ma_bpht2, a.So_lsx2, a.Ma_sp, b.Ma_bpht

		
		
		SELECT Ma_bpht_th, SUM(Tu) as Mau
			INTO #HsMauoflsx
			FROM #HsTuoflsx
			GROUP BY Ma_bpht_th
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_bpht_th as Ma_bpht, b.Ma_bpht as Ma_bpht2, b.So_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuoflsx b ON a.Ma_bpht = b.Ma_bpht_th
		
		
		Update #HsytAdd
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd a
		Left Join #HsMauoflsx b on a.Ma_bpht = b.Ma_bpht_th
		
		--*Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'Ma_bpht;Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,ma_bpht,ma_bpht_th,so_lsx,so_lsx_th, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,Ma_bpht2,Ma_bpht,so_lsx,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd

	END 
	
	IF @Loai_pb = '3' --Phan bo theo yeu to chi phi khac
	BEGIN
		SELECT * INTO #dmbpsxtk FROM dmbppx
		IF NOT EXISTS(SELECT 1 FROM #dmbpsxtk)
			INSERT INTO #dmbpsxtk(ma_bpht,  ma_bpht2, so_lsx, ma_sp, ngay_hl1)
			SELECT a.ma_bpht, a.ma_bpht,b.so_lsx, '', @ngay_ct1 
				FROM
					(
						SELECT DISTINCT ma_bpht FROM ct00 WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 AND ISNULL(ma_bpht, '') != ''
						UNION
						SELECT DISTINCT ma_bpht FROM ct70 WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 AND ISNULL(ma_bpht, '') != ''
					) a,
		(
			SELECT DISTINCT so_lsx FROM ct00 WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 AND ISNULL(so_lsx, '') != ''
			UNION
			SELECT DISTINCT so_lsx FROM ct70 WHERE ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 AND ISNULL(so_lsx, '') != ''
		) b


		SELECT @Nam as nam, @thang as thang, b.ma_bpht2 as ma_bpht, MAX(ISNULL(b.So_lsx, a.so_lsx)) as so_lsx, a.Ma_sp, @Ma_ytcp as Ma_ytcp, CASE WHEN (SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) = 0 THEN 0 ELSE ((SUM(a.Tien) + SUM(ISNULL(d.Tien0,0))) * 1)/(SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) END as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				 b.Ma_bpht as Ma_bpht_th,c.Ma_ytcp0, SUM(ISNULL(e.Sl_sx,0)) as Sl_sx, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_tu, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_mau
			INTO #HsspTmp4
			FROM [Cosxlsx-cdspytcp] a LEFT JOIN #dmbpsxtk b ON (ISNULL(a.ma_bpht, '') = '' OR a.ma_bpht = b.ma_bpht2) and (ISNULL(b.ma_sp,'') = '' OR a.ma_sp = b.ma_sp) and a.So_lsx = b.So_lsx
				INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				LEFT JOIN #PsytsxTmp d ON d.Ma_ytcp + d.ma_bpht + d.So_lsx + d.Ma_sp = a.Ma_ytcp + b.ma_bpht2 + b.So_lsx + a.Ma_sp 
				LEFT JOIN #Dmsl e ON (b.So_lsx + a.Ma_sp = e.So_lsx + e.Ma_sp and e.loai_yt = @Loai_yt)
			WHERE c.Ma_ytcp = @Ma_ytcp  and
			dbo.GetYearOfDate(b.ngay_hl1)* 13+ dbo.GetPeriodOfDate(b.ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
			AND (dbo.IsdateNull(b.ngay_hl2) = 1 OR dbo.GetYearOfDate(b.ngay_hl2)* 13+ dbo.GetPeriodOfDate(b.ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )--and b.ky = @Thang and b.nam = @Nam
			GROUP BY b.ma_bpht2, b.So_lsx, a.Ma_sp,b.Ma_bpht,c.Ma_ytcp0
		
		IF(select count(1) from #HsspTmp4) = 0
		BEGIN	
			--Lấy tiền giá thành của ytcp khác
			INSERT INTO #HsspTmp4(nam,thang,ma_bpht,so_lsx,ma_sp,ma_ytcp,tu,mau,Ma_bpht_th,Ma_ytcp0,sl_sx,hs_tu,hs_mau)
				SELECT @Nam,@thang, b.ma_bpht2, MAX(ISNULL(b.So_lsx, a.so_lsx)) as so_lsx, a.Ma_sp,@Ma_ytcp,case when SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0)) = 0 then 0 else (SUM(ISNULL(a.tien_ps,0)) + SUM(ISNULL(a.tien_dd_dk,0))) * 1/(SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0))) end,0,b.Ma_bpht,c.Ma_ytcp0,
					SUM(ISNULL(a.sl_sx,0)) as Sl_sx,0,0
				FROM [Cosxlsx-cdspytcp] a LEFT JOIN #dmbpsxtk b ON a.ma_bpht = b.ma_bpht2 and (ISNULL(b.ma_sp,'') = '' OR a.ma_sp = b.ma_sp) and a.So_lsx = b.So_lsx
					INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				where a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and ma_dvcs = @ma_dvcs and
					dbo.GetYearOfDate(b.ngay_hl1)* 13+ dbo.GetPeriodOfDate(b.ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
					AND (dbo.IsdateNull(b.ngay_hl2) = 1 OR dbo.GetYearOfDate(b.ngay_hl2)* 13+ dbo.GetPeriodOfDate(b.ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )--and b.ky = @Thang and b.nam = @Nam
				GROUP BY b.ma_bpht2, b.So_lsx, a.Ma_sp,b.Ma_bpht,c.Ma_ytcp0

		END
		UPDATE #HsspTmp4 SET hs_tu = tu * Sl_sx
		
		SELECT Ma_bpht_th, SUM(Tu) as Mau, SUM(hs_tu) as hs_mau
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY Ma_bpht_th
		
		
		UPDATE #HsspTmp4
			SET Mau = ISNULL(b.Mau,0),
				hs_mau = ISNULL(b.hs_mau,0)
			FROM #HsspTmp4 a LEFT JOIN #TongHs4 b ON a.Ma_bpht_th = b.Ma_bpht_th
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_bpht_th as Ma_bpht, b.ma_bpht as Ma_bpht2, b.So_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, b.hs_tu, b.hs_mau,b.Ma_ytcp0,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.Ma_bpht = b.Ma_bpht_th
		
		
		Update #HsytAdd4
			SET Tien = CASE WHEN ISNULL(hs_mau, 0) <> 0 THEN ROUND(T_Tien * hs_tu / hs_mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(hs_mau, 0) <> 0 THEN ROUND(T_Tien_nt * hs_tu / hs_mau, @M_Round_nt) ELSE 0 END

		--Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		INSERT #CtHsspyt(nam, Thang,Ma_bpht,Ma_bpht_th,so_lsx,so_lsx_th, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so,ma_ytcp0) 
			SELECT nam, Thang,Ma_bpht2,Ma_bpht,so_lsx,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0,Ma_ytcp0 
				FROM #HsytAdd4
	
	END
	
	IF @Loai_pb = '4'		--Phan bo theo Sl_sx
	BEGIN
		
		SELECT CASE WHEN ISNULL(b.Ma_bpht2,'') = '' THEN a.Ma_bpht ELSE b.Ma_bpht2 END as ma_bpht, b.So_lsx, a.Ma_sp, SUM(a.Sl_sx) AS Tu, b.Ma_bpht as Ma_bpht_th
			INTO #HsTuoflsx5
			FROM [Cosxlsx-Cdspdd] a 
			LEFT JOIN dmbppx b ON  (ISNULL(b.Ma_bpht2,'') = '' OR a.Ma_bpht = b.Ma_bpht2) and (ISNULL(b.ma_sp,'') = '' OR a.ma_sp = b.ma_sp) and a.So_lsx = b.So_lsx
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					b.Ma_bpht is NOT NULL and loai_yt = @loai_yt
					 and
			dbo.GetYearOfDate(b.ngay_hl1)* 13+ dbo.GetPeriodOfDate(b.ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
			AND (dbo.IsdateNull(b.ngay_hl2) = 1 OR dbo.GetYearOfDate(b.ngay_hl2)* 13+ dbo.GetPeriodOfDate(b.ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )--and b.ky = @Thang and b.nam = @Nam
			and a.ma_dvcs = @ma_dvcs
		GROUP BY CASE WHEN ISNULL(b.Ma_bpht2,'') = '' THEN a.Ma_bpht ELSE b.Ma_bpht2 END, b.So_lsx, a.Ma_sp, b.Ma_bpht
	
		SELECT Ma_bpht_th, SUM(Tu) as Mau
			INTO #HsMauoflsx5
			FROM #HsTuoflsx5
			GROUP BY Ma_bpht_th
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_bpht_th as Ma_bpht,b.ma_bpht as Ma_bpht2, b.So_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuoflsx5 b ON a.Ma_bpht = b.Ma_bpht_th
		
		
		Update #HsytAdd5
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd5 a
		Left Join #HsMauoflsx5 b on a.Ma_bpht = b.Ma_bpht_th
		
		
		--Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'Ma_bpht;Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang, Ma_bpht,ma_bpht_th,so_lsx,so_lsx_th, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,Ma_bpht2,ma_bpht,so_lsx,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd5
	END
	
	IF @Loai_pb = '5'		--Phan bo theo Sl_sx
	BEGIN
		
	SELECT CASE WHEN ISNULL(b.Ma_bpht2,'') = '' THEN a.Ma_bpht ELSE b.Ma_bpht2 END as ma_bpht, b.So_lsx, a.Ma_sp, SUM(a.Sl_nk) AS Tu, b.Ma_bpht as Ma_bpht_th
			INTO #HsTuoflsx6
			FROM [Cosxlsx-Cdspdd] a 
			LEFT JOIN dmbppx b ON  (ISNULL(b.Ma_bpht2,'') = '' OR a.Ma_bpht = b.Ma_bpht2) and (ISNULL(b.ma_sp,'') = '' OR a.ma_sp = b.ma_sp) and a.So_lsx = b.So_lsx
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					b.Ma_bpht is NOT NULL and loai_yt = @loai_yt
					 and
			dbo.GetYearOfDate(b.ngay_hl1)* 13+ dbo.GetPeriodOfDate(b.ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
			AND (dbo.IsdateNull(b.ngay_hl2) = 1 OR dbo.GetYearOfDate(b.ngay_hl2)* 13+ dbo.GetPeriodOfDate(b.ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) )--and b.ky = @Thang and b.nam = @Nam
			and a.ma_dvcs = @ma_dvcs
		GROUP BY CASE WHEN ISNULL(b.Ma_bpht2,'') = '' THEN a.Ma_bpht ELSE b.Ma_bpht2 END, b.So_lsx, a.Ma_sp, b.Ma_bpht
		
		SELECT Ma_bpht_th, SUM(Tu) as Mau
			INTO #HsMauoflsx6
			FROM #HsTuoflsx6
			GROUP BY Ma_bpht_th
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_bpht_th as Ma_bpht,b.ma_bpht as Ma_bpht2, b.So_lsx, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuoflsx6 b ON a.Ma_bpht = b.Ma_bpht_th
		
		
		Update #HsytAdd6
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd6 a
		Left Join #HsMauoflsx6 b on a.Ma_bpht = b.Ma_bpht_th

		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'Ma_bpht;Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang, Ma_bpht,ma_bpht_th,so_lsx,so_lsx_th, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,Ma_bpht2,ma_bpht,so_lsx,'', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd6
		
	END
	return 0
END


GO



CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];15
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp varchar(50),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_ma_dvcs
)
as
begin
	
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt varchar(16)
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, MAX(Tk) tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt
			,SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY  Ma_ytcp
	
	INSERT INTO #CtHscpyt(nam, Thang, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
			from #PsTh
	
	SELECT @Loai_pb = Loai_pb, @Loai_yt = Loai_yt
		FROM [Cosxlsx-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp

	--Xu ly 2 truong hop phan bo: theo he so, theo ytcp khac
	If @Loai_pb = '2'	--Phan bo theo he so
	BEGIN
	--Phat sinh vat tu theo So_lsx
		SELECT a.Ma_sp, SUM(a.Tu) as Tu, a.Ma_ytcp
			INTO #HsTuoflsx
			FROM #Dmhs a 			
			WHERE a.Ma_ytcp = @ma_ytcp  and loai_yt = @Loai_yt
		GROUP BY ma_sp,a.Ma_ytcp
		
		SELECT Ma_ytcp, SUM(Tu) as Mau
			INTO #HsMauoflsx
			FROM #HsTuoflsx
			GROUP BY Ma_ytcp

		SELECT @nam as Nam, @Thang as Thang, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuoflsx b ON a.Ma_ytcp = b.Ma_ytcp
		
		
		Update #HsytAdd
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd a
		Left Join #HsMauoflsx b on a.Ma_ytcp = b.Ma_ytcp
		
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		INSERT #CtHsspyt(nam, Thang,ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,'','','','', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd

	END 

	--;15
	IF @Loai_pb = '3' --Phan bo theo yeu to chi phi khac
	BEGIN
			SELECT @Nam as nam, @thang as thang, a.Ma_sp, @Ma_ytcp as Ma_ytcp, 
			CASE WHEN (SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) = 0 THEN 0 ELSE ((SUM(a.Tien) + SUM(ISNULL(d.Tien0,0))) * 1)/(SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) END as Tu, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				c.Ma_ytcp0, SUM(ISNULL(e.Sl_sx,0)) as Sl_sx, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as hs_tu,
				ISNULL((Select udt_tien from udt where 1=0), 0) as hs_mau
			INTO #HsspTmp4
			FROM [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				LEFT JOIN #PsytsxTmp d ON a.Ma_ytcp + a.Ma_sp = d.Ma_ytcp +d.Ma_sp
				LEFT JOIN #Dmsl e ON (a.Ma_sp =e.Ma_sp and e.loai_yt = @Loai_yt)
			WHERE c.Ma_ytcp = @Ma_ytcp
				AND a.nam = @Nam AND a.thang = @Thang
				AND a.ma_dvcs = @ma_dvcs
			GROUP BY a.Ma_sp,c.Ma_ytcp0
					
			
		IF(select count(1) from #HsspTmp4) = 0
		BEGIN
			INSERT INTO #HsspTmp4(nam,thang,ma_sp,ma_ytcp,tu,mau,Ma_ytcp0,sl_sx,hs_tu,hs_mau)
				SELECT @Nam,@thang,a.ma_sp,@Ma_ytcp,case when SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0)) = 0 then 0 else (SUM(ISNULL(a.tien_ps,0)) + SUM(ISNULL(a.tien_dd_dk,0))) * SUM(ISNULL(a.sl_sx,0))/(SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0))) end,0,c.Ma_ytcp0,
					SUM(ISNULL(a.sl_sx,0)) as Sl_sx,0,0
				FROm [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				where a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and ma_dvcs = @ma_dvcs
					AND a.ma_sp IN (SELECT ma_sp FROM #Dmsl WHERE loai_yt = @Loai_yt)
				GROUP BY a.Ma_sp,c.ma_ytcp0
		END
		UPDATE #HsspTmp4
		SET hs_tu = tu * Sl_sx
		
		SELECT Ma_ytcp, SUM(Tu) as Mau , SUM(hs_tu) as hs_mau
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY Ma_ytcp
	
		UPDATE #HsspTmp4
			SET Mau = b.Mau,
				hs_mau = ISNULL(b.hs_mau,0)
			FROM #HsspTmp4 a LEFT JOIN #TongHs4 b ON a.Ma_ytcp = b.Ma_ytcp
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau,b.hs_Tu, b.hs_Mau,b.ma_ytcp0,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.Ma_ytcp = b.Ma_ytcp
		
		
		Update #HsytAdd4
			SET Tien = CASE WHEN ISNULL(hs_Mau, 0) <> 0 THEN ROUND(T_Tien * hs_Tu / hs_Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(hs_Mau, 0) <> 0 THEN ROUND(T_Tien_nt * hs_Tu / hs_Mau, @M_Round_nt) ELSE 0 END
		--Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
			
		INSERT #CtHsspyt(nam, Thang,ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so,ma_ytcp0) 
			SELECT nam, Thang,'','','','', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 , ma_ytcp0
				FROM #HsytAdd4
	
	END
	
	IF @Loai_pb = '4'		--Phan bo theo Sl_sx
	BEGIN
		
		SELECT a.Ma_sp, SUM(a.Sl_sx) AS Tu, @Ma_ytcp as Ma_ytcp
			INTO #HsTuoflsx5
			FROM [Cosxlsx-Cdspdd] a 
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
			GROUP BY Ma_sp
		
		SELECT Ma_ytcp, SUM(Tu) as Mau
			INTO #HsMauoflsx5
			FROM #HsTuoflsx5
			GROUP BY Ma_ytcp
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuoflsx5 b ON a.Ma_ytcp = b.Ma_ytcp
		
		
		Update #HsytAdd5
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd5 a
		Left Join #HsMauoflsx5 b on a.Ma_ytcp = b.Ma_ytcp
		
		--Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,'','','','', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd5
		
	END
	
	IF @Loai_pb = '5'		--Phan bo theo Sl_sx
	BEGIN
		
		SELECT a.Ma_sp, SUM(a.Sl_nk) AS Tu, @Ma_ytcp as Ma_ytcp
			INTO #HsTuoflsx6
			FROM [Cosxlsx-Cdspdd] a 
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
			GROUP BY Ma_sp
		
		SELECT Ma_ytcp, SUM(Tu) as Mau
			INTO #HsMauoflsx6
			FROM #HsTuoflsx6
			GROUP BY Ma_ytcp
		
		
		SELECT @nam as Nam, @Thang as Thang, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuoflsx6 b ON a.Ma_ytcp = b.Ma_ytcp
		
		
		Update #HsytAdd6
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd6 a
		Left Join #HsMauoflsx6 b on a.Ma_ytcp = b.Ma_ytcp
		
		--Dieu chinh chenh lech
		
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,ma_bpht_th,So_lsx_th, ma_bpht,So_lsx, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang,'','','','', Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 
				FROM #HsytAdd6
		
	END
	return 0
END


GO


CREATE PROCEDURE [dbo].[COSXLSX-PBCPK];16
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp varchar(50),
	@Nam udt_nam,
	@Thang INT,
	@ma_dvcs udt_ma_dvcs
)
as
begin
	
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt udt_loai_yt
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, So_lsx,ma_bpht, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt
			,SUM(tien) as tien_ps,SUM(tien_nt) as tien_ps_nt,
			SUM(tien_gt) as tien_gt,SUM(tien_gt_nt) as tien_gt_nt
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY So_lsx, ma_bpht, Ma_ytcp
	
	INSERT INTO #CtHscpyt(nam, Thang, ma_bpht,So_lsx, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt) 
		Select nam, Thang, ma_bpht,So_lsx, Ma_ytcp, Tien, Tien_nt,tien_ps,tien_ps_nt,tien_gt,tien_gt_nt
			from #PsTh
	
	SELECT @Loai_pb = Loai_pb, @Loai_yt = loai_yt
		FROM [Cosxlsx-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp

	If @Loai_pb = '2' --Phan bo theo he so
	BEGIN

		SELECT So_lsx, ma_bpht, Ma_sp, SUM(Tu) as Tu
			INTO #HsTuoflsx
		FROM #Dmhs 
		WHERE Ma_ytcp = @Ma_ytcp and loai_yt = @Loai_yt AND ISNULL(So_lsx,'') NOT LIKE '' AND ISNULL(ma_bpht,'') NOT LIKE ''
		GROUP BY So_lsx, ma_bpht, Ma_sp
		
		
		SELECT So_lsx, ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx
			FROM #HsTuoflsx
			GROUP BY So_lsx, ma_bpht
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, b.ma_bpht, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuoflsx b ON a.So_lsx = b.So_lsx AND a.ma_bpht = b.ma_bpht
		
		Update #HsytAdd
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			From #HsytAdd a
			Left Join #HsMauoflsx b on a.So_lsx = b.So_lsx AND a.ma_bpht = b.ma_bpht

		
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'So_lsx;ma_bpht;Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		INSERT #CtHsspyt(nam, Thang,So_lsx_th,ma_bpht_th, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, So_lsx,ma_bpht,So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0
				FROM #HsytAdd
	END
	
	If @Loai_pb = '3' --Phan bo theo gia thanh cua yeu to chi phi khac
	BEGIN
		--lấy lại hệ số từ lan tính truoc do
		SELECT @Nam as nam, @thang as thang, a.So_lsx,a.ma_bpht, a.Ma_sp, @Ma_ytcp as Ma_ytcp, CASE WHEN (SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) = 0 THEN 0 ELSE ((SUM(a.Tien) + SUM(ISNULL(d.Tien0,0))) * 1)/(SUM(ISNULL(e.Sl_dk,0)) + SUM(ISNULL(e.Sl_sx,0))) END as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				c.ma_ytcp0, SUM(ISNULL(e.Sl_sx,0)) as Sl_sx, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_tu, ISNULL((Select udt_tien from udt where 1=0), 0) as hs_mau
			INTO #HsspTmp4
			FROM #CtHsspyt a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				LEFT JOIN #PsytsxTmp d ON a.Ma_ytcp + a.So_lsx + a.ma_bpht + a.Ma_sp = d.Ma_ytcp + d.So_lsx + d.ma_bpht + d.Ma_sp
				LEFT JOIN #Dmsl e ON (a.So_lsx + a.ma_bpht + a.Ma_sp = e.So_lsx + e.ma_bpht + e.Ma_sp and e.loai_yt = @Loai_yt)
			WHERE c.Ma_ytcp = @Ma_ytcp
					--and Nam * 13 + Thang = @nam * 13 + @thang  AND ISNULL(So_lsx,'') NOT LIKE ''				
			GROUP BY a.So_lsx,a.ma_bpht, a.Ma_sp,c.ma_ytcp0
			
		IF(select count(1) from #HsspTmp4) = 0
		BEGIN
			INSERT INTO #HsspTmp4(nam,thang,so_lsx,ma_bpht,ma_sp,ma_ytcp,tu,mau,Ma_ytcp0,sl_sx,hs_tu,hs_mau)
				SELECT @Nam,@thang, a.So_lsx,a.ma_bpht,a.ma_sp,@Ma_ytcp,case when SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0)) = 0 then 0 else (SUM(ISNULL(a.tien_ps,0)) + SUM(ISNULL(a.tien_dd_dk,0))) * SUM(ISNULL(a.sl_sx,0))/(SUM(ISNULL(a.sl_sx,0))+SUM(ISNULL(a.sl_dk,0))) end,0,c.Ma_ytcp0,
					SUM(ISNULL(a.sl_sx,0)) as Sl_sx,0,0
				FROm [Cosxlsx-cdspytcp] a INNER JOIn [Cosxlsx-Dmpbytcp] c ON a.Ma_ytcp = c.Ma_ytcp0
				where a.nam = @Nam and a.thang = @thang and c.Ma_ytcp = @Ma_ytcp and ma_dvcs = @ma_dvcs
				GROUP BY a.So_lsx,a.ma_bpht, a.Ma_sp,c.ma_ytcp0
		END
		
		UPDATE #HsspTmp4
		SET hs_tu = tu * Sl_sx
		
		--http://forum.fast.com.vn/showthread.php?t=19802
		SELECT So_lsx,ma_bpht, SUM(hs_tu) as Mau , SUM(hs_tu) as hs_mau
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY ma_bpht,So_lsx
		
	
		Update #HsspTmp4
			SET Mau =ISNULL(b.Mau,0) ,
				hs_mau = ISNULL(b.hs_mau,0)
		FROM #HsspTmp4 a 
		LEFT JOIN #TongHs4 b ON a.So_lsx = b.So_lsx and a.ma_bpht = b.ma_bpht

		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx, a.ma_bpht, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, b.hs_tu, b.hs_mau,b.ma_ytcp0,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.So_lsx = b.So_lsx AND a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd4 SET
			Tien = CASE WHEN hs_mau <> 0 THEN ROUND(ISNULL(T_Tien, 0) * ISNULL(hs_tu, 0) / hs_mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN hs_mau <> 0 THEN ROUND(ISNULL(T_Tien_nt, 0) * ISNULL(hs_tu, 0) / hs_mau, @M_Round_nt) ELSE 0 END

		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'So_lsx;ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,So_lsx_th,ma_bpht_th, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so,ma_ytcp0) 
			SELECT nam, Thang, So_lsx,ma_bpht, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, 0 ,ma_ytcp0
				FROM #HsytAdd4
	END
	
	If @Loai_pb = '4' --Phan bo theo So luong SX
	BEGIN
	
		SELECT So_lsx,ma_bpht, Ma_sp, SUM(ISNULL(Sl_sx, 0)) AS Tu
			INTO #HsTuoflsx5
			FROM [Cosxlsx-Cdspdd]
			WHERE nam * 13 + thang = @Nam * 13 + @Thang  AND ISNULL(So_lsx,'') NOT LIKE '' AND ISNULL(ma_bpht,'') NOT LIKE ''
				 and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
			GROUP BY So_lsx,ma_bpht, Ma_sp
		
		SELECT So_lsx,ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx5
			FROM #HsTuoflsx5
			GROUP BY So_lsx,ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx,a.ma_bpht, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuoflsx5 b ON a.So_lsx = b.So_lsx and a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd5
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd5 a
			LEFT JOIN #HsMauoflsx5 b ON a.So_lsx = b.So_lsx AND a.ma_bpht = b.ma_bpht
		
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'So_lsx;ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,So_lsx_th,ma_bpht_th, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, So_lsx,ma_bpht, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so 
				FROM #HsytAdd5
	END
	
	If @Loai_pb = '5' --Phan bo theo So luong SX
	BEGIN
		
		SELECT So_lsx,ma_bpht, Ma_sp, SUM(ISNULL(Sl_nk, 0)) AS Tu
			INTO #HsTuoflsx6
			FROM [Cosxlsx-Cdspdd]
			WHERE nam * 13 + thang = @Nam * 13 + @Thang  AND ISNULL(So_lsx,'') NOT LIKE '' AND ISNULL(ma_bpht,'') NOT LIKE ''
				 and loai_yt = @loai_yt and ma_dvcs = @ma_dvcs
			GROUP BY So_lsx,ma_bpht, Ma_sp
		
		SELECT So_lsx,ma_bpht, SUM(Tu) as Mau
			INTO #HsMauoflsx6
			FROM #HsTuoflsx6
			GROUP BY So_lsx,ma_bpht
		
		
		SELECT @nam as Nam, @Thang as Thang, a.So_lsx,a.ma_bpht, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuoflsx6 b ON a.So_lsx = b.So_lsx and a.ma_bpht = b.ma_bpht
		
		
		Update #HsytAdd6
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd6 a
			LEFT JOIN #HsMauoflsx6 b ON a.So_lsx = b.So_lsx AND a.ma_bpht = b.ma_bpht
		
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'So_lsx;ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		
		INSERT #CtHsspyt(nam, Thang,So_lsx_th,ma_bpht_th, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so) 
			SELECT nam, Thang, So_lsx,ma_bpht, So_lsx,ma_bpht, Ma_sp, Ma_ytcp,t_tien,t_tien_nt, Tien, Tien_nt, Tu, Mau, He_so 
				FROM #HsytAdd6
	END
	
END


