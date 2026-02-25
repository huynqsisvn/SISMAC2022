using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Data;

namespace SasCusEinvoice.MINVOICE
{
    public class MIVinfor
    {
        public static string GetOneInvoiceDataWS(DataSet ds,string ma_ct, string IVid, out string IVcontent)
        {
            try
            {                
                string _DetailForm = "";
                DataRow row = ds.Tables[0].Select("stt_rec='" + IVid.Trim() + "'")[0];

                foreach (DataRow row1 in ds.Tables[1].Select("stt_rec='" + IVid.Trim() + "'"))
                {
                    decimal tien2 = 0, thue = 0;
                    Decimal.TryParse(row1["tien2"].ToString(), out tien2);
                    Decimal.TryParse(row1["thue"].ToString(), out thue);
                    _DetailForm = _DetailForm + "<Detail>" +
                    "<ProdName>" + (ma_ct == "HDA" ? row1["ten_vt"].ToString().Trim() : row1["dien_giaii"].ToString().Trim()) + "</ProdName>" +
                    "<ProdCode>" + (ma_ct == "HDA" ? row1["ma_vt"].ToString().Trim() : "") + "</ProdCode>" +
                    "<ProdUnit>" + (ma_ct == "HDA" ? row1["dvt"].ToString().Trim() : "") + "</ProdUnit>" +
                    "<ProdQuantity>" + (ma_ct == "HDA" ? row1["so_luong"].ToString().Trim().Replace(',', '.') : "0") + "</ProdQuantity>" +
                    "<ProdPrice>" + (ma_ct == "HDA" ? row1["gia2"].ToString().Trim().Replace(',', '.') : "0") + "</ProdPrice>" +
                    "<Amount>" + (ma_ct == "HDA" ? tien2.ToString().Trim().Replace(',', '.') : "0") + "</Amount>" +
                    "<ProdVat>" + row["thue_suat"].ToString().Trim() + "</ProdVat>" +
                    "<ProdVatAmount>" + thue.ToString().Trim().Replace(',', '.') + "</ProdVatAmount>" +
                    "<TotalAmount>" + (tien2 - thue).ToString().Trim().Replace(',', '.') + "</TotalAmount>" +
                    "</Detail>";
                }
                string _MainForm = "";
                DateTime ngayct;
                DateTime.TryParse(row["ngay_ct"].ToString(), out ngayct);
                string _Ngay_ct = ngayct.ToString("yyyy-MM-dd");

                _MainForm = "<Key>" + IVid.Trim() + "</Key>" +
                "<CusCode>" + row["ma_kh"].ToString().Trim() + " </CusCode>" +
                "<Buyer>" + row["ong_ba"].ToString().Trim() + " </Buyer>" +
                "<CusName>" + row["ten_kh"].ToString().Trim() + " </CusName>" +
                "<CusAddress>" + row["dia_chi"].ToString().Trim() + " </CusAddress>" +
                "<CusPhone>" + row["dien_thoai"].ToString().Trim() + " </CusPhone>" +
                "<CusTaxCode>" + row["ma_so_thue"].ToString().Trim() + " </CusTaxCode>" +
                "<PaymentMethod>" + row["ht_tt"].ToString().Trim() + " </PaymentMethod>" +
                "<ArisingDate>" + _Ngay_ct + "</ArisingDate>" + 
                "<EmailDeliver>" + row["e_mail"].ToString().Trim() + " </EmailDeliver>" + 
                "<CusBankNo>" + row["tknh"].ToString().Trim() + " </CusBankNo>" +
                "<CusBankName>" + row["tennh"].ToString().Trim() + " </CusBankName>" +
                "<Amount>" + row["t_tien2"].ToString().Trim().Replace(',', '.') + "</Amount>" +
                "<VatAmount>" + row["t_thue"].ToString().Trim().Replace(',', '.') + "</VatAmount>" +
                "<Total>" + row["t_tt"].ToString().Trim().Replace(',', '.') + "</Total>";

                IVcontent = "<Invoices><Invoice><Master>" + _MainForm + "</Master><Details>" + _DetailForm + "</Details></Invoice></Invoices>";

            }
            catch(Exception ex)
            {
                IVcontent = "";
                return "FAIL:" + ex.Message.Trim();
            }
            return "";
        }
    }
}
