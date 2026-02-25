IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'BaoCaoDoanhthuGiavon2Nam' AND type = 'P')
 DROP PROCEDURE [BaoCaoDoanhthuGiavon2Nam]

GO


--EXEC BaoCaoDoanhthuGiavon2Nam '20150101', '20151231', '', '632', '511', 0
CREATE PROCEDURE [dbo].[BaoCaoDoanhthuGiavon2Nam]
	@Ngay_ct1 as udt_ngay_ct,
	@Ngay_ct2 as udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Tk_no as udt_tk_list,
	@Tk_co as udt_tk_list,
    @User_id udt_user_id,
    @Id INT = 40
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
	DECLARE @Ngay_ct01 Smalldatetime, @Ngay_ct02 Smalldatetime
	SET @Ngay_ct01 = DATEADD(MONTH, -12, @Ngay_ct1)
	SET @Ngay_ct02 = DATEADD(MONTH, -12, @Ngay_ct2)
	
	Declare	@Condition as varchar(8000)
	
	SET @Ma_dvcs = RTRIM(@Ma_dvcs) +'%'
	SET @Tk_no = Replace(@Tk_no, ' ', '')
	
	SELECT CAST(0 as INT) as stt,
			CAST('' as NVARCHAR(255)) as loai, 
			CAST(NULL as NVARCHAR(MAX)) as ten,
			CAST(NULL as NVARCHAR(MAX)) as ten2,
			ps_no as giatri0, ps_no_nt as giatri_nt0,
			ps_no as giatri1, ps_no_nt as giatri_nt1
		INTO #result
		FROM ct00
		WHERE 1 = 0
	
	--Tạo table tạm cho CDTK11
	INSERT INTO #result (stt, loai, ten, ten2, giatri0, giatri_nt0, giatri1, giatri_nt1)
	SELECT 2 as stt, 'GV' as loai, 
			N'Giá vốn', N'Cost',
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02 THEN ps_no ELSE 0 END) as giatri0, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02 THEN ps_no_nt ELSE 0 END) as giatri_nt0, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_no ELSE 0 END) as giatri1, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_no_nt ELSE 0 END) as giatri_nt1
		FROM ct00
		WHERE ((ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02)
					OR (ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2))
				AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.Inlist(tk, @Tk_no, ',') = 1
				AND ps_no != 0
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri0, giatri_nt0, giatri1, giatri_nt1)
	SELECT 1 as stt, 'DT' as loai, 
			N'Doanh thu', N'Revenue',
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02 THEN ps_co ELSE 0 END) as giatri0, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02 THEN ps_co_nt ELSE 0 END) as giatri_nt0, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_co ELSE 0 END) as giatri1, 
			SUM(CASE WHEN ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2 THEN ps_co_nt ELSE 0 END) as giatri_nt1
		FROM ct00
		WHERE ((ngay_ct BETWEEN @Ngay_ct01 AND @Ngay_ct02)
					OR (ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2))
				AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.Inlist(tk, @Tk_co, ',') = 1
				AND ps_co != 0
	
	UPDATE #result SET giatri0 = ISNULL(giatri0, 0), giatri_nt0 = ISNULL(giatri_nt0, 0),
						giatri1 = ISNULL(giatri1, 0), giatri_nt1 = ISNULL(giatri_nt1, 0)
	
	
	DECLARE @dt0 udt_tien, @dt_nt0 udt_tien_nt, @dt1 udt_tien, @dt_nt1 udt_tien_nt
	DECLARE @gv0 udt_tien, @gv_nt0 udt_tien_nt, @gv1 udt_tien, @gv_nt1 udt_tien_nt
	
	SELECT @dt0 = giatri0, @dt_nt0 = giatri_nt0,
			@dt1 = giatri1, @dt_nt1 = giatri_nt1
		FROM #result WHERE loai = 'DT'
		
	SELECT @gv0 = giatri0, @gv_nt0 = giatri_nt0, 
			@gv1 = giatri1, @gv_nt1 = giatri_nt1
		FROM #result WHERE loai = 'GV'
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri0, giatri_nt0, giatri1, giatri_nt1)
	SELECT 3 as stt, 'LG' as loai, 
			N'Lãi gộp', N'Gross revenue', 
			@dt0 - @gv0 as giatri0,
			@dt_nt0 - @gv_nt0 as giatri_nt0,
			@dt1 - @gv1 as giatri1,
			@dt_nt1 - @gv_nt1 as giatri_nt1
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri0, giatri_nt0, giatri1, giatri_nt1)
	SELECT 4 as stt, 'TL' as loai, 
			N'Tỷ lệ lãi (%)', N'Rate (%)',
			CASE WHEN @gv0 = 0 THEN 0 ELSE ROUND((@dt0 - @gv0)/@gv0 * 100, 2) END as giatri0,
			CASE WHEN @gv_nt0 = 0 THEN 0 ELSE ROUND((@dt_nt0 - @gv_nt0)/@gv_nt0 * 100, 2) END as giatri_nt0,
			CASE WHEN @gv1 = 0 THEN 0 ELSE ROUND((@dt1 - @gv1)/@gv1 * 100, 2) END as giatri1,
			CASE WHEN @gv_nt1 = 0 THEN 0 ELSE ROUND((@dt_nt1 - @gv_nt1)/@gv_nt1 * 100, 2) END as giatri_nt1

	--Lay thong tin so le
	DECLARE @Round INT
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	declare @DonViTinh int, @Chia int
	select @DonViTinh = donvitinh from dmbusinesscenter 
		where id = @Id --ma_bao_cao = 'BCDTGV2nam' --and [user_id] = @User_id

	set @Chia = CASE @DonViTinh	WHEN 1 THEN 1000 -- ngàn đồng
								WHEN 2 THEN 1000000 -- triệu đồng
								else 1	end			-- đồng
								
	update #Result
	set giatri0 = Round(giatri0/@Chia, @Round),
		giatri1 = Round(giatri1/@Chia, @Round)	
					
	SELECT * FROM #result ORDER BY stt
	
END




