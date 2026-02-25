using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;

namespace Inctpng
{
    public partial class FrmInctpngHdm : Form
    {
        public bool isOk = false;
        public FrmView frm;
        public DataSet dsHdm;

        public FrmInctpngHdm()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.Title = SysFunc.Cat_Dau("Chọn đơn hàng mua");
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtMa_kh.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"].ToString();
            this.txtNgay_ct_old.Focus();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.txtNgay_ct_old.IsValueValid)
            {
                int num1 = (int)ExMessageBox.Show(741, StartupBase.SasObj, "Ngày bắt đầu không hợp lệ!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else if (!this.txtNgay_ct_new.IsValueValid)
            {
                int num2 = (int)ExMessageBox.Show(742, StartupBase.SasObj, "Ngày kết thúc không hợp lệ!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                this.frm = new FrmView(this.GetFilter());
                this.frm.ShowDialog();
                this.isOk = this.frm.isOk;
                this.dsHdm = this.frm.dsHdm;
                this.Stt_rec = this.frm.Stt_rec;
                this.Close();
            }
        }

        public string Stt_rec { get; set; }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isOk = false;
            this.Close();
        }

        private void Form_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.isOk = false;
            this.Close();
        }

        private void txtMa_kh_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.tblTen_kh.Text = "";
            if (this.txtMa_kh.RowResult == null)
                return;
            this.tblTen_kh.Text = !StartUpTrans.M_LAN.ToUpper().Equals("V") ? this.txtMa_kh.RowResult["ten_kh2"].ToString() : this.txtMa_kh.RowResult["ten_kh"].ToString();
        }

        private string GetFilter()
        {
            string str = "1=1";
            if (this.txtNgay_ct_old.dValue != new DateTime())
                str = str + " AND ngay_ct <= '" + string.Format("{0:yyyyMMdd}", (object)this.txtNgay_ct_old.dValue) + "'";
            if (this.txtNgay_ct_new.dValue != new DateTime())
                str = str + " AND ngay_ct >= '" + string.Format("{0:yyyyMMdd}", (object)this.txtNgay_ct_new.dValue) + "'";
            if (!string.IsNullOrEmpty(this.txtMa_kh.Text.Trim()))
                str = str + " AND ma_kh LIKE '%" + this.txtMa_kh.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtma_hdm.Text.Trim()))
                str = str + " AND ma_hdm LIKE '%" + this.txtma_hdm.Text + "%'";
            return str + " AND status = 2";
        }

    }
}
