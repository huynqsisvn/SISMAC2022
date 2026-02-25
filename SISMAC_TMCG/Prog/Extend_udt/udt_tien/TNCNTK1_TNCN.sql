IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'TNCNTK1_TNCN' AND type = 'P')
 DROP PROCEDURE [TNCNTK1_TNCN]

GO
 CREATE PROCEDURE [dbo].[TNCNTK1_TNCN]
@Nam udt_nam,
@TuKy int,
@DenKy int,
@Ma_dvcs udt_para_ma_dm,
@Mau_VND_NT udt_ma_nt,
@TableMau varchar(20)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
BEGIN
	declare @ngay_ct1 udt_ngay_ct,@ngay_ct2 udt_ngay_ct,@cmd nvarchar(max),@gia_tri_ma_so udt_tien
	set @ngay_ct1 = dbo.GetBOP(@Nam, @TuKy)
	set @ngay_ct2 = dbo.GetEOP(@Nam, @DenKy)
	
	select ma_so into #TableMau from [tncn-02kk] where 1 = 0
	set @cmd = 'select *, identity(int, 1, 1) as id
				into #Table_Mau_tmp
				from [' + rtrim(ltrim(@TableMau)) + ']
				order by ma_so;
				exec CopyColumnFromTable ''#Table_Mau_tmp'', ''#TableMau'' ;drop table #Table_Mau_tmp'
	print @cmd
	Exec sp_executesql @cmd
	
	declare @count int, @index int, @tinh nvarchar(500), @congthuc nvarchar(500)
	set @index = 1
	select @count = count(*) from #TableMau
	
	--1.Tinh
	while(@index <= @count)
	Begin
		select @tinh = rtrim(ltrim(tinh)) from #TableMau where id = @index
		print @tinh
		if(isnull(@tinh, '') <> '')
		Begin
			select * into #TableRow from #TableMau where id = @index
			set @tinh = ('Exec ' + @tinh + ' ' + cast(@Nam as char(4)) + ', ' + cast(@TuKy as char(2)) + ', ' + cast(@DenKy as char(2)) + ', ''' + @Ma_dvcs + ''', ''' + @Mau_VND_NT + ''', ' + cast(@index as char(3)))
		--	print @tinh
			exec (@tinh)
			drop table #TableRow
		End
		set @index = @index + 1
	End
	--2.Công thức
	--exec ('select * from ['+@TableMau+']')
	
		    declare @generateColumn varchar(MAX)
			
			select '' as a into #tempGiatri
			
			select 'a' as id, ma_so,sum(gia_tri) as gia_tri  
			into #tmpPivot from #TableMau 
			group by ma_so
	 
			
			exec [dbo].[CreatePivotTable] '#tmpPivot','#tempGiatri','ma_so','gia_tri','a', @generateColumn OUTPUT  		   				   	  			
		   
		    
  
  
			declare @sStrAlterTable varchar(MAX)
			declare @sStrInsert varchar(MAX)
			declare @sStrSelect varchar(MAX)
			
			set @sStrAlterTable =''
			set @sStrInsert =''
			set @sStrSelect =''
			
			select id into  #tempGiatri1 from #tempGiatri where 1=0
			 
			select @sStrAlterTable=@sStrAlterTable+ right(dbo.trim(items),len(dbo.trim(items))-1)+ '  numeric(16,2),',
			       @sStrInsert=@sStrInsert+ right(dbo.trim(items),len(dbo.trim(items))-1)+ ',',
			       @sStrSelect=@sStrSelect+ dbo.trim(items)+ ','
			from   [dbo].[Split](@generateColumn,';') 
		    where  dbo.trim(items)<>'[T_a]'
		 
			set @sStrAlterTable = left(@sStrAlterTable,len(@sStrAlterTable)-1)
			set @sStrInsert = left(@sStrInsert,len(@sStrInsert)-1)
			set @sStrSelect = left(@sStrSelect,len(@sStrSelect)-1)
			
			exec ('alter table #tempGiatri1 
			       Add '+@sStrAlterTable);
		
			
			exec ('insert into #tempGiatri1('+ @sStrInsert+') select '+@sStrSelect+' from #tempGiatri');
			      
		
		
			-- exec [dbo].[TNCNTK1_TNCN] '2012',1,12,'CTY','VND','TNCN-02KK'
			
	set @index = 1
	while(@index <= @count)
	BEGIN
		SELECT @congthuc = cong_thuc
		FROM #TableMau
		WHERE id = @index

		if(isnull(@congthuc, '') <> '')
		BEGIN
	        
	--    	--select * into #TableRow from #TableMau where id = @index
	--		--select identity(int,1,1) as stt,items,operator --, isnull((select gia_tri from #TableMau where 1=0),0) as gia_tri
	--		--into #tempCongthuc
	--		--from dbo.FormulaSplit(@congthuc,'><?-:+')
			
	--		--select distinct items, isnull(gia_tri,0) as gia_tri
	--		--from #tempCongthuc a left join #TableMau b
	--		--    on a.items = b.ma_so
			
	--		--drop table #tempCongthuc
		
		    exec('update #TableMau set gia_tri = (select '+ @congthuc+' from #tempGiatri1) where id='+@index)	
			SET @index = @index + 1
			CONTINUE --TÃ­nh theo sd/ps
		END
 
		SET @index = @index + 1
	END;
	
	select * from #TableMau	

END

-- exec [dbo].[TNCNTK1_TNCN] '2012',1,12,'CTY','VND','TNCN-05KK'
-- select * from [tncn-05kk]

-- select * from [tncn-05kk]
--update   [tncn-05kk] set min_tn = 0
--select distinct items,operator , isnull((select giatri from #TableMau where 1=0),0) as giatri
--into #tempA
--select * from dbo.FormulaSplit('E5000>F6000?E5000-F6000:0','><?-:+')
--select * from #tempA
