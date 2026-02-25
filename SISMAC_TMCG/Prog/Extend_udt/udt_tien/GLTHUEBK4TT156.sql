IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLTHUEBK4TT156' AND type = 'P')
 DROP PROCEDURE [GLTHUEBK4TT156]

GO
 CREATE PROCEDURE [dbo].[GLTHUEBK4TT156]
(
@StartDate	varchar(12),
@EndDate	varchar(12),
@Nhom_ct	int,
@Ma_tc		udt_para_ma_dm,
@Condition	nvarchar(max)
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
Select * Into #k_gt From v_GLTHUEBK3A
--select * From v_GLTHUEBK3A 
Declare @Cmd as nvarchar(max)
Select 0 as a Into #tThuetmp

if @Nhom_ct = 1
Begin

Set @Cmd = '
Select max(mau_bc) as mau_bc,max(stt_rec) as stt_rec, max(ma_ct) as ma_ct, max(ngay_ct) as ngay_ct, max(so_ct) as so_ct,
max(thue_suat) as thue_suat, ma_ms, xuat_htkk, space(5) as stt, ma_thue, max(ma_hd) as ma_hd, max(ma_hdm) as ma_hdm,
max(ten_mau) as ten_mau, max(ten_mau2) as ten_mau2, MAX(kh_mau_hd) as kh_mau_hd,ngay_ct0, so_ct0, so_seri0,  max(ma_kh) as ma_kh,
max(ten_kh) as ten_kh, max(dia_chi) as dia_chi, max(ma_so_thue) as ma_so_thue, max(ma_nt) as ma_nt,
max(ty_gia) as ty_gia, max(ma_vv) as ma_vv, max(ma_kho) as ma_kho, max(ten_vt) as ten_vt,
sum(so_luong) as so_luong, max(gia_nt) as gia_nt, max(gia) as gia, sum(t_tien) as t_tien,
sum(t_tien_nt) as t_tien_nt, sum(t_thue) as t_thue, sum(t_thue_nt) as t_thue_nt, max(tk_thue_no) as tk_thue_no,
max(ma_kh2) as ma_kh2, max(tk_du) as tk_du, max(ghi_chu) as ghi_chu, sum(t_tien + t_thue) as t_tt,
sum(t_tien_nt + t_thue_nt) as t_tt_nt, 2 as Ct, max(ten_kh) as ten_kh2
Into #tThuetmp1
From #k_gt
Where ngay_ct >= '' ' + @StartDate + ' '' and ngay_ct <= '' ' + @EndDate + ' '' ' + @Condition + '
and dbo.InList(RTRIM(ma_ms), ''' + @Ma_tc + ''', '','') = 1' + '
Group by ma_ms, xuat_htkk, ngay_ct0, so_ct0, so_seri0, ma_thue; exec CopyColumnFromTable ''#tThuetmp1'', ''#tThuetmp'';'

print @Cmd

exec sp_executesql @Cmd

End--End if @Nhom_ct = 1
else
	Begin
		

		Set @Cmd = '
		Select *, space(5) as stt, t_tien + t_thue as t_tt, t_tien_nt + t_thue_nt as t_tt_nt,2 as Ct,
		ten_kh as ten_kh2
		Into #tThuetmp1
		From #k_gt
		Where ngay_ct >= '' ' + @StartDate + ' '' and ngay_ct <= '' ' + @EndDate + ' '' ' + @Condition + '
		  and dbo.InList(RTRIM(ma_ms), ''' + @Ma_tc + ''', '','') = 1' + '
		; exec CopyColumnFromTable ''#tThuetmp1'', ''#tThuetmp'';'

		print @Cmd

		exec sp_executesql @Cmd
   End--End else @Nhom_ct = 1


---------
--Select ma_ms,* From #tThuetmp

Select ma_ms, xuat_htkk, ten_mau, ten_mau2 
Into #t_dmms 
From dmms 
Where ma_ms not in 
    (Select distinct ma_ms From #tThuetmp where ma_ms is not null)
    
delete #t_dmms WHERE dbo.InList(RTRIM(ma_ms), @Ma_tc, ',') = 0

Select identity(int, 1, 1) as stt, * Into #t_dmms_stt From #t_dmms
Declare @stt as int
Declare @i as int
Declare @ma_ms as udt_para_ma_dm,@xuat_htkk as char(1),@ten_mau as udt_ten_dien_giai,@ten_mau2 as udt_ten_dien_giai

set @i = 1
select @stt = count(*) From #t_dmms_stt 

--while
While @i <= @stt
Begin
	select @ma_ms = ma_ms, @xuat_htkk = xuat_htkk, @ten_mau = ten_mau, @ten_mau2 = ten_mau2
	From #t_dmms_stt Where stt = @i

	Insert Into #tThuetmp (ma_ms, xuat_htkk, Ct, ten_mau, ten_mau2) Select @ma_ms, @xuat_htkk, 2, @ten_mau, @ten_mau2
	set @i = @i + 1
End --End While @i <= @stt


Declare @_ma_ms as udt_para_ma_dm
Declare @_stt as int

Set @_ma_ms = '[# $]'
Set @_stt = 0

Select identity(int, 1, 1) as curr_row, (select udt_loai_hoa_don from udt) loai_hd_thue, * Into #tThuetmp_stt From #tThuetmp order by ma_ms



set @i = 1
Select @stt = count(*) From #tThuetmp_stt
---------#####
--select '#####',* from #tThuetmp_stt 
--print @stt
While @i <= @stt
Begin
--Declare @ma_ms as varchar(50)
	Select @ma_ms = ma_ms From #tThuetmp_stt Where ct = 2 and curr_row = @i

	if @_ma_ms = @ma_ms
	Begin
		set @_stt = @_stt + 1
	End--End if @_ma_ms = @ma_ms
	else
	Begin
		set @_stt = 1
	End--End else if @_ma_ms = @ma_ms

	set @_ma_ms = @ma_ms

	Update #tThuetmp_stt set stt = @_stt where ct = 2 and curr_row = @i

	set @i = @i + 1
End

Update #tThuetmp_stt Set stt = '' Where stt_rec is null
Update #tThuetmp_stt 
Set so_ct0 = ltrim(rtrim(so_ct0)), 
	loai_hd_thue = (SELECT TOP 1 loai_hd_thue
										FROM dmloaihdthue
										WHERE dmloaihdthue.loai_hd_thue = left(#tThuetmp_stt.kh_mau_hd,len(dmloaihdthue.loai_hd_thue))
										ORDER BY dmloaihdthue.loai_hd_thue desc)
Update #tThuetmp_stt Set stt_rec = '' Where ma_ct = 'T03'

----Xu ly filter theo ma tinh chat
--if @Ma_tc <> ''
--Begin
--	Delete #tThuetmp_stt Where dbo.InList(RTRIM(ma_ms), @Ma_tc, ',') = 1 -- @Ma_tc not like '%' + ltrim(rtrim(ma_ms)) + '%'
--End

DELETE #tThuetmp_stt 
	FROM #tThuetmp_stt t JOIN dmms d ON t.ma_ms = d.ma_ms
	WHERE d.hd_ck = 0

--Lay dong tong cong
--delete #tThuetmp_stt where ma_ms <> 4
Select * Into #TongCong From #tThuetmp_stt Where ma_ms <> '5'

Select Sum(t_tien) as t_tien, Sum(t_tien_nt) as t_tien_nt,
Sum(t_thue) as t_thue, Sum(t_thue_nt) as t_thue_nt
From #TongCong


Select *, dbo.trim(so_ct) as so_ct1  From #tThuetmp_stt

--Xu ly xuat excel HTKK
Select Cast('' as nvarchar(max)) stt,
(select udt_loai_hoa_don from udt) loai_hd_thue,
(select udt_ky_hieu_mau_hd from udt) kh_mau_hd,
(select udt_so_seri from udt) so_seri0,
(select udt_so_ct from udt) so_ct0,
(select udt_ngay_ct from udt) ngay_ct0,
(select udt_ten_dien_giai from udt) ten_kh,
(select udt_ma_so_thue from udt)ma_so_thue,
(select udt_ten_dien_giai from udt) ten_vt,
(select udt_tien from udt) t_tien,
(select udt_thue_suat from udt) thue_suat,
(select udt_tien from udt) t_thue,
(select udt_ghi_chu from udt) ghi_chu,
Cast('' as nvarchar(100)) ftag,
(select udt_ngay_ct from udt) ngay_ctsort,
(select udt_ngay_ct from udt) ngay_ct0sort,
(select udt_so_ct from udt) so_ctsort
Into #Excel_HTKK

Delete #Excel_HTKK

Select distinct ltrim(rtrim(ma_ms)) + '.' + ten_mau + ':' as ten_mau, ma_ms + 'A' as ftag
Into #tThuetmp_stt_group
From #tThuetmp_stt
Order by ftag

Insert Into #Excel_HTKK(stt, ftag) Select ten_mau, ftag From #tThuetmp_stt_group
Insert Into #Excel_HTKK(stt, ftag,t_tien,t_thue) Select distinct N'Tổng cộng' as stt, ma_ms + 'C' as ftag,SUM(ISNULL(t_tien,0)),SUM(ISNULL(t_thue,0))
From #tThuetmp_stt
group by ma_ms

Insert Into #Excel_HTKK(stt,loai_hd_thue,kh_mau_hd, so_seri0, so_ct0, ngay_ct0, ten_kh, ma_so_thue, ten_vt, t_tien, thue_suat, t_thue, ghi_chu, ftag,ngay_ctsort,ngay_ct0sort,so_ctsort)
Select 	stt,loai_hd_thue,kh_mau_hd, so_seri0, ltrim(rtrim(so_ct0)), Convert(nvarchar, ngay_ct0, 103) as ngay_ct0, ten_kh, ma_so_thue, ten_vt, t_tien, thue_suat, t_thue, ghi_chu, ma_ms + 'B',ngay_ct,ngay_ct0,so_ct
From #tThuetmp_stt
WHERE stt_rec is not null

Select * From #Excel_HTKK order by ftag

End

--exec [dbo].[GLTHUEBK4TT156] '20140101','20140228', 1, '4',' and 1=1  and ma_dvcs like ''ANHBTN01%'''





