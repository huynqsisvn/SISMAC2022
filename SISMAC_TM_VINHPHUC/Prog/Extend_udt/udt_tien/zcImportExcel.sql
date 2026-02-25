IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'zcImportExcel' AND type = 'P')
 DROP PROCEDURE [zcImportExcel]

GO
--exec [zcImportExcel] '1', '0', 1, '0', 'cty', 'da_ngoc'
CREATE PROCEDURE [dbo].[zcImportExcel]
@CheckTrung char(1),
@CheckLong char(1),
@User_id udt_user_id = 1,
@OverWrite char(1) = '0',
@Ma_dvcs udt_ma_dvcs,
@Ma_vv udt_ma_vv
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
begin
--select * from dmtd4 where ma_td4 = 'A004'
--select * from dmtdimex from dmtd4
	EXEC dbo.SetNullToDefaultValue 'dmtdimex'
	UPDATE dmtdimex SET ma_td4 = LTRIM(RTRIM(UPPER(ma_td4))),
						ma_vv = LTRIM(RTRIM(UPPER(@Ma_vv))),
						ma_dvcs = case when isnull(ma_dvcs,'') = '' then LTRIM(RTRIM(UPPER(@Ma_dvcs))) else LTRIM(RTRIM(UPPER(Ma_dvcs))) end,
						ma_tra_cuu = cast(stt as nvarchar(24))
	UPDATE dmtdimex SET [status] = '0' where isnull(status, '') = ''

	DECLARE @Tally int
	SET @Tally = 0

	IF @CheckTrung = '1'
	BEGIN
		SELECT ma_td4, SUM(1) as lan
		FROM dmtdimex where isnull(ma_td4, '') <> ''
		GROUP BY ma_td4
		HAVING SUM(1) > 1
		SET @Tally = @Tally + @@RowCount
	END

	--ten_td bi bỏ trống
	select ten_td, count(*) as so_dong from dmtdimex where isnull(ten_td, '') = '' group by ten_td 
	SET @Tally = @Tally + @@RowCount

--ma_dvcs
	select ma_dvcs from dmtdimex where rtrim(ltrim(ma_dvcs)) not in (select rtrim(ltrim(ma_dvcs)) from dmdvcs)
	SET @Tally = @Tally + @@RowCount


--nếu ma_td có nhập thì phải nhập tất cả
	declare @count_ma_td int, @ma_td_null int
	set @count_ma_td = 0
	set @ma_td_null = 0

	SELECT @count_ma_td = count(*)
	FROM dmtdimex

	SELECT @ma_td_null = count(*)
	FROM dmtdimex
	where ltrim(rtrim(isnull(ma_td4, ''))) <> ''

	if(@count_ma_td <> @ma_td_null and @ma_td_null <> 0)
	Begin
		select ma_td4, ten_td from dmtdimex where ltrim(rtrim(isnull(ma_td4, ''))) = ''
		SET @Tally = @Tally + @@RowCount
	End
	Else
		select ma_td4, ten_td from dmtdimex where 1 = 0
	
--kieu_tc
	select distinct kieu_ct from dmtdimex where kieu_ct  not in  (1, 2)
	SET @Tally = @Tally + @@RowCount

--status
	select distinct [status] from dmtdimex where [status]  not in  ('0', '1', '2', '3', '4')
	SET @Tally = @Tally + @@RowCount

--ma_nt
	select distinct ma_nt from dmtdimex where 1 = 0 -- rtrim(ltrim(ma_nt)) not in (select rtrim(ltrim(ma_nt)) from dmnt)
	SET @Tally = @Tally + @@RowCount
	
	IF @Tally > 0
	Begin
		delete dmtdimex
		RETURN @Tally
	End

	declare @ma_tra_cuu_max int
	set @ma_tra_cuu_max = 0 -- lấy ma_tra_cuu max trong dmtd4 của @ma_vv
	select @ma_tra_cuu_max =  max(cast(ma_tra_cuu as int)) from dmtd4 where  rtrim(ltrim(ma_vv)) = rtrim(ltrim(@Ma_vv))
	
--Điền ma_td4 tự động nếu bỏ trống
	if(not exists (select top 1 * from dmtdimex where isnull(ma_td4, '') <> ''))
	Begin

		select identity(int, 1, 1) as id, * into #Temp from dmtdimex order by stt
		update #Temp
		set ma_td4 = 'A' + REPLICATE(0,4 - LEN(convert(char, (id + isnull(@ma_tra_cuu_max, 0)))))+ convert(char, (id + isnull(@ma_tra_cuu_max, 0)))

		update a
		set a.ma_td4 = b.ma_td4, a.ma_tra_cuu = cast(b.id as nvarchar(24))
		from dmtdimex as a, #Temp as b
		where a.stt = b.stt
		
	End

	--không ghi đè thì xóa dmtdimex, ngược lại xóa dmtd
	IF @OverWrite = '0' -- Không ghi đè
		DELETE  from dmtdimex where rtrim(ltrim(ma_td4)) + rtrim(ltrim(ma_vv)) in (select rtrim(ltrim(ma_td4)) + rtrim(ltrim(ma_vv)) from dmtd4)
	ELSE
		DELETE  from dmtd4 where rtrim(ltrim(ma_td4)) + rtrim(ltrim(ma_vv)) in (select rtrim(ltrim(ma_td4)) + rtrim(ltrim(ma_vv)) from dmtdimex)

