

/****** Object:  Table [dbo].[tc_phieuthu]    Script Date: 11/18/2025 3:16:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[tc_phieuthu](
	[TenKN] [dbo].[udt_ghi_chu_td] NULL,
	[TenLoai] [dbo].[udt_ghi_chu_td] NULL,
	[SoPT] [dbo].[udt_so_ct] NULL,
	[NgayThu] [smalldatetime] NULL,
	[LyDo] [dbo].[udt_ten_dien_giai] NULL,
	[SoTien] [dbo].[udt_tien] NULL,
	[KyHieu] [dbo].[udt_ma_kh] NULL,
	[TenKH] [dbo].[udt_ten_dien_giai] NULL,
	[NguoiNop] [dbo].[udt_ten_dien_giai] NULL,
	[DiaChiNN] [dbo].[udt_dia_chi] NULL,
	[HinhThucTT] [dbo].[udt_ghi_chu_td] NULL,
	[TenNH] [dbo].[udt_ten_dien_giai] NULL,
	[SoTK] [dbo].[udt_tk_nh] NULL,
	[MaKhoanMuc] [dbo].[udt_ma_phi] NULL,
	[GhiChuCT] [dbo].[udt_ten_dien_giai] NULL,
	[SoTienCT] [dbo].[udt_tien] NULL,
	[SoTaiKhoan] [dbo].[udt_tk] NULL,
	[GioThu] [dbo].[udt_time] NULL,
	[stt_rec0] [dbo].[udt_stt_rec0] NULL,
	[TKCo] [dbo].[udt_tk] NULL,
	[TKNo] [dbo].[udt_tk] NULL,
	[MaTiec] [dbo].[udt_dia_chi] NULL,
	[LoaiTiec] [dbo].[udt_dia_chi] NULL,
	[TenPL] [dbo].[udt_ten_dien_giai] NULL,
	[ID] [dbo].[udt_stt_rec] NULL
) ON [PRIMARY]
GO


/****** Object:  StoredProcedure [dbo].[TCPhieuThuCreate]    Script Date: 11/19/2025 4:20:57 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF OBJECT_ID('dbo.TCPhieuThuCreate','P') IS NOT NULL
    DROP PROCEDURE dbo.TCPhieuThuCreate;
GO

CREATE PROCEDURE [dbo].[TCPhieuThuCreate]
(
    @ngay1 varchar(8),
    @ngay2 varchar(8),
    @ma_dvcs udt_ma_dvcs,
    @user_id udt_user_id,
    @user_name udt_user_name
)
AS
SET NOCOUNT ON;
SET XACT_ABORT OFF;
SET IMPLICIT_TRANSACTIONS OFF;
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

BEGIN
    BEGIN TRY
        DECLARE 
            @Today smalldatetime = CAST(CONVERT(varchar(11), GETDATE(), 113) AS smalldatetime),
            @Now   varchar(8)    = CONVERT(varchar(8), GETDATE(), 114),
            @ma_qs_PT1 udt_ma_qs = 'DVPT01',
            @ma_qs_BC1 udt_ma_qs = 'DVBC01',
            @Ws_Id varchar(3);

        SELECT TOP 1 @Ws_Id = RTRIM(Value)
        FROM options
        WHERE RTRIM(name) = 'M_WS_ID';
        IF @Ws_Id IS NULL SET @Ws_Id = 'A';

        -- Cleanup temp tables
        IF OBJECT_ID('tempdb..#PH41') IS NOT NULL DROP TABLE #PH41;
        IF OBJECT_ID('tempdb..#CT41') IS NOT NULL DROP TABLE #CT41;
        IF OBJECT_ID('tempdb..#PH51') IS NOT NULL DROP TABLE #PH51;
        IF OBJECT_ID('tempdb..#CT51') IS NOT NULL DROP TABLE #CT51;
        IF OBJECT_ID('tempdb..#Tmp')  IS NOT NULL DROP TABLE #Tmp;

        SELECT * INTO #PH41 FROM PH41 WHERE 1=0;
        SELECT * INTO #CT41 FROM CT41 WHERE 1=0;
        SELECT * INTO #PH51 FROM PH51 WHERE 1=0;
        SELECT * INTO #CT51 FROM CT51 WHERE 1=0;
        CREATE TABLE #Tmp(Stt_rec varchar(50));

        ------------------------------------------------
        -- Nguồn dữ liệu
        ------------------------------------------------
        IF OBJECT_ID('tempdb..#PH') IS NOT NULL DROP TABLE #PH;
        IF OBJECT_ID('tempdb..#CT') IS NOT NULL DROP TABLE #CT;

        SELECT 
            CONVERT(CHAR(8), ngaythu, 112) + LTRIM(RTRIM(sopt)) AS inv_id, 
            sopt AS so_ct, ngaythu AS ngay_ct, ngaythu AS ngay_lct, 
            MAX(lydo) AS dien_giai, 
            MAX(sotien) AS t_tien,
            MAX(kyhieu) AS ma_kh, 
            MAX(tenkh) AS ten_kh, 
            MAX(nguoinop) AS ong_ba, 
            MAX(diachinn) AS dia_chi,
            MAX(hinhthuctt) AS ht_tt, 
            MAX(giothu) AS gc_td1, 
            MAX(tenkn) AS gc_td2, 
            MAX(tenloai) AS gc_td3,
            MAX(CASE WHEN LTRIM(RTRIM(hinhthuctt)) = N'Chuyển khoản' THEN 'BC1' ELSE 'PT1' END) AS MA_CT,
            MAX(TKNo) AS tk
        INTO #PH
        FROM TC_PHIEUTHU
        WHERE ngaythu BETWEEN @ngay1 AND @ngay2
        GROUP BY sopt, ngaythu;

        SELECT 
            CONVERT(CHAR(8), ngaythu, 112) + LTRIM(RTRIM(sopt)) AS inv_id, 
            sopt AS so_ct, ngaythu AS ngay_ct, 
            makhoanmuc AS ma_phi_i, ghichuct AS dien_giaii, 
            sotienct AS tien, LTRIM(RTRIM(TKCo)) AS tk_i, stt_rec0,
            CASE WHEN LTRIM(RTRIM(hinhthuctt)) = N'Chuyển khoản' THEN 'BC1' ELSE 'PT1' END AS MA_CT
        INTO #CT
        FROM TC_PHIEUTHU
        WHERE ngaythu BETWEEN @ngay1 AND @ngay2;

        UPDATE #CT SET tk_i = '131311' WHERE ISNULL(tk_i,'') = '';

        ------------------------------------------------
        -- Insert vào bảng tạm theo loại chứng từ
        ------------------------------------------------
        INSERT INTO #PH41 (so_ct, ngay_ct, ngay_lct, dien_giai, t_tien, ma_kh, ong_ba, dia_chi, gc_td1, gc_td2, gc_td3, MA_CT, tk)
        SELECT so_ct, ngay_ct, ngay_lct, dien_giai, t_tien, ma_kh, ong_ba, dia_chi, gc_td1, gc_td2, gc_td3, MA_CT, tk 
        FROM #PH WHERE MA_CT = 'PT1';

        INSERT INTO #CT41 (so_ct, ngay_ct, ma_phi_i, dien_giaii, tien, tk_i, stt_rec0, MA_CT)
        SELECT so_ct, ngay_ct, ma_phi_i, dien_giaii, tien, tk_i, stt_rec0, MA_CT
        FROM #CT WHERE MA_CT = 'PT1';

        INSERT INTO #PH51 (so_ct, ngay_ct, ngay_lct, dien_giai, t_tien, ma_kh, ong_ba, dia_chi, gc_td1, gc_td2, gc_td3, MA_CT, tk)
        SELECT so_ct, ngay_ct, ngay_lct, dien_giai, t_tien, ma_kh, ong_ba, dia_chi, gc_td1, gc_td2, gc_td3, MA_CT, tk
        FROM #PH WHERE MA_CT = 'BC1';

        INSERT INTO #CT51 (so_ct, ngay_ct, ma_phi_i, dien_giaii, tien, tk_i, stt_rec0, MA_CT)
        SELECT so_ct, ngay_ct, ma_phi_i, dien_giaii, tien, tk_i, stt_rec0, MA_CT
        FROM #CT WHERE MA_CT = 'BC1';

        ------------------------------------------------
        -- Gán giá trị mặc định
        ------------------------------------------------
        UPDATE #PH41 
        SET ma_qs=@ma_qs_PT1, ma_dvcs=@ma_dvcs, user_id=@user_id, user_id0=@user_id, 
            [date]=@Today, date0=@Today, [time]=@Now, time0=@Now,
            status='2', ma_gd='2', ma_nt='VND', ty_gia=1, ty_gia_ht=1, ty_giaf=1, ty_gia_htf=1, sua_tggs=0,
            t_tien_nt=t_tien, t_tien_tt=t_tien, t_thue=0, t_thue_nt=0, t_tt=0, t_tt_nt=0;

        UPDATE #CT41 SET tien_nt=tien, tien_tt=tien, ty_gia_ht2=1, ty_giahtf2=1;

        UPDATE #PH51 
        SET ma_qs=@ma_qs_BC1, ma_dvcs=@ma_dvcs, user_id=@user_id, user_id0=@user_id,
            [date]=@Today, date0=@Today, [time]=@Now, time0=@Now,
            status='2', ma_gd='2', ma_nt='VND', ty_gia=1, ty_gia_ht=1, ty_giaf=1, ty_gia_htf=1, sua_tggs=0,
            t_tien_nt=t_tien, t_tien_tt=t_tien, t_thue=0, t_thue_nt=0, t_tt=0, t_tt_nt=0;

        UPDATE #CT51 SET tien_nt=tien, tien_tt=tien, ty_gia_ht2=1, ty_giahtf2=1;

        ------------------------------------------------
        -- Loop PT1
        ------------------------------------------------
        DECLARE @Count int = (SELECT COUNT(*) FROM #PH41);
        DECLARE @i int = 1, @Stt_rec varchar(50), @soct varchar(50), @ngay char(8);
        DECLARE @old_stt_rec varchar(50);

        WHILE @i <= @Count
        BEGIN
            BEGIN TRY
                SELECT TOP 1 @soct = so_ct, @ngay = CONVERT(char(8), ngay_ct, 112)
                FROM (SELECT ROW_NUMBER() OVER (ORDER BY ngay_ct, so_ct) rn, * FROM #PH41) t
                WHERE rn = @i;

                -- 1) Nếu có phiếu cũ trùng so_ct + ngay -> xóa bằng DeleteVoucher trước
                SET @old_stt_rec = NULL;
                SELECT TOP 1 @old_stt_rec = stt_rec
                FROM PH41
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay
                  AND ISNULL(stt_rec,'') <> '';

                IF @old_stt_rec IS NOT NULL AND @old_stt_rec <> ''
                BEGIN
                    -- gọi proc xóa (đã đảm bảo proc DeleteVoucher tồn tại)
                    EXEC dbo.DeleteVoucher 'PT1', @old_stt_rec;
                END

                -- 2) Tạo STT_REC mới
                DELETE FROM #Tmp;
                INSERT INTO #Tmp EXEC dbo.GetSttRec 'PT1', @Ws_Id;
                SELECT @Stt_rec = Stt_rec FROM #Tmp;

                -- 3) Cập nhật temp tables với stt_rec mới (so_ct + ngày so khớp trim)
                UPDATE #PH41 SET stt_rec = @Stt_rec
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay;

                UPDATE #CT41 SET stt_rec = @Stt_rec
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay;

                -- 4) Insert từ temp trở lại bảng thật (dynamic dựa trên cột không phải identity)
                DECLARE @sql NVARCHAR(MAX);

                ;WITH cols AS (
                    SELECT QUOTENAME(c.name) AS colname
                    FROM sys.columns c
                    WHERE c.[object_id] = OBJECT_ID('dbo.PH41')
                      AND (c.is_identity = 0 OR c.is_identity IS NULL)
                      AND c.name IN (
                            SELECT name 
                            FROM tempdb.sys.columns 
                            WHERE [object_id] = OBJECT_ID('tempdb..#PH41')
                      )
                )
                SELECT @sql =
                    'INSERT INTO PH41 (' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ') SELECT ' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ' FROM #PH41 WHERE stt_rec = @s';

                EXEC sp_executesql @sql, N'@s VARCHAR(50)', @s = @Stt_rec;

                DECLARE @sql3 NVARCHAR(MAX);

                ;WITH cols2 AS (
                    SELECT QUOTENAME(c.name) AS colname
                    FROM sys.columns c
                    WHERE c.[object_id] = OBJECT_ID('dbo.CT41')
                      AND (c.is_identity = 0 OR c.is_identity IS NULL)
                      AND c.name IN (
                            SELECT name 
                            FROM tempdb.sys.columns 
                            WHERE [object_id] = OBJECT_ID('tempdb..#CT41')
                      )
                )
                SELECT @sql3 =
                    'INSERT INTO CT41 (' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols2
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ') SELECT ' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols2
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ' FROM #CT41 WHERE stt_rec = @s';

                EXEC sp_executesql @sql3, N'@s VARCHAR(50)', @s = @Stt_rec;

                -- optional: gọi post nếu cần (commented)
                -- EXEC [CACTPT1-Post] @Stt_rec , 'PT1';

            END TRY
            BEGIN CATCH
                PRINT N'❌ Lỗi phiếu PT1 số ' + ISNULL(@soct,'') + N' — ' + ERROR_MESSAGE();
            END CATCH;

            SET @i += 1;
        END;

        ------------------------------------------------
        -- Loop BC1 (tương tự)
        ------------------------------------------------
        SET @Count = (SELECT COUNT(*) FROM #PH51);
        SET @i = 1;

        WHILE @i <= @Count
        BEGIN
            BEGIN TRY
                SELECT TOP 1 @soct = so_ct, @ngay = CONVERT(char(8), ngay_ct, 112)
                FROM (SELECT ROW_NUMBER() OVER (ORDER BY ngay_ct, so_ct) rn, * FROM #PH51) t
                WHERE rn = @i;

                -- 1) Nếu có phiếu cũ trùng so_ct + ngay -> xóa bằng DeleteVoucher trước
                SET @old_stt_rec = NULL;
                SELECT TOP 1 @old_stt_rec = stt_rec
                FROM PH51
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay
                  AND ISNULL(stt_rec,'') <> '';

                IF @old_stt_rec IS NOT NULL AND @old_stt_rec <> ''
                BEGIN
                    EXEC dbo.DeleteVoucher 'BC1', @old_stt_rec;
                END

                -- 2) Tạo STT_REC mới
                DELETE FROM #Tmp;
                INSERT INTO #Tmp EXEC dbo.GetSttRec 'BC1', @Ws_Id;
                SELECT @Stt_rec = Stt_rec FROM #Tmp;

                -- 3) Cập nhật temp tables
                UPDATE #PH51 SET stt_rec = @Stt_rec
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay;

                UPDATE #CT51 SET stt_rec = @Stt_rec
                WHERE LTRIM(RTRIM(so_ct)) = LTRIM(RTRIM(@soct))
                  AND CONVERT(CHAR(8), ngay_ct, 112) = @ngay;

                -- 4) Insert từ temp trở lại bảng thật
                DECLARE @sql2 NVARCHAR(MAX);

                ;WITH cols AS (
                    SELECT QUOTENAME(c.name) AS colname
                    FROM sys.columns c
                    WHERE c.[object_id] = OBJECT_ID('dbo.PH51')
                      AND (c.is_identity = 0 OR c.is_identity IS NULL)
                      AND c.name IN (
                            SELECT name 
                            FROM tempdb.sys.columns 
                            WHERE [object_id] = OBJECT_ID('tempdb..#PH51')
                      )
                )
                SELECT @sql2 =
                    'INSERT INTO PH51 (' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ') SELECT ' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ' FROM #PH51 WHERE stt_rec = @s';

                EXEC sp_executesql @sql2, N'@s VARCHAR(50)', @s = @Stt_rec;

                DECLARE @sql4 NVARCHAR(MAX);

                ;WITH cols2 AS (
                    SELECT QUOTENAME(c.name) AS colname
                    FROM sys.columns c
                    WHERE c.[object_id] = OBJECT_ID('dbo.CT51')
                      AND (c.is_identity = 0 OR c.is_identity IS NULL)
                      AND c.name IN (
                            SELECT name 
                            FROM tempdb.sys.columns 
                            WHERE [object_id] = OBJECT_ID('tempdb..#CT51')
                      )
                )
                SELECT @sql4 =
                    'INSERT INTO CT51 (' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols2
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ') SELECT ' +
                    (
                        SELECT STUFF((
                            SELECT ', ' + colname
                            FROM cols2
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
                    ) +
                    ' FROM #CT51 WHERE stt_rec = @s';

                EXEC sp_executesql @sql4, N'@s VARCHAR(50)', @s = @Stt_rec;

                -- optional: EXEC [CACTPT1-Post] @Stt_rec , 'BC1';
            END TRY
            BEGIN CATCH
                PRINT N'❌ Lỗi phiếu BC1 số ' + ISNULL(@soct,'') + N' — ' + ERROR_MESSAGE();
            END CATCH;

            SET @i += 1;
        END;

        SELECT 1 AS YN;
    END TRY
    BEGIN CATCH
        SELECT 0 AS YN, ERROR_MESSAGE() AS Loi;
    END CATCH;
END
GO


DROP PROCEDURE TCPostPending
GO
CREATE PROCEDURE TCPostPending   -- exec TCPostPending '20251001','20251101'
(
    @ngay1 varchar(8),
    @ngay2 varchar(8)
)
AS
BEGIN  
    SET NOCOUNT ON;

    DECLARE @s varchar(50), @m varchar(10);

    DECLARE cur CURSOR FOR
        SELECT stt_rec, ma_ct
        FROM (
            SELECT stt_rec, 'PT1' AS ma_ct
            FROM PH41
            WHERE ngay_ct BETWEEN @ngay1 AND @ngay2

            UNION ALL

            SELECT stt_rec, 'BC1' AS ma_ct
            FROM PH51
            WHERE ngay_ct BETWEEN @ngay1 AND @ngay2
        ) x
        WHERE stt_rec NOT IN (SELECT stt_rec FROM CT00);

    OPEN cur;
    FETCH NEXT FROM cur INTO @s, @m;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            EXEC [CACTPT1-Post] @s;
            PRINT N'✔️ POST OK: ' + @s + ' / ' + @m;
        END TRY
        BEGIN CATCH
            PRINT N'❌ Lỗi ' + @s + ' — ' + ERROR_MESSAGE();
        END CATCH;

        FETCH NEXT FROM cur INTO @s, @m;
    END

    CLOSE cur;
    DEALLOCATE cur;
END
GO






/****** Object:  StoredProcedure [dbo].[SmImexHD1_TC]    Script Date: 11/18/2025 3:17:06 PM ******/
DROP PROCEDURE [dbo].[SmImexHD1_TC]
GO

