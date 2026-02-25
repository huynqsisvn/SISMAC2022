using SasControls;
using SasErrorLib;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Text;
using System.Windows;

namespace TKTCNKD
{
    internal static class HTKK
    {

        private static bool IsWinVistaOrHigher()
        {
            return Environment.OSVersion.Version.Major >= 6;
        }

        private static object GetValue(object value, object type)
        {
            Debug.WriteLine(string.Format("Type: {0}, Value: {1}", type, value));
            int num1;
            switch (type)
            {
                case DBNull _:
                case null:
                    num1 = 0;
                    break;
                default:
                    num1 = !(type.ToString().Trim() != "1") ? 1 : 0;
                    break;
            }
            if (num1 == 0)
                return (object)"";
            int num2;
            switch (value)
            {
                case DBNull _:
                case null:
                    num2 = 0;
                    break;
                default:
                    num2 = !(value.ToString().Trim() == "") ? 1 : 0;
                    break;
            }
            if (num2 == 0)
                return (object)"0";
            return value is Decimal num3 ? (object)num3.ToString("0") : value;
        }


        public static bool Save(string fileName, DataTable data)
        {
            if (File.Exists(fileName) && ExMessageBox.Show(3105, StartupBase.SasObj, string.Format("Tập tin [{0}] đã tồn tại, có ghi đè không?", fileName), "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return false;
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(fileName);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);

            string B_6 = "False";
            string B_8 = "False";
            string B_10 = "False";
            string B_13 = "False";
            string B_15 = "False";
            string B_17 = "False";

            List<string> stringList = new List<string>();
            stringList.Add("<?xml version=\"1.0\" encoding=\"utf-8\"?>");

            stringList.Add("<!-- edited with XML Spy v4.1 U (http://www.xmlspy.com) by CMCSoft-->");
            stringList.Add("<!DOCTYPE Sections SYSTEM \"..\\..\\InterfaceTemplates\\Schema.dtd\"[]>");
            stringList.Add("<Sections Version=\"4.6.5\">");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"AB_36\" CellID2=\"H_69\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"nullAB36\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5123\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"B_6\" CellID2=\"D_17\" Encode=\"1\" Value=\"" + B_6 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/hkdcnkdnopthuekhoan\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c1\" />");
            stringList.Add("<Cell CellID=\"B_8\" CellID2=\"D_19\" Encode=\"1\" Value=\"" + B_8 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/cnkdnopps\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c2\" />");
            stringList.Add("<Cell CellID=\"B_10\" CellID2=\"D_21\" Encode=\"1\" Value=\"" + B_10 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/tccnkhainopthay\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c3\" />");
            stringList.Add("<Cell CellID=\"B_13\" CellID2=\"D_23\" Encode=\"1\" Value=\"" + B_13 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/hkdcnkdnopkekhai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c4\" />");
            stringList.Add("<Cell CellID=\"B_15\" CellID2=\"D_25\" Encode=\"1\" Value=\"" + B_15 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/hkdcnkdnnxddoanhthu\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c5\" />");
            stringList.Add("<Cell CellID=\"B_17\" CellID2=\"D_27\" Encode=\"1\" Value=\"" + B_17 + "\" Controltype=\"2\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/hkdchuyendoipptinhthue\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51c6\" />");
            stringList.Add("<Cell CellID=\"F_46\" CellID2=\"H_86\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/NNT/tenNNT\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5105\" />");
            stringList.Add("<Cell CellID=\"G_48\" CellID2=\"H_89\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct05\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5105\" />");
            stringList.Add("<Cell CellID=\"F_50\" CellID2=\"H_91\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct06\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5106\" />");
            stringList.Add("<Cell CellID=\"F_52\" CellID2=\"AM_99\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/NNT/mst\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5105\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"1\" id=\"1\" TableName=\"01_CNKD_1\" TablePath=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT08/NNgheKDoanh\" iColumnSTT=\"28\" TableSTTValue=\"1\" iColumnSTTReport=\"29\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>57</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>102</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>59</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>104</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"F\" CellID2=\"H\" Encode=\"0\" Value=\"\" Controltype=\"37\" DefaultValue=\"\" Path=\"tenNNgheKDoanh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5108\" />");
            stringList.Add("<Cell CellID=\"AC\" CellID2=\"AC\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"maNNgheKDoanh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51\" />");
            stringList.Add("</RowInfo>");
            stringList.Add("<RowData RowDisplay=\"1\">###</RowData>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"F_61\" CellID2=\"G_106\" Encode=\"1\" Value=\"False\" Controltype=\"2\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct08a\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5108a\" />");
            stringList.Add("<Cell CellID=\"F_63\" CellID2=\"H_108\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,00\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct09\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5109\" />");
            stringList.Add("<Cell CellID=\"S_63\" CellID2=\"T_108\" Encode=\"1\" Value=\"False\" Controltype=\"2\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct09a\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5109a\" />");
            stringList.Add("<Cell CellID=\"J_65\" CellID2=\"L_110\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct10\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999\" HelpContextID=\"G5110\" />");
            stringList.Add("<Cell CellID=\"H_67\" CellID2=\"J_112\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT11/tuGio\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"23\" HelpContextID=\"G51111\" />");
            stringList.Add("<Cell CellID=\"J_67\" CellID2=\"L_112\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT11/tuPhut\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"59\" HelpContextID=\"G51112\" />");
            stringList.Add("<Cell CellID=\"N_67\" CellID2=\"O_112\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT11/denGio\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"23\" HelpContextID=\"G51113\" />");
            stringList.Add("<Cell CellID=\"P_67\" CellID2=\"Q_112\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT11/denPhut\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"59\" HelpContextID=\"G51114\" />");
            stringList.Add("<Cell CellID=\"P_72\" CellID2=\"V_120\" Encode=\"1\" Value=\"False\" Controltype=\"2\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12a_tdtt\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51121\" />");
            stringList.Add("<Cell CellID=\"H_74\" CellID2=\"G_128\" Encode=\"0\" Value=\"\" Controltype=\"5\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12d_tenTinh\" SelectedValue=\"AC_74\" ChildCell=\"H_76\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51122\" />");
            stringList.Add("<Cell CellID=\"AC_74\" CellID2=\"AC_128\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12d_maTinh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51123\" />");
            stringList.Add("<Cell CellID=\"H_76\" CellID2=\"L_126\" Encode=\"0\" Value=\"\" Controltype=\"6\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12d_tenQuan\" SelectedValue=\"AC_76\" ParentCell=\"AC_74\" ChildCell=\"H_78\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51124\" />");
            stringList.Add("<Cell CellID=\"AC_76\" CellID2=\"AC_126\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12d_maQuan\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51125\" />");
            stringList.Add("<Cell CellID=\"H_78\" CellID2=\"H_124\" Encode=\"0\" Value=\"\" Controltype=\"7\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12c_tenPhuong\" SelectedValue=\"AC_78\" ParentCell=\"AC_76\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51126\" />");
            stringList.Add("<Cell CellID=\"AC_78\" CellID2=\"AC_124\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12c_maPhuong\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51127\" />");
            stringList.Add("<Cell CellID=\"H_80\" CellID2=\"J_122\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12b_soNha\" MaxLen=\"100\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51128\" />");
            stringList.Add("<Cell CellID=\"H_82\" CellID2=\"V_130\" Encode=\"1\" Value=\"False\" Controltype=\"2\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT12/ct12e_kdbiengioi\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51129\" />");
            stringList.Add("<Cell CellID=\"H_86\" CellID2=\"G_146\" Encode=\"0\" Value=\"\" Controltype=\"5\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13d_tenTinh\" SelectedValue=\"AC_86\" ChildCell=\"H_88\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51131\" />");
            stringList.Add("<Cell CellID=\"AC_86\" CellID2=\"AC_146\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13d_maTinh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51132\" />");
            stringList.Add("<Cell CellID=\"H_88\" CellID2=\"L_144\" Encode=\"0\" Value=\"\" Controltype=\"6\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13c_tenQuan\" SelectedValue=\"AC_88\" ParentCell=\"AC_86\" ChildCell=\"H_90\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51133\" />");
            stringList.Add("<Cell CellID=\"AC_88\" CellID2=\"AC_144\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13c_maQuan\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51134\" />");
            stringList.Add("<Cell CellID=\"H_90\" CellID2=\"H_142\" Encode=\"0\" Value=\"\" Controltype=\"7\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13b_tenPhuong\" SelectedValue=\"AC_90\" ParentCell=\"AC_88\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51135\" />");
            stringList.Add("<Cell CellID=\"AC_90\" CellID2=\"AC_142\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13b_maPhuong\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51136\" />");
            stringList.Add("<Cell CellID=\"H_92\" CellID2=\"J_140\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT13/ct13a_soNha\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51137\" />");
            stringList.Add("<Cell CellID=\"E_94\" CellID2=\"F_148\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/NNT/dthoaiNNT\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5114\" />");
            stringList.Add("<Cell CellID=\"J_94\" CellID2=\"M_148\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/NNT/faxNNT\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5115\" />");
            stringList.Add("<Cell CellID=\"Q_94\" CellID2=\"S_148\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/NNT/emailNNT\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5116\" />");
            stringList.Add("<Cell CellID=\"J_96\" CellID2=\"K_150\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct17\" MaxLen=\"400\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51171\" />");
            stringList.Add("<Cell CellID=\"S_96\" CellID2=\"AC_150\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct17_ngay\" MaxLen=\"8\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51172\" />");
            stringList.Add("<Cell CellID=\"E_108\" CellID2=\"F_154\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18a_ngaySinh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118a\" />");
            stringList.Add("<Cell CellID=\"L_108\" CellID2=\"T_154\" Encode=\"0\" Value=\"\" Controltype=\"4\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18b_tenQuocTich\" SelectedValue=\"AC_108\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118b\" />");
            stringList.Add("<Cell CellID=\"AC_108\" CellID2=\"AC_154\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18b_maQuocTich\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118b\" />");
            stringList.Add("<Cell CellID=\"E_110\" CellID2=\"G_156\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_soCMND_CCCD\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c\" />");
            stringList.Add("<Cell CellID=\"E_112\" CellID2=\"E_158\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_1_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c1\" />");
            stringList.Add("<Cell CellID=\"L_112\" CellID2=\"N_158\" Encode=\"0\" Value=\"\" Controltype=\"61\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_2_noiCap_ten\" SelectedValue=\"AC_112\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c2\" />");
            stringList.Add("<Cell CellID=\"AC_112\" CellID2=\"AC_158\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_2_noiCap_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c2\" />");
            stringList.Add("<Cell CellID=\"AM_112\" CellID2=\"AM_158\" Encode=\"1\" Value=\"01\" Controltype=\"0\" DefaultValue=\"01\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_2_noiCap_loai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c2\" />");
            stringList.Add("<Cell CellID=\"AN_112\" CellID2=\"AN_158\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c2\" />");
            stringList.Add("<Cell CellID=\"AO_112\" CellID2=\"AO_158\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDChuaDangKyThue/ct18c_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118c2\" />");
            stringList.Add("<Cell CellID=\"E_116\" CellID2=\"F_172\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_soHoChieu\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d\" />");
            stringList.Add("<Cell CellID=\"E_118\" CellID2=\"E_174\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_1_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d1\" />");
            stringList.Add("<Cell CellID=\"L_118\" CellID2=\"M_174\" Encode=\"0\" Value=\"\" Controltype=\"4\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_2_noiCap_ten\" SelectedValue=\"AC_118\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d2\" />");
            stringList.Add("<Cell CellID=\"AC_118\" CellID2=\"AC_174\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_2_noiCap_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d2\" />");
            stringList.Add("<Cell CellID=\"AM_118\" CellID2=\"AM_174\" Encode=\"1\" Value=\"02\" Controltype=\"0\" DefaultValue=\"02\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_2_noiCap_loai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d2\" />");
            stringList.Add("<Cell CellID=\"AN_118\" CellID2=\"AN_174\" Encode=\"0\" Value=\"1020\" Controltype=\"0\" DefaultValue=\"1020\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d2\" />");
            stringList.Add("<Cell CellID=\"AO_118\" CellID2=\"AO_174\" Encode=\"0\" Value=\"Hộ chiếu\" Controltype=\"0\" DefaultValue=\"Hộ chiếu\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18d_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118d2\" />");
            stringList.Add("<Cell CellID=\"L_120\" CellID2=\"N_176\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_soGiayThongHanh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd\" />");
            stringList.Add("<Cell CellID=\"E_122\" CellID2=\"E_178\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_1_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd1\" />");
            stringList.Add("<Cell CellID=\"L_122\" CellID2=\"M_178\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_2_noiCap_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd2\" />");
            stringList.Add("<Cell CellID=\"AC_122\" CellID2=\"AC_178\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_2_noiCap_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd2\" />");
            stringList.Add("<Cell CellID=\"AM_122\" CellID2=\"AM_178\" Encode=\"1\" Value=\"03\" Controltype=\"0\" DefaultValue=\"03\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_2_noiCap_loai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd2\" />");
            stringList.Add("<Cell CellID=\"AN_122\" CellID2=\"AN_178\" Encode=\"0\" Value=\"1040\" Controltype=\"0\" DefaultValue=\"1040\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd2\" />");
            stringList.Add("<Cell CellID=\"AO_122\" CellID2=\"AO_178\" Encode=\"0\" Value=\"Giấy thông hành\" Controltype=\"0\" DefaultValue=\"Giấy thông hành\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18dd_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118dd2\" />");
            stringList.Add("<Cell CellID=\"L_124\" CellID2=\"N_180\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_soCMNDBienGioi\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e\" />");
            stringList.Add("<Cell CellID=\"E_126\" CellID2=\"E_182\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_1_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e1\" />");
            stringList.Add("<Cell CellID=\"L_126\" CellID2=\"N_182\" Encode=\"0\" Value=\"\" Controltype=\"70\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_2_noiCap_ten\" SelectedValue=\"AC_126\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e2\" />");
            stringList.Add("<Cell CellID=\"AC_126\" CellID2=\"AC_182\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_2_noiCap_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e2\" />");
            stringList.Add("<Cell CellID=\"AM_126\" CellID2=\"AM_182\" Encode=\"1\" Value=\"02\" Controltype=\"0\" DefaultValue=\"02\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_2_noiCap_loai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e2\" />");
            stringList.Add("<Cell CellID=\"AN_126\" CellID2=\"AN_182\" Encode=\"0\" Value=\"1070\" Controltype=\"0\" DefaultValue=\"1070\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e2\" />");
            stringList.Add("<Cell CellID=\"AO_126\" CellID2=\"AO_182\" Encode=\"0\" Value=\"CMT biên giới\" Controltype=\"0\" DefaultValue=\"CMT biên giới\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18e_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118e2\" />");
            stringList.Add("<Cell CellID=\"L_128\" CellID2=\"K_184\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_soGiayToKhac\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f\" />");
            stringList.Add("<Cell CellID=\"E_130\" CellID2=\"E_186\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_1_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f1\" />");
            stringList.Add("<Cell CellID=\"L_130\" CellID2=\"N_186\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_2_noiCap_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f2\" />");
            stringList.Add("<Cell CellID=\"AC_130\" CellID2=\"AC_186\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_2_noiCap_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f2\" />");
            stringList.Add("<Cell CellID=\"AM_130\" CellID2=\"AM_130\" Encode=\"1\" Value=\"03\" Controltype=\"0\" DefaultValue=\"03\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_2_noiCap_loai\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f2\" />");
            stringList.Add("<Cell CellID=\"AN_130\" CellID2=\"AN_130\" Encode=\"0\" Value=\"3000\" Controltype=\"0\" DefaultValue=\"3000\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f2\" />");
            stringList.Add("<Cell CellID=\"AO_130\" CellID2=\"AO_130\" Encode=\"0\" Value=\"Giấy tờ khác\" Controltype=\"0\" DefaultValue=\"Giấy tờ khác\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CNKDKhongCoCMND_CCCD/ct18f_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118f2\" />");
            stringList.Add("<Cell CellID=\"H_136\" CellID2=\"G_196\" Encode=\"0\" Value=\"\" Controltype=\"5\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_tenTinh\" SelectedValue=\"AC_136\" ChildCell=\"H_138\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g1\" />");
            stringList.Add("<Cell CellID=\"AC_136\" CellID2=\"AC_196\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_maTinh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g2\" />");
            stringList.Add("<Cell CellID=\"H_138\" CellID2=\"L_194\" Encode=\"0\" Value=\"\" Controltype=\"6\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_tenQuan\" SelectedValue=\"AC_138\" ParentCell=\"AC_136\" ChildCell=\"H_140\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g3\" />");
            stringList.Add("<Cell CellID=\"AC_138\" CellID2=\"AC_194\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_maQuan\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g4\" />");
            stringList.Add("<Cell CellID=\"H_140\" CellID2=\"H_192\" Encode=\"0\" Value=\"\" Controltype=\"7\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_tenPhuong\" SelectedValue=\"AC_140\" ParentCell=\"AC_138\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g5\" />");
            stringList.Add("<Cell CellID=\"AC_140\" CellID2=\"AC_192\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_maPhuong\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g6\" />");
            stringList.Add("<Cell CellID=\"H_142\" CellID2=\"J_190\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18g/ct18g_soNha\" MaxLen=\"100\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118g7\" />");
            stringList.Add("<Cell CellID=\"H_146\" CellID2=\"G_212\" Encode=\"0\" Value=\"\" Controltype=\"5\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_tenTinh\" SelectedValue=\"AC_146\" ChildCell=\"H_148\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h1\" />");
            stringList.Add("<Cell CellID=\"AC_146\" CellID2=\"AC_212\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_maTinh\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h2\" />");
            stringList.Add("<Cell CellID=\"H_148\" CellID2=\"L_210\" Encode=\"0\" Value=\"\" Controltype=\"6\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_tenQuan\" SelectedValue=\"AC_148\" ParentCell=\"AC_146\" ChildCell=\"H_150\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h3\" />");
            stringList.Add("<Cell CellID=\"AC_148\" CellID2=\"AC_210\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_maQuan\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h4\" />");
            stringList.Add("<Cell CellID=\"H_150\" CellID2=\"H_208\" Encode=\"0\" Value=\"\" Controltype=\"7\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_tenPhuong\" SelectedValue=\"AC_150\" ParentCell=\"AC_148\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h5\" />");
            stringList.Add("<Cell CellID=\"AC_150\" CellID2=\"AC_208\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_maPhuong\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h6\" />");
            stringList.Add("<Cell CellID=\"H_152\" CellID2=\"J_206\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18h/ct18h_soNha\" MaxLen=\"100\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118h7\" />");
            stringList.Add("<Cell CellID=\"L_154\" CellID2=\"N_214\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18i/ct18i_soGiayTo\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118i1\" />");
            stringList.Add("<Cell CellID=\"E_156\" CellID2=\"E_216\" Encode=\"1\" Value=\"\" Controltype=\"14\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18i/ct18i_ngayCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118i2\" />");
            stringList.Add("<Cell CellID=\"L_156\" CellID2=\"N_216\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/CT18i/ct18i_coQuanCap\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5118i3\" />");
            stringList.Add("<Cell CellID=\"G_158\" CellID2=\"H_218\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct18k\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G5118k\" />");
            stringList.Add("<Cell CellID=\"I_169\" CellID2=\"AC_238\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct22\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5122\" />");
            stringList.Add("<Cell CellID=\"I_171\" CellID2=\"AC_240\" Encode=\"1\" Value=\"\" Controltype=\"26\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct23\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5123\" />");
            stringList.Add("<Cell CellID=\"E_173\" CellID2=\"E_242\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct24\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5124\" />");
            stringList.Add("<Cell CellID=\"E_175\" CellID2=\"F_244\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct25\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5125\" />");
            stringList.Add("<Cell CellID=\"J_175\" CellID2=\"M_244\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct26\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5126\" />");
            stringList.Add("<Cell CellID=\"Q_175\" CellID2=\"S_244\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ToChucKThay/ct27\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5127\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            string dt01 = "0";
            //Bắt Đầu: Kê khai thuế giá trị gia tăng(GTGT), Thu nhập cá nhân (TNCN)
            string dt_gtgt28 = "0";
            string thue_gtgt28 = "0";
            string dt_tncn28 = "0";
            string thue_tncn28 = "0";
            string dt_gtgt29 = "0";
            string thue_gtgt29 = "0";
            string dt_tncn29 = "0";
            string thue_tncn29 = "0";
            string dt_gtgt30 = "0";
            string thue_gtgt30 = "0";
            string dt_tncn30 = "0";
            string thue_tncn30 = "0";
            string dt_gtgt31 = "0";
            string thue_gtgt31 = "0";
            string dt_tncn31 = "0";
            string thue_tncn31 = "0";
            string dt_gtgt32 = "0";
            string thue_gtgt32 = "0";
            string dt_tncn32 = "0";
            string thue_tncn32 = "0";
            foreach (DataRow row in data.Rows)
            {
                switch (row["ma_so"].ToString().Trim())
                {
                    case "28":
                        dt_gtgt28 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt28 = string.Format("{0:#}", row["thue"]);
                        dt_tncn28 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn28 = string.Format("{0:#}", row["thue0"]);
                        break;
                    case "29":
                        dt_gtgt29 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt29 = string.Format("{0:#}", row["thue"]);
                        dt_tncn29 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn29 = string.Format("{0:#}", row["thue0"]);
                        break;
                    case "30":
                        dt_gtgt30 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt30 = string.Format("{0:#}", row["thue"]);
                        dt_tncn30 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn30 = string.Format("{0:#}", row["thue0"]);
                        break;
                    case "31":
                        dt_gtgt31 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt31 = string.Format("{0:#}", row["thue"]);
                        dt_tncn31 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn31 = string.Format("{0:#}", row["thue0"]);
                        break;
                    case "32":
                        dt_gtgt32 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt32 = string.Format("{0:#}", row["thue"]);
                        dt_tncn32 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn32 = string.Format("{0:#}", row["thue0"]);
                        break;
                }
            }
            stringList.Add("<Cell CellID=\"L_212\" CellID2=\"M_295\" Encode=\"1\" Value=\"" + dt_gtgt28 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueGTGT/ct28\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51281\" /> ");
            stringList.Add("<Cell CellID=\"P_212\" CellID2=\"P_295\" Encode=\"1\" Value=\"" + thue_gtgt28 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueGTGT/ct28\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51282\" />");
            stringList.Add("<Cell CellID=\"T_212\" CellID2=\"S_295\" Encode=\"1\" Value=\"" + dt_tncn28 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueTNCN/ct28\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51283\" />");
            stringList.Add("<Cell CellID=\"X_212\" CellID2=\"W_295\" Encode=\"1\" Value=\"" + thue_tncn28 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueTNCN/ct28\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51284\" />");
            stringList.Add("<Cell CellID=\"L_214\" CellID2=\"M_296\" Encode=\"1\" Value=\"" + dt_gtgt29 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueGTGT/ct29\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51291\" />");
            stringList.Add("<Cell CellID=\"P_214\" CellID2=\"P_296\" Encode=\"1\" Value=\"" + thue_gtgt29 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueGTGT/ct29\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51292\" />");
            stringList.Add("<Cell CellID=\"T_214\" CellID2=\"S_296\" Encode=\"1\" Value=\"" + dt_tncn29 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueTNCN/ct29\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51293\" />");
            stringList.Add("<Cell CellID=\"X_214\" CellID2=\"W_296\" Encode=\"1\" Value=\"" + thue_tncn29 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueTNCN/ct29\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51294\" />");
            stringList.Add("<Cell CellID=\"L_216\" CellID2=\"M_297\" Encode=\"1\" Value=\"" + dt_gtgt30 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueGTGT/ct30\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51301\" />");
            stringList.Add("<Cell CellID=\"P_216\" CellID2=\"P_297\" Encode=\"1\" Value=\"" + thue_gtgt30 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueGTGT/ct30\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51302\" />");
            stringList.Add("<Cell CellID=\"T_216\" CellID2=\"S_297\" Encode=\"1\" Value=\"" + dt_tncn30 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueTNCN/ct30\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51303\" />");
            stringList.Add("<Cell CellID=\"X_216\" CellID2=\"W_297\" Encode=\"1\" Value=\"" + thue_tncn30 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueTNCN/ct30\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51304\" />");
            stringList.Add("<Cell CellID=\"L_218\" CellID2=\"M_298\" Encode=\"1\" Value=\"" + dt_gtgt31 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueGTGT/ct31\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51311\" />");
            stringList.Add("<Cell CellID=\"P_218\" CellID2=\"P_298\" Encode=\"1\" Value=\"" + thue_gtgt31 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueGTGT/ct31\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51312\" />");
            stringList.Add("<Cell CellID=\"T_218\" CellID2=\"S_298\" Encode=\"1\" Value=\"" + dt_tncn31 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueTNCN/ct31\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51313\" />");
            stringList.Add("<Cell CellID=\"X_218\" CellID2=\"W_298\" Encode=\"1\" Value=\"" + thue_tncn31 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueTNCN/ct31\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51314\" />");
            stringList.Add("<Cell CellID=\"L_220\" CellID2=\"M_299\" Encode=\"1\" Value=\"" + dt_gtgt32 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueGTGT/ct32\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51321\" />");
            stringList.Add("<Cell CellID=\"P_220\" CellID2=\"P_299\" Encode=\"1\" Value=\"" + thue_gtgt32 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueGTGT/ct32\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51322\" />");
            stringList.Add("<Cell CellID=\"T_220\" CellID2=\"S_299\" Encode=\"1\" Value=\"" + dt_tncn32 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/DoanhThuThueTNCN/ct32\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51323\" />");
            stringList.Add("<Cell CellID=\"X_220\" CellID2=\"W_299\" Encode=\"1\" Value=\"" + thue_tncn32 + "\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKThueGTGT_TNCN/SoThueTNCN/ct32\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51324\" />");
            stringList.Add("</Cells>");
            //Kết thúc: Kê khai thuế giá trị gia tăng(GTGT), Thu nhập cá nhân (TNCN)
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"1\" id=\"1\" TableName=\"01_CNKD_2\" TablePath=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiThueTTDB/CTietKKhaiThueTTDB\" iColumnSTT=\"2\" TableSTTValue=\"1\" iColumnSTTReport=\"2\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>227</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>331</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>229</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>333</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"B\" CellID2=\"B\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_0\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51\" />");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"C\" Encode=\"0\" Value=\"\" Controltype=\"39\" DefaultValue=\"\" Path=\"ct2_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51331\" />");
            stringList.Add("<Cell CellID=\"K\" CellID2=\"I\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct3\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51332\" />");
            stringList.Add("<Cell CellID=\"M\" CellID2=\"K\" Encode=\"1\" Value=\"\" Controltype=\"41\" DefaultValue=\"\" Path=\"ct4\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51333\" />");
            stringList.Add("<Cell CellID=\"P\" CellID2=\"M\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct5\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51334\" />");
            stringList.Add("<Cell CellID=\"U\" CellID2=\"Q\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,0\" Path=\"ct6\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"100\" HelpContextID=\"G51335\" />");
            stringList.Add("<Cell CellID=\"W\" CellID2=\"S\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct7\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51336\" />");
            stringList.Add("<Cell CellID=\"AB\" CellID2=\"AC\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct2_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51337\" />");
            stringList.Add("<Cell CellID=\"AE\" CellID2=\"AE\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_8\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51337\" />");
            stringList.Add("</RowInfo>");
            stringList.Add("<RowData RowDisplay=\"1\">1############0###0###0######</RowData>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"P_231\" CellID2=\"M_335\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiThueTTDB/tong_ct5\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51341\" />");
            stringList.Add("<Cell CellID=\"W_231\" CellID2=\"S_335\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiThueTTDB/tong_ct7\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51342\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"1\" id=\"1\" TableName=\"01_CNKD_3\" TablePath=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/ThueTaiNguyen/CTietThueTaiNguyen\" iColumnSTT=\"2\" TableSTTLocation=\"AM_241\" TableSTTValue=\"1\" TableReportSTTLocation=\"AM_364\" iColumnSTTReport=\"2\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>239</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>362</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>241</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>364</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"B\" CellID2=\"B\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_0\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51\" />");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"C\" Encode=\"0\" Value=\"\" Controltype=\"20\" DefaultValue=\"\" Path=\"ct2_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51351\" />");
            stringList.Add("<Cell CellID=\"H\" CellID2=\"I\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct3\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51352\" />");
            stringList.Add("<Cell CellID=\"J\" CellID2=\"K\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct4\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51353\" />");
            stringList.Add("<Cell CellID=\"M\" CellID2=\"M\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,000\" Path=\"ct5\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51354\" />");
            stringList.Add("<Cell CellID=\"Q\" CellID2=\"P\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,00\" Path=\"ct6\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51355\" />");
            stringList.Add("<Cell CellID=\"U\" CellID2=\"S\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct7\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51356\" />");
            stringList.Add("<Cell CellID=\"W\" CellID2=\"U\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct8\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51357\" />");
            stringList.Add("<Cell CellID=\"AB\" CellID2=\"AC\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct2_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51358\" />");
            stringList.Add("<Cell CellID=\"AE\" CellID2=\"AE\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_9\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51358\" />");
            stringList.Add("</RowInfo>");
            stringList.Add("<RowData RowDisplay=\"1\">1.1############0###0###0###0######</RowData>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"W_243\" CellID2=\"U_366\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/ThueTaiNguyen/tongCong\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51361\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"1\" id=\"1\" TableName=\"01_CNKD_4\" TablePath=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/ThueBVMT/CTietThueBVMT\" iColumnSTT=\"2\" TableSTTLocation=\"AM_246\" TableSTTValue=\"2\" TableReportSTTLocation=\"AM_369\" iColumnSTTReport=\"2\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>244</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>367</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>246</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>369</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"B\" CellID2=\"B\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_0\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51\" />");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"C\" Encode=\"0\" Value=\"\" Controltype=\"35\" DefaultValue=\"\" Path=\"ct2_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51371\" />");
            stringList.Add("<Cell CellID=\"H\" CellID2=\"I\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct3\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51372\" />");
            stringList.Add("<Cell CellID=\"J\" CellID2=\"K\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct4\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51373\" />");
            stringList.Add("<Cell CellID=\"M\" CellID2=\"M\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,000\" Path=\"ct5\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51374\" />");
            stringList.Add("<Cell CellID=\"Q\" CellID2=\"P\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct6\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51375\" />");
            stringList.Add("<Cell CellID=\"U\" CellID2=\"S\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct7\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51356\" />");
            stringList.Add("<Cell CellID=\"W\" CellID2=\"U\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct8\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51377\" />");
            stringList.Add("<Cell CellID=\"AB\" CellID2=\"AC\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct2_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51378\" />");
            stringList.Add("<Cell CellID=\"AE\" CellID2=\"AE\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_9\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51358\" />");
            stringList.Add("</RowInfo>");
            stringList.Add("<RowData RowDisplay=\"1\">2.1############0###0######0######</RowData>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"W_248\" CellID2=\"U_371\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/ThueBVMT/tongCong\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51381\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"1\" id=\"1\" TableName=\"01_CNKD_5\" TablePath=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/PhiBVMT/CTietPhiBVMT\" iColumnSTT=\"2\" TableSTTLocation=\"AM_251\" TableSTTValue=\"3\" TableReportSTTLocation=\"AM_374\" iColumnSTTReport=\"2\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>249</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>372</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>251</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>374</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"B\" CellID2=\"B\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_0\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51\" />");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"C\" Encode=\"0\" Value=\"\" Controltype=\"62\" DefaultValue=\"\" Path=\"ct2_ten\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51391\" />");
            stringList.Add("<Cell CellID=\"H\" CellID2=\"I\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct3\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51392\" />");
            stringList.Add("<Cell CellID=\"J\" CellID2=\"K\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct4\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51393\" />");
            stringList.Add("<Cell CellID=\"M\" CellID2=\"M\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0,000\" Path=\"ct5\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51394\" />");
            stringList.Add("<Cell CellID=\"Q\" CellID2=\"P\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct6\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51395\" />");
            stringList.Add("<Cell CellID=\"U\" CellID2=\"S\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct7\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51356\" />");
            stringList.Add("<Cell CellID=\"W\" CellID2=\"U\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct8\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51397\" />");
            stringList.Add("<Cell CellID=\"AB\" CellID2=\"AC\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct2_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51398\" />");
            stringList.Add("<Cell CellID=\"AE\" CellID2=\"AE\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"path_9\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G51358\" />");
            stringList.Add("</RowInfo>");
            stringList.Add("<RowData RowDisplay=\"1\">3.1############0###0######0######</RowData>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"W_253\" CellID2=\"U_376\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/KKhaiTBVMT_TN/PhiBVMT/tongCong\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"999999999999999\" HelpContextID=\"G51401\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"H_259\" CellID2=\"D_407\" Encode=\"1\" Value=\"\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/DLyThue/NVienDLy/tenNVienDLyThue\" MaxLen=\"200\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"R_259\" CellID2=\"M_410\" Encode=\"1\" Value=\"B\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/nguoiKy\" MaxLen=\"200\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"H_261\" CellID2=\"G_408\" Encode=\"1\" Value=\"\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/DLyThue/NVienDLy/cchiHNghe\" MaxLen=\"200\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"R_261\" CellID2=\"R_403\" Encode=\"1\" Value=\"10/01/2022\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"14\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/ngayKy\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"C_36\" CellID2=\"C_69\" Encode=\"1\" Value=\"1\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_C_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"F_36\" CellID2=\"F_69\" Encode=\"1\" Value=\"0\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_F_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"I_36\" CellID2=\"I_69\" Encode=\"1\" Value=\"\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_I_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"L_36\" CellID2=\"L_69\" Encode=\"1\" Value=\"2\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_L_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"O_36\" CellID2=\"O_69\" Encode=\"1\" Value=\"\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_O_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"S_36\" CellID2=\"S_69\" Encode=\"1\" Value=\"\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_S_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"X_36\" CellID2=\"X_69\" Encode=\"1\" Value=\"01/01/2022\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_X_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"AA_36\" CellID2=\"AA_69\" Encode=\"1\" Value=\"0\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"path_AA_36\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"AC_36\" CellID2=\"AC_69\" Encode=\"0\" Value=\"Chi cục Thuế Quận Đống đa\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/tenCQTNoiNop\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"AD_36\" CellID2=\"AD_69\" Encode=\"1\" Value=\"10109\" DefaultValue=\"\" StatusID=\"0001\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/maCQTNoiNop\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("</Sections>");


            try
            {
                File.WriteAllLines(path1, stringList.ToArray(), Encoding.UTF8);
                string path2 = environmentVariable + "\\copy.bat";
                StreamWriter streamWriter = new StreamWriter(path2);
                streamWriter.WriteLine("copy \"" + path1 + "\" \"" + fileName + "\"");
                streamWriter.WriteLine("Exit");
                streamWriter.Close();
                Process process = new Process();
                process.StartInfo.FileName = path2;
                if (HTKK.IsWinVistaOrHigher())
                    process.StartInfo.Verb = "runas";
                process.StartInfo.WindowStyle = ProcessWindowStyle.Hidden;
                process.Start();
                process.WaitForExit();
                if (File.Exists(fileName))
                    return true;
                int num = (int)ExMessageBox.Show(3110, StartupBase.SasObj, "Đường dẫn file không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return false;
            }
        }

        public static bool Save_BK(string fileName, DataTable data)
        {
            if (File.Exists(fileName) && ExMessageBox.Show(3105, StartupBase.SasObj, string.Format("Tập tin [{0}] đã tồn tại, có ghi đè không?", fileName), "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return false;
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(fileName);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);
            List<string> stringList = new List<string>();
            stringList.Add("<?xml version=\"1.0\" encoding=\"utf-8\"?>");
            stringList.Add("<!-- edited with XML Spy v4.1 U (http://www.xmlspy.com) by CMCSoft-->");
            stringList.Add("<Sections Version=\"4.6.5\">");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"4\" id=\"1\" TableName=\"PLuc_01_1_BK_CNKD_1\" TablePath=\"PLuc_01_1_BK_CNKD/BKeCNKD/CTietCNKD\" iColumnSTT=\"2\" TableSTTValue=\"1\" iColumnSTTReport=\"3\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>36</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>50</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>38</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>52</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"B\" CellID2=\"C\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct06\" StatusID=\"0001\" MaxLen=\"200\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G52\" />");
            stringList.Add("<Cell CellID=\"D\" CellID2=\"F\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct07\" StatusID=\"0001\" MaxLen=\"200\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5207\" />");
            stringList.Add("<Cell CellID=\"G\" CellID2=\"L\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct08\" StatusID=\"0001\" MaxLen=\"14\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G5208\" />");
            stringList.Add("<Cell CellID=\"K\" CellID2=\"T\" Encode=\"0\" Value=\"\" Controltype=\"38\" DefaultValue=\"\" Path=\"ct09a_ten\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G52109a\" />");
            stringList.Add("<Cell CellID=\"N\" CellID2=\"AA\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct09\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G52109\" />");
            stringList.Add("<Cell CellID=\"O\" CellID2=\"AD\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct10\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5210\" />");
            stringList.Add("<Cell CellID=\"P\" CellID2=\"AF\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct11\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5211\" />");
            stringList.Add("<Cell CellID=\"R\" CellID2=\"AG\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"ct12\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5212\" />");
            stringList.Add("<Cell CellID=\"W\" CellID2=\"AH\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"ct09a_ma\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"G52\" />");
            stringList.Add("<Cell CellID=\"X\" CellID2=\"AI\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"path_10\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G52\" />");
            stringList.Add("<Cell CellID=\"Y\" CellID2=\"AJ\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"path_11\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G52\" />");
            stringList.Add("</RowInfo>");
            //Bắt Đầu: Kê khai thuế giá trị gia tăng(GTGT), Thu nhập cá nhân (TNCN)
            string dt_gtgt28 = "0";
            string thue_gtgt28 = "0";
            string dt_tncn28 = "0";
            string thue_tncn28 = "0";
            string dt_gtgt29 = "0";
            string thue_gtgt29 = "0";
            string dt_tncn29 = "0";
            string thue_tncn29 = "0";
            string dt_gtgt30 = "0";
            string thue_gtgt30 = "0";
            string dt_tncn30 = "0";
            string thue_tncn30 = "0";
            string dt_gtgt31 = "0";
            string thue_gtgt31 = "0";
            string dt_tncn31 = "0";
            string thue_tncn31 = "0";
            string dt_gtgt32 = "0";
            string thue_gtgt32 = "0";
            string dt_tncn32 = "0";
            string thue_tncn32 = "0";
            string tong_thue_gtgt_tncn28 = "0";
            string tong_thue_gtgt_tncn29 = "0";
            string tong_thue_gtgt_tncn30 = "0";
            string tong_thue_gtgt_tncn31 = "0";
            string tong_thue_gtgt_tncn32 = "0";
            foreach (DataRow row in data.Rows)
            {
                switch (row["ma_so"].ToString().Trim())
                {
                    case "28":
                        dt_gtgt28 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt28 = string.Format("{0:#}", row["thue"]);
                        dt_tncn28 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn28 = string.Format("{0:#}", row["thue0"]);
                        tong_thue_gtgt_tncn28 = string.Format("{0:#}", (decimal)row["thue"] + (decimal)row["thue0"]);
                        break;
                    case "29":
                        dt_gtgt29 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt29 = string.Format("{0:#}", row["thue"]);
                        dt_tncn29 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn29 = string.Format("{0:#}", row["thue0"]);
                        tong_thue_gtgt_tncn29 = string.Format("{0:#}", (decimal)row["thue"] + (decimal)row["thue0"]);
                        break;
                    case "30":
                        dt_gtgt30 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt30 = string.Format("{0:#}", row["thue"]);
                        dt_tncn30 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn30 = string.Format("{0:#}", row["thue0"]);
                        tong_thue_gtgt_tncn30 = string.Format("{0:#}", (decimal)row["thue"] + (decimal)row["thue0"]);
                        break;
                    case "31":
                        dt_gtgt31 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt31 = string.Format("{0:#}", row["thue"]);
                        dt_tncn31 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn31 = string.Format("{0:#}", row["thue0"]);
                        tong_thue_gtgt_tncn31 = string.Format("{0:#}", (decimal)row["thue"] + (decimal)row["thue0"]);
                        break;
                    case "32":
                        dt_gtgt32 = string.Format("{0:#}", row["tien"]);
                        thue_gtgt32 = string.Format("{0:#}", row["thue"]);
                        dt_tncn32 = string.Format("{0:#}", row["tien0"]);
                        thue_tncn32 = string.Format("{0:#}", row["thue0"]);
                        tong_thue_gtgt_tncn32 = string.Format("{0:#}", (decimal)row["thue"] + (decimal)row["thue0"]);
                        break;
                }
            }
            stringList.Add("<RowData RowDisplay=\"1\">1###" + StartUp.M_TEN_CTY + "###" + StartUp.M_MA_SO_THUE + "###Phân phối, cung cấp hàng hóa###"+ dt_gtgt28 + "###" + thue_gtgt28 + "###" +thue_tncn28+ "###" + tong_thue_gtgt_tncn28 + "###01###1###0.5</RowData>");
            stringList.Add("<RowData RowDisplay=\"1\">2###" + StartUp.M_TEN_CTY + "###" + StartUp.M_MA_SO_THUE + "###Dịch vụ, xây dựng không bao thầu  nguyên vật liệu###" + dt_gtgt29 + "###" + thue_gtgt29 + "###" + thue_tncn29 + "###" + tong_thue_gtgt_tncn29 + "###02###5###2</RowData>");
            stringList.Add("<RowData RowDisplay=\"1\">3###" + StartUp.M_TEN_CTY + "###" + StartUp.M_MA_SO_THUE + "###Sản xuất, vận tải, dịch vụ có gắn với hàng hóa, xây dựng có bao thầu nguyên vật liệu###" + dt_gtgt30 + "###" + thue_gtgt30 + "###" + thue_tncn30 + "###" + tong_thue_gtgt_tncn30 + "###03###3###1.5</RowData>");
            stringList.Add("<RowData RowDisplay=\"1\">4###" + StartUp.M_TEN_CTY + "###" + StartUp.M_MA_SO_THUE + "###Hoạt động kinh doanh khác###" + dt_gtgt31 + "###" + thue_gtgt31 + "###" + thue_tncn31 + "###" + tong_thue_gtgt_tncn31 + "###04###2###1</RowData>");

           
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"N_43\" CellID2=\"AA_57\" Encode=\"1\" Value=\"" + dt_gtgt32 + "\" Controltype=\"16\" Path =\"PLuc_01_1_BK_CNKD/ct13\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5213\" />");
            stringList.Add("<Cell CellID=\"O_43\" CellID2=\"AD_57\" Encode=\"1\" Value=\"" + thue_gtgt32 + "\" Controltype=\"16\" Path=\"PLuc_01_1_BK_CNKD/ct14\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5214\" />");
            stringList.Add("<Cell CellID=\"P_43\" CellID2=\"AF_57\" Encode=\"1\" Value=\"" + thue_tncn32 + "\" Controltype=\"16\" Path=\"PLuc_01_1_BK_CNKD/ct15\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5215\" />");
            stringList.Add("<Cell CellID=\"R_43\" CellID2=\"AG_57\" Encode=\"1\" Value=\"" + tong_thue_gtgt_tncn32 + "\" Controltype=\"16\" Path=\"PLuc_01_1_BK_CNKD/ct16\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"G5216\" />");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("</Sections>");

            try
            {
                File.WriteAllLines(path1, stringList.ToArray(), Encoding.UTF8);
                string path2 = environmentVariable + "\\copy.bat";
                StreamWriter streamWriter = new StreamWriter(path2);
                streamWriter.WriteLine("copy \"" + path1 + "\" \"" + fileName + "\"");
                streamWriter.WriteLine("Exit");
                streamWriter.Close();
                Process process = new Process();
                process.StartInfo.FileName = path2;
                if (HTKK.IsWinVistaOrHigher())
                    process.StartInfo.Verb = "runas";
                process.StartInfo.WindowStyle = ProcessWindowStyle.Hidden;
                process.Start();
                process.WaitForExit();
                if (File.Exists(fileName))
                    return true;
                int num = (int)ExMessageBox.Show(3110, StartupBase.SasObj, "Đường dẫn file không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return false;
            }
        }
        public static bool Save_PL(string fileName, DataTable data)
        {
            if (File.Exists(fileName) && ExMessageBox.Show(3105, StartupBase.SasObj, string.Format("Tập tin [{0}] đã tồn tại, có ghi đè không?", fileName), "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return false;
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(fileName);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);
            List<string> stringList = new List<string>();
            stringList.Add("<?xml version=\"1.0\" encoding=\"utf-8\"?>");
            stringList.Add("<!-- edited with XML Spy v4.1 U (http://www.xmlspy.com) by CMCSoft-->");
            stringList.Add("<Sections Version=\"4.6.5\">");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"4\" id=\"1\" TableName=\"01_3_CNKD_1\" TablePath=\"PL_ND15_GTGT/BangKeTenHHDV\" iColumnSTT=\"2\" TableSTTValue=\"1\" iColumnSTTReport=\"3\">");
            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>15</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>14</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>17</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>16</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>40</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");
            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"AH\" CellID3=\"C\" Encode=\"0\" Value=\"\" Controltype=\"DC_111\" DefaultValue=\"\" SelectedValue=\"K\" Path=\"nganhNghe_ten\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D161\" />");
            stringList.Add("<Cell CellID=\"D\" CellID2=\"E\" CellID3=\"D\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"tenHHDV\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D161\" />");
            stringList.Add("<Cell CellID=\"E\" CellID2=\"O\" CellID3=\"E\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"giaTriHHDV\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D162\" />");
            stringList.Add("<Cell CellID=\"F\" CellID2=\"U\" CellID3=\"\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"thueSuatTheoQuyDinh\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"100\" HelpContextID=\"D163\" />");
            stringList.Add("<Cell CellID=\"G\" CellID2=\"Y\" CellID3=\"\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0, 0\" Path=\"thueSuatSauGiam\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D164\" />");
            stringList.Add("<Cell CellID=\"H\" CellID2=\"AF\" CellID3=\"\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"thueGTGTDuocGiam\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D165\" />");
            stringList.Add("<Cell CellID=\"K\" CellID2=\"AG\" CellID3=\"I\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"nganhNghe_ma\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D165\" />");
            stringList.Add("</RowInfo>");

            //Bắt Đầu: Kê khai giam tru
            int i = 0;
            decimal t_dt = 0;
            decimal t_gt = 0;
            foreach (DataRow row in data.Rows)
            {
                i = i + 1;
                stringList.Add("<RowData RowDisplay=\"1\">" + row["nhom"].ToString().Trim()  + "###" + row["hh"].ToString().Trim().Replace("&", "&amp;") + "###" + string.Format("{0:#}", row["dt"]) + "###" + string.Format("{0:#}", row["ts0"]) + "###" + string.Format("{0:#.#}", row["ts1"]) + "###" + string.Format("{0:#.}", row["gt"]) + "###" + row["loai"].ToString().Trim() +"</RowData>");
                t_dt = t_dt + (decimal)row["dt"];
                t_gt = t_gt + (decimal)row["gt"];
            }

            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
           stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("</Sections>");

            try
            {
                File.WriteAllLines(path1, stringList.ToArray(), Encoding.UTF8);
                string path2 = environmentVariable + "\\copy.bat";
                StreamWriter streamWriter = new StreamWriter(path2);
                streamWriter.WriteLine("copy \"" + path1 + "\" \"" + fileName + "\"");
                streamWriter.WriteLine("Exit");
                streamWriter.Close();
                Process process = new Process();
                process.StartInfo.FileName = path2;
                if (HTKK.IsWinVistaOrHigher())
                    process.StartInfo.Verb = "runas";
                process.StartInfo.WindowStyle = ProcessWindowStyle.Hidden;
                process.Start();
                process.WaitForExit();
                if (File.Exists(fileName))
                    return true;
                int num = (int)ExMessageBox.Show(3110, StartupBase.SasObj, "Đường dẫn file không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return false;
            }
        }
    }
}
