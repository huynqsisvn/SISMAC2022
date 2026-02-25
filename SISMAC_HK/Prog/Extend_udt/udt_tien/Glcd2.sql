IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'Glcd2' AND type = 'P')
 DROP PROCEDURE [Glcd2]

GO
 CREATE PROCEDURE [dbo].[Glcd2]
	@Ngay_ct1 udt_ngay_ct,--Từ ngày
	@Ngay_ct2 udt_ngay_ct,--Đến ngày
	@noco char(1), --Đến ngày
	@Advance AS VARCHAR(8000) = '', -- Điều kiện lọc danh mục khách hàng
	@Bac Int,
	@Nt Int
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	SET NOCOUNT ON	
	
	--Lấy cấu trúc của cdtk11
	SELECT tk, du_no00, du_co00, du_no_nt00, du_co_nt00	INTO #dk FROM cdtk11 WHERE 1 = 0
		
	EXEC [dbo].GetSDTk 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(tk, du_no00, du_co00, du_no_nt00, du_co_nt00)';
	


	   SELECT   tk, 							
				(select udt_tien from udt where 1 = 0) AS du_no,  
				(select udt_tien from udt where 1 = 0) AS du_co,  
				(select udt_tien_nt from udt where 1 = 0) AS du_no_nt, 
				(select udt_tien_nt from udt where 1 = 0) AS du_co_nt,  
				Ps_no AS ps_no, 
				Ps_co AS ps_co,  
				Ps_no_nt AS ps_no_nt,  
				Ps_co_nt AS ps_co_nt  
	  INTO 	#tPhat_sinh	 	
	  FROM  ct00 
	  WHERE 1 = 0
					  
	DECLARE @Cmd NVARCHAR(4000)
	SET @Cmd =  'INSERT INTO #tPhat_sinh 
	             SELECT     tk, 							
							(select udt_tien from udt) AS du_no,  
							(select udt_tien from udt) AS du_co,  
							(select udt_tien_nt from udt) AS du_no_nt, 
							(select udt_tien_nt from udt) AS du_co_nt,   
							SUM(Ps_no) AS ps_no, 
							SUM(Ps_co) AS ps_co,  
							SUM(Ps_no_nt) AS ps_no_nt,  
							SUM(Ps_co_nt) AS ps_co_nt '+		
				' FROM  ct00' + char(13) +
				' WHERE ngay_ct BETWEEN ''' + CONVERT(char(8), @Ngay_ct1, 112) + '''' +
				'    AND ''' + CONVERT(char(8), @Ngay_ct2, 112) + ''''+ ' AND ' + @Advance +
				' GROUP BY tk'
			
	--IF @Advance != '' AND @Advance != '1=1'
	--	SET @Cmd = @Cmd + ' AND ' + @Advance
			
	EXEC sp_ExecuteSql @Cmd
	 		
    insert into #tPhat_sinh (tk,du_no,du_co,du_no_nt,du_co_nt,ps_no,ps_co,ps_no_nt,ps_co_nt)
                      select tk, du_no00,du_co00,du_no_nt00,du_co_nt00, 0,0,0,0
                      from #dk
		
	SELECT  tk, 
			(select ten_tk from dmtk where 1=0) as ten_tk,
			(select ten_tk2 from dmtk where 1=0) as ten_tk2, 
			(select loai_tk from dmtk where 1=0) as loai_tk, 
			(select bac_tk from dmtk where 1=0) as bac_tk, 
			(select ma_nt from dmtk where 1=0) as ma_nt, 
			SUM(du_no - du_co)*case when @noco = '1' then 1 else -1 end AS du_dk,
			SUM(du_no_nt - du_co_nt)*case when @noco = '1' then 1 else -1 end AS du_dk_nt ,
			Sum(Du_no) AS no_dk,
			Sum(Du_co) AS co_dk,
			Sum(Du_no_nt) AS no_dk_nt,
			Sum(Du_co_nt) AS co_dk_nt,
			SUM(Ps_no) AS ps_no, 
			SUM(Ps_co) AS ps_co,
			SUM(Ps_no_nt) AS ps_no_nt,
			SUM(Ps_co_nt) AS ps_co_nt, 
			(select udt_tien from udt) AS no_ck,
			(select udt_tien from udt) AS co_ck,
			(select udt_tien_nt from udt) AS no_ck_nt,
			(select udt_tien_nt from udt) AS co_ck_nt,
			(select udt_tien from udt) AS du_ck, 
			(select udt_tien_nt from udt) AS du_ck_nt 
		INTO #glcd2	
		FROM #tPhat_sinh 
		GROUP BY tk
 	
 	 UPDATE #glcd2
 	 SET ten_tk= b.ten_tk,
 	     ten_tk2 = b.ten_tk2,
 	     loai_tk = b.loai_tk,
 	     bac_tk=b.bac_tk,
 	     ma_nt = b.ma_nt
 	 FROM  #glcd2 a LEFT JOIN dmtk b 
 	           on a.tk = b.tk
 	            	           
 	   	  
 	 -- Exec [dbo].[Glcd2] '20120501', '20120531', '1','1=1 and tk like ''111%'' and ma_dvcs like ''CTY%'''
     
     UPDATE	#glcd2
	 SET    du_ck = du_dk + (ps_no - ps_co)*case when @noco = '1' then 1 else -1 end , 
		    du_ck_nt = du_dk_nt + (ps_no_nt - ps_co_nt)*case when @noco = '1' then 1 else -1 end
 
	
	Declare @tk as udt_para_ma_dm
	Declare @tk_me as udt_para_ma_dm
	Declare @ten_tk as udt_ten_dien_giai
	Declare @ten_tk2 as udt_ten_dien_giai
	Declare @bac_tk as int, @Ma_nt udt_para_ma_dm
	Declare @stt as int
	Declare @i as int	
	
	select identity(int,1,1) as stt,tk,tk_me, ten_tk,ten_tk2,bac_tk, ma_nt,loai_tk 
	into #tmpDmtk 
	from dmtk 
	where loai_tk = 0 
	order by tk
	
 	Select @stt = isnull(stt,0) From #tmpDmtk 
	set @i = 1
	--Duyet qua dach sach tk  de tinh sum
	While @i <= @stt
	Begin
            select @tk = tk,@tk_me = tk_me, @ten_tk = ten_tk, @ten_tk2 = ten_tk2, @bac_tk = bac_tk, @Ma_nt = ma_nt
            from  #tmpDmtk
            where stt = @i           
	
			INSERT INTO #glcd2(tk, ten_tk,ten_tk2,bac_tk,ma_nt,loai_tk,
							   du_dk,du_dk_nt,
							   no_dk,no_dk_nt,
							   co_dk,co_dk_nt,
							   ps_no, ps_no_nt, ps_co, ps_co_nt,du_ck,du_ck_nt)
			SELECT 	@Tk as tk,@ten_tk as ten_tk, @ten_tk2 as ten_tk2, @bac_tk as bac_tk, @Ma_nt as ma_nt, 0,
					isnull(sum(du_dk),0), isnull(sum(du_dk_nt),0),
					isnull(sum(no_dk),0), isnull(sum(no_dk_nt),0),
					isnull(sum(co_dk),0), isnull(sum(co_dk_nt),0),
				    isnull(sum(ps_no),0), isnull(sum(ps_no_nt),0), isnull(sum(ps_co),0), isnull(sum(ps_co_nt),0),					
					isnull(sum(du_ck),0), isnull(sum(du_ck_nt),0)							
			FROM  #glcd2				
			WHERE  dbo.trim(tk) like dbo.trim(@tk)+'%'  AND  loai_tk = 1   
			
			
	 --  Exec [dbo].[Glcd2] '20120501', '20120531', '1','1=1 and tk like ''131%'' and ma_dvcs like ''CTY%'''
		
			 
			SET @i = @i + 1
			
    END

	UPDATE #glcd2
	SET 
	    No_Dk = No_dk-Co_dk,
	    No_Dk_nt = No_dk_nt-Co_dk_nt, 
		No_ck = No_dk-Co_dk+Ps_no-Ps_co , 
		Co_ck = Co_dk-No_dk-Ps_no+Ps_co , 
		No_ck_nt = No_dk_nt-Co_dk_nt+Ps_no_nt-Ps_co_nt , 
		Co_ck_nt = Co_dk_nt-No_dk_nt-Ps_no_nt+Ps_co_nt 

	UPDATE #glcd2
	SET  Co_Dk = case when(No_Dk < 0) then ABS(No_Dk) else 0 end,
	     Co_Dk_nt = case when(No_Dk_nt < 0) then ABS(No_Dk_nt) else 0 end
	     
	UPDATE #glcd2 SET No_Dk = 0 WHERE No_Dk < 0
	UPDATE #glcd2 SET No_Dk_nt = 0 WHERE No_Dk_nt < 0
	     
	UPDATE #glcd2 SET co_Dk = 0 WHERE co_Dk < 0
	UPDATE #glcd2 SET co_Dk_nt = 0 WHERE co_Dk_nt < 0
	
	UPDATE #glcd2 SET No_ck = 0	WHERE No_ck < 0
	UPDATE #glcd2 SET No_ck_nt = 0 WHERE No_ck_nt < 0
	
	UPDATE #glcd2 SET co_ck = 0	WHERE co_ck < 0
	UPDATE #glcd2 SET co_ck_nt = 0 WHERE co_ck_nt < 0

	delete #glcd2 where (isnull(no_dk,0)+isnull(co_dk,0)+isnull(ps_no,0)+isnull(ps_co,0)+
	                     isnull(no_ck,0)+isnull(co_ck,0)+isnull(no_dk_nt,0)+isnull(co_dk_nt,0)+
	                     isnull(ps_no_nt,0)+isnull(ps_co_nt,0)+isnull(no_ck_nt,0)+isnull(co_ck_nt,0))=0 
	--UPDATE #glcd2     
	--SET tk = SPACE((bac_tk -1) * 2)  + tk
   -- SPACE((Bac_tk -1) * 2) + case when Loai_tk=0 then     case (Mark,"- ","+ "),"")
   --select số liệu
	SELECT *, tk as tk_sort 
		INTO #result
	FROM #glcd2 ORDER BY tk
	
	ALTER TABLE #result ALTER COLUMN tk varchar(100)
	UPDATE #result
	SET tk = SPACE((ISNULL(bac_tk, 1) -1) * 2) + rtrim(ltrim(tk))
	
	IF @Bac > 0
		DELETE #result WHERE bac_tk > @Bac
		
	IF @Nt = 1
	BEGIN
		DECLARE @Ma_nt0 udt_para_ma_dm
		SELECT @Ma_nt0 = RTRIM(value) FROM options WHERE name = 'M_MA_NT0'
		
		DELETE #result WHERE ma_nt IS NULL OR ma_nt = @Ma_nt0
	END
	
	SELECT * FROM #result ORDER BY tk_sort;
	SELECT  SUM(du_dk) as du_dk, SUM(du_dk_nt) as du_dk_nt,						
			SUM(no_dk) as no_dk, SUM(no_dk_nt) as no_dk_nt,
			SUM(co_dk) as co_dk, SUM(co_dk_nt) as co_dk_nt,
			sum(ps_no) as ps_no,sum(ps_no_nt) as ps_no_nt,
			sum(ps_co) as ps_co,sum(ps_co_nt) as ps_co_nt,					
			SUM(du_ck) as du_ck, SUM(du_ck_nt) as du_ck_nt,
			SUM(no_ck) as no_ck, SUM(no_ck_nt) as no_ck_nt,
			SUM(co_ck) as co_ck, SUM(co_ck_nt) as co_ck_nt
	FROM #result
	WHERE loai_tk = 1
	
END


