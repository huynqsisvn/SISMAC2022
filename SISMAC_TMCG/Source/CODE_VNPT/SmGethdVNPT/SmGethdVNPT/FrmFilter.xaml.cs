using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;

namespace SmGethdVNPT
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
            SysFunc.LoadIcon((Window)this);
            this.txtMa_kn.IsFocus = true;
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            if(this.txtMa_kn.RowResult != null)
            {

                StartUp.m_ma_kn = this.txtMa_kn.Text.Trim();
                StartUp.m_account = this.txtMa_kn.RowResult["account"].ToString().Trim();
                StartUp.m_acpass = this.txtMa_kn.RowResult["acpass"].ToString().Trim();
                StartUp.m_user = this.txtMa_kn.RowResult["usersv"].ToString().Trim();
                StartUp.m_pass = this.txtMa_kn.RowResult["passsv"].ToString().Trim();
                StartUp.m_pattern = this.txtMa_kn.RowResult["pattern"].ToString().Trim();
                StartUp.m_serial = this.txtMa_kn.RowResult["serial"].ToString().Trim();
                StartUp.m_url_publish = this.txtMa_kn.RowResult["url_publish"].ToString().Trim();
                StartUp.m_url_portal = this.txtMa_kn.RowResult["url_portal"].ToString().Trim();

                StartUp.m_so_ct1 = Convert.ToInt32(this.txtSoCtBatDau.Text.Trim());
                StartUp.m_so_ct2 = Convert.ToInt32(this.txtSoCtKetThuc.Text.Trim());
                this.Hide();
                StartUp.QueryData(StartUp.m_ma_kn, StartUp.m_account, StartUp.m_acpass, StartUp.m_user, StartUp.m_pass, StartUp.m_pattern, StartUp.m_serial, StartUp.m_url_publish, StartUp.m_url_portal, StartUp.m_so_ct1, StartUp.m_so_ct2);
            }    
            
        }

        private bool CheckValid()
        {
            bool flag = true;
            if (flag && string.IsNullOrEmpty(this.txtMa_kn.Text))
            {
                int num = (int)ExMessageBox.Show(100, StartupBase.SasObj, "Mã kết nối không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtMa_kn.IsFocus = true;
            }
            if (flag && string.IsNullOrEmpty(this.txtmau_so.Text))
            {
                int num = (int)ExMessageBox.Show(200, StartupBase.SasObj, "Mẫu số hóa đơn không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtmau_so.Focus();
            }
            if (flag && string.IsNullOrEmpty(this.txtky_hieu.Text))
            {
                int num = (int)ExMessageBox.Show(300, StartupBase.SasObj, "Ký hiệu hóa đơn không được trống!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtky_hieu.Focus();
            }
            if (flag && (Convert.ToInt32(this.txtSoCtKetThuc.Text.Trim()) < Convert.ToInt32(this.txtSoCtBatDau.Text.Trim())))
            {
                int num = (int)ExMessageBox.Show(400, StartupBase.SasObj, "Đến số hóa đơn không được nhỏ hơn từ số hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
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

        private void txtMa_kn_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if(this.txtMa_kn.RowResult != null)
            {
                this.txtTen_kn.Text = StartupBase.M_LAN == "V" ? this.txtMa_kn.RowResult["ten_kn"].ToString().Trim() : this.txtMa_kn.RowResult["ten_kn2"].ToString().Trim();
                this.txtky_hieu.Text = this.txtMa_kn.RowResult["serial"].ToString().Trim();
                this.txtmau_so.Text = this.txtMa_kn.RowResult["pattern"].ToString().Trim();
                int so_ct_hddt_max = 0;
                try
                {
                    string where = string.Format("SELECT max(RIGHT('00000000' + LTRIM(RTRIM(so_ct_hddt)),8)) as so_ct_hddt FROM bkhdvnpt WHERE ma_kn = '{0}' AND so_seri_hddt = '{1}'", this.txtMa_kn.Text.ToString().Trim(), this.txtky_hieu.Text.Trim());
                    so_ct_hddt_max = Convert.ToInt32(StartupBase.SasObj.ExcuteScalar(new System.Data.SqlClient.SqlCommand(where)).ToString());
                }
                catch(Exception ex)
                {
                    SasErrorLib.ErrorLog.CatchMessage(ex);
                }
                this.txtSo_ct_hddt.Text = "Hiện tại đã lấy đến số hóa đơn: " + so_ct_hddt_max.ToString().Trim();
                this.txtSoCtBatDau.Value = so_ct_hddt_max+1;
                this.txtSoCtKetThuc.Value = so_ct_hddt_max + 30;
            }
            else
            {
                this.txtTen_kn.Text = "";
                this.txtSo_ct_hddt.Text = "";
            }
        }
    }
}
