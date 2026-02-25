using SasControls;
using SasFormBrowes;
using SasFormReport;
using System.Collections;
using System.Data;
using System.Windows;

namespace POImexInv
{
    public partial class FrmXulylai : FormFilter
    {
        public FrmXulylai()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon(this);
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.LoadNsd();
            this.txtUser.Focus();
        }

        private void LoadNsd()
        {
            DataTable table = StartupBase.SasObj.ExcuteReader(new System.Data.SqlClient.SqlCommand("EXEC POImexInv_GetTkHddv")).Tables[0];
            this.txtUser.ItemsSource = (IEnumerable)table.DefaultView;
            this.txtUser.DisplayMemberPath = "ten_nsd";
            this.txtUser.ValuePath = "ten_nsd";
            if (table.Rows.Count == 0)
                return;
            this.txtUser.SelectedItem = (object)table.DefaultView[0];
        }

        private bool CheckValid()
        {
            if (this.txtUser.Text.Trim().Length != 0)
                return true;
            int num = (int)ExMessageBox.Show(102,StartupBase.SasObj, "Chưa nhập tên đăng nhập!", "",MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
            return false;
        }

        private void OnOk_Clicked(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            this.DialogResult = new bool?(true);
        }
    }
}
