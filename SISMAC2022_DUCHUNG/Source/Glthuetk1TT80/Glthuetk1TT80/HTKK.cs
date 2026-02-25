using SasControls;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Text;
using System.Windows;

namespace Glthuetk1TT80
{
    internal static class HTKK
    { 
        public static bool Save(string fileName,string plfilename, DataTable data, DataTable pl43, bool ps_tk_ck)
        {
            if (File.Exists(fileName) && ExMessageBox.Show(3105, StartupBase.SasObj, string.Format("Tập tin [{0}] đã tồn tại, có ghi đè không?", (object)fileName), "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return false;
           
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(fileName);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);

            string version = StartUp.htkkDS.Tables[0].Rows[0]["version"].ToString();
            List<string> stringList = new List<string>();           
            stringList.Add("<?xml version=\"1.0\" encoding=\"utf-8\"?>");
            stringList.Add("<Sections Version=\""+version+"\">");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"D_13\" CellID2=\"DN_27\" Encode=\"1\" Value=\"\" Controltype=\"26\" Path=\"F6\"/>");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");

            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"P_4\" CellID2=\"DN_6\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ma_NganhNghe\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"Q_4\" CellID2=\"AX_6\" Encode=\"1\" Value=\"Hoạt động sản xuất kinh doanh thông thường\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/ten_NganhNghe\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"L_27\" CellID2=\"DO_17\" Encode=\"1\" Value=\"\" DefaultValue=\"0\" Controltype=\"16\" Path=\"path_1\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D1406\"/>");
            stringList.Add("<Cell CellID=\"L_28\" CellID2=\"DP_17\" Encode=\"1\" Value=\"Thuế giá trị gia tăng hàng sản xuất, kinh doanh trong nước (gồm cả dịch vụ trong lĩnh vực dầu khí)\" DefaultValue=\"0\" Controltype=\"16\" Path=\"path_2\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D1406\"/>");
            stringList.Add("<Cell CellID=\"B_16\" CellID2=\"E_39\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct09\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\" />");
            stringList.Add("<Cell CellID=\"H_18\" CellID2=\"BJ_40\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/ct10\" MaxLen=\"14\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"D_22\" CellID2=\"R_46\" Encode=\"0\" Value=\"\" Controltype=\"5\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11c_tinhTP_ten\" SelectedValue=\"P_22\" ChildCell=\"D_24\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"D_24\" CellID2=\"BW_44\" Encode=\"0\" Value=\"\" Controltype=\"6\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11b_quanHuyen_ten\" SelectedValue=\"P_24\" ParentCell=\"P_22\" ChildCell=\"D_26\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"D_26\" CellID2=\"O_44\" Encode=\"0\" Value=\"\" Controltype=\"7\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11a_phuongXa_ten\" SelectedValue=\"P_26\" ParentCell=\"P_24\" ChildCell=\"D_26\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\" />");
            stringList.Add("<Cell CellID=\"P_22\" CellID2=\"DN_46\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11c_tinhTP_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"P_24\" CellID2=\"DN_44\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11b_quanHuyen_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("<Cell CellID=\"P_26\" CellID2=\"DO_44\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/Header/DiaChiHDSXKDKhacTinhNDTSC/ct11a_phuongXa_ma\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D110\"/>");
            stringList.Add("</Cells>");
            stringList.Add("</Section>");

            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");          
            foreach (DataRow row in (InternalDataCollectionBase)data.Rows)
            {
                object obj1 = row["cell01"];
                int num1;
                switch (obj1)
                {
                    case DBNull _:
                    case null:
                        num1 = 1;
                        break;
                    default:
                        num1 = obj1.ToString() == "" ? 1 : 0;
                        break;
                }
                if (num1 == 0)
                {
                    bool addcheck = false;
                    if(!string.IsNullOrEmpty(row["chi_tieu"].ToString()))
                    {
                         if(row["chi_tieu"].ToString().Trim().ToLower().Contains("không phát sinh hoạt động mua, bán trong kỳ"))
                            {
                                string str = obj1.ToString().Replace("{0}", (ps_tk_ck ? "False" : "True"));
                                stringList.Add(str);
                                addcheck = true;
                            }
                    }
                    if(!addcheck)
                    {
                        string str = obj1.ToString().Replace("{0}", HTKK.GetValue(row["ds"], row["type01"]).ToString());
                        stringList.Add(str);
                    }
                }
                object obj2 = row["cell02"];
                int num2;
                switch (obj2)
                {
                    case DBNull _:
                    case null:
                        num2 = 1;
                        break;
                    default:
                        num2 = obj2.ToString() == "" ? 1 : 0;
                        break;
                }
                if (num2 == 0 && row["chi_tieu"].ToString().Trim() != "Hàng hoá, dịch vụ bán ra không tính thuế")
                {
                    string str = obj2.ToString().Replace("{0}", HTKK.GetValue(row["thue"], row["type02"]).ToString());
                    stringList.Add(str);
                }
            }
            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");
            stringList.Add("<Cell CellID=\"D_64\" CellID2=\"U_83\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/DLyThue/NVienDLy/tenNVienDLyThue\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"K_64\" CellID2=\"BV_85\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/nguoiKy\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add("<Cell CellID=\"D_66\" CellID2=\"U_84\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/DLyThue/NVienDLy/cchiHNghe\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />");
            stringList.Add(string.Format("<Cell CellID=\"K_66\" CellID2=\"C_81\" Encode=\"1\" Value=\"{0}\" Controltype=\"14\" Path=\"HSoThueDTu/HSoKhaiThue/TTinChung/TTinTKhaiThue/TKhaiThue/ngayKy\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"\" />", (object)DateTime.Today.ToString("dd/MM/yyyy", (IFormatProvider)new CultureInfo("es-ES", false))));
            stringList.Add("<Cell CellID=\"C_27\" CellID2=\"C_47\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"C47\"/>");
            stringList.Add("<Cell CellID=\"F_27\" CellID2=\"F_47\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"F47\"/>");
            stringList.Add("<Cell CellID=\"I_27\" CellID2=\"I_47\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"I47\"/>");
            stringList.Add("<Cell CellID=\"K_27\" CellID2=\"K_47\" Encode=\"1\" Value=\"1\" Controltype=\"0\" Path=\"K47\"/>");
            stringList.Add("<Cell CellID=\"L_27\" CellID2=\"L_47\" Encode=\"1\" Value=\"\" Controltype=\"0\" Path=\"HSoThueDTu/HSoKhaiThue/CTieuTKhaiChinh/tieuMucHachToan\"/>");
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
                {
                    if (pl43.Rows.Count > 0)
                    {
                        SavePhuluc(plfilename, pl43);
                        if (File.Exists(plfilename))
                            return true;
                    }
                    else
                    {
                        return true;
                    }
                }
                
