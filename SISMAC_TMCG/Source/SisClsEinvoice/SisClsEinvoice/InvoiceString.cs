using System;
using System.Data;
using SasLib;

namespace SisClsEinvoice
{
    public class InvoiceString
    {
        public static string GET_XML_MIV(SasObject SasO, DataSet ds)
        {
            DataRow rowph = ds.Tables[0].Rows[0];
            //Tạo Chuỗi hóa đơn XML MINVOICE
            string _DetailForm = string.Empty;
            foreach (DataRow row in ds.Tables[1].Rows)
            {
                _DetailForm += "<Detail>";
                _DetailForm += "<ProdName>" + (row["ma_ct"].ToString().Trim() == "HDA" ? ConvertKytu(row["ten_vt"].ToString().Trim()) : ConvertKytu(row["ten_vt"].ToString().Trim())) + "</ProdName>";
                _DetailForm += "<ProdCode>" + (row["ma_ct"].ToString().Trim() == "HDA" ? ConvertKytu(row["ma_vt"].ToString().Trim()) : "") + "</ProdCode>";
                _DetailForm += "<ProdUnit>" + (row["ma_ct"].ToString().Trim() == "HDA" ? ConvertKytu(row["dvt1"].ToString().Trim()) : ConvertKytu(row["dvt"].ToString().Trim())) + "</ProdUnit>";
                _DetailForm += "<ProdQuantity>" + Parsedouble(row["so_luong"], 0).ToString().Replace(".", "").Replace(',', '.') + "</ProdQuantity>";
                _DetailForm += "<ProdPrice>" + Parsedouble(row["gia2"], 0).ToString().Replace(".", "").Replace(',', '.') + "</ProdPrice>";
                _DetailForm += "<Amount>" + Parsedouble(row["tien2"], 0).ToString().Replace(".", "").Replace(',', '.') + "</Amount>";
                _DetailForm += "<DiscountRate>" + Parsedouble(row["tl_ck"], 0).ToString().Replace(".", "").Replace(',', '.') + "</DiscountRate>";
                _DetailForm += "<DiscountAmount>" + Parsedouble(row["ck"], 0).ToString().Replace(".", "").Replace(',', '.') + "</DiscountAmount>";
                _DetailForm += "<Promotion>0</Promotion>";
                _DetailForm += "<ProdVat>" + (row["ma_ct"].ToString().Trim() == "HDA" ? Parsedouble(rowph["thue_suat"], 0).ToString().Replace(".", "").Replace(',', '.') : Parsedouble(row["thue_suati"], 0).ToString().Replace(".", "").Replace(',', '.')) + "</ProdVat>";
                _DetailForm += "<ProdVatAmount>" + Parsedouble(row["thue"], 0).ToString().Replace(".", "").Replace(',', '.') + "</ProdVatAmount>";
                _DetailForm += "<TotalAmount>" + (Parsedouble(row["tien2"], 0) - Parsedouble(row["thue"], 0)).ToString().Replace(".", "").Replace(',', '.') + "</TotalAmount>";
                _DetailForm += "</Detail>";
            }

            string _MainForm = "<Invoices><Invoice><Master>";
            _MainForm += "<Key>" + ConvertKytu(rowph["stt_rec"].ToString().Trim()) + "</Key>";
            _MainForm += "<CusCode>" + ConvertKytu(rowph["ma_kh"].ToString().Trim()) + "</CusCode>";
            _MainForm += "<Buyer>" + ConvertKytu(rowph["ong_ba"].ToString().Trim()) + "</Buyer>";
            _MainForm += "<CusName>" + ConvertKytu(rowph["ten_kh"].ToString().Trim()) + "</CusName>";
            _MainForm += "<CusAddress>" + ConvertKytu(rowph["dia_chi"].ToString().Trim()) + "</CusAddress>";
            _MainForm += "<CusPhone>" + ConvertKytu(rowph["dien_thoai"].ToString().Trim()) + "</CusPhone>";
            _MainForm += "<CusTaxCode>" + ConvertKytu(rowph["ma_so_thue"].ToString().Trim()) + "</CusTaxCode>";
            //_MainForm += "<PaymentMethod>" + rowph["ht_tt"].ToString().Trim() + "</PaymentMethod>";
            _MainForm += "<PaymentMethod>TM/CK</PaymentMethod>";
            _MainForm += "<ArisingDate>" + ((DateTime)rowph["ngay_ct"]).ToString("yyyy-MM-dd") + "</ArisingDate>";
            _MainForm += "<EmailDeliver>" + ConvertKytu(rowph["e_mail"].ToString().Trim()) + "</EmailDeliver>";
            _MainForm += "<CusBankNo>" + ConvertKytu(rowph["tk_nh"].ToString().Trim()) + "</CusBankNo>";
            _MainForm += "<CusBankName>" + ConvertKytu(rowph["ten_nh"].ToString().Trim()) + "</CusBankName>";
            _MainForm += "<Currency>VND</Currency>";
            _MainForm += "<ExRate>1</ExRate>";
            _MainForm += "<DiscountAmount>" + Parsedouble(rowph["t_ck"],0).ToString().Replace(".", "").Replace(',', '.') + "</DiscountAmount>";
            _MainForm += "<Amount>" + Parsedouble(rowph["t_tien2"],0).ToString().Replace(".", "").Replace(',', '.') + "</Amount>";
            _MainForm += "<VatAmount>" + Parsedouble(rowph["t_thue"],0).ToString().Replace(".", "").Replace(',', '.') + "</VatAmount>";
            _MainForm += "<Total>" + Parsedouble(rowph["t_tt"],0).ToString().Replace(".", "").Replace(',', '.') + "</Total>";
            _MainForm += "</Master>";
            _MainForm += "<Details>" + _DetailForm + "</Details>";
            _MainForm += "</Invoice></Invoices>";

            return _MainForm;
        }

        private static string ConvertKytu(string str)
        {
            if (string.IsNullOrEmpty(str.Trim()))
                return "";
            return str.Replace("<", "&lt;").Replace(">", "&gt;").Replace("\"", "&apos;").Replace("'", "&quot;").Replace("&", "&amp;");
        }
        private static double Parsedouble(object obj, double defaultvalue)
        {
            double result = defaultvalue;
            double.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
        private static Decimal Parsedecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = defaultvalue;
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
      
    }
}
