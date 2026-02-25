using Infragistics.Windows.Controls;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Globalization;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;

namespace Glthuetk1TT80
{
    public class StartUp : StartupBase
    {
        public static DataTable dtFilter = new DataTable("Filter");
        public static string M_ma_nt0 = "VND";
        public static int nLanbosung = 0;
        public static string M_MST = "";
        public static string M_NTT = "";       
        public static string M_DIA_CHI = "Liên hệ với SiS VIỆT NAM để biết thêm chi tiết";
        private static string M_DIA_CHI2 = "Liên hệ với SiS VIỆT NAM để biết thêm chi tiết";
        public static string M_TINH_THANH = "";
        public static string M_QUAN_HUYEN = "";
        public static string M_PHONE = "";
        public static string M_FAX = "";
        public static string M_EMAIL = "";
        public static string K_XML = "";
        public static DataSet htkkDS = null;
        private int nmau_bc = 0;
        private static DataSet dsGlthuetk1TT80;
        private static DataRow drCommandInfo;
        private SasFormBrowes.FormBrowse oBrowse;
        private SasFormBrowes.FormBrowse oBrowse1;
        private static DataTable dtInfo;
        public static DataTable dtGlthuetk1TT80;
        public static DataTable TT88PL43;
        private static SqlCommand cmdQuery;
        private static string[] sFieldArrays;
        public static int Nam1;
        public static int Ky1;
        public static int Nam2;
        public static int Ky2;
        public static DateTime M_ngay_ct0;
        public static string Ip_gia;
        public static string Ip_gia_nt;
        public static string Ip_tien;
        public static string Ip_tien_nt;
        public static string Ip_sl;

        public override void Run()
        {
            StartupBase.Namespace = "Glthuetk1TT80";
            this.Show(StartupBase.Menu_Id);
        }

        public static string TemplateFields { get; set; }

