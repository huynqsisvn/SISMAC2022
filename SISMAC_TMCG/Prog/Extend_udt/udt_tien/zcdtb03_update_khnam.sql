IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'zcdtb03_update_khnam' AND type = 'P')
 DROP PROCEDURE [zcdtb03_update_khnam]

GO
-- =============================================
-- Author:		<PhuNP>
-- Create date: <20130813>
-- Description:	EXEC [zcdtb03_update_khnam] 'DTB03', '102', 'THANH01','20130801','20130831',20,'1'
-- =============================================
CREATE PROCEDURE [dbo].[zcdtb03_update_khnam] 
	@mau_bc varchar(30), 
	@ma_so char(8), 
	@cell01 nvarchar(250), 
	@date0 udt_ngay_ct,
	@date udt_ngay_ct,
	@tien0 udt_tien,
	@tien_nt0 udt_tien_nt,
	@kind char(1)
AS
BEGIN
	declare @kh_nam numeric(16,2), @kh_nam_nt udt_tien_nt, @id int
	if @kind = '1'
	begin
		select @id = id from dmmaubckq where mau_bc = @mau_bc and ma_so = @ma_so and cell01 = @cell01 
			and date0 = @date0 and [date] = @date and kind = '1'
		if @id is null
		begin
			insert dmmaubckq(mau_bc,ma_so,cell01,date0,[date],tien0,tien_nt0,kind) 
			values(@mau_bc, @ma_so, @cell01, @date0, @date, @tien0, @tien_nt0, '1')  
		end
		else
			update dmmaubckq set tien0 = @tien0, tien_nt0 = @tien_nt0 where id = @id
			
		select @kh_nam = sum(isnull(tien0,0)), @kh_nam_nt = sum(isnull(tien_nt0,0))
		from dmmaubckq where mau_bc = @mau_bc and ma_so = @ma_so
				and date0 = @date0 and [date] = @date and kind = '1'
	end
	else
		select @kh_nam = @tien0, @kh_nam_nt = @tien_nt0
		
	select @id = id from dmmaubckq where mau_bc = @mau_bc and ma_so = @ma_so
		and date0 = @date0 and [date] = @date and kind = '0'
	if @id is null
	begin
		insert dmmaubckq(mau_bc,ma_so,date0,[date],tien0,tien_nt0,kind) 
		values(@mau_bc, @ma_so, @date0, @date, @kh_nam, @kh_nam_nt, '0')
	end
	else
		update dmmaubckq set tien0 = @kh_nam, tien_nt0 = @kh_nam_nt where id = @id 
	
	select @kh_nam as kh_nam, @kh_nam_nt as kh_nam_nt
END
