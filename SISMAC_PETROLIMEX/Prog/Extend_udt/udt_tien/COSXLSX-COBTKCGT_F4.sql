IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLSX-COBTKCGT_F4' AND type = 'P')
 DROP PROCEDURE [COSXLSX-COBTKCGT_F4]

GO
 CREATE PROCEDURE [dbo].[COSXLSX-COBTKCGT_F4]
           @Nam udt_nam,
           @ky numeric(2,0),
           @ma_dvcs udt_para_ma_dm,
           @ma_bpht udt_para_ma_dm,
           @so_lsx udt_para_ma_dm,
           @user_id udt_user_id,
           @ma_qs udt_para_ma_dm,
           @so_ct udt_so_ct
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN  


	declare @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct, @ma_ct udt_ma_ct
	set @ma_ct = 'CO1'
	set @Ngay_ct1 = dbo.GetBop(@nam, @ky)
	set @Ngay_ct2 = dbo.GetEop(@nam, @ky)

--Xoa cac ban ghi voi cac but toan da chon

	delete from ct00
	where ngay_ct between @Ngay_ct1 and @Ngay_ct2 and Ma_ct = @ma_ct
--Lay du lieu ket chuyen

	-- Lọc giá thành theo yếu tố chi phí
	select a.*, 1 as loai_tk, isnull(CASE WHEN d.doi_tuong_gt IN (3, 4) THEN c.tk_dd ELSE d.tk_spdd END, '') as tk_no,
			isnull(b.tk_no, '') as tk_co,
			d.doi_tuong_gt, d.ten_dt_gt, d.ten_dt_gt2,
			b.ten_ytcp, b.ten_ytcp2
	into #pstmp
	from [cosxlsx-cdspytcp] a JOIN [cosxlsx-dmytcp] b ON b.kc_ck = 1 AND a.ma_ytcp = b.ma_ytcp
				LEFT JOIN dmbpht c ON a.ma_bpht = c.ma_bpht
				LEFT JOIN v_dmvt d ON a.ma_sp = d.ma_vt
	where ((a.nam * 13 + a.thang) = (@nam * 13 + @ky)) 
			AND a.ma_dvcs = @Ma_dvcs
			AND (@Ma_bpht = '' OR a.ma_bpht = @Ma_bpht)
			AND (@So_lsx = '' OR a.so_lsx = @So_lsx)
	
UPDATE #pstmp SET ma_bpht = CASE WHEN doi_tuong_gt IN (3, 4) THEN ma_bpht ELSE '' END,
				so_lsx = CASE WHEN doi_tuong_gt = 2 THEN so_lsx ELSE '' END

select a.ma_ytcp, a.ma_sp, a.ma_bpht, a.so_lsx, a.tk_no, a.tk_co, a.ma_dvcs, sum(isnull(a.tien_ps,0)) as tien_ps, sum(isnull(a.tien_ps_nt,0)) as tien_ps_nt,
	MAX(a.date) as date, MAX(a.time) as time, MAX(a.user_id) as user_id,
	MAX(a.date0) as date0, MAX(a.time0) as time0, MAX(a.user_id0) as user_id0,
	MAX(RTRIM(a.ma_ytcp) + ' - ' + ten_ytcp) as dien_giai
into #Pskc
from #Pstmp a JOIN dmtk b ON a.tk_no = b.tk AND b.loai_tk = 1
				JOIN dmtk c ON a.tk_co = c.tk AND c.loai_tk = 1
where isnull(a.tk_no,'') <> '' and isnull(a.tk_co,'') <> ''
group by a.tk_no, a.tk_co, a.ma_dvcs, a.ma_ytcp, a.ma_bpht, a.so_lsx, a.ma_sp

