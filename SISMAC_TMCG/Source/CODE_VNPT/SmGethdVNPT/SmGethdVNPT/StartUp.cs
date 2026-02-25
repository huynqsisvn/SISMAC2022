using SasControls;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Diagnostics;
using SasDataLib;
using SmGethdVNPT.Models;
using System.IO;
using System.Xml.Serialization;
using System.Globalization;
using System.Threading;
using System.Collections.Generic;

namespace SmGethdVNPT
{
    internal class StartUp : StartupBase
    {
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;
        public static string m_url_portal = "";
        public static string m_url_publish = "";
        public static string m_pattern = "";
        public static string m_serial = "";
        public static string m_account = "";
        public static string m_acpass = "";
        public static string m_user = "";
        public static string m_pass = "";
        public static int m_so_ct1;
        public static int m_so_ct2;
        public static string m_ma_dvcs = "";
        public static string m_ma_kn = "";

        public static DataTable newDataTable = null;
        public static DataTable sqlTableFieldList = null;

        public override void Run()
        {
            StartupBase.Namespace = "SmGethdVNPT";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(285, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"]);
                StartUp.m_ma_dvcs = StartupBase.SasObj.M_ma_dvcs.ToString().Trim();
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "bkhdvnpt");
                StartUp.newDataTable = StartUp.GetRow("bkhdvnpt");
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }
        public class Serializer
        {
            public T Deserialize<T>(string input) where T : class
            {
                System.Xml.Serialization.XmlSerializer ser = new System.Xml.Serialization.XmlSerializer(typeof(T));

                using (StringReader sr = new StringReader(input))
                {
                    return (T)ser.Deserialize(sr);
                }
            }

