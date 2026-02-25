IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDSO1' AND type = 'P')
 DROP PROCEDURE [COTDSO1]

GO
--EXEC [COTDSO1] '20120101','20120831','abc%','621TDA001','1=1 and isnull(ma_td, '''') <> '''''
CREATE PROCEDURE [dbo].[COTDSO1]
	@StartDate as CHAR(8),
	@EndDate as CHAR(8),
	@ma_td udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@condition varchar(8000),
	@ma_dm udt_para_ma_dm
AS
begin
	declare @key0 varchar(MAX)
	SET @key0 = @condition + ' AND Tk LIKE '''+@tk+''' AND ma_td LIKE '''+@ma_td+''''
	
	SELECT ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #dk 
	FROM cdtd11 
	WHERE 1 = 0
	if(@ma_dm like 'dmtd')
	BEGIN
		EXEC [dbo].[GetSDtd] 0, @StartDate, @key0, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
		SELECT @condition = @condition + ' AND ma_td LIKE '''+@ma_td+''''	
	END
	if(@ma_dm like 'dmtd2')
	BEGIN
		EXEC [dbo].[GetSDtd2] 0, @StartDate, @key0, 'INSERT INTO #dk(ma_kh, ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
		SELECT @condition = @condition + ' AND ma_td2 LIKE '''+@ma_td+''''
	END
	if(@ma_dm like 'dmtd3')
	BEGIN
		EXEC [dbo].[GetSDtd3] 0, @StartDate, @key0, 'INSERT INTO #dk(ma_kh,ma_td, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
		SELECT @condition = @condition + ' AND ma_td3 LIKE '''+@ma_td+''''
	END
		
	select SUM(ISNULL(du_no00 - du_co00,0)) as du_no_dk, SUM(ISNULL(du_co00 - du_no00,0)) as du_co_dk,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as du_no_nt_dk, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as du_co_nt_dk,
			SUM(ISNULL(du_no00 - du_co00,0)) as ps_no, SUM(ISNULL(du_co00 - du_no00,0)) as ps_co,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as ps_no_nt, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as ps_co_nt,
			SUM(ISNULL(du_no00 - du_co00,0)) as du_no_ck, SUM(ISNULL(du_co00 - du_no00,0)) as du_co_ck,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as du_no_nt_ck, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as du_co_nt_ck
			INTO #SD
	from #dk
	GROUP BY ma_td

	IF(SELECT COUNT(1) FROM #SD WHERE 1=1)=0
	BEGIN
		INSERT INTO #SD(du_no_dk,du_co_dk,du_no_nt_dk,du_co_nt_dk,ps_no,ps_co,ps_no_nt,ps_co_nt,du_no_ck,du_co_ck,du_no_nt_ck,du_co_nt_ck)
			VALUES(0,0,0,0,0,0,0,0,0,0,0,0)
	END

	--UPDATE #SD
	--SET du_no_dk = CASE WHEN du_no_dk < 0 THEN 0 ELSE du_no_dk END,
	--	du_co_dk= CASE WHEN du_co_dk < 0 THEN 0 ELSE du_co_dk END,
	--	du_no_nt_dk = CASE WHEN du_no_nt_dk < 0 THEN 0 ELSE du_no_nt_dk END,
	--	du_co_nt_dk = CASE WHEN du_co_nt_dk < 0 THEN 0 ELSE du_co_nt_dk END
	
	--Tinh phat sinh trong ky
	SELECT 1 AS A INTO #glNkcsc
	
	
	EXEC('SELECT stt_rec, 
				ma_ct0 ,
				stt_ct_nkc ,
				ngay_ct, 
				so_ct, 
				ngay_lo, 
				so_lo, 
				ma_kh, 
				ten_kh ,
				ten_kh2 ,
				ma_td, 
				tk_du, 
				ten_tk_du ,
				ten_tk_du2, 
				ps_no, 
				ps_co, 
				ma_nt, 
				ty_gia, 
				ps_no_nt, 
				ps_co_nt, 
				dien_giai, 
				ong_ba, 
				ma_ct,
				nh_dk
				INTO #tmp
			FROM v_cotdso1 
			WHERE (ngay_ct BETWEEN '''+@StartDate+''' AND '''+@EndDate+''') AND Tk LIKE '''+@tk+'''
					AND ' + @condition +';
			Exec CopyColumnFromTable ''#tmp'', ''#glNkcsc'';')
		
	DECLARE @ps_no_tk udt_tien,@ps_co_tk udt_tien,@ps_no_nt_tk udt_tien_nt,@ps_co_nt_tk udt_tien_nt
	DECLARE @ps_no_ck udt_tien,@ps_co_ck udt_tien,@ps_no_nt_ck udt_tien_nt,@ps_co_nt_ck udt_tien_nt

	SELECT @ps_no_tk=SUM(ISNULL(ps_no,0)),
			@ps_co_tk=SUM(ISNULL(ps_co,0)),
			@ps_no_nt_tk=SUM(ISNULL(ps_no_nt,0)),
			@ps_co_nt_tk=SUM(ISNULL(ps_co_nt,0))
	FROM #glNkcsc
	
	SELECT @ps_no_ck=SUM(du_no_dk) + ISNULL(@ps_no_tk,0) - ISNULL(@ps_co_tk,0),
			@ps_co_ck=SUM(du_co_dk)+ ISNULL(@ps_co_tk,0) - ISNULL(@ps_no_tk,0),
			@ps_no_nt_ck=SUM(du_no_nt_dk) + ISNULL(@ps_no_nt_tk,0) - ISNULL(@ps_co_nt_tk,0),
			@ps_co_nt_ck=SUM(du_co_nt_dk) + ISNULL(@ps_co_nt_tk,0) - ISNULL(@ps_no_nt_tk,0)
	FROM #SD
	
	SELECT @ps_no_ck = CASE WHEN @ps_no_ck < 0 THEN 0 ELSE @ps_no_ck END,
		@ps_co_ck = CASE WHEN @ps_co_ck < 0 THEN 0 ELSE @ps_co_ck END,
		@ps_no_nt_ck = CASE WHEN @ps_no_nt_ck < 0 THEN 0 ELSE @ps_no_nt_ck END,
		@ps_co_nt_ck = CASE WHEN @ps_co_nt_ck < 0 THEN 0 ELSE @ps_co_nt_ck END
		
	update #SD
	set ps_no = isnull(@ps_no_tk, 0),
		ps_co = isnull(@ps_co_tk, 0),
		ps_no_nt = isnull(@ps_no_nt_tk, 0),
		ps_co_nt = isnull(@ps_co_nt_tk, 0),
		du_no_ck = isnull(@ps_no_ck, 0),
		du_co_ck = isnull(@ps_co_ck, 0),
		du_no_nt_ck = isnull(@ps_no_nt_ck, 0),
		du_co_nt_ck = isnull(@ps_co_nt_ck, 0),
		du_no_dk = CASE WHEN isnull(du_no_dk,0) < 0 THEN 0 ELSE isnull(du_no_dk,0) END,
		du_co_dk= CASE WHEN isnull(du_co_dk,0) < 0 THEN 0 ELSE isnull(du_co_dk,0) END,
		du_no_nt_dk = CASE WHEN isnull(du_no_nt_dk,0) < 0 THEN 0 ELSE isnull(du_no_nt_dk,0) END,
		du_co_nt_dk = CASE WHEN isnull(du_co_nt_dk,0) < 0 THEN 0 ELSE isnull(du_co_nt_dk,0) END
		
	SELECT * FROM #SD 
	SELECT ROW_NUMBER() OVER(ORDER BY Ngay_ct,Stt_ct_nkc,So_ct,nh_dk) as stt,*, so_ct as so_ct_trim 
	FROM #glNkcsc 
	order by  Ngay_ct,Stt_ct_nkc,So_ct,nh_dk
end