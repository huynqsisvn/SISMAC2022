IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'INTH1N_Detail' AND type = 'P')
 DROP PROCEDURE [INTH1N_Detail]

GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[INTH1N_Detail]
	@ngay_ct1 char(8),
	@ngay_ct2 char(8),
	@advance nvarchar(max)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	Declare @M_ROUND_GIA as int, @M_ROUND_GIA_NT as int
	
	Select Top 1 @M_ROUND_GIA = value From sysvar Where name = 'M_ROUND_GIA'
	Select Top 1 @M_ROUND_GIA_NT = value From sysvar Where name = 'M_ROUND_GIA_NT'
	
	DECLARE @cmd nvarchar(max)
	SELECT  ngay_ct, ma_ct_in, so_ct, ma_kh, ten_kh, ten_kh2,
			sl_nhap AS so_luong,
			gia, gia_nt, 
			tien_nhap AS tien, tien_nt_n AS tien_nt,
			ma_nt, ty_gia, ma_nx, ma_kho, ma_vv, dien_giai, ma_ct, stt_rec,tk_vt_ht,ma_gd,ngay_lct,ma_qs,ma_dvcs,ten_act,ten_act2
	INTO #INTH1N
	FROM v_INTH1N WHERE 1=0

	SET @cmd = 'INSERT INTO #INTH1N
		SELECT  ngay_ct, ma_ct_in, so_ct, ma_kh, ten_kh, ten_kh2,
				sl_nhap AS so_luong, 
				gia, gia_nt,
				tien_nhap AS tien, tien_nt_n AS tien_nt,
				ma_nt, ty_gia, ma_nx, ma_kho, ma_vv, dien_giai, ma_ct, stt_rec,tk_vt_ht,ma_gd,ngay_lct,ma_qs,ma_dvcs,ten_act,ten_act2
		FROM v_INTH1N
		WHERE nxt = 1 AND ngay_ct >= '''+ @ngay_ct1 + ''' 
			AND ngay_ct <= ''' + @ngay_ct2 + ''' 
			AND ' + @advance 
	PRINT @cmd
	EXEC sp_executesql @cmd
	
	UPDATE #INTH1N
	SET gia = ROUND(tien/so_luong,@M_ROUND_GIA) ,
		gia_nt = ROUND(tien_nt/so_luong, @M_ROUND_GIA_NT) 
	WHERE ISNULL(so_luong,0) != 0
	
	DECLARE @t_sl udt_so_luong, 
			@t_tien udt_tien, @t_tien_nt udt_tien_nt, 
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
	SELECT ROW_NUMBER() OVER(PARTITION BY stt_rec ORDER BY ngay_ct,so_ct) as rn, * 
			INTO #tmp
		FROM #INTH1N 
		
		SELECT ROW_NUMBER() OVER(ORDER BY ngay_ct,so_ct) as stt, *
			INTO #result
		FROM #tmp
		WHERE rn = 1
		
		SELECT NULL as stt, *
			INTO #tmp2
		FROM #tmp
		WHERE rn != 1
		
		INSERT INTO #result
			SELECT * FROM #tmp2
			
		select * from #result
		ORDER BY ngay_ct,so_ct, rn
END
