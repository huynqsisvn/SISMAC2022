IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'PROC_ZCCOVVCD3' AND type = 'P')
 DROP PROCEDURE [PROC_ZCCOVVCD3]

GO


 CREATE PROCEDURE [dbo].[PROC_ZCCOVVCD3]
(
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Du_kh_yn int,
	@Condition nvarchar(max)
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
	
	Declare @cmd nvarchar(MAX)
	
	Declare @ntNo_dk udt_tien,@ntCo_dk udt_tien,@ntNo_dk_nt udt_tien_nt,
					@ntCo_dk_nt udt_tien_nt, @ntNo_ck udt_tien,@ntCo_ck udt_tien,
					@ntNo_ck_nt udt_tien_nt, @ntCo_ck_nt udt_tien_nt,
					@ntPs_no udt_tien, @ntPs_co udt_tien, @ntPs_no_nt udt_tien_nt, @ntPs_co_nt udt_tien_nt;
	Declare @nDu_dau_ky udt_tien, @nDu_dau_ky_nt udt_tien_nt
					
			--Tính đầu kỳ
	Select	a.*
			INTO #tDau_nam_tmp_all
		From v_CDVV a, v_dmtk b
		Where a.tk = b.tk AND b.tk_cn = 1
		
	select @Condition = @Condition + ' AND isnull(rtrim(ma_kh),'''') <> ''''' 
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
		From #tDau_nam_tmp_all
		Where ' + @Condition + ' AND nam = ' + CAST(@year as CHAR(4)) +
		';exec CopyColumnFromTable ''#tDau_nam_tmp'', ''#tDau_nam'' ;drop table #tDau_nam_tmp';

	print (@cmd)
	exec (@cmd)				
	
	select a.*
		into #tDu_dau_tmp_all
		from v_ct00 a, v_dmtk b
		where a.tk = b.tk AND b.tk_cn = 1
		
		
	select 0 as a into #tDu_dau
	set @cmd = '
	Select tk,
			ma_vv,
			ma_kh,
			SUM(ps_no) as no_dk,
			SUM(ps_co) as co_dk,
			SUM(ps_no_nt) as no_dk_nt,
			SUM(ps_co_nt) as co_dk_nt
		Into #tDu_dau_tmp		
		From #tDu_dau_tmp_all
		Where ' + @Condition + ' AND ngay_ct >= ''' + CONVERT(char(8),@M_Ngay_ky1,112) + ''' AND ngay_ct BETWEEN ''' + CONVERT(char(8),@m_ngay_dau_nam,112) + 
		''' AND ''' + CONVERT(char(8),cast(@StartDate as smalldatetime) - 1, 112) + '''	
		Group By tk, ma_vv, ma_kh
		;exec CopyColumnFromTable ''#tDu_dau_tmp'', ''#tDu_dau'' ;drop table #tDu_dau_tmp;';
	
	print (@cmd)
	exec (@cmd)

	Insert into #tDu_dau(tk,ma_vv,ma_kh,no_dk,co_dk,no_dk_nt,co_dk_nt) select tk,ma_vv,ma_kh,no_dk,co_dk,no_dk_nt,co_dk_nt from #tDau_Nam
	
	--Tính phát sinh
	
	select a.*
		into #tPhatSinh_Tmp_all
		from v_ct00	a, v_dmtk b	
		where a.tk = b.tk AND b.tk_cn = 1
		
	SELECT 0 as a INTO #tPhatSinh
	set @cmd = '			
	Select tk,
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
		From #tPhatSinh_Tmp_all
		Where ' + @Condition + ' AND ngay_ct BETWEEN ''' + @StartDate + ''' AND ''' + @EndDate + '''
		Group by tk, ma_vv, ma_kh
		;exec CopyColumnFromTable ''#tPhatSinh_Tmp'', ''#tPhatSinh'' ;drop table #tPhatSinh_tmp;'
		
		print (@cmd)
		exec (@cmd)
		insert into #tPhatSinh(tk,ma_vv,ma_kh,no_dk,co_dk,no_dk_nt,co_dk_nt)
			Select tk,ma_vv,ma_kh,isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0) From #tDu_dau		
				
		--Tính đầu kỳ

			Select CAST(NULL AS INT) as stt, CAST(0 as int) as tag,
					tk,ma_vv,
					isnull((select udt_ma_vv from udt where 1=0),'') as ma_vv_me,
					isnull((select udt_ma_kh from udt where 1=0),'') as ma_kh,
					MAX(ma_kh) as  ma_kh_tmp,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_vv2,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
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
				Group By tk, ma_vv
				Order by tk, ma_vv		
						
			Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2
				From #tarbcqtcdvv a, dmvv b
				where a.ma_vv= b.ma_vv
				
			--Update a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
			--	From #tarbcqtcdvv a, dmkh b
			--	where a.ma_kh = b.ma_kh
			
			If(@Du_kh_yn = 0)
			Begin
				Select ROW_NUMBER() OVER(PARTITION BY Ma_vv ORDER BY ma_vv,tk, ma_kh) as stt,CAST(1 as int) as tag,
						tk,ma_vv,ma_kh as ma_kh,ma_kh as ma_kh_tmp,
						isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh,
						isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_kh2,
						SUM(isnull(no_dk,0)) as no_dk,
						SUM(isnull(co_dk,0)) as co_dk,
						SUM(isnull(no_dk_nt,0)) as no_dk_nt,
						SUM(isnull(co_dk_nt,0)) as co_dk_nt,
						SUM(isnull(ps_no,0)) as ps_no,
						SUM(isnull(ps_co,0)) as ps_co,
						SUM(isnull(ps_no_nt,0)) as ps_no_nt,
						SUM(isnull(ps_co_nt,0)) as ps_co_nt,
						isnull((select ps_no from #tPhatSinh where 1=0),0) as no_ck,
						ISNULL((select ps_co from #tPhatSinh where 1=0),0) as co_ck,
						isnull((select ps_no_nt from #tPhatSinh where 1=0),0) as no_ck_nt,
						ISNULL((select ps_co_nt from #tPhatSinh where 1=0),0) as co_ck_nt,
						'5' as ftage,
						CAST('' as varchar(160)) as treesort,
						'2' as fsort
					Into #tarbcqtcdvvAdd
					From #tPhatSinh
					Group by tk, ma_vv,ma_kh
					Order by tk, ma_vv,ma_kh
				
				Update 	a set a.ten_kh = b.ten_kh, a.ten_kh2 = b.ten_kh2
					From #tarbcqtcdvvAdd a, dmkh b	
					where a.ma_kh = b.ma_kh
					
				--DELETE #tarbcqtcdvv
				--sua theo 137569746
				Insert into #tarbcqtcdvv(stt, tag,tk,ma_vv,ma_vv_me,ma_kh,ma_kh_tmp,ten_vv,ten_vv2,ten_kh,ten_kh2,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,fsort,ftage,treesort)
					select stt, tag,tk,ma_vv,'',ma_kh,ma_kh_tmp,'','',ten_kh,ten_kh2,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,fsort,ftage,treesort from #tarbcqtcdvvAdd
			End	
				
				
				--Gán tên
				Update a set a.ten_vv = b.ten_vv, a.ten_vv2 = b.ten_vv2,a.ma_vv_me = b.ma_vv_me,
						no_dk = isnull(no_dk - co_dk,0), no_dk_nt = isnull(no_dk_nt - co_dk_nt,0)
					From #tarbcqtcdvv a, dmvv b
					where a.ma_vv = b.ma_vv
			If(@Du_kh_yn = 0)
			BEGIN
				UPDATE #tarbcqtcdvv
				SET ten_kh = ten_vv,
					ten_kh2 = ten_vv2,
					ma_kh = ma_vv
				WHERE fsort = 1
			END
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
				
				select @ntNo_dk	= isnull(SUM(no_dk),0), @ntCo_dk = isnull(SUM(co_dk),0), @ntNo_dk_nt = isnull(SUM(no_dk_nt),0),
						@ntco_dk_nt = isnull(SUM(co_dk_nt),0), @ntno_ck = isnull(SUM(no_ck),0), @ntco_ck = isnull(SUM(co_ck),0),
						@ntno_ck_nt = isnull(SUM(no_ck_nt),0), @ntco_ck_nt = isnull(SUM(co_ck_nt),0),
						@ntps_no = isnull(SUM(ps_no),0), @ntps_co = isnull(SUM(ps_co),0), @ntPs_no_nt = isnull(SUM(ps_no_nt),0),					
						@ntPs_co_nt = isnull(SUM(ps_co_nt),0) 
						From #tarbcqtcdvv
						where fsort = '1'
										
			DELETE #tarbcqtcdvv 
				WHERE ISNULL(no_dk, 0) = 0 AND ISNULL(co_dk, 0) = 0
					AND ISNULL(no_dk_nt, 0) = 0 AND ISNULL(co_dk_nt, 0) = 0
					AND ISNULL(no_ck, 0) = 0 AND ISNULL(co_ck, 0) = 0
					AND ISNULL(no_ck_nt, 0) = 0 AND ISNULL(co_ck_nt, 0) = 0
					AND ISNULL(ps_no, 0) = 0 AND ISNULL(ps_co, 0) = 0
					AND ISNULL(ps_no_nt, 0) = 0 AND ISNULL(ps_co_nt, 0) = 0
			
				--Set @nDu_dau_ky = ABS(@ntNo_dk - @ntCo_dk)
				--set @nDu_dau_ky_nt = ABS(@ntNo_dk_nt - @ntCo_dk_nt)
				
				--insert into #tarbcqtcdvv (ma_vv_me,ma_kh,ten_kh,ten_kh2,ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage,fsort)
				--	values('','',N'Tổng cộng','Total','','',@ntNo_dk,@ntCo_dk,@ntno_dk_nt,@ntCo_dk_nt,@ntNo_ck,@ntCo_ck,@ntNo_ck_nt,@ntCo_ck_nt,@ntps_no,@ntPs_co,@ntPs_no,@ntPs_no_nt,'1','0')
					
				select ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage
				into #tTongCongvv
				from #tarbcqtcdvv where 1=0
			insert into #tTongCongvv (ten_vv,ten_vv2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage)
				values (N'Tổng cộng:','Total:',@ntNo_dk,@ntCo_dk,@ntno_dk_nt,@ntCo_dk_nt,@ntNo_ck,@ntCo_ck,@ntNo_ck_nt,@ntCo_ck_nt,@ntps_no,@ntPs_co,@ntPs_no_nt,@ntPs_co_nt,'1')				
				
			select * from 	#tTongCongvv
				
			select  a.*, b.ma_vv_me, b.nh_vv1, b.nh_vv2, b.nh_vv3 
				from #tarbcqtcdvv a LEFT JOIN dmvv b ON a.ma_vv = b.ma_vv
				order by a.ftage, a.ma_vv,a.tk,a.fsort,a.ftag

END



