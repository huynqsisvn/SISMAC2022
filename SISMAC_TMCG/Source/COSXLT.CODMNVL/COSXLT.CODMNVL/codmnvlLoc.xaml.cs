using SasControls;
using SasFormBrowes;
using SasFormReport;
using System.Windows;
using System.Windows.Input;

namespace COSXLT.CODMNVL
{
    public partial class codmnvlLoc : FormFilter
    {
        public bool isClose = false;

        public codmnvlLoc()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
        }

        private void FrmcodmnvlLoc_Loaded(object sender, RoutedEventArgs e)
        {
            this.BindingSasObj = StartupBase.SasObj;
            this.txtPx.IsFocus = true;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
            {
                TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                    return;
            }
            StartUp.sMapx = this.txtPx.Text.Trim().ToString();
            StartUp.sMasp = this.txtSp.Text.Trim().ToString();
            this.Hide();
            StartUp.CallGridVouchers(true, StartUp.sMapx, StartUp.sMasp);
        }

        private void txtPx_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.txtPx.SearchInit();
            this.lblTenPx.Text = this.txtPx.RowResult == null ? "" : (StartupBase.SasObj.GetOption("M_LAN").ToString() == "V" ? this.txtPx.RowResult["ten_px"].ToString() : this.txtPx.RowResult["ten_px2"].ToString());
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isClose = true;
            this.Close();
        }

        private void txtSp_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.txtSp.SearchInit();
            this.lblTenSp.Text = this.txtSp.RowResult == null ? "" : (StartupBase.SasObj.GetOption("M_LAN").ToString() == "V" ? this.txtSp.RowResult["ten_vt"].ToString() : this.txtSp.RowResult["ten_vt2"].ToString());
        }

    }
}
