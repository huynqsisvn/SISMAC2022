using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasLib;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;

namespace POImexInv
{
    public partial class FrmTaoHDA : Form
    {
        public bool isOk = false;
        public string filterma_qs = "";

        public DataRowView[] Rows { get; set; }

        public FrmTaoHDA()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;

        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtMa_qs.IsFocus= true;
            this.txtma_kho_pna_LostFocus(null, null);
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(this.txtMa_qs.Text.Trim()) || !this.txtMa_qs.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(697, StartupBase.SasObj, "Chưa vào mã quyển sổ", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMa_qs.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtMa_qs_pc.Text.Trim()) || !this.txtMa_qs_pc.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(696, StartupBase.SasObj, "Chưa vào mã quyển sổ phiếu thu", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMa_qs_pc.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtTk_no.Text.Trim()) || !this.txtTk_no.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(710, StartupBase.SasObj, "Chưa vào tk nợ", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtTk_no.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtTk_co.Text.Trim()) || !this.txtTk_co.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(720, StartupBase.SasObj, "Chưa vào tk có", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtTk_co.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtso_ct1.Text.Trim()))
            {
                int num = (int)ExMessageBox.Show(730, StartupBase.SasObj, "Chưa vào số chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtso_ct1.Focus();
            }
            else
            {
                this.isOk = true;
                this.Close();
            }
        }
        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isOk = false;
            this.Close();
        }


        public string GetNewSoct(string ma_qs)
        {
            string str1;
            DataTable table = this.BindingSasObj.ExcuteReader(new SqlCommand(Convert.ToInt16(this.BindingSasObj.GetOption("M_AUTO_SOCT").ToString()) == (short)1 ? "SELECT transform, so_ct + 1 as so_ct FROM dmqs WHERE ma_qs = '" + ma_qs.Trim() + "'" : (str1 = "EXEC  [GetNewSoct] '" + ma_qs.Trim() + "'"))).Tables[0];
            if (table.Rows.Count > 0)
            {
                DataRow row = table.Rows[0];
                if (row[1] != null && row[1] != DBNull.Value)
                {
                    string str2 = row[1].ToString();
                    return string.Format(row[0].ToString(), (object)Convert.ToDouble(str2));
                }
            }
            return "";
        }
        private void txtTk_no_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if(this.txtTk_no.RowResult != null)
            {
                this.tblTen_tk_no.Text = StartUp.M_LAN.Equals("V") ? this.txtTk_no.RowResult["ten_tk"].ToString().Trim() : this.txtTk_no.RowResult["ten_tk2"].ToString().Trim();
            }
            else
            {
                this.tblTen_tk_no.Text = "";
            }
        }
        private void txtTk_co_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtTk_co.RowResult != null)
            {
                this.tblTen_tk_co.Text = StartUp.M_LAN.Equals("V") ? this.txtTk_co.RowResult["ten_tk"].ToString().Trim() : this.txtTk_co.RowResult["ten_tk2"].ToString().Trim();
            }
            else
            {
                this.tblTen_tk_co.Text = "";
            }
        }
        private void txtma_kho_pna_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_kho_pna.RowResult != null)
                this.lblten_kho_pna.Text = StartupBase.M_LAN == "V" ? this.txtma_kho_pna.RowResult["ten_kho"].ToString() : this.txtma_kho_pna.RowResult["ten_kho2"].ToString();
            else
                this.lblten_kho_pna.Text = "";
        }
    }
}
