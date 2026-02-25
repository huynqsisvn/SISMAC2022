IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'COSXLT-COTHEGT' AND type = 'P')
 DROP PROCEDURE [COSXLT-COTHEGT]

GO

CREATE PROCEDURE [dbo].[COSXLT-COTHEGT]
           @Nam udt_nam,
           @thang numeric(2,0),
           @ma_px udt_para_ma_dm,
           @ma_sp udt_para_ma_dm,
           @filter nvarchar(4000)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN 
	Declare @stringBrowse_V as nvarchar(max), @stringBrowse_E as nvarchar(max), @v_title_report nvarchar(max), @e_title_report nvarchar(max), @value_detail_report nvarchar(max), @Ky_Nam_V nvarchar(max), @Ky_Nam_E nvarchar(max)
	
	set @v_title_report = ''
	set @e_title_report = ''
	set @value_detail_report = ''
	set @Ky_Nam_V = N'KỲ: ' + cast(@thang as nvarchar) + N' NĂM ' + cast(@nam as nvarchar)
    set @Ky_Nam_E = N'PERIOD: ' + cast(@thang as nvarchar) + N' YEAR ' + cast(@nam as nvarchar)
	Declare @Round_gia  int, @Round_gia_NT  int, @Round int, @Round_NT int	

	SELECT top 1 @Round = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND'
	SET @Round = ISNULL(@Round, 0)	
	
	SELECT top 1 @Round_NT = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_NT'
	SET @Round_NT = ISNULL(@Round_NT, 0)
	
	SELECT top 1 @Round_gia = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA'
	SET @Round_gia = ISNULL(@Round_gia, 0)	
	
	SELECT top 1 @Round_gia_NT = CAST(value AS INT) FROM sysvar WHERE RTRIM(name) LIKE 'M_ROUND_GIA_NT'
	SET @Round_gia_NT = ISNULL(@Round_gia_NT, 0)

	
-- dieu kien loc
	declare @key nvarchar(500), @key_ct nvarchar(500), @key_gtsp0 nvarchar(500), @max_time numeric(15,0), @count int, @i int, @value int, @Mapx udt_ma_px
	set @key = ''
	if(@ma_px <> '')	
		set @key = @key + ' and rtrim(ma_px) like ''' + rtrim(@ma_px) + '%'''
	if(@ma_sp <> '')
		set @key = @key + ' and rtrim(ma_sp) like ''' + rtrim(@ma_sp) + '%'''

	set @key_ct = '((nam * 12)+ thang) = ((@nam * 12) + @thang) '+  @key
	set @key_gtsp0 = '((nam * 12) + thang) < ((@nam * 12) + @thang) ' + @key
-- Lay thoi gian gan nhat
	declare @cmd nvarchar(max) 
	select ma_px into #tTime from [cosxlt-cdvtsx] where 1 = 0
	set @cmd = 'select distinct (nam * 12 + thang) as max_time, ma_px
				into #tTime_tmp
				from [cosxlt-cdspytcp]
				where ' + @key_gtsp0 +
				' order by ma_px, max_time DESC ;
				exec CopyColumnFromTable ''#tTime_tmp'', ''#tTime'' ;drop table #tTime_tmp;'
	print @cmd
	exec sp_executesql @cmd, N'@Nam udt_nam, @thang numeric(2,0)', @nam = @nam, @thang = @thang
	delete from #tTime where rtrim(ma_px) = '' or ma_px is null;	

	select identity(int,1,1) as id, * into #tTime1 from #tTime
	select @count = count(*) from #tTime1	
	select ma_px into #tTime2 from [cosxlt-cdspytcp] where 1 = 0
	
	if(@count > 0)
	begin
		set @cmd = 'select max(max_time) as max_time, ma_px into #tTime2 from #tTime1 group by ma_px'
		set @cmd = @cmd + ';exec CopyColumnFromTable ''#tTime2'', ''#tTime'' ;drop table #tTime2;'
		exec sp_executesql @cmd
	end	
	
