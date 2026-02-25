using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using SasFormBrowes;
using SasFormReport;
using SasVoucherLib;
using System;
using System.Linq;
using System.Collections.Generic;
using System.Data;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Threading;

namespace INCTPXE
{
    public partial class FrmIn : Form
    {
        private DataSet dsSource = new DataSet();
        private int so_dong_in = 1;
        private bool IsND51;

        public FrmIn(bool isND51)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.IsND51 = isND51;
            this.GridSearch.ReportGroupName = !isND51 ? StartUpTrans.CommandInfo["rep_file"].ToString() : StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_file"].ToString();
            this.dsSource = StartUpTrans.DsTrans.Copy();
            StartUp.GetDmnt(this.dsSource);
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_lien", typeof(int))
            {
                DefaultValue = (object)1
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_ct_goc", typeof(int))
            {
                DefaultValue = (object)0
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("ban_sao", typeof(string))
            {
                DefaultValue = (object)""
            });
            this.dsSource.Tables[1].Columns.Add(new DataColumn("tag", typeof(int))
            {
                DefaultValue = (object)0
            });
            this.dsSource.Tables[1].Columns.Add(new DataColumn("stt", typeof(string))
            {
                DefaultValue = (object)""
            });
            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            this.dsSource.Tables.Add(this.CreateTableInfo().Copy());
            this.GridSearch.DSource = this.dsSource;
            this.GridSearch.ReportPreviewMouseDoubleClick += new ControlFilterReport.MouseClick(this.GridSearch_ReportPreviewMouseDoubleClick);
            if (this.BindingSasObj.GetOption("M_LAN").ToString().Equals("V"))
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar("M_EXPORT_SIGN").ToString();
            else
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar2("M_EXPORT_SIGN").ToString();
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.Title = SysFunc.Cat_Dau(this.Title);
            this.GridSearch.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GridSearch.XGReport.RecordActivated += new EventHandler<RecordActivatedEventArgs>(this.XGReport_RecordActivated)));
            DataTable phIn = StartUpTrans.GetPhIn();
            if (phIn.Rows.Count == 0)
            {
                DataRow row = phIn.NewRow();
                row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                row["stt_rec"] = (object)this.dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim();
                row["so01"] = (object)0;
                row["so02"] = (object)this.dsSource.Tables[0].DefaultView[0]["so_lien_hd"].ToString().Trim();
                phIn.Rows.Add(row);
            }
            if (phIn.Rows.Count == 1)
                phIn.Rows[0]["so02"] = !this.IsND51 ? (object)StartUpTrans.DmctInfo["so_lien"].ToString().Trim() : (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_lien_hd"].ToString().Trim();
            this.so_dong_in = (int)Convert.ToInt16(StartUpTrans.DmctInfo["so_dong_in"]);
            this.DataContext = (object)phIn;
            this.txtctu0.Focus();
        }

