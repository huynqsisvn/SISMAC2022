IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'ARSO1B' AND type = 'P')
 DROP PROCEDURE [ARSO1B]

GO



CREATE PROCEDURE [dbo].[ARSO1B]
(
	@ma_tk udt_para_ma_dm,
	@ma_kh udt_para_ma_dm,
	@tu_ngay udt_ngay_ct,
	@den_ngay udt_ngay_ct,
	@chi_tiet char(1),
	@Gop_tk int,
	@ma_dvcs udt_para_ma_dm,
	@filter nvarchar(max)
)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
Begin
	DECLARE @Round_Gia INT, @Round_Gia_nt INT, @Round INT, @Round_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'


	set @ma_dvcs = ltrim(rtrim(@ma_dvcs))
	set @ma_kh = ltrim(rtrim(@ma_kh))
	set @ma_tk = ltrim(rtrim(@ma_tk)) + '%'
	set @chi_tiet = ltrim(rtrim(@chi_tiet))
---------Lay so du dau nam den trc ngay loc
	declare @Ngay_dau_nam udt_ngay_ct,@Ngay_ky1 udt_ngay_ct	
	declare @du_dk udt_tien,@du_dk_nt udt_tien_nt,@Ten_so_du_dk udt_ten_dien_giai,@Ten_so_du_dk2 udt_ten_dien_giai
	declare @du_ck udt_tien,@du_ck_nt udt_tien_nt,@Ten_so_du_ck udt_ten_dien_giai,@Ten_so_du_ck2 udt_ten_dien_giai
	
	set @Ngay_dau_nam = [dbo].[GetStartDate](@tu_ngay)
	select @Ngay_ky1 = value from sysvar where name = 'M_NGAY_KY1'

-- Lay so du dau nam
	select sum(isnull(du_no00,0)) as du_no1, sum(isnull(du_no_nt00, 0)) as du_no_nt1, sum(isnull(du_co00, 0)) as du_co1, sum(isnull(du_co_nt00, 0)) as du_co_nt1
	into #cdkh_tmp
	from cdkh
	where rtrim(ltrim(ma_kh)) = @ma_kh and rtrim(ltrim(tk)) like @ma_tk and nam = year(@Ngay_dau_nam) and ma_dvcs like @ma_dvcs + '%'
	
	print '*********'
	print @ma_kh
	print @ma_tk
	print @Ngay_dau_nam
	print @ma_dvcs
	
-- Tinh phat sinh tu dau nam den trc ngay loc
	select sum(isnull(ps_no,0)) as ps_no, sum(isnull(ps_co,0)) as ps_co, sum(isnull(ps_no_nt,0)) as ps_no_nt, sum(isnull(ps_co_nt ,0)) as ps_co_nt
	into #ct00
	from ct00
	where	rtrim(ltrim(tk)) like @ma_tk and rtrim(ltrim(ma_kh)) = @ma_kh and ma_dvcs like @ma_dvcs + '%'
			and (ngay_ct between @Ngay_dau_nam and @tu_ngay)
			and ngay_ct <> @tu_ngay and ngay_ct >= @Ngay_ky1
	
-- tong
	select	@du_dk = isnull(a.du_no1, 0) - isnull(a.du_co1, 0) + isnull(b.ps_no,0) - isnull(b.ps_co, 0),
			@du_dk_nt = isnull(a.du_no_nt1, 0) - isnull(a.du_co_nt1, 0) + isnull(b.ps_no_nt, 0) - isnull(b.ps_co_nt, 0)
	from #cdkh_tmp as a, #ct00 as b

	--if(ltrim(rtrim(@m_lan)) = 'V')
	--begin
		set @Ten_so_du_dk =  CASE WHEN @du_dk = 0 THEN N'Số dư đầu kỳ:' ELSE N'Số dư có đầu kỳ:' END
		set @Ten_so_du_dk =  CASE WHEN @du_dk > 0 THEN N'Số dư nợ đầu kỳ:' ELSE @Ten_so_du_dk END
		set @Ten_so_du_dk2 =  CASE WHEN @du_dk = 0 THEN N'Opening balance:' ELSE N'Opening credit balance:' END
		set @Ten_so_du_dk2 =  CASE WHEN @du_dk > 0 THEN N'Opening debit balance:' ELSE @Ten_so_du_dk2 END
	--end
