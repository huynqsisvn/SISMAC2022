using SasControls;
using System;
using System.Windows;
using System.Windows.Input;

namespace Arttpbtnkhac
{
    public partial class ArttpbtnkhacF3 : Form
    {
        private DataF3 data;
        public ArttpbtnkhacF3()
        {
            this.InitializeComponent();
            this.txtTien_tt.Focus();
        }

        internal DataF3 Data
        {
            get
            {
                this.data.Tien_con_pt = this.txtTien_con_pt.nValue;
                this.data.Tien_dt = this.txtTien_tt.nValue;
                return this.data;
            }
            set
            {
                this.data = value;
                if (value == null)
                    return;
                this.txtTien_con_pt.Value = (object)value.Tien_con_pt0;
                this.txtTien_tt.Value = (object)value.Tien_dt;
                if (value.Tien_dt == new Decimal(0))
                {
                    if (value.Tien < value.Tien_con_pt0)
                        this.txtTien_tt.Value = (object)value.Tien;
                    else
                        this.txtTien_tt.Value = (object)value.Tien_con_pt0;
                }
                if (value.Ma_nt == StartUp.M_Ma_nt0)
                {
                    this.txtTien_con_pt.Format = StartUp.M_IP_TIEN;
                    this.txtTien_tt.Format = StartUp.M_IP_TIEN;
                }
                else
                {
                    this.txtTien_con_pt.Format = StartUp.M_IP_TIEN_NT;
                    this.txtTien_tt.Format = StartUp.M_IP_TIEN_NT;
                }
            }
        }

        private void txtNum_GotFocus(object sender, RoutedEventArgs e)
        {
            NumericTextBox numericTextBox = sender as NumericTextBox;
            if (!numericTextBox.IsInEditMode)
                return;
            numericTextBox.SelectAll();
        }

        private void txtLostFocus(object sender, RoutedEventArgs e)
        {
            NumericTextBox numericTextBox = sender as NumericTextBox;
            if (numericTextBox.Value != null && !(numericTextBox.Value is DBNull))
                return;
            numericTextBox.Value = (object)0.0;
        }

        private void txtTien_tt_PreviewLostKeyboardFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.Valid())
            {
                string format = StartUp.M_IP_TIEN;
                if (this.data.Ma_nt != StartUp.M_Ma_nt0)
                    format = StartUp.M_IP_TIEN_NT;
                int num = (int)ExMessageBox.Show(-2600, StartupBase.SasObj, "Tổng tiền còn lại là : [" + this.data.Tien.ToString(format) + "]", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
                this.DialogResult = new bool?(true);
        }

        private bool Valid()
        {
            return this.txtTien_tt.nValue <= this.data.Tien;
        }
    }
}
