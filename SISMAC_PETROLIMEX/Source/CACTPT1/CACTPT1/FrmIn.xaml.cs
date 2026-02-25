using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using SasVoucherLib;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Markup;
using System.Windows.Threading;

namespace CACTPT1
{
    public partial class FrmIn : Form
    {
        private DataSet dsSource;

        public FrmIn()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.GridSearch.ReportGroupName = StartUpTrans.CommandInfo["rep_file"].ToString();
            this.dsSource = StartUpTrans.DsTrans.Copy();
            StartUp.GetDmnt(this.dsSource);
            StartUp.CreateTableInfo(this.dsSource);
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_lien", typeof(int))
            {
                DefaultValue = (object)1
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_lienQD1548", typeof(int))
            {
                DefaultValue = (object)1
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("so_ct_goc", typeof(int))
            {
                DefaultValue = (object)0
            });
            this.dsSource.Tables[0].Columns.Add(new DataColumn("dien_giai_ct_goc", typeof(string))
            {
                DefaultValue = (object)""
            });
            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'";
            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
            this.UpdateTenTKVN_EN();
            this.GridSearch.DSource = this.dsSource;
            this.GridSearch.ReportPreviewMouseDoubleClick += new ControlFilterReport.MouseClick(this.GridSearch_ReportPreviewMouseDoubleClick);
            if (this.BindingSasObj.GetOption("M_LAN").ToString().Equals("V"))
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar("M_EXPORT_SIGN").ToString();
            else
                this.btnExport.Content = (object)this.BindingSasObj.GetSysvar2("M_EXPORT_SIGN").ToString();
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

        private void UpdateTenTKVN_EN()
        {
            string str1 = "ct41";
            if (StartUpTrans.Ma_ct != "PT1")
                str1 = "ct51";
            string str2 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim();
            SqlCommand cmd = new SqlCommand("select tk_i, ten_tk as ten_tk_i, ten_tk2 as ten_tk_i2  from " + str1 + " a, dmtk b where a.tk_i=tk and stt_rec= '" + str2 + "'");
            DataTable dataTable1 = new DataTable();
            DataTable dataTable2 = DataProvider.FillCommand(StartupBase.SasObj, cmd).Tables[0].Copy();
            for (int index1 = 0; index1 < dataTable2.Rows.Count; ++index1)
            {
                for (int index2 = 0; index2 < this.dsSource.Tables[1].Rows.Count; ++index2)
                {
                    if (this.dsSource.Tables[1].Rows[index2]["tk_i"].ToString().Trim().Equals(dataTable2.Rows[index1]["tk_i"].ToString().Trim()))
                    {
                        this.dsSource.Tables[1].Rows[index2]["ten_tk_i"] = dataTable2.Rows[index1]["ten_tk_i"];
                        this.dsSource.Tables[1].Rows[index2]["ten_tk_i2"] = dataTable2.Rows[index1]["ten_tk_i2"];
                    }
                }
            }
            this.dsSource.Tables[1].AcceptChanges();
        }

        private void AddtbPsNo()
        {
            var source = this.dsSource.Tables[1].DefaultView.ToTable().AsEnumerable().GroupBy<DataRow, string>((Func<DataRow, string>)(o => o.Field<string>("tk_i"))).Select(g =>
            {
                var data = new
                {
                    TK = g.Key,
                    Tien_nt = g.Sum<DataRow>((Func<DataRow, Decimal?>)(p => p.Field<Decimal?>("tien_nt"))),
                    Tien = g.Sum<DataRow>((Func<DataRow, Decimal?>)(p => p.Field<Decimal?>("tien")))
                };
                return data;
            });
            DataTable table = this.dsSource.Tables[1].Clone();
            table.TableName = "TablePsNo";
            if (source.ToArray().Length > 0)
            {
                foreach (var data in source)
                {
                    DataRow row = table.NewRow();
                    row["tk_i"] = (object)data.TK;
                    row["tien_nt"] = (object)data.Tien_nt;
                    row["tien"] = (object)data.Tien;
                    table.Rows.Add(row);
                }
            }
            if (this.dsSource.Tables.Contains("TablePsNo"))
                this.dsSource.Tables.Remove("TablePsNo");
            this.dsSource.Tables.Add(table);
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
                    row["gc01"] = (object)"";
                    row["so02"] = StartUpTrans.DmctInfo["so_lien"] == DBNull.Value ? (object)1 : StartUpTrans.DmctInfo["so_lien"];
                    phIn.Rows.Add(row);
                }
                this.DataContext = (object)phIn;
                this.AddTbTkPs(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim());
                this.txtdiengiaict0.Focus();
                this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
               {
                   if (this.GridSearch.XGReport != null)
                       this.GridSearch.XGReport.RecordActivated += new EventHandler<RecordActivatedEventArgs>(this.XGReport_RecordActivated);
                   this.XGReport_RecordActivated((object)null, (RecordActivatedEventArgs)null);
               }), DispatcherPriority.Background);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void AddTbTkPs(string sttrec)
        {
            string str = "ct41";
            if (StartUpTrans.Ma_ct != "PT1")
                str = "ct51";
            SqlCommand cmd = new SqlCommand("select tk_i as tk,MIN(stt_rec0) as stt_rec0, case when abs(sum(tien_tt))> 0 then sum(tien_tt) else sum(tien) end as tien, sum(tien_nt) as tien_nt from " + str + " where stt_rec='" + sttrec + "' group by tk_i order by stt_rec0");
            DataTable dataTable = new DataTable();
            DataTable table = DataProvider.FillCommand(StartupBase.SasObj, cmd).Tables[0].Copy();
            table.TableName = "tbTaiKhoanPS";
            if (this.dsSource.Tables.Contains("tbTaiKhoanPS"))
            {
                this.dsSource.Tables["tbTaiKhoanPS"].Clear();
                foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                    this.dsSource.Tables["tbTaiKhoanPS"].Rows.Add(row.ItemArray);
            }
            else
                this.dsSource.Tables.Add(table);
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
                this.GridSearch.V_In((short)1);
            }
            else
            {
                if (this.txtlien.Value != null)
                {
                    int num1 = 1;
                    int num2 = 1;
                    this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
                    this.dsSource.Tables[0].DefaultView[0]["dien_giai_ct_goc"] = (object)this.txtdiengiaict0.Text;
                    int int16 = (int)Convert.ToInt16((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value);
                    int num3 = (int)Convert.ToInt16(this.txtlien.Text) % int16 <= 0 ? (int)Convert.ToInt16(this.txtlien.Text) / int16 : (int)Convert.ToInt16(this.txtlien.Text) / int16 + 1;
                    this.AddTbTkPs(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim());
                    while (num1 <= num3)
                    {
                        this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)num1;
                        this.dsSource.Tables[0].DefaultView[0]["so_lienQD1548"] = (object)num2;
                        this.AddtbPsNo();
                        this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                        this.GridSearch.V_In((short)1);
                        ++num1;
                        num2 += 2;
                    }
                    StartUpTrans.SetPhIn(this.DataContext as DataTable);
                }
                this.Close();
            }
        }

        private void BtnInLT_Click(object sender, RoutedEventArgs e)
        {
            if (StartUpTrans.M_IN_HOI_CK == 1 && ExMessageBox.Show(995, StartupBase.SasObj, "Có chắc chắn in tất cả các chứng từ đã được lọc ?", "SASERP 20 .NET", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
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
                int num1 = 1;
                if (this.txtlien.Value != null)
                {
                    int iRow = FrmCACTPT1.iRow;
                    this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
                    this.dsSource.Tables[0].DefaultView[0]["dien_giai_ct_goc"] = (object)this.txtdiengiaict0.Text;

                    int int16 = Convert.ToInt16(Math.Ceiling(Convert.ToDouble(txtlien.Text) / Convert.ToDouble((this.GridSearch.XGReport.ActiveRecord as DataRecord).Cells["so_lien"].Value)));
                    int num2 = (int)Convert.ToInt16(this.txtlien.Text) % int16 <= 0 ? (int)Convert.ToInt16(this.txtlien.Text) / int16 : (int)Convert.ToInt16(this.txtlien.Text) / int16 + 1;
                    
                    for (int index = 1; index < this.dsSource.Tables[0].Rows.Count; ++index)
                    {
                        num1 = 1;
                        int num3 = 1;
                        while (num1 <= num2)
                        {
                            this.dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index]["stt_rec"].ToString() + "'";
                            this.dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + this.dsSource.Tables[0].Rows[index]["stt_rec"].ToString() + "'";
                            this.dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                            this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)num1;
                            this.dsSource.Tables[0].DefaultView[0]["so_lienQD1548"] = (object)num3;
                            this.AddTbTkPs(this.dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim());
                            this.AddtbPsNo(); 
                            this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                            this.GridSearch.V_In((short)1);
                            ++num1;
                            num3 += 2;
                        }
                    }
                    StartUpTrans.SetPhIn(this.DataContext as DataTable);
                    StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[iRow]["stt_rec"].ToString() + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
                }
                this.Close();
            }
        }

        private void GridSearch_ReportPreviewMouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            this.BtnXem_Click(sender, (RoutedEventArgs)e);
        }

        private void BtnXem_Click(object sender, RoutedEventArgs e)
        {
            if (this.IsPhieuht())
            {
                this.GridSearch.V_Xem();
            }
            else
            {
                this.dsSource.Tables[0].DefaultView[0]["so_ct_goc"] = (object)this.txtctu0.Text;
                this.dsSource.Tables[0].DefaultView[0]["dien_giai_ct_goc"] = (object)this.txtdiengiaict0.Text;
                this.dsSource.Tables[0].DefaultView[0]["so_lien"] = (object)1;
                this.AddTbTkPs(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim());
                this.AddtbPsNo();
                this.GridSearch.InsertSubRow(StartUpTrans.Ma_ct, 1);
                this.GridSearch.V_Xem();
                StartUpTrans.SetPhIn(this.DataContext as DataTable);
            }
        }

        private void BtnThoat_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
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

        private void txtlien_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtlien.SelectAll();
        }

        private void txtctu0_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtctu0.SelectAll();
        }

        private void btnExport_Click(object sender, RoutedEventArgs e)
        {
            if (this.dsSource.Tables[0].DefaultView.Count != 1)
                return;
            this.GridSearch.V_XuatPdf(StartUpTrans.GetFileNameExportWithSignature(this.dsSource.Tables[0].DefaultView[0]), new WindowInteropHelper((Window)this).Handle);
        }
        public string GetFilePDFName(DataRow dr)
        {
            string text = "";
            text = string.Format("{0}_{1}_{2}", Convert.ToDateTime(dr["ngay_ct"]).ToString("yyyyMMdd"), dr["ma_qs"].ToString().Trim(), dr["so_ct"].ToString().Trim());
            return SysFunc.DeleteSpecialCharacter(StartupBase.SasObj, text);
        }

        public void ExportPDT_LT(int _loai)
        {
            bool flag = false;
            string text = "";
            IntPtr handle = new WindowInteropHelper((Window)(object)this).Handle;
            if (!Checker.IsValidUnit2Print(GridSearch.DSource))
            {
                ExMessageBox.Show(54321, StartupBase.SasObj, "Chứng từ không thuộc đơn vị hiện thời!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }
            Record activeRecord = ((DataPresenterBase)GridSearch.XGReport).ActiveRecord;
            //DataRowView dataRowView = (activeRecord as DataRecord).DataItem as DataRowView;
            if (StartupBase.SasObj.GetOption("M_IN_HOI_CK").ToString() == "1" && ExMessageBox.Show(4002, StartupBase.SasObj, "Có chắc chắn xuất PDF tất cả các chứng từ đã được lọc?", "SISERPSME 2024", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
            {
                using (System.Windows.Forms.FolderBrowserDialog folderBrowserDialog = new System.Windows.Forms.FolderBrowserDialog())
                {
                    folderBrowserDialog.RootFolder = Environment.SpecialFolder.MyComputer;
                    System.Windows.Forms.DialogResult dialogResult = folderBrowserDialog.ShowDialog();
                    if (dialogResult == System.Windows.Forms.DialogResult.OK)
                    {
                        if (_loai == 1)
                        {
                            GridSearch.KhoitaoXuatPdf_LT();
                        }
                        text = folderBrowserDialog.SelectedPath;
                        for (int i = 1; i < dsSource.Tables[0].Rows.Count; i++)
                        {
                            if (dsSource.Tables[0].Rows[i]["status"].ToString() == "3")
                            {
                                continue;
                            }
                            string sttlst = dsSource.Tables[0].Rows[i]["stt_rec"].ToString();
                            string filePDFName = GetFilePDFName(dsSource.Tables[0].Rows[i]);
                            dsSource.Tables[0].Rows[i]["so_ct_goc"] = (object)this.txtctu0.Text;
                            dsSource.Tables[0].Rows[i]["dien_giai_ct_goc"] = (object)this.txtdiengiaict0.Text;
                            dsSource.Tables[0].AcceptChanges();
                            int num = 1;
                            int num2 = 1;
                            int num3 = 1;
                            int num4 = 1;
                            if (this.txtlien.Value != null)
                            {
                                int iRow = FrmCACTPT1.iRow;
                                double num5 = Convert.ToDouble(this.txtlien.Value);
                                num4 = Convert.ToInt32(Math.Ceiling(num5 / Convert.ToDouble((activeRecord as DataRecord).Cells["so_lien"].Value)));
                                num3 = ((Convert.ToInt32(this.txtlien.Value) % num4 <= 0) ? (Convert.ToInt32(this.txtlien.Value) / num4) : (Convert.ToInt32(this.txtlien.Value) / num4 + 1));
                                num = 1;
                                num2 = 1;
                                while (num <= num3)
                                {
                                    dsSource.Tables[0].DefaultView.RowFilter = "stt_rec= '" + dsSource.Tables[0].Rows[i]["stt_rec"].ToString() + "'";
                                    dsSource.Tables[1].DefaultView.RowFilter = "stt_rec= '" + dsSource.Tables[0].Rows[i]["stt_rec"].ToString() + "'";
                                    dsSource.Tables[1].DefaultView.Sort = "stt_rec0";
                                    dsSource.Tables[0].DefaultView[0]["so_lien"] = num;
                                    dsSource.Tables[0].DefaultView[0]["so_lienQD1548"] = num2;
                                    AddTbTkPs(dsSource.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim());
                                    AddtbPsNo();
                                    num++;
                                    num2 += 2;
                                }
                            }
                            GridSearch.DSource = dsSource;
                            GridSearch.V_XuatPdf_LT(text, filePDFName, handle, _loai);
                        }
                        flag = true;
                        if (_loai == 1)
                        {
                            string filePDFName1 = string.Format("{0}_{1}_{2}", DateTime.Now.ToString("yyyyMMddHHmmss"), dsSource.Tables[0].DefaultView[0]["ma_qs"].ToString().Trim(), dsSource.Tables[0].DefaultView[0]["ma_ct"].ToString().Trim());
                            string _filename = text + "\\" + filePDFName1 + ".pdf";
                            GridSearch.MergeReport_LT(_filename);
                        }
                        StartUpTrans.SetPhIn(base.DataContext as DataTable);
                    }
                }
            }
            if (flag && ExMessageBox.Show(3901, StartupBase.SasObj, "Chương trình đã thực hiện xong, có muốn mở thư mục chứa tệp PDF?", "SISERPSME 2024", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
            {
                Process.Start(text);
            }
        }
        private void Btnpdflt_Click(object sender, RoutedEventArgs e)
        {
            int _gopfile = string.IsNullOrEmpty(StartupBase.SasObj.GetOption("M_EXPORT_LT").ToString()) ? 0 : int.Parse(StartupBase.SasObj.GetOption("M_EXPORT_LT").ToString());
            ExportPDT_LT(_gopfile);
        }
    }
}