-- Lay YTCP ky trc
	select *
		into #cdspytcp_tmp
		from [cosxlt-cdspytcp]
	
			

	if(rtrim(ltrim(@ma_px)) <> '')
		Begin
			Delete #cdspytcp_tmp where rtrim(ltrim(ma_px)) <> rtrim(ltrim(@ma_px))
		end
	
	if(rtrim(ltrim(@ma_sp)) <> '')
		Begin
			Delete #cdspytcp_tmp where rtrim(ltrim(ma_sp)) <> rtrim(ltrim(@ma_sp))
		end
	

	select (rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp))) as rec_id, ma_sp,
			sum(isnull(tien_dd,0)) as tien_dd, sum(isnull(tien_dd_nt,0)) as tien_dd_nt
		into #ytcp0
		from #cdspytcp_tmp
		where (rtrim(ltrim(ma_px)) + cast((nam * 12 + thang) as char)) in (select (rtrim(ltrim(ma_px)) + cast(max_time as char)) from #tTime)
		group by ma_px, ma_sp


	select *
		into #cogtsp_tmp
		from [cosxlt-cogtsp]

	if(rtrim(ltrim(@ma_px)) <> '')
		Begin
			Delete #cogtsp_tmp where rtrim(ltrim(ma_px)) <> rtrim(ltrim(@ma_px))
		end	
	if(rtrim(ltrim(@ma_sp)) <> '')
		Begin
			Delete #cogtsp_tmp where rtrim(ltrim(ma_sp)) <> rtrim(ltrim(@ma_sp))
		end

			
	select IDENTITY(int,1,1) AS stt, ma_px, ma_sp,(rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp))) as rec_id, 
						sum(isnull(tien, 0)) as tien, sum(isnull(tien_nt, 0)) as tien_nt,
						 sum(isnull(gia, 0)) as gia, sum(isnull(gia_nt, 0)) as gia_nt,
						 sum(isnull(sl_nk, 0)) as sl_nk,
						 isnull((Select udt_tien From udt where 1=0),0) as dd_dk,
						 isnull((Select udt_tien From udt where 1=0),0) as dd_ck
			into #tTable1
			from #cogtsp_tmp
			where ((nam * 12)+ thang) = ((@nam * 12) + @thang)
			group by ma_px, ma_sp
	
			
			
	declare @flag int, @count_xoay int
	select @flag = count(*) from #tTable1
	if (@flag = 0)
		INSERT INTO #tTable1(ma_px, ma_sp, rec_id,
							tien_nt, tien, gia_nt, gia,
							sl_nk, dd_dk, dd_ck)
			SELECT a.ma_px, a.ma_sp, rtrim(ltrim(a.ma_px)) + rtrim(ltrim(a.ma_sp)),
					0, 0, 0, 0,
					0, 0, SUM(a.tien_dd)
				FROM #cdspytcp_tmp a LEFT JOIN #tTable1 b ON a.ma_px = b.ma_px AND a.ma_sp = b.ma_sp
				WHERE b.ma_sp IS NULL AND ((a.nam * 12)+ a.thang) = ((@nam * 12) + @thang)
				GROUP BY a.ma_px, a.ma_sp
	

	--select @flag = count(*) from #tTable1
	if (@flag > 0)
		Begin

		-- tien do dang dau ky
		update a
			set a.dd_dk = b.tien_dd
			from #tTable1 as a, #ytcp0 as b
			where a.rec_id = b.rec_id
			
		update #tTable1
			set gia = Round(isnull(tien,0)/sl_nk, @Round_gia),
				gia_nt = Round(isnull(tien,0)/sl_nk, @Round_gia_nt)
			where isnull(sl_nk, 0 ) <> 0		
							
			select a.ma_px, a.ma_sp, b.nhom, 
			       (rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp))) as keyfield1,
				   sum(Round(isnull(tien, 0), @Round)) as tien
				into #tChiPhiTmp1
				from #cdspytcp_tmp as a LEFT JOIN [cosxlt-dmytcp] as b ON (a.ma_ytcp = b.ma_ytcp)
				WHERE (((a.nam * 12)+ a.thang) = ((@nam * 12) + @thang))
				group by a.ma_px, a.ma_sp, b.nhom
				
			select keyfield1,max(ma_px) as ma_px, max(ma_sp) as ma_sp, nhom,sum(tien) as tien
				into #tChiPhiTmp
				from #tChiPhiTmp1
				where rtrim(keyfield1) in (select rec_id
												from #tTable1)
                group by keyfield1, nhom											
			
			
			-- có dữ liệu để xoay ko?
			select @count_xoay = count(*) from #tChiPhiTmp
			if(@count_xoay = 0)
			Begin
				set @stringBrowse_E = N'stt:50:h=No.:FL:HC;ma_px:117:h=Workshop code:FL;ma_sp:110:h=Product code:FL;ten_vt2:260:h=Product name:S=Total&HC:FL;dd_dk:135:h=Opening WIP amount:N0:I0:S;sl_nk:135:h=Receipt quantity:Q:I0:S;gia:116:h=Price:P0;tien:110:h=Amount:N0:I0:S;dd_ck:143:h=Closing WIP amount:N0:I0:S'
				set @stringBrowse_V = N'stt:50:fl:h=Stt:HC;ma_px:117:fl:h=Mã phân xưởng;ma_sp:110:fl:h=Mã sản phẩm:S=Tổng cộng&HC;ten_vt:260:fl:h=Tên sản phẩm;dd_dk:135:N0:I0:h=Dở dang đầu kỳ:S;sl_nk:115:Q:I0:h=SL nhập kho:S;gia:116:p0:h=Giá;tien:110:N0:I0:h=Tiền:S;dd_ck:143:N0:I0:h=Dở dang cuối kỳ:S'			
				
				select @stringBrowse_V as vBrowse, @stringBrowse_E as eBrowse, @v_title_report as v_title_report, @e_title_report as e_title_report, @value_detail_report as value_detail_report, @Ky_Nam_V as ky_nam_v, @Ky_Nam_E as ky_nam_e
				select *, '' as ten_vt, '' as ten_vt2  from #tTable1 where 1 = 0
				return;
			End
			
			
		-- Xoay bang chi phi		
			select 0 as a Into #tChiphi
			declare @generateColumn as nvarchar(max)			
			exec [CreatePivotTable] '#tChiphiTmp','#tChiphi','nhom','tien','cp', @generateColumn OUTPUT,'keyfield1'
			
			Set @generateColumn = Replace(@generateColumn, ' ', '')

		--Man hinh Browse

			set @stringBrowse_V = ''
			set @stringBrowse_E = ''
			
			select a.items,b.ten_nhom,b.ten_nhom2, b.nhom
			into #tbSplit 
			from dbo.SPLIT(@generateColumn,';') a left join [cosxlt-dmnhytcp] b
					   on a.items = 'Cp'+ b.nhom
					
			delete from #tbSplit
			where rtrim(items) = '[T_cp]'

			select @stringBrowse_V = @stringBrowse_V + ';'+ rtrim(LTRIM(items)) + ':150:N0:I0:S:h=' + rtrim(ten_nhom),
				   @stringBrowse_E = @stringBrowse_E + ';'+ rtrim(LTRIM(items)) + ':150:N0:I0:S:h=' +  rtrim(ten_nhom2),
				   @v_title_report = @v_title_report +  rtrim(ten_nhom) + ';',
				   @e_title_report = @e_title_report +  rtrim(ten_nhom2) + ';',
				   @value_detail_report = @value_detail_report + rtrim(ltrim(items)) + ';'
			from #tbSplit
			
			if @v_title_report != ''
				set @v_title_report = SubString(@v_title_report, 1, len(@v_title_report) - 1)
			if @e_title_report != ''
				set @e_title_report = SubString(@e_title_report, 1, len(@e_title_report) - 1)
			
			set @value_detail_report = @value_detail_report + N'T_cp'
				
			set @stringBrowse_V = N'stt:50:fl:h=Stt:HC;ma_px:117:fl:h=Mã phân xưởng;ma_sp:110:fl:h=Mã sản phẩm;ten_vt:260:fl:h=Tên sản phẩm:S=Tổng cộng&HC;dd_dk:135:N0:I0:h=Dở dang đầu kỳ:S;sl_nk:135:Q:I0:h=SL nhập kho:S;gia:116:P0:h=Giá;tien:110:N0:I0:h=Tiền:S;dd_ck:143:N0:I0:h=Dở dang cuối kỳ:S' + @stringBrowse_V
			set @stringBrowse_E = N'stt:50:h=No.:FL:HC;ma_px:117:h=Workshop code:FL;ma_sp:110:h=Product code:FL;ten_vt2:260:h=Product name:S=Total&HC:FL;dd_dk:135:h=Opening WIP amount:N0:I0:S;sl_nk:135:h=Receipt quantity:Q:I0:S;gia:116:h=Price:P0;tien:110:h=Amount:N0:I0:S;dd_ck:143:h=Closing WIP amount:N0:I0:S' + @stringBrowse_E		
			
			
		--đưa các cột mới sau khi xoay vao #tTable1	
			declare @cot_moi nvarchar(max)
			set @cot_moi = 	Replace(@generateColumn,';', ', a.')
			set @cot_moi = 'a.' + @cot_moi
			
			select ma_sp into #xoay from #tTable1 where 1 = 0
			set @cmd = 'select b.*, ' + @cot_moi + 
						' into #kp_tmp
						from #tTable1 as b, #tChiphi as a 
						where a.ma_sp = b.ma_sp;
						exec CopyColumnFromTable ''#kp_tmp'', ''#xoay'' ;drop table #kp_tmp;'
			exec sp_executesql @cmd
			
			
			update #xoay
				set T_cp = tien - T_cp
			
		-- Tinh lai GTTC
		
			INSERT INTO #xoay(ma_px, ma_sp, rec_id,
								tien_nt, tien, gia_nt, gia,
								sl_nk, dd_dk, dd_ck)
				SELECT a.ma_px, a.ma_sp, rtrim(ltrim(a.ma_px)) + rtrim(ltrim(a.ma_sp)),
						0, 0, 0, 0,
						0, 0, 0
					FROM #cdspytcp_tmp a LEFT JOIN #xoay b ON a.ma_px = b.ma_px AND a.ma_sp = b.ma_sp
					WHERE b.ma_sp IS NULL AND ((a.nam * 12)+ a.thang) = ((@nam * 12) + @thang)
					GROUP BY a.ma_px, a.ma_sp
			
			;WITH CTE
			AS
			(
				SELECT ROW_NUMBER() OVER(ORDER BY ma_px, ma_sp) as stt, ma_px, ma_sp
					FROM #xoay
			)
			UPDATE a SET stt = b.stt
				FROM #xoay a JOIN CTE b ON a.ma_px = b.ma_px AND a.ma_sp = b.ma_sp
					
			
			select (rtrim(ltrim(ma_px)) + rtrim(ltrim(ma_sp))) as rec_id,
					sum(Round(isnull(tien_dd, 0), @Round)) as tien_dd					
				into #tDDCK
				from #cdspytcp_tmp
				where ((nam * 12)+ thang) = ((@nam * 12) + @thang)
				group by ma_px, ma_sp
			
		-- Tao bang ket qua
			select a.*, b.ten_vt, b.ten_vt2
			into #kp
			from  #xoay as a LEFT OUTER JOIN dmvt as b ON rtrim(ltrim(a.ma_sp)) = rtrim(ltrim(b.ma_vt))
			
			update a
				set a.dd_ck = isnull(b.tien_dd, 0)				
				from #kp as a, #tDDCK as b
				where a.rec_id = b.rec_id
		-- ket qua

			select @stringBrowse_V as vBrowse, @stringBrowse_E as eBrowse, @v_title_report as v_title_report, @e_title_report as e_title_report, @value_detail_report as value_detail_report, @Ky_Nam_V as ky_nam_v, @Ky_Nam_E as ky_nam_e
			
			select * from #kp  ORDER BY stt
			select * from #tbSplit
			
		End
	else
		Begin
			set @stringBrowse_V = N'stt:50:fl:h=Stt:HC;ma_px:86:fl:h=Mã phân xưởng;ma_sp:90:fl:h=Mã sản phẩm:S=Tổng cộng&HC;ten_vt:209:fl:h=Tên sản phẩm;dd_dk:105:N0:I0:h=Dở dang đầu kỳ:S;sl_nk:115:Q:I0:h=S.lượng nhập:S;gia:116:P0:h=Giá;tien:110:N0:I0:h=Tiền:S;dd_ck:111:N0:I0:h=Dở dang cuối kỳ:S'			
			set @stringBrowse_E = N'stt:50:h=No.:FL:HC;ma_px:117:h=Workshop code:FL;ma_sp:110:h=Product code:FL;ten_vt2:260:h=Product name:S=Total&HC:FL;dd_dk:135:h=Opening WIP amount:N0:I0:S;sl_nk:135:h=Receipt quantity:Q:I0:S;gia:116:h=Price:P0;tien:110:h=Amount:N0:I0:S;dd_ck:143:h=Closing WIP amount:N0:I0:S'			
			
			select @stringBrowse_V as vBrowse, @stringBrowse_E as eBrowse, @v_title_report as v_title_report, @e_title_report as e_title_report, @value_detail_report as value_detail_report, @Ky_Nam_V as ky_nam_v, @Ky_Nam_E as ky_nam_e
			
			select *, '' as ten_vt, '' as ten_vt2 from #tTable1
			
		End
End
--exec [COSXLT-COTHEGT] 2012, 5, '', '', '1=1'
--exec [COSXLT-COTHEGT] 2012, 1, '', 'ANHBTNTPD1', '1=1', 0
--	exec [COSXLT-COTHEGT] 2011, 1, 'PXANHUNG', '', '1=1', 0
--sp_rename '#kp.cp02NHUNG', '2','COLUMN'