            public string Serialize<T>(T ObjectToSerialize)
            {
                XmlSerializer xmlSerializer = new XmlSerializer(ObjectToSerialize.GetType());

                using (StringWriter textWriter = new StringWriter())
                {
                    xmlSerializer.Serialize(textWriter, ObjectToSerialize);
                    return textWriter.ToString();
                }
            }
        }
       public static void QueryData(
         string ma_kn, string account, string acpass, string user, string pass, string pattern, string serial, string url_publish, string url_portal, int so_ct1, int so_ct2)
        {
            FrmWaiting frmWaiting = new FrmWaiting(100);
            frmWaiting.Set(10);
            frmWaiting.Show();

            CultureInfo currentCulture = Thread.CurrentThread.CurrentCulture;
            Thread.CurrentThread.CurrentCulture = new CultureInfo("en-US");
            try
            {
                string errorsohd = "";
                int counthd = 0;
                for (int so = so_ct1; so <= so_ct2; so++)
                {
                    frmWaiting.Set(30);
                    string invToken = pattern + ";" + serial + ";" + string.Format("{0:0000000}", so);
                    string xmldataInv = "";
                    string msg = string.Empty;
                    

                    //Lay trang thai hoa don
                    msg = SisClsEinvoice.ApiClient.VNPT_TT78_listInvFromNoToNo(so.ToString().Trim(), so.ToString().Trim(), pattern, serial, user, pass, url_portal, out xmldataInv);

                    if (string.IsNullOrEmpty(msg) && xmldataInv.StartsWith("ERR"))
                    {
                        errorsohd = errorsohd + (string.IsNullOrEmpty(errorsohd) ? "" : ";") + ("(Số hóa đơn: " + so.ToString().Trim() + ": " + msg + ")");
                        continue;
                    }
                    SmGethdVNPT.Models.Data HdStatus = new SmGethdVNPT.Models.Data();
                    XmlSerializer serializer1 = new XmlSerializer(typeof(SmGethdVNPT.Models.Data));
                    using (StringReader reader1 = new StringReader(xmldataInv))
                    {
                        HdStatus = (SmGethdVNPT.Models.Data)serializer1.Deserialize(reader1);
                    }

                    if (HdStatus == null || HdStatus.Item == null || HdStatus.Item.status.ToString().Trim() == "3" || HdStatus.Item.status.ToString().Trim() == "4" || HdStatus.Item.status.ToString().Trim() == "5")
                    {
                        continue;
                    }


                    //Lay thong tin chi tiet hoa don
                    msg = "";
                    xmldataInv = "";
                    msg = SisClsEinvoice.ApiClient.VNPT_TT78_downloadInvNoPay(invToken, user, pass, url_portal, out xmldataInv);
                    if (string.IsNullOrEmpty(msg) && xmldataInv.StartsWith("ERR"))
                    {
                        msg = xmldataInv;
                    }
                    if (string.IsNullOrEmpty(msg))
                    {
                        HDon hDon = new HDon();
                        XmlSerializer serializer = new XmlSerializer(typeof(HDon));
                        using (StringReader reader = new StringReader(xmldataInv))
                        {
                            hDon = (HDon)serializer.Deserialize(reader);
                        }

                        string strFkey = hDon.Fkey.ToString().Trim();

                        decimal t_thue = SysFunc.Round(SysFunc.Parsedecimal(hDon.DLHDon.NDHDon.TToan.TgTThue, 0), 0);
                        decimal t_tien2 = SysFunc.Round(SysFunc.Parsedecimal(hDon.DLHDon.NDHDon.TToan.TgTCThue, 0), 0);

                        int leght_ma_thue = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_thue");

                        string ma_thue = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.TToan.THTTLTSuat[0].TSuat) ? "" : hDon.DLHDon.NDHDon.TToan.THTTLTSuat[0].TSuat.ToString().Trim();

                        decimal thue_suat = SysFunc.Parsedecimal(ma_thue, 0);

                        decimal sum_thuect = 0;
                        //Chi tiet vat tu
                        for (
                            
                            int i = 0; i < hDon.DLHDon.NDHDon.DSHHDVu.Count; i++)
                        {
                            HHDVu hHDVu = hDon.DLHDon.NDHDon.DSHHDVu[i];

                            DataRow newRow = StartUp.newDataTable.NewRow();
                            newRow["ma_kn"] = ma_kn.ToString().Trim();
                            newRow["date"] = DateTime.Now.Date;
                            newRow["time"] = DateTime.Now.ToString("HH:mm:ss").Trim();
                            newRow["user_id"] = StartUp.m_user_id;
                            newRow["user_name"] = StartUp.m_user_name;

                            int leght_Fkey = ListFunc.GetLengthColumn(sqlTableFieldList, "fkey");
                            newRow["fkey"] = strFkey;
                            newRow["fkey"] = newRow["fkey"].ToString().Length <= leght_Fkey ? newRow["fkey"] : newRow["fkey"].ToString().Substring(0, leght_Fkey);

                            newRow["ngay_ct"] = hDon.DLHDon.TTChung.NLap;

                            int leght_KHMSHDon = ListFunc.GetLengthColumn(sqlTableFieldList, "mau_hddt");
                            newRow["mau_hddt"] = hDon.DLHDon.TTChung.KHMSHDon.ToString().Trim();
                            newRow["mau_hddt"] = newRow["mau_hddt"].ToString().Length <= leght_KHMSHDon ? newRow["mau_hddt"] : newRow["mau_hddt"].ToString().Substring(0, leght_KHMSHDon);

                            int leght_KHHDon = ListFunc.GetLengthColumn(sqlTableFieldList, "so_seri_hddt");
                            newRow["so_seri_hddt"] = hDon.DLHDon.TTChung.KHHDon.ToString().Trim();
                            newRow["so_seri_hddt"] = newRow["so_seri_hddt"].ToString().Length <= leght_KHHDon ? newRow["so_seri_hddt"] : newRow["so_seri_hddt"].ToString().Substring(0, leght_KHHDon);

                            int leght_SHDon = ListFunc.GetLengthColumn(sqlTableFieldList, "so_ct_hddt");
                            newRow["so_ct_hddt"] = hDon.DLHDon.TTChung.SHDon.ToString().Trim();
                            newRow["so_ct_hddt"] = newRow["so_ct_hddt"].ToString().Length <= leght_SHDon ? newRow["so_ct_hddt"] : newRow["so_ct_hddt"].ToString().Substring(0, leght_SHDon);

                            int leght_DVTTe = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_nt");
                            newRow["ma_nt"] = string.IsNullOrEmpty(hDon.DLHDon.TTChung.DVTTe) ? "" : hDon.DLHDon.TTChung.DVTTe.ToString().Trim();
                            newRow["ma_nt"] = newRow["ma_nt"].ToString().Length <= leght_DVTTe ? newRow["ma_nt"] : newRow["ma_nt"].ToString().Substring(0, leght_DVTTe);

                            newRow["ty_gia"] = SysFunc.Parsedecimal(hDon.DLHDon.TTChung.TGia, 1);

                            int leght_HTTToan = ListFunc.GetLengthColumn(sqlTableFieldList, "ht_tt");
                            
                            newRow["ht_tt"] = string.IsNullOrEmpty(hDon.DLHDon.TTChung.HTTToan) ? "" : hDon.DLHDon.TTChung.HTTToan.ToString().Trim();

                            newRow["ht_tt"] = newRow["ht_tt"].ToString().Length <= leght_HTTToan ? newRow["ht_tt"] : newRow["ht_tt"].ToString().Substring(0, leght_HTTToan);

                            int leght_MKHang = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_kh_hddt");
                            newRow["ma_kh_hddt"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.NMua.MKHang) ? "" : hDon.DLHDon.NDHDon.NMua.MKHang.ToString().Trim();
                            newRow["ma_kh_hddt"] = newRow["ma_kh_hddt"].ToString().Length <= leght_MKHang ? newRow["ma_kh_hddt"] : newRow["ma_kh_hddt"].ToString().Substring(0, leght_MKHang);

                            int leght_Ten = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kh_hddt");


                            newRow["ten_kh_hddt"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.NMua.Ten) ? "" : hDon.DLHDon.NDHDon.NMua.Ten.ToString().Trim();
                            newRow["ten_kh_hddt"] = newRow["ten_kh_hddt"].ToString().Length <= leght_Ten ? newRow["ten_kh_hddt"] : newRow["ten_kh_hddt"].ToString().Substring(0, leght_Ten);

                            int leght_ong_ba_hddt = ListFunc.GetLengthColumn(sqlTableFieldList, "ong_ba_hddt");

                            newRow["ong_ba_hddt"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.NMua.HVTNMHang) ? "" : hDon.DLHDon.NDHDon.NMua.HVTNMHang.ToString().Trim();
                            newRow["ong_ba_hddt"] = newRow["ong_ba_hddt"].ToString().Length <= leght_ong_ba_hddt ? newRow["ong_ba_hddt"] : newRow["ong_ba_hddt"].ToString().Substring(0, leght_ong_ba_hddt);


                            int leght_MST = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_so_thue_hddt");
                            newRow["ma_so_thue_hddt"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.NMua.MST) ? "" : hDon.DLHDon.NDHDon.NMua.MST.ToString().Trim();
                            newRow["ma_so_thue_hddt"] = newRow["ma_so_thue_hddt"].ToString().Length <= leght_MST ? newRow["ma_so_thue_hddt"] : newRow["ma_so_thue_hddt"].ToString().Substring(0, leght_MST);

                            int leght_DChi = ListFunc.GetLengthColumn(sqlTableFieldList, "dia_chi_hddt");
                            newRow["dia_chi_hddt"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.NMua.DChi) ? "" : hDon.DLHDon.NDHDon.NMua.DChi.ToString().Trim();
                            newRow["dia_chi_hddt"] = newRow["dia_chi_hddt"].ToString().Length <= leght_DChi ? newRow["dia_chi_hddt"] : newRow["dia_chi_hddt"].ToString().Substring(0, leght_DChi);

                            newRow["t_tien2"] = SysFunc.Round(SysFunc.Parsedecimal(hDon.DLHDon.NDHDon.TToan.TgTCThue, 0), 0);
                            newRow["t_thue"] = SysFunc.Parsedecimal(hDon.DLHDon.NDHDon.TToan.TgTThue, 0); 
                            newRow["t_tt"] = SysFunc.Round(SysFunc.Parsedecimal(hDon.DLHDon.NDHDon.TToan.TgTTTBSo, 0), 0);

                            int leght_TgTTTBChu = ListFunc.GetLengthColumn(sqlTableFieldList, "t_tt_chu");
                            newRow["t_tt_chu"] = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.TToan.TgTTTBChu) ? "" : hDon.DLHDon.NDHDon.TToan.TgTTTBChu.ToString().Trim();
                            newRow["t_tt_chu"] = newRow["t_tt_chu"].ToString().Length <= leght_TgTTTBChu ? newRow["t_tt_chu"] : newRow["t_tt_chu"].ToString().Substring(0, leght_TgTTTBChu);


                            newRow["ma_qs"] = newRow["mau_hddt"].ToString().Trim() + newRow["so_seri_hddt"].ToString().Trim();
                            newRow["inv_guid"] = Guid.NewGuid().ToString().Trim().ToUpper();

                            newRow["tchat_hddt"] = hHDVu.TChat.ToString();
                            newRow["stt"] = StartUp.ParseInt(hHDVu.STT.ToString(), 0);

                            int leght_MHHDVu = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_vt_hddt");
                            newRow["ma_vt_hddt"] = string.IsNullOrEmpty(hHDVu.MHHDVu) ? "" : hHDVu.MHHDVu.ToString().Trim();
                            newRow["ma_vt_hddt"] = newRow["ma_vt_hddt"].ToString().Length <= leght_MHHDVu ? newRow["ma_vt_hddt"] : newRow["ma_vt_hddt"].ToString().Substring(0, leght_MHHDVu);

                            int leght_THHDVu = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_vt_hddt");
                            newRow["ten_vt_hddt"] = string.IsNullOrEmpty(hHDVu.THHDVu) ? "" : hHDVu.THHDVu.ToString().Trim();
                            newRow["ten_vt_hddt"] = newRow["ten_vt_hddt"].ToString().Length <= leght_THHDVu ? newRow["ten_vt_hddt"] : newRow["ten_vt_hddt"].ToString().Substring(0, leght_THHDVu);

                            int leght_DVTinh = ListFunc.GetLengthColumn(sqlTableFieldList, "dvt_hddt");
                            newRow["dvt_hddt"] = string.IsNullOrEmpty(hHDVu.DVTinh) ? "" : hHDVu.DVTinh.ToString().Trim();
                            newRow["dvt_hddt"] = newRow["dvt_hddt"].ToString().Length <= leght_DVTinh ? newRow["dvt_hddt"] : newRow["dvt_hddt"].ToString().Substring(0, leght_DVTinh);

                            newRow["so_luong"] = SysFunc.Round(SysFunc.Parsedecimal(hHDVu.SLuong, 0),3);
                            newRow["gia2"] = SysFunc.Parsedecimal(hHDVu.DGia, 0);
                            newRow["tl_ck"] = SysFunc.Parsedecimal(hHDVu.TLCKhau, 0);
                            newRow["ck"] = SysFunc.Parsedecimal(hHDVu.STCKhau, 0);

                            //newRow["ma_thue"] = SysFunc.Parsedecimal(hHDVu.TSuat, 0);
                            //newRow["ma_thue"]  = string.IsNullOrEmpty(hDon.DLHDon.NDHDon.TToan.THTTLTSuat[i].TSuat) ? "" : hDon.DLHDon.NDHDon.TToan.THTTLTSuat[i].TSuat.ToString().Trim();

                            //newRow["ma_thue"] = ma_thue.ToString().Trim().Length <= leght_ma_thue ? ma_thue.ToString().Trim() : ma_thue.ToString().Trim().Substring(0, leght_ma_thue);

                            string ma_thue1 = string.IsNullOrEmpty(hHDVu.TSuat) ? "" : hHDVu.TSuat.ToString().Trim();
                            newRow["ma_thue"] = ma_thue1;

                            decimal thue_suat1 = SysFunc.Parsedecimal(ma_thue1.Replace("%", "").Trim(), 0);

                            newRow["thue_suat"] = thue_suat1;
                            decimal tien2 = SysFunc.Parsedecimal(hHDVu.ThTien, 0);
                            newRow["tien2"] = tien2;

                            decimal thue = t_tien2 == 0 ? 0 : SysFunc.Round(SysFunc.Parsedecimal(tien2 * thue_suat1 /100, 0), 0);
                            sum_thuect += thue;
                            newRow["thue"] = thue;

                            if (i == hDon.DLHDon.NDHDon.DSHHDVu.Count - 1)
                            {
                                newRow["thue"] = thue + (t_thue - sum_thuect);
                                ++counthd;
                            }
                            newRow["tt"] = SysFunc.Parsedecimal(newRow["tien2"], 0) + SysFunc.Parsedecimal(newRow["thue"], 0);



                            StartUp.newDataTable.Rows.Add(newRow);
                        }
                    }
                    else
                    {
                        errorsohd = errorsohd + (string.IsNullOrEmpty(errorsohd) ? "" : ";") + ("(Số hóa đơn: " + so.ToString().Trim() + ": " + msg + ")");
                    }
                }
                frmWaiting.Set(50);
                if (string.IsNullOrEmpty(errorsohd))
                {
                    //Xoa so lieu da co
                    if (StartUp.newDataTable.Rows.Count > 0)
                    {
                        StartUp.SasObj.ExcuteNonQuery(new SqlCommand(string.Format("DELETE FROM bkhdvnpt WHERE ma_kn = '{0}' and so_seri_hddt = '{1}' AND so_ct_hddt >= {2} AND so_ct_hddt <= {3} ", ma_kn, serial,so_ct1,so_ct2)));
                        InsertBulkCopy_bkhdvnpt();

                        frmWaiting.Set(100);
                        frmWaiting.Hide();

                        MessageBox.Show(string.Format("Đã cập nhật <{0}> hóa đơn về phần mềm", counthd.ToString()), "Thông báo");
                    }
                    else
                    {
                        frmWaiting.Set(100);
                        frmWaiting.Hide();
                        MessageBox.Show(string.Format("Không có hóa đơn nào được lấy về phần mềm"), "Thông báo", MessageBoxButton.OK, MessageBoxImage.Error);
                    }
                }
                else
                {
                    frmWaiting.Set(100);
                    frmWaiting.Hide();
                    MessageBox.Show("Có lỗi khi lấy hóa đơn: " + errorsohd, "Thông báo");
                    MessageBox.Show("Không có hóa đơn nào cập nhật về phần mềm", "Thông báo");
                }
            }
            catch (Exception ex)
            {
                frmWaiting.Set(100);
                frmWaiting.Hide();
                ErrorLog.CatchMessage(ex);
            }
            finally
            {
                frmWaiting.Hide();
                frmWaiting.Close();
                Thread.CurrentThread.CurrentCulture = currentCulture;
            }
        }

        public static DataTable GetRow(string sqlTableName)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "select * from " + sqlTableName + " where 1=0";
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }
        public static DataTable GetRow(string sqlTableName, string sqlwhere)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "select * from " + sqlTableName + " where " + sqlwhere;
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }
        public static decimal Parsedecimal(object obj, decimal defaultvalue)
        {
            decimal result = defaultvalue;
            try
            {
                if (obj != null)
                {

                    result = Convert.ToDecimal(obj.ToString(), new System.Globalization.CultureInfo("en-US"));
                }
            }
            catch
            {
                result = defaultvalue;
            }
            return result;
        }
        public static int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
        private static void InsertBulkCopy_bkhdvnpt()
        {
            SqlConnection sqlConnection = new SqlConnection(StartupBase.SasObj.DEFAULT_CONNECTION_STRING);
            try
            {
                sqlConnection.Open();

                SqlTransaction sqlTransaction = sqlConnection.BeginTransaction();
                SqlBulkCopy sqlBulkCopy = new SqlBulkCopy(sqlConnection, SqlBulkCopyOptions.Default, sqlTransaction);
                SqlCommand sqlCommand = new SqlCommand();
                sqlCommand.Transaction = sqlTransaction;
                sqlCommand.Connection = sqlConnection;
                try
                {
                    sqlBulkCopy.BatchSize = 500;
                    sqlBulkCopy.DestinationTableName = "bkhdvnpt";
                    sqlCommand.CommandText = "";
                    foreach (DataColumn column in StartUp.newDataTable.Columns)
                    {
                        sqlBulkCopy.ColumnMappings.Add(column.ColumnName, column.ColumnName);
                    }
                    if (StartUp.newDataTable.Rows.Count > 0)
                    {
                        sqlBulkCopy.WriteToServer(StartUp.newDataTable);
                    }
                    sqlTransaction.Commit();

                    //Cap nhat ma kh, ma_vt
                    try
                    {
                        if (StartUp.newDataTable.Rows.Count > 0)
                        {
                            SqlCommand cmd1 = new SqlCommand();
                            string[] strArray1 = StartUp.CommandInfo["store_proc"].ToString().Split('|');
                            cmd1.CommandText = "Exec " + strArray1[0].ToString().Trim() + " @ma_kn,@ky_hieu,@so_ct1,@so_ct2";
                            cmd1.Parameters.Add("@ma_kn", SqlDbType.NVarChar).Value = StartUp.m_ma_kn.ToString().Trim();
                            cmd1.Parameters.Add("@ky_hieu", SqlDbType.NVarChar).Value = StartUp.m_serial.ToString().Trim();
                            cmd1.Parameters.Add("@so_ct1", SqlDbType.Int).Value = StartUp.m_so_ct1;
                            cmd1.Parameters.Add("@so_ct2", SqlDbType.Int).Value = StartUp.m_so_ct2;
                            StartUp.SasObj.ExcuteNonQuery(cmd1);
                        }
                    }
                    catch{
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show(ex.Message);
                    sqlTransaction.Rollback();
                }
                finally
                {
                    sqlConnection.Close();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
            finally
            {
                sqlConnection.Close();
            }
        }
    }
}