/****** Object:  StoredProcedure [dbo].[SmImexHD1_TC]    Script Date: 11/18/2025 3:17:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SmImexHD1_TC]   
	@User_id int,
	@Ma_qs udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm,
	@Xu_ly char(1) -- 0 - ko cho trùng chứng từ, 1 - ghi đè nếu trùng, 2 - cho trùng số chứng từ
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN

	EXEC dbo.SetNullToDefaultValue 'ImexHD1'	
	DECLARE @ErrorRowCount INT
	--1. Điều chỉnh dữ liệu
	EXEC dbo.SmImexHD1_TC;2 @User_id, @Ma_qs, @Ma_dvcs

	--2. Kiểm tra dữ liệu	
	EXEC @ErrorRowCount = dbo.SmImexHD1_TC;3 @Xu_ly, @Ma_dvcs
	IF @ErrorRowCount > 0 --dữ liệu ko hợp lệ
	Begin
	
	print 'HIHI'	 delete from ImexHD1 -- hủy số liệu
	End	
	Else
	Begin
		--3. Đánh stt_rec, stt_rec0
		EXEC dbo.SmImexHD1_TC;4

	End   	
			
	--4. Trả về những c.từ bị trùng
	SELECT so_ct as so_ct_trung, ma_qs as ma_qs_trung, stt_rec
	FROM ph21 WHERE  rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs)) in (select rtrim(ltrim(so_ct)) + rtrim(ltrim(ma_qs)) from ImexHD1)
		--5 Trả về table stt_rec để thực hiện post
	DECLARE @stt_rec10 VARCHAR(50);

	DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
		SELECT DISTINCT stt_rec
		FROM ImexHD1;

	OPEN cur;
	FETCH NEXT FROM cur INTO @stt_rec10;

	WHILE @@FETCH_STATUS = 0
	BEGIN
		EXEC dbo.[SmImexHD1_TC];10 @Stt_rec = @stt_rec10;

		FETCH NEXT FROM cur INTO @stt_rec10;
	END

	CLOSE cur;
	DEALLOCATE cur;


	
END

--1. Điều chỉnh dữ liệu

GO

/****** Object:  NumberedStoredProcedure [dbo].[SmImexHD1_TC];2    Script Date: 11/18/2025 3:17:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SmImexHD1_TC];2 ------ exec [SmImexHD1_TC] 1,'DVBDV04','CTY','1'
	@User_id int,
	@Ma_qs udt_para_ma_dm,
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN
	DECLARE @Today SmallDateTime, @Now VARCHAR(8), @Ma_nt udt_para_ma_dm
	SET @Today = CAST(CONVERT(VARCHAR(11), GETDATE(), 113) AS SmallDateTime)
	SET @Now = CONVERT(VARCHAR(8), GETDATE(), 114)
	
	SELECT TOP 1 @Ma_nt = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt IS NULL SET @Ma_nt = 'VND'

	UPDATE ImexHD1 
	SET ma_qs = CASE WHEN isnull(ma_qs, '' ) = '' THEN @Ma_qs ELSE rtrim(ltrim(upper(ma_qs))) END,
		ma_kh = CASE WHEN ma_kh IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_kh))) END,
		ma_vv_i = CASE WHEN ma_vv_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_vv_i))) END,
		ma_td_i = CASE WHEN ma_td_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td_i))) END,
		ma_td2_i = CASE WHEN ma_td2_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td2_i))) END,
		ma_td3_i = CASE WHEN ma_td3_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_td3_i))) END,
		ma_bpht_i = CASE WHEN ma_bpht_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_bpht_i))) END,
		ma_phi_i = CASE WHEN ma_phi_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_phi_i))) END,
		ma_px_i = CASE WHEN ma_px_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_px_i))) END,
		ma_gd = CASE WHEN isnull(ma_gd, '') = ''  THEN '1' ELSE ma_gd END,
		ma_nt = CASE WHEN isnull(ma_nt, '') = '' THEN @Ma_nt ELSE rtrim(ltrim(upper(ma_nt))) END,
		loai_ct = CASE WHEN isnull(loai_ct, '') = '' THEN '1' ELSE loai_ct END,
		ma_dvcs = CASE WHEN isnull(ma_dvcs, '') = '' THEN @Ma_dvcs ELSE rtrim(ltrim(Upper(ma_dvcs))) END,
		sd_hddt_yn = CASE WHEN isnull(sd_hddt_yn, 0) = 0 THEN 0 ELSE sd_hddt_yn END,
		so_ct = dbo.PadL(LTRIM(RTRIM(so_ct)), dbo.Fsize('ct00', 'so_ct'), ' '),
		ma_thue_i = CASE WHEN ma_thue_i IS NULL THEN '' ELSE rtrim(ltrim(upper(ma_thue_i))) END,
		ngay_lct = ngay_ct,
		ma_ct = 'HD1',
		[date] = @Today,
		[date0] = @Today,
		[time] = @Now,
		[time0] = @Now,
		[user_id] = @User_id,
		[user_id0] = @User_id
	
	--UPDATE ImexHD1 SET tk_km_i = '' where km_ck = '0'
	
	UPDATE ImexHD1 SET ten_kh = d.ten_kh, ma_so_thue = d.ma_so_thue, dia_chi = d.dia_chi
	FROM ImexHD1 i JOIN dmkh d ON i.ma_kh = d.ma_kh

	UPDATE ImexHD1 SET ong_ba = d.ong_ba
	FROM ImexHD1 i JOIN dmkh d ON i.ma_kh = d.ma_kh
	Where isnull(i.ong_ba, '') = ''

	UPDATE ImexHD1 SET ma_thue_i = d.ma_thue
	FROM ImexHD1 i JOIN dmthue d ON i.thue_suat = d.thue_suat

	UPDATE ImexHD1 SET thue_suati = d.thue_suat , tk_thue_i = d.tk_thue_co
	FROM ImexHD1 i JOIN dmthue d ON i.ma_thue_i = d.ma_thue

	
	
	
	--UPDATE ImexHD1 SET ten_vt = d.ten_vt, dvt = d.dvt
	--FROM ImexHD1 i JOIN dmvt d ON i.ma_vt = d.ma_vt
	
	Update ImexHD1 Set ty_gia = 1, 
						gia_nt2 = gia2, gia_nt = gia, 
						tien_nt2 = tien2,
						ck_nt = ck
	Where ma_nt = @Ma_nt
						

END

--Kiểm tra dữ liệu

GO

/****** Object:  NumberedStoredProcedure [dbo].[SmImexHD1_TC];3    Script Date: 11/18/2025 3:17:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SmImexHD1_TC];3
	@Xu_ly char(1),
	@Ma_dvcs udt_para_ma_dm
AS
BEGIN

	DECLARE @Tally INT
	set @Ma_dvcs =(select top(1) ma_dvcs from ImexHD1)
	declare @ma_kh_dvcs [udt_ma_kh]
	set @ma_kh_dvcs=(select top(1) ma_kh from ImexHD1)

	
	SELECT DISTINCT rtrim(ma_kh) as ma_kh FROM ImexHD1 where ma_kh not in (select rtrim(ma_kh) from dmkh)
	SET @Tally = @@RowCount
	
	
	SELECT DISTINCT rtrim(a.ma_kh) as ma_kh1, @Ma_dvcs as ma_dvcs 
		FROM ImexHD1 a JOIN dmkh b ON rtrim(a.ma_kh) = b.ma_kh
		where ISNULL(b.ma_dvcs, '') != '' AND b.ma_dvcs != @Ma_dvcs
	SET @Tally = @Tally + @@RowCount
	--THÊM SỬ DỤNG HÓA ĐƠN ĐIỆN TỬ
	declare @sd_hddt int 
	select @sd_hddt = m.value 
	from options m 
	where m.name = 'M_SD_HDDT'
	
		if(@sd_hddt = 0)
	begin
		SELECT DISTINCT rtrim(sd_hddt_yn) as sd_hddt_yn FROM ImexHD1 where sd_hddt_yn = 1
		SET @Tally = @@RowCount
	end
	SELECT DISTINCT rtrim(ma_kh) as ma_kh FROM ImexHD1 where ma_kh not in (select rtrim(ma_kh) from dmkh)
	SET @Tally = @@RowCount
	
	select @sd_hddt = isnull(max(sd_hddt_yn),0) from ImexHD1 
	if(@sd_hddt not in (0,1))
	begin
		SELECT DISTINCT rtrim(sd_hddt_yn) as sd_hddt_yn_2 FROM ImexHD1 where sd_hddt_yn not in (0,1)
		SET @Tally = @@RowCount
	end
	if( @sd_hddt =1 )
	begin
		SELECT DISTINCT rtrim(ma_kh) as ma_kh_hddt FROM ImexHD1 where ma_kh not in (select rtrim(ma_kh) from v_khhddt)
		SET @Tally = @@RowCount
		
		SELECT DISTINCT rtrim(a.ma_kh) as ma_kh_hddt_tt FROM ImexHD1 a  join khhddt b on  a.ma_kh = b.ma_kh where b.[status] = 0
		SET @Tally = @@RowCount
	end
	--THÊM SỬ DỤNG HÓA ĐƠN ĐIỆN TỬ
	--SELECT i.ma_nx, d.ten_tk FROM ImexHD1 i LEFT JOIN dmtk d ON i.ma_nx = d.tk
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1

	--SET @Tally = @Tally + @@RowCount

	--SELECT i.tk_dt, d.ten_tk FROM ImexHD1 i LEFT JOIN dmtk d ON i.tk_dt = d.tk WHERE i.km_ck = 0
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1

	SET @Tally = @Tally + @@RowCount

	SELECT i.tk_ck, d.ten_tk FROM ImexHD1 i Left JOIN dmtk d ON i.tk_ck = d.tk WHERE isnull(ABS(ck) + ABS(ck_nt) + ABS(tl_ck), 0) <> 0
	EXCEPT
	SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1

	SET @Tally = @Tally + @@RowCount

	declare @ma_thck [char](16)
	set @ma_thck=''
	set @ma_thck =(select top(1) ma_thck from ImexHD1)
	set @ma_thck =ltrim(rtrim(@ma_thck))
	if(@ma_thck='')
	begin
		SELECT ma_thck FROM dmthck WHERE 1=0
		
		SET @Tally = @Tally + @@RowCount
	end
	else
	begin
		SELECT DISTINCT rtrim(ma_thck) as ma_thck FROM ImexHD1 where ma_thck not in (select rtrim(ma_thck) from dmthck)
		
		SET @Tally = @Tally + @@RowCount
	end
	
	SELECT DISTINCT ma_qs FROM ImexHD1
	EXCEPT
	SELECT ma_qs FROM dmqs WHERE ma_cts LIKE '%HD1%'

	SET @Tally = @Tally + @@RowCount
	
	--Những c.từ có ngày khác nhau
	select ngay_ct, so_ct, ma_qs
	into #tb_tmp
	from ImexHD1
	group by ngay_ct, so_ct, ma_qs
	
	select so_ct as so_ct_khac_ngay, ma_qs, COUNT(*) as lan
	from #tb_tmp
	group by so_ct, ma_qs
	having COUNT(*) > 1
	SET @Tally = @Tally + @@RowCount
	
	if(@Xu_ly = '0') --ko cho trùng số c.từ --> Phải kiểm tra c.từ đã có chưa rồi đưa ra cảnh báo
	Begin
		SELECT DISTINCT i.so_ct, i.ma_qs
		FROM ImexHD1 i JOIN ph21 p ON i.ma_qs = p.ma_qs AND rtrim(ltrim(i.so_ct)) = rtrim(ltrim(p.so_ct))
		SET @Tally = @Tally + @@RowCount
	End
	if(@Xu_ly != '0')
	begin
		SELECT DISTINCT i.so_ct as so_ct_hddt, i.ma_qs
		FROM ImexHD1 i JOIN ph21 p ON i.ma_qs = p.ma_qs AND rtrim(ltrim(i.so_ct)) = rtrim(ltrim(p.so_ct)) and rtrim(ltrim(p.tinh_trang_hddt))!=0
		SET @Tally = @Tally + @@RowCount		
	end
	SELECT DISTINCT ma_gd FROM ImexHD1 
		where 1 = 0 
			--AND ma_gd not in (select ma_gd from dmmagd where [status] <> 0 and ma_ct LIKE '%HD1%')
	SET @Tally = @Tally + @@RowCount
	
	select ngay_ct from ImexHD1 where ngay_ct < (select ngay_ky1 from dmstt)
	SET @Tally = @Tally + @@RowCount
	

	--SELECT i.tk_thue_no, d.ten_tk FROM ImexHD1 i LEFT JOIN dmtk d ON i.tk_thue_no = d.tk
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
	
	--SET @Tally = @Tally + @@RowCount
	
	--SELECT i.tk_thue_i, d.ten_tk FROM ImexHD1 i LEFT JOIN dmtk d ON i.tk_thue_i = d.tk
	--EXCEPT
	--SELECT tk, ten_tk FROM dmtk WHERE loai_tk = 1
	
	--SET @Tally = @Tally + @@RowCount	
	
	select ma_dvcs from ImexHD1 where rtrim(ltrim(ma_dvcs)) not in (select rtrim(ltrim(ma_dvcs)) from dmdvcs)
	SET @Tally = @Tally + @@RowCount
	
	select ma_vv_i from ImexHD1 where rtrim(ma_vv_i) <> '' and rtrim(ma_vv_i) not in (select rtrim(ma_vv) from dmvv)
	SET @Tally = @Tally + @@RowCount
	
	select tk_ck, '' as ten_tk from ImexHD1 where rtrim(tk_ck) <> '' and rtrim(tk_ck) not in (select rtrim(tk) from dmtk)
	SET @Tally = @Tally + @@RowCount
	--Mã tự do 1 2 3
	select ma_td_i from ImexHD1 where rtrim(ma_td_i) <> '' and rtrim(ma_td_i) not in (select rtrim(ma_td) from dmtd)
	SET @Tally = @Tally + @@RowCount
	
	select ma_td2_i from ImexHD1 where rtrim(ma_td2_i) <> '' and rtrim(ma_td2_i) not in (select rtrim(ma_td) from dmtd2)
	SET @Tally = @Tally + @@RowCount
	
	select ma_td3_i from ImexHD1 where rtrim(ma_td3_i) <> '' and rtrim(ma_td3_i) not in (select rtrim(ma_td) from dmtd3)
	SET @Tally = @Tally + @@RowCount
	--Mã BPHT
	select ma_bpht_i from ImexHD1 where rtrim(ma_bpht_i) <> '' and rtrim(ma_bpht_i) not in (select rtrim(ma_bpht) from dmbpht)
	SET @Tally = @Tally + @@RowCount
	
	select ma_phi_i from ImexHD1 where rtrim(ma_phi_i) <> '' and rtrim(ma_phi_i) not in (select rtrim(ma_phi) from dmphi)
	SET @Tally = @Tally + @@RowCount
	
	select ma_px_i from ImexHD1 where rtrim(ma_px_i) <> '' and rtrim(ma_px_i) not in (select rtrim(ma_px) from dmpx)
	SET @Tally = @Tally + @@RowCount
	
	select ngay_ct as ngay_ct_ks from ImexHD1 
	where ngay_ct <= (select ngay_ks from dmstt) or ngay_ct <= (select ngay_ks from dmct where ma_ct = 'HD1')
	SET @Tally = @Tally + @@RowCount

	
	SELECT @Tally	
	RETURN @Tally
END

--Đánh stt_rec

GO

/****** Object:  NumberedStoredProcedure [dbo].[SmImexHD1_TC];4    Script Date: 11/18/2025 3:17:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SmImexHD1_TC];4
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @Ws_Id varchar(3)
	SELECT TOP 1 @Ws_Id = RTRIM(Value)
	FROM options
	WHERE RTRIM(name) = 'M_WS_ID'

	SET @Ws_Id = 'A'

	SELECT DISTINCT identity(int, 1, 1) as stt, ma_qs, rtrim(ltrim(so_ct)) as so_ct
	INTO #ImexHD1_tmp
	FROM ImexHD1
	order by so_ct


	CREATE TABLE #Tmp(Stt_rec VARCHAR(50))
	DECLARE @Count INT, @No INT, @Stt_rec VARCHAR(50),  @so_ct_1 varchar(50), @ma_qs_1 varchar(50)
	SELECT @Count = count(*) FROM #ImexHD1_tmp
	SET @No = 1
		INSERT INTO #Tmp EXEC dbo.GetSttRec 'HD1', @Ws_Id
		SELECT @Stt_rec = Stt_rec FROM #Tmp
		--select 'xxx',stt_rec from #Tmp
	WHILE @No <= @Count
	BEGIN
		delete  #Tmp
		
		SELECT @so_ct_1 = so_ct, @ma_qs_1 = ma_qs
		FROM #ImexHD1_tmp
		WHERE stt = @No
		
		INSERT INTO #Tmp EXEC dbo.GetSttRec 'HD1', @Ws_Id
		SELECT @Stt_rec = Stt_rec FROM #Tmp
		
		delete from ph21 where stt_rec = @stt_rec	
		UPDATE ImexHD1 SET stt_rec = @stt_rec where rtrim(ltrim(so_ct)) = rtrim(ltrim(@so_ct_1)) and rtrim(ltrim(ma_qs)) = rtrim(ltrim(@ma_qs_1))
		SET @No = @No + 1
	END
	declare @max_length int;
	SELECT @max_length = character_maximum_length
	FROM information_schema.columns
	where domain_name = 'udt_stt_rec0'
	
	;WITH CTE21
	AS
	(
	SELECT ROW_NUMBER() OVER(PARTITION by ma_qs, so_ct ORDER by stt) AS stt0,
		   stt_rec, stt_rec0, ma_qs, so_ct
	FROM ImexHD1
	)
	UPDATE CTE21 SET Stt_rec0 = dbo.PadL(LTRIM(STR(Stt0)), @max_length, '0')
	--UPDATE CTE21 SET Stt_rec=@Stt_rec
	print '============>>'
	print @Stt_rec
	
	DROP TABLE #Tmp
	DROP TABLE #ImexHD1_tmp

END


--Tạo phiếu: insert ph, ct rồi POST

GO

/****** Object:  NumberedStoredProcedure [dbo].[SmImexHD1_TC];10    Script Date: 11/18/2025 3:17:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SmImexHD1_TC];10
	@Stt_rec udt_para_ma_dm
AS
BEGIN
	DECLARE @Ma_nt udt_para_ma_dm

	SELECT TOP 1 @Ma_nt = RTRIM(Value)	FROM options WHERE RTRIM(name) = 'M_MA_NT0'
	IF @Ma_nt IS NULL SET @Ma_nt = 'VND'
	 DECLARE @old_stt_rec VARCHAR(50);
	
    DECLARE del_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT p.stt_rec
        FROM ph21 p
        JOIN ImexHD1 i 
            ON RTRIM(LTRIM(p.ma_qs)) = RTRIM(LTRIM(i.ma_qs))
           AND RTRIM(LTRIM(p.so_ct)) = RTRIM(LTRIM(i.so_ct))
        WHERE RTRIM(LTRIM(i.stt_rec)) = RTRIM(LTRIM(@Stt_rec))
          AND ISNULL(p.stt_rec,'') <> '';

    OPEN del_cursor;
    FETCH NEXT FROM del_cursor INTO @old_stt_rec;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            EXEC dbo.DeleteVoucher 'HD1', @old_stt_rec;
        END TRY
        BEGIN CATCH
            PRINT N'⚠️ Lỗi khi xoá chứng từ trùng ' + ISNULL(@old_stt_rec,'') 
                  + N' — ' + ERROR_MESSAGE();
        END CATCH;

        FETCH NEXT FROM del_cursor INTO @old_stt_rec;
    END;

    CLOSE del_cursor;
    DEALLOCATE del_cursor;
	
	-- 1.PH
	update ImexHD1
	set km_ck = CASE WHEN isnull(km_ck, '') = ''  THEN '0' ELSE km_ck END
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	update ImexHD1
	set
	--thue = (CASE WHEN ma_nt = @Ma_nt THEN thue ELSE thue_nt END),
	thue_nt = (CASE WHEN ma_nt = @Ma_nt THEN thue ELSE thue_nt END)
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	INSERT INTO PH21(stt_rec, ngay_ct, ngay_lct, so_ct, so_seri,
					ma_kh, ong_ba, dia_chi, ma_qs, ma_gd, ten_kh, ma_so_thue,
					ma_nx, ma_nt, ty_gia, ty_giaf, han_tt,ma_thck,
					dien_giai, ma_dvcs, sua_thue, sua_tkthue,
					t_tien2, t_tien_nt2,tien_hg,tien_hg_nt,
					t_ck, t_ck_nt,
					t_tt, t_tt_nt,
					t_thue, t_thue_nt,
					tk_thue_no,
					ma_ct, status,
					sua_tien, tinh_ck,
					sl_in,sd_hddt_yn,
					date, time, [user_id], date0, time0, [user_id0])
	SELECT stt_rec, max(ngay_ct), max(ngay_ct), max(so_ct), max(so_seri),
			MAX(ma_kh), MAX(ong_ba), max(dia_chi), MAX(ma_qs),1, MAX(ten_kh), Max(ma_so_thue),
			MAX(ma_nx), MAX(ma_nt), Max(ty_gia), Max(ty_gia), MAX(han_tt),MAX(ma_thck),
			MAX(dien_giai), MAX(ma_dvcs), 0, 0,
			sum(tien2),SUM(CASE WHEN (ma_nt = @Ma_nt) and (km_ck = 0) THEN tien2 ELSE tien_nt2 END),sum(tien2),SUM(CASE WHEN (ma_nt = @Ma_nt) and (km_ck = 0) THEN tien2 ELSE tien_nt2 END),
			sum(ck), SUM(CASE WHEN km_ck = 0 THEN ck_nt ELSE 0 END),
			SUM(CASE WHEN km_ck = 0 THEN tien2 - ck + tien_thue ELSE 0 END), SUM(CASE WHEN km_ck = 0 THEN tien_nt2 - ck_nt + tien_thue_nt ELSE 0 END),	
			sum(thue), SUM(CASE WHEN (ma_nt = @Ma_nt) and (km_ck = 0) THEN thue ELSE thue_nt END),	
			MAX(ma_nx),
			max(ma_ct), '2',
			1, 0,
			0, MAX(sd_hddt_yn),
			MAX([date]), MAX([time]), MAX([user_id]), MAX(date0), MAX(time0), MAX([user_id0])
	FROM ImexHD1
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	GROUP BY stt_rec

	
	update ph21
	set
	t_tien2 = tien_hg-t_ck,
	t_tien_nt2 = tien_hg_nt-t_ck_nt
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	
	update ph21
	set
	t_tt = tien_hg - t_ck + t_thue,
	t_tt_nt = tien_hg_nt - t_ck_nt + t_thue_nt
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
    select * from imexHD1
	-- 2.CT
	INSERT INTO CT21 (
			so_ct, ngay_ct, so_luong, 
			gia2, gia_nt2, tien2, tien_nt2, thue, thue_nt,
			ten_vt,dien_giaii,dvt,
			tl_ck, ck, ck_nt,
			ma_vv_i, ma_phi_i,ma_thue_i,thue_suati,tk_thue_i,
			ma_td_i,ma_td2_i,ma_td3_i,ma_bpht_i, ma_px_i,
			stt_rec, stt_rec0,
			tk_dt, tk_ck,
			ma_ct)
	SELECT so_ct, ngay_ct, so_luong,
			gia2, gia_nt2, tien2, tien_nt2, thue, (CASE WHEN ma_nt = @Ma_nt THEN thue ELSE thue_nt END),
			ten_vt,ten_vt,dvt,
			tl_ck,ck,ck_nt,
			ma_vv_i, ma_phi_i,ma_thue_i,thue_suati,tk_thue_i,
			ma_td_i,ma_td2_i,ma_td3_i,ma_bpht_i, ma_px_i,
			stt_rec, stt_rec0, 
			tk_dt, tk_ck,
			'HD1'
		 FROM ImexHD1 
	WHERE rtrim(ltrim(stt_rec)) = rtrim(ltrim(@Stt_rec))
	--3. post
	EXEC dbo.[ARCTHD1-Post] @Stt_rec
	---  
	 DELETE FROM ImexHD1
END

GO




/****** Object:  StoredProcedure [dbo].[smimexdmkh]    Script Date: 11/18/2025 3:18:06 PM ******/
DROP PROCEDURE [dbo].[smimexdmkh]
GO

