using SasControls;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows;

namespace Glthuebk2TT119
{
    internal static class HTKK
    {
        private static int ParseInt(object value)
        {
            if (value == null || value is DBNull || value.ToString() == "")
                return 0;
            return Convert.ToInt32(value);
        }

        public static bool Save(string fileName, DataTable data, string M_IP_TIEN)
        {
            string environmentVariable = Environment.GetEnvironmentVariable("Temp");
            FileInfo fileInfo = new FileInfo(fileName);
            string path1 = environmentVariable + "\\" + fileInfo.Name;
            if (File.Exists(path1))
                File.Delete(path1);
            int stt = 7;
            List<string> text = new List<string>();
            text.Add("<!-- edited with XML Spy v4.1 U (http://www.xmlspy.com) by CMCSoft-->");
            text.Add("<!DOCTYPE Sections SYSTEM \"..\\..\\InterfaceTemplates\\Schema.dtd\">");
            text.Add("<Sections Version=\"321\">");
            List<object> rowStt_in = data.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(ct => ct["ma_thue"] is DBNull || ct["ma_thue"].ToString().Trim() != "")).GroupBy<DataRow, object>((Func<DataRow, object>)(ct => ct["stt_in"])).Select<IGrouping<object, DataRow>, object>((Func<IGrouping<object, DataRow>, object>)(gbct => gbct.Key)).ToList<object>();
            int num1;
            for (int i = 0; i < rowStt_in.Count; ++i)
            {
                if (i != 0)
                    stt += 4;
                var list = data.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(tb => HTKK.ParseInt(tb["stt_in"]) == HTKK.ParseInt(rowStt_in[i]) && !tb["bold"].ToString().Trim().Equals("1"))).Select(tb =>
               {
                   var data1 = new
                   {
                       ma_so_hd = tb["loai_hd_thue"],
                       kh_mau_hd = tb["kh_mau_hd"],
                       so_seri = tb["so_seri"],
                       so_ct = tb["so_ct0"],
                       ngay_lct = tb["ngay_ct0"],
                       ten_kh = tb["ten_kh"],
                       ma_so_thue = tb["ma_so_thue"],
                       ten_vt = tb["ten_vt"],
                       t_tien2 = tb["t_tien2"],
                       thue_suat = tb["thue_suat"],
                       t_thue = tb["t_thue"],
                       ghi_chu = tb["ghi_chu"],
                       ma_thue = tb["ma_thue"]
                   };
                   return data1;
               }).ToList();
                if (list.Count == 0)
                {
                    HTKK.WriteEmptySection(stt++, text, M_IP_TIEN);
                }
                else
                {
                    bool flag = true;
                    text.Add("<Section Dynamic=\"1\" MaxRows=\"0\">");
                    for (int index = 0; index < list.Count; ++index)
                    {
                        text.Add("<Cells>");
                        ++stt;
                        string[] strArray1 = new string[5]
                        {
              "<Cell CellID=\"C_",
              stt.ToString(),
              "\" CellID2=\"AU_",
              null,
              null
                        };
                        string[] strArray2 = strArray1;
                        num1 = stt + 10;
                        string str1 = num1.ToString();
                        strArray2[3] = str1;
                        strArray1[4] = "\"";
                        string str2 = string.Concat(strArray1);
                        string str3;
                        if (flag)
                        {
                            str3 = str2 + " FirstCell=\"0\"";
                            flag = false;
                        }
                        else
                            str3 = str2 + " FirstCell=\"1\"";
                        string str4 = str3 + " Encode=\"0\" Receive=\"1\" Value=\"" + list[index].ma_so_hd.ToString().Trim() + "\" StatusID=\"0001\"/>";
                        text.Add(str4);
                        text.Add(HTKK.GetValue(stt, list[index].kh_mau_hd, 0, "", "D", "C"));
                        text.Add(HTKK.GetValue(stt, list[index].so_seri, 0, "", "E", "E"));
                        text.Add(HTKK.GetValue(stt, list[index].so_ct, 0, "", "F", "G"));
                        text.Add(HTKK.GetValue(stt, list[index].ngay_lct, 3, "", "G", "M"));
                        text.Add(HTKK.GetValue(stt, list[index].ten_kh, 0, "", "H", "R"));
                        text.Add(HTKK.GetValue(stt, list[index].ma_so_thue, 0, "", "I", "X"));
                        text.Add(HTKK.GetValue(stt, list[index].ten_vt, 0, "", "J", "AB"));
                        text.Add(HTKK.GetValue(stt, list[index].t_tien2, 1, M_IP_TIEN, "K", "AF"));
                        text.Add(HTKK.GetValue(stt, list[index].t_thue, 1, M_IP_TIEN, "M", "AN"));
                        text.Add(HTKK.GetValue(stt, list[index].ghi_chu, 0, "", "N", "AR"));
                        text.Add("</Cells>");
                    }
                    text.Add("</Section>");
                }
            }
            int num2 = stt + 4;
            int num3 = num2 + 1;
            HTKK.WriteEmptySection(num2, text, M_IP_TIEN);
            text.Add("<Section Dynamic=\"0\" MaxRows=\"0\">");
            text.Add("<Cells>");
            int num4 = num3 + 4;
            string str5 = HTKK.SumFunction(data, 1).ToString(M_IP_TIEN);
            string str6 = HTKK.SumFunction(data, 3).ToString(M_IP_TIEN);
            if (str5 == "")
                str5 = "0";
            string str7 = "<Cell CellID=\"H_" + num4.ToString() + "\"";
            num1 = num4 + 10;
            string str8 = num1.ToString();
            string str9 = str7 + " CellID2=\"V_" + str8 + "\"" + " Encode=\"1\"" + " Value=\"0\"/>";
            text.Add(str9);
            num1 = num4 + 1;
            string str10 = "<Cell CellID=\"H_" + num1.ToString() + "\"";
            num1 = num4 + 10 + 2;
            string str11 = num1.ToString();
            string str12 = str10 + " CellID2=\"V_" + str11 + "\"" + " Encode=\"1\"" + " Value=\"" + str5 + "\"/>";
            text.Add(str12);
            num1 = num4 + 2;
            string str13 = "<Cell CellID=\"H_" + num1.ToString() + "\"";
            num1 = num4 + 10 + 4;
            string str14 = num1.ToString();
            string str15 = str13 + " CellID2=\"V_" + str14 + "\"" + " Encode=\"1\"" + " Value=\"" + str6 + "\"/>";
            text.Add(str15);
            text.Add("</Cells>");
            text.Add("</Section>");
            text.Add("</Sections>");
            try
            {
                File.WriteAllLines(path1, text.ToArray(), Encoding.UTF8);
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
                int num5 = (int)ExMessageBox.Show(2625, StartupBase.SasObj, "Đường dẫn file không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            catch (Exception ex)
            {
                int num5 = (int)ExMessageBox.Show(2630, StartupBase.SasObj, "Đường dẫn tập tin không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
        }

        private static void WriteEmptySection(int num, List<string> text, string M_IP_TIEN)
        {
            bool flag = true;
            text.Add("<Section Dynamic=\"1\" MaxRows=\"0\">");
            text.Add("<Cells>");
            ++num;
            string str1 = "<Cell CellID=\"C_" + num.ToString() + "\" CellID2=\"AU_" + (num + 10).ToString() + "\"";
            string str2;
            if (flag)
                str2 = str1 + " FirstCell=\"0\"";
            else
                str2 = str1 + " FirstCell=\"1\"";
            string str3 = str2 + " Encode=\"0\" Receive=\"1\" Value=\"\" StatusID=\"0001\"/>";
            text.Add(str3);
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "D", "C"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "E", "E"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "F", "G"));
            text.Add(HTKK.GetValue(num, (object)"", 3, "", "G", "M"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "H", "R"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "I", "X"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "J", "AB"));
            text.Add(HTKK.GetValue(num, (object)0, 1, M_IP_TIEN, "K", "AF"));
            text.Add(HTKK.GetValue(num, (object)0, 1, M_IP_TIEN, "M", "AN"));
            text.Add(HTKK.GetValue(num, (object)"", 0, "", "N", "AR"));
            text.Add("</Cells>");
            text.Add("</Section>");
        }

        private static bool IsWinVistaOrHigher()
        {
            return Environment.OSVersion.Version.Major >= 6;
        }

        private static string GetValue(
          int stt,
          object value,
          int type,
          string M_IP_TIEN,
          string cell,
          string cell2)
        {
            string str1 = "<Cell CellID=\"" + cell + "_" + stt.ToString() + "\" CellID2=\"" + cell2 + "_" + (stt + 10).ToString() + "\" Encode=\"1\" Receive=\"1\" Value=\"";
            string str2 = "\" StatusID=\"0001\"/>";
            switch (type)
            {
                case 0:
                    string str3 = value.ToString().Trim().Replace("&", "&amp;").Replace("\"", "&quot;").Replace("<", "&lt;").Replace(">", "&gt;");
                    str1 += str3;
                    break;
                case 1:
                    if (value == null || value is DBNull || value.ToString() == "")
                    {
                        str1 += "0";
                        break;
                    }
                    Decimal num1 = Convert.ToDecimal(value);
                    str1 = !(num1 == new Decimal(0)) ? str1 + num1.ToString(M_IP_TIEN) : str1 + "0";
                    break;
                case 2:
                    if (value == null || value is DBNull || value.ToString() == "")
                    {
                        str1 = str1 ?? "";
                        break;
                    }
                    Decimal num2 = Convert.ToDecimal(value);
                    str1 = (!(num2 == new Decimal(0)) ? str1 + num2.ToString(M_IP_TIEN) : str1 + "0") + "%";
                    break;
                case 3:
                    str1 = value != null && !(value is DBNull) && !(value.ToString() == "") ? str1 + ((DateTime)value).ToString("dd/MM/yyyy", (IFormatProvider)new CultureInfo("es-ES", false)) : str1 ?? "";
                    break;
            }
            return str1 + str2;
        }

        private static Decimal SumFunction(DataTable datatable, int loai)
        {
            Decimal num = new Decimal(0);
            foreach (DataRow row in (InternalDataCollectionBase)datatable.Rows)
            {
                if (loai == 1 && (row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || (row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "KT")) && !string.IsNullOrEmpty(row["t_tien2"].ToString().Trim()))
                    num += Decimal.Parse(row["t_tien2"].ToString().Trim());
                if (loai == 2 && (row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10") && !string.IsNullOrEmpty(row["t_tien2"].ToString().Trim()))
                    num += Decimal.Parse(row["t_tien2"].ToString().Trim());
                if (loai == 3 && (row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10") && !string.IsNullOrEmpty(row["t_thue"].ToString().Trim()))
                    num += Decimal.Parse(row["t_thue"].ToString().Trim());
            }
            return num;
        }
    }
}
