using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Windows;
using System.Windows.Input;

namespace SmDCHDVNPT
{
    public partial class FrmFilter : FormFilter
    {
        public FrmFilter()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void TransactionFrm_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtSoCtBatDau.Value = 0;
            this.txtSoCtKetThuc.Value = 0;
            this.txtMa_kn.IsFocus = true;
            SysFunc.LoadIcon((Window)this);
          }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            this.Hide();
            StartUp.CallGridVouchers(true, txtMa_kn.Text.Trim(), txtmau_so.Text, txtky_hieu.Text,TxtStartDateTime.dValue, TxtEndDateTime.dValue,Convert.ToInt32(txtSoCtBatDau.Value.ToString()), Convert.ToInt32(txtSoCtKetThuc.Value.ToString()));
        }

        private bool CheckValid()
        {
            bool flag = true;
            if (flag && (this.TxtStartDateTime.Value == null || this.TxtStartDateTime.Value.ToString() == ""))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
            }
            if (flag && !this.TxtStartDateTime.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(55, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
                this.TxtStartDateTime.SelectAll();
            }
            if (flag && (this.TxtEndDateTime.Value == null || this.TxtEndDateTime.Value.ToString() == ""))
            {
                int num = (int)ExMessageBox.Show(65, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtEndDateTime.Focus();
            }
            if (flag && !this.TxtEndDateTime.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(70, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtEndDateTime.Focus();
                this.TxtEndDateTime.SelectAll();
            }
            if (flag && (DateTime)this.TxtStartDateTime.Value > (DateTime)this.TxtEndDateTime.Value)
            {
                int num = (int)ExMessageBox.Show(75, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
                this.TxtStartDateTime.SelectAll();
            }
            if (flag && (Convert.ToInt32(this.txtSoCtBatDau.Value) > Convert.ToInt32(this.txtSoCtKetThuc.Value)))
            {
                int num = (int)ExMessageBox.Show(80, StartupBase.SasObj, "Chứng từ từ số đến số không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtSoCtBatDau.Focus();
                this.txtSoCtBatDau.SelectAll();
            }
            return flag;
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


        private void TransactionFrm_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            this.Close();
        }

        private void TransactionFrm_Closed(object sender, EventArgs e)
        {
            Application.Current.Shutdown();
        }
        private void Txt_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }

        private void txtMa_kn_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMa_kn.RowResult != null)
            {
                this.txtTen_kn.Text = StartupBase.M_LAN == "V" ? this.txtMa_kn.RowResult["ten_kn"].ToString().Trim() : this.txtMa_kn.RowResult["ten_kn2"].ToString().Trim();
                this.txtky_hieu.Text = this.txtMa_kn.RowResult["serial"].ToString().Trim();
                this.txtmau_so.Text = this.txtMa_kn.RowResult["pattern"].ToString().Trim();
                StartUp.m_ma_qs_pt = this.txtMa_kn.RowResult["ma_qs_pt"].ToString().Trim();
                StartUp.m_ma_qs_hd = this.txtMa_kn.RowResult["ma_qs"].ToString().Trim();
            }
            else
            {
                this.txtTen_kn.Text = "";
            }
        }
    }
}
