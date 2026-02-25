using BSECUS;
using SasClsEinvoice;
using SasLib;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;

namespace SasCusEinvoice
{
    public class UpdateInvoice
    {
        public static SasObject SasO { get; set; }
        public static string ncc { get; set; }
        public static string ma_ct { get; set; }
        public static DataSet ds { get; set; }
        public UpdateInvoice(SasObject _sasO, DataSet _ds, string _ncc, string _ma_ct)
        {
            UpdateInvoice.SasO = _sasO;
            UpdateInvoice.ncc = _ncc;
            UpdateInvoice.ds = _ds;
            UpdateInvoice.ma_ct = _ma_ct;
        }
        #region BKAV
        public string BKAV_Create(out string sGUID, out string sInvoiceForm, out string sInvoiceSerial, out string sInvoiceNo)
        {
            sGUID = "";
            sInvoiceForm = "";
            sInvoiceSerial = "";
            sInvoiceNo = "";
            string sr = ds.Tables[0].Rows[0]["ma_qs"].ToString().Trim();
            string msg = string.Empty;
            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where serial = '" + sr + "'"))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0]; 
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = string.Empty;
                msg = InvoiceInfo.GetListInvoiceDataWS(UpdateInvoice.ds, out hd);
                if (msg.Length > 0) return msg;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd,100, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                List<InvoiceResult> listInvoiceResult = null;
                msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceResult);
                if (msg.Length > 0) return msg;

                // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                foreach (InvoiceResult invoiceResult in listInvoiceResult)
                {
                    if (invoiceResult.Status == 0)
                    {
                        sGUID += string.IsNullOrEmpty(sGUID) ? invoiceResult.InvoiceGUID.ToString() : (";" + invoiceResult.InvoiceGUID.ToString());
                        sInvoiceForm += string.IsNullOrEmpty(sInvoiceForm) ? invoiceResult.InvoiceForm.ToString() : (";" + invoiceResult.InvoiceForm.ToString());
                        sInvoiceSerial += string.IsNullOrEmpty(sInvoiceSerial) ? invoiceResult.InvoiceSerial.ToString() : (";" + invoiceResult.InvoiceSerial.ToString());
                        sInvoiceNo += string.IsNullOrEmpty(sInvoiceNo) ? invoiceResult.InvoiceNo.ToString() : (";" + invoiceResult.InvoiceNo.ToString());
                    }
                    else
                        msg = msg + "; " + invoiceResult.MessLog;
                }
            }
            return msg;
        }
        public string BKAV_Create_MTT(out string sGUID, out string sInvoiceForm, out string sInvoiceSerial, out string sInvoiceNo)
        {
            sGUID = "";
            sInvoiceForm = "";
            sInvoiceSerial = "";
            sInvoiceNo = "";
            string sr = ds.Tables[0].Rows[0]["ma_qs"].ToString().Trim();
            string msg = string.Empty;
            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where serial = '" + sr + "'"))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = string.Empty;
                msg = InvoiceInfo.GetListInvoiceDataWS(UpdateInvoice.ds, out hd);
                if (msg.Length > 0) return msg;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 111, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                List<InvoiceResult> listInvoiceResult = null;
                msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceResult);
                if (msg.Length > 0) return msg;

                // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                foreach (InvoiceResult invoiceResult in listInvoiceResult)
                {
                    if (invoiceResult.Status == 0)
                    {
                        sGUID += string.IsNullOrEmpty(sGUID) ? invoiceResult.InvoiceGUID.ToString() : (";" + invoiceResult.InvoiceGUID.ToString());
                        sInvoiceForm += string.IsNullOrEmpty(sInvoiceForm) ? invoiceResult.InvoiceForm.ToString() : (";" + invoiceResult.InvoiceForm.ToString());
                        sInvoiceSerial += string.IsNullOrEmpty(sInvoiceSerial) ? invoiceResult.InvoiceSerial.ToString() : (";" + invoiceResult.InvoiceSerial.ToString());
                        sInvoiceNo += string.IsNullOrEmpty(sInvoiceNo) ? invoiceResult.InvoiceNo.ToString() : (";" + invoiceResult.InvoiceNo.ToString());
                    }
                    else
                        msg = msg + "; " + invoiceResult.MessLog;
                }
            }
            return msg;
        }

        public string BKAV_Replace(out string sGUID, out string sInvoiceForm, out string sInvoiceSerial, out string sInvoiceNo)
        {
            sGUID = "";
            sInvoiceForm = "";
            sInvoiceSerial = "";
            sInvoiceNo = "";
            string sr = ds.Tables[0].Rows[0]["ma_qs"].ToString().Trim();
            string msg = string.Empty;
            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where serial = '" + sr + "'"))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = string.Empty;
                msg = InvoiceInfo.GetListInvoiceDataWS(UpdateInvoice.ds, out hd);
                if (msg.Length > 0) return msg;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 123, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                List<InvoiceResult> listInvoiceResult = null;
                msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceResult);
                if (msg.Length > 0) return msg;

                // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                foreach (InvoiceResult invoiceResult in listInvoiceResult)
                {
                    if (invoiceResult.Status == 0)
                    {
                        sGUID += string.IsNullOrEmpty(sGUID) ? invoiceResult.InvoiceGUID.ToString() : (";" + invoiceResult.InvoiceGUID.ToString());
                        sInvoiceForm += string.IsNullOrEmpty(sInvoiceForm) ? invoiceResult.InvoiceForm.ToString() : (";" + invoiceResult.InvoiceForm.ToString());
                        sInvoiceSerial += string.IsNullOrEmpty(sInvoiceSerial) ? invoiceResult.InvoiceSerial.ToString() : (";" + invoiceResult.InvoiceSerial.ToString());
                        sInvoiceNo += string.IsNullOrEmpty(sInvoiceNo) ? invoiceResult.InvoiceNo.ToString() : (";" + invoiceResult.InvoiceNo.ToString());
                    }
                    else
                        msg = msg + "; " + invoiceResult.MessLog;
                }
            }
            return msg;
        }
        public string BKAV_Update(out string sGUID, out string sInvoiceForm, out string sInvoiceSerial, out string sInvoiceNo)
        {
            sGUID = "";
            sInvoiceForm = "";
            sInvoiceSerial = "";
            sInvoiceNo = "";

            string sr = ds.Tables[0].Rows[0]["ma_qs"].ToString().Trim();
            string msg = string.Empty;
            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where serial = '" + sr + "'"))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = string.Empty;
                msg = InvoiceInfo.GetListInvoiceDataWS(UpdateInvoice.ds, out hd);
                if (msg.Length > 0) return msg;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 200, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                List<InvoiceResult> listInvoiceResult = null;
                msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceResult);
                if (msg.Length > 0) return msg;

                // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                foreach (InvoiceResult invoiceResult in listInvoiceResult)
                {
                    if (invoiceResult.Status == 0)
                    {
                        sGUID += string.IsNullOrEmpty(sGUID) ? invoiceResult.InvoiceGUID.ToString() : (";" + invoiceResult.InvoiceGUID.ToString());
                        sInvoiceForm += string.IsNullOrEmpty(sInvoiceForm) ? invoiceResult.InvoiceForm.ToString() : (";" + invoiceResult.InvoiceForm.ToString());
                        sInvoiceSerial += string.IsNullOrEmpty(sInvoiceSerial) ? invoiceResult.InvoiceSerial.ToString() : (";" + invoiceResult.InvoiceSerial.ToString());
                        sInvoiceNo += string.IsNullOrEmpty(sInvoiceNo) ? invoiceResult.InvoiceNo.ToString() : (";" + invoiceResult.InvoiceNo.ToString());
                    }
                    else
                        msg = msg + "; " + invoiceResult.MessLog;
                }
            }
            return msg;
        }

        public string BKAV_GetFilePDF(string GetInvoiceLink, string filename)
        {
            string msg = string.Empty;

            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand(string.Format("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where status = '1' and user_name2 = '{0}'", m_user_name)))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = GetInvoiceLink;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 808, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                else
                {
                    InvoiceDataFileBase64 invoiceDataFileBase64 = null;
                    msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out invoiceDataFileBase64);
                    if (msg.Length > 0) return msg;

                    try
                    {
                        File.WriteAllBytes(filename, Convert.FromBase64String(invoiceDataFileBase64.PDF));
                    }
                    catch (Exception ex)
                    {
                        msg = "Error: " + ex.ToString();
                    }
                }
            }
            return msg;
        }
        #endregion
        #region MIV
        public string MIV_Create(out string sGUID, out string sInvoiceForm, out string sInvoiceSerial, out string sInvoiceNo)
        {
            sGUID = "";
            sInvoiceForm = "";
            sInvoiceSerial = "";
            sInvoiceNo = "";

            string msg = string.Empty;
            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand(string.Format("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where status = '1' and user_name2 = '{0}'", m_user_name)))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử M-Invoice: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = string.Empty;
                msg = InvoiceInfo.GetListInvoiceDataWS(UpdateInvoice.ds, out hd);
                if (msg.Length > 0) return msg;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 100, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                List<InvoiceResult> listInvoiceResult = null;
                msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out listInvoiceResult);
                if (msg.Length > 0) return msg;

                // Bước 4: Xử lý từng kết quả trong Danh sách kết quả trả về (mỗi 1 kết quả ứng với 1 Hóa đơn trong danh sách được gửi lên WS)
                foreach (InvoiceResult invoiceResult in listInvoiceResult)
                {
                    if (invoiceResult.Status == 0)
                    {
                        sGUID += string.IsNullOrEmpty(sGUID) ? invoiceResult.InvoiceGUID.ToString() : (";" + invoiceResult.InvoiceGUID.ToString());
                        sInvoiceForm += string.IsNullOrEmpty(sInvoiceForm) ? invoiceResult.InvoiceForm.ToString() : (";" + invoiceResult.InvoiceForm.ToString());
                        sInvoiceSerial += string.IsNullOrEmpty(sInvoiceSerial) ? invoiceResult.InvoiceSerial.ToString() : (";" + invoiceResult.InvoiceSerial.ToString());
                        sInvoiceNo += string.IsNullOrEmpty(sInvoiceNo) ? invoiceResult.InvoiceNo.ToString() : (";" + invoiceResult.InvoiceNo.ToString());
                    }
                    else
                        msg = msg + "; " + invoiceResult.MessLog;
                }
            }
            return msg;
        }

        public string MIV_GetFilePDF(string GetInvoiceLink, string filename)
        {
            string msg = string.Empty;

            string m_user_name = SasO.UserInfo.Rows[0]["user_name"].ToString().Trim();
            using (SqlCommand sqlcmd = new SqlCommand(string.Format("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where status = '1' and user_name2 = '{0}'", m_user_name)))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV: Mã NSD (Tên đăng nhập) " + m_user_name;
                    return msg;
                }
                //Tài khoản kết nỗi BKAV
                string WsUrl = dt.Rows[0]["bkav_url"].ToString().Trim();
                string GUID = dt.Rows[0]["bkav_guid"].ToString().Trim();
                string TOKEN = dt.Rows[0]["bkav_token"].ToString().Trim();
                //Tạo Chuỗi hóa đơn XML or Json BKAV
                string hd = GetInvoiceLink;

                //Thực hiện gọi Api tạo hóa đơn
                Result result;
                msg = ApiClient.CallApiBkav(hd, 808, GUID, TOKEN, WsUrl, out result);
                if (msg.Length > 0)
                    return msg;
                else
                {
                    InvoiceDataFileBase64 invoiceDataFileBase64 = null;
                    msg = Convertor.StringToObject(false, Convert.ToString(result.Object), out invoiceDataFileBase64);
                    if (msg.Length > 0) return msg;

                    try
                    {
                        File.WriteAllBytes(filename, Convert.FromBase64String(invoiceDataFileBase64.PDF));
                    }
                    catch (Exception ex)
                    {
                        msg = "Error: " + ex.ToString();
                    }
                }
            }
            return msg;
        }
        #endregion
    }
}