----Nếu là ma_nt0
	DECLARE @Ma_nt udt_ma_nt
	SELECT TOP 1 @Ma_nt = RTRIM(Value)
	FROM options
	WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt IS NULL SET @Ma_nt = 'VND'
	
	update dmtdimex
	set sl_td2_nt = 0, sl_td3_nt = 0, thue_nt= 0, tien_nt = 0, thue_tt_nt = 0
	where RTRIM(ltrim(ma_nt)) = RTRIM(ltrim(@Ma_nt))

	DECLARE @Today udt_ngay_ct, @Now varchar(8)
	SET @Today = CAST(CONVERT(varchar(11), GETDATE(), 113) as smalldatetime)
	SET @Now = CONVERT(varchar(8), GETDATE(), 114)
	DECLARE @User_name udt_user_name
	select @User_name = [user_name] from userinfo where [user_id] = @User_id

	-----Định dang lại số liệu theo tham số hệ thống
	declare @M_ROUND int, @M_ROUND_NT int
	select @M_ROUND = value from sysvar where name = 'M_ROUND'
	select @M_ROUND_NT = value from sysvar where name = 'M_ROUND_NT'
	
	update dmtdimex
	set sl_td3 = round(sl_td3, @M_ROUND),
		tien = round(tien, @M_ROUND),
		thue = round(thue, @M_ROUND),
		thue_tt = round(thue_tt, @M_ROUND),
		sl_td3_nt = round(sl_td3_nt, @M_ROUND_NT),
		tien_nt = round(tien_nt, @M_ROUND_NT),
		thue_nt = round(thue_nt, @M_ROUND_NT),
		thue_tt_nt = round(thue_tt, @M_ROUND_NT)

	---------Đưa số liệu vào
	insert into dmtd4 (ma_dt_me, ma_td4, ma_vv, ten_td, ten_td2, dvt, kieu_ct, sl_td1, sl_td2, sl_td2_nt, sl_td3, sl_td3_nt, thue, thue_nt,
					  ngay1, sl_th, tien, tien_nt, thue_tt, thue_tt_nt, cong_thuc, [status], ghi_chu, ma_dvcs, cach_tinh, ma_tra_cuu,ma_nt,
					date, time, [user_id], date0, time0, [user_id0],  [user_name], [user_name0])
	SELECT ma_dt_me, ma_td4, ma_vv, ten_td, ten_td2, dvt, kieu_ct, sl_td1, sl_td2, sl_td2_nt, sl_td3, sl_td3_nt, thue, thue_nt,
					  ngay1, sl_th, tien, tien_nt, thue_tt, thue_tt_nt, cong_thuc, [status], ghi_chu, ma_dvcs, cach_tinh, ma_tra_cuu, ma_nt,
				@Today, @Now, @User_id, @Today, @Now, @User_id,  @User_name, @User_name
	FROM dmtdimex
	ORDER BY stt
	
	-----
	DELETE dmtdimex

	
	--Cập nhật lại ma_tra_cuu trong dmtd4 của @ma_vv
	select ma_td4, ma_vv, identity(int, 1, 1) as stt 
	into #du_toan 
	from dmtd4 
	where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@Ma_vv))
	order by ma_td4
	
	update a
	set a.ma_tra_cuu = cast(b.stt as nvarchar(24))
	from dmtd4 as a, #du_toan as b
	where rtrim(ltrim(a.ma_td4)) + rtrim(ltrim(a.ma_vv))  = rtrim(ltrim(b.ma_td4)) + rtrim(ltrim(b.ma_vv)) 
	
	--Cập nhật lại giá trị theo công thức trong dmtd4
	exec [dbo].[zcImportExcel];2 @Ma_vv
	
	Exec [SMDM_UPDATE_SEARCH] 'dmtd4', 'v_dmtd4', 'ma_td4;ma_vv', 'ma_vv', @Ma_vv
end


--Cập nhật lại giá trị theo công thức trong dmtd ( chỉ với @Ma_vv)














GO

