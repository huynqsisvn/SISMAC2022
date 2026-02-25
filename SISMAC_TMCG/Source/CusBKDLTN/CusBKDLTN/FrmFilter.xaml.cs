using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Windows;
using System.Windows.Input;

namespace CusBKDLTN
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
            this.TxtStartDateTime.Value = DateTime.Now.Date;
            this.TxtEndDateTime.Value = DateTime.Now.Date;
            this.txtphan_loai.Focus();
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;

            StartUp.ngay1 = (DateTime)this.TxtStartDateTime.Value;
            StartUp.ngay2 = (DateTime)this.TxtEndDateTime.Value;
            StartUp.so1 = this.txtSoCtBatDau.Text.Trim();
            StartUp.so2 = this.txtSoCtKetThuc.Text.Trim();
            StartUp.ma_kh = this.txtma_kh.Text.Trim();
            StartUp.phan_loai = this.txtphan_loai.Text.Trim();

            this.Hide();
            StartUp.QueryData(true, StartUp.ngay1, StartUp.ngay2, StartUp.so1, StartUp.so2, StartUp.ma_kh, StartUp.phan_loai);
        }

        private bool CheckValid()
        {
            bool flag = true;
            //if (flag && string.IsNullOrEmpty(this.txtphan_loai.Text))
            //{
            //    int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Mẫu số không được phép trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    flag = false;
            //    this.txtphan_loai.Focus();
            //}
            //if (flag && string.IsNullOrEmpty(this.txtma_kh.Text))
            //{
            //    int num = (int)ExMessageBox.Show(60, StartupBase.SasObj, "Ký hiệu không được phép trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    flag = false;
            //    this.txtma_kh.Focus();
            //}
            return flag;
        }

        public string GetFilter()
        {
            int databaseFieldLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
            string str = " and 1=1 ";
            return str;
        }

        public string ConvertDataToSql(object value, Type ValueType)
        {
            string str;
            switch (ValueType.ToString())
            {
                case "System.String":
                    str = string.Format("'{0}'", (value as string).Replace("'", "'"));
                    break;
                case "System.DateTime":
                    str = string.Format("'{0}'", ((DateTime)value).ToString("yyyyMMdd"));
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

        private void txtMa_kh_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lblten_kh.Text = this.txtma_kh.RowResult != null ? this.txtma_kh.RowResult["ten_kh"].ToString().Trim() : "";
        }
    }
}
