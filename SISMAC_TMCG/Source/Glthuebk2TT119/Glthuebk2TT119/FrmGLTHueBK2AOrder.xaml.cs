using SasControls;
using SasFormBrowes;
using SasFormReport;
using System.Windows;

namespace Glthuebk2TT119
{
    public partial class FrmGLTHueBK2AOrder : FormFilter
    {
        public bool isOk = false;

        public FrmGLTHueBK2AOrder()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            this.txtOrder.Focus();
        }

        private void txtVtTonkho_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtOrder.Text))
                return;
            this.txtOrder.Value = (object)"2";
        }

        private void grdConfirm_OnOk(object sender, RoutedEventArgs e)
        {
            this.isOk = true;
            this.Close();
        }
    }
}
