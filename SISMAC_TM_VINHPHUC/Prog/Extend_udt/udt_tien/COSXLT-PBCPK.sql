IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-PBCPK' AND type = 'P')
 DROP PROCEDURE [COSXLT-PBCPK]

GO


CREATE PROC [dbo].[COSXLT-PBCPK]
(
	@Nam udt_nam,
	@Thang INT
)
as
Begin
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
declare @key nvarchar(max), @key_Ct nvarchar(max), @key_gtsp nvarchar(max)
DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
SELECT  @Ngay_ct1 = dbo.GetBOP(@nam, @thang), @Ngay_ct2 = dbo.GetEOP(@nam, @thang)

SELECT Identity(int, 1, 1) as stt, ma_ytcp,ten_ytcp, tk_no,tk_co, tk_dd, nhom, loai_cp, ddck_ck, loai_pb, loai_yt, kc_ck
	INTO #Dsytcp
	FROM [Cosxlt-dmytcp]
WHERE NOT (nhom IN ('01') and loai_pb IN ('0', '1'))
	


set @key_Ct = 'BETWEEN(ngay_ct, m.ngay_ct1, m.ngay_ct2) and ma_nx= ALLTRIM(m.tk_cpnvl) and '+ @key
set @key_gtsp = 'nam*13+ thang= m.nam2*13+ m.thang2 and ' + @key

EXEC [dbo].[COSXLT-PBCPK];2 @Ngay_ct1, @Ngay_ct2, @Nam,	@Thang

end 











GO
































-----------------------------------------------------------



CREATE PROC [dbo].[COSXLT-PBCPK];2
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Nam udt_nam,
	@Thang INT
)
as
Begin
Print '02.00'
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
--set @key_Ct = (ngay_ct BETWEEN @ngay_ct1 and @ngay_ct2) and ma_nx like @tk_cpnvl
Declare @thang1 int, @nam1 udt_nam, @thang2 int, @nam2 udt_nam, @tk_cpnvl udt_para_ma_dm, @tk_vt udt_para_ma_dm, @M_Round_he_so int, @M_Round_SL INT, @M_Round_NT INT, @M_Round INT
SELECT @thang1 = @Thang, @nam1 = @Nam, @thang2 = @Thang, @nam2 = @Nam, 
	@tk_cpnvl = '621', @tk_vt = '15%'


SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 

--Phat sinh trong ky loai tru giam tru
--Xoa so lieu cu
--Tong phat sinh tk 621, 622. . . va Tong phat sinh co tk 621 khong doi ung 154

Print '02.01'
SELECT Ma_dvcs, ma_bpht, Ma_px, Ma_sp, Tk, Tk_du,
			sum(Ps_no) as ps_no, sum(Ps_no_nt) as ps_no_nt,
			sum(Ps_co) as ps_co, sum(Ps_co_nt) as ps_co_nt
		INTO #Ct00Tmp
		FROM Ct00
		WHERE Ngay_ct BETWEEN @ngay_ct1 AND @ngay_ct2 AND (ISNULL(Ma_bpht, '') + ISNULL(Ma_px, '') + ISNULL(Ma_sp, '') <> '')
		GROUP BY Ma_dvcs, ma_bpht, Ma_px, Ma_sp, Tk, Tk_du