                int num = (int)ExMessageBox.Show(3110, StartupBase.SasObj, "Đường dẫn file không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return false;
            }
        }
        static bool SavePhuluc(string filename,DataTable tblphuluc)
        {
            string[] special = new string[] { "&", "#", ">", "<", "/", "'", @"\", "\"" };
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(filename);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);

            string version = StartUp.htkkDS.Tables[0].Rows[0]["version"].ToString();
            List<string> stringList = new List<string>();           
            stringList.Add("<?xml version=\"1.0\" encoding=\"utf-8\"?>");
            stringList.Add("<Sections Version=\""+version+"\">");
            stringList.Add("<Section Dynamic=\"1\" MaxRows=\"2\" id=\"1\" TableName=\"PLuc_01_MGT_GTGT\" TablePath=\"PL_NQ43_GTGT/BangKeTenHHDV\" iColumnSTT=\"2\" TableSTTValue=\"1\" iColumnSTTReport=\"2\">");

            stringList.Add("<Location>");
            stringList.Add("<TableTemplateRowStart>15</TableTemplateRowStart>");
            stringList.Add("<TableReportRowStart>14</TableReportRowStart>");
            stringList.Add("<DataLocationTemplateRowStart>17</DataLocationTemplateRowStart>");
            stringList.Add("<DataLocationReportRowStart>16</DataLocationReportRowStart>");
            stringList.Add("<DataLocationTaiBangKeRowStart>-1</DataLocationTaiBangKeRowStart>");
            stringList.Add("</Location>");