        private void Show(string id)
        {
            StartUp.drCommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, id);
            StartUp.TemplateFields = !(StartupBase.M_LAN == "V") ? StartUp.drCommandInfo["Ebrowse1"].ToString().Split("|".ToCharArray())[1] : StartUp.drCommandInfo["Vbrowse1"].ToString().Split("|".ToCharArray())[1];
            StartUp.M_ngay_ct0 = Convert.ToDateTime(StartupBase.SasObj.GetSysvar("M_NGAY_KY1"));
            StartUp.M_ma_nt0 = (string)StartupBase.SasObj.GetOption("M_MA_NT0");
            string str1 = StartUp.M_NTT=  StartupBase.SasObj.GetOption("M_TEN_GD").ToString();
            string str2 = StartupBase.SasObj.GetOption("M_TEN_KTT").ToString();
            StartUp.M_MST = StartupBase.SasObj.GetOption("M_MA_THUE").ToString();
            try
            {
                DataTable regInfo = StartupBase.SasObj.GetRegInfo();
                StartUp.M_DIA_CHI = regInfo.Rows[5]["content"].ToString();
                StartUp.M_DIA_CHI2 = regInfo.Rows[6]["content"].ToString();
            }
            catch (Exception ex)
            {
                Debug.WriteLine(ex.Message);
            }
            StartUp.M_TINH_THANH = StartupBase.SasObj.GetOption("M_TINH_THANH").ToString();
            StartUp.M_QUAN_HUYEN = StartupBase.SasObj.GetOption("M_QUAN_HUYEN").ToString();
            StartUp.M_PHONE = StartupBase.SasObj.GetOption("M_PHONE").ToString();
            StartUp.M_FAX = StartupBase.SasObj.GetOption("M_FAX").ToString();
            StartUp.M_EMAIL = StartupBase.SasObj.GetOption("M_EMAIL").ToString();
            StartUp.K_XML = StartupBase.SasObj.GetOption("K_XML").ToString();
            StartUp.Ip_gia = (string)StartupBase.SasObj.GetOption("M_IP_GIA");
            StartUp.Ip_gia_nt = (string)StartupBase.SasObj.GetOption("M_IP_GIA_NT");
            StartUp.Ip_tien = (string)StartupBase.SasObj.GetOption("M_IP_TIEN");
            StartUp.Ip_tien_nt = (string)StartupBase.SasObj.GetOption("M_IP_TIEN_NT");
            StartUp.Ip_sl = (string)StartupBase.SasObj.GetOption("M_IP_SL");
            if (StartUp.drCommandInfo == null || StartUp.drCommandInfo.ItemArray.Length == 0)
                return;
            StartUp.dtInfo = new DataTable("tblInfo");
            StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ctbd", typeof(DateTime)));
            StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ct", typeof(DateTime)));
            StartUp.dtInfo.Columns.Add("ten_gd");
            StartUp.dtInfo.Columns.Add("ten_ktt");
            StartUp.dtInfo.Columns.Add("bosunglan");
            StartUp.dtInfo.Columns.Add("M_MST");
            StartUp.dtInfo.Columns.Add("M_DIA_CHI");
            StartUp.dtInfo.Columns.Add("M_DIA_CHI2");
            StartUp.dtInfo.Columns.Add("M_TINH_THANH");
            StartUp.dtInfo.Columns.Add("M_QUAN_HUYEN");
            StartUp.dtInfo.Columns.Add("M_PHONE");
            StartUp.dtInfo.Columns.Add("M_FAX");
            StartUp.dtInfo.Columns.Add("M_EMAIL");
            StartUp.dtFilter = new DataTable("Filter");
            StartUp.dtFilter.Columns.Add("ky1", typeof(int));
            StartUp.dtFilter.Columns.Add("nam1", typeof(int));
            StartUp.dtFilter.Columns.Add("ky2", typeof(int));
            StartUp.dtFilter.Columns.Add("nam2", typeof(int));
            StartUp.dtFilter.Columns.Add("mau_bc", typeof(int));
            StartUp.dtFilter.Columns.Add("quy", typeof(int)); 
            StartUp.dtFilter.Columns.Add("loaitkquy", typeof(bool));
            StartUp.dtFilter.Columns.Add("loaitkthang", typeof(bool));
            StartUp.dtFilter.Columns.Add("kyKKhai", typeof(string));
            StartUp.dtFilter.Columns.Add("KKhaiTungay", typeof(DateTime));
            StartUp.dtFilter.Columns.Add("KKhaiDenngay", typeof(DateTime));
            int month1;
            int month2 = month1 = 1;
            DateTime dateTime1 = new DateTime(DateTime.Now.Year, DateTime.Now.Month, month1);
            DateTime dateTime2 = dateTime1;
            try
            {
                object sysVar1 = StartupBase.SasObj.GetSysvar("M_THANG1");
                object sysVar2 = StartupBase.SasObj.GetSysvar("M_THANG2");
                month2 = sysVar1.ToString() == "" ? DateTime.Now.Month : (int)Convert.ToInt16(sysVar1);
                month1 = sysVar2.ToString() == "" ? DateTime.Now.Month : (int)Convert.ToInt16(sysVar2);
                dateTime1 = new DateTime(DateTime.Now.Year, month2, 1);
                dateTime2 = new DateTime(DateTime.Now.Year, month1, 1);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            StartUp.dtFilter.Rows.Add((object)DateTime.Now.Month, (object)DateTime.Now.Year, (object)DateTime.Now.Month, (object)DateTime.Now.Year, (object)1, (object)1,  false, true);
            Glthuetk1nALoc glthuetk1nAloc = new Glthuetk1nALoc();
            glthuetk1nAloc.DisplayLanguage = StartupBase.M_LAN;
            glthuetk1nAloc.DataContext = (object)StartUp.dtFilter;
            glthuetk1nAloc.BindingSasObj = StartupBase.SasObj;
            glthuetk1nAloc.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title"].ToString());
            if (StartupBase.M_LAN != "V")
                glthuetk1nAloc.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title2"].ToString());
            SysFunc.LoadIcon((Window)glthuetk1nAloc);
            if (!glthuetk1nAloc.ShowDialog())
            {
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown(0);
            }
            else
            {
                StartUp.Ky1 = (int)StartUp.dtFilter.Rows[0]["ky1"];
                StartUp.Nam1 = (int)StartUp.dtFilter.Rows[0]["nam2"];
                StartUp.Ky2 = (int)StartUp.dtFilter.Rows[0]["ky2"];
                StartUp.Nam2 = (int)StartUp.dtFilter.Rows[0]["nam2"];
                StartUp.cmdQuery = new SqlCommand(StartUp.drCommandInfo["store_proc"].ToString());
                StartUp.cmdQuery.CommandType = CommandType.StoredProcedure;
                StartUp.cmdQuery.Parameters.Add("@ReCall", SqlDbType.VarChar).Value = (object)"*";
                StartUp.cmdQuery.Parameters.Add("@Period1", SqlDbType.Int).Value = (object)StartUp.Ky1;
                StartUp.cmdQuery.Parameters.Add("@Year1", SqlDbType.Int).Value = (object)StartUp.Nam1;
                StartUp.cmdQuery.Parameters.Add("@Period2", SqlDbType.Int).Value = (object)StartUp.Ky2;
                StartUp.cmdQuery.Parameters.Add("@Year2", SqlDbType.Int).Value = (object)StartUp.Nam2;
                StartUp.cmdQuery.Parameters.Add("@Ma_Dvcs", SqlDbType.VarChar).Value = (object)glthuetk1nAloc.txtMaDVCS.Text.Trim();
                if (glthuetk1nAloc.AdvanceFilter != null && glthuetk1nAloc.AdvanceFilter.Length > 0 && glthuetk1nAloc.AdvanceFilter.IndexOf("1=1") == -1)
                    StartUp.cmdQuery.Parameters.Add("@Advance", SqlDbType.VarChar).Value = (object)glthuetk1nAloc.AdvanceFilter;
                StartUp.dsGlthuetk1TT80 = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);

                string sql = "Exec htkkpl43 " + StartUp.Nam1 + "," + StartUp.Nam2 + "," + StartUp.Ky1 + "," + StartUp.Ky2 + "";
                TT88PL43 = StartupBase.SasObj.ExcuteReader(new SqlCommand(sql)).Tables[0];

                if (StartUp.dsGlthuetk1TT80 == null || StartUp.dsGlthuetk1TT80.Tables.Count == 0)
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown(0);
                }
                else
                {
                    StartUp.dtGlthuetk1TT80 = StartUp.dsGlthuetk1TT80.Tables[0];
                    StartUp.dsGlthuetk1TT80.Tables.Add(StartUp.dtFilter);
                    DateTime dateTime3 = NgayTC.StartOfPeriod(StartUp.Nam1, StartUp.Ky1);
                    DateTime dateTime4 = NgayTC.EndOfPeriod(StartUp.Nam2, StartUp.Ky2);
                    StartUp.dtInfo.Rows.Add((object)dateTime3, (object)dateTime4, (object)str1, (object)str2, (object)StartUp.nLanbosung, (object)StartUp.M_MST, (object)StartUp.M_DIA_CHI, (object)StartUp.M_DIA_CHI2, (object)StartUp.M_TINH_THANH, (object)StartUp.M_QUAN_HUYEN, (object)StartUp.M_PHONE, (object)StartUp.M_FAX, (object)StartUp.M_EMAIL);
                    this.nmau_bc = 0;
                    StartUp.sFieldArrays = !(StartupBase.M_LAN == "V") ? (this.nmau_bc != 0 ? StartUp.drCommandInfo["Ebrowse2"].ToString().Split("|".ToCharArray()) : StartUp.drCommandInfo["Ebrowse1"].ToString().Split("|".ToCharArray())) : (this.nmau_bc != 0 ? StartUp.drCommandInfo["Vbrowse2"].ToString().Split("|".ToCharArray()) : StartUp.drCommandInfo["Vbrowse1"].ToString().Split("|".ToCharArray()));
                    string sFieldArray = StartUp.sFieldArrays[0];
                    this.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, StartUp.dtGlthuetk1TT80.DefaultView, sFieldArray);
                    this.oBrowse.F3 += new SasFormBrowes.FormBrowse.GridKeyUp_F3(this.oBrowse_F3);
                    this.oBrowse.F4 += new SasFormBrowes.FormBrowse.GridKeyUp_F4(this.oBrowse_F4);
                    this.oBrowse.F5 += new SasFormBrowes.FormBrowse.GridKeyUp_F5(this.oBrowse_F5);
                    this.oBrowse.F7 += new SasFormBrowes.FormBrowse.GridKeyUp_F7(this.oBrowse_F7);
                    this.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(this.oBrowse_CTRL_R);
                    this.oBrowse.frmBrw.PreviewKeyDown += new KeyEventHandler(this.frmBrw_PreviewKeyDown);
                    this.oBrowse.DataGrid.FieldLayoutInitialized += new EventHandler<FieldLayoutInitializedEventArgs>(this.DataGrid_FieldLayoutInitialized);
                    this.oBrowse.DataGrid.RecordActivated += new EventHandler<RecordActivatedEventArgs>(this.DataGrid_RecordActivated);
                    this.oBrowse.DataGrid.Loaded += new RoutedEventHandler(this.DataGrid_Loaded);
                    this.oBrowse.DataGrid.DefaultFieldLayout.RecordFilters["in_ck"].Conditions.Add((ICondition)new ComparisonCondition(ComparisonOperator.Equals, (object)1));
                    object name = this.oBrowse.frmBrw.ToolBar.FindName("tbReport");
                    Debug.WriteLine(name, "tbReport");
                    if (name != null)
                    {
                        ToolBar toolBar = name as ToolBar;
                        ToolBarButton toolBarButton = new ToolBarButton();
                        toolBarButton.BorderBrush = (Brush)Brushes.Transparent;
                        toolBarButton.Name = "btnF4";
                        toolBarButton.Text = "Xuất XML";
                        toolBarButton.ToolTip = (object)"F4";
                        toolBarButton.ImagePath = "Images\\AddNew.png";
                        toolBarButton.Click += new RoutedEventHandler(this.exportXml_Click);
                        toolBar.Items.Insert(2, (object)toolBarButton);
                        (toolBar.Items[3] as ToolBarButton).Text = "Tính";
                        ToolBarButton toolBarButton1 = new ToolBarButton();
                        toolBarButton1.BorderBrush = (Brush)Brushes.Transparent;
                        toolBarButton1.Name = "btnF6";
                        toolBarButton1.Text = "PL 43-101";
                        toolBarButton1.ToolTip = (object)"F6";
                        toolBarButton1.ImagePath = "Images\\AddNew.png";
                        toolBarButton1.Click += new RoutedEventHandler(this.PL43);
                        toolBar.Items.Insert(4, (object)toolBarButton1);
                    }
                    SysFunc.LoadIcon((Window)this.oBrowse.frmBrw);
                    this.oBrowse.frmBrw.DisplayLanguage = StartupBase.M_LAN;
                    this.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title"].ToString().Trim());
                    if (StartupBase.M_LAN != "V")
                        this.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Title2"].ToString().Trim());
                    this.oBrowse.frmBrw.LanguageID = "Glthuetk1TT156Browse";
                    this.oBrowse.ShowDialog();
                }
            }
        }
        private void PL43(object sender, RoutedEventArgs e)
        {
            this.oBrowse_PL43((object)null, (EventArgs)null);
        }
        private void oBrowse_PL43(object sender, EventArgs e)
        {
            string str = "stt:50:h=STT;ma_vt:150:h=Mã vật tư;ten_vt:150:h=Tên vật tư;tien:120:h=Gt trước thuế:N0:S;thue10:150:h=Thuế suất theo quy định;thue8:150:h=Thuế suất sau giảm;tien_gt:120:h=Thuế được giảm:N0:S";           
            this.oBrowse1 = new SasFormBrowes.FormBrowse(StartupBase.SasObj, TT88PL43.DefaultView, str);
            this.oBrowse1.frmBrw.DisplayLanguage = StartupBase.M_LAN;
            this.oBrowse1.frmBrw.Title = StartUp.M_LAN.Equals("V") ? "Tờ khai thuế  01/GTGT TT88" : "VAT declaration sheet";
            this.oBrowse1.frmBrw.LanguageID = "Glthuetk1PL43Browse";
            this.oBrowse1.ShowDialog();
        }
        private void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            if (this.oBrowse.DataGrid.Records.Count > 0)
            {
                this.oBrowse.DataGrid.ActiveRecord = (Record)(this.oBrowse.DataGrid.Records[0] as DataRecord);
                this.oBrowse.DataGrid.Focus();
            }
            int index = 0;
            if (this.oBrowse.DataGrid.ActiveRecord != null)
                index = this.oBrowse.DataGrid.ActiveRecord.Index;
            StartUp.cmdQuery.Parameters["@ReCall"].Value = (object)"*";
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);
            if (StartUp.dsGlthuetk1TT80 == null || dataSet == null)
                return;
            StartUp.dsGlthuetk1TT80 = dataSet;
            StartUp.dtGlthuetk1TT80 = StartUp.dsGlthuetk1TT80.Tables[0];
            this.oBrowse.DataGrid.DataSource = (IEnumerable)StartUp.dtGlthuetk1TT80.DefaultView;
            if (index < this.oBrowse.DataGrid.Records.Count && this.oBrowse.DataGrid.Records.Count > 0)
                this.oBrowse.DataGrid.ActiveRecord = this.oBrowse.DataGrid.Records[index];
            this.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
            this.oBrowse.UpdateSumaryFields();
        }

        private void exportXml_Click(object sender, RoutedEventArgs e)
        {
            this.oBrowse_F4((object)null, (EventArgs)null);
        }

        private void oBrowse_F4(object sender, EventArgs e)
        {
            Glthuetk1nAF4 glthuetk1nAf4 = new Glthuetk1nAF4();
            if (StartupBase.M_LAN == "V")
                glthuetk1nAf4.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Bar"].ToString().Trim());
            else
                glthuetk1nAf4.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Bar2"].ToString().Trim());
            glthuetk1nAf4.ShowDialog();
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
                       RecordPresenter recordPresenter = RecordPresenter.FromRecord((Record)record);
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

        private void DataGrid_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
        }

        private void oBrowse_F3(object sender, EventArgs e)
        {
            if (this.oBrowse.ActiveRecord == null)
                return;
            DataRecord activeRecord = this.oBrowse.ActiveRecord;
            DataTable dataTable = StartUp.dtGlthuetk1TT80.Clone();
            dataTable.Rows.Add((activeRecord.DataItem as DataRowView).Row.ItemArray);
            Glthuetk1nAF3 glthuetk1nAf3 = new Glthuetk1nAF3();
            if (StartupBase.M_LAN != "V")
            {
                glthuetk1nAf3.Title = "Edit";
                dataTable.Rows[0]["chi_tieu"] = dataTable.Rows[0]["chi_tieu2"];
            }
            glthuetk1nAf3.DataContext = (object)dataTable;
            if (!glthuetk1nAf3.ShowDialog())
                return;
            this.UpdateTax(dataTable.Rows[0]);
            (activeRecord.DataItem as DataRowView).Row.ItemArray = dataTable.Rows[0].ItemArray;
        }

        private void UpdateTax(DataRow dataRow)
        {
            CultureInfo currentCulture = Thread.CurrentThread.CurrentCulture;
            Thread.CurrentThread.CurrentCulture = new CultureInfo("en-US");
            object obj1 = dataRow["chi_tieu"];
            object obj2 = dataRow["ds"];
            object obj3 = dataRow["ds_nt"];
            object obj4 = dataRow["thue"];
            object obj5 = dataRow["thue_nt"];
            object obj6 = dataRow["stt"];
            object obj7 = dataRow["ma_so"];
            if (obj2 == null || obj2 is DBNull)
                obj2 = (object)0;
            if (obj3 == null || obj3 is DBNull)
                obj3 = (object)0;
            if (obj4 == null || obj4 is DBNull)
                obj4 = (object)0;
            if (obj5 == null || obj5 is DBNull)
                obj5 = (object)0;
            string str = string.Format("UPDATE Ctthuetk1tt26 SET chi_tieu = N'{8}', ds = {0}, ds_nt = {1}, thue = {2}, thue_nt = {3} WHERE nam = {4} AND ky = {5} AND stt = {6} AND ma_so = '{7}'", obj2, obj3, obj4, obj5, (object)StartUp.Nam2, (object)StartUp.Ky2, obj6, obj7, obj1);
            Debug.WriteLine(str);
            StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(str));
            Thread.CurrentThread.CurrentCulture = currentCulture;
        }

        private void frmBrw_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.Control)
            {
                if (Keyboard.IsKeyDown(Key.A))
                    this.SelectAll(true);
                if (Keyboard.IsKeyDown(Key.U))
                    this.SelectAll(false);
            }
            if (Keyboard.Modifiers != ModifierKeys.None || !Keyboard.IsKeyDown(Key.Space))
                return;
            this.SelectEntry();
        }

        private void oBrowse_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.drCommandInfo["rep_file"].ToString());
            DataSet datasetreport = new DataSet();
            StartUp.dtGlthuetk1TT80.AcceptChanges();
            datasetreport.Tables.Add(StartUp.dtInfo.Copy());
            datasetreport.Tables.Add(StartUp.dtGlthuetk1TT80.DefaultView.ToTable());
            SysFunc.DSCopyWithFilter(this.oBrowse.frmBrw.oBrowse, ref datasetreport, 1);
            reportManager.Preview(datasetreport);
        }

        private void oBrowse_F5(object sender, EventArgs e)
        {
            if (this.oBrowse.DataGrid.ActiveCell != null)
                this.oBrowse.DataGrid.ActiveCell.EndEditMode();
            if (this.oBrowse.DataGrid.ActiveRecord != null)
                (this.oBrowse.DataGrid.ActiveRecord as DataRecord).Update();
            int index = this.oBrowse.DataGrid.ActiveRecord.Index;
            DataRow[] dataRowArray = StartUp.dtGlthuetk1TT80.Select("tag = true");
            if (!((IEnumerable<DataRow>)dataRowArray).Any<DataRow>())
            {
                if (this.oBrowse.DataGrid.Records.Count <= 0)
                    return;
                this.oBrowse.DataGrid.ActiveRecord = this.oBrowse.DataGrid.Records[this.oBrowse.DataGrid.Records.Count - 1];
            }
            else
            {
                string str = "";
                foreach (DataRow dataRow in dataRowArray)
                    str = str + "," + ((long)dataRow["recno"]).ToString("000");
                string message = str.Substring(1);
                Debug.WriteLine(message);
                StartUp.cmdQuery.Parameters["@ReCall"].Value = (object)message;
                DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmdQuery);
                if (StartUp.dsGlthuetk1TT80 == null || dataSet == null)
                {
                    if (this.oBrowse.DataGrid.Records.Count <= 0)
                        return;
                    this.oBrowse.DataGrid.ActiveRecord = this.oBrowse.DataGrid.Records[this.oBrowse.DataGrid.Records.Count - 1];
                }
                else
                {
                    StartUp.dsGlthuetk1TT80 = dataSet;
                    StartUp.dtGlthuetk1TT80 = StartUp.dsGlthuetk1TT80.Tables[0];
                    this.oBrowse.DataGrid.DataSource = (IEnumerable)StartUp.dtGlthuetk1TT80.DefaultView;
                    if (this.oBrowse.DataGrid.Records.Count > 0)
                        this.oBrowse.DataGrid.ActiveRecord = this.oBrowse.DataGrid.Records[this.oBrowse.DataGrid.Records.Count - 1];
                    this.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                    this.oBrowse.UpdateSumaryFields();
                }
            }
        }

        private void DataGrid_FieldLayoutInitialized(object sender, FieldLayoutInitializedEventArgs e)
        {
            Field field = this.oBrowse.DataGrid.FieldLayouts[0].Fields["tag"];
            field.Settings.EditAsType = typeof(bool);
            field.Settings.EditorType = typeof(XamCheckEditor);
            field.Settings.AllowEdit = new bool?(true);
        }

        private void SelectEntry()
        {
            if (!(this.oBrowse.DataGrid.ActiveRecord is DataRecord activeRecord) || activeRecord.RecordType != RecordType.DataRecord)
                return;
            Cell cell = activeRecord.Cells["tag"];
            if (cell.Value == null || cell.Value is DBNull)
                cell.Value = (object)false;
            else
                cell.Value = (object)!(bool)cell.Value;
        }

        private void SelectAll(bool tag)
        {
            for (int index = 0; index < this.oBrowse.DataGrid.Records.Count; ++index)
            {
                DataRecord record = this.oBrowse.DataGrid.Records[index] as DataRecord;
                record.Cells[nameof(tag)].Value = (object)tag;
                record.Cells[nameof(tag)].EndEditMode();
                record.Update();
            }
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

        public static string Bu_tru0
        {
            get
            {
                return StartupBase.M_LAN == "V" ? "Không" : "No";
            }
        }

        public static string Bu_tru1
        {
            get
            {
                return StartupBase.M_LAN == "V" ? "Có" : "Yes";
            }
        }

        public static void Verify(DataTable data, string fieldList)
        {
            if (data == null || data.Columns.Count == 0 || (fieldList == null || fieldList.Length == 0))
                return;
            DataColumnCollection columns = data.Columns;
            foreach (string str in fieldList.Split(";".ToCharArray()))
            {
                string[] strArray = str.Split(":".ToCharArray());
                if (!columns.Contains(strArray[0]))
                    Debug.WriteLine(string.Format("Column {0} is invalid.", (object)strArray[0]));
            }
        }

        [ValueConversion(typeof(string), typeof(bool))]
        private class KindConvrter : IValueConverter
        {
            public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
            {
                return value == null || value is DBNull ? (object)false : (object)(value.ToString().Trim() != "2");
            }

            public object ConvertBack(
              object value,
              Type targetType,
              object parameter,
              CultureInfo culture)
            {
                return value == null || value is DBNull ? (object)"0" : (object)value.ToString();
            }
        }
    }
}
