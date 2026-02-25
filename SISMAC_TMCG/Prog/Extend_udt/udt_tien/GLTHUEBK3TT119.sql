IF EXISTS(SELECT 1 FROM sys.objects WHERE name = 'GLTHUEBK3TT119' AND type = 'P')
 DROP PROCEDURE [GLTHUEBK3TT119]

GO


CREATE PROCEDURE [dbo].[GLTHUEBK3TT119]
(
@StartDate	varchar(12),
@EndDate	varchar(12),
@Nhom_ct	int,
@Ma_tc		udt_para_ma_dm,
@Condition	nvarchar(max),
@Order	int
)
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
Begin
--select * from v_GLTHUEBK3A
Declare @Cmd as nvarchar(max)
Select 0 as a Into #tThuetmp



if @Nhom_ct = 1
Begin

Set @Cmd = '
Select max(mau_bc) as mau_bc,max(stt_rec) as stt_rec, max(ma_ct) as ma_ct, max(ngay_ct) as ngay_ct, max(so_ct) as so_ct,
max(thue_suat) as thue_suat, ma_ms, xuat_htkk, CAST( NULL as INT) as stt, ma_thue, max(ma_hd) as ma_hd, max(ma_hdm) as ma_hdm,
max(ten_mau) as ten_mau, max(ten_mau2) as ten_mau2, ngay_ct0, so_ct0, ltrim(rtrim(so_seri0)) as so_seri0,  max(ma_kh) as ma_kh,
max(ten_kh) as ten_kh, max(dia_chi) as dia_chi, max(ma_so_thue) as ma_so_thue, max(ma_nt) as ma_nt,
max(ty_gia) as ty_gia, max(ma_vv) as ma_vv, max(ma_kho) as ma_kho, max(ten_vt) as ten_vt,
sum(so_luong) as so_luong, max(gia_nt) as gia_nt, max(gia) as gia, sum(t_tien) as t_tien,
sum(t_tien_nt) as t_tien_nt, sum(t_thue) as t_thue, sum(t_thue_nt) as t_thue_nt, max(tk_thue_no) as tk_thue_no,
max(ma_kh2) as ma_kh2, max(tk_du) as tk_du, max(ghi_chu) as ghi_chu, sum(t_tien + t_thue) as t_tt,
sum(t_tien_nt + t_thue_nt) as t_tt_nt, 2 as Ct, max(ten_kh) as ten_kh2,kh_mau_hd,
max(ma_dvcs) as ma_dvcs,max(ma_qs) as ma_qs, max(so_ct1) as so_ct1
Into #tThuetmp1
From v_glthuebk3tt119
Where ngay_ct >= '' ' + @StartDate + ' '' and ngay_ct <= '' ' + @EndDate + ' '' '+ @Condition + '
and dbo.InList(RTRIM(ma_ms), ''' + @Ma_tc + ''', '','') = 1 ' + '
Group by ma_ms, xuat_htkk, ngay_ct0, kh_mau_hd, so_ct0, so_seri0, ma_thue  ORDER BY ngay_ct0; exec CopyColumnFromTable ''#tThuetmp1'', ''#tThuetmp'';'

print @Cmd

exec sp_executesql @Cmd

End--End if @Nhom_ct = 1
else
	Begin
		Set @Cmd = '
		Select *, CAST( NULL as INT) as stt, t_tien + t_thue as t_tt, t_tien_nt + t_thue_nt as t_tt_nt,2 as Ct
		Into #tThuetmp1
		From v_glthuebk3tt119
		Where ngay_ct >= '' ' + @StartDate + ' '' and ngay_ct <= '' ' + @EndDate + ' '' '+ @Condition + '
		  and dbo.InList(RTRIM(ma_ms), ''' + @Ma_tc + ''', '','') = 1' + ' ORDER BY ngay_ct0;
		  UPDATE #tThuetmp1 SET so_seri0 = ltrim(rtrim(so_seri0));
		; exec CopyColumnFromTable ''#tThuetmp1'', ''#tThuetmp'';'

		print @Cmd
		exec sp_executesql @Cmd
   End--End else @Nhom_ct = 1
   --146320882
   --ALTER TABLE #tThuetmp ALTER column so_ct0 varchar(50)
update #tThuetmp set so_ct0 = rtrim(so_ct0)
--140997893
--delete from #tThuetmp where ma_ms = 4

---------
--Select * From #tThuetmp

Select mau_so_tt119 as ma_ms, xuat_htkk, ten_mau, ten_mau2 
Into #t_dmms 
From dmms 
where mau_so_tt119 != 0
/*Where ma_ms not in 
    (Select distinct ma_ms From #tThuetmp where ma_ms is not null)
*/
Select identity(int, 1, 1) as stt, * Into #t_dmms_stt From #t_dmms
Declare @stt as int
Declare @i as int
Declare @ma_ms as udt_para_ma_dm,@xuat_htkk as char(1),@ten_mau as udt_ten_dien_giai,@ten_mau2 as udt_ten_dien_giai,@stt_rec udt_para_ma_dm

