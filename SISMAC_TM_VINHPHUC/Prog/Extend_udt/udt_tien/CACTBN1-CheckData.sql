IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CACTBN1-CheckData' AND type = 'P')
 DROP PROCEDURE [CACTBN1-CheckData]

GO
 CREATE PROCEDURE [dbo].[CACTBN1-CheckData]
	@status char(1),
	@Stt_rec udt_para_ma_dm
AS
BEGIN 
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	CREATE TABLE #ErrorCode
	(
		code varchar(4),
		[index] int, 
		[message] NVARCHAR(255)
	)
	
	DECLARE @So_ct udt_para_ma_dm,@Ma_qs udt_para_ma_dm,@ma_gd udt_para_ma_dm
	DECLARE @ma_nx udt_para_ma_dm,@Ma_dvcs udt_para_ma_dm
	DECLARE @m_ngay_ky1 udt_ngay_ct,@ngay_ct udt_ngay_ct
	DECLARE @t_tien udt_tien,@t_quy udt_tien
	DECLARE @M_KT_CHI_TQ udt_para_ma_dm,@M_TK_TAI_QUY udt_para_ma_dm,@M_CHK_HD_VAO udt_para_ma_dm
	
	SELECT @So_ct = so_ct, @Ma_qs = ma_qs, @ma_gd = ma_gd, @ma_nx = tk, 
		@Ma_dvcs = ma_dvcs,
		@ngay_ct = ngay_ct, @t_tien = t_tien
	FROM ph56
	WHERE stt_rec = @Stt_rec
	
	SELECT @m_ngay_ky1 = value 
	FROM SYSVAR
	WHERE NAME LIKE 'M_NGAY_KY1'
	
	SELECT @M_KT_CHI_TQ = value
	FROM options
	WHERE name LIKE 'M_KT_CHI_TQ'
	
	SELECT @M_TK_TAI_QUY = value
	FROM options
	WHERE name LIKE 'M_TK_TAI_QUY'
	
	SELECT @M_CHK_HD_VAO = value
	FROM options
	WHERE name LIKE 'M_CHK_HD_VAO'
	
	--Kiểm tra so_ct trùng
	DECLARE @Result BIT
	EXEC [CheckValidSoct#2] @Ma_qs, @So_ct, @Stt_rec, @Result OUTPUT
	
	IF @Result = 1
	BEGIN 
		INSERT INTO #ErrorCode
			SELECT 'PH01',-1, '';
	END
	--Kiểm tra tài khoản chi tiết
	--mã nx
	EXEC [CheckIsTkMe#2] @ma_nx, @Result OUTPUT
	IF @Result = 1
	BEGIN
	 	INSERT INTO #ErrorCode
			SELECT 'PH02',-1, '';
	END
	--CT56
	SELECT IDENTITY(INT,1,1) AS stt,*
		INTO #ct56
	FROM ct56
	WHERE stt_rec = @Stt_rec
	ORDER BY stt_rec0
	
	INSERT INTO #ErrorCode
		SELECT 'CT01',stt -1, ''
		FROM #ct56
		WHERE tk_i IN (SELECT tk_me FROM dmtk) AND LEN(dbo.TRIM(ISNULL(tk_i,''))) <> 0
		GROUP BY stt
		ORDER BY stt DESC
		
	IF @ma_gd = 8
		INSERT INTO #ErrorCode
			SELECT 'CT02',stt -1, ''
			FROM #ct56
			WHERE tk_thue_i IN (SELECT tk_me FROM dmtk) AND LEN(dbo.TRIM(ISNULL(tk_thue_i,''))) <> 0
			GROUP BY stt
			ORDER BY stt DESC
		
	IF @ma_gd = 3
		INSERT INTO #ErrorCode
			SELECT 'CT03', a.stt - 1, ''
			FROM #ct56 a JOIN dmtk b ON a.tk_i = b.tk
			WHERE b.tk_cn = 1 AND ISNULL(a.ma_kh_i, '') = ''
			GROUP BY stt
			ORDER BY stt DESC

	--CT56gt	
	SELECT IDENTITY(INT,1,1) AS stt,*
		INTO #ct56gt
	FROM ct56gt
	WHERE stt_rec = @Stt_rec
	
	INSERT INTO #ErrorCode
		SELECT 'GT01', stt -1, ''
		FROM #ct56gt
		WHERE tk_thue_no IN (SELECT tk_me FROM dmtk) AND LEN(dbo.TRIM(ISNULL(tk_thue_no,''))) <> 0
		GROUP BY stt
		ORDER BY stt DESC
	--Kiểm tra tiền vượt quá quỹ
	IF 1 = 0 AND @M_KT_CHI_TQ <> 0
	BEGIN
		SELECT *
			INTO #tTK_TAI_QUY
		FROM dbo.Split(@M_TK_TAI_QUY,',')
		IF EXISTS( SELECT 1 FROM #tTK_TAI_QUY WHERE dbo.TRIM(@ma_nx) LIKE dbo.TRIM(items)+'%')
		BEGIN

			--SELECT tk,(ps_no*0) AS no_dk, (ps_no_nt*0) AS no_dk_nt,
			--		(ps_no*0) AS co_dk, (ps_no_nt*0) AS co_dk_nt,
			--		(ps_no*0) AS ps_no, (ps_no_nt*0) AS ps_no_nt,
			--		(ps_no*0) AS ps_co, (ps_no_nt*0) AS ps_co_nt,
			--		(ps_no*0) AS no_ck, (ps_no_nt*0) AS no_ck_nt,
			--		(ps_no*0) AS co_ck, (ps_no_nt*0) AS co_ck_nt
			--			INTO #tQuy
			--FROM v_Caso1 where 1=0	
	
			--EXEC [dbo].[Caso1] @ma_nx, @ngay_ct, @ngay_ct, @Ma_dvcs, 'INSERT INTO #tQuy(tk, no_dk, no_dk_nt, co_dk, co_dk_nt, ps_no, ps_no_nt, ps_co, ps_co_nt, no_ck, no_ck_nt, co_ck, co_ck_nt)', @Stt_rec
			--DECLARE @t_quy numeric(16, 2)

			--SELECT @t_quy = no_ck - co_ck
			--FROM #tQuy

			DECLARE @dk_tk varchar(100)
			SET @dk_tk = 'TK = ''' + dbo.TRIM(@ma_nx) + ''' AND MA_DVCS = ''' + @Ma_dvcs +''''
			
			SELECT ma_dvcs, tk, du_no00, du_co00, du_no_nt00, du_co_nt00 
			INTO #dk 
			FROM cdtk11 
			WHERE 1 = 0
			EXEC [dbo].GetSDTK 0, @ngay_ct, @dk_tk, 'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';

			INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)
				SELECT tk, ps_no, ps_co, ps_no_nt, ps_co_nt 
					FROM ct00
					WHERE ngay_ct = @Ngay_ct AND tk = @Ma_nx
						AND ma_dvcs = @Ma_dvcs
						AND stt_rec != @Stt_rec
			
			SELECT @t_quy = SUM(du_no00 - du_co00)
			FROM #dk

			
			IF @t_quy IS NULL OR @t_quy < @t_tien
				INSERT INTO #ErrorCode
					SELECT 'PH03', -1, ''
		END
	END
	
	IF @M_CHK_HD_VAO <> 0
	BEGIN
		INSERT INTO #ErrorCode
			SELECT TOP 1 'GT02', -1, (N'Hoá đơn số ['  + LTRIM(RTRIM(so_ct0)) + 
					N'], ký hiệu [' + LTRIM(RTRIM(so_seri0)) + 
					N'], ngày [' + REPLACE(CONVERT(CHAR(10), ngay_ct0, 103), '/', '-') +
					N'], MST [' + RTRIM(ma_so_thue) +
					N'] đã được tồn tại')
				FROM ct56gt
				WHERE stt_rec = @Stt_rec
					AND [dbo].[IsExistedHdVao](ngay_ct0, so_ct0, so_seri0, ma_so_thue, stt_rec) = 1
	END
	
	--Kiem tra chi am
	
	Select 0 as warning, (select udt_tk from udt) as tk Into #KqChiAm
	Exec [dbo].[CheckChiAm] @stt_rec, @Ma_dvcs, @ngay_ct, 'BN1', ' Insert Into #KqChiAm(warning, tk) '
	INSERT INTO #ErrorCode
			SELECT 'PH04',-1,''
			
	SELECT * FROM #KqChiAm
	
	----#BRW#
	--SELECT @t_quy Ton, @t_tien Tien, @M_TK_TAI_QUY Tk, @Ma_nx Ma_nx
	
	
	
	
	
	SELECT *
	FROM #ErrorCode
	
	--update lại status

		UPDATE PH56
		SET [status] = @status
		WHERE stt_rec = @Stt_rec

	DROP TABLE #ErrorCode
END



