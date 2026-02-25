using Infragistics.Windows.Controls;
using Infragistics.Windows.Editors;
using POImexInv.Componentes;
using SasControls;
using SasDefine;
using SasFormBrowes;
using System;
using System.CodeDom.Compiler;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Markup;
using System.Windows.Threading;

namespace POImexInv
{
    public partial class FrmMain : Form
    {
        public DataSet ds = (DataSet)null;
        private ActionTask _mode = ActionTask.None;
        private string Id_hd = "";
        private CodeValueBindingObject main_vc_Ma_nt0;
        private CodeValueBindingObject ct_vc_Ma_nt0;
        private CodeValueBindingObject thue_vc_Ma_nt0;

        internal FrmMain(string id_hd, ActionTask mode)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon(this);
            this.main_vc_Ma_nt0 = (CodeValueBindingObject)this.FindResource((object)"Voucher_Ma_nt0");
            this.ct_vc_Ma_nt0 = (CodeValueBindingObject)this.comCt.FindResource((object)"Voucher_Ma_nt0");
            this.thue_vc_Ma_nt0 = (CodeValueBindingObject)this.comThue.FindResource((object)"Voucher_Ma_nt0");
            this.main_vc_Ma_nt0.Text = StartupBase.M_MA_NT0;
            this.ct_vc_Ma_nt0.Text = StartupBase.M_MA_NT0;
            this.thue_vc_Ma_nt0.Text = StartupBase.M_MA_NT0;
            this.Id_hd = id_hd;
            this._mode = mode;
            if (StartUp.dmtthaihd != null)
                this.txtTinh_trang_hd.ItemsSource = (IEnumerable)StartUp.dmtthaihd.DefaultView;
            this.txtTinh_trang_hd.DisplayMemberPath = StartupBase.M_LAN=="V" ? "ten_tthai" : "ten_tthai2";
            if (mode != ActionTask.View)
                return;
            this.conGrid.ButtonType = 1;
        }

        internal ActionTask Mode
        {
            get
            {
                return this._mode;
            }
        }

        private void LoadVc()
        {
            if (DesignerProperties.GetIsInDesignMode((DependencyObject)this))
                return;
            Func.CheckCt(this.Id_hd);
            SqlCommand cmd = new SqlCommand("EXEC POImexInv_LoadVc @Id_hd");
            cmd.Parameters.Add("@Id_hd", SqlDbType.VarChar).Value = this.Id_hd;
            this.ds = StartupBase.SasObj.ExcuteReader(cmd);
            if (this.ds == null || this.Mode != ActionTask.Add)
                return;
            this.ds.Tables[0].Rows.Add(this.ds.Tables[0].NewRow());
        }

        private void OnOK_Clicked(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid() || !this.Save())
                return;
            this.DialogResult = new bool?(true);
        }

        internal void OnTabChanged(ExTabItem tab)
        {
            
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            if (DesignerProperties.GetIsInDesignMode((DependencyObject)this))
                return;
            this.LoadVc();
            if (this.ds == null || this.ds.Tables.Count < 3 || this.ds.Tables[0].Rows.Count == 0)
                return;
            this.pnlMain.DataContext = this.ds.Tables[0].DefaultView[0];
            this.comCt.GrdCt.DataSource = (IEnumerable)this.ds.Tables[1].DefaultView;
            this.comThue.GrdThue.DataSource = (IEnumerable)this.ds.Tables[2].DefaultView;
            if (this.Mode != ActionTask.Edit)
                return;
            this.tabctrl.SelectedItem = this.tabKtr;
            this.comKtr.txtGhi_chu.IsReadOnly = false;
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.comKtr.txtGhi_chu.Focus()), DispatcherPriority.Background);
        }

        private bool CheckValid()
        {
            return true;
        }

        private bool Save()
        {
            if (this.Mode == ActionTask.View)
                return true;
            DataRowView dataRowView = this.ds.Tables[0].DefaultView[0];
            SqlCommand cmd = new SqlCommand("UPDATE ph92 SET ghi_chu_loi = @Ghi_chu_loi WHERE id_hd = @Id_hd");
            cmd.Parameters.Add("@Id_hd", SqlDbType.VarChar).Value = dataRowView["id_hd"];
            cmd.Parameters.Add("@Ghi_chu_loi", SqlDbType.VarChar).Value = dataRowView["ghi_chu_loi"];
            StartupBase.SasObj.ExcuteNonQuery(cmd);
            return true;
        }

        private void tabctrl_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (e.AddedItems.Count == 0)
                return;
            ExTabItem addedItem = e.AddedItems[0] as ExTabItem;
            if (addedItem == null)
                return;
            this.OnTabChanged(addedItem);
        }

        private void txtMa_dvcs_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMa_dvcs.RowResult != null)
                this.lblTen_dvcs.Text = StartupBase.M_LAN.Equals("V") ? this.txtMa_dvcs.RowResult["ten_dvcs"].ToString() : this.txtMa_dvcs.RowResult["ten_dvcs2"].ToString();
            else
                this.lblTen_dvcs.Text = "";
        }
    }
}
