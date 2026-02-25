IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COPXCD2' AND type = 'P')
 DROP PROCEDURE [COSXLT-COPXCD2]

GO
--EXEC [dbo].[COSXLT-COPXCD2] '20200101','20201231','1=1'
CREATE PROCEDURE [dbo].[COSXLT-COPXCD2] 
(
	@StartDate varchar(8),
	@EndDate varchar(8),
	@Condition nvarchar(max)
)
as
BEGIN
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @m_ngay_dau_nam udt_ngay_ct,@M_Ngay_ky1 udt_ngay_ct;
	DECLARE @Year udt_nam
	SET @m_ngay_dau_nam=[dbo].[GetStartDate](@StartDate);
	SET @Year = YEAR(@m_ngay_dau_nam)
	SELECT @M_Ngay_ky1 = ngay_ky1 FROM dmstt;
	
	SET @condition = @condition --+ ' AND ma_px != '''''
	Declare @cmd nvarchar(MAX)
	
	Declare @ntNo_dk udt_tien,@ntCo_dk udt_tien,@ntNo_dk_nt udt_tien_nt,
					@ntCo_dk_nt udt_tien_nt, @ntNo_ck udt_tien,@ntCo_ck udt_tien,
					@ntNo_ck_nt udt_tien_nt, @ntCo_ck_nt udt_tien_nt,
					@ntPs_no udt_tien, @ntPs_co udt_tien, @ntPs_no_nt udt_tien_nt, @ntPs_co_nt udt_tien_nt;
	Declare @nDu_dau_ky udt_tien, @nDu_dau_ky_nt udt_tien_nt
	
			--Tính đầu kỳ
	SELECT 0 as a into #tDau_Nam
	SELECT @cmd ='
			Select	tk,
			ma_px,
			du_no00 AS no_dk,
			du_no_nt00 AS no_dk_nt,
			du_co00 AS co_dk,
			du_co_nt00 AS co_dk_nt 
			INTO #tDau_nam_tmp
		From v_CDPX
		Where ' + @Condition + ' AND nam = ' + CAST(@year as CHAR(4)) +
		';exec CopyColumnFromTable ''#tDau_nam_tmp'', ''#tDau_nam'' ;drop table #tDau_nam_tmp;';
	
	print (@cmd)
	exec (@cmd)		
	
	select 0 as a into #tDu_dau
	set @cmd = '
			Select tk,
			ma_px,
			SUM(ps_no) as no_dk,
			SUM(ps_co) as co_dk,
			SUM(ps_no_nt) as no_dk_nt,
			SUM(ps_co_nt) as co_dk_nt
		Into #tDu_dau_tmp		
		From v_ct00
		Where ' + @Condition + ' AND ngay_ct >= ''' + CONVERT(char(8),@M_Ngay_ky1,112) + ''' AND ngay_ct BETWEEN ''' + CONVERT(char(8),@m_ngay_dau_nam,112) + ''' AND ''' + CONVERT(char(8),cast(@StartDate as smalldatetime) - 1, 112) + '''
		Group By ma_px, tk
		;exec CopyColumnFromTable ''#tDu_dau_tmp'', ''#tDu_dau'' ;drop table #tDu_dau_tmp;';
	
	print (@cmd)
	exec (@cmd)
	
	Insert into #tDu_dau(tk,ma_px,no_dk,no_dk_nt,co_dk,co_dk_nt) select tk,ma_px,no_dk,no_dk_nt,co_dk,co_dk_nt from #tDau_Nam
		
	
	--Tính phát sinh
	SELECT 0 as a INTO #tPhatSinh
	set @cmd = '			
			Select tk,
			ma_px,			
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
		Group by ma_px, tk
		;exec CopyColumnFromTable ''#tPhatSinh_Tmp'', ''#tPhatSinh'' ;drop table #tPhatSinh_tmp;'
		
		print (@cmd)
		exec (@cmd)
		
		insert into #tPhatSinh(tk,ma_px,no_dk,co_dk,no_dk_nt,co_dk_nt)
			Select tk,ma_px,isnull(no_dk,0),isnull(co_dk,0),isnull(no_dk_nt,0),isnull(co_dk_nt,0) From #tDu_dau		
		
		UPDATE #tPhatSinh SET ma_px = '' WHERE ma_px IS NULL
	
		Select tk,
					ma_px,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_px,
					isnull((select udt_ten_dien_giai from udt where 1=0),'') as ten_px2,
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
					cast('' as varchar(100)) as ftag
				Into #tarbcqtcdpx
				From #tphatsinh
				Group By ma_px, tk
				Order by ma_px, tk	
		
		Update a set a.ten_px = b.ten_px, a.ten_px2 = b.ten_px2
				From #tarbcqtcdpx a, dmpx b
				where a.ma_px = b.ma_px	
		Update #tarbcqtcdpx SET
		no_dk = no_dk - co_dk, no_dk_nt = no_dk_nt - co_dk_nt	
		
		Update #tarbcqtcdpx set co_dk = - no_dk Where no_dk <= 0
		Update #tarbcqtcdpx set co_dk_nt = - no_dk_nt where no_dk_nt <= 0				
		Update #tarbcqtcdpx set no_dk = 0 where no_dk < 0
		Update #tarbcqtcdpx set co_dk = 0 where no_dk > 0
		Update #tarbcqtcdpx set no_dk_nt = 0 where no_dk_nt < 0
		Update #tarbcqtcdpx set co_dk_nt = 0 where no_dk_nt > 0
		
		Update #tarbcqtcdpx set no_ck = isnull(no_dk - co_dk + ps_no - ps_co,0),
			co_ck = isnull(co_dk - no_dk - ps_no + ps_co,0),
			no_ck_nt = isnull(no_dk_nt - co_dk_nt + ps_no_nt - ps_co_nt,0),
			co_ck_nt = isnull(co_dk_nt - no_dk_nt - ps_no_nt + ps_co_nt,0)
			
		Update #tarbcqtcdpx set no_ck = 0 where no_ck < 0
		Update #tarbcqtcdpx set no_ck_nt = 0 where no_ck_nt < 0
		Update #tarbcqtcdpx set co_ck = 0 where co_ck < 0
		Update #tarbcqtcdpx set co_ck_nt = 0 where co_ck_nt < 0
		
		
		SELECT @ntNo_dk	= SUM(isnull(no_dk,0)), @ntCo_dk = SUM(isnull(co_dk,0)), @ntNo_dk_nt = SUM(isnull(no_dk_nt,0)),
						@ntco_dk_nt = SUM(isnull(co_dk_nt,0)), @ntno_ck = SUM(isnull(no_ck,0)), @ntco_ck = SUM(isnull(co_ck,0)),
						@ntno_ck_nt = SUM(isnull(no_ck_nt,0)), @ntco_ck_nt = SUM(isnull(co_ck_nt,0)),
						@ntps_no = SUM(isnull(ps_no,0)), @ntps_co = SUM(isnull(ps_co,0)), @ntPs_no_nt = SUM(isnull(ps_no_nt,0)),					
						@ntPs_co_nt = SUM(isnull(ps_co_nt,0)) 
						From #tarbcqtcdpx
						where fsort = '1'
										
			
		Set @nDu_dau_ky = ABS(@ntNo_dk - @ntCo_dk)
		set @nDu_dau_ky_nt = ABS(@ntNo_dk_nt - @ntCo_dk_nt)
		
		select ten_px,ten_px2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage
				into #tTongCongpx
				from #tarbcqtcdpx where 1=0
		
		insert into #tTongCongpx (ten_px,ten_px2, no_dk,co_dk,no_dk_nt,co_dk_nt,no_ck,co_ck,no_ck_nt,co_ck_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,ftage)
				values (N'Tổng cộng:','Total:',ISNULL(@ntNo_dk,0) , ISNULL(@ntCo_dk,0) , ISNULL(@ntno_dk_nt,0) , ISNULL(@ntCo_dk_nt,0) , ISNULL(@ntNo_ck,0) , ISNULL(@ntCo_ck,0) , ISNULL(@ntNo_ck_nt,0) , ISNULL(@ntCo_ck_nt,0) , ISNULL(@ntps_no,0) , ISNULL(@ntPs_co,0) , ISNULL(@ntPs_no_nt,0) , ISNULL(@ntPs_co_nt,0),'1')				
				
		select 'as' a, * from #tTongCongpx
		
		Delete #tarbcqtcdpx Where IsNull(no_dk, 0) = 0 and IsNUll(co_dk, 0) = 0 
								  and IsNUll(ps_no, 0) = 0 and IsNUll(ps_co, 0) = 0
								  and IsNUll(no_ck, 0) = 0 and IsNUll(co_ck, 0) = 0
		
		SELECT ROW_NUMBER() OVER(ORDER BY a.ftage, a.ma_px,a.fsort,a.ftag) as stt,  a.*
					from #tarbcqtcdpx a LEFT JOIN dmpx b ON a.ma_px = b.ma_px
					order by a.ftage, a.ma_px,a.fsort,a.ftag
					
END
