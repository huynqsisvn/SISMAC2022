using SasControls;
using System.Windows;

namespace POImexInv.Componentes
{
    public partial class DataGridThue : GridLayout
    {
        private FrmMain _owner = (FrmMain)null;

        public DataGridThue()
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
    }
}
