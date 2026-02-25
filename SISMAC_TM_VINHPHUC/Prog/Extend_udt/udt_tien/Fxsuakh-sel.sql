IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Fxsuakh-sel' AND type = 'P')
 DROP PROCEDURE [Fxsuakh-sel]

GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
--exec [fasuakh-sel] 2013,1,' ma_dvcs like ''THANH01%'''
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[Fxsuakh-sel]
	 @Nam udt_nam,
	@Ky1 int,
	@Ky2 int,
	@Advance NVARCHAR(4000) = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SELECT ma_dvcs, ma_cc_me,ma_cc, sua_kh, ky, nam, ma_bpcc, ma_bpht,ma_px, 
		tk_cp, 
		nguyen_gia, gt_cl as gt_cl0, gt_kh_ky0, 
		gt_kh_ky, 
		gt_cl,
		dien_giai,
		date,
		time,
		user_id,
		date0,
		time0,
		user_id0
	INTO #Fxsuakh
	FROM ctkhcc
	WHERE 1 = 0

	DECLARE @Cmd NVARCHAR(4000)
	
	SET @Cmd = 'INSERT INTO #Fxsuakh' + CHAR(13) +
		'select ma_dvcs, ma_cc_me,ma_cc, sua_kh, ky, nam, ma_bpcc, ma_bpht,ma_px,  
		tk_cp, 
		nguyen_gia, nguyen_gia -(Gt_da_kh + gt_kh_ky0), gt_kh_ky0, 
		CASE WHEN sua_kh = 0 THEN 0 ELSE gt_kh_ky END, 
		CASE WHEN sua_kh = 0 THEN 0 ELSE nguyen_gia -(Gt_da_kh + gt_kh_ky) END,
		dien_giai,
		date,
		time,
		user_id,
		date0,
		time0,
		user_id0 ' + CHAR(13) +
			'FROM ctkhcc' + CHAR(13) +
			'WHERE nam = ' + LTRIM(STR(@Nam)) + ' AND ky BETWEEN ' + LTRIM(STR(@Ky1)) +' AND ' + LTRIM(STR(@Ky2))+ CHAR(13)
	
	IF @Advance != '' AND @Advance != '1=0'
		SET @Cmd = @Cmd +  @Advance
	
	PRINT @Cmd
	EXECUTE (@Cmd)

	SELECT a.*, 
			(select udt_tien FROM udt) as  gt_cl2,
			CAST(0 as bit) as tag,
			ROW_NUMBER() OVER(PARTITION BY a.ky ORDER BY a.ma_cc) as stt,
			b.ten_cc ,b.ten_cc2, b.ngay_kh0,
			b.tk_cp,
			b.ma_bpht,
			b.ma_px,
			b.ma_phi,
			b.ma_vv,
			b.nh_cc1,
			b.nh_cc2,
			b.nh_cc3,
			b.ma_dvcs,
			a.date0,
			a.time0,
			a.date,
			a.time,
			d.user_name as user_name0,
			e.user_name,
			b.loai_cc
	FROM #Fxsuakh a LEFT JOIN dmcc b ON a.ma_cc_me = b.ma_cc_me
		join userinfo d ON a.user_id0 = d.user_id
		join userinfo e ON a.user_id = e.user_id
	--SELECT CAST(0 as bit) as tag, s.ma_dvcs, s.so_the_ts, d.ten_ts ,d.ten_ts2, 
	--		SUM(s.nguyen_gia) nguyen_gia, 
	--		SUM(s.gt_da_kh) gt_da_kh, 
	--		SUM(s.gt_kh_ky) gt_kh_ky, 
	--		SUM(s.gt_cl) gt_cl, 
	--		MAX(s.sua_kh) sua_kh
	--	from #Fasuakh s LEFT JOIN dmts d ON s.so_the_ts = d.so_the_ts
	--	GROUP BY s.ma_dvcs, s.so_the_ts, d.ten_ts,d.ten_ts2
	--	having SUM(s.nguyen_gia) > SUM(s.gt_da_kh)
	
END

