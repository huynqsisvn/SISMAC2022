using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using SasLib;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace INSD0
{
    public partial class SumFrm : Form
    {
        public static readonly DependencyProperty SasObjProperty = DependencyProperty.Register(nameof(SasObj), typeof(SasObject), typeof(SumFrm), (PropertyMetadata)new UIPropertyMetadata((PropertyChangedCallback)null));

        public SasObject SasObj
        {
            get
            {
                return (SasObject)this.GetValue(SumFrm.SasObjProperty);
            }
            set
            {
                this.SetValue(SumFrm.SasObjProperty, (object)value);
            }
        }

        public SumFrm()
        {
            this.InitializeComponent();
            this.SasObj = StartupBase.SasObj;
        }

        private void txtMaKho_LostFocus(object sender, RoutedEventArgs e)
        {
            this.lblTenKho.Text = this.txtMaKho.RowResult == null ? "" : this.txtMaKho.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_kho" : "ten_kho2"].ToString();
        }

        private void txtMaVT_LostFocus(object sender, RoutedEventArgs e)
        {
            this.lbTenVT.Text = this.txtMaVT.RowResult == null ? "" : this.txtMaVT.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_vt" : "ten_vt2"].ToString();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            try
            {
                string filterExpression = "";
                if (!this.txtMaVT.Text.Equals(""))
                    filterExpression = filterExpression + "ma_vt='" + this.txtMaVT.Text + "'";
                if (!this.txtMaKho.Text.Equals(""))
                    filterExpression = filterExpression.Length <= 1 ? filterExpression + "ma_kho like '" + this.txtMaKho.Text + "'" : filterExpression + " and ma_kho like '" + this.txtMaKho.Text + "'";
                if (!this.txtTKVT.Text.Equals(""))
                    filterExpression = filterExpression.Length <= 1 ? filterExpression + "tk_vt like '" + this.txtTKVT.Text + "%'" : filterExpression + " and tk_vt like '" + this.txtTKVT.Text + "%'";
                Decimal num1;
                Decimal num2;
                Decimal num3;
                if (!this.ChkLocTuDau.IsChecked.Value)
                {
                    DataRecord[] array = StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().ToArray<DataRecord>();
                    if (!this.txtMaVT.Text.Equals(""))
                        array = ((IEnumerable<DataRecord>)array).Where<DataRecord>((Func<DataRecord, bool>)(c => c.Cells["ma_vt"].Value.ToString().Trim() == this.txtMaVT.Text.Trim())).ToArray<DataRecord>();
                    if (!this.txtMaKho.Text.Equals(""))
                        array = ((IEnumerable<DataRecord>)array).Where<DataRecord>((Func<DataRecord, bool>)(c => c.Cells["ma_kho"].Value.ToString().Trim() == this.txtMaKho.Text.Trim())).ToArray<DataRecord>();
                    if (!this.txtTKVT.Text.Equals(""))
                        array = ((IEnumerable<DataRecord>)array).Where<DataRecord>((Func<DataRecord, bool>)(c => c.Cells["tk_vt"].Value.ToString().Trim().StartsWith(this.txtMaVT.Text.Trim()))).ToArray<DataRecord>();
                    num1 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["ton00"].Value.ToString())));
                    num2 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["du00"].Value.ToString())));
                    num3 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["du_nt00"].Value.ToString())));
                }
                else
                {
                    num1 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("ton00").HasValue ? new Decimal(0) : c.Field<Decimal>("ton00")));
                    num2 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("du00").HasValue ? new Decimal(0) : c.Field<Decimal>("du00")));
                    num3 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("du_nt00").HasValue ? new Decimal(0) : c.Field<Decimal>("du_nt00")));
                }
                this.Hide();
                SumResult sumResult = new SumResult();
                sumResult.txtTonDau.Value = (object)num1;
                sumResult.txtDuDau.Value = (object)num2;
                sumResult.txtDuDauNT.Value = (object)num3;
                sumResult.ShowDialog();
                this.Close();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        private void sumFrm_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            this.Close();
        }

        private void sumFrm_Loaded(object sender, RoutedEventArgs e)
        {
            SysFunc.LoadIcon((Window)this);
            this.txtMaKho.IsFocus = true;
        }

        private void txtTKVT_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtTKVT.RowResult != null)
                this.lbTenTKVT.Text = this.txtTKVT.RowResult["ten_tk"].ToString();
            else
                this.lbTenTKVT.Text = "";
        }
    }
}
