using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace CACTPT1
{
    public partial class FrmCACTPT1Copy : Form
    {
        public bool isCopy = false;
        public static DateTime ngay_ct;

        public FrmCACTPT1Copy()
        {
            this.InitializeComponent();
            this.Loaded += new RoutedEventHandler(this.FrmCopy_Loaded);
            this.KeyDown += new KeyEventHandler(this.FrmCACTPT1Copy_KeyDown);
            SysFunc.LoadIcon((Window)this);
        }

        private void FrmCACTPT1Copy_KeyDown(object sender, KeyEventArgs e)
        {
        }

        private void FrmCopy_Loaded(object sender, RoutedEventArgs e)
        {
            this.Title = SysFunc.Cat_Dau(this.Title);
            this.txtNgay_ct_old.Value = StartUpTrans.DsTrans.Tables[0].Rows[FrmCACTPT1.iRow]["ngay_ct"];
            this.txtNgay_ct_new.Value = (object)DateTime.Now.Date;
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtNgay_ct_new.Focus()), DispatcherPriority.Background);
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.txtNgay_ct_new.IsValueValid || this.txtNgay_ct_new.Value == null)
            {
                int num = (int)ExMessageBox.Show(980, StartupBase.SasObj, "Ngày chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct_new.Focus();
            }
            else if (this.txtNgay_ct_new.dValue == new DateTime())
                this.txtNgay_ct_new.Value = (object)DateTime.Now.Date;
            else if (!SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct_new.dValue)))
            {
                int num = (int)ExMessageBox.Show(985, StartupBase.SasObj, "Ngày chứng từ phải sau ngày khóa sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct_new.Focus();
            }
            else if (!SysFunc.CheckValidNgayMs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct_new.dValue)))
            {
                int num = (int)ExMessageBox.Show(990, StartupBase.SasObj, "Ngày chứng từ phải sau ngày mở sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct_new.Focus();
            }
            else
            {
                FrmCACTPT1Copy.ngay_ct = DateTime.Parse(this.txtNgay_ct_new.Value.ToString());
                this.isCopy = true;
                this.Close();
            }
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.isCopy = false;
            this.Close();
        }

        private void Form_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.isCopy = false;
            this.Close();
        }

    }
}
