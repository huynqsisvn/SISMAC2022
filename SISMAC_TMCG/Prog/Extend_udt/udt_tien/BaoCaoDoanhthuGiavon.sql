IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'BaoCaoDoanhthuGiavon' AND type = 'P')
 DROP PROCEDURE [BaoCaoDoanhthuGiavon]

GO


--EXEC BaoCaoDoanhthuGiavon '20150101', '20151231', '', '632', '511', 0
CREATE PROCEDURE [dbo].[BaoCaoDoanhthuGiavon]
	@Ngay_ct1 as udt_ngay_ct,
	@Ngay_ct2 as udt_ngay_ct,
	@Ma_dvcs udt_para_ma_dm,
	@Tk_no as udt_tk_list,
	@Tk_co as udt_tk_list,
    @User_id udt_user_id,
    @Id INT = 35
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
	Declare	@Condition as varchar(8000)
	
	SET @Ma_dvcs = RTRIM(@Ma_dvcs) +'%'
	SET @Tk_no = Replace(@Tk_no, ' ', '')
	
	SELECT CAST(0 as INT) as stt,
			CAST('' as NVARCHAR(255)) as loai, 
			CAST(NULL as NVARCHAR(MAX)) as ten,
			CAST(NULL as NVARCHAR(MAX)) as ten2,
			ps_no as giatri, ps_no_nt as giatri_nt
		INTO #result
		FROM ct00
		WHERE 1 = 0
	
	--Tạo table tạm cho CDTK11
	INSERT INTO #result (stt, loai, ten, ten2, giatri, giatri_nt)
	SELECT 2 as stt, 'GV' as loai, 
			N'Giá vốn', N'Cost',
			SUM(ps_no) as ps_no, SUM(ps_no_nt) as ps_no_nt 
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.Inlist(tk, @Tk_no, ',') = 1
				AND ps_no != 0
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri, giatri_nt)
	SELECT 1 as stt, 'DT' as loai, 
			N'Doanh thu', N'Revenue',
			SUM(ps_co) as ps_co,SUM(ps_co_nt) as ps_co_nt
		FROM ct00
		WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
				AND ma_dvcs LIKE @Ma_dvcs
				AND dbo.Inlist(tk, @Tk_co, ',') = 1
				AND ps_co != 0
	
	UPDATE #result SET giatri = ISNULL(giatri, 0), giatri_nt = ISNULL(giatri_nt, 0)
	
	
	DECLARE @dt udt_tien, @dt_nt udt_tien_nt
	DECLARE @gv udt_tien, @gv_nt udt_tien_nt
	
	SELECT @dt = giatri, @dt_nt = giatri_nt FROM #result WHERE loai = 'DT'
	SELECT @gv = giatri, @gv_nt = giatri_nt FROM #result WHERE loai = 'GV'
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri, giatri_nt)
	SELECT 3 as stt, 'LG' as loai, 
			N'Lãi gộp', N'Gross revenue', 
			@dt - @gv as giatri,
			@dt_nt - @gv_nt as giatri_nt
	
	INSERT INTO #result (stt, loai, ten, ten2, giatri, giatri_nt)
	SELECT 4 as stt, 'TL' as loai, 
			N'Tỷ lệ (%)', N'Rate (%)',
			CASE WHEN @gv = 0 THEN 0 ELSE ROUND((@dt - @gv)/@gv * 100, 2) END as giatri,
			CASE WHEN @gv_nt = 0 THEN 0 ELSE ROUND((@dt_nt - @gv_nt)/@gv_nt * 100, 2) END as giatri_nt
	
	--Lay thong tin so le
	DECLARE @Round INT
	SELECT @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)
	
	declare @DonViTinh int, @Chia int
	select @DonViTinh = donvitinh from dmbusinesscenter 
		where id = @Id --ma_bao_cao = 'CanDoiKeKoan' --and [user_id] = @User_id


	set @Chia = CASE @DonViTinh	WHEN 1 THEN 1000 -- ngàn đồng
								WHEN 2 THEN 1000000 -- triệu đồng
								else 1	end			-- đồng
								
	update #Result
	set giatri = Round(giatri/@Chia, @Round)
					
	SELECT * FROM #result ORDER BY stt
	
END




