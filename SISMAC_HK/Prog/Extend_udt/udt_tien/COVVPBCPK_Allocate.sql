IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COVVPBCPK_Allocate' AND type = 'P')
 DROP PROCEDURE [COVVPBCPK_Allocate]

GO


--exec COVVPBCPK_Allocate 1,2015,3,'VANNT001','',''
CREATE proc [dbo].[COVVPBCPK_Allocate]
(
	 @nam INT,
     @thang INT,
     @stt INT,
     @ma_dvcs udt_para_ma_dm,
     @ma_qs udt_para_ma_dm,
     @so_ct udt_para_ma_dm,
     @user_id udt_user_id
)
as
begin

	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@nam, @thang)
	SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct1) - 1
	
	DECLARE @cach_pb int
	
	SELECT @cach_pb = cach_pb
	FROM dmbtpbvv
	WHERE stt = @stt
	
	SELECT ROW_NUMBER() OVER(ORDER BY a.ma_vv_me) as stt, a.*
		INTO #header
	FROM covvpbph a 
	WHERE a.thang = @thang and a.nam = @nam and a.ma_dvcs = @ma_dvcs and a.stt_pb = @stt
	ORDER BY a.ma_vv_me

	DECLARE @stt_rec udt_stt_rec
	SELECT @stt_rec = stt_rec
	FROM #header
	IF(ISNULL(@stt_rec,'') NOT LIKE '')
	BEGIN
		DELETE FROM ct00 WHERE stt_rec like @stt_rec AND ma_dvcs = @ma_dvcs AND ngay_ct = @Ngay_ct2
		
		UPDATE covvpbph
		SET stt_rec = NULL,
			ma_qs = NULL,
			so_ct = NULL,
			ngay_ct = NULL
		FROM covvpbph a 
		WHERE a.thang = @thang and a.nam = @nam and a.ma_dvcs = @ma_dvcs and a.stt_pb = @stt
	END
	
	SELECT ROW_NUMBER() OVER(PARTITION BY a.ma_vv_me, a.tk_co ORDER BY a.ma_vv) as stt, a.*
		INTO #ct
	FROM covvpbct a 
	WHERE a.thang = @thang and a.nam = @nam and a.ma_dvcs = @ma_dvcs and a.stt_pb = @stt
	ORDER BY a.ma_vv_me, a.ma_vv

	UPDATE #ct
	SET tien_pb = 0
	
	DECLARE @i INT, @count INT,@ilastct INT
	DECLARE @tk udt_tk, @ma_vv_me udt_ma_vv, @ps udt_tien
	DECLARE @Round INT
	
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	
	SELECT @i = 1,
		@count = count(1)
	FROM #header
	
	DECLARE @mau udt_tien,@tien_cl udt_tien
	
	WHILE @i <= @count
	BEGIN

		SELECT @tk = tk_co,
			@ma_vv_me = ma_vv_me,
			@ps = tien_ps			
		FROM #header
		where stt = @i

		IF(SELECT COUNT(1) FROM #ct) > 0
		BEGIN
			IF @cach_pb = 1
			BEGIN
				SELECT @mau = SUM([he_so])
				FROM #ct 
				WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk
				
				UPDATE #ct
				SET [tien_pb] = ROUND(@ps * [he_so] / @mau,@Round)
				WHERE @mau !=0 AND [ma_vv_me] = @ma_vv_me and tk_co = @tk
				
				SELECT @ilastct = MAX(stt)
				FROM #ct
				WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk
					AND ISNULL(he_so,0) != 0
			END
			IF @cach_pb = 2
			BEGIN
				SELECT @mau = SUM([tien_ps])
				FROM #ct 
				WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk
				
				UPDATE #ct
				SET [tien_pb] = ROUND(@ps * [tien_ps] / @mau,@Round)
				WHERE @mau !=0 AND [ma_vv_me] = @ma_vv_me and tk_co = @tk
				
				SELECT @ilastct = MAX(stt)
				FROM #ct
				WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk
					AND ISNULL(tien_ps,0) != 0
			END
			IF @cach_pb = 3
			BEGIN
				SELECT @mau = SUM(tien_dt)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
				
				UPDATE #ct
				SET [tien_pb] = ROUND(@ps * dmvv.tien_dt / @mau,@Round)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE @mau !=0 AND #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
				
				SELECT @ilastct = MAX(stt)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
					AND ISNULL(dmvv.tien_dt,0) != 0
			END
			IF @cach_pb = 4
			BEGIN
				SELECT @mau = SUM(tien0)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
				
				UPDATE #ct
				SET [tien_pb] = ROUND(@ps * dmvv.tien0 / @mau,@Round)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE @mau !=0 AND #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
				
				SELECT @ilastct = MAX(stt)
				FROM #ct INNER JOIN dmvv ON #ct.ma_vv = dmvv.ma_vv
				WHERE #ct.[ma_vv_me] = @ma_vv_me and #ct.tk_co = @tk
					AND ISNULL(dmvv.tien,0) != 0
			END
		END
		
		--can bang tien
		SELECT @tien_cl = @ps - SUM(tien_pb)
		FROM #ct
		WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk
		IF (@tien_cl !=0)
		BEGIN
			UPDATE #ct
			SET tien_pb = tien_pb + @tien_cl
			WHERE [ma_vv_me] = @ma_vv_me and tk_co = @tk AND
				stt = @ilastct
		END
		SET @i = @i + 1
	END
	select * from #ct
	UPDATE covvpbct
	SET [tien_pb] = #ct.[tien_pb]
	FROM covvpbct INNER JOIN #ct ON covvpbct.[ma_vv] = #ct.ma_vv 
	WHERE covvpbct.thang = @thang and covvpbct.nam = @nam
	AND covvpbct.[ma_dvcs] = @ma_dvcs AND covvpbct.[stt_pb] = @stt AND covvpbct.[ma_vv_me] = #ct.ma_vv_me AND covvpbct.tk_co = #ct.tk_co
end

