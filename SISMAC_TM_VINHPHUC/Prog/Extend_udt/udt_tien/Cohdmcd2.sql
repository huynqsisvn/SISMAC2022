IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Cohdmcd2' AND type = 'P')
 DROP PROCEDURE [Cohdmcd2]

GO
 CREATE PROCEDURE [dbo].[Cohdmcd2]
(  
    @Ngay_ct1 char(8),  
	@Ngay_ct2 char(8),  
	@Tk udt_para_ma_dm, 
	@condition nvarchar(max)
)	
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT
	
	declare @sql nvarchar(max)
    declare @ngaydaunam udt_ngay_ct

	SET @ngaydaunam = [dbo].GetStartDate(@Ngay_ct1)
 	
 		------ Dữ liệu F5 - Chi tiết
	

	SELECT stt_rec,Ma_hdm,Ngay_ct,Ma_ct_in,So_ct,stt_ct_nkc,nh_dk,Ma_kh,Ten_kh,Ten_kh2,Dien_giai,Tk_du,Ps_no_nt,Ps_co_nt,Ma_nt,Ty_gia,Ps_no,Ps_co,Ma_ct
	INTO #tDetail
	FROM v_COHDMCD2
	WHERE 1=0
	--select * from v_COHDMCD2
	
	SET @sql = 'SELECT stt_rec,Ma_hdm,Ngay_ct,Ma_ct_in,So_ct,stt_ct_nkc,nh_dk,Ma_kh,Ten_kh,Ten_kh2,Dien_giai,Tk_du,Ps_no_nt,Ps_co_nt,Ma_nt,Ty_gia,Ps_no,Ps_co,Ma_ct '+
		       'FROM v_COHDMCD2 ' +
		       'WHERE ngay_ct >= '''+@ngay_ct1+''' AND ngay_ct <= '''+@ngay_ct2+''''+			
               ' AND '+@condition+' AND tk LIKE '''+@tk+'%'' AND isnull(ma_hdm,'''')<>'''''
	 
	
		
	INSERT INTO #tDetail EXEC sp_ExecuteSql @sql		

	-- Tinh dau ky		
    SELECT 	ma_hdm, 		 --Tao cau truc #tDau_nam	
			tk,
			Du_no00 AS No_dk, 	
			Du_no_nt00 AS No_dk_nt,
			Du_co00 AS co_dk, 	
			Du_co_nt00 AS co_dk_nt 
    INTO  #tDau_nam			
	FROM cdhdm 	
	WHERE 1=0  

	
	set @sql= 'SELECT ma_hdm,sum(Du_no00) AS No_dk, Sum(Du_no_nt00) AS No_dk_nt,sum(Du_co00) AS co_dk,sum(Du_co_nt00) AS co_dk_nt '+		
			  'FROM v_cdhdm '+	
			  'WHERE '+@condition+' AND tk LIKE '''+@tk+'%'' and nam = '''+convert(varchar,year(@ngaydaunam))+ ''''+
			  ' GROUP BY ma_hdm'  
		  
	--INSERT INTO #tDau_nam EXEC sp_ExecuteSql @sql	;  --Do du lieu vao #tDau_nam
	
	
	DECLARE @Loc NVARCHAR(MAX)
	SET @Loc = @condition +' AND tk LIKE ''' + @tk + '%'' '
	PRINT 'Ngay dk: ' + CONVERT(VARCHAR(10), @Ngay_ct1, 102)
	PRINT 'Loc dk: ' + @Loc
		PRINT 'I am here'

	EXEC [dbo].[GetSDhdm] 0, @Ngay_ct1, @Loc, 'INSERT INTO #tDau_nam(ma_hdm, tk, No_dk, co_dk, No_dk_nt, co_dk_nt)'

	SELECT 	ma_hdm, 	    --Tao cau truc #tDu_dau			
			tk,
			Du_no00 AS No_dk, 	
			Du_no_nt00 AS No_dk_nt,
			Du_co00 AS co_dk, 	
			Du_co_nt00 AS co_dk_nt 
    INTO  #tDu_dau			
	FROM cdhdm 	
	WHERE 1=0 ;	

	set @sql= 'SELECT ma_hdm,SUM(Ps_no) AS No_dk, SUM(Ps_co) AS Co_dk, SUM(Ps_no_nt) AS No_dk_nt, SUM(Ps_co_nt) AS Co_dk_nt	'+	    	          
	          'FROM v_COHDMCD2 '+	          
	          'WHERE '+@condition+' AND tk LIKE '''+@tk+'%'' and ngay_ct >='''+ convert(varchar,@ngaydaunam,112)+''' AND ngay_ct <'''+ @ngay_ct1 +'''  AND isnull(ma_hdm,'''')<>''''' +
	          ' GROUP BY ma_hdm'

   --INSERT INTO #tDu_dau EXEC sp_ExecuteSql @sql	  --Dua du lieu vao #tDu_dau
		
   INSERT INTO 	#tDu_dau SELECT * FROM  #tDau_nam ;
		
	
	-- Tinh phat sinh			
	SELECT 	ma_hdm, 	-- Tao cau truc #tarbcqtcdhd				
			(select udt_tien from udt where 1 = 0) AS No_dk, 	
			(select udt_tien_nt from udt where 1 = 0) AS No_dk_nt,
			(select udt_tien from udt where 1 = 0) AS co_dk, 	
			(select udt_tien_nt from udt where 1 = 0) AS co_dk_nt ,
			Ps_no AS Ps_no, 
			Ps_co AS Ps_co, 
			Ps_no_nt AS Ps_no_nt, 
			Ps_co_nt AS Ps_co_nt		
	INTO #tPhat_sinh
	FROM v_COHDMCD2 
	where 1=0 ;
	


	set @sql =     'SELECT ma_hdm,(select udt_tien from udt) AS No_dk, (select udt_tien_nt from udt) AS No_dk_nt, (select udt_tien from udt) AS co_dk, (select udt_tien_nt from udt) AS co_dk_nt,'+
			       'SUM(Ps_no) AS Ps_no,SUM(Ps_co) AS Ps_co, SUM(Ps_no_nt) AS Ps_no_nt, SUM(Ps_co_nt) AS Ps_co_nt '+				      
			       'FROM v_COHDMCD2 '+			
	               'WHERE '+@condition+' AND tk LIKE '''+@tk+'%'' and ngay_ct >='''+ @ngay_ct1+''' AND ngay_ct <='''+ @ngay_ct2 +''' AND isnull(ma_hdm,'''')<>'''''+
	               ' GROUP BY ma_hdm'


	INSERT INTO #tPhat_sinh EXEC sp_ExecuteSql @sql	  --Dua du lieu vao #tarbcqtcdhd

	--Ghép  #tDu_dau   vào   #tPhat_sinh
	
	
	insert into #tPhat_sinh
	select ma_hdm,No_dk,No_dk_nt,co_dk,co_dk_nt,0,0,0,0
	from  #tDu_dau ;
	  
	--Tạo  bảng #tarbcqtcdhd
	SELECT  ma_hdm,
	        (select udt_ma_kh from udt) AS ma_kh ,			 			
			(select udt_ten_dien_giai from udt) AS dien_giai ,			 			
			SUM(isnull(No_dk,0)) AS No_dk,
			SUM(isnull(Co_dk,0)) AS Co_dk ,
			SUM(isnull(No_dk_nt,0)) AS No_dk_nt,
			SUM(isnull(Co_dk_nt,0)) AS Co_dk_nt ,
			SUM(isnull(Ps_no,0)) AS Ps_no,
			SUM(isnull(Ps_co,0)) AS Ps_co,
			SUM(isnull(Ps_no_nt,0)) AS Ps_no_nt,
			SUM(isnull(Ps_co_nt,0)) AS Ps_co_nt, 
			(select udt_tien from udt) AS No_ck,
			(select udt_tien from udt) AS Co_ck,
			(select udt_tien_nt from udt) AS No_ck_nt,
			(select udt_tien_nt from udt) AS Co_ck_nt 
	INTO #tarbcqtcdhd2
	FROM #tPhat_sinh 
	GROUP BY ma_hdm
   	
	update 	#tarbcqtcdhd2
	set No_dk = No_dk - Co_dk,
	    No_dk_nt = No_dk_nt - Co_dk_nt,
	    Co_dk = case when No_dk < 0 then - No_dk else Co_dk end,
		Co_dk_nt = case when No_dk_nt < 0 then - No_dk_nt else Co_dk_nt end  ;
		
	 
   		
	update 	#tarbcqtcdhd2	
	set No_dk= case when No_dk<0 then 0 else No_dk end,
	 	Co_dk= case when No_dk>0 then 0 else Co_dk end,
		No_dk_nt= case when No_dk_nt<0 then 0 else No_dk_nt end,
	 	Co_dk_nt= case when No_dk_nt>0 then 0 else Co_dk_nt end   			
    
    
	update #tarbcqtcdhd2
	set No_ck = No_dk - co_dk + Ps_no - Ps_co ,
	    Co_ck = co_dk - No_dk - Ps_no + Ps_co ,
	    No_ck_nt = No_dk_nt - Co_dk_nt + Ps_no_nt - Ps_co_nt , 
		Co_ck_nt = Co_dk_nt - No_dk_nt - Ps_no_nt + Ps_co_nt
		  
 	update #tarbcqtcdhd2
	set	 No_ck = case when No_ck < 0 then 0 else No_ck end ,
	     No_ck_nt = case when No_ck_nt < 0 then 0 else No_ck_nt end ,
		 Co_ck = case when Co_ck < 0 then 0 else Co_ck end ,
	     Co_ck_nt = case when Co_ck_nt < 0 then 0 else Co_ck_nt end  ;
	     	
	update #tarbcqtcdhd2		
	set #tarbcqtcdhd2.dien_giai = dmhdm.dien_giai,
	    #tarbcqtcdhd2.ma_kh = dmhdm.ma_kh
	from dmhdm
	where #tarbcqtcdhd2.ma_hdm = dmhdm.ma_hdm ;
		

	DELETE #tarbcqtcdhd2 WHERE ISNULL(No_dk, 0) = 0
			AND ISNULL(Co_dk, 0) = 0
			AND ISNULL(No_dk_nt, 0) = 0
			AND ISNULL(Co_dk_nt, 0) = 0
			AND ISNULL(Ps_no, 0) = 0
			AND ISNULL(Ps_co, 0) = 0
			AND ISNULL(Ps_no_nt, 0) = 0
			AND ISNULL(Ps_co_nt, 0) = 0
			AND ISNULL(No_ck, 0) = 0
			AND ISNULL(Co_ck, 0) = 0
			AND ISNULL(No_ck_nt, 0) = 0
			AND ISNULL(Co_ck_nt, 0) = 0
 -- Xuat bang ket qua
           
    -- Browse
    select dbo.trim(ma_hdm) ma_hdm,dien_giai,no_dk,co_dk,no_dk_nt,co_dk_nt,ps_no,ps_co,ps_no_nt,ps_co_nt,no_ck,co_ck,no_ck_nt,co_ck_nt
    from #tarbcqtcdhd2 order by ma_hdm

    --Chi tiet
    select stt_rec,dbo.trim(ma_hdm) ma_hdm,ngay_ct,ma_ct_in,so_ct,stt_ct_nkc,ma_kh,ten_kh,ten_kh2,dien_giai,tk_du,ps_no_nt,ps_co_nt,ma_nt,nh_dk,ty_gia,ps_no,ps_co,ma_ct
    from #tDetail order by ngay_ct,stt_ct_nkc,so_ct,ma_kh,nh_dk

END