delete from #Pskc where (abs(tien_ps) + abs(tien_ps_nt)) = 0
	
	--Cap nhat ngay, gio sua xoa
	UPDATE a SET date = CONVERT(Smalldatetime, CONVERT(NVARCHAR(11), GETDATE(), 113)),
				time = CONVERT(NVARCHAR(8), GETDATE(), 114),
				user_id = @User_id,
				date0 = CASE WHEN b.date0 IS NULL THEN CONVERT(Smalldatetime, CONVERT(NVARCHAR(11), GETDATE(), 113)) ELSE b.date0 END,
				time0 = CASE WHEN b.time0 IS NULL THEN CONVERT(NVARCHAR(8), GETDATE(), 114) ELSE b.time0 END,
				user_id0 = CASE WHEN b.user_id0 IS NULL THEN @User_id ELSE a.user_id0 END
		FROM #Pskc a LEFT JOIN [cosxlsx-ctbtkcdd] b 
				ON a.tk_no = b.tk_no AND a.tk_co = b.tk_co
					AND a.ma_dvcs = b.ma_dvcs
					AND a.ma_ytcp = b.ma_ytcp
					AND a.ma_bpht = b.ma_bpht
					AND a.so_lsx = b.so_lsx
					AND a.ma_sp = b.ma_sp
		
	DELETE [cosxlsx-ctbtkcdd] WHERE nam = @Nam AND thang = @Ky
	INSERT INTO [cosxlsx-ctbtkcdd]([nam],[thang],[tk_no],[tk_co],[ma_dvcs],
			ma_ytcp, ma_sp, ma_bpht, so_lsx, ma_qs, so_ct,
			[tien_nt],[tien],
			[date],[time],[user_id],[date0],[time0],[user_id0])
		SELECT @Nam, @Ky, tk_no, tk_co, ma_dvcs, 
				ma_ytcp, ma_sp, ma_bpht, so_lsx, @Ma_qs, @So_ct,
				tien_ps_nt, tien_ps,
				date, time, user_id, date0, time0, user_id0
			FROM #Pskc
	--Ket kut cap nhat ngay, gio


select identity(int, 1, 1) as id, * into #Pskc0 from #Pskc	
	
--Bắt đầu kết chuyển
	
	declare @dien_giai udt_ten_dien_giai, @i int, @count int

	
	set @so_ct = dbo.[PADL](rtrim(ltrim(@so_ct)), dbo.fsize('ct00', 'so_ct'), ' ')
	
	
	select @count = count(*) from #Pskc0
	set @i = 1
	
	declare @tkco udt_tk, @tkno udt_tk, @tien_ps udt_tien, @tien_ps_nt udt_tien_nt,
			@stt_rec udt_stt_rec, @ma_sp as udt_ma_vt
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
		select @tkco = tk_co, @tkno = tk_no, 
				@Dien_giai = dien_giai,
				@ma_bpht = ma_bpht, 
				@ma_sp = ma_sp,
				@so_lsx = so_lsx,
				@tien_ps = tien_ps, @tien_ps_nt = tien_ps_nt 
			from #Pskc0 where id = @i

		insert into ct00(stt_rec, so_ct, ngay_ct,ma_nt,ty_gia, ngay_lct,ma_dvcs, ma_ct, dien_giai, dien_giai0, 
				ma_bpht, ma_sp, so_lsx,
				tk, tk_du, ps_co, ps_no, ps_co_nt, ps_no_nt, nh_dk, stt_rec0,  
				[date], [time], date0, time0, [user_id], user_id0)
		values (@stt_rec, @so_ct, @Ngay_ct2,@ma_nt,@ty_gia, @Ngay_ct2,@ma_dvcs, @ma_ct, @dien_giai, @dien_giai, 
				@ma_bpht, @ma_sp, @so_lsx,
				@tkco, @tkno, @tien_ps, 0, @tien_ps_nt, 0 , REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i), REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i),
					convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108), @user_id, @user_id)
				
		insert into ct00(stt_rec, so_ct, ngay_ct,ma_nt,ty_gia, ngay_lct,ma_dvcs, ma_ct, dien_giai, dien_giai0, tk, tk_du, ps_co, ps_no, ps_co_nt, ps_no_nt, nh_dk, stt_rec0, [date], [time], date0, time0, [user_id], user_id0)
		values (@stt_rec, @so_ct, @Ngay_ct2, @ma_nt,@ty_gia, @Ngay_ct2,@ma_dvcs,  @ma_ct, @dien_giai, @dien_giai, @tkno, @tkco, 0 ,@tien_ps, 0, @tien_ps_nt , REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i), REPLICATE(0,3-LEN(@i))+ CONVERT(VARCHAR,@i),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108),convert (varchar(10), getdate(), 120),convert (char(8), getdate(), 108), @user_id, @user_id)
	
		set @i = @i + 1	
	End
END


