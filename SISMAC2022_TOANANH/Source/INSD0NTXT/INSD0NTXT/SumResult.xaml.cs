using SasControls;
using SasFormBrowes;
using System;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace INSD0NTXT
{
    public partial class SumResult : Form
    {
        public SumResult()
        {
            this.InitializeComponent();
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            this.Close();
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            SysFunc.LoadIcon((Window)this);
            string str1 = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString() ?? "";
            string str2 = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString() ?? "";
            this.txtTonDau.Format = StartupBase.SasObj.GetOption("M_IP_SL").ToString() ?? "";
            this.txtDuDauNT.Format = str1;
            this.txtDuDau.Format = str2;
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.btnCancel.Focus()));
        }

        private void btnCancel_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }
    }
}
