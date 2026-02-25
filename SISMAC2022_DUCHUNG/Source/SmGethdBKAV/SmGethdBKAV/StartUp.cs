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

namespace SmGethdBKAV
{
    internal class StartUp : StartupBase
    {
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;
        public static string WsUrl = "";
        public static string GUID = "";
        public static string TOKEN = "";
        public static DateTime ngay1;
        public static DateTime ngay2;
        public static int so_ct1;
        public static int so_ct2;
        public static string mau_so;
        public static string ky_hieu;
        public static DataTable newDataTable = null;
        public static DataTable sqlTableFieldList = null;
        public override void Run()
        {
            StartupBase.Namespace = "SmGethdBKAV";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(285, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("AmangoProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                
                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString().Trim());
                using (SqlCommand sqlcmd = new SqlCommand(string.Format("select token, guid, pattern, serial, url from user_bkav where status = '1' and user_name2 = '{0}'", StartUp.m_user_name)))
                {
                   DataTable dt = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
                    //if (dt.Rows.Count != 1)
                    //{
                    //    int num = (int)ExMessageBox.Show(286, StartupBase.SasObj, string.Format("Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD(Tên đăng nhập) {0}", StartUp.m_user_name), "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    //    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    //        return;
                    //    Application.Current.Shutdown();
                    //}
                    //Tài khoản kết nỗi BKAV
                    StartUp.WsUrl = dt.Rows[0]["url"].ToString().Trim();
                    StartUp.GUID = dt.Rows[0]["guid"].ToString().Trim();
                    StartUp.TOKEN = dt.Rows[0]["token"].ToString().Trim();
                    StartUp.mau_so = dt.Rows[0]["pattern"].ToString().Trim();
                    StartUp.ky_hieu = dt.Rows[0]["serial"].ToString().Trim();
                }
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "bkhddt");
                StartUp.newDataTable = StartUp.GetRow("bkhddt");
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmLoc.txtmau_so.Text = StartUp.mau_so;
                StartUp._frmLoc.txtky_hieu.Text = StartUp.ky_hieu;
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void QueryData(
          string mau_so,
          string ky_hieu,
          int so_ct1,
          int so_ct2)
        {
            try
            {

                string msg = string.Empty;
                List<InvoiceDataWS> listInvoiceDataWSResult = null;
                CommandObject810 object810 = new CommandObject810(mau_so, ky_hieu, so_ct1, so_ct2);
                string hd = string.Empty;
                Convertor.ObjectToString(object810, out hd);
                Result result;
                msg = ApiClient.CallApiBkav(hd, 810, StartUp.GUID, StartUp.TOKEN, StartUp.WsUrl, out result);
                if (msg.Length > 0)
                {
                    MessageBox.Show(msg);
                }
                else
                {
                    msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceDataWSResult);
                    if (msg.Length > 0)
                    {
                        MessageBox.Show(msg);
                    }
                    else
                    {
                        DateTime dateTime = DateTime.Now;
                        // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                        foreach (InvoiceDataWS invoiceResult in listInvoiceDataWSResult)
                        {
                            string inv_guid = !string.IsNullOrEmpty(invoiceResult.Invoice.InvoiceGUID) ? invoiceResult.Invoice.InvoiceGUID.ToString().Trim() : "";
                            string stt_rec = !string.IsNullOrEmpty(invoiceResult.PartnerInvoiceStringID) ? invoiceResult.PartnerInvoiceStringID.ToString().Trim() : "";
                            DataRow RowPH = StartUp.newDataTable.NewRow();
                            RowPH["inv_guid"] = inv_guid;

                            //DataTable row = StartUp.GetRow("bkhddt", string.Format("inv_guid = '{0}'",inv_guid));
                            //if (row.Rows.Count > 0)
                            //{
                            //    continue;
                            //}    
                            //Bỏ không dùng nữa
                            ListFunc.deleteRowInDatabaseByKey("bkhddt", "inv_guid", RowPH, StartupBase.SasObj);
                            int i = 0;
                            foreach (ListInvoiceDetailsW invoiceDetails in invoiceResult.ListInvoiceDetailsWS)
                            {
                                //PH
                                DataRow NewRow = StartUp.newDataTable.NewRow();
                                NewRow["date"] = dateTime.Date;
                                NewRow["date0"] = dateTime.Date;
                                NewRow["time"] = dateTime.ToString("HH:mm:ss");
                                NewRow["time0"] = dateTime.ToString("HH:mm:ss");
                                NewRow["user_id"] = StartUp.m_user_id;
                                NewRow["user_id0"] = StartUp.m_user_id;
                                NewRow["user_name"] = StartUp.m_user_name;
                                NewRow["user_name0"] = StartUp.m_user_name;
                                NewRow["status"] = "1";
                                NewRow["inv_guid"] = inv_guid;
                                int leght_stt_rec = ListFunc.GetLengthColumn(sqlTableFieldList, "stt_rec");
                                NewRow["stt_rec"] = stt_rec;
                                NewRow["stt_rec"] = NewRow["stt_rec"].ToString().Length <= leght_stt_rec ? NewRow["stt_rec"] : NewRow["stt_rec"].ToString().Substring(0, leght_stt_rec);


                                int leght_inv_code = ListFunc.GetLengthColumn(sqlTableFieldList, "inv_code");
                                NewRow["inv_code"] = Convert.ToString(invoiceResult.Invoice.InvoiceCode).Trim();
                                NewRow["inv_code"] = NewRow["inv_code"].ToString().Length <= leght_inv_code ? NewRow["inv_code"] : NewRow["inv_code"].ToString().Substring(0, leght_inv_code);
                                
                                int leght_inv_name = ListFunc.GetLengthColumn(sqlTableFieldList, "inv_name");                                
                                NewRow["inv_name"] = Convert.ToString(invoiceResult.Invoice.InvoiceTypeID).Trim();
                                NewRow["inv_name"] = NewRow["inv_name"].ToString().Length <= leght_inv_code ? NewRow["inv_name"] : NewRow["inv_name"].ToString().Substring(0, leght_inv_name);

                                NewRow["ngay_ct"] = Convert.ToDateTime(invoiceResult.Invoice.InvoiceDate);
                                int leght_mau_hddt = ListFunc.GetLengthColumn(sqlTableFieldList, "mau_hddt");
                                NewRow["mau_hddt"] = Convert.ToString(invoiceResult.Invoice.InvoiceForm).Trim();
                                NewRow["mau_hddt"] = NewRow["mau_hddt"].ToString().Length <= leght_mau_hddt ? NewRow["mau_hddt"] : NewRow["mau_hddt"].ToString().Substring(0, leght_mau_hddt);

                                int leght_so_seri_hddt = ListFunc.GetLengthColumn(sqlTableFieldList, "so_seri_hddt");
                                NewRow["so_seri_hddt"] = Convert.ToString(invoiceResult.Invoice.InvoiceSerial).Trim();
                                NewRow["so_seri_hddt"] = NewRow["so_seri_hddt"].ToString().Length <= leght_so_seri_hddt ? NewRow["so_seri_hddt"] : NewRow["so_seri_hddt"].ToString().Substring(0, leght_so_seri_hddt);

                                NewRow["so_ct_hddt"] = Convert.ToInt32(invoiceResult.Invoice.InvoiceNo.ToString().Trim());
                                switch (Convert.ToInt32(invoiceResult.Invoice.PayMethodID))
                                {
                                    case 1:
                                        NewRow["ht_tt"] = "Tiền mặt";
                                        break;
                                    case 2:
                                        NewRow["ht_tt"] = "Chuyển khoản";
                                        break;
                                    case 3:
                                        NewRow["ht_tt"] = "Tiền mặt/Chuyển khoản";
                                        break;
                                    case 4:
                                        NewRow["ht_tt"] = "Xuất hàng cho chi nhánh";
                                        break;
                                    case 5:
                                        NewRow["ht_tt"] = "Hàng biếu tặng";
                                        break;
                                    default:
                                        NewRow["ht_tt"] = "Tiền mặt";
                                        break;
                                }
                                int leght_ma_kh = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_kh");
                                NewRow["ma_kh"] = Convert.ToString(invoiceResult.Invoice.BuyerCode).Trim();
                                NewRow["ma_kh"] = NewRow["ma_kh"].ToString().Length <= leght_ma_kh ? NewRow["ma_kh"]: NewRow["ma_kh"].ToString().Substring(0, leght_ma_kh);

                                int leght_ong_ba = ListFunc.GetLengthColumn(sqlTableFieldList, "ong_ba");
                                NewRow["ong_ba"] = Convert.ToString(invoiceResult.Invoice.BuyerName).Trim();
                                NewRow["ong_ba"] = NewRow["ong_ba"].ToString().Length <= leght_ong_ba ? NewRow["ong_ba"] : NewRow["ong_ba"].ToString().Substring(0, leght_ong_ba);

                                int leght_ten_kh = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kh");
                                NewRow["ten_kh"] = Convert.ToString(invoiceResult.Invoice.BuyerUnitName).Trim();
                                NewRow["ten_kh"] = NewRow["ten_kh"].ToString().Length <= leght_ten_kh ? NewRow["ten_kh"] : NewRow["ten_kh"].ToString().Substring(0, leght_ten_kh);

                                int leght_dia_chi = ListFunc.GetLengthColumn(sqlTableFieldList, "dia_chi");
                                NewRow["dia_chi"] = Convert.ToString(invoiceResult.Invoice.BuyerAddress).Trim();
                                NewRow["dia_chi"] = NewRow["dia_chi"].ToString().Length <= leght_dia_chi ? NewRow["dia_chi"] : NewRow["dia_chi"].ToString().Substring(0, leght_dia_chi);

                                int leght_dien_thoai = ListFunc.GetLengthColumn(sqlTableFieldList, "dien_thoai");
                                NewRow["dien_thoai"] = Convert.ToString(invoiceResult.Invoice.ReceiverMobile).Trim();
                                NewRow["dien_thoai"] = NewRow["dien_thoai"].ToString().Length <= leght_dien_thoai ? NewRow["dien_thoai"] : NewRow["dien_thoai"].ToString().Substring(0, leght_dien_thoai);

                                int leght_ma_so_thue = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_so_thue");
                                NewRow["ma_so_thue"] = Convert.ToString(invoiceResult.Invoice.BuyerTaxCode).Trim();
                                NewRow["ma_so_thue"] = NewRow["ma_so_thue"].ToString().Length <= leght_ma_so_thue ? NewRow["ma_so_thue"] : NewRow["ma_so_thue"].ToString().Substring(0, leght_ma_so_thue);

                                int leght_e_mail = ListFunc.GetLengthColumn(sqlTableFieldList, "e_mail");
                                NewRow["e_mail"] = Convert.ToString(invoiceResult.Invoice.ReceiverEmail).Trim();
                                NewRow["e_mail"] = NewRow["e_mail"].ToString().Length <= leght_e_mail ? NewRow["e_mail"] : NewRow["e_mail"].ToString().Substring(0, leght_e_mail);

                                string tentknh = string.IsNullOrEmpty(invoiceResult.Invoice.BuyerBankAccount) ? "" : invoiceResult.Invoice.BuyerBankAccount.ToString().Trim();
                                int leght_tk_nh = ListFunc.GetLengthColumn(sqlTableFieldList, "tk_nh");
                                NewRow["tk_nh"] = tentknh.IndexOf("-") > 0 ? tentknh.Substring(0, tentknh.IndexOf("-")).Trim() : "";
                                NewRow["tk_nh"] = NewRow["tk_nh"].ToString().Length <= leght_tk_nh ? NewRow["tk_nh"] : NewRow["tk_nh"].ToString().Substring(0, leght_tk_nh);

                                int leght_ten_nh = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_nh");
                                NewRow["ten_nh"] = tentknh.IndexOf("-") > 0 ? tentknh.Substring(tentknh.IndexOf("-") + 1).Trim() : "";
                                NewRow["ten_nh"] = NewRow["ten_nh"].ToString().Length <= leght_ten_nh ? NewRow["ten_nh"] : NewRow["ten_nh"].ToString().Substring(0, leght_ten_nh);

                                int leght_dien_giai = ListFunc.GetLengthColumn(sqlTableFieldList, "dien_giai");
                                NewRow["dien_giai"] = Convert.ToString(invoiceResult.Invoice.Note).Trim();
                                NewRow["dien_giai"] = NewRow["dien_giai"].ToString().Length <= leght_dien_giai ? NewRow["dien_giai"] : NewRow["dien_giai"].ToString().Substring(0, leght_dien_giai);

                                NewRow["tinh_trang"] = Convert.ToInt32(invoiceResult.Invoice.InvoiceStatusID);
                                int leght_ma_nt = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_nt");
                                NewRow["ma_nt"] = Convert.ToString(invoiceResult.Invoice.CurrencyID).Trim();
                                NewRow["ma_nt"] = NewRow["ma_nt"].ToString().Length <= leght_ma_nt ? NewRow["ma_nt"] : NewRow["ma_nt"].ToString().Substring(0, leght_ma_nt);

                                NewRow["ty_gia"] = Convert.ToDecimal(invoiceResult.Invoice.ExchangeRate);
                                NewRow["t_tien2"] = Convert.ToDecimal(invoiceResult.Invoice.SumItemAmount);
                                NewRow["t_ck"] = Convert.ToDecimal(invoiceResult.Invoice.SumDiscountAmount);
                                NewRow["t_thue"] = Convert.ToString(invoiceResult.Invoice.SumTaxAmount);
                                NewRow["t_tt"] = Convert.ToString(invoiceResult.Invoice.SumPaymentAmount);

                                //CT
                                i += 1;
                                NewRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), i);
                                int leght_ma_vt = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_vt");
                                NewRow["ma_vt"] = Convert.ToString(invoiceDetails.ItemCode).Trim();
                                NewRow["ma_vt"] = NewRow["ma_vt"].ToString().Length <= leght_ma_vt ? NewRow["ma_vt"] : NewRow["ma_vt"].ToString().Substring(0, leght_ma_vt);

                                int leght_ten_vt = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_vt");
                                NewRow["ten_vt"] = Convert.ToString(invoiceDetails.ItemName).Trim();
                                NewRow["ten_vt"] = NewRow["ten_vt"].ToString().Length <= leght_ten_vt ? NewRow["ten_vt"] : NewRow["ten_vt"].ToString().Substring(0, leght_ten_vt);

                                int leght_dvt1 = ListFunc.GetLengthColumn(sqlTableFieldList, "dvt1");
                                NewRow["dvt1"] = Convert.ToString(invoiceDetails.UnitName).Trim();
                                NewRow["dvt1"] = NewRow["dvt1"].ToString().Length <= leght_dvt1 ? NewRow["dvt1"] : NewRow["dvt1"].ToString().Substring(0, leght_dvt1);

                                NewRow["so_luong"] = Convert.ToDecimal(invoiceDetails.Qty);
                                NewRow["gia2"] = Convert.ToDecimal(invoiceDetails.Price);
                                NewRow["tien2"] = Convert.ToDecimal(invoiceDetails.Amount); ;
                                NewRow["tl_cki"] = Convert.ToDecimal(invoiceDetails.DiscountRate);
                                NewRow["ck"] = Convert.ToDecimal(invoiceDetails.DiscountAmount);
                                NewRow["thue_suati"] = Convert.ToDecimal(invoiceDetails.TaxRate);
                                NewRow["thue"] = Convert.ToDecimal(invoiceDetails.TaxAmount);
                                int leghtUserDefineDetails = ListFunc.GetLengthColumn(sqlTableFieldList, "UserDefineDetails");
                                NewRow["UserDefineDetails"] = Convert.ToString(invoiceDetails.UserDefineDetails).ToString().Trim();
                                NewRow["UserDefineDetails"] = NewRow["UserDefineDetails"].ToString().Length <= leghtUserDefineDetails ? NewRow["UserDefineDetails"] : NewRow["UserDefineDetails"].ToString().Substring(0, leghtUserDefineDetails);
                                NewRow["TaxRateID"] = Convert.ToInt32(invoiceDetails.TaxRateID);

                                StartUp.newDataTable.Rows.Add(NewRow);
                            }
                        }

                        foreach (DataRow row in StartUp.newDataTable.Rows)
                        {
                            //DataRow row1 = row;
                            int kqi = ListFunc.inserRowInDataBase("bkhddt", row, StartupBase.SasObj);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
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
    }
    [Serializable]
    public class CommandObject810
    {
        public string InvoiceForm { get; set; }
        public string InvoiceSerial { get; set; }
        public int FromInvoiceNo { get; set; }
        public int ToInvoiceNo { get; set; }
        public CommandObject810(string _InvoiceForm, string _InvoiceSerial, int _FromInvoiceNo, int _ToInvoiceNo)
        {
            InvoiceForm = _InvoiceForm;
            InvoiceSerial = _InvoiceSerial;
            FromInvoiceNo = _FromInvoiceNo;
            ToInvoiceNo = _ToInvoiceNo;
        }
    }
}