        private void XGReport_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            if (this.GridSearch.XGReport.ActiveRecord == null || this.GridSearch.XGReport.ActiveRecord.RecordType != RecordType.DataRecord)
                return;
            if (((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["nd51"].ToString() == "1")
            {
                this.txtlien.IsReadOnly = true;
                this.txtlien.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_lien_hd"].ToString().Trim();
            }
            else
            {
                this.txtlien.IsReadOnly = false;
                this.txtlien.Text = StartUpTrans.DmctInfo["so_lien"].ToString().Trim();
            }
        }

        private DataTable CreateTableInfo()
        {
            DataTable dataTable = new DataTable();
            dataTable.TableName = "TableInfo";
            dataTable.Columns.Add(new DataColumn("M_Ten_CTY", typeof(string))
            {
                DefaultValue = (object)StartupBase.SasObj.GetSysvar("M_Ten_CTY").ToString()
            });
            DataRow row = dataTable.NewRow();
            dataTable.Rows.Add(row);
            return dataTable;
        }

        private void InsertRowCT(string nd51)
        {
            if (((IEnumerable<DataRow>)this.dsSource.Tables[1].DefaultView.ToTable().Select("tag = 1")).Count<DataRow>() > 0)
                return;
            string str = this.dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString();
            int num = 1;
            foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
            {
                dataRowView["stt"] = (object)num;
                ++num;
            }
            int count = this.dsSource.Tables[1].DefaultView.Count;
            if (count < this.so_dong_in)
            {
                for (int index = count; index < this.so_dong_in; ++index)
                {
                    DataRow row = this.dsSource.Tables[1].NewRow();
                    row["stt_rec"] = (object)str;
                    row["stt_rec0"] = (object)"999";
                    row["tag"] = (object)1;
                    this.dsSource.Tables[1].Rows.Add(row);
                }
            }
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            this.GridSearch.DSource = this.dsSource;
        }

        private void BtnIn_Click(object sender, RoutedEventArgs e)
        {
            if (this.GridSearch.XGReport.ActiveRecord == null)
                return;
            if (((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["report"].ToString().Trim() == "INCTPXE")
            {
                this.dsSource.Tables[0].TableName = "Table";
                this.dsSource.Tables[1].TableName = "Table1";
            }
            else
            {
                this.dsSource.Tables[0].TableName = "TablePH";
                this.dsSource.Tables[1].TableName = "TableCT";
            }
            if (this.txtlien.Value != null)
            {
                int int16_1 = (int)Convert.ToInt16(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sl_in"]);
                DataRowView dataItem = (this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView;
                string nd51 = dataItem["nd51"].ToString();
                if (nd51 == "1" && int16_1 > 0)
                {
                    if (ExMessageBox.Show(1140, StartupBase.SasObj, "Hóa đơn đã được in, có muốn in lại hay không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                        return;
                    FrmLogin frmLogin = new FrmLogin();
                    frmLogin.ShowDialog();
                    if (!frmLogin.IsLogined)
                        return;
                }
                int num = 1;
                int result1 = 0;
                int result2 = 0;
                int int32 = Convert.ToInt32(StartUpTrans.GetSo_lien((DataRecord)this.GridSearch.XGReport.ActiveRecord, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()));
                int.TryParse(this.dsSource.Tables[0].DefaultView[0]["so_lien_hd"].ToString(), out result1);
                int.TryParse(StartUpTrans.DmctInfo["so_lien_xac_minh"].ToString(), out result2);
                if (int32 > result1)
                    this.dsSource.Tables[0].DefaultView[0]["ban_sao"] = (object)"BẢN SAO";
                for (int int16_2 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value))); num <= int16_2; ++num)
                {
                    this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)num;
                    if (int32 <= result1)
                        this.dsSource.Tables[0].DefaultView[0]["ban_sao"] = num > int32 && num <= result1 ? (object)"" : (object)"BẢN SAO";
                    this.InsertRowCT(nd51);
                    this.GridSearch.V_In((short)1, result2 >= num && string.IsNullOrEmpty(this.dsSource.Tables[0].DefaultView[0]["ban_sao"].ToString()));
                }
                if (nd51 == "1" && this.GridSearch.PrintSuccess)
                {
                    string stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    StartUpTrans.UpdateSl_in(stt_rec, dataItem["id"].ToString(), this.txtlien.Text);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sl_in"] = StartUpTrans.GetSl_in(stt_rec);
                }
                StartUpTrans.SetPhIn(this.DataContext as DataTable);
            }
            this.Close();
        }

        private void BtnInLT_Click(object sender, RoutedEventArgs e)
        {
            if (this.GridSearch.XGReport.ActiveRecord == null)
                return;
            if (((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["report"].ToString().Trim() == "INCTPXE")
            {
                this.dsSource.Tables[0].TableName = "Table";
                this.dsSource.Tables[1].TableName = "Table1";
            }
            else
            {
                this.dsSource.Tables[0].TableName = "TablePH";
                this.dsSource.Tables[1].TableName = "TableCT";
            }
            DataRowView dataItem = (this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView;
            string nd51 = dataItem["nd51"].ToString();
            if (StartUp.IsQLHD && nd51 == "1")
            {
                int num1 = (int)ExMessageBox.Show(1145, StartupBase.SasObj, "Có chứng từ thuộc mẫu hóa đơn tự in, không in liên tục được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                if (StartupBase.SasObj.GetOption("M_IN_HOI_CK").ToString() == "1" && ExMessageBox.Show(1150, StartupBase.SasObj, "Có chắc chắn in tất cả các chứng từ đã được lọc?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
                {
                    List<int> intList = new List<int>();
                    if (this.txtlien.Value != null)
                    {
                        int iRow = FrmINCTPXE.iRow;
                        bool flag = false;
                        int int16_1 = (int)Convert.ToInt16(Math.Ceiling(Convert.ToDouble(this.txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value)));
                        int result1 = 0;
                        int.TryParse(StartUpTrans.DmctInfo["so_lien_xac_minh"].ToString(), out result1);
                        for (int index1 = 1; index1 < this.dsSource.Tables[0].Rows.Count; ++index1)
                        {
                            for (int index2 = 1; index2 <= int16_1; ++index2)
                            {
                                string stt_rec = this.dsSource.Tables[0].Rows[index1]["stt_rec"].ToString();
                                this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
                                this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
                                this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                                if (index2 == 1)
                                    intList.Add(Convert.ToInt32(StartUpTrans.GetSo_lien((DataRecord)this.GridSearch.XGReport.ActiveRecord, stt_rec)));
                                if (this.dsSource.Tables[0].Rows[index1]["status"].ToString() != "3")
                                {
                                    int num2 = intList[index1 - 1];
                                    int result2 = 0;
                                    int.TryParse(this.dsSource.Tables[0].DefaultView[0]["so_lien_hd"].ToString(), out result2);
                                    this.dsSource.Tables[0].DefaultView[0]["ban_sao"] = num2 <= result2 ? (index2 > num2 && index2 <= result2 ? (object)"" : (object)"BẢN SAO") : (object)"BẢN SAO";
                                    this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)int16_1;
                                    int int16_2 = (int)Convert.ToInt16(StartUpTrans.DsTrans.Tables[0].Rows[index1]["sl_in"]);
                                    if (nd51 == "1" && int16_2 > 0 && !flag)
                                    {
                                        if (ExMessageBox.Show(1155, StartupBase.SasObj, "Hóa đơn đã được in, có muốn in lại hay không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                                            return;
                                        FrmLogin frmLogin = new FrmLogin();
                                        frmLogin.ShowDialog();
                                        if (!frmLogin.IsLogined)
                                            return;
                                        flag = true;
                                    }
                                    this.InsertRowCT(nd51);
                                    this.GridSearch.V_In((short)1, result1 >= index2 && string.IsNullOrEmpty(this.dsSource.Tables[0].DefaultView[0]["ban_sao"].ToString()));
                                    if (nd51 == "1" && index2 == 1 && this.GridSearch.PrintSuccess)
                                    {
                                        StartUpTrans.UpdateSl_in(stt_rec, dataItem["id"].ToString(), this.txtlien.Text);
                                        StartUpTrans.DsTrans.Tables[0].Rows[index1]["sl_in"] = StartUpTrans.GetSl_in(stt_rec);
                                    }
                                }
                            }
                        }
                        this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                        this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                        this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                        StartUpTrans.SetPhIn(this.DataContext as DataTable);
                    }
                }
                this.Close();
            }
        }

        private void BtnXem_Click(object sender, RoutedEventArgs e)
        {
            if (this.GridSearch.XGReport.ActiveRecord == null)
                return;
            if (((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["report"].ToString().Trim() == "INCTPXE")
            {
                this.dsSource.Tables[0].TableName = "Table";
                this.dsSource.Tables[1].TableName = "Table1";
            }
            else
            {
                this.dsSource.Tables[0].TableName = "TablePH";
                this.dsSource.Tables[1].TableName = "TableCT";
            }
            this.View();
        }

        private void View()
        {
            string nd51 = ((this.GridSearch.XGReport.ActiveRecord as DataRecord).DataItem as DataRowView)["nd51"].ToString();
            if (Convert.ToInt32(StartUpTrans.GetSo_lien((DataRecord)this.GridSearch.XGReport.ActiveRecord, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())) > 0)
                this.dsSource.Tables[0].DefaultView[0]["ban_sao"] = (object)"BẢN SAO";
            this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
            this.InsertRowCT(nd51);
            StartUpTrans.SetPhIn(this.DataContext as DataTable);
            this.GridSearch.V_Xem();
        }

        private void InsertSubRow()
        {
            int num = 1;
            foreach (DataRowView dataRowView in this.dsSource.Tables[1].DefaultView)
            {
                dataRowView["stt"] = (object)num;
                ++num;
            }
            this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void GridSearch_ReportPreviewMouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            this.View();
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
