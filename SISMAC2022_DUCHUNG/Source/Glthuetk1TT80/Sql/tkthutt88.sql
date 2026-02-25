drop table TT88PL43;
go
/****** Object:  Table [dbo].[Ctthuetk1tt88]    Script Date: 05/03/2022 8:46:00 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TT88PL43](	
	[Stt] [numeric](4, 0) NULL,
	[Ma_so0] [dbo].[udt_ma_so] NULL,
	[Ma_so] [dbo].[udt_ma_so] NULL,
	[Loai_ct] [char](2) NULL,
	[Cach_tinh0] [dbo].[udt_cong_thuc] NULL,
	[Cach_tinh] [dbo].[udt_cong_thuc] NULL,
	[ten_vt] [dbo].[udt_chi_tieu] NULL,
	[ten_vt2] [dbo].[udt_chi_tieu] NULL,
	[Type] [char](1) NULL,
	[Dbf] [char](10) NULL,	
	[Thue_suat10] [dbo].[udt_thue_suat] NULL,	
	[Thue_suat8] [dbo].[udt_thue_suat] NULL,
	[Thue_suat4] [dbo].[udt_thue_suat] NULL,
	[Ds] [numeric](18, 2) NULL,
	[Thue] [dbo].[udt_tien] NULL,	
	[Thue_nt] [dbo].[udt_tien_nt] NULL,
	[In_ck] [numeric](3, 0) NULL,
	[Bold] [numeric](3, 0) NULL,
	[Ids] [numeric](20, 0) NULL,
	[Iscal] [numeric](4, 0) NULL,
	[Auto] [numeric](1, 0) NULL,
	[Tag] [char](1) NULL,
	[Nam] [dbo].[udt_nam] NULL,
	[Ky] [numeric](2, 0) NULL,
	[Ma_so01] [dbo].[udt_ma_so] NULL,
	[Ma_so02] [dbo].[udt_ma_so] NULL,
	[Ma_dvcs] [dbo].[udt_ma_dvcs] NULL,
	[Script1] [nvarchar](4000) NULL,
	[Script2] [nvarchar](4000) NULL,
	[Cell01] [nvarchar](1000) NULL,
	[Cell02] [nvarchar](1000) NULL,
	[Type01] [char](1) NULL,
	[Type02] [char](1) NULL,
	[Loai_in] [char](1) NULL,
	[Ma_ms] [dbo].[udt_ma_ms_list] NULL
) ON [PRIMARY]
GO


drop table Ctthuetk1tt88;
go
/****** Object:  Table [dbo].[Ctthuetk1tt88]    Script Date: 05/03/2022 8:46:00 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Ctthuetk1tt88](
	[Form] [char](16) NULL,
	[Stt] [numeric](4, 0) NULL,
	[Ma_so0] [dbo].[udt_ma_so] NULL,
	[Ma_so] [dbo].[udt_ma_so] NULL,
	[Loai_ct] [char](2) NULL,
	[Cach_tinh0] [dbo].[udt_cong_thuc] NULL,
	[Cach_tinh] [dbo].[udt_cong_thuc] NULL,
	[Chi_tieu] [dbo].[udt_chi_tieu] NULL,
	[Chi_tieu2] [dbo].[udt_chi_tieu] NULL,
	[Type] [char](1) NULL,
	[Dbf] [char](10) NULL,
	[Ma_thue] [dbo].[udt_ma_thue] NULL,
	[Thue_suat] [dbo].[udt_thue_suat] NULL,
	[Tk_no] [dbo].[udt_tk_list] NULL,
	[Tk_co] [dbo].[udt_tk_list] NULL,
	[Ds] [numeric](18, 2) NULL,
	[Thue] [dbo].[udt_tien] NULL,
	[Ds_nt] [numeric](18, 2) NULL,
	[Thue_nt] [dbo].[udt_tien_nt] NULL,
	[In_ck] [numeric](3, 0) NULL,
	[Bold] [numeric](3, 0) NULL,
	[Ids] [numeric](20, 0) NULL,
	[Iscal] [numeric](4, 0) NULL,
	[Auto] [numeric](1, 0) NULL,
	[Tag] [char](1) NULL,
	[Nam] [dbo].[udt_nam] NULL,
	[Ky] [numeric](2, 0) NULL,
	[Ma_so01] [dbo].[udt_ma_so] NULL,
	[Ma_so02] [dbo].[udt_ma_so] NULL,
	[Ma_dvcs] [dbo].[udt_ma_dvcs] NULL,
	[Script1] [nvarchar](4000) NULL,
	[Script2] [nvarchar](4000) NULL,
	[Cell01] [nvarchar](1000) NULL,
	[Cell02] [nvarchar](1000) NULL,
	[Type01] [char](1) NULL,
	[Type02] [char](1) NULL,
	[Loai_in] [char](1) NULL,
	[Ma_ms] [dbo].[udt_ma_ms_list] NULL
) ON [PRIMARY]


GO

update Options set [value] = 'C:\Program Files (x86)\HTKK\DataFiles', [default]='C:\Program Files\HTKK300\DataFiles\0100727825' where [name] = 'K_XML';
go

delete command where menu_id = '35.01.06';
go
INSERT INTO command (menu_id,menu_id0,bar,bar2,short_bar,short_bar2,[procedure],store_proc, Vbrowse1,Ebrowse1, Vbrowse2,Ebrowse2,rep_file,title,title2,hide_yn,picture,process_pic,ma_phan_he,search,[location]) 
VALUES('35.01.06','35.00.00',N'Tờ khai thuế  01/GTGT TT88','VAT declaration sheet',N'Tờ khai thuế  01/GTGT','VAT declaration sheet ','Glthuetk1TT88.exe','Glthuetk1TT88',
N'tag:60:h=Chọn:FL;ma_so0:45:h=Stt:FL:HR;chi_tieu:500:h=Chỉ tiêu:FL;ma_so01:80:h=Mã số 1;ma_so02:80:h=Mã số 2;ds:130:h=Gt chưa thuế:N0:I0;thue:130:h=Thuế GTGT:N0:I0;cach_tinh:200:h=Cách tính;ma_thue:100:h=Mã thuế suất;tk_no:80:h=Tk nợ;tk_co:80:h=Tk có;ma_ms:80:h=Nhóm hđ;in_ck:60:h=In b/c:HR;type:60:IV|stt:45:h=Stt:E:FL:HC;ma_so:80:h=Mã số:E:FL:HC;ma_so0:80:h=Mã số 0:E:FL;ma_so01:80:h=Mã số 01:E:FL;ma_so02:80:h=Mã số 02:E:FL;loai_ct:60:h=Loại c.từ:E;chi_tieu:250:h=Chỉ tiêu:E;chi_tieu2:250:h=Chỉ tiêu 2:E;cach_tinh0:130:h=Cách tính 0:E;cach_tinh:130:h=Công thức:E;type:60:h=Loại:E;dbf:80:h=Bảng:E;ma_thue:100:h=Mã thuế:E;thue_suat:80:h=Thuế suất:E:N:I0;tk_no:80:h=Tk nợ:E;tk_co:80:h=Tk có:E;ma_ms:80:h=Nhóm hđ:E;in_ck:60:h=In:E:N;bold:60:h=In đậm:E:N;form:0:h=Mẫu:IV;mau_bc:130:h=Mẫu bc:IV',
'tag:50:h=Select:FL;ma_so0:45:h=No.:FL;chi_tieu2:705:h=Norm:FL;ma_so01:100:h=Code 1;ma_so02:100:h=Code 2;ds:120:h=Amount:N0:I0;thue:115:h=VAT:N0:I0;cach_tinh:150:h=Calculating method;ma_thue:100:h=Tax code;tk_no:80:h=Debit acct.;tk_co:80:h=Credit acct.;ma_ms:100:h=Tax group;type:50:IV;in_ck:80:h=Print:HR|stt:45:h=No.:E:FL:HC;ma_so:100:h=Form:E:FL:HC;ma_so0:100:h=Code 0:E:FL;ma_so01:100:h=Code 01:E:FL;ma_so02:100:h=Code 02:E:FL;loai_ct:50:h=Voucher type:E;chi_tieu:250:h=Norm:E;chi_tieu2:250:h=Norm 2:E;cach_tinh0:130:h=Calculating method 0:E;cach_tinh:130:h=Formula:E;type:50:h=Type:E;dbf:80:h=Table:E;ma_thue:100:h=Tax rate:E;thue_suat:80:h=Tax rates:E:N:I0;tk_no:100:h=Debit acct.:E;tk_co:100:h=Credit acct.:E;ma_ms:100:h=Invoice group:E;in_ck:50:h=Print:E:N;bold:50:h=Bold:E:N;form:0:h=Template:IV;mau_bc:130:h=Report form:IV',
'','',
'Glthuetk1TT88',N'Tờ khai thuế  01/GTGT TT88','VAT declaration sheet','0','danhmuc.png','','DM','to khai thue Glthuetk1TT88.exe','225,175,100,120,35,1,L')
go

delete dmmaubcct  WHERE mau_bc = 'glthuetk1TT88';
GO
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (NULL, CAST(1 AS Numeric(4, 0)), N'A       ', N'A       ', N'MS', N'', N'', N'Không phát sinh hoạt động mua, bán trong kỳ (đánh dấu "X")', N'No business activity period (mark "X")', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), NULL, CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'21      ', N'        ', N'CTY             ', NULL, NULL, N'<Cell CellID="I_36" CellID2="BS_52" Encode="1" Value="{0}" DefaultValue="False" Controltype="2" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct21" MaxLen="" MinValue="" MaxValue="" HelpContextID="D1121" />', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(2 AS Numeric(4, 0)), N'B       ', N'B       ', N'SD', N'', N'', N'Thuế GTGT còn được kỳ trước chuyển sang', N'VAT to be deducted transfering from prior period', N'1', N'CT00      ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'13311,13312,13313,1332', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'22      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_37" CellID2="CT_53" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct22" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1122" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(3 AS Numeric(4, 0)), N'C       ', N'C       ', N'MS', N'', N'', N'Kê khai thuế GTGT phải nộp Ngân sách nhà nước', N'VAT payable to state  budget', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'        ', N'CTY             ', N'', N'', N'', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(4 AS Numeric(4, 0)), N'I       ', N'100     ', N'MS', N'', N'', N'Hàng hoá, dịch vụ (HHDV) mua vào trong kỳ', N'Goods and services purchased in period', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'        ', N'CTY             ', N'', N'', N'', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(5 AS Numeric(4, 0)), N'1       ', N'110     ', N'  ', N'', N'', N'Giá trị và thuế GTGT của hàng hoá, dịch vụ mua vào', N'Valued and VAT of purchasing Goods and services', N'2', N'CTGT30    ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'133,33313', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'23      ', N'24      ', N'CTY             ', N'', N'', N'<Cell CellID="J_40" CellID2="BW_56" Encode="1" Value="0" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/GiaTriVaThueGTGTHHDVMuaVao/ct23" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1123"/>', N'<Cell CellID="L_40" CellID2="CT_56" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/GiaTriVaThueGTGTHHDVMuaVao/ct24" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1124"/>', N'1', N'1', NULL, N'#4,5,6')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (NULL, CAST(6 AS Numeric(4, 0)), N'a       ', N'a       ', N'SD', N'', N'', N'Trong đó: hàng hóa, dịch vụ nhập khẩu', N'In which: imported goods and services', N'1', N'CTGT30    ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'13312', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), NULL, CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'23a     ', N'24a     ', N'CTY             ', NULL, NULL, N'<Cell CellID="J_41" CellID2="BW_57" Encode="1" Value="0" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HangHoaDichVuNhapKhau/ct23a" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1125"/>', N'<Cell CellID="L_41" CellID2="CT_57" Encode="1" Value="0" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HangHoaDichVuNhapKhau/ct24a" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1126"/>', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(7 AS Numeric(4, 0)), N'2       ', N'120     ', N'  ', N'', N'110', N'Tổng số thuế GTGT được khấu trừ kỳ này', N'Total VAT to be deducted in period', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'25      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_42" CellID2="CT_58" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct25" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127"/>', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(8 AS Numeric(4, 0)), N'II      ', N'200     ', N'MS', N'', N'', N'Hàng hoá, dịch vụ bán ra trong kỳ', N'Goods and services sold in period', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'        ', N'CTY             ', N'', N'', N'', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(9 AS Numeric(4, 0)), N'1       ', N'210     ', N'PS', N'', N'', N'Hàng hóa, dịch vụ bán ra không chịu thuế GTGT', N'Goods and services sold- Tax free', N'2', N'CTGT20    ', N'KT              ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'26      ', N'        ', N'CTY             ', N'', N'', N'<Cell CellID="J_44" CellID2="BW_60" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct26" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1121"/>', N'', N'1', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(10 AS Numeric(4, 0)), N'2       ', N'220     ', N'MS', N'', N'220A+220B+220C+220D', N'Hàng hóa, dịch vụ bán ra chịu thuế GTGT ([27]=[29]+[30]+[32]+[32a]; [28]=[31]+[33])', N'Goods and services sold with VAT ([27]=[29]+[30]+[32]+[32a]; [28]=[31]+[33])', N'2', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(6930000.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(2 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'27      ', N'28      ', N'CTY             ', N'', N'', N'<Cell CellID="J_45" CellID2="BW_61" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuThueGTGT/ct27" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1122"/>', N'<Cell CellID="L_45" CellID2="CT_61" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuThueGTGT/ct28" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1123"/>', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(11 AS Numeric(4, 0)), N'a       ', N'220A    ', N'PS', N'', N'', N'Hàng hoá, dịch vụ bán ra chịu thuế suất 0%', N'Goods and services sold with 0% Tax rate', N'2', N'CTGT20    ', N'00              ', CAST(0.00 AS Numeric(6, 2)), N'', N'3331', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'29      ', N'        ', N'CTY             ', N'', N'', N'<Cell CellID="J_46" CellID2="BW_62" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct29" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1124"/>', N'', N'1', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(12 AS Numeric(4, 0)), N'b       ', N'220B    ', N'PS', N'', N'', N'Hàng hoá, dịch vụ bán ra chịu thuế suất 5%', N'Goods and services sold with 5% Tax rate', N'2', N'CTGT20    ', N'05, TS05        ', CAST(0.00 AS Numeric(6, 2)), N'', N'3331', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'30      ', N'31      ', N'CTY             ', N'', N'', N'<Cell CellID="J_47" CellID2="BW_63" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuTSuat5/ct30" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1125" />', N'<Cell CellID="L_47" CellID2="CT_63" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuTSuat5/ct31" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1126"/>', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(13 AS Numeric(4, 0)), N'c       ', N'220C    ', N'PS', N'', N'', N'Hàng hoá, dịch vụ bán ra chịu thuế suất 10%', N'Goods and services sold with 10% Tax rate', N'2', N'CTGT20    ', N'10              ', CAST(0.00 AS Numeric(6, 2)), N'', N'3331,1331', CAST(6930000.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'32      ', N'33      ', N'CTY             ', N'', N'', N'<Cell CellID="J_48" CellID2="BW_64" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuTSuat10/ct32" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127"/>', N'<Cell CellID="L_48" CellID2="CT_64" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/HHDVBRaChiuTSuat10/ct33" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1125"/>', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(14 AS Numeric(4, 0)), N'd       ', N'220D    ', N'PS', N'', N'', N'Hàng hoá, dịch vụ bán ra không tính thuế', N'Goods and services sold exemption Tax', N'2', N'CTGT20    ', N'KGTT            ', CAST(0.00 AS Numeric(6, 2)), N'', N'3331,1331', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'32a     ', N'        ', N'CTY             ', N'', N'', N'<Cell CellID="J_49" CellID2="BW_65" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct32a" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1126" />', N'', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(15 AS Numeric(4, 0)), N'3       ', N'230     ', N'MS', N'', N'210+220', N'Tổng doanh thu và thuế GTGT của HHDV bán ra ([34]=[26]+[27]; [35]=[28])', N'Total turnover and VAT of selling goods, services ([34]=[26]+[37]; [35]=[28]', N'2', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(6930000.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'34      ', N'35      ', N'CTY             ', N'', N'', N'<Cell CellID="J_50" CellID2="BW_66" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/TongDThuVaThueGTGTHHDVBRa/ct34" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N'<Cell CellID="L_50" CellID2="CT_66" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/TongDThuVaThueGTGTHHDVBRa/ct35" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N'1', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(16 AS Numeric(4, 0)), N'III     ', N'300     ', N'  ', N'', N'230-120', N'Thuế GTGT phát sinh trong kỳ ([36]=[35]-[25])', N'VAT arises in period [36]=[35]-[25]', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'36      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_51" CellID2="CT_67" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct36" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(17 AS Numeric(4, 0)), N'IV      ', N'400     ', N'  ', N'', N'', N'Điều chỉnh tăng, giảm thuế GTGT còn được khấu trừ của các kỳ trước', N'Increase/decrease adjustment  of VAT in period', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'        ', N'CTY             ', N'', N'', N'', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(18 AS Numeric(4, 0)), N'1       ', N'420     ', N'  ', N'Tự nhập', N'', N'Điều chỉnh giảm', N'Decrease adjustment  of VAT in period', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'37      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_53" CellID2="CT_69" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct37" MaxLen="" MinValue="0" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(19 AS Numeric(4, 0)), N'2       ', N'410     ', N'  ', N'Tự nhập', N'', N'Điều chỉnh tăng', N'Increase adjustment  of VAT in period', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'38      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_54" CellID2="CT_70" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct38" MaxLen="" MinValue="0" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(20 AS Numeric(4, 0)), N'V       ', N'500     ', N'  ', N'Tự nhập', N'', N'Thuế GTGT đã nộp ở địa phương khác của hoạt động kinh doanh xây dựng, lắp đặt, bán hàng, bất động sản ngoại tỉnh', N'Total VAT paid by business activities, installtion,  extra pvovincial sales', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'39a     ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_55" CellID2="CT_71" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct39a" MaxLen="" MinValue="0" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(21 AS Numeric(4, 0)), N'VI      ', N'600     ', N'MS', N'', N'', N'Xác định nghĩa vụ thuế GTGT phải nộp trong kỳ:', N'Define the duty VAT must be paid in period', N' ', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'        ', N'CTY             ', N'', N'', N'', N'', N' ', N' ', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(22 AS Numeric(4, 0)), N'1       ', N'610     ', N'MS', N'', N'300-B-410+420-500', N'Thuế GTGT phải nộp của hoạt động sản xuất kinh doanh trong kỳ ([40a]=[36]-[22]+[37]-[38]-[39]≥ 0)', N'VAT paid by business activities in period (if ([40a]=[36]-[22]+[37]-[38]-[39] >0)', N'3', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(6 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'40a     ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_57" CellID2="CT_73" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct40a" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(23 AS Numeric(4, 0)), N'2       ', N'620     ', N'  ', N'Tự nhập', N'', N'Thuế GTGT mua vào của dự án đầu tư được bù trừ với thuế GTGT còn phải nộp của hoạt động sản xuất kinh doanh cùng kỳ tính thuế', N'VAT purchase of investment projects (the provinces and cities directly under the Central Govemment)  are compensated with the va', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'40b     ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_58" CellID2="CT_74" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct40b" MaxLen="" MinValue="0" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(24 AS Numeric(4, 0)), N'3       ', N'630     ', N'MS', N'', N'610-620', N'Thuế GTGT còn phải nộp trong kỳ ([40]=[40a]-[40b])', N'VAT must be paid in period ([40]=[40a]-[40b])', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(693000.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(0 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'40      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_59" CellID2="CT_75" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct40" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(25 AS Numeric(4, 0)), N'4       ', N'640     ', N'MS', N'', N'300-B-410+420-500', N'Thuế GTGT chưa khấu trừ hết kỳ này (nếu [41]=[36]-[22]+[37]-[38]-[39]< 0)', N'VAT not deducted in this period (if ([41]=[36]-[22]+[37]-[38]-[39]<0)', N'4', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(6 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'41      ', N'CTY             ', N'', N'repl Ds_nt with 0, Ds with 0 for Ds < 0  repl Thue_nt with 0, Thue with 0 for Thue < 0', N'', N'<Cell CellID="L_60" CellID2="CT_76" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct41" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(26 AS Numeric(4, 0)), N'4.1     ', N'641     ', N'MS', N'Tự nhập', N'', N'Tổng số thuế GTGT đề nghị hoàn', N'VAT to be asked for returning in this period', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'42      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_61" CellID2="CT_77" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct42" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N' ', N'1', NULL, N'')
INSERT [dbo].[Ctthuetk1tt88] ([Form], [Stt], [Ma_so0], [Ma_so], [Loai_ct], [Cach_tinh0], [Cach_tinh], [Chi_tieu], [Chi_tieu2], [Type], [Dbf], [Ma_thue], [Thue_suat], [Tk_no], [Tk_co], [Ds], [Thue], [Ds_nt], [Thue_nt], [In_ck], [Bold], [Ids], [Iscal], [Auto], [Tag], [Nam], [Ky], [Ma_so01], [Ma_so02], [Ma_dvcs], [Script1], [Script2], [Cell01], [Cell02], [Type01], [Type02], [Loai_in], [Ma_ms]) VALUES (N'                ', CAST(27 AS Numeric(4, 0)), N'4.2     ', N'642     ', N'MS', N'', N'640-641', N'Thuế GTGT còn được khấu trừ chuyển kỳ sau ([43]=[41]-[42])', N'VAT to be deducted transfering to next period ([43]=[41]-[42])', N'1', N'          ', N'                ', CAST(0.00 AS Numeric(6, 2)), N'', N'', CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(0.00 AS Numeric(18, 2)), CAST(0.00 AS Numeric(16, 2)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(3, 0)), CAST(1 AS Numeric(20, 0)), CAST(0 AS Numeric(4, 0)), CAST(0 AS Numeric(1, 0)), N' ', CAST(2022 AS Numeric(4, 0)), CAST(3 AS Numeric(2, 0)), N'        ', N'43      ', N'CTY             ', N'', N'', N'', N'<Cell CellID="L_62" CellID2="CT_78" Encode="1" Value="{0}" DefaultValue="0" Controltype="16" Path="HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ct43" MaxLen="" MinValue="-99999999999999" MaxValue="99999999999999" HelpContextID="D1127" />', N'1', N'1', NULL, N'')
GO

drop proc glthuetk1TT88;
go
/****** Object:  StoredProcedure [dbo].[glthuetk1TT88]    Script Date: 04/03/2022 8:36:19 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


Create PROCEDURE [dbo].[glthuetk1TT88]
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Ma_dvcs udt_para_ma_dm,
@Advance VARCHAR(8000) = '',
@ReCall VARCHAR(8000) = '*'
AS
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN
     

if dbo.trim(@Advance)= '' 
	SET @Advance = '1=1'    
SET @Advance = @Advance + ' AND ma_dvcs like ''' + @Ma_dvcs + '%'''

-- EXEC [dbo].[glthuetk1tt88] 8,2012,8,2012,'CTY','','0'

SELECT ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, *
INTO #tmpGlthuetk1TT88
FROM Ctthuetk1tt88
WHERE nam = @Year2 AND ky = @Period2

IF NOT EXISTS(SELECT TOP 1 1 FROM #tmpGlthuetk1TT88)
	BEGIN
		INSERT INTO #tmpGlthuetk1TT88(RecNo, Form, Stt, Ma_so0, Ma_so,Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  ROW_NUMBER() OVER(ORDER BY stt) AS RecNo, Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms
		FROM dmmaubcct
		WHERE mau_bc = 'glthuetk1TT88'

		INSERT INTO Ctthuetk1tt88(Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag,ma_dvcs, Nam, Ky, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms)
		SELECT  Form, Stt, Ma_so0, Ma_so, Loai_ct, Cach_tinh0, Cach_tinh, Chi_tieu, Chi_tieu2, Type, Dbf, Ma_thue, Thue_suat, Tk_no, Tk_co, Ds, Thue, Ds_nt, Thue_nt, In_ck, Bold, Ids, Iscal, Auto, Tag, @Ma_dvcs, @Year2, @Period2, Ma_so01, Ma_so02, Script1, Script2, Cell01, Cell02, Type01, Type02, ma_ms
		FROM #tmpGlthuetk1TT88
		EXEC [dbo].[glthuetk1TT88];2 @Period1, @Year1, @Period2, @Year2,@Ma_dvcs,@Advance, '*' 
	END
ELSE
begin
	IF @ReCall = ''
		RETURN 	
		
	Update a set a.Form = b.Form, a.Stt = b.stt, a.Ma_so0 = b.Ma_so0, a.Ma_so = b.ma_so, a.Loai_ct = b.loai_ct, a.Cach_tinh0 = b.Cach_tinh0, a.Cach_tinh = b.Cach_tinh, a.Chi_tieu = b.Chi_tieu, a.Chi_tieu2 = b.Chi_tieu2, a.Type = b.Type, a.Dbf = b.Dbf, a.Ma_thue = b.Ma_thue, a.Thue_suat = b.Thue_suat, a.Tk_no = b.Tk_no, a.Tk_co = b.Tk_co,a.In_ck = b.In_ck
			, a.Bold = b.Bold, a.Ids = b.Ids, a.Iscal = b.Iscal, a.Auto = b.Auto, a.Tag = b.Tag,a.Nam = b.Nam, a.Ky = b.Ky, a.Ma_so01 = b.Ma_so01, a.Ma_so02 = b.Ma_so02, a.Script1 = b.Script1, a.Script2 = b.Script2, a.Cell01 = b.Cell01, a.Cell02 = b.Cell02, a.Type01 = b.Type01, a.Type02 = b.Type02, a.ma_ms = b.ma_ms
	FROM #tmpGlthuetk1TT88 a INNER JOIN dmmaubcct b ON a.Stt = b.Stt
	WHERE b.mau_bc = 'glthuetk1TT88' 

	EXEC [dbo].[Glthuetk1TT88];2 @Period1, @Year1, @Period2, @Year2, @Ma_dvcs,@Advance, @ReCall 
						
	Update a set a.Form = b.Form, a.Stt = b.stt, a.Ma_so0 = b.Ma_so0, a.Ma_so = b.ma_so, a.Loai_ct = b.loai_ct, a.Cach_tinh0 = b.Cach_tinh0, a.Cach_tinh = b.Cach_tinh, a.Chi_tieu = b.Chi_tieu, a.Chi_tieu2 = b.Chi_tieu2, a.Type = b.Type, a.Dbf = b.Dbf, a.Ma_thue = b.Ma_thue, a.Thue_suat = b.Thue_suat, a.Tk_no = b.Tk_no, a.Tk_co = b.Tk_co,a.In_ck = b.In_ck
			, a.Bold = b.Bold, a.Ids = b.Ids, a.Iscal = b.Iscal, a.Auto = b.Auto, a.Tag = b.Tag,a.ma_dvcs = b.ma_dvcs, a.Nam = b.Nam, a.Ky = b.Ky, a.Ma_so01 = b.Ma_so01, a.Ma_so02 = b.Ma_so02, a.Script1 = b.Script1, a.Script2 = b.Script2, a.Cell01 = b.Cell01, a.Cell02 = b.Cell02, a.Type01 = b.Type01, a.Type02 = b.Type02, a.ma_ms = b.ma_ms
		from Ctthuetk1tt88 a, #tmpGlthuetk1TT88 b
		where a.ma_so = b.ma_so and a.nam = b.nam and a.ky = b.ky
	
end 

SELECT CAST(0 AS BIT) AS tag, recno, form, stt,
loai_ct, cach_tinh0, cach_tinh, chi_tieu, chi_tieu2, type, dbf,
ma_thue, thue_suat, tk_no, tk_co, ds, thue, ds_nt, thue_nt,
in_ck, bold, ids, iscal, auto, nam, ky,
ma_so, rtrim(ma_so0) as ma_so0,
CASE WHEN LEN(RTRIM(ma_so01)) = 0 THEN '' ELSE '[' + RTRIM(ma_so01) + ']' END AS ma_so01,
CASE WHEN LEN(RTRIM(ma_so02)) = 0 THEN '' ELSE '[' + RTRIM(ma_so02) + ']' END AS ma_so02,
script1, script2, cell01, cell02, type01, type02, ma_ms
from #tmpglthuetk1TT88
order by stt

END

GO
/****** Object:  NumberedStoredProcedure [dbo].[glthuetk1TT88];2    Script Date: 04/03/2022 8:36:19 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



Create PROCEDURE [dbo].[glthuetk1TT88];2 --Calculate
@Period1 int,
@Year1 udt_nam,
@Period2 int,
@Year2 udt_nam,
@Ma_dvcs udt_para_ma_dm,
@Advance VARCHAR(8000),
@ReCall VARCHAR(8000) = ''
AS
BEGIN
	IF @ReCall = ''
	RETURN 	

	DECLARE @Round INT, @Round_nt INT
	SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
	SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'

	DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	SELECT @Ngay_ct1 = CAST( CAST(@Year1 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period1 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME),
			@Ngay_ct2 = DATEADD(day, -1, DATEADD(month, 1, CAST( CAST(@Year2 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period2 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME)))
			
			
	DECLARE @Cmd NVARCHAR(4000)

	SELECT ma_dvcs,tk, du_no00 no_dk, du_co00 co_dk,
	du_no_nt00 no_dk_nt, du_co_nt00 co_dk_nt
	INTO #dk
	FROM cdtk11
	WHERE 1 = 0


	EXEC [dbo].GetSDTk_dvcs 0, @Ngay_ct1, @Advance, 'INSERT INTO #dk(ma_dvcs,tk, no_dk, co_dk, no_dk_nt, co_dk_nt)';

	DECLARE @Rec INT, @Count INT
	DECLARE @Loai_ct udt_para_ma_dm,@Tk_no udt_para_ma_dm,@Tk_co udt_para_ma_dm,
	@Dbf VARCHAR(50),@Ma_so udt_para_ma_dm,@Cach_tinh udt_cong_thuc,@No VARCHAR(50),
	@Ma_thue udt_para_ma_dm,@Ma_ms udt_para_ma_dm

	DECLARE @Ds udt_tien,@Ds_nt udt_tien_nt,
	@Thue udt_tien,@Thue_nt udt_tien_nt

	SELECT @Rec = 1, @Count = MAX(RecNo) FROM #tmpglthuetk1TT88	

	WHILE @Rec <= @Count
	BEGIN
		SELECT @Loai_ct = RTRIM(loai_ct), @Tk_no = tk_no, @Tk_co = tk_co,
		@Ma_Thue = RTRIM(ma_thue), @Ma_ms = RTRIM(ma_ms), 
		@Dbf = dbf, @Ma_so = ma_so, @Cach_tinh = cach_tinh,
		@Ds = Ds, @Ds_nt = Ds_nt,
		@Thue = Thue, @Thue_nt = Thue_nt
		FROM #tmpglthuetk1TT88
		WHERE RecNo = @Rec

		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

		IF LEN(@Ma_so) = 0 OR LEN(@Cach_tinh) > 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE 			
		END
		              
		IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE
		END


		IF @Loai_ct = 'SD'
		BEGIN

			IF LEN(@Tk_no) > 0 --Tk no	
					SELECT @Ds = SUM(no_dk - co_dk), @Ds_nt = SUM(no_dk_nt - co_dk_nt)
					FROM #dk
					WHERE dbo.InList(tk, @Tk_no, ',') = 1;	
			ELSE --Tk_co			
					SELECT @Ds = SUM(co_dk - no_dk), @Ds_nt = SUM(co_dk_nt - no_dk_nt)
					FROM #dk
					WHERE dbo.InList(tk, @Tk_co, ',') = 1;			
			SELECT @Thue = @Ds, @Thue_nt = @Ds_nt
		 END
		ELSE
		BEGIN
			IF @Dbf  = 'CT00'
				BEGIN
					SELECT @Ds = SUM(ps_no + ps_co), @Ds_nt = SUM(Ps_no_nt + ps_co_nt)
					FROM ct00
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					AND (ma_dvcs LIKE @ma_dvcs + '%')
					AND (LEN(@Tk_no) = 0 OR (ps_no != 0 AND dbo.InList(tk, @Tk_no, ',') = 1))
					AND (LEN(@Tk_co) = 0 OR (ps_no != 0 AND dbo.InList(tk_du, @Tk_co, ',') = 1));
				END
			ELSE
			IF @Dbf = 'CTGT20'
				BEGIN
					SELECT @Ds = SUM(t_tien2), @Ds_nt = SUM(t_tien_nt2),
					@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
					FROM ctgt20
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					 AND (ma_dvcs LIKE @ma_dvcs + '%')
					 --AND  ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
					 AND ((1=1 and @ma_thue = '') or (ma_thue in (Select ltrim(rtrim(items)) From dbo.split(@ma_thue,','))))
					 AND (LEN(@Tk_co) = 0 OR dbo.InList(CASE WHEN ma_ct IN ('HD3') THEN tk_du ELSE tk_thue_co END, @Tk_co, ',') = 1)
					 AND (LEN(@Tk_no) = 0 OR dbo.InList(CASE WHEN ma_ct IN ('HD3') THEN tk_thue_co ELSE tk_du END, @Tk_no, ',') = 1);
					 
				
				END
			ELSE
			   IF @Dbf = 'CTGT30'
				BEGIN
					SELECT @Ds = SUM(t_tien), @Ds_nt = SUM(t_tien_nt),
					@Thue = SUM(t_thue), @Thue_nt = SUM(t_thue_nt)
					FROM v_ctgt30tt26
					WHERE ngay_ct BETWEEN @Ngay_ct1 AND @Ngay_ct2
					AND (ma_dvcs LIKE @ma_dvcs + '%')
					--AND ma_thue = CASE WHEN @Ma_thue = '' THEN ma_thue ELSE @Ma_thue END
					AND ((1=1 and @ma_thue = '') or (ma_thue in (Select ltrim(rtrim(items)) From dbo.split(@ma_thue,','))))
					AND (LEN(@Tk_no) = 0 OR dbo.InList(tk_thue_no, @Tk_no, ',') = 1)
					AND (LEN(@Tk_co) = 0 OR dbo.InList(tk_du, @Tk_co, ',') = 1)
					AND (LEN(@Ma_ms) = 0 OR (LEFT(@Ma_ms, 1) = '#' AND dbo.InList(RTRIM(ma_ms), SUBSTRING(@Ma_ms, 2, LEN(@Ma_ms) -1), ',') = 0)
					OR (LEFT(@Ma_ms, 1) != '#' AND dbo.InList(RTRIM(ma_ms), @Ma_ms, ',') = 1));
				END
			END
			SELECT @Ds = ISNULL(@ds, 0), @Ds_nt = ISNULL(@ds_nt, 0),
			       @thue = ISNULL(@thue, 0), @thue_nt = ISNULL(@thue_nt, 0)
			SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
			       @thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)

			UPDATE #tmpglthuetk1TT88 SET ds = @Ds, ds_nt = @Ds_nt,
			                             thue = @Thue, thue_nt = @Thue_nt
			WHERE RecNo = @Rec

			SET @Rec = @Rec + 1
		END;
	    

	SELECT @Rec = 1

	--PRINT 'Begin call ms'
	WHILE @Rec <= @Count
	BEGIN

		SELECT @Ma_so = ma_so, @Cach_tinh = cach_tinh
		FROM #tmpglthuetk1TT88
		WHERE RecNo = @Rec

		SET @No = LTRIM(STR(@Rec))
		SET @No = REPLICATE('0', 3 - LEN(@No)) + @No


		IF LEN(@Cach_tinh) = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE --T�nh theo sd/ps
		END
		
		IF @ReCall != '*' AND dbo.InList(@No, @ReCall, ',') = 0
		BEGIN
			SET @Rec = @Rec + 1
			CONTINUE
		END
		
		SELECT @Ds = 0, @Ds_nt = 0, @Thue = 0, @Thue_nt = 0
		EXEC dbo.glthuetk1TT88;3 @Rec, @Ma_so, @Cach_tinh,
		@Ds OUTPUT, @Ds_nt OUTPUT,
		@Thue OUTPUT, @Thue_nt OUTPUT,
		@ReCall

		SET @Rec = @Rec + 1
	END;

	UPDATE #tmpglthuetk1TT88 SET Ds = 0, Ds_nt = 0 WHERE Type in ('1','3','4')
	UPDATE #tmpglthuetk1TT88 SET Thue = 0, Thue_nt = 0 WHERE Type = '0'

	UPDATE #tmpglthuetk1TT88 set thue=(case when Thue < 0 then 0 else thue end),thue_nt=(case when Thue_nt < 0 then 0 else thue_nt end) where Type='3'
	UPDATE #tmpglthuetk1TT88 set thue=(case when Thue > 0 then 0 else abs(thue) end),thue_nt=(case when Thue_nt > 0 then 0 else abs(thue_nt) end) where Type='4'

	declare @thue610 udt_tien, @thue620 udt_tien,@thue640 udt_tien,@thue641 udt_tien
	set @thue610 = (select sum(isnull(thue,0)) from #tmpglthuetk1TT88 where ma_so='610')
	set @thue620 = (select sum(isnull(thue,0)) from #tmpglthuetk1TT88 where ma_so='620')
	set @thue640 = (select sum(isnull(thue,0)) from #tmpglthuetk1TT88 where ma_so='640')
	set @thue641 = (select sum(isnull(thue,0)) from #tmpglthuetk1TT88 where ma_so='641')

	update #tmpglthuetk1TT88 set thue = @thue610-@thue620 where ma_so='630'
	update #tmpglthuetk1TT88 set thue = @thue640-@thue641 where ma_so='642'
	update #tmpglthuetk1TT88 set thue = 0,thue_nt=0,ds=0,ds_nt=0 where ma_so01='' and ma_so02=''

	UPDATE Ctthuetk1tt88  SET ds = t.ds, ds_nt = t.ds_nt,
	                          thue = t.thue, thue_nt = t.thue_nt
	FROM Ctthuetk1tt88 s LEFT  JOIN #tmpglthuetk1TT88 t ON s.ma_so = t.ma_so
	WHERE s.nam = @Year2 AND s.Ky = @Period2	

END

GO
/****** Object:  NumberedStoredProcedure [dbo].[glthuetk1TT88];3    Script Date: 04/03/2022 8:36:19 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create PROCEDURE [dbo].[glthuetk1TT88];3
@Rec INT,@Ma_so udt_para_ma_dm,
@Cach_tinh udt_cong_thuc,
@Ds udt_tien OUTPUT,
@Ds_nt udt_tien_nt OUTPUT, 
@Thue udt_tien OUTPUT,
@Thue_nt udt_tien_nt OUTPUT,
@ReCall VARCHAR(8000) = ''

AS
BEGIN
DECLARE @Round INT, @Round_nt INT
SELECT @Round = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND'
SELECT @Round_nt = CAST(RTRIM(value) AS INT) FROM sysvar WHERE RTRIM(name) = 'M_ROUND_NT'


DECLARE @No udt_para_ma_dm,@No1 udt_para_ma_dm
SET @No = LTRIM(STR(@Rec))
SET @No = REPLICATE('0', 3 - LEN(@No)) + @No

DECLARE @Rec1 INT, 
        @Ma_so1 udt_para_ma_dm,
        @Cach_tinh1 udt_cong_thuc
DECLARE @Ds1 udt_tien, 
        @Ds_nt1 udt_tien_nt, 
		@Thue1 udt_tien, 
		@Thue_nt1 udt_tien_nt

SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0

SELECT identity(int,1,1) as ID, items code, operator
INTO #CodeList
FROM dbo.formulasplit(@Cach_tinh, '+-')

DECLARE @Code VARCHAR(50),@Operator CHAR(1),@CurrentOperator CHAR(1)
DECLARE @ID INT, @Count INT
SELECT @Count = MAX(ID) FROM #CodeList

SET @CurrentOperator = '+'

SET @ID = 1
WHILE @ID <= @Count    --Duyet toan tu va toan hang
BEGIN 
	SELECT @Code = LTRIM(RTRIM(code)), @Operator = LTRIM(RTRIM(operator))
	FROM #CodeList
	WHERE ID = @ID

	SELECT @Rec1 = RecNo, @Ma_so1 = ma_so, @Cach_tinh1 = cach_tinh,
	@Ds1 = isnull(Ds,0), @Ds_nt1 = isnull(Ds_nt,0),
	@Thue1 = isnull(Thue,0), @Thue_nt1 = isnull(Thue_nt,0)
	FROM #tmpglthuetk1TT88
	WHERE RTRIM(ma_so) = @Code

	SET @No1 = LTRIM(STR(@Rec1))
	SET @No1 = REPLICATE('0', 3 - LEN(@No1)) + @No1
	    
	IF RTRIM(@Cach_tinh1) = '' OR (@ReCall != '' AND dbo.InList(@No1, @ReCall, ',') = 0)
	BEGIN
		       
		IF @CurrentOperator = '+'
			SELECT @Ds = @Ds + @Ds1,
			@Ds_nt = @Ds_nt + @Ds_nt1,
			@Thue = @Thue + @Thue1,
			@Thue_nt = @Thue_nt + @Thue_nt1
		ELSE	
			SELECT @Ds = @Ds - @Ds1,
			@Ds_nt = @Ds_nt - @Ds_nt1,
			@Thue = @Thue - @Thue1,
			@Thue_nt = @Thue_nt - @Thue_nt1	
		SET @ID = @ID + 1
		SET @CurrentOperator = @Operator
		CONTINUE
	END

	SELECT @Ds1 = 0, @Ds_nt1 = 0, @Thue1 = 0, @Thue_nt1 = 0
	EXEC dbo.glthuetk1TT88;3 @Rec1, @Ma_so1, @Cach_tinh1,
	                     @Ds1 OUTPUT, @Ds_nt1 OUTPUT,
	                     @Thue1 OUTPUT, @Thue_nt1 OUTPUT,
	                     @ReCall

	IF @CurrentOperator = '+'
		SELECT  @Ds = @Ds + @Ds1,
				@Ds_nt = @Ds_nt + @Ds_nt1,
				@Thue = @Thue + @Thue1,
				@Thue_nt = @Thue_nt + @Thue_nt1
	ELSE
		SELECT  @Ds = @Ds - @Ds1,
				@Ds_nt = @Ds_nt - @Ds_nt1,
				@Thue = @Thue - @Thue1,
				@Thue_nt = @Thue_nt - @Thue_nt1
	SET @ID = @ID + 1
	SET @CurrentOperator = @Operator
END

  IF @ReCall = '*' OR dbo.InList(@No, @ReCall, ',') = 1
	BEGIN
		SELECT @Ds = ROUND(@ds, @Round), @Ds_nt = ROUND(@ds_nt, @Round_nt),
		@thue = ROUND(@thue, @Round), @thue_nt = ROUND(@thue_nt, @Round_nt)

		UPDATE #tmpglthuetk1TT88 SET Ds = @Ds, Ds_nt = @Ds_nt,
		Thue = @Thue, Thue_nt = @Thue_nt
		WHERE RecNo = @Rec
	END
END


go


drop proc htkkpl43;
go

create proc htkkpl43
@Year1 udt_nam,
@Year2 udt_nam,
@Period1 int,
@Period2 int
as
DECLARE @Ngay_ct1 udt_ngay_ct,@Ngay_ct2 udt_ngay_ct
	SELECT @Ngay_ct1 = CAST( CAST(@Year1 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period1 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME),
			@Ngay_ct2 = DATEADD(day, -1, DATEADD(month, 1, CAST( CAST(@Year2 AS VARCHAR(4)) +
					RIGHT('0' + CAST(@Period2 AS VARCHAR(2)), 2) +
					RIGHT('0' + CAST(1 AS VARCHAR(2)), 2) 
			AS DATETIME)))


select identity(int,1,1) as stt, ma_vt,thue_suat,SUM(tien2) tien,SUM(tien_nt2) tien_nt, Round((SUM(tien2) * 0.02),0) tien_gt,   ROund((SUM(tien_nt2) * 0.02),0) tien_gt_nt,10 as thue10,8 as thue8, 4 as thue4
 into #tmppl43 from ct70 
where ct70.stt_rec in (select stt_rec from ctgt20 where ngay_ct between @Ngay_ct1 and @Ngay_ct2 and thue_suat =10 or thue_suat=4  ) and ngay_ct between @Ngay_ct1 and @Ngay_ct2 and  ma_ct like 'HD%' and thue_suat =10 or thue_suat=4 
group by ma_vt, thue_suat

select * from #tmppl43
go

