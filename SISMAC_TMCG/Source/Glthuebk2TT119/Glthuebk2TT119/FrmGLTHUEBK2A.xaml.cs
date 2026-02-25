using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace Glthuebk2TT119
{
    public partial class FrmGLTHUEBK2A : FormFilter
    {
        public FrmGLTHUEBK2A()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            SysFunc.LoadIcon((Window)this);
        }

        private void formFilter_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtYear2_LostFocus((object)null, (RoutedEventArgs)null);
            this.txtYear2.Focus();
            this.GridSearch.SasObj = StartupBase.SasObj;
            this.GridSearch.tableList = StartUp.tableList;
            this.txtTaiKhoan.SearchInit();
            if (this.txtTaiKhoan.RowResult == null)
                return;
            this.txtTen_tk.Text = StartupBase.M_LAN == "V" ? this.txtTaiKhoan.RowResult["ten_tk"].ToString() : this.txtTaiKhoan.RowResult["ten_tk2"].ToString();
        }

        public bool validateInput()
        {
            if (string.IsNullOrEmpty(this.txtTuNgay.Value.ToString()))
            {
                int num = (int)ExMessageBox.Show(2585, StartupBase.SasObj, "Chưa vào từ ngày!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtDenNgay.Focus();
                return false;
            }
            if (!this.txtTuNgay.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(2590, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtTuNgay.Focus();
                return false;
            }
            if (string.IsNullOrEmpty(this.txtDenNgay.Value.ToString()))
            {
                int num = (int)ExMessageBox.Show(2595, StartupBase.SasObj, "Chưa vào đến ngày!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtDenNgay.Focus();
                return false;
            }
            if (!this.txtDenNgay.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(2600, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtDenNgay.Focus();
                return false;
            }
            if (this.txtTuNgay.Value.ToString() != "" && this.txtDenNgay.Value.ToString() != "" && (DateTime)this.txtTuNgay.Value > (DateTime)this.txtDenNgay.Value)
            {
                int num = (int)ExMessageBox.Show(2610, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtTuNgay.Focus();
                return false;
            }
            if (!(this.txtMaDVCS.Text != "") || this.txtMaDVCS.CheckLostFocus())
                return true;
            int num1 = (int)ExMessageBox.Show(5610, StartupBase.SasObj, "Mã ĐVCS không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.txtMaDVCS.Focus();
            return false;
        }

        public string GetCondition()
        {
            string str1 = " and 1=1 ";
            if (!string.IsNullOrEmpty(this.txtMaDVCS.Text))
                str1 = str1 + " and ma_dvcs like '" + this.txtMaDVCS.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtTaiKhoan.Text))
                str1 = str1 + " and tk_thue_co like '" + this.txtTaiKhoan.Text + "%'";
            this.GridSearch._GenerateSQLString();
            if (this.GridSearch.arrStrFilter != null && !string.IsNullOrEmpty(this.GridSearch.arrStrFilter[0]))
                str1 = str1 + " and " + this.GridSearch.arrStrFilter[0];
            if (this.txtma_thue.Text.Trim() == "")
                return str1;
            string str2 = this.txtma_thue.Text.Trim().Replace(",", "','").Replace(" ", "");
            return str1 + " and ma_thue in ('" + str2 + "')";
        }

        public string ConvertDataToSql(object value, Type ValueType)
        {
            string str;
            switch (ValueType.ToString())
            {
                case "System.String":
                    str = string.Format("'{0}'", (object)(value as string).Replace("'", "'"));
                    break;
                case "System.DateTime":
                    str = string.Format("'{0}'", (object)((DateTime)value).ToString("yyyyMMdd"));
                    break;
                default:
                    str = string.Format("'{0}'", value);
                    break;
            }
            return str;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            try
            {
                if (!this.validateInput())
                    return;
                string condition = this.GetCondition();
                StartUp.dtInfo.Rows[0]["StartDate"] = (object)new DateTime((int)this.txtYear2.nValue, (int)this.txtPeriod1.nValue, 1);
                DataRow row = StartUp.dtInfo.Rows[0];
                DateTime dateTime = new DateTime((int)this.txtYear2.nValue, (int)this.txtPeriod2.nValue, 1);
                dateTime = dateTime.AddMonths(1);
                row["EndDate"] = dateTime.AddDays(-1.0);
                StartUp.dtInfo.Rows[0]["M_MA_THUE"] = (object)StartupBase.SasObj.GetOption("M_MA_THUE").ToString();
                StartUp.dtInfo.Rows[0]["M_MA_NT0"] = (object)StartUp.M_ma_nt0;
                this.Hide();
                StartUp.CallGridGLTHUEBK2A(true, this.txtTuNgay.Value, this.txtDenNgay.Value, int.Parse(this.cbNhom_ct.Value.ToString()), condition, (int)Convert.ToInt16(this.cbmau_bc.Value));
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void txtma_thue_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.F11)
                return;
            FrmMATCTHUE frmMatcthue = new FrmMATCTHUE(this.txtma_thue.Text.Trim().ToString());
            frmMatcthue.ShowDialog();
            if (frmMatcthue.isOk)
                this.txtma_thue.Text = frmMatcthue.strMatc;
        }

        private void txtTaikhoan_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtTaiKhoan.RowResult == null)
                return;
            this.txtTen_tk.Text = StartupBase.M_LAN == "V" ? this.txtTaiKhoan.RowResult["ten_tk"].ToString() : this.txtTaiKhoan.RowResult["ten_tk2"].ToString();
        }

        private void txtPeriod1_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtPeriod1.Value == null || this.txtPeriod1.Value == DBNull.Value || (this.txtPeriod1.Value.ToString() == "0" || Convert.ToInt16(this.txtPeriod1.Value) < (short)1) || Convert.ToInt16(this.txtPeriod1.Value) > (short)12)
                this.txtPeriod1.Text = DateTime.Now.Month.ToString();
            this.txtTuNgay.Value = (object)new DateTime((int)this.txtYear2.nValue, (int)this.txtPeriod1.nValue, 1);
        }

        private void txtPeriod2_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtPeriod2.Value == null || this.txtPeriod2.Value == DBNull.Value || (this.txtPeriod2.Value.ToString() == "0" || Convert.ToInt16(this.txtPeriod2.Value) < (short)1) || Convert.ToInt16(this.txtPeriod2.Value) > (short)12)
                this.txtPeriod2.Text = DateTime.Now.Month.ToString();
            DateTextBox txtDenNgay = this.txtDenNgay;
            DateTime dateTime = new DateTime((int)this.txtYear2.nValue, (int)this.txtPeriod2.nValue, 1);
            dateTime = dateTime.AddMonths(1);
            txtDenNgay.Value = dateTime.AddDays(-1.0);
        }

        private void txtYear2_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtYear2.Value == null || this.txtYear2.Value == DBNull.Value || (this.txtYear2.Value.ToString() == "0" || Convert.ToInt32(this.txtYear2.Value) < 1900) || Convert.ToInt32(this.txtYear2.Value) > 2078)
                this.txtYear2.Text = DateTime.Now.Year.ToString();
            this.txtPeriod1_LostFocus((object)null, (RoutedEventArgs)null);
            this.txtPeriod2_LostFocus((object)null, (RoutedEventArgs)null);
        }

        private void txt_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }
    }
}