-- phat sinh trong ky
	/*
		Ma loi 147449003, 147448956, 147450167, 147450221
		Yeu cau bo sung them ma_dvcs
	*/
	select	0 as ftag, stt_rec, stt_rec0, ma_ct_in as ma_ct0, stt_ct_nkc, ngay_ct0, so_ct0, ma_qs, ma_dvcs,
			ngay_ct, ngay_lct, dbo.trim(so_ct) as so_ct, ma_vv, tk_du, ps_no, ps_co, ma_nt, ty_gia,
			ps_no_nt, ps_co_nt, dien_giai, dien_giai as dien_giai2, ong_ba, ma_ct, ct_nxt, nh_dk,
			(Select Top 1 udt_so_luong From udt ) as so_luong,
			(Select Top 1 udt_gia_nt From udt ) as gia_nt,
			(Select Top 1 udt_gia From udt ) as gia,
			(Select Top 1 udt_tien_nt From udt ) as tien_nt,
			(Select Top 1 udt_tien From udt ) as tien,
			ISNULL(ma_td,'') as ma_td,ISNULL(ma_hd,'') as ma_hd,ISNULL(ma_hdm,'') as ma_hdm
	into #glNkcsc
	from v_ARSO1B
	where ngay_ct between @tu_ngay and @den_ngay 
		and rtrim(ltrim(tk)) like @ma_tk 
		and rtrim(ltrim(ma_kh)) = @ma_kh 
		and ma_dvcs like @ma_dvcs + '%'
	

	select sum(isnull(ps_no,0)) as ntkps_no, sum(isnull(ps_co, 0)) as ntkps_co, sum(isnull(ps_no_nt, 0)) as ntkps_no_nt, sum(isnull(ps_co_nt, 0)) as ntkps_co_nt
	into #Tong_ntk
	from #glNkcsc
	
	update a
	set a.ngay_ct0 = b.ngay_ct0,
		a.so_ct0 = b.so_ct0
	from #glNkcsc as a, ctgt30 as b
	where a.stt_rec = b.stt_rec
	
--
	select dien_giai, dien_giai as dien_giai2, ps_no, ps_co, ps_no_nt, ps_co_nt, stt_ct_nkc
	into #Tong
	from #glNkcsc
	where 1 = 0
	
	insert into #Tong(dien_giai,dien_giai2, stt_ct_nkc, ps_no, ps_co, ps_no_nt, ps_co_nt)
	values (@Ten_so_du_dk,@Ten_so_du_dk2, -1,	CASE WHEN @du_dk > 0 THEN @du_dk ELSE 0 END,
								CASE WHEN @du_dk < 0 THEN -@du_dk ELSE 0 END,
								CASE WHEN @du_dk_nt > 0 THEN @du_dk_nt ELSE 0 END,
								CASE WHEN @du_dk_nt < 0 THEN -@du_dk_nt ELSE 0 END)
							  
	insert into #Tong(dien_giai,dien_giai2, stt_ct_nkc, ps_no, ps_co, ps_no_nt, ps_co_nt)
	select N'Tổng phát sinh trong kỳ:','Total arising amount:',
		   -2, ntkps_no, ntkps_co, ntkps_no_nt, ntkps_co_nt
	from #Tong_ntk
	
	select	@du_ck = isnull(@du_dk, 0) + isnull(ntkps_no, 0) - isnull(ntkps_co, 0),
			@du_ck_nt = isnull(@du_dk_nt, 0) + isnull(ntkps_no_nt, 0) - isnull(ntkps_co_nt, 0)
	from #Tong_ntk
	
	--set @Ten_so_du_ck =  CASE WHEN @du_ck = 0 THEN N'' ELSE N'có ' END
	--set @Ten_so_du_ck =  CASE WHEN @du_ck > 0 THEN N'nợ ' ELSE @Ten_so_du_ck END
	--set @Ten_so_du_ck = N'Số dư ' +@Ten_so_du_ck + N'cuối kỳ: '
	--if(ltrim(rtrim(@m_lan)) = 'V')
	--begin
		set @Ten_so_du_ck =  CASE WHEN @du_ck = 0 THEN N'Số dư cuối kỳ:' ELSE N'Số dư có cuối kỳ:' END
		set @Ten_so_du_ck =  CASE WHEN @du_ck > 0 THEN N'Số dư nợ cuối kỳ:' ELSE @Ten_so_du_ck END
		set @Ten_so_du_ck2 =  CASE WHEN @du_ck = 0 THEN N'Closing balance:' ELSE N'Closing credit balance:' END
		set @Ten_so_du_ck2 =  CASE WHEN @du_ck > 0 THEN N'Closing debit balance:' ELSE @Ten_so_du_ck2 END
	--end
	insert into #Tong(dien_giai,dien_giai2, stt_ct_nkc, ps_no, ps_co, ps_no_nt, ps_co_nt)
	values (@Ten_so_du_ck,@Ten_so_du_ck2, -3,	CASE WHEN @du_ck > 0 THEN @du_ck ELSE 0 END,
								CASE WHEN @du_ck < 0 THEN -@du_ck ELSE 0 END,
								CASE WHEN @du_ck_nt > 0 THEN @du_ck_nt ELSE 0 END,
								CASE WHEN @du_ck_nt < 0 THEN -@du_ck_nt ELSE 0 END)
							  


