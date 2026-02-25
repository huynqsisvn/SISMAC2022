IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'CDTD_F3' AND type = 'P')
 DROP PROCEDURE [CDTD_F3]

GO
 CREATE PROCEDURE [dbo].[CDTD_F3]
	@table udt_para_ma_dm,
	@stt udt_para_ma_dm,
	@tk udt_para_ma_dm,
	@ma_td udt_para_ma_dm,
	@ma_kh udt_para_ma_dm,
	@du_no00 udt_tien,
	@du_no_nt00 udt_tien_nt,
	@du_co00 udt_tien,
	@du_co_nt00 udt_tien_nt,
	@date varchar(8),
	@time Varchar(50),
	@user_id udt_user_id
	
AS
BEGIN
	EXEC('
		Update ' + @table + '
		Set
			tk = ''' + @tk + ''',
			ma_td = ''' + @ma_td + ''',
			ma_kh = ''' + @ma_kh + ''',
			du_no00 = ' + @du_no00 + ',
			du_no_nt00 = ' + @du_no_nt00 + ',
			du_co00 = ' + @du_co00 + ',
			du_co_nt00 = ' + @du_co_nt00 + ',
			[date] = ''' + @date + ''',
			[time] = ''' + @time + ''',
			[user_id] = ' + @user_id + '
		Where (RTrim(str(nam,4)) + RTrim(ma_dvcs) + RTrim(tk) + RTrim(ma_td)) = ''' + @stt + '''')
END

