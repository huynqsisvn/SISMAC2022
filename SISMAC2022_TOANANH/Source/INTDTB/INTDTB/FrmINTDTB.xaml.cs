using Infragistics.Windows.Editors;
using SasControls;
using SasFormReport;
using System;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;

namespace INTDTB
{
    public partial class FrmINTDTB : FormFilter
    {
        public FrmINTDTB()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void FrmINTDTB_Loaded(object sender, RoutedEventArgs e)
        {
         
            this.GridSearch.SasObj = StartupBase.SasObj;
            this.GridSearch.tableList = StartUp.TableList;       
        }


        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
            {
                TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                    return;
            }
            if (!this.CheckValid())
                return;
            int int16 = (int)Convert.ToInt16(this.cbmau_bc.Value.ToString());
            StartUp.dsglso1.Tables.Add(FrmINTDTB.CreateTableInfo(this.txtngay_ct1.Text, this.txtngay_ct2.Text));
            this.Hide();
            StartUp.CallReport(true, this.txtngay_ct1.Value, this.txtngay_ct2.Value, int16);
        }

        private void gridMain_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }



        private bool CheckValid()
        {
           
            if (this.txtngay_ct1.Value == null || this.txtngay_ct1.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(1920, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtngay_ct1.Focus();
                return false;
            }
            if (this.txtngay_ct2.Value == null || this.txtngay_ct2.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(1925, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtngay_ct2.Focus();
                return false;
            }
            if (!this.txtngay_ct1.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(1930, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtngay_ct1.Focus();
                return false;
            }
            if (!this.txtngay_ct2.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(1935, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtngay_ct2.Focus();
                return false;
            }
            if (!(this.txtngay_ct1.Value.ToString() != "") || !(this.txtngay_ct2.Value.ToString() != "") || !((DateTime)this.txtngay_ct1.Value > (DateTime)this.txtngay_ct2.Value))
                return true;
            int num1 = (int)ExMessageBox.Show(1945, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.txtngay_ct1.Focus();
            return false;
        }

        public static DataTable CreateTableInfo(
          string tu_ngay,
          string den_ngay     
)
        {
            DataTable dataTable = new DataTable();
            dataTable.TableName = "tbInfo";
            dataTable.Columns.Add(new DataColumn("M_ma_nt0", typeof(string))
            {
                DefaultValue = (object)StartUp.M_ma_nt0
            });
            dataTable.Columns.Add(new DataColumn("ngay_ct1", typeof(string))
            {
                DefaultValue = (object)tu_ngay
            });
            dataTable.Columns.Add(new DataColumn("ngay_ct2", typeof(string))
            {
                DefaultValue = (object)den_ngay
            });
          
            DataRow row = dataTable.NewRow();
            dataTable.Rows.Add(row);
            return dataTable;
        }

        private void txtngay_ct1_LostFocus(object sender, RoutedEventArgs e)
        {

        }
    }
}