--Them chi tiet cho cac phieu nhap xuat vat tu
	if(@chi_tiet = 1)
	Begin
		select stt_rec, ct_nxt
		into #Stt_rec_tmp
		from #glNkcsc
		--151221154245 where ct_nxt = 1	
		
		
		select	stt_rec, stt_rec0, ngay_ct,so_ct,
		ma_ct, ma_vt, nxt, ma_vv,
				sl_nhap, sl_xuat, sl_nhap as so_luong,
				gia_nt2 as vgia_nt2, gia_nt as vgia_nt, gia_nt as gia_nt,
				gia2 as vgia2, gia as vgia, gia as gia,
				tien_nt0 as vtien_nt, tien_nt2 as vtien_nt2, 
				tien0 as vtien, tien2 as vtien2, 
				--tien_nt0 as tien_nt,tien0 as tien,
				--http://forum.fast.com.vn/showthread.php?t=19873
				--170828160107
				tien_nt_n as tien_nt,tien_nhap as tien,
				isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai,
				isnull((Select Top 1 udt_ten_dien_giai From udt where 1=0),'') as dien_giai2,
				ma_td,ma_hd,ma_hdm,ma_qs, ma_dvcs
		into #nxtadd
		from ct70
		where stt_rec in (select stt_rec from #Stt_rec_tmp) and ma_dvcs like @ma_dvcs + '%'
			AND ma_kh LIKE @Ma_kh
	
		--170828160107
		--http://forum.fast.com.vn/showthread.php?t=19873
		update #nxtadd
		set gia_nt = CASE WHEN sl_nhap = 0 THEN gia_nt ELSE ROUND(tien_nt/sl_nhap, @Round_Gia_nt) END,
			gia = CASE WHEN sl_nhap = 0 THEN gia ELSE ROUND(tien/sl_nhap, @Round_Gia) END
		WHERE nxt = 1
		
		--
		update #nxtadd
		set so_luong = 	CASE WHEN nxt = 1 THEN sl_nhap ELSE (CASE WHEN nxt = 2 THEN sl_xuat ELSE 0 END) END
		
		update #nxtadd
		set tien_nt = CASE WHEN nxt = 1 and vtien <> 0 AND ma_ct NOT IN ('PNF') THEN vtien_nt 
						   WHEN (nxt = 2 OR ma_ct IN ('PNF')) and vtien2 <> 0 THEN vtien_nt2 
						   ELSE 0 END,
			tien = CASE WHEN nxt = 1 and vtien <> 0 AND ma_ct NOT IN ('PNF') THEN vtien 
						WHEN (nxt = 2 OR ma_ct IN ('PNF')) and vtien2 <> 0 THEN vtien2 
						ELSE 0 END,
			gia_nt = CASE WHEN nxt = 1 and vtien <> 0 AND ma_ct NOT IN ('PNF') THEN vgia_nt
						  WHEN (nxt = 2 OR ma_ct IN ('PNF')) and vtien2 <> 0 THEN vgia_nt2 
						  ELSE 0 END,
			gia = CASE WHEN nxt = 1 and vtien <> 0 AND ma_ct NOT IN ('PNF') THEN vgia 
					   WHEN (nxt = 2 OR ma_ct IN ('PNF')) and vtien2 <> 0 THEN vgia2 
					   ELSE 0 END
		--170828160107
		--http://forum.fast.com.vn/showthread.php?t=19873
		WHERE nxt != 1

		update a
		set a.dien_giai = rtrim(ltrim(b.ma_vt)) + ' - ' + rtrim(ltrim(b.ten_vt)),
			a.dien_giai2 = rtrim(ltrim(b.ma_vt)) + ' - ' + rtrim(ltrim(b.ten_vt2))
		from #nxtadd as a, dmvt as b
		where a.ma_vt = b.ma_vt
		update #glNkcsc
		set ftag = 1
		--150928132216 thuong yeu cau dua dong chi tiet len tren ngày 29/09/2015
		insert into	#glNkcsc(ftag, stt_rec, stt_rec0, ma_ct0, stt_ct_nkc, ngay_ct0, so_ct0,
								ngay_ct, ngay_lct, so_ct , ma_vv, tk_du, ps_no, ps_co, ma_nt, ty_gia,
								ps_no_nt, ps_co_nt, dien_giai, dien_giai2, ong_ba, ma_ct, ct_nxt, nh_dk,
								so_luong, gia_nt, gia, tien_nt, tien,ma_td,ma_hd,ma_hdm,ma_qs, ma_dvcs)
		select 0, stt_rec, stt_rec0, '', dmct.stt_ct_nkc, null, '',
				ngay_ct, null, dbo.trim(#nxtadd.so_ct) as so_ct, ma_vv, '', 0, 0, '', null,
				0, 0, dien_giai, dien_giai2, '', #nxtadd.ma_ct, null,'ZZZ',
				so_luong, gia_nt, gia, tien_nt, tien,ma_td,ma_hd,ma_hdm,#nxtadd.ma_qs, #nxtadd.ma_dvcs
		from #nxtadd LEFT JOIN dmct ON #nxtadd.ma_ct = dmct.ma_ct

	End
	
	select * from #Tong
	--select * from #glNkcsc order by ngay_ct, stt_rec, stt_ct_nkc desc, so_ct
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct, stt_ct_nkc,  so_ct, stt_rec, nh_dk) as rn, * 
		INTO #tmp
	FROM #glNkcsc 
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct, stt_ct_nkc, so_ct,  stt_rec, nh_dk) as stt, *
		INTO #result
	FROM #tmp
	WHERE rn = 1
	
	SELECT NULL as stt, *
		INTO #tmp2
	FROM #tmp
	WHERE rn != 1
	
	INSERT INTO #result
		SELECT * FROM #tmp2
		
	--select * from #result
	--ORDER BY ngay_ct, stt_ct_nkc, so_ct,  stt_rec, nh_dk, rn
	IF @Gop_tk=0
	BEGIN
		select * from #result
		ORDER BY ngay_ct, stt_ct_nkc, so_ct,  stt_rec, nh_dk, rn
	END
	ELSE IF @Gop_tk=1
	BEGIN
		PRINT 'GOP_TK'
		SELECT ngay_ct, ma_ct0, so_ct, ngay_lct, dien_giai, tk_du, ps_no, ps_no_nt, ps_co, ps_co_nt, ma_nt, ty_gia, ma_vv, ma_td, ma_hd, ma_hdm, ma_ct, ma_dvcs, stt_ct_nkc, nh_dk, stt_rec, stt_rec0, ma_qs, so_luong, gia, gia_nt, tien, tien_nt, rn, ftag
		INTO #tmpResult
		FROM #result
		WHERE 1=0
		
		INSERT INTO #tmpResult
		SELECT MAX(ngay_ct), MAX(ma_ct0), MAX(so_ct), MAX(ngay_lct), MAX(dien_giai), tk_du, SUM(ps_no), SUM(ps_no_nt), SUM(ps_co), SUM(ps_co_nt), MAX(ma_nt), AVG(ty_gia), MAX(ma_vv), MAX(ma_td), MAX(ma_hd), MAX(ma_hdm), MAX(ma_ct), MAX(ma_dvcs), MAX(stt_ct_nkc), MAX(nh_dk), stt_rec, MAX(stt_rec0), MAX(ma_qs), SUM(so_luong), SUM(gia), SUM(gia_nt), SUM(tien), SUM(tien_nt), MAX(rn), MAX(ftag)
		FROM #result
		GROUP BY stt_rec,tk_du
		
		SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct,stt_ct_nkc,so_ct , nh_dk) as stt, *
		INTO #resultKQ
		FROM #tmpResult
		
		select * from #resultKQ
		ORDER BY ngay_ct,stt_ct_nkc,so_ct , nh_dk
	END

End
