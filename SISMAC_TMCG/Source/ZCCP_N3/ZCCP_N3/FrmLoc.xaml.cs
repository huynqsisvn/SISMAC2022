using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace ZCCP_N3
{
    public partial class FrmLoc : FormFilter
    {
        public static string ten_tk = "";
        public static string ten_tk2 = "";
        public static string ten_phi = "";
        public static string ten_phi2 = "";
        public static string ten_vv = "";
        public static string ten_vv2 = "";
        public static readonly DependencyProperty MaDVCSProperty = DependencyProperty.Register("ReadOnlyMaDVCS", typeof(bool), typeof(Window), new PropertyMetadata((object)true));
        private string M_LAN;

        public FrmLoc()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            this.txttk.Text = StartUp.CommandInfo["parameter"].ToString();
        }

        public bool MaDVCS
        {
            get
            {
                return (bool)this.GetValue(FrmLoc.MaDVCSProperty);
            }
            set
            {
                this.SetValue(FrmLoc.MaDVCSProperty, (object)value);
            }
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
            this.GridSearch.SasObj = StartupBase.SasObj;
            this.GridSearch.tableList = "v_ZCCP_N3";
            this.TxtStartDateTime.Focus();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            try
            {
                if (!this.TxtStartDateTime.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(2050, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtStartDateTime.Focus();
                }
                else if (!this.TxtEndDateTime.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(2055, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                }
                else if (this.TxtStartDateTime.Value == DBNull.Value || this.TxtStartDateTime.Value == null)
                {
                    int num = (int)ExMessageBox.Show(2060, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtStartDateTime.Focus();
                }
                else if (this.TxtEndDateTime.Value == DBNull.Value || this.TxtEndDateTime.Value == null)
                {
                    int num = (int)ExMessageBox.Show(2065, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                }
                else if ((DateTime)this.TxtStartDateTime.Value > (DateTime)this.TxtEndDateTime.Value)
                {
                    int num = (int)ExMessageBox.Show(2075, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.TxtEndDateTime.Focus();
                }
                else
                {
                    this.txtMa_Phi.SearchInit();
                    this.txtma_vv.SearchInit();
                    if (this.txtMa_Phi.RowResult != null)
                    {
                        FrmLoc.ten_phi = this.txtMa_Phi.RowResult["ten_phi"].ToString();
                        FrmLoc.ten_phi2 = this.txtMa_Phi.RowResult["ten_phi2"].ToString();
                    }
                    if (this.txtma_vv.RowResult != null)
                    {
                        FrmLoc.ten_vv = this.txtma_vv.RowResult["ten_vv"].ToString();
                        FrmLoc.ten_vv2 = this.txtma_vv.RowResult["ten_vv2"].ToString();
                    }
                    StartUp.DataSourceReport.Tables.Clear();
                    StartUp.DataSourceReport.Tables.Add(new DataTable("tbInfo")
                    {
                        Columns = {
              {
                "StartDateTime",
                typeof (DateTime)
              },
              {
                "EndDateTime",
                typeof (DateTime)
              },
              "tk",
              "ten_tk",
              "ten_tk2",
              "ma_phi",
              "ten_phi",
              "ten_phi2",
              "ma_vv",
              "ten_vv",
              "ten_vv2",
              "Ma_nt0"
            },
                        Rows = {
              new object[12]
              {
                this.TxtStartDateTime.Value,
                this.TxtEndDateTime.Value,
                (object) this.txttk.Text,
                (object) FrmLoc.ten_tk,
                (object) FrmLoc.ten_tk2,
                (object) this.txtMa_Phi.Text,
                (object) FrmLoc.ten_phi,
                (object) FrmLoc.ten_phi2,
                (object) this.txtma_vv.Text,
                (object) FrmLoc.ten_vv,
                (object) FrmLoc.ten_vv2,
                (object) StartupBase.SasObj.GetOption("M_MA_NT0").ToString()
              }
            }
                    });
                    bool flag = true;
                    if (this.cbMauBaoCao2.Value.ToString().Equals("1"))
                        flag = false;
                    this.Hide();
                    StartUp.CallGridVouchers(true, this.TxtStartDateTime.Value, this.TxtEndDateTime.Value, this.GetFilter());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public string GetFilter()
        {
            this.GridSearch._GenerateSQLString();
            string str = "1 = 1";
            if (this.txtma_vv.Text.Trim() != "")
                str = str + " AND ma_vv LIKE '" + this.txtma_vv.Text.Trim() + "%'";
            if (this.txtMa_Phi.Text.Trim() != "")
                str = str + " AND ma_phi LIKE '" + this.txtMa_Phi.Text.Trim() + "%'";
            if (this.txtma_dvcs.Text.Trim() != "")
                str = str + " AND ma_dvcs LIKE '" + this.txtma_dvcs.Text.Trim() + "%'";
            if (this.txttk.Text.Trim() != "")
                str = str + " AND tk_co LIKE '" + this.txttk.Text.Trim() + "%'";
            if (this.GridSearch.arrStrFilter != null && !string.IsNullOrEmpty(this.GridSearch.arrStrFilter[0]))
                str = str + " and " + this.GridSearch.arrStrFilter[0];
            return str;
        }

        private void txtma_vv_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lblten_vv.Text = this.txtma_vv.RowResult == null ? "" : this.txtma_vv.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_vv" : "ten_vv2"].ToString();
        }

        private void txtMa_Phi_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lblTen_Phi.Text = this.txtMa_Phi.RowResult == null ? "" : this.txtMa_Phi.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_phi" : "ten_phi2"].ToString();
        }

        private void txttk_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lblTen_tk.Text = this.txttk.RowResult == null ? "" : this.txttk.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_tk" : "ten_tk2"].ToString();
        }
    }
}
