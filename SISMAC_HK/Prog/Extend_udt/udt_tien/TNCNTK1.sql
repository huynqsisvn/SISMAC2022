IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TNCNTK1' AND type = 'P')
 DROP PROCEDURE [TNCNTK1]

GO


 CREATE PROCEDURE [dbo].[TNCNTK1]
@ngay_ct1 varchar(8),
@ngay_ct2 varchar(8),
@Ma_dvcs udt_para_ma_dm,
@Mau_VND_NT char(3),
@TableMau varchar(20),
@ma_bpns udt_para_ma_dm = ''
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	DECLARE @ngay_ct0 varchar(8)
	SET @ngay_ct0 = LEFT(@ngay_ct1, 4) + '0101'

	declare  @cmd nvarchar(max),@gia_tri_ma_so udt_tien
	select ma_so into #TableMau from [tncn-02kk] where 1 = 0
	set @cmd = 'select *, gia_tri as luy_ke, identity(int, 1, 1) as id
				into #Table_Mau_tmp
				from [' + rtrim(ltrim(@TableMau)) + ']
				order by ma_so;
				exec CopyColumnFromTable ''#Table_Mau_tmp'', ''#TableMau'' ;drop table #Table_Mau_tmp'
	Exec sp_executesql @cmd
	

	
	declare @count int, @index int, @tinh nvarchar(500), @congthuc nvarchar(500)
	set @index = 1
	select @count = count(*) from #TableMau
	
	-- EXEC  [dbo].[TNCNTK1] '20130101','20130131','CTY','VND','tncn-02kk'

	--1.Tinh

	while(@index <= @count)
	Begin
		select @congthuc = rtrim(ltrim(tinh)) from #TableMau where id = @index
		
		if(isnull(@congthuc, '') <> '')
		Begin
			
			set @tinh = ('Exec ' + @congthuc + ' ''' + @ngay_ct0 + ''', ''' + @ngay_ct2 + ''', ''' + @Ma_dvcs + ''', ''' + @Mau_VND_NT + ''', ' + cast(@index as char(3))) + ', ''' + @ma_bpns + ''' '
			
			print @tinh
			exec (@tinh)
			
			
			update  #TableMau set luy_ke = gia_tri  where id = @index
		
			set @tinh = ('Exec ' + @congthuc + ' ''' + @ngay_ct1 + ''', ''' + @ngay_ct2 + ''', ''' + @Ma_dvcs + ''', ''' + @Mau_VND_NT + ''', ' + cast(@index as char(3))) + ', ''' + @ma_bpns + ''' '
			
			print @tinh
			exec (@tinh)
			
		End

		
		set @index = @index + 1
	End
	
	--2.Công thức
	--exec ('select * from ['+@TableMau+']')
	if @TableMau<>'tncn-03kk' and @TableMau<>'tncn-06kk'
	begin
		    declare @generateColumn varchar(MAX)
			
			select '' as a into #tempGiatri
			
			select 'a' as id, ma_so,sum(gia_tri) as gia_tri, SUM(luy_ke) as luy_ke  
			into #tmpPivot from #TableMau 
			group by ma_so
	 
			
			exec [dbo].[CreatePivotTable] '#tmpPivot','#tempGiatri','ma_so','gia_tri;luy_ke','a;b', @generateColumn OUTPUT  		   				   	  			
		   
			SET @generateColumn = REPLACE(@generateColumn, ' ', '')
			SELECT * INTO #FieldList FROM [dbo].[Split](@generateColumn,';')
			
			----#BRW#
			--SELECT * FROM #FieldList
			
			declare @sStrAlterTable varchar(MAX)
			declare @sStrInsert varchar(MAX)
			declare @sStrSelect varchar(MAX)
			declare @ma_so udt_para_ma_dm
			declare @gia_tri udt_tien
			
			set @sStrAlterTable =''
			set @sStrInsert =''
			set @sStrSelect =''
			
			select CAST('' as VARCHAR(50)) as 'Col' into  #tempGiatri1 from #tempGiatri where 1=0
			 
			 --Tinh gia tri trong ky
			select @sStrAlterTable=@sStrAlterTable+ right(dbo.trim(items),len(dbo.trim(items))-1)+ '  numeric(16,2),',
			       @sStrInsert=@sStrInsert+ right(dbo.trim(items),len(dbo.trim(items))-1)+ ',',
			       @sStrSelect=@sStrSelect+ dbo.trim(items)+ ','
			from   #FieldList
		    where  LEFT(items, 1) = 'a' 
		 
			set @sStrAlterTable = left(@sStrAlterTable,len(@sStrAlterTable)-1)
			set @sStrInsert = 'col,' + left(@sStrInsert,len(@sStrInsert)-1)
			set @sStrSelect = '''GIATRI'' as col, ' + left(@sStrSelect,len(@sStrSelect)-1)

			SET @cmd = 'alter table #tempGiatri1 
			       Add '+@sStrAlterTable
			      
			PRINT '.................. // ..............................' 
			PRINT @cmd
			exec (@cmd);
		
			
			PRINT '.................. // ..............................' 
			SET @cmd = 'insert into #tempGiatri1('+ @sStrInsert+') select '+@sStrSelect+' from #tempGiatri'
			PRINT @cmd
			exec (@cmd);
			
			set @sStrAlterTable =''
			set @sStrInsert =''
			set @sStrSelect =''	  
			    
			
			 --Tinh luy ke
			select @sStrAlterTable=@sStrAlterTable+ right(dbo.trim(items),len(dbo.trim(items))-1)+ '  numeric(16,2),',
			       @sStrInsert=@sStrInsert+ right(dbo.trim(items),len(dbo.trim(items))-1)+ ',',
			       @sStrSelect=@sStrSelect+ dbo.trim(items)+ ','
			from   #FieldList
		    where  LEFT(items, 1) = 'b' 
		 
			set @sStrAlterTable = left(@sStrAlterTable,len(@sStrAlterTable)-1)
			set @sStrInsert = 'col,' + left(@sStrInsert,len(@sStrInsert)-1)
			set @sStrSelect = '''LUYKE'' as col, ' + left(@sStrSelect,len(@sStrSelect)-1)

				
			PRINT '.................. // ..............................' 
			SET @cmd = 'insert into #tempGiatri1('+ @sStrInsert+') select '+@sStrSelect+' from #tempGiatri'
			PRINT @cmd
			exec (@cmd);
		----#BRW#
		--SELECT '#tempGiatri1' as '#tempGiatri1', * FROM #tempGiatri1
		--SELECT '#TableMau' as '#TableMau', * FROM #TableMau
		
			-- exec [dbo].[TNCNTK1_TNCN] '2012',1,12,'CTY','VND','TNCN-02KK'
			
			set @index = 1
			while(@index <= @count)
			BEGIN
				SELECT @congthuc = cong_thuc
				FROM #TableMau
				WHERE id = @index

				if(isnull(@congthuc, '') <> '')
				BEGIN
					--Tinh gia tri trong ky
					exec('update #TableMau set gia_tri = (select '+ @congthuc+' from #tempGiatri1 WHERE col = ''GIATRI'') where id='+@index)	
					
					SELECT @ma_so = ma_so,
							@gia_tri = gia_tri
					FROM #TableMau
					WHERE id = @index 
					
					exec('update #tempGiatri1 SET ' + @ma_so+ ' = ' + @gia_tri + ' WHERE col = ''GIATRI''')

					--TInh luy ke
					--Tinh gia tri trong ky
					exec('update #TableMau set luy_ke = (select '+ @congthuc+' from #tempGiatri1 WHERE col = ''LUYKE'') where id='+@index)	
					
					SELECT @ma_so = ma_so,
							@gia_tri = luy_ke
					FROM #TableMau
					WHERE id = @index 
					
					exec('update #tempGiatri1 SET ' + @ma_so+ ' = ' + @gia_tri + ' WHERE col = ''LUYKE''')
					
					SET @index = @index + 1
					CONTINUE  
				END
		 
				SET @index = @index + 1
			END;
	end
			      
		----#BRW#
		--SELECT * FROM #tempGiatri1
	
	select CAST(0 AS BIT) AS tag, stt,ma_so,ma_so_in,chi_tieu,chi_tieu2, dvt, dvt2, gia_tri, luy_ke, bold,kind,hd_ck,uq_qt_ck,thue_0_ck , cell01,cell02,type01,type02
	from #TableMau	
 
 		select  stt,ma_so,ma_so_in,chi_tieu,chi_tieu2, dvt, dvt2, gia_tri, luy_ke, bold,kind,hd_ck,uq_qt_ck,thue_0_ck , cell01,cell02,type01,type02
		from #TableMau	where nhom = 'A1' AND ma_so_in != ''
 		
 		select  stt,ma_so,ma_so_in,chi_tieu,chi_tieu2, dvt, dvt2, gia_tri, luy_ke, bold,kind,hd_ck,uq_qt_ck,thue_0_ck , cell01,cell02,type01,type02
		from #TableMau	where nhom = 'A2' AND ma_so_in != ''
 
END

