IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COVVPBCPK_Cal' AND type = 'P')
 DROP PROCEDURE [COVVPBCPK_Cal]

GO


--exec COVVPBCPK_Cal 1,2015,3,'VANNT001','',''
CREATE proc [dbo].[COVVPBCPK_Cal]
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
	DECLARE @tk_pb udt_para_ma_dm, @tk_no udt_para_ma_dm,
			@cach_pb int,
			@ds_tk_no udt_tk_list, @ds_tk_co udt_tk_list
	
	
	SELECT @tk_pb = rtrim(tk_pb),
		@tk_no = rtrim(tk_no),
		@cach_pb = cach_pb,
		@ds_tk_no = ds_tk_no,
		@ds_tk_co = ds_tk_co
	FROM dmbtpbvv
	WHERE stt = @stt
		
	
	DECLARE @Ngay_ct1 udt_ngay_ct, @Ngay_ct2 udt_ngay_ct
	SET @Ngay_ct1 = dbo.GetStartDateOfPeriod(@nam, @thang)
	SET @Ngay_ct2 = DATEADD(MONTH, 1, @Ngay_ct1) - 1
	
	SELECT tk, ps_no as ps, ISNULL(ma_vv,'') as ma_vv
		INTO #thPs
	FROM ct00
	WHERE tk LIKE @tk_pb + '%'
		AND ps_no != 0
		AND ma_dvcs = @ma_dvcs
		AND (ngay_ct Between @Ngay_ct1 AND @Ngay_ct2)
	UNION ALL
	SELECT tk, - ps_co, ISNULL(ma_vv,'')
	FROM ct00
	WHERE tk LIKE @tk_pb + '%'
		AND tk_du NOT LIKE @tk_no
		AND ps_co != 0
		AND ma_dvcs = @ma_dvcs
		AND (ngay_ct Between @Ngay_ct1 AND @Ngay_ct2)
		
		
	SELECT IDENTITY(INT,1,1) id, tk, SUM(ps) ps, ma_vv as ma_vv_me
		INTO #header
	FROM #thPs
	GROUP BY tk,ma_vv
	HAVING SUM(ps) != 0

	
	DECLARE @stt_rec udt_stt_rec
	SELECT @stt_rec = stt_rec
	FROM [covvpbph]
	WHERE thang = @thang and nam = @nam
	AND [ma_dvcs] = @ma_dvcs AND [stt_pb] = @stt
	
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
	
	DELETE [covvpbph] WHERE NOT EXISTS (SELECT 1 FROM #header WHERE [covvpbph].[ma_vv_me] = #header.ma_vv_me
									AND [covvpbph].tk_co = #header.tk)
	AND thang = @thang and nam = @nam AND [ma_dvcs] = @ma_dvcs
	AND [stt_pb] = @stt
	
	UPDATE [covvpbph]
	SET [tien_ps] = #header.ps,
		[date] = Getdate(),
		[time] = convert(varchar, getdate(), 108),
		[user_id] =@user_id
	FROM [covvpbph] INNER JOIN #header ON [covvpbph].[ma_vv_me] = #header.ma_vv_me
	WHERE thang = @thang and nam = @nam
	AND [ma_dvcs] = @ma_dvcs AND [stt_pb] = @stt AND [covvpbph].tk_co = #header.tk

	
	INSERT INTO covvpbph(thang,nam,stt_pb,ma_vv_me,tien_ps,tk_co
           ,ngay_ct,ma_qs,so_ct,stt_rec,ma_dvcs
           ,date,time,user_id,date0,time0,user_id0)
    SELECT @thang,@nam,@stt,ma_vv_me,ps,tk
           ,NULL,NULL,NULL,NULL,@ma_dvcs
           ,Getdate(),convert(varchar, getdate(), 108),@user_id
           ,Getdate(),convert(varchar, getdate(), 108),@user_id
	FROM #header
	WHERE  NOT EXISTS (SELECT 1 FROM covvpbph WHERE thang = @thang and nam = @nam
	AND ma_dvcs = @ma_dvcs AND stt_pb = @stt AND covvpbph.ma_vv_me = #header.ma_vv_me AND covvpbph.tk_co = #header.tk)
	
	DECLARE @i INT, @count INT
	DECLARE @tk udt_tk, @ma_vv_me udt_ma_vv, @ps udt_tien, @loai_vv numeric(1,0)
	
	SELECT @i = 1,
		@count = count(1)
	FROM #header
	
	
	--tạo table detail
	SELECT * 
		INTO #ct
	FROM covvpbct
	WHERE nam = @nam AND
			thang = @thang AND
			stt_pb = @stt AND
			ma_dvcs = @ma_dvcs
			AND EXISTS(SELECT 1 FROM #header WHERE #header.ma_vv_me = covvpbct.ma_vv_me AND #header.tk = covvpbct.tk_co)
			
	SELECT ma_vv
			INTO #listVV
		FROM dmvv
		WHERE 1 = 0
		
	
	SELECT ps_no,ma_vv
		INTO #dsps
	FROM ct00
	WHERE 1 = 0
	
	IF @cach_pb = 2
	BEGIN
		INSERT INTO #dsps(ps_no,ma_vv)
			SELECT SUM(ISNULL(ps_no,0)),ma_vv
			FROM ct00
			WHERE dbo.[InList](tk,@ds_tk_no,',') = 1 
			AND (@ds_tk_co LIKE '' OR dbo.[InList](tk_du,@ds_tk_co,',') = 1)
			AND ISNULL(ma_vv,'') NOT LIKE ''
			AND (ngay_ct Between @Ngay_ct1 AND @Ngay_ct2)
			AND ma_dvcs = @ma_dvcs
			GROUP BY ma_vv
		UPDATE #ct
		SET [he_so] = 0
	END
	IF @cach_pb = 1
	BEGIN
		UPDATE #ct
		SET [tien_ps] = 0
	END
	
	IF @cach_pb = 3 OR @cach_pb = 4
	BEGIN
		UPDATE #ct
		SET [tien_ps] = 0, [he_so] = 0
	END
	
	WHILE @i <= @count
	BEGIN
		SELECT @tk = tk,
			@ma_vv_me = ma_vv_me,
			@ps = ps			
		FROM #header
		where id = @i

		
		SELECT @loai_vv = loai_vv
		FROM dmvv
		where ma_vv = @ma_vv_me
		
		SELECT @loai_vv = ISNULL(@loai_vv,2)
		

		 DELETE FROM #listVV
		--lay ds ma_vv_con
		if(@loai_vv = 1)
			INSERT INTO #listVV(ma_vv)
			SELECT ma_vv
			FROM dbo.[GetChildrenProjectsOf](@ma_vv_me) a
			WHERE NOT EXISTS(SELECT 1 FROM dmvv WHERE dmvv.ma_vv_me = a.ma_vv)
		else
			INSERT INTO #listVV(ma_vv)
			SELECT ma_vv
			FROM dmvvvv a
			WHERE ma_vv_gt = @ma_vv_me AND 
			(ngay_hl1 <= @Ngay_ct2) AND
			(ngay_hl2 >= @Ngay_ct2 OR ngay_hl2 IS NULL)


		DELETE #ct WHERE NOT EXISTS (SELECT 1 FROM #listVV WHERE #ct.ma_vv = #listVV.ma_vv)
		AND ma_vv_me = @ma_vv_me and tk_co = @tk
		
		IF(SELECT COUNT(1) FROM #listVV) > 0
		BEGIN

			IF @cach_pb = 1
			BEGIN
				 
				INSERT INTO #ct([thang]
				   ,[nam]
				   ,[stt_pb]
				   ,[ma_vv_me]
				   ,[tk_co]
				   ,[ma_dvcs]
				   ,[ma_vv]
				   ,[tien_pb]
				   ,[he_so]
				   ,[tien_ps])
				 SELECT @thang,
					@nam,
					@stt,
					@ma_vv_me,
					@tk,
					@ma_dvcs,
					a.ma_vv,
					0,
					0,
					0
				FROM #listVV a
				WHERE NOT EXISTS (SELECT 1 FROM #ct WHERE #ct.ma_vv_me = @ma_vv_me and #ct.ma_vv = a.ma_vv and #ct.tk_co = @tk)
			END
			
			IF @cach_pb = 2
			BEGIN
				INSERT INTO #ct([thang]
				   ,[nam]
				   ,[stt_pb]
				   ,[ma_vv_me]
				   ,[tk_co]
				   ,[ma_dvcs]
				   ,[ma_vv]
				   ,[tien_pb]
				   ,[he_so]
				   ,[tien_ps])
				 SELECT @thang,
					@nam,
					@stt,
					@ma_vv_me,
					@tk,
					@ma_dvcs,
					a.ma_vv,
					0,
					0,
					0
				FROM #listVV a
				WHERE NOT EXISTS (SELECT 1 FROM #ct WHERE #ct.ma_vv_me = @ma_vv_me and #ct.ma_vv = a.ma_vv and #ct.tk_co = @tk)

				
				UPDATE #ct
				SET [tien_ps] = CASE WHEN b.ps_no IS NULL THEN 0 ELSE b.ps_no END
				FROM  #ct a LEFT JOIN #dsps b ON a.ma_vv = b.ma_vv 
				WHERE a.tk_co = @tk and a.ma_vv_me = @ma_vv_me
			END

			IF @cach_pb = 3
			BEGIN
				INSERT INTO #ct([thang]
				   ,[nam]
				   ,[stt_pb]
				   ,[ma_vv_me]
				   ,[tk_co]
				   ,[ma_dvcs]
				   ,[ma_vv]
				   ,[tien_pb]
				   ,[he_so]
				   ,[tien_ps])
				 SELECT @thang,
					@nam,
					@stt,
					@ma_vv_me,
					@tk,
					@ma_dvcs,
					a.ma_vv,
					0,
					0,
					0
				FROM #listVV a --LEFT JOIN #dsps b ON a.ma_vv = b.ma_vv
				WHERE NOT EXISTS (SELECT 1 FROM #ct WHERE #ct.ma_vv_me = @ma_vv_me and #ct.ma_vv = a.ma_vv and #ct.tk_co = @tk)
			END
			
			IF @cach_pb = 4
			BEGIN
				INSERT INTO #ct([thang]
				   ,[nam]
				   ,[stt_pb]
				   ,[ma_vv_me]
				   ,[tk_co]
				   ,[ma_dvcs]
				   ,[ma_vv]
				   ,[tien_pb]
				   ,[he_so]
				   ,[tien_ps])
				 SELECT @thang,
					@nam,
					@stt,
					@ma_vv_me,
					@tk,
					@ma_dvcs,
					a.ma_vv,
					0,
					0,
					0
				FROM #listVV a --LEFT JOIN #dsps b ON a.ma_vv = b.ma_vv
				WHERE NOT EXISTS (SELECT 1 FROM #ct WHERE #ct.ma_vv_me = @ma_vv_me and #ct.ma_vv = a.ma_vv and #ct.tk_co = @tk)
			END
		END
		SET @i = @i + 1;
	END

	DELETE covvpbct 
	WHERE NOT EXISTS (SELECT 1 FROM #ct WHERE #ct.ma_vv = covvpbct.ma_vv AND #ct.ma_vv_me = covvpbct.ma_vv_me AND #ct.tk_co = covvpbct.tk_co)
	AND nam = @nam AND
			thang = @thang AND
			stt_pb = @stt AND
			ma_dvcs = @ma_dvcs 
		
	UPDATE covvpbct
	SET [he_so] = #ct.[he_so],
		[tien_ps] = #ct.[tien_ps]
	FROM covvpbct INNER JOIN #ct ON covvpbct.[ma_vv] = #ct.ma_vv 
	WHERE covvpbct.thang = @thang and covvpbct.nam = @nam
	AND covvpbct.[ma_dvcs] = @ma_dvcs AND covvpbct.[stt_pb] = @stt AND covvpbct.[ma_vv_me] = #ct.ma_vv_me AND covvpbct.tk_co = #ct.tk_co

	INSERT INTO [dbo].[covvpbct]
           ([thang]
           ,[nam]
           ,[stt_pb]
           ,[ma_vv_me]
           ,[tk_co]
           ,[ma_dvcs]
           ,[ma_vv]
           ,[tien_pb]
           ,[he_so]
           ,[tien_ps])
    SELECT [thang]
           ,[nam]
           ,[stt_pb]
           ,[ma_vv_me]
           ,[tk_co]
           ,[ma_dvcs]
           ,[ma_vv]
           ,[tien_pb]
           ,[he_so]
           ,[tien_ps]
     FROM #ct
     WHERE  NOT EXISTS (SELECT 1 FROM [covvpbct] WHERE covvpbct.thang = @thang and covvpbct.nam = @nam
	AND covvpbct.[ma_dvcs] = @ma_dvcs AND covvpbct.[stt_pb] = @stt AND [covvpbct].[ma_vv_me] = #ct.ma_vv_me AND [covvpbct].tk_co = #ct.tk_co
	AND [covvpbct].[ma_vv] = #ct.ma_vv)
end


