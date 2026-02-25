using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
//using RestSharp;
using SasLib;
using SisClsEinvoice.MINVOICE;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
namespace SisClsEinvoice
{
    public class ApiClient
    {
        #region "MINVOICE"
        /// <summary>
        /// Hoa don dien tu MINVOICE
        /// </summary>       
        public static string MIV_TT78(SasObject SasO, DataSet ds, out string result, out string sGUID, out string smau_so, out string sky_hieu, out string sso_hd)
        {
            result = "";
            sGUID = "";
            smau_so = "";
            sky_hieu = "";
            sso_hd = "";
            string msg = string.Empty;
            using (SqlCommand sqlcmd = new SqlCommand(string.Format("select mst, userName, passWord, mauSo, kyHieu,url from user_minvoice where ma_kn = 'KN01'")))
            {
                DataTable dt = SasO.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    msg = "NO_ Kiểm tra lại khai báo tài khoản hóa đơn điện tử MINVOICE";
                }
                string mst = dt.Rows[0]["mst"].ToString().Trim();
                string userName = dt.Rows[0]["userName"].ToString().Trim();
                string passWord = dt.Rows[0]["passWord"].ToString().Trim();
                string mauSo = dt.Rows[0]["mauSo"].ToString().Trim();
                string kyHieu = dt.Rows[0]["kyHieu"].ToString().Trim();
                string url = dt.Rows[0]["url"].ToString().Trim();

                string xml = InvoiceString.GET_XML_MIV(SasO, ds);
                try
                {
                    MinvoiceWebService minvoiceWebService = new MinvoiceWebService();
                    minvoiceWebService.Url = @"https://webservice.minvoice.vn/MinvoiceWebService.asmx";
                    result = minvoiceWebService.CreateInvoice78(mst, userName, passWord, mauSo, kyHieu, xml);
                    if (result != null)
                    {
                        JObject json = JObject.Parse(result);
                        int i = 0;
                        foreach (var e in json)
                        {
                            i = i + 1;
                            string key = e.Key.ToString().Trim();
                            string value1 = e.Value.ToString().Trim();
                            if (key.Contains("OK_"))
                            {
                                smau_so = mauSo;
                                sky_hieu = kyHieu;
                                sso_hd = string.Format("{0}", ParseInt(value1.Substring(value1.LastIndexOf("_") + 1), 0));
                                sGUID = value1.Substring(mauSo.Trim().Length + kyHieu.Trim().Length + 2, 36).ToUpper();
                                break;
                            }
                            else if (key.Contains("ERROR"))
                            {
                                if (i == 1)
                                {
                                    msg = value1;
                                }
                                break;
                            }
                        }
                    }
                    else
                    {
                        msg = "NO_ Lỗi kết nối tới Webservice hoặc sai đầu vào xml";
                    }
                }
                catch (Exception ex)
                {
                    msg = "NO_ Lỗi kết nối tới Webservice: " + ex.Message;
                }
            }
            return msg;
        }
        #endregion

        #region "VNPT TT78"
        public static string VNPT_TT78_listInvFromNoToNo(string invFromNo, string invToNo, string invPattern, string invSerial, string USV, string PSV, string link, out string result)
        {
            result = "";
            string msg = string.Empty;
            try
            {
                SisClsEinvoice.VNPT_PortalService.PortalService ps = new SisClsEinvoice.VNPT_PortalService.PortalService();
                ps.Url = link;
                result = ps.listInvFromNoToNo(invFromNo, invToNo, invPattern, invSerial, USV, PSV);
            }
            catch (Exception ex)
            {
                msg = "Lỗi kết nối tới Webservice: " + ex.Message;
            }
            return msg;
        }
        public static string VNPT_TT78_downloadInvNoPay(string invToken, string USV, string PSV, string link, out string result)
        {
            result = "";
            string msg = string.Empty;
            try
            {
                SisClsEinvoice.VNPT_PortalService.PortalService ps = new SisClsEinvoice.VNPT_PortalService.PortalService();
                ps.Url = link;
                result = ps.downloadInvNoPay(invToken, USV, PSV);
            }
            catch (Exception ex)
            {
                msg = "Lỗi kết nối tới Webservice: " + ex.Message;
            }
            return msg;
        }
        public static string VNPT_TT78_ImportInvPattern(string xmlInvData, string Account, string ACpass, string USV, string PSV, string pattern, string serial, string link, out string result)
        {
            result = "";
            string msg = string.Empty;
            try
            {
                SisClsEinvoice.VNPT_Publishservice.PublishService ps = new SisClsEinvoice.VNPT_Publishservice.PublishService();
                ps.Url = link;
                result = ps.ImportInvByPattern(Account, ACpass, xmlInvData, USV, PSV, pattern, serial, 0);
            }
            catch (Exception ex)
            {
                msg = "Lỗi kết nối tới Webservice: " + ex.Message;
            }
            return msg;
        }

        #endregion
        public static int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
    }
}