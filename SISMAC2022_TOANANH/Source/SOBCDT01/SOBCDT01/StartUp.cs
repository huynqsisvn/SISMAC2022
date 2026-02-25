using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Linq;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;

namespace SOBCDT01
{
    public class StartUp : StartupBase
    {
        public static DataSet DataSourceReport = new DataSet();
        private static SqlCommand cmd1 = new SqlCommand();
        private static SqlCommand cmd = new SqlCommand();
        public static string parameter = "";
        public static DataTable dtInfo;
        private static SasFormBrowes.FormBrowse oBrowse;
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FormLoc _frmLoc;
        public static DataTable tbDetail = (DataTable)null;
        public override void Run()
        {
            StartupBase.Namespace = "SOBCDT01";
            try
            {
                DateTime now1 = DateTime.Now;
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.dtInfo = new DataTable();
                StartUp.dtInfo.TableName = "TbInfo";
                StartUp.dtInfo.Columns.Add("StartDate");
                StartUp.dtInfo.Columns.Add("EndDate");
                StartUp.dtInfo.Rows.Add(DateTime.Now.Date, DateTime.Now.Date);

                StartupBase.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                if (StartUp.CommandInfo == null)
                    return;
                StartUp.parameter = StartUp.CommandInfo["parameter"].ToString();
                StartUp._frmLoc = new FormLoc();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                DateTime now2 = DateTime.Now;
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static Decimal ToDec(object value)
        {
            return value == null || value == DBNull.Value ? new Decimal(0) : Convert.ToDecimal(value);
        }

        public static void QueryData(
          bool isFirstLoad,
          object StartDate,
          object EndDate,
          string filter)
        {
            try
            {
                if (isFirstLoad)
                {
                    StartUp.cmd = new SqlCommand();
                    StartUp.cmd.CommandText = "Exec " + StartUp.CommandInfo["store_proc"].ToString().Split('|')[0] + " @StartDate,@EndDate,@Condition";
                    StartUp.cmd.Parameters.Add("@StartDate", SqlDbType.NVarChar).Value = string.IsNullOrEmpty(StartDate.ToString()) ? "" : string.Format("{0:yyyyMMdd}", (DateTime)StartDate); 
                    StartUp.cmd.Parameters.Add("@EndDate", SqlDbType.NVarChar).Value = string.IsNullOrEmpty(EndDate.ToString()) ? "" : string.Format("{0:yyyyMMdd}", (DateTime)EndDate);
                    StartUp.cmd.Parameters.Add("@Condition", SqlDbType.NVarChar).Value = filter;
                    StartUp.tbDetail = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                    StartUp.tbDetail.TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(StartUp.tbDetail);
                    StartUp.DataSourceReport.Tables.Add(StartUp.dtInfo);
                    StartUp.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, StartUp.tbDetail.DefaultView, StartUp.GetTableShow());
                    StartUp.oBrowse.F7 += new SasFormBrowes.FormBrowse.GridKeyUp_F7(StartUp.oBrowse_F7);
                    StartUp.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                    StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                    StartUp.oBrowse.frmBrw.Title = StartupBase.M_LAN.Equals("V") ? SysFunc.Cat_Dau(StartUp.CommandInfo["bar"].ToString()) : SysFunc.Cat_Dau(StartUp.CommandInfo["bar2"].ToString());
                }
                else
                {
                    StartUp.DataSourceReport.Tables.Remove("tbDetail");
                    StartUp.tbDetail = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                    StartUp.tbDetail.TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(StartUp.tbDetail);
                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)StartUp.tbDetail.DefaultView;
                    StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                    StartUp.oBrowse.UpdateSumaryFields();
                }

                if (!isFirstLoad)
                    return;
                StartUp.oBrowse.frmBrw.LanguageID = "SOBCDT01_Brw";
                StartUp.oBrowse.ShowDialog();
                StartUp._frmLoc.Close();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            string filter = StartUp._frmLoc.GetFilter();
            StartUp.QueryData(false, StartUp._frmLoc.TxtStartDateTime.Value, StartUp._frmLoc.TxtEndDateTime.Value, filter);
        }
        private static void oBrowse_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString());
            SysFunc.DSCopyWithFilter(StartUp.oBrowse.frmBrw.oBrowse, ref StartUp.DataSourceReport, "tbDetail");
            reportManager.Preview(StartUp.DataSourceReport);
        }

        public static string GetTableShow()
        {
            string empty = string.Empty;
            switch (StartupBase.M_LAN.ToUpper())
            {
                case "V":
                    string[] strArray1 = StartUp.CommandInfo["Vbrowse1"].ToString().Split('|');
                    empty = strArray1[0];
                    break;
                default:
                    string[] strArray2 = StartUp.CommandInfo["Ebrowse1"].ToString().Split('|');
                    empty = strArray2[0];
                    break;
            }
            return empty;
        }
    }
}
