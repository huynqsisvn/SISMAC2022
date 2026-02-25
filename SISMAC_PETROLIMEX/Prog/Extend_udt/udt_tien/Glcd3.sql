IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glcd3' AND type = 'P')
 DROP PROCEDURE [Glcd3]

GO




 CREATE PROCEDURE [dbo].[Glcd3]
	@Kieu_bc char(1),
	@Ky_bc int,  
	@Ngay_ct00 udt_ngay_ct,
	@Advance AS VARCHAR(8000) = '' -- Điều kiện lọc danh mục khách hàng
AS
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT IDENTITY(INT,1,1) as stt, (SELECT udt_ten_dien_giai FROM udt) as ky,
		(select udt_ngay_ct from udt) as ngay1,
		(select udt_ngay_ct from udt) as ngay2,
		ps_no, ps_no_nt, ps_co, ps_co_nt,ma_kh,ma_ct,ngay_ct,so_ct,dien_giai,tk,tk_du,ma_vv,ngay_lct,ma_qs,ma_dvcs
	INTO #tDetail
	FROM ct00
	WHERE 1=0
	
	DECLARE @cmd nvarchar(max)
	declare @d1 udt_ngay_ct,@d2 udt_ngay_ct
	declare @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	declare @i int
	
	set @i = 1
    set @d1 = @Ngay_ct00	

	while  @i<= @Ky_bc		
	begin
		IF @Kieu_bc = '1' --Ngay
		  begin
			set @d2 =DateAdd(dd, 1, @d1)
		  end	
		else if @Kieu_bc = '2' -- Tuan
		  begin
			set @d2 = DateAdd(dd, 7, @d1)
		  end		
		else if @Kieu_bc = '3' -- Thang
		  begin
			set @d2 = DateAdd(mm, 1, @d1)		 	 
		  end	
		else if @Kieu_bc = '4' -- Quy
		  begin	
			set @d2 =  DateAdd(mm, 3, @d1)    
		  end	
		else if @Kieu_bc = '5' -- Nua nam
		  begin
			set @d2 =  DateAdd(mm, 6, @d1)  
		  end	
	  else if @Kieu_bc = '6' -- nam
		  begin
			set @d2 =  DateAdd(mm, 12, @d1)  
		  end	
	    --SET @Ngay_ct2  =  @d2
 	    
 	    SET @Ngay_ct1 = @d1
		SET @Ngay_ct2 = DateAdd(dd, -1, @d2)                
        SET @d1 = @d2 
        
		SET @Cmd = 'SELECT '''+CONVERT(CHAR(10), @Ngay_ct1, 103)+''' + '' -> '' + '''+CONVERT(CHAR(10), @Ngay_ct2, 103)+''','+
			''''+CONVERT(VARCHAR(10), @Ngay_ct1, 112) + ''',''' + CONVERT(VARCHAR(10), @Ngay_ct2, 112) + ''',' +
			'SUM(ps_no), SUM(ps_no_nt), SUM(ps_co), SUM(ps_co_nt), MAX(ISNULL(ma_kh,'''')) as ma_kh, MAX(ISNULL(ma_ct,'''')) as ma_ct 
			,MAX(ISNULL(ngay_ct,'''')) as ngay_ct ,MAX(ISNULL(so_ct,'''')) as so_ct ,MAX(ISNULL(dien_giai,'''')) as dien_giai ,MAX(ISNULL(tk,'''')) as tk
			,MAX(ISNULL(tk_du,'''')) as tk_du,MAX(ISNULL(ma_vv,'''')) as ma_vv,MAX(ISNULL(ngay_lct,'''')) as ngay_lct,MAX(ISNULL(ma_qs,'''')) as ma_qs
			,MAX(ISNULL(ma_dvcs,'''')) as ma_dvcs
			' +
			' FROM ct00' + char(13) +
			' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
				' AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''
				
		IF @Advance != '' AND @Advance != '1=1'
			SET @Cmd = @Cmd + ' AND ' + @Advance
			print @Cmd
		INSERT INTO #tDetail(ky,ngay1,ngay2,ps_no,ps_no_nt,ps_co,ps_co_nt,ma_kh,ma_ct,ngay_ct,so_ct,dien_giai,tk,tk_du,ma_vv,ngay_lct,ma_qs,ma_dvcs) EXEC sp_ExecuteSql @Cmd
		
		set @i = @i + 1;
	END
	--select * from #tDetail
	--Lấy cấu trúc của cdtk11
	SELECT tk, du_no00, du_co00, du_no_nt00, du_co_nt00
		INTO #dk 
		FROM cdtk11 
		WHERE 1 = 0
		
	EXEC [dbo].GetSDTk 0, @Ngay_ct00, @Advance, 'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	

	SELECT stt,ky,ngay1,ngay2,(select udt_tien from udt) as du_dk, (select udt_tien_nt from udt) as du_dk_nt,
			ps_no, ps_no_nt,
			ps_co, ps_co_nt,
			(select udt_tien from udt) as du_ck, (select udt_tien_nt from udt) as du_ck_nt
	INTO #Glcd3
	FROM #tDetail
	WHERE NOT (ps_no = 0 and ps_no_nt = 0 and ps_co = 0 and ps_co_nt = 0)
	ORDER BY stt

	DECLARE @Du_ck udt_tien, @Du_ck_nt udt_tien_nt
	SELECT @Du_ck = SUM(du_no00 - du_co00), @Du_ck_nt = SUM(du_no_nt00 - du_co_nt00)
		FROM #dk
	SET @Du_ck = ISNULL(@Du_ck, 0)
	SET @Du_ck_nt = ISNULL(@Du_ck_nt, 0)

	UPDATE #Glcd3
		SET @Du_ck = du_ck = @Du_ck + ps_no - ps_co,
		@Du_ck_nt = du_ck_nt = @Du_ck_nt + ps_no_nt - ps_co_nt,
		du_dk = @Du_ck - ps_no + ps_co, 
		du_dk_nt = @Du_ck_nt - ps_no_nt + ps_co_nt
	
	--- Select số liệu
	alter table #Glcd3 drop column stt
	SELECT row_number() over (order by ngay1) as stt,* into #tmp FROM #Glcd3
	select * from #tmp
	ORDER BY stt

	------ Dữ liệu F5 - Chi tiết
	SELECT #tDetail.*, dmct.ma_ct_in AS ma_ct0, dmkh.ten_kh, dmkh.ten_kh2
	FROM #tDetail LEFT JOIN  dmct ON #tdetail.ma_ct = dmct.ma_ct
		LEFT JOIN dmkh ON #tDetail.ma_kh = dmkh.ma_kh	
	ORDER BY ngay_ct,so_ct
	
END