CREATE PROCEDURE [dbo].[zcImportExcel];2 
@Ma_vv udt_ma_vv
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
begin

	--------Tính lại số liệu các dòng có công thức
	--1. lấy các dòng có công thức
	select identity(int, 1, 1) as id, * 
	into #cong_thuc from dmtd4 
	where rtrim(ltrim(isnull(cong_thuc, ''))) <> '' and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
	order by ma_td4

	declare @count int, @i int, @ma_td_info udt_ma_td, @cong_thuc udt_cong_thuc , @ma_td_dau udt_ma_td, @ma_td_cuoi udt_ma_td
	declare @t_sl_td3 udt_so_luong, @t_tien udt_tien, @t_thue udt_tien, @t_thue_tt udt_tien
	declare @t_sl_td3_nt udt_so_luong, @t_tien_nt udt_tien_nt, @t_thue_nt udt_tien_nt, @t_thue_tt_nt udt_tien_nt
	set @i = 1
	select @count = count(*) from #cong_thuc

	select ma_td4, cong_thuc into #cong_thuc_sai from dmtd4 where 1 = 0
	
	while(@i <= @count)
	Begin
		select @ma_td_info = ma_td4,  @cong_thuc = replace(cong_thuc, ' ', '') from #cong_thuc where id = @i
		--1. Nếu công thức có dấu cộng (+)
		if(CHARINDEX('+', @cong_thuc, 1) > 0)
		Begin
			select * into #Items_cong_thuc  from dbo.SPLIT(@cong_thuc, '+')
		--Kiểm tra các thành phần của công thức có trong dmtd không
			select items, @cong_thuc as cong_thuc into #cong_thuc_sai_tmp from #Items_cong_thuc where rtrim(ltrim(items)) not in (select rtrim(ltrim(ma_td4)) from dmtd4 where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
			if (exists(select * from #cong_thuc_sai_tmp))
			Begin
				insert into #cong_thuc_sai(ma_td4, cong_thuc) select @ma_td_info, @cong_thuc
			End
			else
			Begin
				select @t_sl_td3 = sum(sl_td3) , @t_thue = sum(thue) , @t_tien = sum(tien), @t_thue_tt = sum(thue_tt),
					   @t_sl_td3_nt = sum(sl_td3_nt) , @t_thue_nt = sum(thue_nt) , @t_tien_nt = sum(tien_nt), @t_thue_tt = sum(thue_tt_nt)
				from dmtd4
				where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)) and rtrim(ltrim(ma_td4)) in (select rtrim(ltrim(items)) from #Items_cong_thuc)
				
				update dmtd4
				set sl_td3 = @t_sl_td3, thue = @t_thue, tien = @t_tien, thue_tt = @t_thue_tt,
					sl_td3_nt = @t_sl_td3_nt, thue_nt = @t_thue_nt, tien_nt = @t_tien_nt, thue_tt_nt = @t_thue_tt_nt
				where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_info)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
			End
		
			drop table #Items_cong_thuc
			drop table #cong_thuc_sai_tmp
		End
		
		--1. Nếu công thức có dấu 2 chấm (:)
		if(CHARINDEX(':', @cong_thuc, 1) > 0)
		Begin
			select identity(int, 1, 1) as dau_cuoi, * into #Items_cong_thuc_2  from dbo.SPLIT(@cong_thuc, ':')
			if exists(select count(*) from #Items_cong_thuc_2 having count(*) = 2)
			Begin
		--Kiểm tra các thành phần của công thức có trong dmtd không
				select @ma_td_dau = items from #Items_cong_thuc_2 where dau_cuoi = 1
				select @ma_td_cuoi = items from #Items_cong_thuc_2 where dau_cuoi = 2
				if (not exists(select * from dmtd4 where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_dau)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
					or
					not exists(select * from dmtd4 where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_cuoi)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)))
					)
				Begin
					insert into #cong_thuc_sai(ma_td4, cong_thuc) select @ma_td_info, @cong_thuc
				End
				else
				Begin
					select @t_sl_td3 = sum(sl_td3) , @t_thue = sum(thue) , @t_tien = sum(tien), @t_thue_tt = sum(thue_tt),
						   @t_sl_td3_nt = sum(sl_td3_nt) , @t_thue_nt = sum(thue_nt) , @t_tien_nt = sum(tien_nt), @t_thue_tt_nt = sum(thue_tt_nt)
					from dmtd4
					where rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv)) and rtrim(ltrim(@ma_td_dau)) <= rtrim(ltrim(ma_td4)) and rtrim(ltrim(ma_td4)) <= rtrim(ltrim(@ma_td_cuoi))
					
					update dmtd4
					set sl_td3 = @t_sl_td3, thue = @t_thue, tien = @t_tien, thue_tt = @t_thue_tt,
						sl_td3_nt = @t_sl_td3_nt, thue_nt = @t_thue_nt, tien_nt = @t_tien_nt, thue_tt_nt = @t_thue_tt_nt
					where rtrim(ltrim(ma_td4)) = rtrim(ltrim(@ma_td_info)) and rtrim(ltrim(ma_vv)) = rtrim(ltrim(@ma_vv))
				End
		
			End

			drop table #Items_cong_thuc_2
			
		End
		set @i = @i + 1
	End
	select ma_td4, cong_thuc as cong_thuc_sai from #cong_thuc_sai
End

