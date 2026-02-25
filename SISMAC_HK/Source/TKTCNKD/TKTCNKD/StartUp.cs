using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using SasControls.ControlLib;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using SasLib;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;
using System.Windows.Threading;

namespace TKTCNKD
{
    public class StartUp : StartupBase
    {
        public static string M_TEN_CTY = "";
        public static string M_MA_SO_THUE = "";
        public static DataTable dtGlthuetk1tt26;
        public static string K_ky_tinh_thue = "";
        public static DataSet htkkDS;
        public static string K_XML = "";
        public static string M_MST = "";
        public static int nLanbosung = 0;
        public static int _quy = 0;
        public static int _nam = 0;

        private static DataTable dtFilter = new DataTable("Filter");
        public static string M_ma_nt0 = "VND";
        private static string sMau_report = "";
        private static string _ma_dvcs = "";
        public static string TemplateFields = "";
        public static bool _Bu_tru = false;
        public static int mau_bc = 0;
        public static string Kieu_In = "2";
        public static string M_BRW_MAXIMIZE = "0";
        public static CultureInfo enusCulture = new CultureInfo("en-US");
        public static DataTable TT40CNKD01 = (DataTable)null;
        private const int RF_PROCESSMESSAGE = 41251;
        private const int RF_PROCESSWAITINGSHOW = 41254;
        private const int RF_PROCESSWAITING = 41253;
        public static DataSet dsGltctm15;
        public static DataRow drCommandInfo;
        public static DataTable dtInfo;
        private static DataTable dtGltctm15;
        private static SqlCommand cmdQuery;
        private static string[] sFieldArrays;
        public static DateTime _ngay_ct1;
        public static DateTime _ngay_ct2;
        public static string sIp_gia;
        public static string sIp_gia_nt;
        public static string sIp_tien;
        public static string sIp_tien_nt;
        public static string sIp_sl;
        public static string sNum_separator;
        public static DateTime M_ngay_ct0;
        public static SasFormBrowes.FormBrowse oBrowse;
        public static Gltctm15Loc loc;
        public static Gltctm15X view;
        public static List<XamDataGrid[]> dgw;
        public static string process_id;
        public static string host_name;
        public static SqlCommand _cmdGetData;

        public static string CNKD_TT40_CQTQL = "01_1_CNKD_TT40_CQTQL10109";
        public override void Run()
        {
            StartupBase.Namespace = "TKTCNKD";
            this.Show(StartupBase.Menu_Id);
        }

        public static string M_Ip_SL
        {
            get
            {
                return StartUp.sIp_sl;
            }
        }

        public static string M_Ip_Tien
        {
            get
            {
                return StartUp.sIp_tien;
            }
        }

        public static string M_Ip_Tien_nt
        {
            get
            {
                return StartUp.sIp_tien_nt;
            }
        }


        [DllImport("user32.dll", CharSet = CharSet.Auto, SetLastError = true)]
        public static extern int SendMessage(IntPtr hwnd, [MarshalAs(UnmanagedType.U4)] int Msg, IntPtr wParam, IntPtr lParam);

        static StartUp()
        {
            try
            {
                RemotingClient.InitClientRemoteObject(ref StartupBase.SasObj);
                DataTable dtreg = StartupBase.SasObj.GetRegInfo();
                StartUp.M_TEN_CTY = dtreg.Rows[0]["content"].ToString();
                StartUp.sIp_sl = (string)StartupBase.SasObj.GetOption("M_IP_SL");
                StartUp.sIp_tien = (string)StartupBase.SasObj.GetOption("M_IP_TIEN") + ";#";
                StartUp.sIp_tien_nt = (string)StartupBase.SasObj.GetOption("M_IP_TIEN_NT") + ";#";
                StartUp.enusCulture.NumberFormat.NumberDecimalSeparator = ".";
                StartUp.enusCulture.NumberFormat.NumberGroupSeparator = ",";
                StartUp.enusCulture.DateTimeFormat.DateSeparator = "-";
                StartUp.K_XML = StartupBase.SasObj.GetOption("K_XML").ToString();
                StartUp.CNKD_TT40_CQTQL = (string)StartupBase.SasObj.GetOption("CNKD_TT40_CQTQL").ToString().Trim();
            }
            catch (Exception ex)
            {
            }
        }

