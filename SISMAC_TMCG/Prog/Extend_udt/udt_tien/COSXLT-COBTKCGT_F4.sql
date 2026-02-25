IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COBTKCGT_F4' AND type = 'P')
 DROP PROCEDURE [COSXLT-COBTKCGT_F4]

GO
 CREATE PROCEDURE [dbo].[COSXLT-COBTKCGT_F4]
   @nam			udt_nam,
   @ky			numeric(2,0),
   @ma_px		udt_para_ma_dm,
   @user_id		udt_user_id
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN  


	declare @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @ma_ct udt_ma_ct
	set @ma_ct = 'CO2'
	set @Ngay_ct1 = dbo.GetBop(@nam, @ky)
	set @Ngay_ct2 = dbo.GetEop(@nam, @ky)

--Xoa cac ban ghi voi cac but toan da chon

	delete from ct00
	where ngay_ct between @Ngay_ct1 and @Ngay_ct2 and Ma_ct = @ma_ct


	-- Lọc giá thành theo yếu tố chi phí
	select *, 1 as loai_tk, isnull((Select udt_tk From udt where 1=0), '') as tk_no,
							isnull((Select udt_tk From udt where 1=0), '') as tk_co,
							isnull((Select udt_ma_dvcs From udt where 1=0), '') as ma_dvcs
	into #pstmp
	from [cosxlt-cdspytcp]
	where ((nam * 13 + thang) = (@nam * 13 + @ky))  AND
		  (ma_ytcp in (select ma_ytcp from [cosxlt-dmytcp] where kc_ck = 1))
		  
-- Loc theo @ma_px		
	if(rtrim(isnull(@ma_px,'')) <> '')
		delete from #pstmp where rtrim(ltrim(ma_px)) <> rtrim(ltrim(@ma_px))
			
	update a
	set a.tk_no = b.tk_dd,
		a.ma_dvcs = b.ma_dvcs
	from #pstmp as a, dmpx as b
	where rtrim(ltrim(a.ma_px)) = rtrim(ltrim(b.ma_px))

	update a
	set a.tk_co = b.tk_no
	from #pstmp as a, [cosxlt-dmytcp] as b
	where rtrim(ltrim(a.ma_ytcp)) = rtrim(ltrim(b.ma_ytcp))

	update a
	set a.loai_tk = (CASE WHEN b.loai_tk = 1 THEN 1 ELSE 0 END)
	from #pstmp as a, dmtk as b
	where rtrim(ltrim(a.tk_no)) = rtrim(ltrim(b.tk))

	update a
	set a.loai_tk = (CASE WHEN b.loai_tk = 1 THEN 1 ELSE 0 END)
	from #pstmp as a, dmtk as b
	where rtrim(ltrim(a.tk_co)) = rtrim(ltrim(b.tk))

--	
	select tk_no, tk_co, ma_dvcs, sum(tien_ps) as tien_ps, sum(tien_ps_nt) as tien_ps_nt
	into #Pskc
	from #Pstmp
	where  isnull(tk_no,'') <> '' and isnull(tk_co,'') <> '' and loai_tk = 1
	group by tk_no, tk_co, ma_dvcs

	delete from #Pskc where (abs(tien_ps) + abs(tien_ps_nt)) = 0	
	select identity(int, 1, 1) as id, * into #Pskc0 from #Pskc	
	
--Bắt đầu kết chuyển
	
	declare @so_ct udt_so_ct, @dien_giai udt_ten_dien_giai, @temp char(3), @dien_giai0 udt_ten_dien_giai, @i int, @count int
	
	select @so_ct = ltrim(rtrim(ma_ct_in)) + 'CP' + REPLICATE(0,2 - LEN(convert(char, (@ky))))+ convert(char, (@ky)), @dien_giai = ten_ct from dmct where ma_ct = @ma_ct	
	set @so_ct = dbo.[PADL](rtrim(ltrim(@so_ct)), 12, ' ')
	
	set @dien_giai0 = @dien_giai

	select @count = count(*) from #Pskc0
	set @i = 1
	
	declare @ma_dvcs udt_ma_dvcs, @tkco udt_tk, @tkno udt_tk, @tien_ps udt_tien, @tien_ps_nt udt_tien_nt, @stt_rec udt_stt_rec
	declare @ma_nt udt_ma_nt, @ty_gia udt_ty_gia
	
	select @ma_nt = value,
			@ty_gia = 1
	from options
	where name like 'M_MA_NT0'
	
	select @stt_rec = value from options where name = 'm_ws_id'
	set @stt_rec = rtrim(ltrim(@stt_rec)) + REPLICATE(0,2 - LEN(convert(char, (@nam%100))))+ convert(char, (@nam%100)) + REPLICATE(0,2 - LEN(convert(char, (@ky))))+ convert(char, (@ky)) + '001' + @ma_ct
	set @stt_rec = Replace(@stt_rec,' ','')
	print @stt_rec
	while(@i <= @count)
	Begin
		select @ma_dvcs = ma_dvcs, @tkco = tk_co, @tkno = tk_no, @tien_ps = tien_ps, @tien_ps_nt = tien_ps_nt from #Pskc0 where id = @i

		insert into ct00(stt_rec, so_ct, ngay_ct,ma_nt,ty_gia, ngay_lct,ma_dvcs, ma_ct, dien_giai, dien_giai0, tk, tk_du, ps_co, ps_no, ps_co_nt, ps_no_nt, nh_dk, stt_rec0,  [date], [time], date0, time0, [user_id], user_id0)
		values (@stt_rec, @so_ct, @Ngay_ct2, @ma_nt,@ty_gia, @Ngay_ct2,@ma_dvcs, @ma_ct, @dien_giai, @dien_giai0, @tkco, @tkno, @tien_ps, 0, @tien_ps_nt, 0, REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i), REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108), @user_id, @user_id)
				
		insert into ct00(stt_rec, so_ct, ngay_ct,ma_nt,ty_gia, ngay_lct,ma_dvcs, ma_ct, dien_giai, dien_giai0, tk, tk_du, ps_co, ps_no, ps_co_nt, ps_no_nt, nh_dk, stt_rec0, [date], [time], date0, time0, [user_id], user_id0)
		values (@stt_rec, @so_ct, @Ngay_ct2, @ma_nt,@ty_gia, @Ngay_ct2,@ma_dvcs, @ma_ct, @dien_giai, @dien_giai0, @tkno, @tkco, 0,@tien_ps, 0, @tien_ps_nt , REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i), REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108), @user_id, @user_id)
	
		set @i = @i + 1	
	End
END
--exec [COSXLT-COBTKCGT_F4] 2012 , 1, '', 1




