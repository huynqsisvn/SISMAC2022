using Infragistics.Windows.Editors;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace GLBK1_3
{
    public partial class FrmLoc : FormFilter
    {
        public FrmLoc()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj; 
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.TxtStartDateTime.Focus();
            this.GridSearch.SasObj = StartupBase.SasObj;
            this.GridSearch.tableList = "v_GLBK1_2";
            this.txtPS.Value = (object)"*";
            this.txtKieubb.Value = "1";
            this.txtTK.SearchInit();
         
           
            this.txtTK_PreviewLostFocus((object)this.txtTK, (KeyboardFocusChangedEventArgs)null);
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return sender is XamComboEditor || base.IsEnterToPassObject(sender);
        }

        public string GetFilter()
        {
            int databaseFieldLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
            string str = " AND 1=1 ";
            if (!string.IsNullOrEmpty(this.txtStartNumberVouchers.Text))
                str = str + " AND so_ct >= '" + this.txtStartNumberVouchers.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
            if (!string.IsNullOrEmpty(this.txtEndNumberVouchers.Text))
                str = str + " AND so_ct <= '" + this.txtEndNumberVouchers.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
 
            if (!string.IsNullOrEmpty(this.txtTK.Text))
                str = str + "  AND tk LIKE '" + this.txtTK.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtPS.Text))
            {
                if (this.txtPS.Text.Equals("1"))
                    str += " AND (Ps_no <> 0 OR Ps_no_nt <> 0)";
                else if (this.txtPS.Text.Equals("2"))
                    str += " AND (Ps_co <> 0 OR Ps_co_nt <> 0)";
            }

            if (!string.IsNullOrEmpty(this.txtMa_dvcs.Text))
                str = str + "  AND ma_dvcs LIKE '" + this.txtMa_dvcs.Text.Trim() + "'";

            this.GridSearch._GenerateSQLString();
            if (this.GridSearch.arrStrFilter != null && !string.IsNullOrEmpty(this.GridSearch.arrStrFilter[0]))
                str = str + " AND " + this.GridSearch.arrStrFilter[0];

            return str;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            try
            {
                if (!this.TxtStartDateTime.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(10, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtStartDateTime.Focus();
                }
                else if (!this.TxtEndDateTime.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(15, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                }
                else if (this.TxtStartDateTime.Value == null || this.TxtStartDateTime.Value == DBNull.Value)
                {
                    int num = (int)ExMessageBox.Show(20, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtStartDateTime.Focus();
                }
                else if (this.TxtEndDateTime.Value == null || this.TxtEndDateTime.Value == DBNull.Value)
                {
                    int num = (int)ExMessageBox.Show(25, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                }
                else if ((DateTime)this.TxtStartDateTime.Value > (DateTime)this.TxtEndDateTime.Value)
                {
                    int num = (int)ExMessageBox.Show(35, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                    this.TxtEndDateTime.SelectAll();
                }
                else
                {
                    StartUp.DataSourceReport.Tables.Clear();
                    StartUp.DataSourceReport.Tables.Clear();
                    StartUp.DataSourceReport.Tables.Add(new DataTable("tbInfo")
                    {
                        Columns = {
                      "StartDateTime",
                      "EndDateTime",
                      "Ma_nt0",
                      "M_IP_TIEN",
                       "M_IP_TIEN_NT",
                      "ps"
            },
                        Rows = {
              new object[6]
              {
                (object) this.TxtStartDateTime.Text,
                (object) this.TxtEndDateTime.Text,
                (object) StartupBase.SasObj.GetOption("M_MA_NT0").ToString(),
                  (object) StartupBase.SasObj.GetOption("M_IP_TIEN").ToString(),
                    (object) StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString(),
                  (object) this.txtPS.Text
              }
            }
                    });
                    string filter = this.GetFilter();
                    this.Hide();
                    bool KindReport = true;
                    if (this.cbmau_bc.Value.ToString().Equals("1"))
                        KindReport = false;
                  
                    StartUp.CallGridVouchers(true, this.TxtStartDateTime.Value, this.TxtEndDateTime.Value, filter, KindReport, this.txtPS.Text,this.txtKieubb.Text,this.txtTK.Text);
                  
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void txtPS_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtPS.Text))
                return;
            this.txtPS.Value = (object)"*";
        }

        private void txtTK_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtTK.Text.Trim()) && this.txtTK.RowResult != null)
            {
                if (StartupBase.M_LAN.Trim().ToUpper().Equals("V"))
                    this.lblTenTk.Text = this.txtTK.RowResult["ten_tk"].ToString();
                else
                    this.lblTenTk.Text = this.txtTK.RowResult["ten_tk2"].ToString();
            }
            else
                this.lblTenTk.Text = "";
        }

        private void txtKieubb_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtKieubb.Text))
                return;
            this.txtKieubb.Value = (object)"";
        }
    }
}
