IF EXISTS(SELECT 1 FROM sys.objects WHERE name = '01-Check-Cosxlt' AND type = 'P')
 DROP PROCEDURE [01-Check-Cosxlt]

GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt] 
(@nam udt_nam, @thang int)
as
SET TRANSACTION ISOLATION LEVEL SNAPSHOT
begin
--check danh muc yeu to chi phi khai bao ko dung

--set @nam = 2012
--set @thang = 4


SELECT stt_rec, so_ct, ma_ct, tk, tk_du, ps_no, ps_co, ma_sp, ma_px, ma_bpht, 
	space(dbo.fsize('cosxlt-dmytcp', 'ma_ytcp')) as ma_ytcp,
	SPACE(dbo.FSIZE('Cosxlt-dmytcp', 'Loai_yt')) as loai_yt,
	ISNULL((Select Loai_cp from [Cosxlt-dmytcp] where 1=0), 0) as Loai_cp, 
	ISNULL((Select Loai_pb from [Cosxlt-dmytcp] where 1=0), 0) as Loai_pb
into #ct00Tmp
from ct00 a
where year(ngay_ct) * 13 + month(ngay_ct) = @nam * 13 + @thang and
	( exists(select 1 from [cosxlt-dmytcp] b where a.tk = b.tk_no) or exists (select 1 from [cosxlt-dmytcp] c where a.tk_du = c.tk_co ))

----Xac dinh yeu to cp
Update #ct00Tmp Set ma_ytcp  =  b.ma_ytcp,
						Loai_yt  =  b.Loai_yt,
						Loai_cp  =  b.Loai_cp,
						Loai_pb  =  b.Loai_pb
					from #ct00Tmp inner join [cosxlt-dmytcp] b ON #ct00Tmp.Tk = b.tk_no and #ct00Tmp.tk_du like (rtrim(b.tk_co) + '%')

--Ko dung kieu tap hop, mac du dung tk cua ytcp
select 'PS thieu truong td',* 
	from #ct00Tmp
	where (loai_cp = 1 and isnull(ma_sp, '')='') OR 
		(loai_cp = 2 and ((isnull(ma_px, '')='' OR ISNULL(Ma_sp, '') <> '' OR isnull(ma_bpht, '') <> ''))) OR 
		(loai_cp = 3 and (isnull(ma_bpht, '')='' OR ISNULL(Ma_sp, '') <> '' OR ISNULL(Ma_px, '') <> ''))

--Loai chi phi
--1: truc tiep, 2: Theo phan xuong, 3: Theo Bo phan ht
--Check tai khoan khop voi ma_ytcp ma ko chi ro doi tuong(sp, ma_px, ma_bpht)
--
--Kieu phan bo ko dung du lieu
--0: truc tiep, 1: dinh muc nvl, 2: he so, 3: phat sinh ytcp khac
--4: gia thanh cua ytcp khac, 5: sl_sx, 6: sl nhap kho

--1-0,Loai tap hop truc tiep thi phai co loai phan bo truc tiep
SELECT 'yeu to khai bao sai', * 
FROM [cosxlt-dmytcp] 
WHERE (loai_cp = 1 and loai_pb <> 0) OR
	(nhom = '01' and loai_pb IN (3,4,5,6) )
--2-1,Loai phan bo, tim cac yeu to khong co dinh muc
Exec [dbo].[01-Check-Cosxlt];21 @nam, @thang 
--2-2,Loai phan bo, tim cac yeu to khong co he so
Exec [dbo].[01-Check-Cosxlt];22 @nam, @thang 	
	
--Truong hop 2-3, 2-4, Tap hop theo phan xuong, phan bo theo (he so, gia thanh) cua yeu to khac	
--Phu thuoc yeu to, ma quen khai bao yeu to
Exec [dbo].[01-Check-Cosxlt];23 @nam, @thang 	
--2-5,2-6 Tap hop theo so luong san xuat, so luong nhap kho, chua thay phat sinh quen gi do

