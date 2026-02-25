using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Markup;

namespace SOCTPNF
{
    public partial class FrmIn : Form
    {
        private DataSet dsSource = new DataSet();
        private DataSet dsTmp = new DataSet();
        public FrmIn()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.ShowInTaskbar = false;
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.GridSearch.ReportGroupName = StartUpTrans.CommandInfo["rep_file"].ToString();
            this.dsSource = StartUpTrans.DsTrans.Copy();
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_lien", typeof(int))
            {
                DefaultValue = (object)1
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_ct_goc", typeof(int))
            {
                DefaultValue = (object)0
            });
            this.dsSource.Tables[1].Columns.Add(new DataColumn("stt", typeof(int)));
            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            int num = 1;
            foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
            {
                if (this.dsSource.Tables[0].DefaultView[0]["ma_gd"].ToString().IndexOfAny(new char[2]
                {
          '2',
          '5'
                }) >= 0)
                    dataRowView["tien"] = dataRowView["tien_tt"];
                dataRowView["stt"] = (object)num;
                ++num;
            }
            this.dsTmp = this.dsSource.Copy();
            this.dsTmp.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsTmp.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsTmp.Tables[1].DefaultView.Sort = "stt_rec0";
            this.GridSearch.DSource = this.dsSource;
            if (this.BindingSasObj.GetOption("M_LAN").ToString().Equals("V"))
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar("M_EXPORT_SIGN").ToString();
            else
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar2("M_EXPORT_SIGN").ToString();
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                this.Title = SysFunc.Cat_Dau(this.Title);
                DataTable phIn = StartUpTrans.GetPhIn();
                if (phIn.Rows.Count == 0)
                {
                    DataRow row = phIn.NewRow();
                    row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                    row["stt_rec"] = (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim();
                    row["so01"] = (object)0;
                    row["so02"] = StartUpTrans.DmctInfo["so_lien"] == DBNull.Value ? (object)1 : StartUpTrans.DmctInfo["so_lien"];
                    phIn.Rows.Add(row);
                }
                this.DataContext = (object)phIn;
                this.txtctu0.Focus();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void InsertSubRow()
        {
            if (((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["report"].ToString().Trim() == "SOCTPNF")
            {
                if (Convert.ToDecimal(this.dsSource.Tables[0].DefaultView[0]["t_ck_nt"]) > new Decimal(0) || Convert.ToDecimal(this.dsSource.Tables[0].DefaultView[0]["t_ck"]) > new Decimal(0))
                {
                    DataRecord activeRecord = this.GridSearch.XGReport.ActiveRecord as DataRecord;
                    DataRow row = this.dsSource.Tables[1].NewRow();
                    row["stt_rec"] = (object)this.dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    row["stt_rec0"] = (object)-1;
                    if (activeRecord != null)
                    {
                        row["ten_vt"] = (object)"Chiết khấu";
                        row["ten_vt2"] = (object)"Discount";
                    }
                    row["tien_nt2"] = this.dsSource.Tables[0].DefaultView[0]["t_ck_nt"];
                    row["tien2"] = this.dsSource.Tables[0].DefaultView[0]["t_ck"];
                    this.dsSource.Tables[1].Rows.Add(row);
                }
                this.dsSource.Tables[1].AcceptChanges();
            }
            this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
        }

        private void ResetData()
        {
            this.dsSource = this.dsTmp.Copy();
            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            this.GridSearch.DSource = this.dsSource;
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void BtnIn_Click(object sender, RoutedEventArgs e)
        {
            if (this.txtlien.Value != null)
            {
                this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
                int num1 = 1;
                int int16 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value)));
                this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)int16;
                for (; num1 <= int16; ++num1)
                {
                    this.InsertSubRow();
                    int num2 = 1;
                    foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
                    {
                        dataRowView["stt"] = dataRowView["stt_rec0"] != (object)"999" ? (object)num2 : (object)DBNull.Value;
                        ++num2;
                    }
                    this.GridSearch.V_In((short)1);
                    this.ResetData();
                }
                StartUpTrans.SetPhIn(this.DataContext as DataTable);
            }
            this.Close();
        }

        private void BtnInLT_Click(object sender, RoutedEventArgs e)
        {
            if (this.txtlien.Value != null)
            {
                if (StartUp.M_IN_HOI_CK == 1 && ExMessageBox.Show(1345, StartupBase.SasObj, "Có chắc chắn in tất cả các chứng từ đã được lọc ?", "SASERP 20 .NET", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                    return;
                int iRow = FrmSOCTPNF.iRow;
                this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
                int int16 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value)));
                this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)int16;
                for (int index1 = 1; index1 < StartUpTrans.DsTrans.Tables[0].Rows.Count; ++index1)
                {
                    for (int index2 = 1; index2 <= int16; ++index2)
                    {
                        this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString() + "'";
                        this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString() + "'";
                        this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                        this.InsertSubRow();
                        int num = 1;
                        foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
                        {
                            dataRowView["stt"] = dataRowView["stt_rec0"] != (object)"999" ? (object)num : (object)DBNull.Value;
                            ++num;
                        }
                        this.GridSearch.V_In((short)1);
                        this.ResetData();
                    }
                }
                StartUpTrans.SetPhIn(this.DataContext as DataTable);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
            }
            this.Close();
        }

        private void BtnXem_Click(object sender, RoutedEventArgs e)
        {
            this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
            this.InsertSubRow();
            this.GridSearch.V_Xem();
            this.ResetData();
            StartUpTrans.SetPhIn(this.DataContext as DataTable);
        }

        private void BtnThoat_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void GridSearch_GotFocus(object sender, RoutedEventArgs e)
        {
            this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
        }

        private void txtctu0_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtctu0.IsFocusWithin)
                return;
            if (this.txtctu0.Value.ToString() == "")
                this.txtctu0.Value = (object)0;
            this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = this.txtctu0.Value;
        }

        private void txtlien_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtlien.IsFocusWithin || !(this.txtlien.Value.ToString() == ""))
                return;
            this.txtlien.Value = (object)0;
        }

        private void btnExport_Click(object sender, RoutedEventArgs e)
        {
            if (this.dsSource.Tables[0].DefaultView.Count != 1)
                return;
            this.GridSearch.V_XuatPdf(StartUpTrans.GetFileNameExportWithSignature(this.dsSource.Tables[0].DefaultView[0]), new WindowInteropHelper((Window)this).Handle);
        }

    }
}
