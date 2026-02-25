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

namespace INSD0NTXT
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
            this.txtMaKho.FilterAdd = " ma_dvcs like '" + StartupBase.SasObj.M_ma_dvcs + "%'";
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
                    num1 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["so_luong"].Value.ToString())));
                    num2 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["tien"].Value.ToString())));
                    num3 = ((IEnumerable<DataRecord>)array).Sum<DataRecord>((Func<DataRecord, Decimal>)(c => Decimal.Parse(c.Cells["tien_nt"].Value.ToString())));
                }
                else
                {
                    num1 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("so_luong").HasValue ? new Decimal(0) : c.Field<Decimal>("so_luong")));
                    num2 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("tien").HasValue ? new Decimal(0) : c.Field<Decimal>("tien")));
                    num3 = ((IEnumerable<DataRow>)StartUp.dt.Select(filterExpression)).Sum<DataRow>((Func<DataRow, Decimal>)(c => !c.Field<Decimal?>("tien_nt").HasValue ? new Decimal(0) : c.Field<Decimal>("tien_nt")));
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

        private void txtMaVT_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lbTenVT.Text = this.txtMaVT.RowResult == null ? "" : this.txtMaVT.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_vt" : "ten_vt2"].ToString();
        }

        private void txtMaKho_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lblTenKho.Text = this.txtMaKho.RowResult == null ? "" : this.txtMaKho.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_kho" : "ten_kho2"].ToString();
        }

        private void txtTKVT_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.lbTenTKVT.Text = this.txtTKVT.RowResult == null ? "" : this.txtTKVT.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_tk" : "ten_tk2"].ToString();
        }
    }
}
