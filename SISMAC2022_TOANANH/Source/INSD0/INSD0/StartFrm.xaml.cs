using SasControls;
using SasFormBrowes;
using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;

namespace INSD0
{
    public partial class StartFrm : Form
    {
        public bool isClosed = false;

        public StartFrm()
        {
            this.InitializeComponent();
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            this.txtNgay_Ky1.Text = StartUp.M_NGAY_KY1.ToShortDateString();
            this.txtMaKho.IsFocus = true;
            this.txtma_dvcs.Text = StartupBase.SasObj.M_ma_dvcs;
        }

        private void txtTaiKhoan_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaKho.RowResult != null)
                this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKho.RowResult["ten_kho"].ToString() : this.txtMaKho.RowResult["ten_kho2"].ToString();
            else
                this.lbTenKho.Text = "";
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
            {
                TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                    return;
            }
            StartUp.preFilter = " ISNULL(ma_vv,'') LIKE '' ";
            if (!this.txtMaKho.Text.Equals(""))
                StartUp.preFilter = StartUp.preFilter + " AND ma_kho like '" + this.txtMaKho.Text.Trim() + "'";
            if (!string.IsNullOrEmpty(this.txtma_dvcs.Text.Trim()))
                StartUp.preFilter = StartUp.preFilter + " AND ma_dvcs like '" + this.txtma_dvcs.Text.Trim() + "'";
            StartUp.preFilter = StartUp.preFilter + " and nam =" + (object)NgayTC.GetYearOfDate(StartUp.M_NGAY_KY1);
            StartUp.ma_kho = this.txtMaKho.Text;
            this.Hide();
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isClosed = true;
            this.Close();
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            StartUp.preFilter = StartUp.preFilter + " AND date0 > '" + StartUp.M_NGAY_KY1.ToShortDateString() + "' and nam =" + (object)NgayTC.GetYearOfDate(StartUp.M_NGAY_KY1);
            this.isClosed = true;
            this.Close();
        }

        private void Form_Closed(object sender, EventArgs e)
        {
            this.isClosed = true;
            if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                return;
            Application.Current.Shutdown();
        }

        private void txtma_dvcs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtma_dvcs.RowResult != null)
                this.lbTenDVCS.Text = StartupBase.M_LAN.Equals("V") ? this.txtma_dvcs.RowResult["ten_dvcs"].ToString() : this.txtma_dvcs.RowResult["ten_dvcs2"].ToString();
            else
                this.lbTenDVCS.Text = "";
        }
    }
}