Print '02.02'	
SELECT * , 0000 as nam, 00 as Thang,
		SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'ma_ytcp')) as ma_ytcp, SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'Loai_yt')) as loai_yt,
		ISNULL((Select Loai_cp from [Cosxlt-dmytcp] where 1=0), 0) as Loai_cp, ISNULL((Select Loai_pb from [Cosxlt-dmytcp] where 1=0), 0) as Loai_pb, 
		ISNULL((Select Ddck_ck from [Cosxlt-dmytcp] where 1=0), 0) as Ddck_ck, ISNULL((Select Stt from #dsytcp where 1=0), 0) as Stt
	INTO #Tong_ps
	FROM #Ct00Tmp
	WHERE 1=0
	
--	INDEX ON Ma_dvcs + Ma_bpht + Ma_px + Ma_sp + Tk + Tk_du TAG Stt
	
--SELECT Dsytcp
--	SCAN 
		
--		_Key_tk = "(Tk = '" + ALLTRIM(Tk_no) + "'" + IIF(!EMPTY(Tk_Co), " AND Tk_du = '" + ALLTRIM(Tk_Co) + "'", "") + ")"
--		_Key_gtru = "(Tk = '" + ALLTRIM(Tk_no) + "'" + IIF(!EMPTY(Tk_dd), " AND Tk_du <> '" + ALLTRIM(Tk_dd) + "'", "") + ")"

Print '02.03'

SELECT @thang2 as thang, @nam2 as nam, a.Ma_dvcs, a.ma_bpht, a.Ma_px, a.Ma_sp, a.Tk, a.Tk_du,
		sum(a.Ps_no) as ps_no, sum(a.Ps_no_nt) as ps_no_nt
	INTO #PsAdd
	FROM #Ct00Tmp a 
	INNER JOIN  #Dsytcp b ON a.Tk LIKE (RTRIM(b.Tk_no) + '%') and (ISNULL(b.Tk_co, '') = '' OR a.Tk_du LIKE (RTRIM(b.Tk_co) + '%'))
	WHERE (ABS(a.Ps_no) + ABS(a.ps_no_nt) <> 0)
	GROUP BY Ma_dvcs, ma_bpht, Ma_px, Ma_sp, Tk, Tk_du	
	
--select '#Ct00Tmp',*		
--FROM #Ct00Tmp a 
--	INNER JOIN  #Dsytcp b ON a.Tk LIKE (RTRIM(b.Tk_no) + '%') and (ISNULL(b.Tk_co, '') = '' OR a.Tk_du LIKE (RTRIM(b.Tk_co) + '%'))
--	WHERE (ABS(a.Ps_no) + ABS(a.ps_no_nt) <> 0)

Print '02.03'

SELECT @thang2 as thang, @nam2 as nam, a.Ma_dvcs, a.ma_bpht, a.Ma_px, a.Ma_sp, a.Tk, '' as Tk_du,
		-SUM(a.Ps_co) as Ps_no, -SUM(a.Ps_co_nt) as Ps_no_nt
	INTO #PsGtAdd
	FROM #Ct00Tmp a INNER JOIN #Dsytcp b ON a.Tk LIKE (RTRIM(b.Tk_no) + '%') and (ISNULL(b.Tk_dd, '') = '' OR a.Tk_du NOT LIKE (RTRIM(b.Tk_dd) + '%'))
	WHERE ABS(a.Ps_co) + ABS(a.ps_co_nt) <> 0
	GROUP BY Ma_dvcs, ma_bpht, Ma_px, Ma_sp, Tk	
Select 'giam tru, #PsGtAdd', * from #PsGtAdd

Print '02.04'
INSERT #Tong_ps(Nam, Thang, Ma_dvcs, Ma_bpht, Ma_px, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt, Loai_pb, Loai_cp, Ddck_ck, stt)
	SELECT Nam, Thang, Ma_dvcs, Ma_bpht, Ma_px, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt, '', '', 0, 0
		FROM #PsAdd

Print '02.05'
INSERT #Tong_ps(Nam, Thang, Ma_dvcs, Ma_bpht, Ma_px, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt, Loai_pb, Loai_cp, Ddck_ck, stt)
	SELECT Nam, Thang, Ma_dvcs, Ma_bpht, Ma_px, Ma_sp, Tk, Tk_du, Ps_no, Ps_no_nt, '', '', 0, 0
		FROM #PsGtAdd

Print '02.06'
----Xac dinh yeu to cp
Update #Tong_PS Set ma_ytcp  =  b.ma_ytcp,
						Loai_yt  =  b.Loai_yt,
						Loai_cp  =  b.Loai_cp,
						Loai_pb  =  b.Loai_pb,
						Ddck_ck  =  b.Ddck_ck
					from #Tong_PS inner join [Cosxlt-dmytcp] b ON #Tong_PS.Tk LIKE (RTRIM(b.tk_no) + '%') and #Tong_PS.tk_du like (rtrim(b.tk_co) + '%')

Print '02.07'	
-- Lay so luong sp
SELECT *
	INTO #dmsl
	FROM [Cosxlt-Cdspdd] WHERE (nam*13+ thang= @nam2*13+ @thang2)
	
UPDATE #dmsl
SET sl_qd = 0
WHERE sl_qd IS NULL

Print '02.08'	
--Lay he so tu nhap theo px, Sp
SELECT *, ISNULL((Select udt_loai_yt FROm udt WHERE 1=0), '') as Loai_yt, ISNULL((Select Ddck_ck FROm [Cosxlt-dmytcp] WHERE 1=0), 0)  as Ddck_ck, 
		ISNULL((Select udt_tien from udt where 1=0), 0) as tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as tien_nt 
	INTO #Dmdmhs
	FROM [cosxlt-dmpbct]
	WHERE dbo.GetYearOfDate(ngay_hl1)* 13+ dbo.GetPeriodOfDate(ngay_hl1)<= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
		AND (dbo.IsdateNull(ngay_hl2) = 1 OR dbo.GetYearOfDate(ngay_hl2)* 13+ dbo.GetPeriodOfDate(ngay_hl2)>= dbo.GetYearOfDate(@ngay_ct1)* 13+ dbo.GetPeriodOfDate(@ngay_ct1) 
		)

Print '02.09'
UPDATE #Dmdmhs
	SET Loai_yt = ISNULL(b.Loai_yt, 0),
			Ddck_ck = ISNULL(b.Ddck_ck, 0)
	FROM #Dmdmhs LEFT JOIN [Cosxlt-dmytcp] b ON #Dmdmhs.Ma_ytcp = b.Ma_ytcp
Print '02.10'	
--Tu dong tich decac ma_ytcp va he so, theo dinh muc cung chung 1 phan xuong	
SELECT a.Ma_px, a.Ma_sp, a.Loai_yt, b.Ma_ytcp, ROUND(b.He_so * CASE WHEN b.Ddck_ck = 1 THEN a.Sl_sx ELSE a.Sl_Nk END, @M_Round_he_so) as Tu,
		b.He_so * 0 as Mau, b.He_so * 0 as He_so
	INTO #dmhs
	from #Dmsl a 
	INNER JOIN #Dmdmhs b ON a.Ma_px + a.ma_sp = b.Ma_px + b.ma_sp


 


Print '02.11'	
--Cac san pham con lai khong co dinh muc
SELECT a.Ma_px, a.Ma_sp, a.Loai_yt, b.Ma_ytcp, ROUND(b.He_so * CASE WHEN b.Ddck_ck = 1 THEN a.Sl_sx ELSE a.Sl_Nk END, @M_Round_he_so) as Tu
	INTO #dmhsAdd
	FROM #Dmsl a LEFT JOIN #Dmdmhs b ON a.Ma_sp = b.Ma_sp
	WHERE NOT a.Ma_px IN (SELECT Ma_px FROM #dmhs) AND ISNULL(b.Ma_px, '') = '' 

Print '02.12'	
INSERT #dmhs (Ma_px, Ma_sp, Loai_yt, Ma_ytcp, Tu)
	SELECT Ma_px, Ma_sp, Loai_yt, Ma_ytcp, Tu
		FROM #dmhsAdd

Print '02.13'	
SELECT @Nam2 as nam, @Thang2 as thang, Ma_px, Ma_sp, Ma_ytcp,
		Ps_no_nt as Tu, Ps_no_nt as Mau, ISNULL((Select udt_gia from udt where 1=0), 0) as He_so,
		Ps_no_nt as Tien_nt, Ps_no as Tien, Ddck_ck
	INTO #CtHsspyt
	FROM #Tong_ps
	WHERE 1=0

----Post vao file he so
----Tinh cac phat sinh truc tiep
----Phan bo theo thu tu cua yt
--	SELECT Dsytcp
Declare @stt int, @Loai_Cp varchar(50), @Ma_ytcp udt_ma_ytcp
Select @Stt = Min(Stt) FROM #Dsytcp
Print '02.14'	



 

While @stt IS NOT NULL
BEGIN
	SELECT @Loai_Cp = Loai_cp, @Ma_ytcp = Ma_ytcp
		FROM #Dsytcp
		WHERE Stt = @stt
	
	IF @Loai_Cp = '1' 
	BEGIN
		EXEC [dbo].[COSXLT-PBCPK];11 @Ngay_ct1, @Ngay_ct2, @Ma_ytcp, @Nam, @Thang
	END
	ELSE IF @Loai_Cp = '2' 
	BEGIN
		EXEC [dbo].[COSXLT-PBCPK];12 @Ngay_ct1, @Ngay_ct2, @Ma_ytcp, @Nam, @Thang
	END
	ELSE IF @Loai_Cp = '3' 
	BEGIN
		EXEC [dbo].[COSXLT-PBCPK];13 @Ngay_ct1, @Ngay_ct2, @Ma_ytcp, @Nam, @Thang
	END
	Select @Stt = Min(Stt) FROM #Dsytcp WHERE Stt > @stt
END
Print '02.15'
--Exec GetFieldList '#CtHsspyt'
SELECT a.nam, a.thang, a.Ma_px, a.Ma_sp, a.Ma_ytcp, a.Tu, a.Mau, a.He_so, a.Tien_nt, a.Tien, b.Ddck_ck, b.Loai_yt
	INTO #Hsyt
	FROM #CtHsspyt a 
	LEFT JOIN #Dsytcp b ON a.Ma_ytcp = b.Ma_ytcp
		WHERE a.Nam * 13 + a.Thang = @Nam2 * 13 + @Thang2
Print '02.16'
--Cau truc file cdspytcp : 
SELECT Ma_px, Ma_sp, Ma_ytcp, Tien_dd_nt as Tien_nt0, Tien_dd as Tien0,
		ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((Select udt_tien from udt where 1=0), 0) as Tien
	INTO #PsytsxTmp
	FROM [Cosxlt-cdspytcp]
	WHERE ABS(ISNULL(tien_dd, 0)) + ABS(ISNULL(tien_dd_nt, 0)) <> 0
		AND Nam*13+ thang = (SELECT MAX(nam*13+ thang) from [Cosxlt-cdspytcp] WHERE nam*13+ thang< @nam2*13+ @thang2) 		
		AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp) --'0', 


Print '02.17'
INSERT #PsytsxTmp(Ma_px, Ma_sp, Ma_ytcp, Tien_nt0, Tien0, Tien_nt, Tien)
	SELECT Ma_px, Ma_sp, Ma_ytcp, 0, 0, Tien_nt, Tien
	FROM #Hsyt

--select 'N-#CtHsspyt', * from #CtHsspyt	

Print '02.18'
SELECT @Nam2 as Nam, @Thang2 as Thang, Ma_px, Ma_sp, Ma_ytcp, 
		ISNULL((SELECT Loai_yt FROM [Cosxlt-Dmytcp] WHERE 1 =0), 0) as Loai_yt, ISNULL((SELECT Ddck_ck FROM [Cosxlt-Dmytcp] WHERE 1 =0), 0) as Ddck_ck,
		SUM(Tien0) as Tien0, SUM(Tien_nt0) as Tien_nt0,
		SUM(Tien) as Tien_ps, SUM(Tien_nt) as Tien_ps_nt,
		ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_dd_nt, ISNULL((Select udt_tien from udt where 1=0), 0) as Tien_dd,
		ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt, ISNULL((Select udt_tien from udt where 1=0), 0) as Tien
	INTO #Psytsx
	FROM #PsytsxTmp
	GROUP BY Ma_px, Ma_sp, Ma_ytcp

Print '02.19'
UPDATE #Psytsx
	SET Loai_yt = b.Loai_yt,
		Ddck_ck = b.Ddck_ck
	FROM #Psytsx a LEFT JOIN [COSXLT-Dmytcp] b ON a.Ma_ytcp = b.Ma_ytcp

--DEBUG;Kiem tra
Select '#CtHsspyt', * from #CtHsspyt
Select '#Hsyt', * from #Hsyt
SELECT '#Tong_PS', * FROM #Tong_PS order by ma_ytcp 
SELECT '#dmhs', * FROM #dmhs order by ma_ytcp 
SELECT '#PsytsxTmp', * FROM #PsytsxTmp order by ma_ytcp, ma_px, ma_sp --WHERE ma_ytcp like 'ANHBTNCPNC01%'
SELECT '#Dmsl', * FROM #Dmsl order by ma_px, ma_sp --where ma_sp like 'ANHBTNTP001%'

Print '02.20'
UPDATE #Psytsx
	SET	Tien_dd_nt = ROUND(CASE WHEN b.Sl_nk + b.Sl_qd <> 0 THEN b.Sl_qd * (a.Tien_nt0 + a.Tien_ps_nt) / (b.Sl_nk + b.Sl_qd) ELSE a.Tien_nt0 END,  @M_ROUND_NT),
		Tien_dd = ROUND(CASE WHEN b.Sl_nk + b.Sl_qd <> 0 THEN b.Sl_qd * (a.Tien0 + a.Tien_ps) / (b.Sl_nk + b.Sl_qd) ELSE Tien0 END, @M_ROUND)
	FROM #Psytsx a LEFT JOIN #Dmsl b ON a.Ma_px + a.Ma_sp = b.Ma_px + b.Ma_sp and a.loai_yt = b.loai_yt
	WHERE a.Ddck_ck > 0

Print '02.21'
UPDATE #Psytsx 
	SET Tien = Tien0 + Tien_ps - Tien_dd,
		Tien_nt = Tien_nt0 + Tien_ps_nt - Tien_dd_nt

Print '02.22'			
DELETE FROM [Cosxlt-cdspytcp]
	WHERE Nam * 13 + thang = @nam2 * 13 + @thang2
	AND Ma_ytcp IN (SELECT Ma_ytcp FROM #Dsytcp)

Print '02.23'
INSERT [Cosxlt-cdspytcp](Nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien_ps_nt, Tien_ps, Tien_dd_nt, Tien_dd, Tien_nt, Tien)
	SELECT Nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien_ps_nt, Tien_ps, Tien_dd_nt, Tien_dd, Tien_nt, Tien
		FROM #Psytsx
			
SELECT nam, thang, ma_px, ma_sp, ma_ytcp, tien_ps_nt, tien_ps, tien_dd_nt, tien_dd, tien_nt, tien 
	FROM #Psytsx

END 




















































GO



-----------------------------------------------------------------------------------------------
--Kieu tap hop nguyen vat lieu truc tiep



CREATE PROCEDURE [dbo].[COSXLT-PBCPK];11
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp udt_ma_ytcp,
	@Nam udt_nam,
	@Thang INT
)
as
begin
	print '11.0'
	
	Declare @M_Round_he_so int, @thang2 int, @nam2 udt_nam
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @thang2 = @Thang, @nam2 = @Nam
	print '11.1'
	--Tinh he so theo yeu to
	SELECT @Nam2 as nam, @thang2 as Thang, Ma_px, Ma_sp, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt,
			1 as Tu, 1 as Mau, 1 as He_so, MAX(Ddck_ck) as Ddck_ck
		INTO #HsytAdd
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY Ma_px, Ma_Sp, Ma_ytcp
	print '11.02'
	INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
		Select nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck 
		from #HsytAdd
	print '11.03'
	--#endregion
return 0
end




















































GO



-------------------------------------------------------------------------------------------------
--Kieu tap hop px



CREATE PROCEDURE [dbo].[COSXLT-PBCPK];12
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp udt_ma_ytcp,
	@Nam udt_nam,
	@Thang INT
)
as
begin
	print '12.01'
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int --, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt varchar(16)
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 
	--SELECT @thang = month(@ngay_ct2), @nam = year(@ngay_ct2)
	
	print '12.02'
	
	--_KeyPs = [!EMPTY(Ma_px) AND EMPTY(Ma_sp)]

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, Ma_px, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt, MAX(Ddck_ck) as Ddck_ck
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY Ma_px, Ma_ytcp
	print '12.03'
	SELECT @Loai_pb = Loai_pb , @Loai_yt = loai_yt
		FROM [Cosxlt-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp
		

															
	
	-- EXEC [dbo].[COSXLT-PBCPK] 2012,1
--Thuat toan Dua vao phat sinh cua mot yeu to. chia lai cho Ma_px, San pham, Ma_vt trong bang he so
	If @Loai_pb = '2' --Phan bo theo he so
	BEGIN
		print '12.04'
		SELECT Ma_px, Ma_sp, Tu
			INTO #HsTuofpx
			FROM #Dmhs 
			WHERE Ma_ytcp = @Ma_ytcp and loai_yt = @Loai_yt
			
		print '12.05'
		SELECT Ma_px, SUM(Tu) as Mau
			INTO #HsMauofpx
			FROM #HsTuofpx
			GROUP BY Ma_px
			
		
		print '12.06'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_px, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuofpx b ON a.Ma_px = b.Ma_px
--IF @ma_ytcp = 'ANHBTNCPNC01'			
--	SELECT '#Dmhs', * FROM #Dmhs
		print '12.07'
		Update #HsytAdd
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			From #HsytAdd a
			Left Join #HsMauofpx b on a.Ma_px = b.Ma_px

		print '12.08'
		--*Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'Ma_px; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '12.08.01'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck
				FROM #HsytAdd
	END
	
	If @Loai_pb = '3' --Phan bo theo phat sinh cua yeu to chi phi khac
	BEGIN
		print '12.09'
		SELECT @Nam as Nam, @thang as Thang, Ma_px, Ma_sp, @Ma_ytcp as Ma_ytcp, 
			SUM(Tien_ps) as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau
			INTO #HsspTmp
			FROM [Cosxlt-Cdspytcp]
			WHERE Ma_ytcp in (SELECT Ma_ytcp0 FROM [Cosxlt-Dmpbytcp] WHERE Ma_ytcp = @Ma_ytcp)
					and Nam * 13 + Thang = @nam * 13 + @thang
			GROUP BY Ma_px, Ma_sp
		print '12.10'
		SELECT Ma_px, SUM(Tu) as Mau 
			INTO #TongHs
			FROM #HsspTmp
			GROUP BY Ma_px
		print '12.11'
		Update #HsspTmp
			SET Mau = b.Mau
		FROM #HsspTmp a 
		LEFT JOIN #TongHs b ON a.Ma_px = b.Ma_px
		
		print '12.12'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_px, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd3
			FROM #PsTh a INNER JOIN #HsSpTmp b ON a.Ma_px = b.Ma_px
		
		print '12.13'
		Update #HsytAdd3 SET
			Tien = CASE WHEN Mau <> 0 THEN ROUND(ISNULL(T_Tien, 0) * ISNULL(Tu, 0) / Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN Mau <> 0 THEN ROUND(ISNULL(T_Tien_nt, 0) * ISNULL(Tu, 0) / Mau, @M_Round_nt) ELSE 0 END

		--*Dieu chinh chenh lech
		print '12.14'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd3', 'Ma_px; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '12.15'
		INSERT #CtHsspyt(Nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tu, Mau, Ddck_ck, Tien, Tien_nt, He_so) 
			SELECT Nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tu, Mau, Ddck_ck, Tien, Tien_nt, 0
				FROM #HsytAdd3
	END
	
	If @Loai_pb = '4' --Phan bo theo gia thanh cua yeu to chi phi khac
	BEGIN
		print '12-4.01'
		SELECT @Nam as nam, @thang as thang, Ma_px, Ma_sp, @Ma_ytcp as Ma_ytcp, SUM(Tien) as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau
			INTO #HsspTmp4
			FROM [Cosxlt-Cdspytcp]
			WHERE Ma_ytcp in (SELECT Ma_ytcp0 FROM [Cosxlt-Dmpbytcp] WHERE Ma_ytcp = @Ma_ytcp)
					and Nam * 13 + Thang = @nam * 13 + @thang
			GROUP BY Ma_px, Ma_sp
		
		print '12-4.02'
		SELECT Ma_px, SUM(Tu) as Mau 
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY Ma_px
		
		print '12-4.02'
		Update #HsspTmp4
			SET Mau = b.Mau
		FROM #HsspTmp4 a 
		LEFT JOIN #TongHs4 b ON a.Ma_px = b.Ma_px

		print '12-4.03'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.Ma_px = b.Ma_px
		
		print '12-4.04'
		Update #HsytAdd4 SET
			Tien = CASE WHEN Mau <> 0 THEN ROUND(ISNULL(T_Tien, 0) * ISNULL(Tu, 0) / Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN Mau <> 0 THEN ROUND(ISNULL(T_Tien_nt, 0) * ISNULL(Tu, 0) / Mau, @M_Round_nt) ELSE 0 END

		--*Dieu chinh chenh lech
		print '12-4.05'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'Ma_px; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '12-4.06'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd4
	END
	
	If @Loai_pb = '5' --Phan bo theo Sl_sx
	BEGIN
		print '12.16'
		SELECT Ma_px, Ma_sp, ISNULL(Sl_sx, 0) AS Tu
			INTO #HsTuofpx5
			FROM [Cosxlt-Cdspdd]
			WHERE nam * 13 + thang = @Nam * 13 + @Thang and 
					Ma_px IN (select Ma_px FROM #PsTh) and loai_yt = @loai_yt
		
		print '12.17'
		SELECT Ma_px, SUM(Tu) as Mau
			INTO #HsMauofpx5
			FROM #HsTuofpx5
			GROUP BY Ma_px
		
		print '12.18'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_px, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuofpx5 b ON a.Ma_px = b.Ma_px
		
		print '12.19'
		Update #HsytAdd5
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd5 a
			LEFT JOIN #HsMauofpx5 b ON a.Ma_px = b.Ma_px
		
		--*Dieu chinh chenh lech
		print '12.20'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'Ma_px; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '12.21'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck 
				FROM #HsytAdd5
	END
	
	IF @Loai_pb = '6'		--Phan bo theo Sl_nk
	BEGIN
		print '12.22'
		SELECT Ma_px, Ma_sp, Sl_nk AS Tu
			INTO #HsTuofpx6
			FROM [Cosxlt-Cdspdd] 
			WHERE nam * 13 + thang = @Nam * 13 + @Thang and 
					Ma_px IN (select Ma_px FROM #PsTh) and loai_yt = @loai_yt
		
		print '12.23'
		SELECT Ma_px, SUM(Tu) as Mau
			INTO #HsMauofpx6
			FROM #HsTuofpx6
			GROUP BY Ma_px
		
		print '12.24'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_px, b.Ma_sp, a.Ma_ytcp, ISNULL(a.Tien, 0) as T_Tien, ISNULL(a.Tien_nt, 0) as T_Tien_nt,
				ISNULL(b.Tu, 0) as Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuofpx6 b ON a.Ma_px = b.Ma_px
		
		print '12.25'
		UPDATE #HsytAdd6
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			FROM #HsytAdd6 a
			LEFT JOIN #HsMauofpx6 b ON a.Ma_px = b.Ma_px
		
		--*Dieu chinh chenh lech
		print '12.26'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'Ma_px; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		print '12.27'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd6
	END 

	print '12.28'
end










































GO





-----------------------------------------------------------------------------------------------
--Kieu tap hop Ma_bpht + Dmbppx



CREATE PROCEDURE [dbo].[COSXLT-PBCPK];13
(
	@Ngay_ct1 udt_ngay_ct,
	@Ngay_ct2 udt_ngay_ct,
	@Ma_ytcp udt_ma_ytcp,
	@Nam udt_nam,
	@Thang INT
)
as
begin
	Print '13.00'
	Declare @M_Round_he_so int, @M_Round_SL int, @M_Round_nt int, @M_Round int--, @thang int,  @Nam udt_nam
	Declare @Loai_pb varchar(16), @Loai_yt varchar(16)
	SELECT @M_Round_he_so = cast([value] as int) from sysvar where [name] like 'M_ROUND_HE_SO%' 
	SELECT @M_Round_SL = cast([value] as int) from sysvar where [name] like 'M_Round_SL%' 
	SELECT @M_Round_NT = cast([value] as int) from sysvar where [name] like 'M_Round_NT%' 
	SELECT @M_Round = cast([value] as int) from sysvar where [name] like 'M_Round' 
	--SELECT @thang = month(@ngay_ct2), @nam = year(@ngay_ct2)
	
	print '13.02'
	
	--_KeyPs = [!EMPTY(Ma_px) AND EMPTY(Ma_sp)]

	--------Tinh he so theo yeu to-------------------
	SELECT @Nam as Nam, @thang as Thang, MAX(Ma_px) as Ma_px, Ma_bpht, MAX(Tk) as Tk, Ma_ytcp, SUM(Ps_no) as Tien, SUM(Ps_no_nt) as Tien_nt, MAX(Ddck_ck) as Ddck_ck
		INTO #PsTh
		FROM #Tong_ps
		WHERE Ma_ytcp = @Ma_ytcp
		GROUP BY Ma_bpht, Ma_ytcp
--select 'psth;13', * from #psth	
	print '13.03'
	SELECT @Loai_pb = Loai_pb , @Loai_yt = Loai_yt
		FROM [Cosxlt-dmytcp]
		WHERE ma_ytcp = @Ma_ytcp

	--Xu ly 2 truong hop phan bo: theo he so, theo ytcp khac
	If @Loai_pb = '2'	--Phan bo theo he so
	BEGIN
	--Phat sinh vat tu theo Ma_px

		print '13.04'
		SELECT a.Ma_px, a.Ma_sp, a.Tu, b.Ma_bpht
			INTO #HsTuofpx
			FROM #Dmhs a 
			LEFT JOIN Dmbppx b ON a.Ma_px = b.Ma_px and loai_yt = @loai_yt
			WHERE a.Ma_ytcp = @ma_ytcp
		
		
		
		print '13.05'
		SELECT Ma_bpht, SUM(Tu) as Mau
			INTO #HsMauofpx
			FROM #HsTuofpx
			GROUP BY Ma_bpht
		
		print '13.06'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Tu * 0 as Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd
			FROM #PsTh a INNER JOIN #HsTuofpx b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.07'	
		Update #HsytAdd
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd a
		Left Join #HsMauofpx b on a.Ma_bpht = b.Ma_bpht
		
		--*Dieu chinh chenh lech
		print '13.08'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '13.09'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd

	END 
	IF @Loai_pb = '3' --Phan bo theo yeu to chi phi khac
	BEGIN
		print '13.10'
		SELECT MAX(a.Nam) as Nam, MAX(a.thang) as Thang, a.Ma_px, a.Ma_sp, @Ma_ytcp as Ma_ytcp, SUM(a.Tien_ps) as Tu, 
				ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,	b.Ma_bpht
			INTO #HsspTmp
			FROM [Cosxlt-Cdspytcp] a LEFT JOIN Dmbppx b ON a.Ma_px = b.Ma_px
			WHERE a.Ma_ytcp in (SELECT Ma_ytcp0 FROM [Cosxlt-Dmpbytcp] WHERE Ma_ytcp = @Ma_ytcp)
					and a.Nam * 13 + a.Thang = @nam * 13 + @thang
			GROUP BY b.Ma_bpht, a.Ma_px, a.Ma_sp

		print '13.11'
		SELECT Ma_bpht, SUM(Tu) as Mau 
			INTO #TongHs
			FROM #HsspTmp
			GROUP BY Ma_bpht
		
		print '13.12'
		UPDATE #HsspTmp
			SET Mau = ISNULL(b.Mau, 0)
			FROM #HsspTmp a LEFT JOIN #TongHs b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.13'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd3
			FROM #PsTh a INNER JOIN #HsSpTmp b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.14'
		Update #HsytAdd3
			SET Tien = CASE WHEN ISNULL(Mau, 0) <> 0 THEN ROUND(T_Tien * Tu / Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(Mau, 0) <> 0 THEN ROUND(T_Tien_nt * Tu / Mau, @M_Round_nt) ELSE 0 END

		--Dieu chinh chenh lech
		print '13.15'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd3', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		print '13.16'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd3
		
		--select '#HsspTmp;13-3', * from #HsspTmp		
		--select '#HsytAdd3;13-3', * from #HsytAdd3
		--select '#PsTh;13-3', * from #PsTh
	END

	IF @Loai_pb = '4' --Phan bo theo yeu to chi phi khac
	BEGIN
		SELECT @Nam as nam, @thang as thang, a.Ma_px, a.Ma_sp, @Ma_ytcp as Ma_ytcp, SUM(a.Tien) as Tu, ISNULL((Select udt_tien from udt where 1=0), 0) as Mau,
				b.Ma_bpht
			INTO #HsspTmp4
			FROM [Cosxlt-Cdspytcp] a LEFT JOIN Dmbppx b ON a.Ma_px = b.Ma_px
			WHERE a.Ma_ytcp in (SELECT Ma_ytcp0 FROM [Cosxlt-Dmpbytcp] WHERE Ma_ytcp = @Ma_ytcp)
					and a.Nam * 13 + a.Thang = @nam * 13 + @thang
			GROUP BY b.Ma_bpht, a.Ma_px, a.Ma_sp

		SELECT Ma_bpht, SUM(Tu) as Mau 
			INTO #TongHs4
			FROM #HsspTmp4
			GROUP BY Ma_bpht
		
		print '13.12'
		UPDATE #HsspTmp4
			SET Mau = b.Mau
			FROM #HsspTmp4 a LEFT JOIN #TongHs4 b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.13'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu, b.Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd4
			FROM #PsTh a INNER JOIN #HsSpTmp4 b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.14'
		Update #HsytAdd4
			SET Tien = CASE WHEN ISNULL(Mau, 0) <> 0 THEN ROUND(T_Tien * Tu / Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(Mau, 0) <> 0 THEN ROUND(T_Tien_nt * Tu / Mau, @M_Round_nt) ELSE 0 END
		
		--Dieu chinh chenh lech
		print '13.15'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd4', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		print '13.16'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd4
	
	END
	
	IF @Loai_pb = '5'		--Phan bo theo Sl_sx
	BEGIN
		print '13.17'
		SELECT a.Ma_px, a.Ma_sp, a.Sl_sx AS Tu, b.Ma_bpht
			INTO #HsTuofpx5
			FROM [Cosxlt-Cdspdd] a 
			LEFT JOIN Dmbppx b ON a.Ma_px = b.Ma_px
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					b.Ma_bpht is NOT NULL and loai_yt = @loai_yt
		
		print '13.18'
		SELECT Ma_bpht, SUM(Tu) as Mau
			INTO #HsMauofpx5
			FROM #HsTuofpx5
			GROUP BY Ma_bpht
		
		print '13.19'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau, b.Tu * 0 as He_so, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd5
			FROM #PsTh a INNER JOIN #HsTuofpx5 b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.20'
		Update #HsytAdd5
		SET Mau = b.Mau,
			Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
			Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
		From #HsytAdd5 a
		Left Join #HsMauofpx5 b on a.Ma_bpht = b.Ma_bpht
		
		--Dieu chinh chenh lech
		print '13.21'
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd5', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		
		print '13.22'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck 
				FROM #HsytAdd5
		--select '#HsTuofpx5;13-3', * from #HsTuofpx5
		--select '#HsytAdd5;13-3', * from #HsytAdd5
	END
	IF @Loai_pb = '6'		--Phan bo theo Sl_nk
	BEGIN
		print '13.23'
		SELECT a.Ma_px, a.Ma_sp, a.Sl_nk AS Tu, b.Ma_bpht
			INTO #HsTuofpx6
			FROM [Cosxlt-Cdspdd] a LEFT JOIN Dmbppx b ON a.Ma_px = b.Ma_px
			WHERE a.nam * 13 + a.thang = @Nam * 13 + @Thang and 
					b.Ma_bpht is NOT NULL and loai_yt = @loai_yt
		
		print '13.24'
		SELECT Ma_bpht, SUM(Tu) as Mau
			INTO #HsMauofpx6
			FROM #HsTuofpx6
			GROUP BY Ma_bpht
		
		print '13.25'
		SELECT @nam as Nam, @Thang as Thang, a.Ma_bpht, b.Ma_px, b.Ma_sp, a.Ma_ytcp, a.Tien as T_Tien, a.Tien_nt as T_Tien_nt,
				b.Tu as Tu, b.Tu * 0 as Mau, a.Ddck_ck,
				ISNULL((Select udt_tien from udt where 1=0), 0) as Tien, ISNULL((Select udt_tien_nt from udt where 1=0), 0) as Tien_nt
			INTO #HsytAdd6
			FROM #PsTh a INNER JOIN #HsTuofpx6 b ON a.Ma_bpht = b.Ma_bpht
		
		print '13.26'
		Update #HsytAdd6
			SET Mau = b.Mau,
				Tien = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien * a.Tu / b.Mau, @M_Round) ELSE 0 END,
				Tien_nt = CASE WHEN ISNULL(b.Mau, 0) <> 0 THEN ROUND(a.T_Tien_nt * a.Tu / b.Mau, @M_Round_nt) ELSE 0 END
			From #HsytAdd6 a
			Left Join #HsMauofpx6 b on a.Ma_bpht = b.Ma_bpht	
		
		print '13.27'
		--Dieu chinh chenh lech
		EXEC DeltaTab2Tab '#Psth', '#HsytAdd6', 'Ma_bpht; Ma_ytcp', 'Tien_nt; Tien', 'Tien_nt; Tien'
		print '13.28'
		INSERT #CtHsspyt(nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, He_so, Ddck_ck) 
			SELECT nam, Thang, Ma_px, Ma_sp, Ma_ytcp, Tien, Tien_nt, Tu, Mau, 0, Ddck_ck 
				FROM #HsytAdd6
	
	END
	return 0
END