            stringList.Add("<RowInfo>");
            stringList.Add("<Cell CellID=\"C\" CellID2=\"E\" Encode=\"0\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"tenHHDV\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D161\"/>");
            stringList.Add("<Cell CellID=\"D\" CellID2=\"O\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"giaTriHHDV\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D162\"/>");
            stringList.Add("<Cell CellID=\"E\" CellID2=\"U\" Encode=\"1\" Value=\"10\" Controltype=\"16\" DefaultValue=\"10\" Path=\"thueSuatTheoQuyDinh\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"100\" HelpContextID=\"D163\"/>");
            stringList.Add("<Cell CellID=\"F\" CellID2=\"Y\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"thueSuatSauGiam\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D164\"/>");
            stringList.Add("<Cell CellID=\"G\" CellID2=\"AF\" Encode=\"1\" Value=\"0\" Controltype=\"16\" DefaultValue=\"0\" Path=\"thueGTGTDuocGiam\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D165\"/>");
            stringList.Add("<Cell CellID=\"I\" CellID2=\"AN\" Encode=\"1\" Value=\"\" Controltype=\"0\" DefaultValue=\"\" Path=\"pathE\" StatusID=\"0001\" MaxLen=\"\" MinValue=\"\" MaxValue=\"\" HelpContextID=\"D166\"/>");
            stringList.Add("</RowInfo>");

            foreach(DataRow r in tblphuluc.Rows)
            {
                string ten_vt = SysFunc.Cat_Dau(r["ten_vt"].ToString().Trim());
                foreach (string str in special)
                {
                    if (ten_vt.Contains(str))
                        ten_vt = ten_vt.Replace(str, "_");
                }
                string mRow = "<RowData RowDisplay=\"1\">"+ten_vt+"###"+Math.Round(Convert.ToDecimal(r["tien"]),0) +"###"+r["thue10"]+"###"+r["thue8"]+"###"+ Math.Round(Convert.ToDecimal(r["tien_gt"]), 0) + "###</RowData>";
                stringList.Add(mRow);
            }  
            stringList.Add("</Section>");

            stringList.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            stringList.Add("<Cells>");

            stringList.Add("<Cell CellID=\"D_20\" CellID2=\"O_19\" Encode=\"1\" Value=\"400000\" Controltype=\"16\" Path=\"PL_NQ43_GTGT/tongCongGiaTriHHDV\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D16154\"/>");

            stringList.Add("<Cell CellID=\"G_20\" CellID2=\"AF_19\" Encode=\"1\" Value=\"8000\" Controltype=\"16\" Path=\"PL_NQ43_GTGT/tongCongThueGTGTDuocGiam\" MaxLen=\"\" MinValue=\"0\" MaxValue=\"99999999999999\" HelpContextID=\"D16155\"/>");

            stringList.Add("</Cells>");
            stringList.Add("</Section>");
            stringList.Add("</Sections>");

            try
            {
                File.WriteAllLines(path1, stringList.ToArray(), Encoding.UTF8);
                string path2 = environmentVariable + "\\copy.bat";
                StreamWriter streamWriter = new StreamWriter(path2);
                streamWriter.WriteLine("copy \"" + path1 + "\" \"" + filename + "\"");
                streamWriter.WriteLine("Exit");
                streamWriter.Close();
                Process process = new Process();
                process.StartInfo.FileName = path2;
                if (HTKK.IsWinVistaOrHigher())
                    process.StartInfo.Verb = "runas";
                process.StartInfo.WindowStyle = ProcessWindowStyle.Hidden;
                process.Start();
                process.WaitForExit();
                if (File.Exists(filename))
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
        private static bool IsWinVistaOrHigher()
        {
            return Environment.OSVersion.Version.Major >= 6;
        }      
        private static object GetValue(object value, object type)
        {          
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
    }
}
