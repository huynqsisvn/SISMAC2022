using SasControls;
using SasFormBrowes;
using SasFormReport;
using System.Windows;

namespace Glthuetk1TT80
{
    public partial class Glthuetk1nAF3 : FormFilter
    {
        private bool bResult = false;

        public Glthuetk1nAF3()
        {
            this.InitializeComponent();
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            this.bResult = true;
            this.Close();
        }

        private void FrmGlthuetk1nAF3_Loaded(object sender, RoutedEventArgs e)
        {
            SysFunc.LoadIcon((Window)this);
            this.txtDs_nt.Format = this.txtThue_nt.Format = StartUp.Ip_tien_nt;
            this.txtDs.Format = this.txtThue.Format = StartUp.Ip_tien;
            this.txtDs.Focus();
        }

        private void txtGotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }
    }
}
