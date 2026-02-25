IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'smimexcdntxt' AND type = 'P')
 DROP PROCEDURE [smimexcdntxt]

GO
 CREATE PROCEDURE  [dbo].[smimexcdntxt]
	@CheckTrung char(1),
	@CheckLong char(1),
	@User_id udt_user_id = 1,
	@OverWrite char(1) = '0',
	@Ma_dvcs udt_ma_dvcs
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
begin

	declare @M_NGAY_KY1 udt_ngay_ct
	select @M_NGAY_KY1 = ngay_ky1 from dmstt

	UPDATE cdntxtimex SET ma_vt = LTRIM(RTRIM(UPPER(ma_vt))),
							ma_kho = LTRIM(RTRIM(UPPER(ma_kho)))
	EXEC dbo.SetNullToDefaultValue 'cdntxtimex'

	DECLARE @Tally INT
	SET @Tally = 0

	select * from cdntxtimex where ngay_ct >= @M_NGAY_KY1 or ngay_ct is null
	SET @Tally = @Tally + @@RowCount

	IF @CheckTrung = '1'
	BEGIN
		SELECT 0 AS trung, ngay_ct, so_ct, ma_vt,ma_kho, SUM(1) as lan
		FROM cdntxtimex
		GROUP BY ngay_ct, so_ct, ma_vt,ma_kho
		HAVING SUM(1) > 1

		SET @Tally = @Tally + @@RowCount
	END
	ELSE
		SELECT 0 AS trung, ngay_ct, so_ct, ma_vt,ma_kho, 0 as lan
		FROM cdntxtimex
		WHERE 1 = 0

	;WITH CTEkho0
	AS
	(
		SELECT ma_kho FROM cdntxtimex
		EXCEPT
		SELECT ma_kho FROM dmkho where rtrim(ltrim(ma_dvcs)) = rtrim(ltrim(@Ma_dvcs))
	)
	SELECT 0 AS kho0, ma_kho FROM CTEkho0
	SET @Tally = @Tally + @@RowCount


	;WITH CTEvt0
	AS
	(
		SELECT ma_vt FROM cdntxtimex
		EXCEPT
		SELECT ma_vt FROM dmvt
	)
	SELECT 0 AS vt0, ma_vt FROM CTEvt0
	SET @Tally = @Tally + @@RowCount

	--Kiem tra vat tu không phải ntxt
	SELECT i.ma_vt FROM cdntxtimex i, dmvt d where  rtrim(ltrim(i.ma_vt)) = rtrim(ltrim(d.ma_vt)) and d.gia_ton != 3 and isnull(ltrim(rtrim(i.ma_vt)),'') <> ''
	SET @Tally = @Tally + @@RowCount

	--Kiem tra mã n.tệ
	--Khong kiem tra ma_nt (da bo)
	SELECT distinct ma_nt FROM cdntxtimex  
	where 1=0 and  rtrim(ltrim(ma_nt)) not in ( select rtrim(ltrim(ma_nt)) from dmnt)
	SET @Tally = @Tally + @@RowCount

	IF @Tally > 0
	Begin
		delete cdntxtimex
		RETURN @Tally
	end
	
	update cdntxtimex set so_ct = dbo.PadL(LTRIM(RTRIM(so_ct)), dbo.Fsize('ct00', 'so_ct'), ' ')

	Declare @m_ma_nt0 as udt_ma_nt
	Set @m_ma_nt0 = ''
	
	select @m_ma_nt0 = value From options where name = 'M_MA_NT0'
	
	Update cdntxtimex Set ma_nt = @m_ma_nt0

	DECLARE @Today udt_ngay_ct, @Now VARCHAR(8)
	SET @Today = CAST(CONVERT(VARCHAR(11), GETDATE(), 113) AS SmallDateTime)
	SET @Now = CONVERT(VARCHAR(8), GETDATE(), 114)
	DECLARE @User_name udt_user_name
	select @User_name = [user_name] from userinfo where [user_id] = @User_id

	--Không kiểm tra điều kiện này
	--IF @OverWrite = '0'
	--	DELETE cdntxtimex from cdntxtimex i join cdntxt d
	--ON i.ngay_ct = d.ngay_ct AND rtrim(ltrim(i.ma_vt)) = rtrim(ltrim(d.ma_vt))
	--AND rtrim(ltrim(i.ma_kho)) = rtrim(ltrim(d.ma_kho)) AND rtrim(ltrim(i.so_ct)) = rtrim(ltrim(i.so_ct))
	--ELSE
	--DELETE cdntxt from cdntxtimex i join cdntxt d
	--ON i.ngay_ct = d.ngay_ct AND rtrim(ltrim(i.ma_vt)) = rtrim(ltrim(d.ma_vt))
	--AND rtrim(ltrim(i.ma_kho)) = rtrim(ltrim(d.ma_kho)) AND rtrim(ltrim(i.so_ct)) = rtrim(ltrim(i.so_ct))
	--AND i.ma_kho = d.ma_kho
	-- đưa dữ liệu vào

	select identity(int, 1, 1) as stt, * 
	into #cdntxtimex 
	from cdntxtimex

	declare @stt int, @count int, @M_WS_ID char(8), @stt_rec udt_stt_rec, @ngay_ct udt_ngay_ct, @so_ct udt_so_ct, @ma_kho udt_ma_kho, @ma_vt udt_ma_vt
	declare @ma_nt udt_ma_nt, @so_luong udt_so_luong, @tien udt_tien, @tien_nt udt_tien_nt
	set @stt = 1
	select @count = count(*) from #cdntxtimex
	select @M_WS_ID = value from options where name = 'M_WS_ID'

	--CREATE TABLE #T1(stt_rec varchar(16))
	select udt_stt_rec as stt_rec INTO #T1 from udt
	while(@stt <= @count)
	Begin
		--Lấy Stt_rec
		 delete #T1
		 insert into #T1  Exec [dbo].[GetSttRec] 'PNZ', @M_WS_ID
		 select @stt_rec = stt_rec from #T1
		 
		--Lấy số liệu từng dòng
		select @ngay_ct = ngay_ct, @so_ct = so_ct, @ma_kho = ma_kho, @ma_vt = ma_vt, @ma_nt = ma_nt, @so_luong = so_luong, @tien = tien, @tien_nt = tien_nt
		from #cdntxtimex
		where stt = @stt
		SET @so_ct = dbo.PadL(LTRIM(RTRIM(@so_ct)), dbo.Fsize('ct00', 'so_ct'), ' ')
		
		-- đưa số liệu vào cdntxt
		Exec [dbo].[INSD0NTXT] 0, @stt_rec, @ngay_ct, @so_ct, @ma_kho, @ma_vt, @ma_nt, @so_luong, @tien, @tien_nt, @Today, @Now, @User_id
		
		-- đưa số liệu vào cdvt
		Exec [dbo].[INSD0NTXT_Update] @ma_kho, @ma_vt, @so_luong, @tien, @tien_nt, 0, 0, 0, @Today, @Now, @User_id
		set @stt = @stt + 1
	End
	delete cdntxtimex
end


