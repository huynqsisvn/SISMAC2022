using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Diagnostics;
using BSECUS;
using SasClsEinvoice;
using SasDataLib;
using System.Net;
using System.IO;
using System.Text;
using Newtonsoft.Json;

namespace CusGETHD
{
    public class StartUp : StartupBase
    {
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;
        public static string WsUrl = "";
        public static DateTime ngay1;
        public static DateTime ngay2;
        public static string type = "1";
        public static int so_ct1;
        public static int so_ct2;
        public static DataTable newDataTable = null;
        public static DataTable sqlTableFieldList = null;
        private static string url_phieu_thu = @"http://ctm139cg.ddns.net:8083/api/apiPhieuThu/ExportPhieuThu";
        private static string url_phieu_chi = @"http://ctm139cg.ddns.net:8083/api/apiPhieuChi/ExportPhieuChi";
        private static DataTable TablePC;
        private static DataTable TablePT;
        public static string[] url_arr;
        public override void Run()
        {
            StartupBase.Namespace = "CusGETHD";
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

                string ipinfo = "";
                try
                {
                    ipinfo = new System.Net.WebClient().DownloadString("https://ipinfo.io/ip");
                }
                catch{}
                if(ipinfo == "ctm139cg.ddns.net")
                {
                    StartUp.url_phieu_thu = @"http://192.168.1.245:8083/api/apiPhieuThu/ExportPhieuThu";
                    StartUp.url_phieu_chi = @"http://192.168.1.245:8083/api/apiPhieuChi/ExportPhieuChi";
                }  
                else
                {
                    //StartUp.url_phieu_thu = @"http://27.72.105.133:8083/api/apiPhieuThu/ExportPhieuThu";
                    //StartUp.url_phieu_chi = @"http://27.72.105.133:8083/api/apiPhieuChi/ExportPhieuChi";
                    StartUp.url_phieu_thu = @"http://ctm139cg.ddns.net:8083/api/apiPhieuThu/ExportPhieuThu";
                    StartUp.url_phieu_chi = @"http://ctm139cg.ddns.net:8083/api/apiPhieuChi/ExportPhieuChi";
                }

                //StartUp.url_arr = StartUp.CommandInfo["parameter"].ToString().Trim().Split('|');
                //if (!string.IsNullOrEmpty(StartUp.CommandInfo["parameter"].ToString().Trim()))
                //{
                //    StartUp.url_phieu_thu = @"" + StartUp.CommandInfo["parameter"].ToString().Trim() + @"/api/apiPhieuThu/ExportPhieuThu";
                //    StartUp.url_phieu_chi = @"" + StartUp.CommandInfo["parameter"].ToString().Trim() + @"/api/apiPhieuChi/ExportPhieuChi";
                //}    
                
                StartUp.TablePC = StartUp.GetRow("aphieuchi");
                StartUp.TablePT = StartUp.GetRow("aphieuthu");

                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString().Trim());

                sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "bkctqltn");
                StartUp.newDataTable = StartUp.GetRow("bkctqltn");
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void QueryData(DateTime ngay_ct1, DateTime ngay_ct2, string type)
        {
            try
            {
                string str = "";
                type = type ?? "1";
                int count = 0;
                if (type.ToString().Trim() == "1")
                {
                    StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(string.Format("DELETE FROM APHIEUTHU WHERE NgayThu BETWEEN '{0}' AND '{1}'", ngay_ct1.Date.ToString("yyyyMMdd"), ngay_ct2.Date.ToString("yyyyMMdd"))));
                    str = GETDAT_QLTN(url_phieu_thu);
                    PhieuThus phieuThus = null;
                    phieuThus = JsonConvert.DeserializeObject<PhieuThus>(str);
                    if (phieuThus != null && phieuThus.result == true)
                    {
                        int i = 0;
                        DateTime ngay = DateTime.MinValue;
                        string soct = "";
                        int id = 0;
                        foreach (var item in phieuThus.data)
                        {
                            DataRow row = StartUp.TablePT.NewRow();
                            row["TenKN"] = string.IsNullOrEmpty(item.TenKN) ? "" : item.TenKN.ToString().Trim();
                            row["TenLoai"] = string.IsNullOrEmpty(item.TenLoai) ? "" : item.TenLoai.ToString().Trim();
                            row["SoPT"] = string.IsNullOrEmpty(item.SoPT) ? "" : item.SoPT.ToString().Trim();
                            row["NgayThu"] = Convert.ToDateTime(item.NgayThu.ToString().Trim()).Date;
                            row["GioThu"] = Convert.ToDateTime(item.NgayThu.ToString().Trim()).ToString("hh:mm:ss");
                            row["LyDo"] = string.IsNullOrEmpty(item.LyDo) ? "" : item.LyDo.ToString().Trim();
                            row["SoTien"] = StartUp.Parsedecimal(item.SoTien, 0);
                            row["KyHieu"] = string.IsNullOrEmpty(item.KyHieu) ? "" : item.KyHieu.ToString().Trim();
                            row["TenKH"] = string.IsNullOrEmpty(item.TenKH) ? "" : item.TenKH.ToString().Trim();
                            row["NguoiNop"] = string.IsNullOrEmpty(item.NguoiNop) ? "" : item.NguoiNop.ToString().Trim();
                            row["DiaChiNN"] = string.IsNullOrEmpty(item.DiaChiNN) ? "" : item.DiaChiNN.ToString().Trim();
                            row["HinhThucTT"] = string.IsNullOrEmpty(item.HinhThucTT) ? "" : item.HinhThucTT.ToString().Trim();
                            row["TenNH"] = string.IsNullOrEmpty(item.TenNH) ? "" : item.TenNH.ToString().Trim();
                            row["SoTK"] = string.IsNullOrEmpty(item.SoTK) ? "" : item.SoTK.ToString().Trim();
                            row["MaKhoanMuc"] = string.IsNullOrEmpty(item.MaKhoanMuc) ? "" : item.MaKhoanMuc.ToString().Trim();
                            row["GhiChuCT"] = string.IsNullOrEmpty(item.GhiChuCT) ? "" : item.GhiChuCT.ToString().Trim();
                            row["SoTienCT"] = StartUp.Parsedecimal(item.SoTienCT, 0);
                            row["SoTaiKhoan"] = string.IsNullOrEmpty(item.SoTaiKhoan) ? "" : item.SoTaiKhoan.ToString().Trim();
                            row["TKCo"] = string.IsNullOrEmpty(item.TKCo) ? "" : item.TKCo.ToString().Trim();
                            row["TKNo"] = string.IsNullOrEmpty(item.TKNo) ? "" : item.TKNo.ToString().Trim();
                            row["ID"] = StartUp.ParseInt(item.ID, 0);
                            if(row["ID"].ToString().Trim() == id.ToString().Trim())
                            {
                                i++;
                            }
                            else
                            {
                                count++;
                                i = 1;
                                id = StartUp.ParseInt(item.ID, 0);
                            }
                            //if (row["SoPT"].ToString().Trim() == soct.Trim() && ((DateTime)row["NgayThu"]).ToString("yyyMMdd") == ngay.ToString("yyyMMdd"))
                            //{
                            //    i++;
                            //}
                            //else
                            //{
                            //    count++;
                            //    i = 1;
                            //    soct = row["SoPT"].ToString().Trim();
                            //    ngay = (DateTime)row["NgayThu"];
                            //}
                            row["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), i);

                            ListFunc.inserRowInDataBase("aphieuthu", row, StartupBase.SasObj);
                        }

                        //Thuc hien tao phieu thu tiền mặt, phu thu qua ngân hang
                    }

                }
                else
                {
                    StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(string.Format("DELETE FROM APHIEUCHI WHERE NgayChi BETWEEN '{0}' AND '{1}'", ngay_ct1.Date.ToString("yyyyMMdd"), ngay_ct2.Date.ToString("yyyyMMdd"))));
                    str = GETDAT_QLTN(url_phieu_chi);
                    if (!string.IsNullOrEmpty(str))
                    {
                        PhieuChis phieuChis = null;
                        phieuChis = JsonConvert.DeserializeObject<PhieuChis>(str);
                        if (phieuChis != null && phieuChis.result == true)
                        {
                            int i = 0;
                            DateTime ngay = DateTime.MinValue;
                            string soct = "";
                            int id = 0;
                            foreach (var item in phieuChis.data)
                            {
                                DataRow row = StartUp.TablePC.NewRow();
                                row["TenKN"] = string.IsNullOrEmpty(item.TenKN) ? "" : item.TenKN.ToString().Trim();
                                row["TenLoai"] = string.IsNullOrEmpty(item.TenLoai) ? "" : item.TenLoai.ToString().Trim();
                                row["SoPC"] = string.IsNullOrEmpty(item.SoPC) ? "" : item.SoPC.ToString().Trim();
                                row["NgayChi"] = Convert.ToDateTime(item.NgayChi.ToString().Trim()).Date;
                                row["GioChi"] = Convert.ToDateTime(item.NgayChi.ToString().Trim()).ToString("hh:mm:ss");
                                row["LyDo"] = string.IsNullOrEmpty(item.LyDo) ? "" : item.LyDo.ToString().Trim();
                                row["SoTien"] = StartUp.Parsedecimal(item.SoTien, 0);
                                row["KyHieu"] = string.IsNullOrEmpty(item.KyHieu) ? "" : item.KyHieu.ToString().Trim();
                                row["TenKH"] = string.IsNullOrEmpty(item.TenKH) ? "" : item.TenKH.ToString().Trim();
                                row["NguoiChi"] = string.IsNullOrEmpty(item.NguoiChi) ? "" : item.NguoiChi.ToString().Trim();
                                row["NguoiNhan"] = string.IsNullOrEmpty(item.NguoiNhan) ? "" : item.NguoiNhan.ToString().Trim();
                                row["DiaChiNN"] = string.IsNullOrEmpty(item.DiaChiNN) ? "" : item.DiaChiNN.ToString().Trim();
                                row["HinhThucTT"] = string.IsNullOrEmpty(item.HinhThucTT) ? "" : item.HinhThucTT.ToString().Trim();
                                row["TenNH"] = string.IsNullOrEmpty(item.TenNH) ? "" : item.TenNH.ToString().Trim();
                                row["SoTK"] = string.IsNullOrEmpty(item.SoTK) ? "" : item.SoTK.ToString().Trim();
                                row["MaDMChi"] = string.IsNullOrEmpty(item.MaDMChi) ? "" : item.MaDMChi.ToString().Trim();
                                row["GhiChuCT"] = string.IsNullOrEmpty(item.GhiChuCT) ? "" : item.GhiChuCT.ToString().Trim();
                                row["SoTienCT"] = StartUp.Parsedecimal(item.SoTienCT, 0);
                                row["SoTaiKhoan"] = string.IsNullOrEmpty(item.SoTaiKhoan) ? "" : item.SoTaiKhoan.ToString().Trim();
                                row["TKCo"] = string.IsNullOrEmpty(item.TKCo) ? "" : item.TKCo.ToString().Trim();
                                row["TKNo"] = string.IsNullOrEmpty(item.TKNo) ? "" : item.TKNo.ToString().Trim();
                                row["ID"] = StartUp.ParseInt(item.ID, 0);

                                if (row["ID"].ToString().Trim() == id.ToString().Trim())
                                {
                                    i++;
                                }
                                else
                                {
                                    count++;
                                    i = 1;
                                    id = StartUp.ParseInt(item.ID, 0);
                                }

                                //if (row["SoPC"].ToString().Trim() == soct.Trim() && ((DateTime)row["NgayChi"]).ToString("yyyMMdd") == ngay.ToString("yyyMMdd"))
                                //{
                                //    i++;
                                //}
                                //else
                                //{
                                //    count++;
                                //    i = 1;
                                //    soct = row["SoPC"].ToString().Trim();
                                //    ngay = (DateTime)row["NgayChi"];
                                //}
                                row["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), i);
                                ListFunc.inserRowInDataBase("aphieuchi", row, StartupBase.SasObj);
                            }
                        }

                        //Thuc hien tao phieu thu tiền mặt, phu thu qua ngân hang

                    }
                }
                
                //Thuc hien tao phieu
                if(count > 0)
                {
                    SqlCommand sqlcmd = new SqlCommand(); 
                    if (type.ToString().Trim() == "1")
                        sqlcmd.CommandText = "Exec [dbo].[APhieuThuCreate] @ngay1, @ngay2, @ma_dvcs, @user_id, @user_name";
                    else
                        sqlcmd.CommandText = "Exec [dbo].[APhieuChiCreate] @ngay1, @ngay2, @ma_dvcs, @user_id, @user_name";


                    sqlcmd.Parameters.Add("@ngay1", SqlDbType.VarChar).Value = string.Format("{0:yyyyMMdd}", (DateTime)ngay_ct1);
                    sqlcmd.Parameters.Add("@ngay2", SqlDbType.VarChar).Value = string.Format("{0:yyyyMMdd}", (DateTime)ngay_ct2);
                    sqlcmd.Parameters.Add("@ma_dvcs", SqlDbType.VarChar).Value = StartupBase.SasObj.M_ma_dvcs;
                    sqlcmd.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.m_user_id;
                    sqlcmd.Parameters.Add("@user_name", SqlDbType.VarChar).Value = StartUp.m_user_name;
                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlcmd);

                    if(ds != null && ds.Tables.Count > 0)
                    {
                        DataTable dataTable = ds.Tables[ds.Tables.Count - 1];
                        if (dataTable != null && dataTable.Rows.Count > 0)
                        {
                            if (dataTable.Rows[0]["YN"].ToString().Trim() == "1")
                                MessageBox.Show("Thực hiện tạo phiếu thành công: " + count.ToString() + " Phiếu");
                            else
                                MessageBox.Show("Lỗi thực hiện tạo phiếu");
                        }
                    }
                    else
                    {
                        MessageBox.Show("Lỗi thực hiện truy vấn thủ tục SQL");
                    }
                    return;
                }    
                else
                {
                    int num1 = (int)MessageBox.Show("Không có số liệu để tạo phiếu");
                }  
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                int num = (int)MessageBox.Show("Thực hiện lỗi");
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

        private static string GETDAT_QLTN(string url)
        {
            try
            {
                string postData = "{\"TuNgay\":\"" + StartUp.ngay1.ToString("dd/MM/yyyy").Replace("-", "/") + "\",\"DenNgay\":\"" + StartUp.ngay2.ToString("dd/MM/yyyy").Replace("-", "/") + "\"}";

                byte[] data = Encoding.UTF8.GetBytes(postData);

                HttpWebRequest myHttpWebRequest = (HttpWebRequest)WebRequest.Create(url);
                myHttpWebRequest.Method = "POST";
                myHttpWebRequest.ContentType = @"application/json; charset=utf-8"; //"application/json"; 
                myHttpWebRequest.Accept = "text";
                myHttpWebRequest.ContentLength = data.Length;
                Stream stream = myHttpWebRequest.GetRequestStream();
                stream.Write(data, 0, data.Length);
                stream.Close();
                StreamReader sr = new StreamReader(myHttpWebRequest.GetResponse().GetResponseStream());
                string Result = sr.ReadToEnd();

                return Result;
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
                return "";
            }

        }

        private static Decimal Parsedecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = defaultvalue;
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
        private static int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
    }
}
