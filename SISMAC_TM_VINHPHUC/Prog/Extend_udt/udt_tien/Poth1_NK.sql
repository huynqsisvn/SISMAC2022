IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Poth1_NK' AND type = 'P')
 DROP PROCEDURE [Poth1_NK]

GO
--exec [Poth1_NK] '20140101',2,4,'1=1'
 CREATE PROCEDURE [dbo].[Poth1_NK]
(
	@Ngay_ct00 varchar(8),
  @Kieu_bc char(1),
  @Ky_bc int,     
  @cKey nvarchar(MAX)=''  
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN   
    DECLARE @sSql nvarchar(max)  
    DECLARE @_Key nvarchar(MAX),@_CurKey nvarchar(max) 
    
    declare @d1 udt_ngay_ct,@d2 udt_ngay_ct,@d3 udt_ngay_ct
    declare @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
    declare @i int

	SET @_Key = @cKey + ' AND nxt = 1'
	set @_Key = @_Key+' and ma_ct in (''PNA'',''PNG'',''PNB'',''PNC'')'
		
    
 --   SET @sSql = 'SELECT distinct ma_vt, ten_vt,ten_vt2 ,dvt, nh_vt1, nh_vt2,nh_vt3                        
	--			 INTO #tTmp
	--			 FROM v_ct70
	--			 WHERE '+@_Key+' ;
	--			 Exec CopyColumnFromTable ''#tTmp'', ''#tReportAll'';
	--			 Drop table #tTmp'    
				  
 --   EXECUTE sp_executesql @sSql 
  
     	
 --   ALTER TABLE #tReportAll ADD gt numeric(16,2)
 --   ALTER TABLE #tReportAll ADD gt_nt numeric(16,2)              
 --   ALTER TABLE #tReportAll ADD sl numeric(16,2)   
    
 --   set @StringBrowse = N'stt:45:h=Stt:FL:HR;ma_vt:h='+case when @mLan='V' then N'Mã vật tư' else 'Item Id' end+':100:FL;'+(case when @mLan ='V' then N'ten_vt:250:h=Tên vật tư' else 'ten_vt2:h=Item name' end) +':S='+case when @mLan='V' then N'Tổng cộng' else 'Total' end +'&HC:FL;dvt:h='+case when @mLan='V' then N'Đvt' else 'Unit' end+':100'
	--set @StringBrowseNT = @StringBrowse
	
 --   select  cast(0 as int) as nhom, (SELECT udt_ten_dien_giai FROM udt WHERE 1 = 0) as ten_nhom
 --   into #tbListnhom
 --   from ct70
 --   where 1=0
    select (SELECT udt_ten_dien_giai FROM udt) as ky,
    (SELECT udt_ngay_ct FROM udt) as ngay1,
    (SELECT udt_ngay_ct FROM udt) as ngay2,
		(SELECT udt_so_luong FROM udt) as  sl_nhap,
		(SELECT udt_gia_nt FROM udt) as  gia_nt,
		(SELECT udt_tien_nt FROM udt) as  tien_nt_n,
		(SELECT udt_gia_nt FROM udt) as  gia,
		(SELECT udt_tien_nt FROM udt) as  tien_nhap
	INTO  #tReportAll
	WHERE 1=0
    set @i = 1
    set @d1 = @Ngay_ct00	
	
	while  @i<= @Ky_bc		
	begin
		IF @Kieu_bc = '0' --Ngay
		  begin
			set @d2 =DateAdd(dd, 1, @d1)
			set @d3 =DateAdd(dd, 1, @d2)
		  end	
		else if @Kieu_bc = '1' -- Tuan
		  begin
			set @d2 = DateAdd(dd, 7, @d1)
			set @d3 = DateAdd(dd, 7, @d2)
		  end		
		else if @Kieu_bc = '2' -- Thang
		  begin
			set @d2 = DateAdd(mm, 1, @d1)		 
			set @d3 = DateAdd(mm, 1, @d2)		 
		  end	
		else if @Kieu_bc = '3' -- Quy
		  begin	
			set @d2 =  DateAdd(mm, 3, @d1)    
			set @d3 =  DateAdd(mm, 3, @d2)    
		  end	
		else if @Kieu_bc = '4' -- Nua nam
		  begin
			set @d2 =  DateAdd(mm, 6, @d1)  
			set @d3 =  DateAdd(mm, 6, @d2)  
		  end	
	  else if @Kieu_bc = '5' -- Nam
		  begin
			set @d2 =  DateAdd(mm, 12, @d1)  
			set @d3 =  DateAdd(mm, 12, @d2)  
		  end	
	    --SET @Ngay_ct2  =  @d2
 	    
 	    SET @Ngay_ct1 = @d1
		SET @Ngay_ct2 = DateAdd(dd, -1, @d2)                
        SET @d1 = @d2        
		
        SET @_CurKey = @_Key + ' AND (Ngay_ct>='''+dbo.trim(dbo.DTOS(@Ngay_ct1))+''' AND Ngay_ct<='''+dbo.trim(dbo.DTOS(@Ngay_ct2))+''')'

		SELECT @sSql = 'INSERT INTO #tReportAll(ky,ngay1,ngay2,sl_nhap,tien_nhap,tien_nt_n)
						SELECT '''+convert(varchar,@Ngay_ct1,105) + ' -> ' + convert(varchar,@Ngay_ct2,105)+''', 
							'''+CONVERT(char(8), @Ngay_ct1, 112)+''',
							'''+CONVERT(char(8), @Ngay_ct2, 112)+''',
						    ISNULL(sum(ISNULL(sl_nhap,0)),0)  as  so_luong,
						    ISNULL(sum(ISNULL(tien_nhap,0)),0)  as tien,
						    ISNULL(sum(ISNULL(tien_nt_n,0)),0)  as tien_nt
					 FROM v_ct70
					 WHERE '+@_CurKey+';' 

		EXECUTE sp_executesql @sSql        

        set @i = @i + 1;
   
    END  --============END WHILE=============
    DECLARE @Round_Gia INT, @Round_Gia_nt INT
	SELECT @Round_gia = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA'
	SELECT @Round_gia_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_GIA_NT'
   	UPDATE #tReportAll
   	SET gia = CASE WHEN sl_nhap != 0 THEN ROUND(tien_nhap/sl_nhap,@Round_gia) ELSE 0 END,
   		gia_nt = CASE WHEN sl_nhap != 0 THEN  ROUND(tien_nt_n/sl_nhap,@Round_gia_nt) ELSE 0 END
	
	SELECT ROW_NUMBER() OVER(ORDER BY ngay1) as stt,*
	FROM #tReportAll
	ORDER BY ngay1
END	 --============END STORE=============
   
    




