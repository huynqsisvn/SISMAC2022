using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Windows;
using System.Windows.Threading;

namespace POImexInv
{
    public partial class FrmLoc : FormFilter
    {
        public FrmLoc()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon(this);
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtSo_ct1.Text = StartUp.So_ct1;
            this.txtSo_ct2.Text = StartUp.So_ct2;
            this.txtMa_dvcs.Text = StartUp.Ma_dvcs;
            this.txtMa_dvcs.SearchInit();
            this.txtMa_dvcs_LostFocus((object)null, (RoutedEventArgs)null);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtNgay_ct1.Focus()), DispatcherPriority.Background);
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.txtNgay_ct1.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(825, StartUp.SasObj, "Ngày bắt đầu không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct1.Focus();
            }
            else if (!this.txtNgay_ct2.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(830, StartUp.SasObj, "Ngày kết thúc không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
            }
            else if (this.txtNgay_ct1.dValue > this.txtNgay_ct2.dValue)
            {
                int num = (int)ExMessageBox.Show(835, StartUp.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
                this.txtNgay_ct2.SelectAll();
            }
            else
            {
                this.DialogResult = new bool?(true);
            }    
                
        }

        private void txtMa_dvcs_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMa_dvcs.RowResult != null)
                this.lblTen_dvcs.Text = StartupBase.M_LAN.Equals("V") ? this.txtMa_dvcs.RowResult["ten_dvcs"].ToString() : this.txtMa_dvcs.RowResult["ten_dvcs2"].ToString();
            else
                this.lblTen_dvcs.Text = "";
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.DialogResult = new bool?(false);
        }
    }
}
