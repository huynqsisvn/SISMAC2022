using Infragistics.Windows.Editors;
using SasControls;
using SasFormReport;
using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;

namespace CAKU42
{
    public partial class Arso1t2Loc : FormFilter
    {
        private bool bResult = false;
        private bool isvaluechanged = false;
        public Arso1t2Loc()
        {
            this.InitializeComponent();
        }

        public string AdvanceFilter
        {
            get
            {
                this.GridSearch._GenerateSQLString();
                return this.GridSearch.arrStrFilter[0];
            }
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            this.bResult = true;
            this.Hide();
        }

        private bool CheckValid()
        {
            if (string.IsNullOrEmpty(this.txtMa_Kh.Text.Trim().ToString()))
            {
                int num = (int)ExMessageBox.Show(2140, StartupBase.SasObj, "Chưa vào mã khách hàng!", "SIS MAC 9.0", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMa_Kh.IsFocus = true;
                return false;
            }
            if (string.IsNullOrEmpty(this.txtTk.Text.Trim().ToString()) || !this.txtTk.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(2100, StartupBase.SasObj, "Chưa vào tài khoản!", "SIS MAC 9.0", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtTk.IsFocus = true;
                return false;
            }
            Convert.ToDateTime(StartupBase.SasObj.GetSysvar("M_NGAY_KY1"));
            if (this.txtNgay_ct1.Value == null || this.txtNgay_ct1.Value != null && this.txtNgay_ct1.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(2105, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct1.Focus();
                return false;
            }
            if (!this.txtNgay_ct1.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(2110, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct1.Focus();
                this.txtNgay_ct1.SelectAll();
                return false;
            }
            if (this.txtNgay_ct2.Value == null || this.txtNgay_ct2.Value != null && this.txtNgay_ct2.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(2120, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
                return false;
            }
            if (!this.txtNgay_ct2.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(2125, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.SelectAll();
                this.txtNgay_ct2.Focus();
                return false;
            }
            if (Convert.ToDateTime(this.txtNgay_ct1.Value) > Convert.ToDateTime(this.txtNgay_ct2.Value))
            {
                int num = (int)ExMessageBox.Show(2135, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
                this.txtNgay_ct2.SelectAll();
                return false;
            }
            if (this.txtNgay_ms.IsValueValid)
                return true;
            int num1 = (int)ExMessageBox.Show(2150, StartupBase.SasObj, "Ngày mở sổ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.txtNgay_ms.Focus();
            return false;
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        private void FrmCAKU42Loc_Loaded(object sender, RoutedEventArgs e)
        {
            this.GridSearch.SasObj = this.BindingSasObj;
            this.GridSearch.filterID = "CAKU42";
            this.GridSearch.tableList = "v_Arso1t2";
            this.txtTk.Text = StartUp.Parameter;
            this.txtMa_Kh.SearchInit();
            this.txtTk.SearchInit();
            this.txtNgay_ms.dValue = this.txtNgay_ct1.dValue;
            if (StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper().Equals("V"))
            {
                if (this.txtMa_Kh.RowResult != null)
                    this.lblTenKh.Text = this.txtMa_Kh.RowResult["ten_kh"].ToString();
                if (this.txtTk.RowResult == null)
                    return;
                this.txtTen_tk.Text = this.txtTk.RowResult["ten_tk"].ToString();
            }
            else
            {
                if (this.txtMa_Kh.RowResult != null)
                    this.lblTenKh.Text = this.txtMa_Kh.RowResult["ten_kh2"].ToString();
                if (this.txtTk.RowResult != null)
                    this.txtTen_tk.Text = this.txtTk.RowResult["ten_tk2"].ToString();
            }
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            if (sender is XamComboEditor)
                return true;
            return base.IsEnterToPassObject(sender);
        }

        private void txtTk_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_tk.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_tk.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_tk"].ToString() : autoCompleteTextBox.RowResult["ten_tk2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        private void txtMaKhach_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMa_Kh.RowResult != null)
                this.lblTenKh.Text = StartupBase.M_LAN.Equals("V") ? this.txtMa_Kh.RowResult["ten_kh"].ToString() : this.txtMa_Kh.RowResult["ten_kh2"].ToString();
            else
                this.lblTenKh.Text = "";
        }

        private void txtngay_ct1_PreviewLostKeyboardFocus(
          object sender,
          KeyboardFocusChangedEventArgs e)
        {
            if (this.isvaluechanged)
                this.txtNgay_ms.dValue = this.txtNgay_ct1.dValue;
            this.isvaluechanged = false;
        }

        private void txtngay_ct1_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.isvaluechanged = true;
        }
    }
}