/****** Object:  StoredProcedure [dbo].[smimexdmkh]    Script Date: 11/18/2025 3:18:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

 CREATE PROCEDURE [dbo].[smimexdmkh]   ---- exec [smimexdmkh] '1','1',1,'0','CTY' 
@CheckTrung char(1),
@CheckLong char(1),
@User_id udt_user_id = 1,
@OverWrite char(1) = '0',
@Ma_dvcs udt_para_ma_dm
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT  
begin
	UPDATE dmkhimex SET ma_kh = LTRIM(RTRIM(UPPER(ma_kh)))
	EXEC dbo.SetNullToDefaultValue 'dmkhimex'

	DECLARE @Tally INT
	SET @Tally = 0

	IF @CheckTrung = '1'
	BEGIN
		SELECT ma_kh, SUM(1) as lan
		FROM dmkhimex
		GROUP BY ma_kh
		HAVING SUM(1) > 1

		SET @Tally = @Tally + @@RowCount
	END
	ELSE
		SELECT ma_kh, 0 as lan FROM dmkhimex WHERE 1 = 0

	IF @CheckLong = '1'
	BEGIN
		SELECT IDENTITY(INT, 1, 1) AS stt, ma_kh, 0 as long
		INTO #Long
		FROM dmkhimex
		
		select ma_kh as ma_kh_imex, ma_kh as ma_kh_long into #ListLong from dmkh where 1 = 0
		DECLARE @Ma_kh_imex udt_para_ma_dm
		DECLARE @No INT, @Count INT
		SET @No = 1
		SELECT @Count = MAX(stt) FROM #Long
		
		--1.Lấy các mã lồng trong dmkhimex
		WHILE @No <= @Count
		BEGIN
			
			SELECT @Ma_kh_imex = ma_kh FROM #Long WHERE stt = @No
			
			insert into #ListLong(ma_kh_imex, ma_kh_long)
			SELECT @Ma_kh_imex, ma_kh FROM dmkhimex WHERE ma_kh <> @Ma_kh_imex and rtrim(ltrim(ma_kh)) LIKE  rtrim(ltrim(@Ma_kh_imex)) + '%' 
			
			SET @No = @No + 1
		END
		
	
		--2.Lấy từng dòng trong dmkhoimex lồng với dmkh
		SET @No = 1
		WHILE @No <= @Count
		BEGIN		
			SELECT @Ma_kh_imex = ma_kh FROM #Long WHERE stt = @No

			insert into #ListLong(ma_kh_imex, ma_kh_long)
			SELECT @Ma_kh_imex, ma_kh FROM dmkh WHERE ma_kh <> @Ma_kh_imex and (rtrim(ltrim(ma_kh)) LIKE  rtrim(ltrim(@Ma_kh_imex)) + '%' OR  rtrim(ltrim(@Ma_kh_imex))  LIKE rtrim(ltrim(ma_kh)) + '%')
			SET @No = @No + 1
		END
		select * from #ListLong
		SET @Tally = @Tally + @@RowCount
	END
	ELSE
		select ma_kh as ma_kh_imex, ma_kh as ma_kh_long from dmkh where 1 = 0
	--nhom kh 1

	SELECT ma_kh, nh_kh1
	FROM dmkhimex
	where ltrim(rtrim(isnull(nh_kh1, ''))) <> '' and rtrim(ltrim(nh_kh1)) not in (select rtrim(ltrim(ma_nh)) from dmnhkh where loai_nh = 1)
	SET @Tally = @Tally + @@RowCount

	--nhom kh 2
	SELECT ma_kh, nh_kh2
	FROM dmkhimex
	where ltrim(rtrim(isnull(nh_kh2, ''))) <> '' and rtrim(ltrim(nh_kh2)) not in (select rtrim(ltrim(ma_nh)) from dmnhkh where loai_nh = 2)
	SET @Tally = @Tally + @@RowCount

	--nhom kh 3
	SELECT ma_kh, nh_kh3
	FROM dmkhimex
	where ltrim(rtrim(isnull(nh_kh3, ''))) <> '' and rtrim(ltrim(nh_kh3)) not in (select rtrim(ltrim(ma_nh)) from dmnhkh where loai_nh = 3)
	SET @Tally = @Tally + @@RowCount

	--ma_thck
	SELECT ma_kh, ma_thck
	FROM dmkhimex
	where ltrim(rtrim(isnull(ma_thck, ''))) <> '' and rtrim(ltrim(ma_thck)) not in (select rtrim(ltrim(ma_thck)) from dmthck)
	SET @Tally = @Tally + @@RowCount

	SELECT ma_kh, tk
	FROM dmkhimex
	where ltrim(rtrim(isnull(tk, ''))) <> '' and rtrim(ltrim(tk)) not in (select rtrim(ltrim(tk)) from dmtk)
	SET @Tally = @Tally + @@RowCount

	IF @Tally > 0
	Begin
		delete dmkhimex
		RETURN @Tally
	End

	DECLARE @Today udt_ngay_ct,@Now VARCHAR(8)
	SET @Today = CAST(CONVERT(VARCHAR(11), GETDATE(), 113) AS SmallDateTime)
	SET @Now = CONVERT(VARCHAR(8), GETDATE(), 114)
	DECLARE @User_name udt_user_name
	select @User_name = [user_name] from userinfo where [user_id] = @User_id


	IF @OverWrite = '0'
		DELETE dmkhimex 
		from dmkhimex i join dmkh d ON i.ma_kh = d.ma_kh
		where i.ma_kh = d.ma_kh
	ELSE
		DELETE dmkh 
		from dmkhimex i join dmkh d ON i.ma_kh = d.ma_kh
		where i.ma_kh = d.ma_kh
	---
	update a
	set a.han_tt = b.han_tt
	from dmkhimex as a, dmthck as b
	where rtrim(ltrim(a.ma_thck)) = rtrim(ltrim(b.ma_thck))
	
	
	
	insert into dmkh (ma_kh, ten_kh, ten_kh2, ten_kh3, ma_so_thue, 
				dia_chi, dien_thoai, fax, e_mail,  
				doi_tac, ong_ba, tinh_thanh, ma_tra_cuu,
				ten_bp, tk_nh, ten_nh, ghi_chu, han_tt, tk, 
				nh_kh1, nh_kh2, nh_kh3, ma_thck,ma_td1,ma_td2,ma_td3,
				date, time, [user_id], date0, time0, [user_id0], [status], [user_name], [user_name0])
	SELECT ma_kh, ten_kh, ten_kh2, ten_kh3, ma_so_thue, 
				dia_chi, dien_thoai, fax, e_mail, 
				doi_tac, ong_ba, tinh_thanh, ma_tra_cuu,
				ten_bp, tk_nh, ten_nh, ghi_chu, han_tt, tk, 
				nh_kh1, nh_kh2, nh_kh3, ma_thck,ma_td1,ma_td2,ma_td3,
				@Today, @Now, @User_id, @Today, @Now, @User_id, '1', @User_name, @User_name
			FROM dmkhimex
	
	Exec [SMDM_UPDATE_SEARCH] 'dmkh', 'v_dmkh', 'ma_kh'
	DELETE dmkhimex 
	
end

GO


