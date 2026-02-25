using Infragistics.Windows.Editors;
using SasControls;
using SisSvg.Com;
using SisTCT;
using SasLib;
using System;
using System.CodeDom.Compiler;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using SasFormBrowes;

namespace POImexInv
{
    public partial class FrmLogin : Form
    {
        private string filename = string.Empty;
        private CaptchaInfo capt = new CaptchaInfo();
        private DataTable tblNsd = (DataTable)null;

        public FrmLogin()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon(this);
        }

        protected override void OnClosing(CancelEventArgs e)
        {
            try
            {
                if (!string.IsNullOrEmpty(this.filename) && File.Exists(this.filename))
                    File.Delete(this.filename);
            }
            catch
            {
            }
            base.OnClosing(e);
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.LoadCaptcha();
            this.LoadNsd();
            this.txtMst.Focus();
        }

        private void LoadNsd()
        {
            DataTable table = StartupBase.SasObj.ExcuteReader(new SqlCommand("EXEC POImexInv_GetTkHddv")).Tables[0];
            this.txtUser.ItemsSource = (IEnumerable)table.DefaultView;
            this.txtUser.DisplayMemberPath = "ten_nsd";
            this.txtUser.ValuePath = "ten_nsd";
            if (table.Rows.Count == 0)
                return;
            this.txtUser.SelectedItem = (object)table.DefaultView[0];
        }

        private void LoadCaptcha()
        {
            this.capt = Hddv.GetTaxCaptcha();
            if (!(this.capt.State == "OK"))
                return;
            this.filename = Path.GetTempFileName();
            Stream stream = (Stream)File.OpenWrite(this.filename);
            byte[] bytes = Encoding.ASCII.GetBytes(this.capt.Captcha);
            stream.Write(bytes, 0, bytes.Length);
            stream.Close();
            this.img.SetImage(this.filename);
            this.txtMa_bao_mat.Text = this.capt.Value;
        }

        private bool UpdateToken()
        {
            string str1 = this.txtMst.Text.Trim();
            string str2 = "";
            string userName = this.txtUser.Text.Trim();
            string password = this.txtpassword.Password;
            string str3 = this.txtGhi_chu.Text.Trim();
            string str4 = this.txtMa_bao_mat.Text.Trim();
            if (this.txtUser.SelectedItem != null)
                str2 = (this.txtUser.SelectedItem as DataRowView)["ma_dvcs"].ToString();
            string taxToken = Hddv.GetTaxToken(userName, password, this.capt.Key, this.capt.Captcha, str4);
            if (string.IsNullOrEmpty(taxToken) || taxToken.StartsWith("Err: "))
                return false;
            SqlCommand cmd = new SqlCommand("EXEC POImexInv_UpdateToken @Ma_so_thue, @Ma_dvcs, @Ten_nsd, @Mat_khau, @Ghi_chu, @Token");
            cmd.Parameters.Add("@Ma_so_thue", SqlDbType.VarChar).Value = str1;
            cmd.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = str2;
            cmd.Parameters.Add("@Ten_nsd", SqlDbType.VarChar).Value = userName;
            cmd.Parameters.Add("@Mat_khau", SqlDbType.VarChar).Value = AesOperation.Encrypt(password.ToString().Trim());
            cmd.Parameters.Add("@Ghi_chu", SqlDbType.VarChar).Value = str3;
            cmd.Parameters.Add("@Token", SqlDbType.VarChar).Value = taxToken;
            StartupBase.SasObj.ExcuteNonQuery(cmd);
            return true;
        }

        private bool CheckValid()
        {
            if (this.txtUser.Text.Trim().Length == 0)
            {
                int num = (int)ExMessageBox.Show(102, StartupBase.SasObj, "Chưa nhập tên đăng nhập!","", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            if (this.txtpassword.Password.Trim().Length == 0)
            {
                int num = (int)ExMessageBox.Show(103, StartupBase.SasObj, "Chưa nhập mật khẩu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            if (this.txtMa_bao_mat.Text.Trim().Length == 0)
            {
                int num = (int)ExMessageBox.Show(104, StartupBase.SasObj, "Chưa nhập mã bảo mật!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            if (this.txtMa_bao_mat.Text.Trim().Length != 6)
            {
                int num = (int)ExMessageBox.Show(106, StartupBase.SasObj, "Mã bảo mật có 6 chữ hoặc số!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            if (this.txtMst.Text.Trim().Length == 0)
            {
                int num = (int)ExMessageBox.Show(302, StartupBase.SasObj, "Chưa nhập mã số thuế!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            if (this.txtMst.Text.Trim().Length >= 10 && this.txtMst.CheckLostFocus())
                return true;
            int num1 = (int)ExMessageBox.Show(303, StartupBase.SasObj, "Mã số thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
            return false;
        }

        private void OnOk_Clicked(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            if (!this.UpdateToken())
            {
                int num = (int)ExMessageBox.Show(201, StartupBase.SasObj, "Đăng nhập không thành công, vui lòng kiểm tra lại thông tin đăng nhập!","", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                this.LoadCaptcha();
            }
            else
                this.DialogResult = new bool?(true);
        }

        private void txtUser_SelectedItemChanged(
          object sender,
          RoutedPropertyChangedEventArgs<object> e)
        {
            if (this.txtUser.SelectedItem == null)
                return;
            DataRowView selectedItem = this.txtUser.SelectedItem as DataRowView;
            this.txtpassword.Password = AesOperation.Decrypt(selectedItem["mat_khau"].ToString().Trim());
            this.txtMst.Text = selectedItem["ma_so_thue"].ToString();
            this.txtGhi_chu.Text = selectedItem["ghi_chu"].ToString();
            this.txtMst.SearchInit();
            this.txtMst_PreviewLostFocus((object)null, (KeyboardFocusChangedEventArgs)null);
        }

        private void txtMst_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMst.RowResult == null)
                this.lblMa_dvcs.Text = "";
            else
                this.lblMa_dvcs.Text = this.txtMst.RowResult["ma_dvcs"].ToString();
        }
    }
}
