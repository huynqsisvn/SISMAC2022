using SasControls;
using System.Data;
using System.Windows;

namespace POImexInv.Componentes
{
    public partial class InfoNguoiBan : GridLayout
    {
        private FrmMain _owner = (FrmMain)null;

        public InfoNguoiBan()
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
                return (this.DataContext as DataView)[0];
            }
        }
    }
}
