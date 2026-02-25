using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;

namespace SmGethdBKAV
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
            this.FindResource("TabGroupBoxStyle");
            SysFunc.LoadIcon((Window)this);
            this.txtmau_so.Focus();
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            StartUp.mau_so = this.txtmau_so.Text.Trim();
            StartUp.ky_hieu = this.txtky_hieu.Text.Trim();
            StartUp.so_ct1 = Convert.ToInt32(this.txtSoCtBatDau.Text.Trim());
            StartUp.so_ct2 = Convert.ToInt32(this.txtSoCtKetThuc.Text.Trim());
            this.Hide();
            StartUp.QueryData(StartUp.mau_so, StartUp.ky_hieu, StartUp.so_ct1, StartUp.so_ct2);
        }

        private bool CheckValid()
        {
            bool flag = true;
            if (flag && string.IsNullOrEmpty(this.txtmau_so.Text))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Mẫu số hóa đơn không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtmau_so.Focus();
            }
            if (flag && string.IsNullOrEmpty(this.txtky_hieu.Text))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Ký hiệu hóa đơn không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtky_hieu.Focus();
            }
            if (flag && (Convert.ToInt32(this.txtSoCtKetThuc.Text.Trim()) < Convert.ToInt32(this.txtSoCtBatDau.Text.Trim())))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Đến số hóa đơn không được nhỏ hơn từ số hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtSoCtBatDau.Focus();
            }
            return flag;
        }

        private void TransactionFrm_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals(Key.Escape))
                return;
            this.Close();
        }

        private void TransactionFrm_Closed(object sender, EventArgs e)
        {
            if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                return;
            Application.Current.Shutdown();
        }

        private void Txt_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }
    }
}
