using SasControls;
using SasFormBrowes;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace POImexInv.Componentes
{
    public partial class InfoVoucher : GridLayout
    {
        private FrmMain _owner = (FrmMain)null;
        public InfoVoucher()
        {
            this.InitializeComponent();
        }

        private FrmMain Owner
        {
            get
            {
                if (this._owner == null)
                    this._owner = (FrmMain)Window.GetWindow((DependencyObject)this);
                return this._owner;
            }
        }

        private DataRowView Data
        {
            get
            {
                return this.DataContext as DataRowView;
            }
        }

        private void txtSo_ct_kt_PreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            string Stt_rec = this.Data["stt_rec_kt"].ToString().Trim();
            string Ma_ct = this.Data["ma_ct_kt"].ToString().Trim();
            if (!(Stt_rec != ""))
                return;
            SysFunc.EditVoucherFromBrowse(StartupBase.SasObj,Ma_ct, Stt_rec,StartupBase.SasObj.M_StartUp_Path, StartupBase.SasObj.M_ProcessName);
        }
    }
}
