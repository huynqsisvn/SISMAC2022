using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;

namespace ZCCP_N3
{
    internal class StartUp : StartupBase
    {
        public static DataSet DataSourceReport = new DataSet();
        public static string procedure_name = "";
        private static int KindStyleReport = -1;
        public static string Filter = "";
        private static FrmLoc _frmSearch;
        private static SasFormBrowes.FormBrowse oBrowse;
        public static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static string M_IP_TIEN;
        private static string M_IP_TIEN_NT;
        private static SqlCommand cmd;
        public static object Ngay_ct1;
        public static object Ngay_ct2;
        public static string[] strstore;

        public override void Run()
        {
            StartupBase.Namespace = "ZCCP_N3";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartupBase.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
                StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
                if (StartUp.CommandInfo == null)
                    return;
                StartUp.strstore = StartUp.CommandInfo["store_proc"].ToString().Split('|');
                StartUp.procedure_name = StartUp.strstore[0];
                StartUp._frmSearch = new FrmLoc();
                StartUp._frmSearch.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmSearch.ShowDialog();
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
          string condition)
        {
            try
            {
                StartUp.Ngay_ct1 = string.IsNullOrEmpty(StartDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)StartDate);
                StartUp.Ngay_ct2 = string.IsNullOrEmpty(EndDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)EndDate);
                StartUp.Filter = condition;
                DataSet dataSet = new DataSet();
                DataTable dataTable = new DataTable();
                if (isFirstLoad)
                {
                    StartUp.cmd = new SqlCommand();
                    StartUp.cmd.CommandText = "Exec [dbo]." + StartUp.procedure_name + " @StartDate, @EndDate, @Condition";
                    StartUp.cmd.Parameters.Add("@StartDate", SqlDbType.VarChar).Value = StartUp.Ngay_ct1;
                    StartUp.cmd.Parameters.Add("@EndDate", SqlDbType.VarChar).Value = StartUp.Ngay_ct2;
                    StartUp.cmd.Parameters.Add("@Condition", SqlDbType.NVarChar).Value = (object)condition;
                    DataTable table = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                    table.TableName = "Table";
                    StartUp.DataSourceReport.Tables.Add(table);
                    string tableShow = StartUp.GetTableShow(false);
                    StartUp.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, table.DefaultView, tableShow);
                    StartUp.oBrowse.F7 += (SasFormBrowes.FormBrowse.GridKeyUp_F7)((s, e) =>
                   {
                       ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString(), StartUp.KindStyleReport);
                       SysFunc.DSCopyWithFilter(StartUp.oBrowse.frmBrw.oBrowse, ref StartUp.DataSourceReport, "tbDetail");
                       reportManager.Preview(StartUp.DataSourceReport);
                       SysFunc.ResetFilter(ref StartUp.DataSourceReport, "tbDetail");
                   });
                    StartUp.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                    StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                }
                else
                {
                    DataTable table = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                    table.TableName = "Table";
                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)table.DefaultView;
                    StartUp.DataSourceReport.Tables.Remove("tbDetail");
                    StartUp.DataSourceReport.Tables.Add(table);
                    StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                    StartUp.oBrowse.UpdateSumaryFields();
                }
                if (!isFirstLoad)
                    return;
                StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp.oBrowse.frmBrw.LanguageID = "ZCCP_N3_1";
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
            StartUp.CallGridVouchers(false, StartUp._frmSearch.TxtStartDateTime.Value, StartUp._frmSearch.TxtEndDateTime.Value, StartUp._frmSearch.GetFilter());
        }

        private static string GetTableShow(bool isDetail)
        {
            string[] strArray;
            switch (StartupBase.M_LAN)
            {
                case "V":
                    strArray = StartUp.CommandInfo["Vbrowse1"].ToString().Split('|');
                    break;
                default:
                    strArray = StartUp.CommandInfo["ebrowse1"].ToString().Split('|');
                    break;
            }
            return isDetail ? strArray[1] : strArray[0];
        }
    }
}
