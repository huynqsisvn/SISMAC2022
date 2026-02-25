using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using SasFormBrowes;
using SasFormReport;
using SasVoucherLib;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Threading;

namespace APCTPN1
{
    public partial class FrmIn : Form
    {
        private DataSet dsSource = new DataSet();
        public FrmIn()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.GridSearch.ReportGroupName = StartUpTrans.CommandInfo["rep_file"].ToString();
            this.dsSource = StartUpTrans.DsTrans.Copy();
            StartUp.GetDmnt(this.dsSource);
            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            this.dsSource.Tables[2].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.GridSearch.DSource = this.dsSource;
            this.GridSearch.ReportPreviewMouseDoubleClick += new ControlFilterReport.MouseClick(this.GridSearch_ReportPreviewMouseDoubleClick);
            if (this.BindingSasObj.GetOption("M_LAN").ToString().Equals("V"))
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar("M_EXPORT_SIGN").ToString();
            else
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar2("M_EXPORT_SIGN").ToString();
            this.dsSource.Tables[1].Columns.Add("stt", typeof(int));
            int num = 1;
            foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
            {
                dataRowView["stt"] = (object)num;
                ++num;
            }
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.Title = SysFunc.Cat_Dau(this.Title);
            DataTable phIn = StartUpTrans.GetPhIn();
            if (phIn.Rows.Count == 0)
            {
                DataRow row = phIn.NewRow();
                row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                row["stt_rec"] = (object)this.dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim();
                row["so01"] = (object)0;
                row["so02"] = StartUpTrans.DmctInfo["so_lien"] == DBNull.Value ? (object)1 : StartUpTrans.DmctInfo["so_lien"];
                phIn.Rows.Add(row);
            }
            this.DataContext = (object)phIn;
            this.txtctu0.Focus();
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               if (this.GridSearch.XGReport == null)
                   return;
               this.GridSearch.XGReport.RecordActivated += new EventHandler<RecordActivatedEventArgs>(this.XGReport_RecordActivated);
           }), DispatcherPriority.Background);
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void BtnIn_Click(object sender, RoutedEventArgs e)
        {
            if (this.IsPhieuht())
            {
                this.GridSearch.DSource = StartUp.GetPhieuht(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString());
                this.GridSearch.V_In((short)1);
            }
            else
            {
                if (this.txtlien.Value != null)
                {
                    int num = 1;
                    for (int int16 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value))); num <= int16; ++num)
                    {
                        this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                        this.GridSearch.V_In((short)1);
                    }
                    StartUpTrans.SetPhIn(this.DataContext as DataTable);
                }
                this.Close();
            }
        }

        private void BtnInLT_Click(object sender, RoutedEventArgs e)
        {
            if (StartUpTrans.M_IN_HOI_CK == 1 && ExMessageBox.Show(220, StartupBase.SasObj, "Có chắc chắn in tất cả các chứng từ đã được lọc ?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            if (this.IsPhieuht())
            {
                for (int index = 1; index < this.dsSource.Tables[0].Rows.Count; ++index)
                {
                    this.GridSearch.DSource = StartUp.GetPhieuht(this.dsSource.Tables[0].Rows[index]["stt_rec"].ToString());
                    this.GridSearch.V_In((short)1);
                }
            }
            else
            {
                if (this.txtlien.Value != null)
                {
                    int iRow = FrmAPCTPN1.iRow;
                    int int16 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value)));
                    for (int index1 = 1; index1 < this.dsSource.Tables[0].Rows.Count; ++index1)
                    {
                        for (int index2 = 1; index2 <= int16; ++index2)
                        {
                            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString() + "'";
                            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString() + "'";
                            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                            this.dsSource.Tables[2].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString() + "'";
                            this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                            this.GridSearch.V_In((short)1);
                        }
                    }
                    StartUpTrans.SetPhIn(this.DataContext as DataTable);
                    this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                    this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                    this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                    this.dsSource.Tables[2].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                }
                this.Close();
            }
        }

        private void GridSearch_ReportPreviewMouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            this.BtnXem_Click(sender, (RoutedEventArgs)e);
        }

        private void XGReport_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            if (this.IsPhieuht())
                this.GridSearch.DSource = StartUp.GetPhieuht(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString());
            else
                this.GridSearch.DSource = this.dsSource;
        }

        private bool IsPhieuht()
        {
            return (((DataRecord)this.GridSearch.XGReport.ActiveRecord).DataItem as DataRowView)["nhom_bc"].ToString().Trim() == "VcIn";
        }

        private void BtnXem_Click(object sender, RoutedEventArgs e)
        {
            if (this.IsPhieuht())
            {
                this.GridSearch.DSource = StartUp.GetPhieuht(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString());
                this.GridSearch.V_Xem();
            }
            else
            {
                this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                this.GridSearch.V_Xem();
                StartUpTrans.SetPhIn(this.DataContext as DataTable);
            }
        }

        private void BtnThoat_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnExport_Click(object sender, RoutedEventArgs e)
        {
            if (this.dsSource.Tables[0].DefaultView.Count != 1)
                return;
            this.GridSearch.V_XuatPdf(StartUpTrans.GetFileNameExportWithSignature(this.dsSource.Tables[0].DefaultView[0]), new WindowInteropHelper((Window)this).Handle);
        }

    }
}
