using SasControls;
using SasDefine;
using SasFormReport;
using System;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;

namespace TKTCNKD
{
    public partial class Gltctm15F : FormFilter
    {
        private bool bResult = false;
        private string OldCode = "";
        internal Gltctm15F.ValidateCode CodeIsExisted;

        public Gltctm15F()
        {
            this.InitializeComponent();
        }

        public ActionTask Mode { get; set; }

        public string Kind { get; set; }

        private void FrmGltctm15F_Loaded(object sender, RoutedEventArgs e)
        {
            DataRow row = (this.DataContext as DataTable).Rows[0];
            this.OldCode = row["ma_so"].ToString();
            Debug.WriteLine(row["dau"], "Dấu");
            Decimal num = new Decimal(1);
            if (!(row["dau"] is DBNull) && row["dau"] != null)
                num = (Decimal)row["dau"];
            if (num > new Decimal(0))
                this.txtThuChi.Text = "1";
            else
                this.txtThuChi.Text = "0";
            if (this.txtThuChi.Text.Trim().Length == 0)
                this.txtThuChi.Text = this.txtThuChi.InputMask.Substring(0, 1);
            if (this.txtIn_ck.Text.Trim().Length == 0)
                this.txtIn_ck.Text = this.txtIn_ck.InputMask.Substring(0, 1);
            if (this.txtBold.Text.Trim().Length == 0)
                this.txtBold.Text = this.txtBold.InputMask.Substring(0, 1);
            this.txtKind_TextChanged((object)null, (TextChangedEventArgs)null);
            this.txtStt.Focus();
        }

        public DataTable ReportDataTemplate { get; set; }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if ((this.Mode == ActionTask.Add || this.Mode == ActionTask.Edit && this.OldCode != this.txtMa_so.Text) && this.CodeIsExisted != null && this.CodeIsExisted(this.txtMa_so.Text))
                return;
            if (this.txtKind.Text == "0")
            {
                this.txtTk_no.Text = "";
                this.txtTk_co.Text = "";
            }
            else
                this.txtCach_tinh.Text = "";
            if (this.txtStt.Value is DBNull || this.txtStt.Value == null || this.txtStt.Value.ToString() == "0")
            {
                int num = (int)ExMessageBox.Show(2345, StartupBase.SasObj, "Chưa nhập số thư tự!", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtStt.Focus();
            }
            else if (this.txtKind.Text == "0" && this.txtCach_tinh.Text.Trim() == "")
            {
                int num = (int)ExMessageBox.Show(2350, StartupBase.SasObj, "Chưa khai báo công thức!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtCach_tinh.Focus();
            }
            else
            {
                (this.DataContext as DataTable).Rows[0]["dau"] = !(this.txtThuChi.Text.Trim() == "1") ? (object)-1 : (object)1;
                this.bResult = true;
                this.Close();
            }
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return sender is CustomTextBox || base.IsEnterToPassObject(sender);
        }

        private void txtKind_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtKind.Text != "1")
                this.txtTk_no.Focus();
            else
                this.txtCach_tinh.Focus();
        }

        private void txtKind_TextChanged(object sender, TextChangedEventArgs e)
        {
            if (this.txtThuChi.Text.Trim().Length == 0)
                this.txtThuChi.Text = "0";
            this.txtTk_no.IsEnabled = this.txtKind.Text != "0";
            this.txtTk_co.IsEnabled = this.txtKind.Text != "0";
            this.txtThuChi.IsEnabled = this.txtKind.Text != "0";
            this.txtKhong_am.IsEnabled = this.txtKind.Text == "2";
            this.txtLoai_cn.IsEnabled = this.txtKind.Text == "2";
            this.txtLoai_sd.IsEnabled = this.txtKind.Text == "2";
            this.txtCach_tinh.IsEnabled = this.txtKind.Text == "0";
        }

        internal delegate bool ValidateCode(string ma_so);
    }
}