--3-1,Loai phan bo, tim cac yeu to khong co dinh muc
Exec [dbo].[01-Check-Cosxlt];31 @nam, @thang 
	
--3-2,Loai phan bo, tim cac yeu to khong co he so	
Exec [dbo].[01-Check-Cosxlt];32 @nam, @thang 

--Kiem tra thang truoc con do dang ma trong thang ko nhap do dang ky nay
;WITH Kytrc AS(
	SELECT ma_px, ma_sp, loai_yt, Sl_dd 
		FROM [Cosxlt-cdspdd] 
		WHERE nam * 12 + thang = @nam * 12 + @thang - 1
), KyNay AS(
SELECT ma_px, ma_sp, loai_yt 
	FROM [Cosxlt-cdspdd] a
	WHERE nam * 12 + thang = @nam * 12 + @thang
)
SELECT 'Thieu SL SPDD cuoi ky', Kytrc.*
	FROM Kytrc
	LEFT Join KyNay ON Kytrc.Ma_px = KyNay.Ma_px and Kytrc.ma_sp = KyNay.ma_sp and Kytrc.loai_yt = KyNay.Loai_yt
	Where Kytrc.sl_dd > 0 and KyNay.ma_sp is null
END





 



GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt];21 
(@nam udt_nam, @thang int)
as
Begin 
--2-1,Loai phan bo, tim cac yeu to khong co dinh muc
SELECT DISTINCT ma_px 
	into #dsPx21 
	from  #ct00Tmp
	where loai_cp = 2 and loai_pb = 1

SELECT *
	INTO #dmsl21
	FROM [Cosxlt-Cdspdd] a
	WHERE nam*13+ thang= @nam * 13 + @thang and  exists (select 1 from #dsPx21 b WHERE a.ma_px = b.ma_px)
	
SELECT *, isnull((select udt_tien from udt where 1=0), 0) as tien, isnull((select udt_tien_nt from udt where 1=0), 0) as tien_nt, isnull((select udt_gia from udt where 1=0), 0) * 0 as he_so
		INTO #Dmdmnvl
		FROM [Cosxlt-dmdmvtct] 
		WHERE YEAR(ngay_hl1)* 13+ MONTH(ngay_hl1)<= @nam* 13+ @thang
			AND (dbo.IsdateNull(ngay_hl2) = 1 OR YEAR(ngay_hl2)* 13+ MONTH(ngay_hl2)>= @nam * 13+ @thang ) 

SELECT DISTINCT 'YT 2-1, empty dmnvl', a.ma_sp 
	from #dmsl21 a
	left join #Dmdmnvl b on a.ma_sp = b.ma_sp
	where a.nam*13+ a.thang= @nam * 13 + @thang and b.ma_sp is null
END





--2-2,Loai phan bo, tim cac yeu to khong co he so

 



GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt];22 
(@nam udt_nam, @thang int)
as
Begin 

SELECT DISTINCT ma_px 
	into #dsPx22 
	from  #ct00Tmp
	where loai_cp = 2 and loai_pb = 2

