using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;
using System.Windows.Markup;

namespace INCTPXE
{
    public partial class FrmINCTPXE_PN : Form
    {
        private int indexRow = 0;
        public bool isOk = false;
        private DataRecord mainrecord = (DataRecord)null;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        private string currentMa_nt;

        public FrmINCTPXE_PN(DataTable tbSource, Record recordCT, CodeValueBindingObject VMa_nt0)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.Loaded += new RoutedEventHandler(this.FrmINCTPXE_PN_Loaded);
            this.GrdGia.DataSource = (IEnumerable)tbSource.DefaultView;
            DataRowView drVCT = (recordCT as DataRecord).DataItem as DataRowView;
            this.Title = this.Title = SysFunc.Cat_Dau(StartUpTrans.M_LAN.Equals("V") ? drVCT["ten_vt"].ToString() : drVCT["ten_vt2"].ToString());
            IEnumerable<DataRow> source = tbSource.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec").Equals(drVCT["stt_rec_pn"].ToString()) && b.Field<string>("stt_rec0").Equals(drVCT["stt_rec0pn"].ToString()))).Select<DataRow, DataRow>((Func<DataRow, DataRow>)(c => c)).Take<DataRow>(1);
            if (source != null && ((IEnumerable<DataRow>)source.ToArray<DataRow>()).Count<DataRow>() > 0)
                this.indexRow = tbSource.Rows.IndexOf(source.ToArray<DataRow>()[0]);
            if (this.indexRow < 0)
                this.indexRow = 0;
            this.mainrecord = recordCT as DataRecord;
            this.currentMa_nt = VMa_nt0.Text;
        }

        private void FrmINCTPXE_PN_Loaded(object sender, RoutedEventArgs e)
        {
            this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.FindResource((object)"Voucher_Ma_nt0");
            this.Voucher_Ma_nt0.Text = this.currentMa_nt;
            this.Voucher_Lan0 = (CodeValueBindingObject)this.FindResource((object)"Voucher_Lan0");
            this.Voucher_Lan0.Value = StartUpTrans.M_LAN.Equals("V");
            if (this.GrdGia.Records.Count > 0)
            {
                this.GrdGia.ActiveRecord = this.GrdGia.Records[this.indexRow];
                this.GrdGia.Focus();
            }
            this.SetVisibleField();
        }

        private void SetVisibleField()
        {
            if (this.Voucher_Ma_nt0.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
            {
                this.GrdGia.FieldLayouts[0].Fields["gia_nt"].Visibility = Visibility.Hidden;
                this.GrdGia.FieldLayouts[0].Fields["gia_nt"].Settings.CellMaxWidth = 0.0;
            }
            else
            {
                this.GrdGia.FieldLayouts[0].Fields["gia_nt"].Visibility = Visibility.Visible;
                this.GrdGia.FieldLayouts[0].Fields["gia_nt"].Settings.CellMaxWidth = this.GrdGia.FieldLayouts[0].Fields["gia_nt"].Width.Value.Value;
            }
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (this.GrdGia.ActiveRecord == null)
                return;
            DataRowView dataItem = (this.GrdGia.ActiveRecord as DataRecord).DataItem as DataRowView;
            Decimal result1 = new Decimal(0);
            Decimal result2 = new Decimal(0);
            Decimal result3 = new Decimal(0);
            Decimal.TryParse(dataItem["gia"].ToString(), out result1);
            Decimal.TryParse(dataItem["gia_nt"].ToString(), out result2);
            Decimal.TryParse(this.mainrecord.Cells["so_luong"].Value.ToString(), out result3);
            this.mainrecord.Cells["gia"].Value = (object)result1;
            this.mainrecord.Cells["gia_nt"].Value = (object)(StartUpTrans.M_ma_nt0.Trim().Equals(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Trim()) ? result1 : result2);
            this.mainrecord.Cells["tien"].Value = (object)SysFunc.Round(result1 * result3, StartUpTrans.M_ROUND);
            this.mainrecord.Cells["tien_nt"].Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? (object)SysFunc.Round(result1 * result3, StartUpTrans.M_ROUND) : (object)SysFunc.Round(result2 * result3, StartUpTrans.M_ROUND_NT);
            this.mainrecord.Cells["stt_rec_pn"].Value = dataItem["stt_rec"];
            this.mainrecord.Cells["stt_rec0pn"].Value = dataItem["stt_rec0"];
            this.isOk = true;
            this.Close();
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

    }
}
