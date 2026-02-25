using SasControls;
using SasFormBrowes;
using System.Windows;

namespace POImexInv
{
    public partial class FrmSetValue : Form
    {
        public string title_ = "Cập nhật giá trị";

        public FrmSetValue(string OldValue)
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            this.txtNewValue.Text = OldValue;
            SysFunc.LoadIcon((Window)this);
            this.txtNewValue.IsFocus = true;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            this.txtNewValue.SearchInit();
            if(this.txtNewValue.RowResult == null)
            {
                int num = (int)ExMessageBox.Show(9050, StartupBase.SasObj, "Chưa chọn giá trị hoặc giá trị không có trong danh mục.!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }    
            this.DialogResult = new bool?(true);
            this.Close();
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.DialogResult = new bool?(false);
            this.Close();
        }

        private void cbField_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (this.cbField.Value.ToString().Trim() == "ma_kh")
                this.txtNewValue.ListID = "dmkh";
            else if (this.cbField.Value.ToString().Trim() == "ma_vt")
                this.txtNewValue.ListID = "dmvt";

            this.txtNewValue.SearchInit();
            this.txtNewValue_PreviewLostFocus(null, null);
        }

        private void txtNewValue_PreviewLostFocus(object sender, System.Windows.Input.KeyboardFocusChangedEventArgs e)
        {
            if(this.txtNewValue.RowResult != null)
            {
                if(this.txtNewValue.ListID == "dmvt")
                {
                    this.txtTen_bp.Text = StartUp.M_LAN == "V" ?this.txtNewValue.RowResult["ten_vt"].ToString().Trim() : this.txtNewValue.RowResult["ten_vt2"].ToString().Trim();
                    if(string.IsNullOrEmpty(this.txtDvt1.Text))
                    {
                        this.txtDvt1.Text = this.txtNewValue.RowResult["dvt"].ToString().Trim();
                        this.txtDvt1.Filter = "ma_vt <> '' and ltrim(rtrim(ma_vt)) LIKE '" + this.txtNewValue.Text.Trim() + "'";
                    }    
                }
                else if (this.txtNewValue.ListID == "dmkh")
                {
                    this.txtTen_bp.Text = StartUp.M_LAN == "V" ? this.txtNewValue.RowResult["ten_kh"].ToString().Trim() : this.txtNewValue.RowResult["ten_kh2"].ToString().Trim();
                }
            }
            else
            {
                this.txtTen_bp.Text = "";
            }
        }
    }
}
