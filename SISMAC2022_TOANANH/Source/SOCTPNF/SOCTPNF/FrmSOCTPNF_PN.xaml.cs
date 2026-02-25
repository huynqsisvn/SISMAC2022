using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace SOCTPNF
{
    public partial class FrmSOCTPNF_PN : Form
    {
        private CodeValueBindingObject Voucher_Ma_nt0;
        public DataRowView drvFrmSOCTPNF_PN;

        public FrmSOCTPNF_PN(DataTable tbSource, string ten_vt)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.Loaded += new RoutedEventHandler(this.FrmSOCTPNF_PN_Loaded);
            this.frmSOCTPNF_PN.Title = SysFunc.Cat_Dau(ten_vt.ToString());
            this.GrdSOCTPNF_PN.DataSource = (IEnumerable)tbSource.DefaultView;
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this.GrdSOCTPNF_PN.Records.Count <= 0)
                   return;
               this.GrdSOCTPNF_PN.ActiveRecord = this.GrdSOCTPNF_PN.Records[0];
           }));
            if (StartUpTrans.M_LAN.Equals("V"))
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ten_ct2"].Visibility = Visibility.Collapsed;
            else
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ten_ct"].Visibility = Visibility.Collapsed;
        }

        private void FrmSOCTPNF_PN_Loaded(object sender, RoutedEventArgs e)
        {
            this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.frmSOCTPNF_PN.FindResource((object)"Voucher_Ma_nt0");
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
            if (this.GrdSOCTPNF_PN.Records.Count > 0)
                this.GrdSOCTPNF_PN.ActiveRecord = this.GrdSOCTPNF_PN.Records[0];
            this.GrdSOCTPNF_PN.Focus();
            this.isVisibleField();
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (this.GrdSOCTPNF_PN.ActiveRecord == null)
                return;
            this.drvFrmSOCTPNF_PN = (this.GrdSOCTPNF_PN.ActiveRecord as DataRecord).DataItem as DataRowView;
            this.Close();
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        public void isVisibleField()
        {
            if (this.Voucher_Ma_nt0.Text.Trim().Equals(StartUpTrans.M_ma_nt0))
            {
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Visibility = Visibility.Hidden;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt"].Visibility = Visibility.Hidden;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ck_nt"].Visibility = Visibility.Hidden;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Settings.CellMaxWidth = 0.0;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt"].Settings.CellMaxWidth = 0.0;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ck_nt"].Settings.CellMaxWidth = 0.0;
            }
            else
            {
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Visibility = Visibility.Visible;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt"].Visibility = Visibility.Visible;
                this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ck_nt"].Visibility = Visibility.Visible;
                FieldSettings settings1 = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Settings;
                FieldLength fieldLength = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Width.Value;
                double num1 = fieldLength.Value;
                settings1.CellMaxWidth = num1;
                FieldSettings settings2 = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt"].Settings;
                fieldLength = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["gia_nt2"].Width.Value;
                double num2 = fieldLength.Value;
                settings2.CellMaxWidth = num2;
                FieldSettings settings3 = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ck_nt"].Settings;
                fieldLength = this.GrdSOCTPNF_PN.FieldLayouts[0].Fields["ck_nt"].Width.Value;
                double num3 = fieldLength.Value;
                settings3.CellMaxWidth = num3;
            }
        }

    }
}