set @i = 1
select @stt = count(*) From #t_dmms_stt

While @i <= @stt
Begin
select @ma_ms = ma_ms, @xuat_htkk = xuat_htkk, @ten_mau = ten_mau, @ten_mau2 = ten_mau2
From #t_dmms_stt Where stt = @i

Insert Into #tThuetmp (ma_ms, xuat_htkk, Ct, ten_mau, ten_mau2) 
Select @ma_ms, @xuat_htkk, CASE WHEN (Select COUNT(1) From #tThuetmp where ma_ms = @ma_ms) = 0 THEN 2 ELSE 1 END, @ten_mau, @ten_mau2
set @i = @i + 1
End --End While @i <= @stt

Declare @_ma_ms as udt_para_ma_dm
Declare @_stt as int

Set @_ma_ms = '[# $]'
Set @_stt = 0

SELECT 1 as a INTO #tThuetmp_stt where 1 = 0

if @Order = 1
BEGIN
	Select identity(int, 1, 1) as curr_row, (select udt_loai_hoa_don from udt) loai_hd_thue, #tThuetmp.*, dmms.thong_tu, dmms.mau_so_tt119 
		Into #tmp
	From #tThuetmp JOIN dmms ON #tThuetmp.ma_ms = dmms.ma_ms 
	--order by #tThuetmp.ma_ms,#tThuetmp.ma_so_thue,#tThuetmp.ngay_ct0,#tThuetmp.so_ct0
	order by #tThuetmp.ngay_ct0,#tThuetmp.so_ct0,#tThuetmp.ma_ms,#tThuetmp.ma_so_thue
	Exec CopyColumnFromTable '#tmp', '#tThuetmp_stt';
END
if @Order = 2
BEGIN
	Select identity(int, 1, 1) as curr_row, (select udt_loai_hoa_don from udt) loai_hd_thue, #tThuetmp.*, dmms.thong_tu , dmms.mau_so_tt119 
		Into #tmp1
	From #tThuetmp JOIN dmms ON #tThuetmp.ma_ms = dmms.ma_ms 
	--order by #tThuetmp.ma_ms,#tThuetmp.ngay_ct0,#tThuetmp.ma_so_thue,#tThuetmp.so_ct0
	order by #tThuetmp.ma_so_thue,#tThuetmp.so_ct0,#tThuetmp.ma_ms,#tThuetmp.ngay_ct0
	Exec CopyColumnFromTable '#tmp1', '#tThuetmp_stt';
END
if @Order = 3
BEGIN
	Select identity(int, 1, 1) as curr_row, (select udt_loai_hoa_don from udt) loai_hd_thue, #tThuetmp.*, dmms.thong_tu , dmms.mau_so_tt119 
		Into #tmp2
	From #tThuetmp JOIN dmms ON #tThuetmp.ma_ms = dmms.ma_ms 
	--order by #tThuetmp.ma_ms,#tThuetmp.ma_ct,#tThuetmp.ma_so_thue,#tThuetmp.ngay_ct,#tThuetmp.so_ct
	order by #tThuetmp.ma_ct,#tThuetmp.ngay_ct,#tThuetmp.so_ct,#tThuetmp.ma_ms,#tThuetmp.ma_so_thue
	Exec CopyColumnFromTable '#tmp2', '#tThuetmp_stt';
END
if @Order = 4
BEGIN
	Select identity(int, 1, 1) as curr_row, (select udt_loai_hoa_don from udt) loai_hd_thue, #tThuetmp.*, dmms.thong_tu, dmms.mau_so_tt119  
		Into #tmp3
	From #tThuetmp JOIN dmms ON #tThuetmp.ma_ms = dmms.ma_ms 
	order by #tThuetmp.ma_ct,#tThuetmp.ngay_ct,#tThuetmp.so_ct,#tThuetmp.ma_ms,#tThuetmp.ma_so_thue
	Exec CopyColumnFromTable '#tmp3', '#tThuetmp_stt';
END

set @i = 1
Select @stt = count(*) From #tThuetmp_stt

While @i <= @stt
Begin
--Declare @ma_ms as varchar(50)
Select @ma_ms = ma_ms, @stt_rec =stt_rec From #tThuetmp_stt Where ct = 2 and curr_row = @i
if @stt_rec is not null
begin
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
end
set @i = @i + 1
End

Update #tThuetmp_stt 
Set stt = NULL ,
ten_kh = ltrim(rtrim(ma_ms))+'. '+ten_mau,
ten_kh2 = ltrim(rtrim(ma_ms))+'. '+ ten_mau2
Where stt_rec is null
--Update #tThuetmp_stt Set so_ct0 = ltrim(rtrim(so_ct0))
Update #tThuetmp_stt 
Set stt_rec = ''
Where ma_ct = 'T03'

----Xu ly filter theo ma tinh chat
--if @Ma_tc <> ''
--Begin
--	Delete #tThuetmp_stt Where dbo.InList(RTRIM(ma_ms), @Ma_tc, ',') = 1 -- @Ma_tc not like '%' + ltrim(rtrim(ma_ms)) + '%'
--End

DELETE #tThuetmp_stt 
	FROM #tThuetmp_stt t JOIN dmms d ON t.ma_ms = d.ma_ms
	WHERE d.hd_ck = 0

--Lay dong tong cong
Select * Into #TongCong From #tThuetmp_stt 
Where ma_ms IN ('1','2')

Select Sum(t_tien) as t_tien, Sum(t_tien_nt) as t_tien_nt,
Sum(t_thue) as t_thue, Sum(t_thue_nt) as t_thue_nt
From #TongCong

UPDATE #tThuetmp_stt
SET loai_hd_thue =
(SELECT TOP 1 loai_hd_thue
FROM dmloaihdthue
WHERE dmloaihdthue.loai_hd_thue = left(#tThuetmp_stt.kh_mau_hd,len(dmloaihdthue.loai_hd_thue))
ORDER BY dmloaihdthue.loai_hd_thue desc)

Select *,
	CASE WHEN stt_rec IS NULL THEN '' ELSE ma_ms END as ma_mstmp ,
	CASE WHEN stt IS NULL THEN 1 ELSE 0 END bold
From #tThuetmp_stt
order by ma_ms,stt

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
(select udt_so_ct from udt) so_ctsort,
Cast(NULL as int) hidden
Into #Excel_HTKK

Delete #Excel_HTKK

Select distinct ltrim(rtrim(ma_ms)) + '.' + ten_mau + ':' as ten_mau, ma_ms + 'A' as ftag
Into #tThuetmp_stt_group
From #tThuetmp_stt
Order by ftag


Insert Into #Excel_HTKK(stt, ftag,hidden) Select ten_mau, ftag,0 From #tThuetmp_stt_group

Insert Into #Excel_HTKK(stt, ftag,t_tien,t_thue,hidden) 
Select distinct N'Tổng cộng', ma_ms + 'C',SUM(ISNULL(t_tien,0)),SUM(ISNULL(t_thue,0)),0
From #tThuetmp_stt
group by ma_ms
having ma_ms != 4 AND ma_ms != 3 

Insert Into #Excel_HTKK(stt,loai_hd_thue,kh_mau_hd, so_seri0, so_ct0, ngay_ct0, ten_kh, ma_so_thue, ten_vt, t_tien, thue_suat, t_thue, ghi_chu, ftag,ngay_ctsort,ngay_ct0sort,so_ctsort,hidden)
Select 	stt,loai_hd_thue,ltrim(rtrim(kh_mau_hd)),ltrim(rtrim(so_seri0)), ltrim(rtrim(so_ct0)), CONVERT(smalldatetime, CONVERT(char(10),ngay_ct0, 103), 103) as ngay_ct0, ten_kh, ma_so_thue, ten_vt, t_tien, thue_suat, t_thue, ghi_chu, ma_ms + 'B',
		ngay_ct,ngay_ct0,so_ct,0
From #tThuetmp_stt
where ma_ms != 4 AND ma_ms != 3 

delete #Excel_HTKK WHERE stt IS NULL

--141019484
INSERT INTO #Excel_HTKK(stt,ftag,hidden)
select N'2. Hàng hoá, dịch vụ không đủ điều kiện khấu trừ:','1               D',1
union
select '','1               E',1
union
select N'Tổng cộng', '1               F',1
union
select '','3               B',0
union
select N'Tổng cộng', '3               C',0
union
select N'', '2               B',0
WHERE NOT EXISTS (SELECT 1 FROM #Excel_HTKK WHERE ftag like '2               B')
union
select N'', '1               B',0
WHERE NOT EXISTS (SELECT 1 FROM #Excel_HTKK WHERE ftag like '1               B')
union
select N'5. Hàng hóa, dịch vụ không phải tổng hợp trên tờ khai 01/GTGT:','4               A',1
WHERE NOT EXISTS (SELECT 1 FROM #Excel_HTKK WHERE ftag like '4               A')
union
select '','4               B',1
WHERE NOT EXISTS (SELECT 1 FROM #Excel_HTKK WHERE ftag like '4               B')
union
select N'Tổng cộng', '4               C',1
WHERE NOT EXISTS (SELECT 1 FROM #Excel_HTKK WHERE ftag like '4               C')
Select * From #Excel_HTKK order by ftag


End





