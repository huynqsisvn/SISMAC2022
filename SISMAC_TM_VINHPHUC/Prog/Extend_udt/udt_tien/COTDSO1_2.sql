IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COTDSO1_2' AND type = 'P')
 DROP PROCEDURE [COTDSO1_2]

GO

--EXEC [COTDSO1_2] '20130101','20130131','TDPHUCTEST%','331121%','ma_dvcs like ''FIX'''
CREATE PROCEDURE [dbo].[COTDSO1_2]
	@StartDate as CHAR(8),
	@EndDate as CHAR(8),
	@ma_td udt_ma_td,
	@tk udt_tk,
	@condition varchar(8000)
AS
begin
	declare @key0 varchar(8000)
	SET @key0 = @condition + ' AND Tk LIKE '''+@tk+''' AND ma_td LIKE '''+@ma_td+''''
	
	SELECT ma_kh, ma_td2, tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #dk 
	FROM cdtd211 
	WHERE 1 = 0

	EXEC [dbo].[GetSDtd2] 0, @StartDate, @key0, 'INSERT INTO #dk(ma_kh, ma_td2, tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

	select SUM(ISNULL(du_no00 - du_co00,0)) as du_no_dk, SUM(ISNULL(du_co00 - du_no00,0)) as du_co_dk,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as du_no_nt_dk, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as du_co_nt_dk,
			SUM(ISNULL(du_no00 - du_co00,0)) as ps_no, SUM(ISNULL(du_co00 - du_no00,0)) as ps_co,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as ps_no_nt, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as ps_co_nt,
			SUM(ISNULL(du_no00 - du_co00,0)) as du_no_ck, SUM(ISNULL(du_co00 - du_no00,0)) as du_co_ck,
			SUM(ISNULL(du_no_nt00 - du_co_nt00,0)) as du_no_nt_ck, SUM(ISNULL(du_co_nt00 - du_no_nt00,0)) as du_co_nt_ck
			INTO #SD
	from #dk
	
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
				ma_td2, 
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
				ma_ct 
				INTO #tmp
			FROM v_cotdso1 
			WHERE (ngay_ct BETWEEN '''+@StartDate+''' AND '''+@EndDate+''') AND Tk LIKE '''+@tk+'''
					AND ma_td2 LIKE '''+@ma_td+''' AND ' + @condition +';
			Exec CopyColumnFromTable ''#tmp'', ''#glNkcsc'';')
			
	DECLARE @ps_no_tk udt_tien,@ps_co_tk udt_tien,@ps_no_nt_tk udt_tien_nt,@ps_co_nt_tk udt_tien_nt
	DECLARE @ps_no_ck udt_tien,@ps_co_ck udt_tien,@ps_no_nt_ck udt_tien_nt,@ps_co_nt_ck udt_tien_nt

	SELECT @ps_no_tk=SUM(ISNULL(ps_no,0)),
			@ps_co_tk=SUM(ISNULL(ps_co,0)),
			@ps_no_nt_tk=SUM(ISNULL(ps_no_nt,0)),
			@ps_co_nt_tk=SUM(ISNULL(ps_co_nt,0))
	FROM #glNkcsc
	
	SELECT @ps_no_ck=SUM(ISNULL(du_no_dk,0)) + @ps_no_tk - @ps_co_tk,
			@ps_co_ck=SUM(ISNULL(du_co_dk,0))+ @ps_co_tk - @ps_no_tk,
			@ps_no_nt_ck=SUM(ISNULL(du_no_nt_dk,0)) + @ps_no_nt_tk - @ps_co_nt_tk,
			@ps_co_nt_ck=SUM(ISNULL(du_co_nt_dk,0)) + @ps_co_nt_tk - @ps_no_nt_tk
	FROM #SD

	SELECT @ps_no_ck = CASE WHEN @ps_no_ck < 0 THEN 0 ELSE @ps_no_ck END,
		@ps_co_ck = CASE WHEN @ps_co_ck < 0 THEN 0 ELSE @ps_co_ck END,
		@ps_no_nt_ck = CASE WHEN @ps_no_nt_ck < 0 THEN 0 ELSE @ps_no_nt_ck END,
		@ps_co_nt_ck = CASE WHEN @ps_co_nt_ck < 0 THEN 0 ELSE @ps_co_nt_ck END
		
	update #SD
	set ps_no = isnull(@ps_no_tk, 0 ),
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
	SELECT * FROM #glNkcsc order by ngay_ct, stt_ct_nkc, so_ct
end