SELECT *
	INTO #dmsl22
	FROM [Cosxlt-Cdspdd] a
	WHERE nam*13+ thang= @nam * 13 + @thang and  exists (select 1 from #dsPx22 b WHERE a.ma_px = b.ma_px)
	
SELECT *
		INTO #Dmdmhs
		FROM [cosxlt-dmpbct] 
		WHERE YEAR(ngay_hl1)* 13+ MONTH(ngay_hl1)<= @nam* 13+ @thang
			AND (dbo.IsdateNull(ngay_hl2) = 1 OR YEAR(ngay_hl2)* 13+ MONTH(ngay_hl2)>= @nam * 13+ @thang ) 

SELECT DISTINCT 'YT 2-2, empty dm he so', a.ma_sp 
	from #dmsl22 a
	left join #Dmdmhs b on a.ma_sp = b.ma_sp
	where a.nam*13+ a.thang= @nam * 13 + @thang and b.ma_sp is null
END




--Truong hop 2-3, 2-4, Tap hop theo phan xuong, phan bo theo (he so, gia thanh) cua yeu to khac	
--Phu thuoc yeu to, ma quen khai bao yeu to

 



GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt];23 
(@nam udt_nam, @thang int)
AS
BEGIN 
	SELECT 'Ko co yt phu thuoc', a.ma_ytcp 
		FROM [cosxlt-dmytcp] a
		Left join [cosxlt-dmpbytcp] b on a.ma_ytcp = b.ma_ytcp
		Where a.loai_pb IN (3,4) and b.ma_ytcp is null
		
END



------------------------------------------------------------------
--3-1,Loai phan bo, tim cac yeu to khong co dinh muc

 



GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt];31 
(@nam udt_nam, @thang int)
AS
BEGIN 
SELECT ma_px 
	INTO #dsPx31
	FROM dmbppx a
	WHERE  exists (select 1 from #ct00Tmp b where a.ma_bpht = b.ma_bpht AND loai_cp = 3 and loai_pb = 1)

SELECT *
	INTO #dmsl31
	FROM [Cosxlt-Cdspdd] a
	WHERE nam*13+ thang= @nam * 13 + @thang and  exists (select 1 from #dsPx31 b WHERE a.ma_px = b.ma_px)
	
SELECT *, isnull((select udt_tien from udt where 1=0), 0) as tien, isnull((select udt_tien_nt from udt where 1=0), 0) as tien_nt, isnull((select udt_gia from udt where 1=0), 0) * 0 as he_so
		INTO #Dmdmnvl31
		FROM [Cosxlt-dmdmvtct] 
		WHERE YEAR(ngay_hl1)* 13+ MONTH(ngay_hl1)<= @nam* 13+ @thang
			AND (dbo.IsdateNull(ngay_hl2) = 1 OR YEAR(ngay_hl2)* 13+ MONTH(ngay_hl2)>= @nam * 13+ @thang ) 

SELECT DISTINCT 'YT 3-1, empty dmnvl', a.ma_sp 
	from #dmsl31 a
	left join #Dmdmnvl31 b on a.ma_sp = b.ma_sp
	where a.nam*13+ a.thang= @nam * 13 + @thang and b.ma_sp is null
END




------------------------------------------------------------------
--3-2,Loai phan bo, tim cac yeu to khong co he so

 



GO
 CREATE PROCEDURE [dbo].[01-Check-Cosxlt];32 
(@nam udt_nam, @thang int)
AS
BEGIN 
SELECT ma_px 
	INTO #dsPx32
	FROM dmbppx a
	WHERE  exists (select 1 from #ct00Tmp b where a.ma_bpht = b.ma_bpht and loai_cp = 3 and loai_pb = 2)

SELECT *
	INTO #dmsl32
	FROM [Cosxlt-Cdspdd] a
	WHERE nam*13+ thang= @nam * 13 + @thang and exists (select 1 from #dsPx32 b where a.ma_px = b.ma_px)
	
SELECT *
		INTO #Dmdmhs32
		FROM [cosxlt-dmpbct] 
		WHERE YEAR(ngay_hl1)* 13+ MONTH(ngay_hl1)<= @nam* 13+ @thang
			AND (dbo.IsdateNull(ngay_hl2) = 1 OR YEAR(ngay_hl2)* 13+ MONTH(ngay_hl2)>= @nam * 13+ @thang ) 

SELECT DISTINCT 'YT 3-2, empty dm he so', a.ma_sp 
	from #dmsl32 a
	left join #Dmdmhs32 b on a.ma_sp = b.ma_sp
	where a.nam*13+ a.thang= @nam * 13 + @thang and b.ma_sp is null	

END




