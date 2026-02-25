using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;

namespace CusGETHD_TC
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
            this.txtngay1.Focus();
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            StartUp.ngay1 = this.txtngay1.dValue;
            StartUp.ngay2 = this.txtngay2.dValue;
            //Check ngày khóa sổ
            SqlCommand sqlcmd = new SqlCommand();
            sqlcmd.CommandText = "Select ngay_ks from dmstt where ngay_ks > @ngay1 and ngay_ks <= @ngay2";
            sqlcmd.Parameters.Add("@ngay1", SqlDbType.VarChar).Value = string.Format("{0:yyyyMMdd}", (DateTime)StartUp.ngay1);
            sqlcmd.Parameters.Add("@ngay2", SqlDbType.VarChar).Value = string.Format("{0:yyyyMMdd}", (DateTime)StartUp.ngay2);
            DataSet ds = StartupBase.SasObj.ExcuteReader(sqlcmd);

            if (ds.Tables[0].Rows.Count > 0)
            {
                int num = (int)ExMessageBox.Show(80, StartupBase.SasObj, "Ngày lấy dữ liệu nằm trong ngày khóa sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            StartUp.type = this.txttype.Value.ToString().Trim();
            this.Hide();
            StartUp.QueryData(StartUp.ngay1, StartUp.ngay2, StartUp.type);
        }

        private bool CheckValid()
        {
            bool flag = true;
            if (flag && string.IsNullOrEmpty(this.txtngay1.Text))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Từ ngày không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtngay1.Focus();
            }
            if (flag && string.IsNullOrEmpty(this.txtngay2.Text))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Đến ngày không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtngay2.Focus();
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

        private void txttype_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!(this.txttype.Text == ""))
                return;
            this.txttype.Text = "1";
        }

    }
}
