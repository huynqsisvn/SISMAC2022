IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INTH1N' AND type = 'P')
 DROP PROCEDURE [INTH1N]

GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
--exec [INTH1N] '20130101','20140131','1=1'
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[INTH1N]
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @cmd nvarchar(max)
	SELECT ma_vt, ten_vt, ten_vt2, ten_vt AS ten_vttmp, ten_vt2 AS ten_vttmp2,
		dvt, sl_nhap AS so_luong,
		gia, gia_nt, 
		tien_nhap AS tien, tien_nt_n AS tien_nt, nh_vt1, nh_vt2, nh_vt3, tk_vt
	INTO #INTH1N
	FROM v_INTH1N WHERE 1=0
	
	--EXEC SetColumnDefaultValue '#INTH1N', ''
	
	SET @cmd = 'INSERT INTO #INTH1N
		SELECT ma_vt, ten_vt, ten_vt2,
			ten_vt AS ten_vttmp, ten_vt2 AS ten_vttmp2,
			MAX(dvt) AS dvt, SUM(sl_nhap) AS so_luong, 
			0 AS gia, 0 AS gia_nt,
			SUM(tien_nhap) AS tien, SUM(tien_nt_n) AS tien_nt, MAX(nh_vt1), MAX(nh_vt2), MAX(nh_vt3), MAX(tk_vt)
		FROM v_INTH1N
		WHERE ngay_ct >= '''+ @ngay_ct1 + ''' 
			AND ngay_ct <= ''' + @ngay_ct2 + ''' 
			AND ' + @advance + '
		GROUP BY ma_vt, ten_vt, ten_vt2'
	PRINT @cmd
	EXEC sp_executesql @cmd
	
	UPDATE #INTH1N
	SET gia = (CASE so_luong WHEN 0 THEN 0 ELSE tien/so_luong END),
		gia_nt = (CASE so_luong WHEN 0 THEN 0 ELSE tien_nt/so_luong END)
	
	DECLARE @t_sl udt_so_luong, 
			@t_tien udt_tien, @t_tien_nt udt_tien, 
			@t_gia udt_gia, @t_gia_nt udt_gia_nt
	
	SELECT @t_sl = SUM(so_luong), 
		   @t_tien = SUM(tien), @t_tien_nt = SUM(tien_nt)
	FROM #INTH1N
	SET @t_gia = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien/@t_sl END
	SET @t_gia_nt = CASE @t_sl WHEN 0 THEN 0 ELSE @t_tien_nt/@t_sl END
		
	-- table tong cong
	SELECT @t_sl AS t_sl, 
		   @t_gia AS t_gia, @t_gia_nt AS t_gia_nt, 
		   @t_tien AS t_tien, @t_tien_nt AS t_tien_nt
		   
	--table chi tiet	   
	SELECT Row_number() OVER (ORDER BY  ma_vt) as stt, * FROM #INTH1N
	ORDER BY ma_vt
END
