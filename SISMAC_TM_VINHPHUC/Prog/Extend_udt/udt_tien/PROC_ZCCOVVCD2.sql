IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'PROC_ZCCOVVCD2' AND type = 'P')
 DROP PROCEDURE [PROC_ZCCOVVCD2]

GO
--udt_para_ma_dm
CREATE PROCEDURE [dbo].[PROC_ZCCOVVCD2] 
(
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Du_kh_yn int,
	@Condition nvarchar(max),
	@kieu_xem int = 0
)
as
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @m_ngay_dau_nam udt_ngay_ct,@M_Ngay_ky1 udt_ngay_ct;
	DECLARE @Year udt_nam
	SET @m_ngay_dau_nam=[dbo].[GetStartDate](@StartDate);
	SET @Year = YEAR(@m_ngay_dau_nam)
	SELECT @M_Ngay_ky1 = ngay_ky1
	FROM dmstt;
			
			;WITH CTE
			AS
			(
				SELECT ma_vv, ma_vv_me, CAST(ma_vv as NVARCHAR(MAX)) as chacon, CAST(0 as INT) as bac_vv FROM dmvv WHERE ISNULL(ma_vv_me, '') = ''
				UNION ALL
				SELECT b.ma_vv, b.ma_vv_me, b.ma_vv + a.chacon, a.bac_vv + 1 FROM CTE a JOIN dmvv b ON a.ma_vv = b.ma_vv_me
			)
			SELECT * INTO #Listvvchacon FROM CTE
	
			
	SET @condition = @condition + ' AND ma_vv != '''''
	Declare @cmd nvarchar(MAX)
	
	Declare @ntNo_dk udt_tien,@ntCo_dk udt_tien,@ntNo_dk_nt udt_tien_nt,
					@ntCo_dk_nt udt_tien_nt, @ntNo_ck udt_tien,@ntCo_ck udt_tien,
					@ntNo_ck_nt udt_tien_nt, @ntCo_ck_nt udt_tien_nt,
					@ntPs_no udt_tien, @ntPs_co udt_tien, @ntPs_no_nt udt_tien_nt, @ntPs_co_nt udt_tien_nt;
	Declare @nDu_dau_ky udt_tien, @nDu_dau_ky_nt udt_tien_nt
					
			--Tính đầu kỳ
	select 0 as a into #tDau_Nam
	set @cmd ='
	Select	tk,
			ma_vv,
			ma_kh,
			du_no00 AS no_dk,
			du_no_nt00 AS no_dk_nt,
			du_co00 AS co_dk,
			du_co_nt00 AS co_dk_nt 
			INTO #tDau_nam_tmp
		From v_CDVV
		Where ' + @Condition + ' AND nam = ' + CAST(@year as CHAR(4)) +
		';exec CopyColumnFromTable ''#tDau_nam_tmp'', ''#tDau_nam'' ;drop table #tDau_nam_tmp;';
	
	print (@cmd)
	exec (@cmd)				
	
	select 0 as a into #tDu_dau
	set @cmd = '
	Select MAX(tk) as tk,
			ma_vv,
			ma_kh,
			SUM(ps_no) as no_dk,
			SUM(ps_co) as co_dk,
			SUM(ps_no_nt) as no_dk_nt,
			SUM(ps_co_nt) as co_dk_nt
		Into #tDu_dau_tmp		
		From v_ct00
		Where ' + @Condition + ' AND ngay_ct >= ''' + CONVERT(char(8),@M_Ngay_ky1,112) + ''' AND ngay_ct BETWEEN ''' + CONVERT(char(8),@m_ngay_dau_nam,112) + ''' AND ''' + CONVERT(char(8),cast(@StartDate as smalldatetime) - 1, 112) + '''
		Group By ma_vv, ma_kh
		;exec CopyColumnFromTable ''#tDu_dau_tmp'', ''#tDu_dau'' ;drop table #tDu_dau_tmp;';
	
	print (@cmd)
	exec (@cmd)
	 	
	Insert into #tDu_dau(tk,ma_vv,ma_kh,no_dk,no_dk_nt,co_dk,co_dk_nt) select tk,ma_vv,ma_kh,no_dk,no_dk_nt,co_dk,co_dk_nt from #tDau_Nam
	
	--Tính phát sinh
	SELECT 0 as a INTO #tPhatSinh
	set @cmd = '			
	Select MAX(tk) as tk,
			ma_vv,
			ma_kh,			
			isnull((select udt_tien from udt where 1=0),0) as no_dk,
			isnull((select udt_tien from udt where 1=0),0) as co_dk,
			isnull((select udt_tien_nt from udt where 1=0),0) as no_dk_nt,
			isnull((select udt_tien_nt from udt where 1=0),0) as co_dk_nt,
			SUM(ps_no) as ps_no,
			SUM(ps_co) as ps_co,
			SUM(ps_no_nt) as ps_no_nt,
			SUM(ps_co_nt) as ps_co_nt
		Into #tPhatSinh_Tmp
		From v_ct00		
		Where ' + @Condition + ' AND ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + '''
		Group by ma_vv, ma_kh
		;exec CopyColumnFromTable ''#tPhatSinh_Tmp'', ''#tPhatSinh'' ;drop table #tPhatSinh_tmp;'
		
		print (@cmd)
		exec (@cmd)
		
		insert into #tPhatSinh(tk,ma_vv,ma_kh,no_dk,co_dk,no_dk_nt,co_dk_nt)
			Select tk,ma_vv,ma_kh,isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0) From #tDu_dau		
	
	-----------------------------------
	--CHI TIẾT KHÁCH HÀNG THEO VỤ VIỆC
	-----------------------------------
	IF(@Du_kh_yn = 0 OR @Du_kh_yn = 2)
	BEGIN
		--Tính đầu kỳ
		
			Select MAX(tk) as tk,
					ma_vv,
					isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv_me,
					isnull((select udt_ma_kh from udt where 1=0),'') as ma_kh,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv2,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
					CAST(NULL as NVARCHAR(MAX)) as chacon,
					CAST(NULL as INT) as bac_vv,
					SUM(isnull(no_dk,0)) as no_dk,
					SUM(isnull(co_dk,0)) as co_dk,
					SUM(isnull(no_dk_nt,0)) as no_dk_nt,
					SUM(isnull(co_dk_nt,0)) as co_dk_nt,
					SUM(isnull(ps_no,0)) AS ps_no,
					SUM(isnull(ps_co,0)) AS ps_co,
					SUM(isnull(ps_no_nt,0)) AS ps_no_nt,
					SUM(isnull(ps_co_nt,0)) AS ps_co_nt,
					isnull((select ps_no from #tphatsinh where 1=0),0) as no_ck,
					isnull((select ps_co from #tphatsinh where 1=0),0) as co_ck,
					isnull((select ps_no_nt from #tphatsinh where 1=0),0) as no_ck_nt,
					isnull((select ps_co_nt from #tphatsinh where 1=0),0) as co_ck_nt,
					'1' as fsort,
					'5' as ftage,
					cast('' as varchar(160)) as treesort,
					cast('' as varchar(100)) as ftag
				Into #tarbcqtcdvv
				From #tphatsinh
				Group By ma_vv
				Order by ma_vv		
--select '___tarbcqtcdvv' as tarbcqtcdvv, * from #tarbcqtcdvv
			Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
				From #tarbcqtcdvv a, dmvv b
				where a.ma_vv= b.ma_vv
			
			--Update a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
			--	From #tarbcqtcdvv a, dmkh b
			--	where a.ma_kh = b.ma_kh
			If(@Du_kh_yn = 2)
			Begin
				Select MAX(tk) as tk,
						ma_vv,
						ma_kh,
						isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
						isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
						CAST(NULL as NVARCHAR(MAX)) as chacon,
						CAST(NULL as INT) as bac_vv,
						SUM(no_dk) as no_dk,
						SUM(co_dk) as co_dk,
						SUM(no_dk_nt) as no_dk_nt,
						SUM(co_dk_nt) as co_dk_nt,
						SUM(ps_no) as ps_no,
						SUM(ps_co) as ps_co,
						SUM(ps_no_nt) as ps_no_nt,
						SUM(ps_co_nt) as ps_co_nt,
						isnull((select ps_no from #tPhatSinh where 1=0),0) as no_ck,
						ISNULL((select ps_co from #tPhatSinh where 1=0),0) as co_ck,
						isnull((select ps_no_nt from #tPhatSinh where 1=0),0) as no_ck_nt,
						ISNULL((select ps_co_nt from #tPhatSinh where 1=0),0) as co_ck_nt,
						'5' as ftage,
						CAST('' as varchar(160)) as treesort,
						'2' as fsort
					Into #tarbcqtcdvvAdd
					From #tPhatSinh
					Group by ma_vv, ma_kh
					Order by ma_vv,ma_kh
				
				Update 	a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
					From #tarbcqtcdvvAdd a, dmkh b	
					where a.ma_kh = b.ma_kh
				
				Insert into #tarbcqtcdvv(tk,ma_vv,ma_vv_me,ma_kh,ten_vv,ten_vv2,ten_kh,ten_kh2,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,fsort,ftage,treesort)
					select tk,ma_vv,'',ma_kh,'','',ten_kh,ten_kh2,isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),isnull(no_ck,0),isnull(co_ck,0),isnull(no_ck_nt,0),isnull(co_ck_nt,0),fsort,ftage,treesort from #tarbcqtcdvvAdd
			End	--(@Du_kh_yn = 2)
--select '#tarbcqtcdvv000' as tarbcqtcdvv, * from #tarbcqtcdvv				
				--Gán tên
				Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2,a.ma_vv_me = b.ma_vv_me,
						no_dk = no_dk - co_dk, no_dk_nt = no_dk_nt - co_dk_nt
					From #tarbcqtcdvv a, dmvv b
					where a.ma_vv = b.ma_vv
						
										
				Update #tarbcqtcdvv set co_dk = - no_dk Where no_dk <= 0
				Update #tarbcqtcdvv set co_dk_nt = - no_dk_nt where no_dk_nt <= 0				
				Update #tarbcqtcdvv set no_dk = 0 where no_dk < 0
				Update #tarbcqtcdvv set co_dk = 0 where no_dk > 0
				Update #tarbcqtcdvv set no_dk_nt = 0 where no_dk_nt < 0
				Update #tarbcqtcdvv set co_dk_nt = 0 where no_dk_nt > 0
				
				Update #tarbcqtcdvv set no_ck = isnull(no_dk - co_dk + ps_no - ps_co,0),
					co_ck = isnull(co_dk - no_dk - ps_no + ps_co,0),
					no_ck_nt = isnull(no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt,0),
					co_ck_nt = isnull(co_dk_nt - no_dk_nt - ps_no_nt + ps_co_nt,0)
					
				Update #tarbcqtcdvv set no_ck = 0 where no_ck < 0
				Update #tarbcqtcdvv set no_ck_nt = 0 where no_ck_nt < 0
				Update #tarbcqtcdvv set co_ck = 0 where co_ck < 0
				Update #tarbcqtcdvv set co_ck_nt = 0 where co_ck_nt < 0
				
				-- Thêm các bản ghi vào đầu và cuối
--select '#tarbcqtcdvv' as tarbcqtcdvv, * from #tarbcqtcdvv		
				select @ntNo_dk	= SUM(isnull(no_dk,0)), @ntCo_dk = SUM(isnull(co_dk,0)), @ntNo_dk_nt = SUM(isnull(no_dk_nt,0)),
						@ntco_dk_nt = SUM(isnull(co_dk_nt,0)), @ntno_ck = SUM(isnull(no_ck,0)), @ntco_ck = SUM(isnull(co_ck,0)),
						@ntno_ck_nt = SUM(isnull(no_ck_nt,0)), @ntco_ck_nt = SUM(isnull(co_ck_nt,0)),
						@ntps_no = SUM(isnull(ps_no,0)), @ntps_co = SUM(isnull(ps_co,0)), @ntPs_no_nt = SUM(isnull(ps_no_nt,0)),					
						@ntPs_co_nt = SUM(isnull(ps_co_nt,0)) 
						From #tarbcqtcdvv
						where fsort = '1'
										
			
				Set @nDu_dau_ky = ABS(@ntNo_dk - @ntCo_dk)
				set @nDu_dau_ky_nt = ABS(@ntNo_dk_nt - @ntCo_dk_nt)
				
				--insert into #tarbcqtcdvv (ma_vv_me,ma_kh,ten_kh,ten_kh2,ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage,fsort)
				--	values('','',N'Tổng cộng','Total','','',@ntNo_dk,@ntCo_dk,@ntno_dk_nt,@ntCo_dk_nt,@ntNo_ck,@ntCo_ck,@ntNo_ck_nt,@ntCo_ck_nt,@ntps_no,@ntPs_co,@ntPs_no,@ntPs_no_nt,'1','0')
					
				select ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage
				into #tTongCongvv
				from #tarbcqtcdvv where 1=0
				
			--if(@ntNo_ck - @ntco_ck > 0)
			--	Set @ntNo_ck = @ntNo_ck - @ntCo_ck						
			--if(@ntCo_ck - @ntNo_ck > 0)
			--	Set @ntCo_ck = @ntCo_ck - @ntNo_ck				
			--if(@ntNo_ck_nt - @ntco_ck_nt > 0)
			--	Set @ntNo_ck_nt = @ntNo_ck_nt - @ntCo_ck_nt			
			--if(@ntCo_ck_nt - @ntNo_ck_nt > 0)
			--	Set @ntCo_ck_nt = @ntCo_ck_nt - @ntNo_ck_nt
				
			--if(@ntNo_ck - @ntco_ck < 0)
			--	Set @ntNo_ck = 0						
			--if(@ntCo_ck - @ntNo_ck < 0)
			--	Set @ntCo_ck = 0				
			--if(@ntNo_ck_nt - @ntco_ck_nt < 0)
			--	Set @ntNo_ck_nt = 0			
			--if(@ntCo_ck_nt - @ntNo_ck_nt < 0)
			--	Set @ntCo_ck_nt = 0
			
			
			insert into #tTongCongvv (ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage)
				values (N'Tổng cộng:','Total:',ISNULL(@ntNo_dk,0) , ISNULL(@ntCo_dk,0) , ISNULL(@ntno_dk_nt,0) , ISNULL(@ntCo_dk_nt,0) , ISNULL(@ntNo_ck,0) , ISNULL(@ntCo_ck,0) , ISNULL(@ntNo_ck_nt,0) , ISNULL(@ntCo_ck_nt,0) , ISNULL(@ntps_no,0) , ISNULL(@ntPs_co,0) , ISNULL(@ntPs_no_nt,0) , ISNULL(@ntPs_co_nt,0),'1')				
				
			select 'as' a, * from 	#tTongCongvv
			
			

		UPDATE a SET chacon = b.chacon, bac_vv = CASE WHEN a.ftage = 5 THEN b.bac_vv ELSE 0 END
			FROM #tarbcqtcdvv a JOIN #Listvvchacon b ON a.ma_vv = b.ma_vv
				
				Delete #tarbcqtcdvv Where IsNull(no_dk, 0) = 0 and IsNUll(co_dk, 0) = 0 
								  and IsNUll(ps_no, 0) = 0 and IsNUll(ps_co, 0) = 0
								  and IsNUll(no_ck, 0) = 0 and IsNUll(co_ck, 0) = 0
				
				--xu ly sap xep F11
				if @Du_kh_yn = 0 and @kieu_xem = 1
				Begin
					Select  ma_vv_me, Max(ten_vv) as ten_vv, MAX(ten_vv2) as ten_vv2,
							SUM(isnull(no_dk,0)) as no_dk,		 SUM(isnull(co_dk,0)) as co_dk, 
							SUM(isnull(no_dk_nt,0)) as no_dk_nt, SUM(isnull(co_dk_nt,0)) as co_dk_nt,  
							SUM(isnull(no_ck,0)) as no_ck,		 SUM(isnull(co_ck,0)) as co_ck,
							SUM(isnull(no_ck_nt,0)) as no_ck_nt, SUM(isnull(co_ck_nt,0)) as co_ck_nt,
							SUM(isnull(ps_no,0)) as ps_no,		 SUM(isnull(ps_co,0)) as ps_co,  
							SUM(isnull(ps_no_nt,0)) as ps_no_nt, SUM(isnull(ps_co_nt,0)) as ps_co_nt 
					Into #tarbcqtcdvv_me
					From #tarbcqtcdvv
					Where IsNull(ma_vv_me, '') <> ''
					Group by ma_vv_me

					Update a Set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
					From #tarbcqtcdvv_me a left join dmvv b on a.ma_vv_me = b.ma_vv
					
					Update #tarbcqtcdvv Set ftag = Case When IsNull(ma_vv_me, '') <> '' Then '1' Else '0' End
					
					Insert into #tarbcqtcdvv(tk,ma_vv,ma_vv_me,ma_kh,ten_vv,ten_vv2,ten_kh,ten_kh2,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,fsort,ftage,treesort, ftag)
					select '',ma_vv_me,'','',ten_vv,ten_vv2,'','',isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),isnull(no_ck,0),isnull(co_ck,0),isnull(no_ck_nt,0),isnull(co_ck_nt,0),'1','5','', '0' 
					from #tarbcqtcdvv_me

					--Select '111 #tarbcqtcdvv_me', * From #tarbcqtcdvv_me
					
				End
				
				select ROW_NUMBER() OVER(ORDER BY a.ftage, a.ma_vv,a.fsort,a.ftag) as stt,  a.*,
						b.ma_vv_me, b.nh_vv1, b.nh_vv2, b.nh_vv3
					from #tarbcqtcdvv a LEFT JOIN dmvv b ON a.ma_vv = b.ma_vv
					order by a.ftage, a.ma_vv,a.fsort,a.ftag
		END
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		----------------------------------------
		--CHI TIẾT VỤ VIỆC THEO KHÁCH HÀNG
		----------------------------------------
		ELSE
		BEGIN	
		Select MAX(tk) as tk,
				ma_vv,
				ma_kh,
				isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv_me,				
				isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv,
				isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv2,
				isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
				isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
				CAST(NULL as NVARCHAR(MAX)) as chacon,
				CAST(NULL as INT) as bac_vv,
				SUM(isnull(no_dk,0)) as no_dk,
				SUM(isnull(co_dk,0)) as co_dk,
				SUM(isnull(no_dk_nt,0)) as no_dk_nt,
				SUM(isnull(co_dk_nt,0)) as co_dk_nt,
				SUM(isnull(ps_no,0)) AS ps_no,
				SUM(isnull(ps_co,0)) AS ps_co,
				SUM(isnull(ps_no_nt,0)) AS ps_no_nt,
				SUM(isnull(ps_co_nt,0)) AS ps_co_nt,
				isnull((select ps_no from #tphatsinh where 1=0),0) as no_ck,
				isnull((select ps_co from #tphatsinh where 1=0),0) as co_ck,
				isnull((select ps_no_nt from #tphatsinh where 1=0),0) as no_ck_nt,
				isnull((select ps_co_nt from #tphatsinh where 1=0),0) as co_ck_nt,
				'2' as fsort,
				'5' as ftage,
				cast('' as varchar(160)) as treesort,
				cast('' as varchar(100)) as ftag
			Into #tarbcqtcdvv_kh
			From #tphatsinh
			Group By ma_vv,ma_kh
			Order by ma_vv,ma_kh		
					
		Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2,
				a.ma_vv_me = b.ma_vv_me
			From #tarbcqtcdvv_kh a, dmvv b
			where a.ma_vv = b.ma_vv
			
		Update #tarbcqtcdvv_kh set ten_vv = '    ' + ten_vv, ten_vv2 = '    ' + ten_vv2
		----------------		
		
			--Gán tên
			Update a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2,
					no_dk = no_dk - co_dk,no_dk_nt = no_dk_nt - co_dk_nt
				From #tarbcqtcdvv_kh a, dmkh b
				where a.ma_kh = b.ma_kh
			
			Update #tarbcqtcdvv_kh set co_dk = - no_dk Where no_dk <= 0
			Update #tarbcqtcdvv_kh set co_dk_nt = - no_dk_nt where no_dk_nt <= 0				
			Update #tarbcqtcdvv_kh set no_dk = 0 where no_dk < 0
			Update #tarbcqtcdvv_kh set co_dk = 0 where no_dk > 0
			Update #tarbcqtcdvv_kh set no_dk_nt = 0 where no_dk_nt < 0
			Update #tarbcqtcdvv_kh set co_dk_nt = 0 where no_dk_nt > 0
			
			Update #tarbcqtcdvv_kh set no_ck = isnull(no_dk - co_dk + ps_no - ps_co,0),
				co_ck = isnull(co_dk - no_dk - ps_no + ps_co,0),
				no_ck_nt = isnull(no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt,0),
				co_ck_nt = isnull(co_dk_nt - no_dk_nt - ps_no_nt + ps_co_nt,0)
				
			Update #tarbcqtcdvv_kh set no_ck = 0 where no_ck < 0
			Update #tarbcqtcdvv_kh set no_ck_nt = 0 where no_ck_nt < 0
			Update #tarbcqtcdvv_kh set co_ck = 0 where co_ck < 0
			Update #tarbcqtcdvv_kh set co_ck_nt = 0 where co_ck_nt < 0
			
			
				
				Select MAX(tk) as tk, ma_kh,
					isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv,
					isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv_me,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv2,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
					CAST(NULL as NVARCHAR(MAX)) as chacon,
					CAST(NULL as INT) as bac_vv,
					SUM(no_dk) as no_dk,
					SUM(co_dk) as co_dk,
					SUM(no_dk_nt) as no_dk_nt,
					SUM(co_dk_nt) as co_dk_nt,
					SUM(ps_no) as ps_no,
					SUM(ps_co) as ps_co,
					SUM(ps_no_nt) as ps_no_nt,
					SUM(ps_co_nt) as ps_co_nt,	
					SUM(no_ck)as no_ck,
					SUM(co_ck) as co_ck,
					SUM(no_ck_nt) as no_ck_nt,
					SUM(co_ck_nt) as co_ck_nt,
					'5' as ftage,
					CAST('' as varchar(160)) as treesort,
					'1' as fsort,
					CAST ('' as varchar(100)) as ftag
				Into #tarbcqtcdvv_khAdd
				From #tarbcqtcdvv_kh
				Group by  ma_kh
				Order by ma_kh
				
				--update #tarbcqtcdvv_khAdd set ma_vv = ma_kh, ten_vv = ten_kh, ten_vv2 = ten_kh2
				Insert into #tarbcqtcdvv_kh(tk,ma_vv,ma_vv_me,ma_kh,ten_vv,ten_vv2,ten_kh,ten_kh2,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,fsort,ftage,treesort)
				select tk,ma_vv,'',ma_kh,'','',ten_kh,ten_kh2,isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0),isnull(ps_no,0),isnull(ps_co,0),isnull(ps_no_nt,0),isnull(ps_co_nt,0),isnull(no_ck,0),isnull(co_ck,0),isnull(no_ck_nt,0),isnull(co_ck_nt,0),fsort,ftage,treesort from #tarbcqtcdvv_khAdd
			
			--bù trừ
			update #tarbcqtcdvv_kh set no_dk = no_dk - co_dk, no_dk_nt = no_dk_nt - co_dk_nt, no_ck = no_ck - co_ck, co_ck_nt = no_ck_nt - co_ck_nt
			update #tarbcqtcdvv_kh set co_dk = case when no_dk < 0 then - no_dk else 0 end,									
									co_dk_nt = case when no_dk_nt < 0 then - no_dk_nt else 0 end,
									no_dk = case when no_dk < 0 then 0 else no_dk end,
									no_dk_nt = case when no_dk_nt < 0 then 0 else no_dk_nt end,
									co_ck = case when no_ck < 0 then - no_ck else 0 end,
									co_ck_nt = case when no_ck_nt < 0 then -no_ck_nt else 0 end,
									no_ck = case when no_ck < 0 then 0 else no_ck end,
									no_ck_nt = case when no_ck_nt < 0 then 0 else no_ck_nt end
			--Cap nhật tên
			Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2, a.ma_vv_me = b.ma_vv_me
				From #tarbcqtcdvv_kh a, dmvv b
				Where a.ma_vv = b.ma_vv
			Update a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
				From #tarbcqtcdvv_kh a, dmkh b
				Where a.ma_kh = b.ma_kh
				
			----------------		
			-- Thêm các bản ghi vào đầu và cuối
			--select '######aaa',* from #tarbcqtcdvv_kh	
			select @ntNo_dk	= isnull(SUM(no_dk),0), @ntCo_dk = isnull(SUM(co_dk),0), @ntNo_dk_nt = isnull(SUM(no_dk_nt),0),
					@ntco_dk_nt = isnull(SUM(co_dk_nt),0), @ntno_ck = isnull(SUM(no_ck),0), @ntco_ck = isnull(SUM(co_ck),0),
					@ntno_ck_nt = isnull(SUM(no_ck_nt),0), @ntco_ck_nt = isnull(SUM(co_ck_nt),0),
					@ntps_no = isnull(SUM(ps_no),0), @ntps_co = isnull(SUM(ps_co),0), @ntPs_no_nt = isnull(SUM(ps_no_nt),0),					
					@ntPs_co_nt = isnull(SUM(ps_co_nt),0) 
					From #tarbcqtcdvv_kh
					where fsort = '1'
			--select '####',@ntNo_dk as no_dk,@ntCo_dk as co_dk, @ntNo_dk_nt as No_dk_nt,@ntco_dk_nt as co_dk_nt, @ntno_ck as no_ck, @ntco_ck as co_ck,
			--	@ntno_ck_nt as no_ck_nt, @ntco_ck_nt as co_ck_nt, @ntps_no as ps_co, @ntps_co as ps_co, @ntPs_no_nt as ps_no_nt, @ntPs_co_nt as ps_no_nt
			Set @nDu_dau_ky = ABS(@ntNo_dk - @ntCo_dk)
			set @nDu_dau_ky_nt = ABS(@ntNo_dk_nt - @ntCo_dk_nt)
			
			Update #tarbcqtcdvv_kh Set ma_vv = ma_kh, ten_vv = ten_kh, ten_vv2 = ten_kh2 where ma_vv = ''
			
			select ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage
				into #tTongCong
				from #tarbcqtcdvv_kh where 1=0
			
			--if(@ntNo_ck - @ntco_ck > 0)
			--	Set @ntNo_ck = @ntNo_ck - @ntCo_ck						
			--if(@ntCo_ck - @ntNo_ck > 0)
			--	Set @ntCo_ck = @ntCo_ck - @ntNo_ck				
			--if(@ntNo_ck_nt - @ntco_ck_nt > 0)
			--	Set @ntNo_ck_nt = @ntNo_ck_nt - @ntCo_ck_nt			
			--if(@ntCo_ck_nt - @ntNo_ck_nt > 0)
			--	Set @ntCo_ck_nt = @ntCo_ck_nt - @ntNo_ck_nt
				
			--if(@ntNo_ck - @ntco_ck < 0)
			--	Set @ntNo_ck = 0						
			--if(@ntCo_ck - @ntNo_ck < 0)
			--	Set @ntCo_ck = 0				
			--if(@ntNo_ck_nt - @ntco_ck_nt < 0)
			--	Set @ntNo_ck_nt = 0			
			--if(@ntCo_ck_nt - @ntNo_ck_nt < 0)
			--	Set @ntCo_ck_nt = 0
				
			insert into #tTongCong (ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage)
				values(N'Tổng cộng:','Total:',@ntNo_dk,@ntCo_dk,@ntno_dk_nt,@ntCo_dk_nt,@ntNo_ck,@ntCo_ck,@ntNo_ck_nt,@ntCo_ck_nt,@ntps_no,@ntPs_co,@ntPs_no_nt,@ntPs_co_nt,'1')
				
			select 'ccc', * from 	#tTongCong


		UPDATE a SET chacon = b.chacon, bac_vv = CASE WHEN a.ftage = 5 THEN b.bac_vv ELSE 0 END
			FROM #tarbcqtcdvv_kh a JOIN #Listvvchacon b ON a.ma_vv = b.ma_vv

			Delete #tarbcqtcdvv_kh Where IsNull(no_dk, 0) = 0 and IsNUll(co_dk, 0) = 0 
							  and IsNUll(ps_no, 0) = 0 and IsNUll(ps_co, 0) = 0
							  and IsNUll(no_ck, 0) = 0 and IsNUll(co_ck, 0) = 0

			select 'ddd', * from #tarbcqtcdvv_kh 
				order by ftage, ma_kh, ftag,fsort		
		
		END
END