        private void Show(string id)
        {
            try
            {
                StartUp.drCommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, id);
                StartUp.M_MA_SO_THUE = (string)StartupBase.SasObj.GetOption("M_MA_THUE").ToString().Trim();
                StartUp.sNum_separator = (string)StartupBase.SasObj.GetOption("M_NUM_SEPARATOR");
                StartUp.sIp_gia = (string)StartupBase.SasObj.GetOption("M_IP_GIA");
                StartUp.sIp_gia_nt = (string)StartupBase.SasObj.GetOption("M_IP_GIA_NT");
                StartUp.M_BRW_MAXIMIZE = StartupBase.SasObj.GetOption("M_BRW_MAXIMIZE").ToString().Trim();
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.M_ma_nt0 = (string)StartupBase.SasObj.GetOption("M_MA_NT0");
                string str1 = StartupBase.SasObj.GetOption("M_TEN_GD").ToString();
                string str2 = StartupBase.SasObj.GetOption("M_TEN_KTT").ToString();
                if (StartUp.drCommandInfo == null || StartUp.drCommandInfo.ItemArray.Length == 0)
                    return;
                StartUp.process_id = Process.GetCurrentProcess().Id.ToString();
                StartUp.host_name = Environment.MachineName;
                string cmdText = "SELECT rtrim(page_order) + '. ' +title as chi_tieu,rtrim(page_order) + '. ' +title2 as chi_tieu2, page_order, page, dbf_mau, [order], field, field2, title, title2, [procedure], aolddata, aresult, f2, f3, f4, f8, report FROM TT40CNKD01 ORDER BY page_order";
                StartUp.TT40CNKD01 = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText)).Tables[0];
                StartUp.dtInfo = new DataTable("tblInfo");
                StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ct1", typeof(DateTime)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ct2", typeof(DateTime)));
                StartUp.dtInfo.Columns.AddRange(new DataColumn[2]
                {
          new DataColumn("ngay_ct3", typeof (DateTime)),
          new DataColumn("ngay_ct4", typeof (DateTime))
                });
                StartUp.dtInfo.Columns.Add("ten_gd");
                StartUp.dtInfo.Columns.Add("ten_ktt");
                StartUp.dtInfo.Columns.Add("so_trang", typeof(int));
                StartUp.dtInfo.Columns.Add("ngay_gio_in");
                StartUp.dtInfo.Columns.Add("kieu_in", typeof(int));
                StartUp.dtInfo.Columns.Add("noi_dung03");
                StartUp.dtInfo.Columns.Add("noi_dung04");
                StartUp.dtInfo.Columns.Add("noi_dung05");
                StartUp.dtInfo.Columns.Add("noi_dung06");
                StartUp.dtInfo.Columns.Add("noi_dung07");
                StartUp.dtInfo.Columns.Add("noi_dung08");
                StartUp.dtInfo.Columns.Add("noi_dung11");
                StartUp.dtInfo.Columns.Add("noi_dung12");
                StartUp.dtInfo.Columns.Add("noi_dung16");
                StartUp.dtInfo.Columns.Add("noi_dung18");
                StartUp.dtInfo.Columns.Add("noi_dung19");
                StartUp.dtFilter.Columns.AddRange(new DataColumn[2]
                {
          new DataColumn("ngay_ct1", typeof (DateTime)),
          new DataColumn("ngay_ct2", typeof (DateTime))
                });
                StartUp.dtFilter.Columns.AddRange(new DataColumn[2]
                {
          new DataColumn("ngay_ct3", typeof (DateTime)),
          new DataColumn("ngay_ct4", typeof (DateTime))
                });
                StartUp.dtFilter.Columns.AddRange(new DataColumn[1]
                {
          new DataColumn("bu_tru", typeof (bool))
                });
                StartUp.dtFilter.Columns.AddRange(new DataColumn[1]
                {
          new DataColumn("mau_bc", typeof (int))
                });
                StartUp.dtFilter.Columns.AddRange(new DataColumn[1]
                {
          new DataColumn("chon_mau", typeof (string))
                });
                StartUp.dtFilter.Rows.Add(StartUp._ngay_ct1, StartUp._ngay_ct2, null, null, StartUp._Bu_tru, 1, "TKTCNKD");
                StartUp.sFieldArrays = !(StartupBase.M_LAN == "V") ? StartUp.drCommandInfo["Ebrowse1"].ToString().Split("|".ToCharArray()) : StartUp.drCommandInfo["Vbrowse1"].ToString().Split("|".ToCharArray());
                StartUp.loc = new Gltctm15Loc();
                StartUp.loc.DisplayLanguage = StartupBase.M_LAN;
                StartUp.loc.DataContext = (object)StartUp.dtFilter;
                StartUp.loc.BindingSasObj = StartupBase.SasObj;
                StartUp.loc.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title"].ToString());
                SysFunc.LoadIcon((Window)StartUp.loc);
                if (StartupBase.M_LAN != "V")
                    StartUp.loc.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title2"].ToString());
                if (!StartUp.loc.ShowDialog())
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown(0);
                }
                else
                {
                    StartUp.sMau_report = StartUp.loc.cboChon_mau.Value.ToString().Trim();
                    StartUp._ma_dvcs = StartUp.loc.txtMaDVCS.Text.Trim();
                    //StartUp.cmdQuery = new SqlCommand(StartUp.drCommandInfo["store_proc"].ToString());
                    StartUp.cmdQuery = new SqlCommand("TKTCNKD");
                    StartUp.cmdQuery.CommandType = CommandType.StoredProcedure;
                    StartUp.cmdQuery.Parameters.Add("@Ngay_ct1", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct1;
                    StartUp.cmdQuery.Parameters.Add("@Ngay_ct2", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct2;
                    StartUp.cmdQuery.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = (StartUp._ma_dvcs + "%");
                    StartUp.cmdQuery.Parameters.Add("@Mau", SqlDbType.VarChar).Value = StartUp.sMau_report;
                    StartUp.mau_bc = int.Parse(StartUp.loc.cbmau_bc.Value.ToString());
                    StartUp.dtInfo.Rows.Add(StartUp._ngay_ct1, StartUp._ngay_ct2, StartUp._ngay_ct1, StartUp._ngay_ct2, str1, str2, 2);
                    StartUp.view = new Gltctm15X();
                    SysFunc.LoadIcon((Window)StartUp.view);
                    StartUp.view.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title"].ToString());
                    if (StartUp.M_BRW_MAXIMIZE == "1")
                        StartUp.view.WindowState = WindowState.Maximized;
                    if (StartupBase.M_LAN != "V")
                        StartUp.view.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title2"].ToString());
                    try
                    {
                        StartUp.dsGltctm15 = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);
                        StartUp.dsGltctm15.Tables[0].TableName = "Dmtk";
                        StartUp.view.Dispatcher.BeginInvoke((Delegate)new Action(() =>
                       {
                           StartUp._cmdGetData = new SqlCommand();
                           StartUp._cmdGetData.CommandType = CommandType.StoredProcedure;
                           StartUp._cmdGetData.Parameters.Add("@Ngay_ct1", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct1;
                           StartUp._cmdGetData.Parameters.Add("@Ngay_ct2", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct2;
                           StartUp._cmdGetData.Parameters.Add("@Mau", SqlDbType.VarChar).Value = StartUp.sMau_report;
                           StartUp._cmdGetData.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = (StartUp._ma_dvcs + "%");
                           StartUp._cmdGetData.Parameters.Add("@Page", SqlDbType.VarChar).Value = "";
                       }), DispatcherPriority.Background);
                        StartUp.view.ShowDialog();
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                    }
                }
            }
            catch (Exception ex)
            {
            }
        }

        public static void Refresh(string pagename)
        {
            DataRow[] _drs = StartUp.TT40CNKD01.Select("page LIKE '" + pagename + "'");
            if (_drs.Length != 1)
                return;
            ThreadPool.QueueUserWorkItem((WaitCallback)(ss =>
           {
               try
               {
                   DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);
                   StartUp.dsGltctm15.Tables[0].Rows.Clear();
                   StartUp.dsGltctm15.Tables[0].Merge(dataSet.Tables[0].Copy());
                   SqlCommand selectCommand = new SqlCommand(string.Format(_drs[0]["procedure"].ToString()), new SqlConnection(StartupBase.SasObj.DEFAULT_CONNECTION_STRING));
                   selectCommand.CommandType = CommandType.StoredProcedure;
                   selectCommand.Parameters.Add("@Ngay_ct1", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct1;
                   selectCommand.Parameters.Add("@Ngay_ct2", SqlDbType.SmallDateTime).Value = StartUp._ngay_ct2;
                   selectCommand.Parameters.Add("@Mau", SqlDbType.VarChar).Value = StartUp.sMau_report;
                   selectCommand.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = (StartUp._ma_dvcs + "%");
                   selectCommand.Parameters.Add("@Page", SqlDbType.VarChar).Value = _drs[0]["page"].ToString();
                   SqlDataAdapter sqlDataAdapter = new SqlDataAdapter(selectCommand);
                   DataTable dataTable = new DataTable();
                   sqlDataAdapter.Fill(dataTable);
                   StartUp.dsGltctm15.Tables[_drs[0]["page"].ToString().Trim()].Rows.Clear();
                   StartUp.dsGltctm15.Tables[_drs[0]["page"].ToString().Trim()].Merge(dataTable);
                   StartUp.view.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
             {
                   foreach (XamDataGrid[] xamDataGridArray in StartUp.dgw)
                   {
                       if ((ControlFunction.GetParentControl2((FrameworkElement)xamDataGridArray[0], typeof(GridLayout)) as GridLayout).Name == pagename)
                       {
                           StartUp.view.Load(xamDataGridArray);
                           break;
                       }
                   }
               }));
               }
               catch (Exception ex)
               {
                   ErrorLog.CatchMessage(ex);
               }
           }));
        }

        private void DataGrid_Loaded(object sender, RoutedEventArgs e)
        {
            BasicGridView grid = (BasicGridView)sender;
            grid.RecordsInViewChanged += (EventHandler<RecordsInViewChangedEventArgs>)((s, args) =>
           {
               for (int index = 0; index < grid.Records.Count; ++index)
               {
                   if (grid.Records[index] is DataRecord record)
                   {
                       RecordPresenter recordPresenter = RecordPresenter.FromRecord((Infragistics.Windows.DataPresenter.Record)record);
                       if (recordPresenter != null && record.RecordType == RecordType.DataRecord)
                       {
                           if ((record.DataItem as DataRowView)["bold"].ToString().Equals("1"))
                               recordPresenter.FontWeight = FontWeights.Bold;
                           else
                               recordPresenter.FontWeight = FontWeights.Normal;
                       }
                   }
               }
           });
            grid.Loaded -= new RoutedEventHandler(this.DataGrid_Loaded);
        }


        private void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);
            if (StartUp.dsGltctm15 == null || dataSet == null)
                return;
            string rowFilter = StartUp.dtGltctm15.DefaultView.RowFilter;
            DataRecord activeRecord = StartUp.oBrowse.ActiveRecord;
            int index = 0;
            if (activeRecord != null)
                index = activeRecord.Index;
            for (int count = dataSet.Tables.Count; count < StartUp.dsGltctm15.Tables.Count; ++count)
            {
                DataTable table = StartUp.dsGltctm15.Tables[count];
                StartUp.dsGltctm15.Tables.RemoveAt(count);
                dataSet.Tables.Add(table);
            }
            StartUp.dsGltctm15 = dataSet;
            StartUp.dtGltctm15 = StartUp.dsGltctm15.Tables[0];
            StartUp.oBrowse.DataGrid.DataSource = (IEnumerable)StartUp.dtGltctm15.DefaultView;
            StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
            StartUp.oBrowse.UpdateSumaryFields();
            if (index >= StartUp.oBrowse.DataGrid.Records.Count || StartUp.oBrowse.DataGrid.Records.Count <= 0)
                return;
            StartUp.oBrowse.DataGrid.ActiveRecord = StartUp.oBrowse.DataGrid.Records[index];
        }
      
        private void _browser_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.drCommandInfo["rep_file"].ToString());
            DataSet LocalDataSet = new DataSet();
            LocalDataSet.Tables.Add(StartUp.dtInfo.Copy());
            SysFunc.DSCopyWithFilter(StartUp.oBrowse.frmBrw.oBrowse, ref StartUp.dsGltctm15, "Table");
            LocalDataSet.Tables.Add(((IEnumerable<DataRow>)StartUp.dsGltctm15.Tables[0].Select("in_ck = 1")).CopyToDataTable<DataRow>());
            LocalDataSet.Tables[1].TableName = "Table";
            reportManager.Preview(LocalDataSet);
        }

        public static string FcCaption
        {
            get
            {
                return StartupBase.M_LAN == "V" ? "Ngoại tệ" : "Fc";
            }
        }

        public static string ReportTypeCaption
        {
            get
            {
                return StartupBase.M_LAN == "V" ? "Mẫu " + StartUp.M_ma_nt0 + "/Ngoại tệ" : "Report form " + StartUp.M_ma_nt0 + "/Fc";
            }
        }

        public static string NumToString(object value)
        {
            if (value is DBNull || value == null)
                value = (object)0;
            Decimal result = new Decimal(0);
            if (!Decimal.TryParse(value.ToString(), out result))
                result = new Decimal(0);
            return result < new Decimal(0) ? string.Format("({0})", (-result).ToString(StartUp.M_Ip_Tien)) : string.Format("{0}", result.ToString(StartUp.M_Ip_Tien));
        }

        public static string NumToStringFC(object value)
        {
            if (value is DBNull || value == null)
                value = (object)0;
            Decimal result = new Decimal(0);
            if (!Decimal.TryParse(value.ToString(), out result))
                result = new Decimal(0);
            return result < new Decimal(0) ? string.Format("({0})", (-result).ToString(StartUp.M_Ip_Tien_nt)) : string.Format("{0}", result.ToString(StartUp.M_Ip_Tien_nt));
        }

        public static void AddHtmlField(DataSet ds)
        {
            if (ds == null)
                return;
            foreach (DataTable table in (InternalDataCollectionBase)ds.Tables)
            {
                if (table.Columns.Contains("chi_tieu"))
                {
                    if (!table.Columns.Contains("chi_tieu_html"))
                        table.Columns.Add("chi_tieu_html");
                    foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                        row["chi_tieu_html"] = (object)StartUp.AddHtmlChar(row["chi_tieu"].ToString());
                }
                if (table.Columns.Contains("chi_tieu2"))
                {
                    if (!table.Columns.Contains("chi_tieu2_html"))
                        table.Columns.Add("chi_tieu2_html");
                    foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                        row["chi_tieu2_html"] = StartUp.AddHtmlChar(row["chi_tieu2"].ToString());
                }
                if (table.Columns.Contains("noi_dung"))
                {
                    if (!table.Columns.Contains("noi_dung_html"))
                        table.Columns.Add("noi_dung_html");
                    foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                        row["noi_dung_html"] = StartUp.AddHtmlChar(row["noi_dung"].ToString());
                }
                if (table.Columns.Contains("noi_dung2"))
                {
                    if (!table.Columns.Contains("noi_dung2_html"))
                        table.Columns.Add("noi_dung2_html");
                    foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                        row["noi_dung2_html"] = StartUp.AddHtmlChar(row["noi_dung2"].ToString());
                }
            }
        }

        public static string AddHtmlChar(string chi_tieu)
        {
            if (string.IsNullOrEmpty(chi_tieu))
                return chi_tieu;
            bool isEmpty = true;
            IEnumerable<string> strings = ((IEnumerable<char>)chi_tieu.ToCharArray()).Select<char, string>((Func<char, string>)(x =>
          {
              if ((x == ' ' || x == ' ') && isEmpty)
                  return "&nbsp;";
              isEmpty = false;
              return x.ToString();
          }));
            string str1 = "";
            foreach (string str2 in strings)
                str1 += str2;
            return str1;
        }
    }
}
