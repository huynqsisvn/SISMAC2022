using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;

namespace GLBK1_3
{
    public class StartUp : StartupBase
    {
        public static DataSet DataSourceReport = new DataSet();
        private static int KindStyleReport = -1;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmLoc _frmSearch;
        private static SasFormBrowes.FormBrowse oBrowse;
        private static DataRow CommandInfo;
        private static SqlCommand cmd;

        public override void Run()
        {
            string mConnectString = StartupBase.SasObj.M_ConnectString;
            StartupBase.Namespace = "GLBK1_3";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(40, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                {
                    StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                    StartUp._frmSearch = new FrmLoc();
                    StartUp._frmSearch.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["bar"].ToString());
                    if (StartupBase.M_LAN != "V")
                        StartUp._frmSearch.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["bar2"].ToString());
                    StartUp._frmSearch.ShowDialog();
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static void CallGridVouchers(
          bool isFirstLoad,
          object StartDate,
          object EndDate,
          string filter,
          bool KindReport,
          string loai_ps,
          string groupby,
          string taikhoan)
        {
            try
            {
                if (isFirstLoad)
                {
                    StartUp.cmd = new SqlCommand();
                    StartUp.cmd.CommandText = "Exec " + StartUp.CommandInfo["store_proc"] + " @StartDate , @EndDate , @tk,@Condition,@groupby";
                    StartUp.cmd.Parameters.Add("@StartDate", SqlDbType.VarChar).Value = string.IsNullOrEmpty(StartDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)StartDate);
                    StartUp.cmd.Parameters.Add("@EndDate", SqlDbType.VarChar).Value = string.IsNullOrEmpty(EndDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)EndDate);
                    StartUp.cmd.Parameters.Add("@tk", SqlDbType.NVarChar).Value = (object)taikhoan;
                    StartUp.cmd.Parameters.Add("@Condition", SqlDbType.NVarChar).Value = (object)filter;
                    StartUp.cmd.Parameters.Add("@groupby",SqlDbType.NVarChar).Value = (object)groupby;
                    //DataTable table = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                    //table.TableName = "tbDetail";
                    DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                    DataTable table = dataSet.Tables[0].Copy();
                    table.TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(table);
                    DataTable table2 = dataSet.Tables[1].Copy();
                    table2.TableName = "tbTotal";
                    StartUp.DataSourceReport.Tables.Add(table2);
                    StartUp.KindStyleReport = KindReport ? 1 : 2;
                    StartUp.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, table.DefaultView, StartUp.GetTableShow(StartUp.KindStyleReport));
                    StartUp.oBrowse.F7 += new SasFormBrowes.FormBrowse.GridKeyUp_F7(StartUp.oBrowse_F7);
                    StartUp.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                    StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                    StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["bar"].ToString());
                    if (StartupBase.M_LAN != "V")
                        StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["bar2"].ToString());
                }
                else
                {
                    StartUp.DataSourceReport.Tables.Remove("tbDetail");
                    StartUp.DataSourceReport.Tables.Remove("tbTotal");
                    DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                    DataTable table = dataSet.Tables[0].Copy();
                    table.TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(table);
                    DataTable table2 = dataSet.Tables[1].Copy();
                    table2.TableName = "tbTotal";
                    StartUp.DataSourceReport.Tables.Add(table2);
                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)table.DefaultView;
                    StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                    StartUp.oBrowse.UpdateSumaryFields();
                    GC.Collect();
                    int num = (int)GC.WaitForFullGCComplete();
                }
                if (loai_ps == "1")
                {
                    int index1 = StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields.IndexOf("ps_co");
                    if (index1 >= 0)
                        StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields[index1].Visibility = Visibility.Collapsed;
                    int index2 = StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields.IndexOf("ps_co_nt");
                    if (index2 >= 0)
                        StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields[index2].Visibility = Visibility.Collapsed;
                }
                else if (loai_ps == "2")
                {
                    int index1 = StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields.IndexOf("ps_no");
                    int index2 = StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields.IndexOf("ps_no_nt");
                    if (index1 >= 0)
                        StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields[index1].Visibility = Visibility.Collapsed;
                    if (index2 >= 0)
                        StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields[index2].Visibility = Visibility.Collapsed;
                }
                if (!isFirstLoad)
                    return;
                StartUp.oBrowse.frmBrw.LanguageID = "GLBK1Browse";
                StartUp.oBrowse.ShowDialog();
                StartUp._frmSearch.Close();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            bool KindReport = true;
            if (StartUp._frmSearch.cbmau_bc.Value.ToString().Equals("1"))
                KindReport = false;
            StartUp.CallGridVouchers(false, StartUp._frmSearch.TxtStartDateTime.Value, StartUp._frmSearch.TxtEndDateTime.Value, StartUp._frmSearch.GetFilter(), KindReport,StartUp._frmSearch.txtPS.Text,StartUp._frmSearch.txtKieubb.Text,StartUp._frmSearch.txtTK.Text);
        }

        private static void oBrowse_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString(), StartUp.KindStyleReport);
            SysFunc.DSCopyWithFilter(StartUp.oBrowse.frmBrw.oBrowse, ref StartUp.DataSourceReport, "tbDetail");
            reportManager.Preview(StartUp.DataSourceReport);
            SysFunc.ResetFilter(ref StartUp.DataSourceReport, "tbDetail");
        }

        public static string GetTableShow(int KindReport)
        {
            string empty = string.Empty;
            switch (StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper())
            {
                case "V":
                    switch (KindReport)
                    {
                        case 1:
                            empty = StartUp.CommandInfo["Vbrowse1"].ToString();
                            break;
                        case 2:
                            empty = StartUp.CommandInfo["Vbrowse2"].ToString();
                            break;
                    }
                    break;
                default:
                    switch (KindReport)
                    {
                        case 1:
                            empty = StartUp.CommandInfo["Ebrowse1"].ToString();
                            break;
                        case 2:
                            empty = StartUp.CommandInfo["Ebrowse2"].ToString();
                            break;
                    }
                    break;
            }
            return empty;
        }
    }
}
