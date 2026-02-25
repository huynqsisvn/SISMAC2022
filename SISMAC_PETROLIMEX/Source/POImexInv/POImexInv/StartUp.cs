using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using POImexInv.Componentes;
using SasControls;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SmImexInv;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace POImexInv
{
    public class StartUp : StartupBase
    {
        public static FormBrowse obrowse = (FormBrowse)null;
        public static FormBrowse obrowseBKCT = (FormBrowse)null;
        private static string strBrowseBKCT = "";
        private static SqlCommand sqlcmdBKCT;
        public static ActionTask currActionTask = ActionTask.None;
        private static string Title = "";
        public static DataTable _tableFields = (DataTable)null;
        public static string TempPath = Path.GetTempPath();
        public static DataTable dmtthaihd = (DataTable)null;
        private static string Parameter = "";
        public static string Ma_dvcs = "";
        private static DataRow CommandInfo = (DataRow)null;
        private string[] Err_notFields = "stt_rec_kt;ma_ct_kt;ngay_ct_kt;ma_qs_kt;so_ct_kt".Split(';');
        public static DateTime? Ngay_ct1;
        public static DateTime? Ngay_ct2;
        public static string So_ct1;
        public static string So_ct2;
        public static string Ma_ct = "";
        private static FrmLoc frmLoc = null;

        private static string[] CanChangeValueFields;
        public static string m_tk_no = "";
        public static string m_tk_co = "";
        public static string m_ma_qs_pc = "";
        public static string m_ma_qs_pna = "";
        public static string m_ma_qs_pn1 = "";
        public static string m_ma_kho_pna = "";
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;


        public override void Run()
        {
            StartupBase.Namespace = "POImexInv";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.CommandInfo == null)
                    return;

                StartUp.CanChangeValueFields = "ma_kh,ma_vt".Split(',');
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
                StartUp.Parameter = StartUp.CommandInfo["parameter"].ToString().Trim();
                StartUp.dmtthaihd = StartupBase.SasObj.ExcuteReader(new SqlCommand("SELECT * FROM dmtthaihd ORDER BY stt")).Tables[0];
                StartUp.Ma_dvcs = StartupBase.SasObj.M_ma_dvcs.Trim();
                StartUp.Ma_ct = "HDV";
                string strbrw;
                if (StartupBase.M_LAN.Equals("V"))
                {
                    strbrw = StartUp.CommandInfo["Vbrowse1"].ToString().Trim();
                    StartUp.Title = StartUp.CommandInfo["bar"].ToString();
                }
                else
                {
                    strbrw = StartUp.CommandInfo["ebrowse1"].ToString().Trim();
                    StartUp.Title = StartUp.CommandInfo["bar2"].ToString();
                }

                string str = this.AdjectStrBrw(strbrw);
                StartUp.Title = SysFunc.Cat_Dau(StartUp.Title);
                StartUp.obrowse = new FormBrowse();
                FrmLoc frmLoc = new FrmLoc();
                bool? nullable = frmLoc.ShowDialog();
                bool flag = true;
                if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                    return;
                if (frmLoc.txtNgay_ct1.Value != null)
                    StartUp.Ngay_ct1 = new DateTime?((DateTime)frmLoc.txtNgay_ct1.Value);
                if (frmLoc.txtNgay_ct1.Value != null)
                    StartUp.Ngay_ct2 = new DateTime?((DateTime)frmLoc.txtNgay_ct2.Value);
                StartUp.So_ct1 = frmLoc.txtSo_ct1.Text.Trim();
                StartUp.So_ct2 = frmLoc.txtSo_ct2.Text.Trim();
                StartUp.Ma_dvcs = frmLoc.txtMa_dvcs.Text.Trim();


                DataTable table = StartUp.LoadData().Tables[0];

                //StartUp.obrowse.ObrowseView = table.DefaultView;
                //StartUp.obrowse.BrowseFields = str;
                //StartUp.obrowse.InitFormBrowse();

                StartUp.obrowse = new FormBrowse(StartupBase.SasObj, table.DefaultView, str);
                StartUp.obrowse.frmBrw.Title = StartUp.Title;
                StartUp.obrowse.F7 += new FormBrowse.GridKeyUp_F7(this.Obrowse_F7);
                StartUp.obrowse.frmBrw.PreviewKeyDown += new KeyEventHandler(this.FrmBrw_PreviewKeyDown);
                StartUp.obrowse.DataGrid.FieldLayoutInitialized += new EventHandler<FieldLayoutInitializedEventArgs>(StartUp.DataGrid_FieldLayoutInitialized);
                StartUp.obrowse.DataGrid.GroupByAreaLocation = GroupByAreaLocation.None;
                StartUp.obrowse.SetRowColorByTag("ss", "0", Colors.Black, false);
                StartUp.obrowse.SetRowColorByTag("ss", "1", Colors.Red, false);
                if (StartUp.Parameter == "Err")
                {
                    this.InitErrToolbar();
                }
                else
                {
                    this.InitToolbar();
                }
                StartUp.obrowse.frmBrw.LanguageID = "POImexInv_brw";
                StartUp.obrowse.ShowDialog();
                Application.Current.Shutdown();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }
        private string AdjectStrBrw(string strbrw)
        {
            if (StartUp.Parameter != "Err")
                return strbrw;
            return string.Join(";", ((IEnumerable<string>)strbrw.Split(';')).Where<string>((System.Func<string, bool>)(x =>
            {
                string col = x.Split(':')[0];
                return !((IEnumerable<string>)this.Err_notFields).Any<string>((System.Func<string, bool>)(c => c == col));
            })).ToArray<string>());
        }

        private static void DataGrid_FieldLayoutInitialized(
          object sender,
          FieldLayoutInitializedEventArgs e)
        {
            if (StartUp.Parameter == "Err")
                return;
        }


        private static string GetId_hd()
        {
            if (StartUp.obrowse.ActiveRecord == null)
                return "";
            return (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString().Trim();
        }

        private void Obrowse_F7(object sender, EventArgs e)
        {
            string idHd = StartUp.GetId_hd();
            if (idHd == "")
                return;
            string fileName = Hddv.DownloadFile(idHd, "2");
            if (string.IsNullOrEmpty(fileName))
            {
                int num = (int)ExMessageBox.Show(7001, StartupBase.SasObj, "Tệp in không tồn tại!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
                Process.Start(fileName);
        }

        private static void SetToolbarFocus()
        {
            ToolBar name = StartUp.obrowse.frmBrw.ToolBar.FindName("tbReport") as ToolBar;
            if (name == null)
                return;
           SasControls.ToolBarButton btn = name.Items[0] as SasControls.ToolBarButton;
            StartUp.obrowse.frmBrw.ToolBar.Focus();
            name.Dispatcher.BeginInvoke((Delegate)new Action(() => btn.Focus()), DispatcherPriority.Background);
        }

        private void FrmBrw_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None)
            {
                switch (e.Key)
                {
                    case Key.Space:
                        this.SelectOne();
                        break;
                    case Key.F2:
                        this.btnView_Click((object)null, (RoutedEventArgs)null);
                        break;
                    case Key.F4:
                        this.btnNote_Click((object)null, (RoutedEventArgs)null);
                        break;
                    case Key.F8:
                        this.btnXoa_Click((object)null, (RoutedEventArgs)null);
                        break;
                }
            }
            if (Keyboard.Modifiers != ModifierKeys.Control)
                return;
            switch (e.Key)
            {
                case Key.A:
                    this.SelectAll(true);
                    break;
                case Key.U:
                    this.SelectAll(false);
                    break;
            }
        }

        private void SelectAll(bool tag)
        {
            if (StartUp.obrowse.DataGrid.Records.Count == 0)
                return;
            foreach (DataRecord filteredInDataRecord in StartUp.obrowse.DataGrid.RecordManager.GetFilteredInDataRecords())
                (filteredInDataRecord.DataItem as DataRowView)["chon"] = (object)tag;
        }

        private void SelectOne()
        {
            if (StartUp.obrowse.DataGrid.ActiveRecord == null)
                return;
            DataRecord activeRecord = StartUp.obrowse.DataGrid.ActiveRecord as DataRecord;
            if (activeRecord == null || activeRecord.DataItem == null || activeRecord is FilterRecord)
                return;
            DataRowView dataItem = activeRecord.DataItem as DataRowView;
            bool flag = (bool)dataItem["chon"];
            dataItem["chon"] = (object)!flag;
        }

        private void InitToolbar()
        {
            PrintToolBar toolBar = StartUp.obrowse.frmBrw.ToolBar;
            ToolBar name1 = toolBar.FindName("tbReport") as ToolBar;
            if (name1 == null)
                return;
            SasControls.ToolBarButton toolBarButton1 = new SasControls.ToolBarButton();
            toolBarButton1.Text = "Ghi chú";
            toolBarButton1.Text2 = "Note";
            toolBarButton1.Name = "btnNote";
            toolBarButton1.ToolTip = "F4";
            toolBarButton1.ImagePath = "Images\\AddNew.png";
            toolBarButton1.BorderBrush = (Brush)null;
            toolBarButton1.IsEnabled = StartUp.obrowse.ObrowseView.Count > 0;
            toolBarButton1.Click += new RoutedEventHandler(this.btnNote_Click);
            SasControls.ToolBarButton toolBarButton2 = new SasControls.ToolBarButton();
            toolBarButton2.Text = "Xem";
            toolBarButton2.Text2 = "View";
            toolBarButton2.Name = "btnView";
            toolBarButton2.ToolTip = "F2";
            toolBarButton2.ImagePath = "Images\\View.png";
            toolBarButton2.BorderBrush = (Brush)null;
            toolBarButton2.IsEnabled = StartUp.obrowse.ObrowseView.Count > 0;
            toolBarButton2.Click += new RoutedEventHandler(this.btnView_Click);
            SasControls.ToolBarButton toolBarButton3 = new SasControls.ToolBarButton();
            toolBarButton3.Text = "Xóa";
            toolBarButton3.Text2 = "Delete";
            toolBarButton3.Name = "btnXoa";
            toolBarButton3.ToolTip = "F8";
            toolBarButton3.ImagePath = "Images\\Delete.png";
            toolBarButton3.BorderBrush = (Brush)null;
            toolBarButton3.Click += new RoutedEventHandler(this.btnXoa_Click);
            SasControls.ToolBarButton toolBarButton4 = new SasControls.ToolBarButton();
            toolBarButton4.Text = "Xử lý";
            toolBarButton4.Text2 = "Action";
            toolBarButton4.Name = "btnXuly";
            toolBarButton4.ToolTip = "F3";
            toolBarButton4.ImagePath = "Images\\favorites-icon.png";
            toolBarButton4.BorderBrush = (Brush)null;
            toolBarButton4.ContextMenu = (ContextMenu)new ActionMenu();
            toolBarButton4.Click += new RoutedEventHandler(StartUp.btnXuly_Click);
            SasControls.ToolBarButton toolBarButton5 = new SasControls.ToolBarButton();
            toolBarButton5.Text = "Tạo phiếu";
            toolBarButton5.Text2 = "Action";
            toolBarButton5.Name = "btnTaoPhieu";
            //toolBarButton5.ToolTip = "F3";
            toolBarButton5.ImagePath = "Images\\favorites-icon.png";
            toolBarButton5.BorderBrush = (Brush)null;
            toolBarButton5.ContextMenu = (ContextMenu)new TaoPhieu();
            toolBarButton5.Click += new RoutedEventHandler(StartUp.btnXuly_Click);

            (toolBar.FindName("btnRefresh") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnEdit") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnDetail") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnOption") as Button).Visibility = Visibility.Collapsed;
            SasControls.ToolBarButton name2 = toolBar.FindName("btnExport") as SasControls.ToolBarButton;
            SasControls.ToolBarButton name3 = toolBar.FindName("btnPrint") as SasControls.ToolBarButton;
            SasControls.ToolBarButton name4 = toolBar.FindName("btnCalculator") as SasControls.ToolBarButton;
           
            name1.Items.Remove((object)name2);
            name1.Items.Remove((object)name4);
            name1.Items.Remove((object)name3);
           
            name3.IsEnabled = StartUp.obrowse.ObrowseView.Count > 0;
            name1.Items.Insert(0, (object)toolBarButton1);
            name1.Items.Insert(1, (object)toolBarButton3);
            name1.Items.Insert(2, (object)name3);
            name1.Items.Insert(3, (object)toolBarButton2);
            name1.Items.Insert(5, (object)toolBarButton4);
            name1.Items.Insert(6, (object)name2);
            name1.Items.Insert(10, (object)name4);
            name1.Items.Insert(11, (object)toolBarButton5);



            SasControls.ToolBarButton toolBarButtonFilter = new SasControls.ToolBarButton();
            toolBarButtonFilter.Text = StartupBase.M_LAN.Equals("V") ? "Màn hình lọc" : "Filter Windows";
            toolBarButtonFilter.Name = "btnSelect";
            toolBarButtonFilter.ImagePath = "Images\\Search.png";
            toolBarButtonFilter.BorderBrush = (Brush)null;
            toolBarButtonFilter.Click += obrowse_CTRL_L;
            name1.Items.Insert(0, toolBarButtonFilter);

            SasControls.ToolBarButton toolBarButtonBKCT = new SasControls.ToolBarButton();
            toolBarButtonBKCT.Text = StartupBase.M_LAN.Equals("V") ? "Bảng kê chi tiết" : "Detailed list";
            toolBarButtonBKCT.Name = "btnViewBKCT";
            toolBarButtonBKCT.ImagePath = "Images\\View.png";
            toolBarButtonBKCT.BorderBrush = (Brush)null;
            toolBarButtonBKCT.Click += toolBarButtonBKCT_Click;
            name1.Items.Insert(11, toolBarButtonBKCT);

        }

        private void InitErrToolbar()
        {
            PrintToolBar toolBar = StartUp.obrowse.frmBrw.ToolBar;
            ToolBar name1 = toolBar.FindName("tbReport") as ToolBar;
            if (name1 == null)
                return;
            SasControls.ToolBarButton toolBarButton = new SasControls.ToolBarButton();
            toolBarButton.Text = "Cho phép xử lý lại";
            toolBarButton.Text2 = "Reprocess";
            toolBarButton.Name = "btnXulyLai";
            toolBarButton.ToolTip = "F3";
            toolBarButton.ImagePath = "Images\\favorites-icon.png";
            toolBarButton.BorderBrush = (Brush)null;
            toolBarButton.Click += new RoutedEventHandler(StartUp.btnXulyLai);
            (toolBar.FindName("btnRefresh") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnEdit") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnDetail") as Button).Visibility = Visibility.Collapsed;
            (toolBar.FindName("btnOption") as Button).Visibility = Visibility.Collapsed;
            SasControls.ToolBarButton name2 = toolBar.FindName("btnExport") as SasControls.ToolBarButton;
            SasControls.ToolBarButton name3 = toolBar.FindName("btnPrint") as SasControls.ToolBarButton;
            SasControls.ToolBarButton name4 = toolBar.FindName("btnCalculator") as SasControls.ToolBarButton;
            name1.Items.Remove((object)name2);
            name1.Items.Remove((object)name4);
            name1.Items.Remove((object)name3);
            name3.IsEnabled = StartUp.obrowse.ObrowseView.Count > 0;
            name1.Items.Insert(2, (object)toolBarButton);
            name1.Items.Insert(3, (object)name2);
            name1.Items.Insert(4, (object)name4);


            SasControls.ToolBarButton toolBarButtonFilter = new SasControls.ToolBarButton();
            toolBarButtonFilter.Text = StartupBase.M_LAN.Equals("V") ? "Màn hình lọc" : "Filter Windows";
            toolBarButtonFilter.Name = "btnSelect";
            toolBarButtonFilter.ImagePath = "Images\\Search.png";
            toolBarButtonFilter.BorderBrush = (Brush)null;
            toolBarButtonFilter.Click += obrowse_CTRL_L;
            name1.Items.Insert(0, toolBarButtonFilter);
        }

        private static void btnXuly_Click(object sender, RoutedEventArgs e)
        {
            Button button = sender as Button;
            if (button == null)
                return;
            button.ContextMenu.IsOpen = true;
        }

        private static void btnXulyLai(object sender, RoutedEventArgs e)
        {
            StartUp.obrowse.DataGrid.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
            Cell activeCell = StartUp.obrowse.DataGrid.ActiveCell;
            StartUp.obrowse.DataGrid.ActiveCell = (Cell)null;
            DataView dataSource = StartUp.obrowse.DataGrid.DataSource as DataView;
            DataRowView[] array = dataSource.Cast<DataRowView>().Where<DataRowView>((System.Func<DataRowView, bool>)(x => (bool)x["chon"])).ToArray<DataRowView>();
            if (array.Length == 0)
            {
                int num = (int)ExMessageBox.Show(1233, StartupBase.SasObj, "Chưa chọn hóa đơn!","", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                FrmXulylai frmXulylai = new FrmXulylai();
                bool? nullable = frmXulylai.ShowDialog();
                bool flag = true;
                if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                    return;
                FrmWaiting frmWaiting = new FrmWaiting();
                frmWaiting.Ten_nsd = frmXulylai.txtUser.Text.Trim();
                frmWaiting.tblXLLai = ((IEnumerable<DataRowView>)array).Select<DataRowView, DataRow>((System.Func<DataRowView, DataRow>)(x => x.Row)).CopyToDataTable<DataRow>();
                frmWaiting.LoaiXL = "XLLAI";
                frmWaiting.ShowDialog();
                List<DataRow> listOk = frmWaiting.ListOK;
                List<DataRow> dataRowList = new List<DataRow>();
                foreach (DataRow row in (InternalDataCollectionBase)dataSource.Table.Rows)
                {
                    DataRow r = row;
                    if (listOk.Any<DataRow>((System.Func<DataRow, bool>)(x => x["id_hd"].ToString() == r["id_hd"].ToString())))
                        dataRowList.Add(r);
                    else
                        r["chon"] = (object)false;
                }
                foreach (DataRow row in dataRowList)
                    dataSource.Table.Rows.Remove(row);
                dataSource.Table.AcceptChanges();
                StartUp.obrowse.DataGrid.ActiveCell = activeCell;
            }
        }

        private void btnView_Click(object sender, RoutedEventArgs e)
        {
            this.showWindow(ActionTask.View);
        }

        private void btnNote_Click(object sender, RoutedEventArgs e)
        {
            this.showWindow(ActionTask.Edit);
        }

        private void btnXoa_Click(object sender, RoutedEventArgs e)
        {
            StartUp.Xoa();
        }


        internal static void Refresh()
        {
            string id_hd = "";
            if (StartUp.obrowse.ActiveRecord != null)
                id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
            DataTable table = StartUp.LoadData().Tables[0];
            StartUp.obrowse.ObrowseView = table.DefaultView;
            StartUp.obrowse.DataGrid.DataSource = (IEnumerable)table.DefaultView;
            StartUp.UpdateToolbarState(table.DefaultView.Count > 0);
            Application.Current.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               if (id_hd != "")
               {
                   Record record = StartUp.obrowse.DataGrid.Records.FirstOrDefault<Record>((System.Func<Record, bool>)(x => ((x as DataRecord).DataItem as DataRowView)["id_hd"].ToString() == id_hd));
                   StartUp.obrowse.DataGrid.ActiveRecord = record;
               }
               StartUp.SetToolbarFocus();
           }), DispatcherPriority.Background);
        }

        private static DataSet LoadData()
        {
            SqlCommand cmd = new SqlCommand("POImexInv_LoadData");
            if (StartUp.Parameter == "Err")
                cmd.CommandText = "POImexInv_LoadErrInv";
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Ngay_ct1", SqlDbType.VarChar).Value = ((DateTime)StartUp.Ngay_ct1).ToString("yyyyMMdd");
            cmd.Parameters.Add("@Ngay_ct2", SqlDbType.VarChar).Value = ((DateTime)StartUp.Ngay_ct2).ToString("yyyyMMdd");
            cmd.Parameters.Add("@So_ct1", SqlDbType.VarChar).Value = StartUp.So_ct1;
            cmd.Parameters.Add("@So_ct2", SqlDbType.VarChar).Value = StartUp.So_ct2;
            cmd.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartUp.Ma_dvcs;
            return StartupBase.SasObj.ExcuteReader(cmd);
        }

        private static void UpdateToolbarState(bool hasitem)
        {
            ToolBar name1 = StartUp.obrowse.frmBrw.ToolBar.FindName("tbReport") as ToolBar;
            if (name1 == null)
                return;
            foreach (SasControls.ToolBarButton toolBarButton in (IEnumerable)name1.Items)
            {
                if (toolBarButton != null)
                {
                    string name2 = toolBarButton.Name;
                    if (name2 == "btnSua" || name2 == "btnCopy" || (name2 == "btnView" || name2 == "btnNote") || name2 == "btnPrint")
                        toolBarButton.IsEnabled = hasitem;
                }
            }
        }

        private static void Xoa()
        {
            StartUp.obrowse.frmBrw.oBrowse.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
            DataRowView[] array = StartUp.obrowse.ObrowseView.Cast<DataRowView>().Where<DataRowView>((System.Func<DataRowView, bool>)(x => (bool)x["chon"])).ToArray<DataRowView>();
            if (array.Length == 0)
                return;
            if (array.Length == 0)
            {
                int num1 = (int)ExMessageBox.Show(1233, StartupBase.SasObj, "Chưa chọn hóa đơn!","", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                string ma_dvcs = StartupBase.SasObj.M_ma_dvcs.Trim();
                if (((IEnumerable<DataRowView>)array).Any<DataRowView>((System.Func<DataRowView, bool>)(x => x["ma_dvcs"].ToString().Trim() != ma_dvcs)))
                {
                    int num2 = (int)ExMessageBox.Show(322,StartupBase.SasObj, "Hóa đơn không thuộc đơn vị hiện thời!","", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                }
                else if (StartUp.IsHtkt(string.Join(",", ((IEnumerable<DataRowView>)array).Select<DataRowView, string>((System.Func<DataRowView, string>)(x => x["id_hd"].ToString())).ToArray<string>())))
                {
                    int num3 = (int)ExMessageBox.Show(StartupBase.SasObj, StartupBase.M_LAN.Equals("V") ? "Hóa đơn đã được hạch toán kế toán, không được xóa." : "Invoices have been recorded, cannot be deleted", "",MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                }
                else
                {
                    if (ExMessageBox.Show(8002, StartupBase.SasObj, "Có chắc chắn xóa không?","", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                        return;
                    List<string> stringList = new List<string>();
                    foreach (DataRowView dataRowView in array)
                    {
                        stringList.Add(string.Format("'{0}'", dataRowView["id_hd"]));
                        dataRowView.Delete();
                    }
                    string str = "(" + string.Join(",", stringList.ToArray()) + ")";
                    SqlCommand cmd = new SqlCommand("dbo.POImexInv_DelBulk @Id_hd_list");
                    cmd.Parameters.Add("@Id_hd_list", SqlDbType.VarChar).Value = str;
                    StartupBase.SasObj.ExcuteNonQuery(cmd);
                    StartUp.obrowse.frmBrw.Dispatcher.BeginInvoke((Delegate)new Action(() =>
                   {
                       DataView dataSource = StartUp.obrowse.DataGrid.DataSource as DataView;
                       if (dataSource.Count == 0)
                           return;
                       int num2 = 1;
                       foreach (DataRowView dataRowView in dataSource)
                           dataRowView["stt"] = (object)num2++;
                   }), DispatcherPriority.Background);
                }
            }
        }

        private static bool IsHtkt(string lstId)
        {
            SqlCommand cmd = new SqlCommand("EXEC POImexInv_IsHtkt @LstId");
            cmd.Parameters.Add("@LstId", SqlDbType.VarChar).Value = lstId;
            object obj = StartupBase.SasObj.ExcuteScalar(cmd);
            return obj != null && obj.ToString().Trim() != "";
        }

        internal static string GetTitle(ActionTask mode)
        {
            switch (mode)
            {
                case ActionTask.Add:
                    return StartupBase.M_LAN == "V" ? "Them hoa don dau vao" : "Add purchase invoice";
                case ActionTask.Edit:
                    return StartupBase.M_LAN == "V" ? "Sua hoa don dau vao" : "Edit purchase invoice";
                default:
                    return StartupBase.M_LAN=="V" ? "Thong tin hoa don dau vao" : "Purchase invoice information";
            }
        }
        
        private void showWindow(ActionTask mode)
        {
            if (!SysFunc.CheckPermission(StartupBase.SasObj,mode, StartupBase.Menu_Id))
            {
                int num = (int)ExMessageBox.Show(1345, StartupBase.SasObj, "Không có quyền [" + StartUp.GetTitle(mode).ToLower() + "]!","", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                this.showWindow(mode, id_hd);
            }
        }

        private void showWindow(ActionTask mode, string id_hd)
        {
            if (mode != ActionTask.Add && string.IsNullOrEmpty(id_hd))
                return;
            FrmMain frmMain = new FrmMain(id_hd, mode);
            frmMain.Title = StartUp.GetTitle(mode);
            bool? nullable = frmMain.ShowDialog();
            bool flag = true;
            if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                return;
            StartUp.Refresh();
        }

        public static string GetToken(string user)
        {
            SqlCommand cmd = new SqlCommand("EXEC POImexInv_GetToken @User");
            cmd.Parameters.Add("@User", SqlDbType.VarChar).Value = user;
            object obj = StartupBase.SasObj.ExcuteScalar(cmd);
            if (obj == null)
                return "";
            return obj.ToString();
        }


        private void obrowse_CTRL_L(object sender, EventArgs e)
        {
            FrmLoc frmLoc = new FrmLoc();
            bool? nullable = frmLoc.ShowDialog();
            bool flag = true;
            if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                return;
            if (frmLoc.txtNgay_ct1.Value != null)
                StartUp.Ngay_ct1 = new DateTime?((DateTime)frmLoc.txtNgay_ct1.Value);
            if (frmLoc.txtNgay_ct1.Value != null)
                StartUp.Ngay_ct2 = new DateTime?((DateTime)frmLoc.txtNgay_ct2.Value);
            StartUp.So_ct1 = frmLoc.txtSo_ct1.Text.Trim();
            StartUp.So_ct2 = frmLoc.txtSo_ct2.Text.Trim();
            StartUp.Ma_dvcs = frmLoc.txtMa_dvcs.Text.Trim();
            StartUp.Refresh();
        }

        private static void toolBarButtonBKCT_Click(object sender, EventArgs e)
        {
            try
            {
                StartUp.CallGridReportBKCT(true);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        public static void obrowseBKCT_CTRL_R(object sender, EventArgs e)
        {
            StartUp.CallGridReportBKCT(false);
        }
        public static void CallGridReportBKCT(
          bool isFirstLoad)
        {
            if (isFirstLoad)
            {
                StartUp.sqlcmdBKCT = new SqlCommand();
                StartUp.sqlcmdBKCT.CommandText = "POImexInv_LoadBkhddvTCT";
                StartUp.sqlcmdBKCT.CommandType = CommandType.StoredProcedure;
                StartUp.sqlcmdBKCT.Parameters.Add("@Ngay_ct1", SqlDbType.VarChar).Value = ((DateTime)StartUp.Ngay_ct1).ToString("yyyyMMdd");
                StartUp.sqlcmdBKCT.Parameters.Add("@Ngay_ct2", SqlDbType.VarChar).Value = ((DateTime)StartUp.Ngay_ct2).ToString("yyyyMMdd");
                StartUp.sqlcmdBKCT.Parameters.Add("@So_ct1", SqlDbType.VarChar).Value = StartUp.So_ct1;
                StartUp.sqlcmdBKCT.Parameters.Add("@So_ct2", SqlDbType.VarChar).Value = StartUp.So_ct2;
                StartUp.sqlcmdBKCT.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartUp.Ma_dvcs;

                DataTable dataTable = StartupBase.SasObj.ExcuteReader(StartUp.sqlcmdBKCT).Tables[0].Copy();
                dataTable.TableName = "tbDetail";
                if (StartupBase.M_LAN.Equals("V"))
                {
                    strBrowseBKCT = StartUp.CommandInfo["Vbrowse2"].ToString().Trim();
                }
                else
                {
                    strBrowseBKCT = StartUp.CommandInfo["ebrowse2"].ToString().Trim();
                }

                StartUp.obrowseBKCT = new SasFormBrowes.FormBrowse(StartupBase.SasObj, dataTable.DefaultView, strBrowseBKCT);
                StartUp.obrowseBKCT.Esc += new SasFormBrowes.FormBrowse.GridKeyUp_Esc(StartUp.FormBrowse_Esc);
                StartUp.obrowseBKCT.frmBrw.PreviewKeyDown += new KeyEventHandler(StartUp.FrmBrwBKCT_PreviewKeyDown);
                StartUp.obrowseBKCT.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(StartUp.obrowseBKCT_CTRL_R);
                StartUp.obrowseBKCT.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                StartUp.obrowseBKCT.frmBrw.Title = SysFunc.Cat_Dau((StartupBase.M_LAN.Equals("V") ? "Bảng kê chi tiết" : "Detailed list"));

                object name = StartUp.obrowseBKCT.frmBrw.ToolBar.FindName("tbReport");
                if (name != null)
                {
                    ToolBar toolBar = name as ToolBar;
                    for (int i = toolBar.Items.Count - 1; i > 0; i--)
                    {
                        if ((toolBar.Items[i] as SasControls.ToolBarButton).Name.ToString().Trim() != "btnRefresh" && (toolBar.Items[i] as SasControls.ToolBarButton).Name.ToString().Trim() != "btnExport")
                        {
                            toolBar.Items.Remove((toolBar.Items[i] as SasControls.ToolBarButton));
                        }
                    }
                    SasControls.ToolBarButton toolBarButton3 = new SasControls.ToolBarButton();
                    toolBarButton3.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton3.Name = "btnXoa";
                    toolBarButton3.Text = "Cập nhật giá trị";
                    toolBarButton3.ToolTip = "F6";
                    toolBarButton3.ImagePath = "Images\\UpdateSearch.png";
                    toolBarButton3.Click += new RoutedEventHandler(ToolBarButtonF4_Click);
                    toolBar.Items.Insert(1, toolBarButton3);

                    SasControls.ToolBarButton toolBarButton1 = new SasControls.ToolBarButton();
                    toolBarButton1.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton1.Name = "btnMoi";
                    toolBarButton1.Text = "Tạo hóa đơn mua hàng";
                    toolBarButton1.ToolTip = "F5";
                    toolBarButton1.ImagePath = "Images\\AddNew.png";
                    toolBarButton1.Click += new RoutedEventHandler(ToolBarButtonF5_Click);
                    toolBar.Items.Insert(2, toolBarButton1);

                    SasControls.ToolBarButton toolBarButton2 = new SasControls.ToolBarButton();
                    toolBarButton2.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton2.Name = "btnUpdate";
                    toolBarButton2.Text = "Tạo hóa đơn mua dịch vụ";
                    toolBarButton2.ToolTip = "F6";
                    toolBarButton2.ImagePath = "Images\\Edit.png";
                    toolBarButton2.Click += new RoutedEventHandler(ToolBarButtonF6_Click);
                    toolBar.Items.Insert(3, toolBarButton2);
                }
            }
            else
            {
                DataTable dataTable = StartupBase.SasObj.ExcuteReader(StartUp.sqlcmdBKCT).Tables[0].Copy();
                dataTable.TableName = "tbDetail";
                StartUp.obrowseBKCT.frmBrw.oBrowse.DataSource = dataTable.DefaultView;
                StartUp.obrowseBKCT.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                StartUp.obrowseBKCT.UpdateSumaryFields();
            }
            if (!isFirstLoad)
                return;
            StartUp.obrowse.SetRowColorByTag("ss", "0", Colors.Black, false);
            StartUp.obrowse.SetRowColorByTag("ss", "1", Colors.Red, false);

            StartUp.obrowseBKCT.frmBrw.LanguageID = "POImexInv_brwBKCT";
            StartUp.obrowseBKCT.ShowDialog();
        }

        private static void _formDetail_Esc(object sender, EventArgs e)
        {
            (sender as SasFormBrowes.FormBrowse).frmBrw.Close();
        }
        private static void FormBrowse_Esc(object sender, EventArgs e)
        {
        }
        private static void FrmBrwBKCT_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None)
            {
                switch (e.Key)
                {
                    case Key.Space:
                        StartUp.SelectOneBKCT();
                        break;
                    case Key.F5:
                        StartUp.ToolBarButtonF5_Click((object)null, (RoutedEventArgs)null);
                        break;
                    case Key.F6:
                        StartUp.ToolBarButtonF6_Click((object)null, (RoutedEventArgs)null);
                        break;
                }
            }
            if (Keyboard.Modifiers != ModifierKeys.Control)
                return;
            switch (e.Key)
            {
                case Key.A:
                    StartUp.SelectAllBKCT(true);
                    break;
                case Key.U:
                    StartUp.SelectAllBKCT(false);
                    break;
            }
        }
        private static void SelectAllBKCT(bool tag)
        {
            if (StartUp.obrowseBKCT.DataGrid.Records.Count == 0)
                return;
            foreach (DataRecord filteredInDataRecord in StartUp.obrowseBKCT.DataGrid.RecordManager.GetFilteredInDataRecords())
            {
                if ((filteredInDataRecord.DataItem as DataRowView)["ss"].ToString() == "1" || (filteredInDataRecord.DataItem as DataRowView)["ss"].ToString() == "2")
                {
                    continue;
                }
                (filteredInDataRecord.DataItem as DataRowView)["chon"] = tag;
            }    
                
        }

        private static void SelectOneBKCT()
        {
            if (StartUp.obrowseBKCT.DataGrid.ActiveRecord == null)
                return;
            DataRecord activeRecord = StartUp.obrowseBKCT.DataGrid.ActiveRecord as DataRecord;
            if (activeRecord == null || activeRecord.DataItem == null || activeRecord is FilterRecord)
                return;
            DataRowView dataItem = activeRecord.DataItem as DataRowView;

            if (dataItem["ss"].ToString() == "1" || dataItem["ss"].ToString() == "2")
            {
                return;
            }

            bool flag = (bool)dataItem["chon"];
            dataItem["chon"] = !flag;
        }
        private static void ToolBarButtonF4_Click(object sender, RoutedEventArgs e)
        {
            if (StartUp.CanChangeValueFields == null || StartUp.CanChangeValueFields.Length == 0 || StartUp.obrowseBKCT.frmBrw.oBrowse.ActiveCell == null)
                return;
            if (StartUp.obrowseBKCT.ActiveRecord != null)
            {
                if (StartUp.obrowseBKCT.DataGrid.ActiveCell != null && StartUp.obrowseBKCT.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.obrowseBKCT.DataGrid.ActiveCell.EndEditMode();
                StartUp.obrowseBKCT.ActiveRecord.Update();
            }

            string OldValue = "";
            FieldCollection fields = StartUp.obrowseBKCT.frmBrw.oBrowse.FieldLayouts[0].Fields;
            Cell cell = StartUp.obrowseBKCT.frmBrw.oBrowse.ActiveCell;
            if (cell.Field.Name.ToString() != "ma_kh" && cell.Field.Name.ToString() != "ma_vt")
            {
                return;
            }
            if (((IEnumerable<string>)StartUp.CanChangeValueFields).Any<string>((Func<string, bool>)(x => x == cell.Field.Name)))
                OldValue = cell.Value.ToString();

            FrmSetValue frmSetValue = new FrmSetValue(OldValue);
            frmSetValue.cbField.ItemsProvider = new ComboBoxItemsProvider();
            foreach (string updateValueField in StartUp.CanChangeValueFields)
            {
                string field = updateValueField;
                if (fields.Any<Field>((Func<Field, bool>)(x => x.Name == field)))
                    frmSetValue.cbField.ItemsProvider.Items.Add((object)new ComboBoxDataItem((object)field, fields[field].Label.ToString()));
                else
                    frmSetValue.cbField.ItemsProvider.Items.Add((object)new ComboBoxDataItem((object)field, field));
            }
            frmSetValue.cbField.ValuePath = "Value";

            if (((IEnumerable<string>)StartUp.CanChangeValueFields).Any<string>((Func<string, bool>)(x => x == cell.Field.Name)))
            {
                frmSetValue.cbField.Value = (object)cell.Field.Name;
            }
            else
                frmSetValue.cbField.SelectedIndex = 0;

            if (frmSetValue.cbField.Value.ToString().Trim() == "ma_kh")
            {
                frmSetValue.txtNewValue.ListID = "dmkh";
                frmSetValue.Title = "Cap nhat thong tin ma khach hang";
                frmSetValue.lblDvt1.Visibility = Visibility.Hidden;
                frmSetValue.txtDvt1.IsTabStop = false;
                frmSetValue.txtDvt1.Visibility = Visibility.Hidden;
                frmSetValue.txthe_so.Visibility = Visibility.Hidden;
            }
            else if (frmSetValue.cbField.Value.ToString().Trim() == "ma_vt")
            {
                frmSetValue.txtNewValue.ListID = "dmvt";
                frmSetValue.Title = "Cap nhat thong tin ma vat tu";
            }
            frmSetValue.txtDvt1.Text = "";
            frmSetValue.txtNewValue.IsFocus = true;
            bool? nullable = frmSetValue.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 1 : (!nullable.HasValue ? 1 : 0)) != 0 || (frmSetValue.cbField.Value == null || frmSetValue.cbField.Value.ToString().Trim() == ""))
            {
                return;
            }
            string col = frmSetValue.cbField.Value.ToString();
            string value = frmSetValue.txtNewValue.Text.ToString();
            string dvt1 = frmSetValue.txtDvt1.Text.ToString();
            if (ExMessageBox.Show(1122, StartupBase.SasObj, "Có muốn cập nhật số liệu không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) == MessageBoxResult.No)
                return;

            Record[] array1 = (Record[])StartUp.obrowseBKCT.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().ToArray<DataRecord>();
            int length = array1.Length;
            SasFormBrowes.FrmWaiting frmwait = new SasFormBrowes.FrmWaiting(length);
            try
            {
                frmwait.Show();
                for (int index1 = 0; index1 < length; ++index1)
                {
                    frmwait.Set(index1 + 1);
                    DataRecord dataRecord = array1[index1] as DataRecord;
                    DataRow rowFromBrowse = (dataRecord.DataItem as DataRowView).Row;
                    if(rowFromBrowse["chon"].ToString().Trim().ToUpper() == "TRUE" || rowFromBrowse["chon"].ToString().Trim().ToUpper() == "1")
                    {
                        rowFromBrowse[col] = value;
                        rowFromBrowse["dvt1"] = dvt1;
                        SqlCommand sqlCommand = new SqlCommand(string.Format("UPDATE [{0}] SET [{1}] = @Value, dvt1 = '{2}' WHERE inv_guid = '{3}'", "bkhddvtct", col, dvt1, rowFromBrowse["inv_guid"].ToString().Trim()));
                        sqlCommand.Parameters.Add("@Value", SqlDbType.VarChar).Value = frmSetValue.txtNewValue.Text.ToString().Trim();
                        StartupBase.SasObj.ExcuteNonQuery(sqlCommand);
                    }
                }
                frmwait.Set(length);
                frmwait.Hide();
            }
            catch (Exception ex)
            {
                frmwait.Hide();
                ErrorLog.CatchMessage(ex);
            }
            finally
            {
                frmwait.Hide();
                frmwait.Close();
                frmwait = null;
            }
        }

        //Tao hoa don dich vu
        private static void ToolBarButtonF6_Click(object sender, RoutedEventArgs e)
        {
            StartUp.oBrowse_F6();
        }

        private static void oBrowse_F6()
        {
            SasFormBrowes.FrmWaiting frmWaiting = new SasFormBrowes.FrmWaiting(600.0);
            try
            {
                if (StartUp.obrowseBKCT.ActiveRecord == null)
                    return;

                if (StartUp.obrowseBKCT.DataGrid.ActiveCell != null && StartUp.obrowseBKCT.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.obrowseBKCT.DataGrid.ActiveCell.EndEditMode();
                StartUp.obrowseBKCT.ActiveRecord.Update();

                DataView dataView = StartUp.obrowseBKCT.DataGrid.DataSource as DataView;

                DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0");

                DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                       where (bool)x["chon"]
                                       orderby x["ngay_ct0"]
                                       select x).ToArray();
                if (array.Length == 0)
                {
                    int num = (int)ExMessageBox.Show(16, StartupBase.SasObj, "Phải đánh dấu trước khi thực hiện chức năng này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }

                DataRowView[] arrayKH = (from DataRowView x in dataView
                                         where (bool)x["chon"] && x["ma_kh"].ToString().Trim().Equals("")
                                         orderby x["ngay_ct0"]
                                         select x).ToArray();
                if (arrayKH.Length > 0)
                {
                    int num = (int)ExMessageBox.Show(900, StartupBase.SasObj, "Có hóa đơn chưa khai báo mã khách hàng trên phần mềm kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }
                string list_fkey = string.Join(",", (from x in array
                                                     where x["id_hd"].ToString().Trim() != ""
                                                     select x["id_hd"].ToString().Trim()).ToArray());

                if (list_fkey != "")
                {
                    SqlCommand sqlCommand = new SqlCommand();
                    sqlCommand.CommandText = "select stt_rec, ma_ct from ph71 where id_hd in (select Items from [dbo].[Split](@strList,',')) UNION select stt_rec, ma_ct from ph31 where id_hd in (select Items from [dbo].[Split](@strList,','))";
                    sqlCommand.Parameters.Add("@strList", SqlDbType.NVarChar).Value = list_fkey;
                    DataTable dataTable = StartupBase.SasObj.ExcuteReader(sqlCommand).Tables[0];
                    if (dataTable.Rows.Count > 0)
                    {
                        if (ExMessageBox.Show(1625, StartupBase.SasObj, "Các hóa đơn đã có. Có tạo lại không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                        {
                            return;
                        }
                        else
                        {
                            for (int index = 0; index < dataTable.Rows.Count; ++index)
                            {
                                string exc = "";
                                if (dataTable.Rows[index]["stt_rec"].ToString().Trim() == "PN1")
                                {
                                    exc = string.Format("EXEC [DeleteVoucher] 'PN1','" + dataTable.Rows[index]["stt_rec"].ToString().Trim() + "'");
                                }
                                else
                                {
                                    exc = string.Format("EXEC [DeleteVoucher] 'PNA','" + dataTable.Rows[index]["stt_rec"].ToString().Trim() + "'");
                                }
                                StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(exc));
                            }
                        }
                    }
                }

                DataRecord dataRecord = StartUp.obrowseBKCT.ActiveRecord as DataRecord;
                DataRow rowFromBrowse = (dataRecord.DataItem as DataRowView).Row;

                string mau_hddt = rowFromBrowse["kh_mau_hd0"].ToString();
                string so_seri_hddt = rowFromBrowse["so_seri0"].ToString();

                string listSo_ct = string.Join(", ", array.Select((DataRowView x) => x["so_ct0"].ToString().Trim()).ToArray());

                FrmTaoHDA frmTaoHDA = new FrmTaoHDA();
                frmTaoHDA.Title = "Tao hoa don mua dịch vụ";
                frmTaoHDA.txtMa_qs.Filter = "ma_cts like '%PN1%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n AND [user_id] = " + StartUp.m_user_id + ")))";
                
                frmTaoHDA.txtma_kho_pna.IsTabStop = false;
                frmTaoHDA.txtma_kho_pna.IsEnabled = false;
                frmTaoHDA.txtso_ct1.Text = listSo_ct;
                frmTaoHDA.Rows = array;

                try
                {
                    frmTaoHDA.txtMa_qs.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_MA_QS_PN1"));
                    frmTaoHDA.txtMa_qs_pc.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_MA_QS_PC"));
                    frmTaoHDA.txtma_kho_pna.Text = "";
                    frmTaoHDA.txtTk_co.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_TK_CO"));
                    frmTaoHDA.txtTk_no.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_TK_NO"));
                }
                catch
                {
                    frmTaoHDA.txtMa_qs.Text = m_ma_qs_pn1;
                    frmTaoHDA.txtMa_qs_pc.Text = StartUp.m_ma_qs_pc;
                    frmTaoHDA.txtTk_co.Text = StartUp.m_tk_co;
                    frmTaoHDA.txtTk_no.Text = StartUp.m_tk_no;
                    frmTaoHDA.txtma_kho_pna.Text = "";
                }

                frmTaoHDA.ShowDialog();
                if (frmTaoHDA.isOk)
                {
                    string ma_qs = frmTaoHDA.txtMa_qs.Text.Trim();
                    string ma_qs_pc = frmTaoHDA.txtMa_qs_pc.Text.Trim();
                    string tk_no = frmTaoHDA.txtTk_no.Text.Trim();
                    string tk_co = frmTaoHDA.txtTk_co.Text.Trim();

                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_MA_QS_PN1", ma_qs);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_MA_QS_PC", ma_qs_pc);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_TK_CO", tk_co);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_TK_NO", tk_no);

                    frmWaiting.Set(100.0);
                    frmWaiting.Show();

                    frmWaiting.Set(200.0);

                    string msg_err = "";
                    int dem_err = 0;
                    string msg_result = "";
                    int dem_result = 0;
                    int demct = array.Length;
                    for (int i = 0; i < demct; i++)
                    {
                        SqlCommand sqlCommand2 = new SqlCommand();
                        string fkeyhd = array[i]["id_hd"].ToString();
                        string fsohd = array[i]["so_ct0"].ToString().Trim();

                        sqlCommand2.CommandText = "Exec [dbo].[BKHDDVTCT_CREATE_PN1] @List, @Ma_dvcs, @user_id, @Ma_qs, @Tk_co, @Tk_no";
                        sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartupBase.SasObj.M_ma_dvcs.ToString().Trim();
                        sqlCommand2.Parameters.Add("@List", SqlDbType.VarChar).Value = fkeyhd.ToString().Trim();
                        sqlCommand2.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.m_user_id;
                        sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar).Value = ma_qs.ToString().Trim();
                        sqlCommand2.Parameters.Add("@Tk_co", SqlDbType.VarChar).Value = tk_co.ToString().Trim();
                        sqlCommand2.Parameters.Add("@Tk_no", SqlDbType.VarChar).Value = tk_no.ToString().Trim();

                        DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);
                        DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                        if (dataTable2.Rows[0]["YN"].ToString().Trim() == "1")
                        {
                            msg_result += (string.IsNullOrEmpty(msg_result) ? "" : "; ") + fsohd;
                            dem_result++;

                            string sqlCreatePC1 = string.Format("EXEC [dbo].[BKHDDVTCT_PN1_TAOPC] '{0}','{1}'", fkeyhd.ToString().Trim(), ma_qs_pc);
                            StartupBase.SasObj.ExcuteReader(new SqlCommand(sqlCreatePC1));
                        }
                        else
                        {
                            msg_err += (string.IsNullOrEmpty(msg_err) ? "" : "; ") + fsohd;
                            dem_err++;
                        }
                    }

                    if (!string.IsNullOrEmpty(msg_result))
                    {
                        int num4 = (int)MessageBox.Show("Đã thực hiện thành công (" + dem_result.ToString() + " Số hóa đơn) : " + msg_result, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }

                    if (!string.IsNullOrEmpty(msg_err))
                    {
                        int num5 = (int)MessageBox.Show("Lỗi thực hiện (" + dem_err.ToString() + " số hóa đơn) : " + msg_err, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Error);
                    }
                    StartUp.CallGridReportBKCT(false);
                }
            }
            catch (Exception ex)
            {
                frmWaiting.Hide();
                int i = (int)MessageBox.Show(ex.Message);
            }
            finally
            {
                frmWaiting.Hide();
                frmWaiting.Close();
            }
        }


        //Tao hoa don mua hang
        private static void ToolBarButtonF5_Click(object sender, RoutedEventArgs e)
        {
            StartUp.oBrowse_F5();
        }
        private static void oBrowse_F5()
        {
            SasFormBrowes.FrmWaiting frmWaiting = new SasFormBrowes.FrmWaiting(600.0);
            try
            {
                if (StartUp.obrowseBKCT.ActiveRecord == null)
                    return;

                if (StartUp.obrowseBKCT.DataGrid.ActiveCell != null && StartUp.obrowseBKCT.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.obrowseBKCT.DataGrid.ActiveCell.EndEditMode();
                StartUp.obrowseBKCT.ActiveRecord.Update();

                DataView dataView = StartUp.obrowseBKCT.DataGrid.DataSource as DataView;

                DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0");

                DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                       where (bool)x["chon"]
                                       orderby x["ngay_ct0"]
                                       select x).ToArray();
                if (array.Length == 0)
                {
                    int num = (int)ExMessageBox.Show(16, StartupBase.SasObj, "Phải đánh dấu trước khi thực hiện chức năng này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }

                DataRowView[] arrayKH = (from DataRowView x in dataView
                                         where (bool)x["chon"] && x["ma_kh"].ToString().Trim().Equals("")
                                         orderby x["ngay_ct0"]
                                         select x).ToArray();
                if (arrayKH.Length > 0)
                {
                    int num = (int)ExMessageBox.Show(900, StartupBase.SasObj, "Có hóa đơn chưa khai báo mã khách hàng trên phần mềm kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }
                DataRowView[] arrayVT = (from DataRowView x in dataView
                                         where (bool)x["chon"] && x["ma_vt"].ToString().Trim().Equals("")
                                         orderby x["ngay_ct0"]
                                         select x).ToArray();
                if (arrayVT.Length > 0)
                {
                    int num = (int)ExMessageBox.Show(910, StartupBase.SasObj, "Có hóa đơn chưa khai báo mã vật tư trên phần mềm kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }

                string list_fkey = string.Join(",", (from x in array
                                                     where x["id_hd"].ToString().Trim() != ""
                                                     select x["id_hd"].ToString().Trim()).ToArray());

                if (list_fkey != "")
                {
                    SqlCommand sqlCommand = new SqlCommand();
                    sqlCommand.CommandText = "select stt_rec from ph71 where id_hd in (select Items from [dbo].[Split](@strList,',')) UNION select stt_rec from ph31 where id_hd in (select Items from [dbo].[Split](@strList,','))";
                    sqlCommand.Parameters.Add("@strList", SqlDbType.NVarChar).Value = list_fkey;
                    DataTable dataTable = StartupBase.SasObj.ExcuteReader(sqlCommand).Tables[0];
                    if (dataTable.Rows.Count > 0)
                    {
                        if (ExMessageBox.Show(1625, StartupBase.SasObj, "Các hóa đơn đã có. Có tạo lại không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                        {
                            return;
                        }
                        for (int index = 0; index < dataTable.Rows.Count; ++index)
                        {
                            string exc = "";
                            if (dataTable.Rows[index]["stt_rec"].ToString().Trim() == "PN1")
                            {
                                exc = string.Format("EXEC [DeleteVoucher] 'PN1','" + dataTable.Rows[index]["stt_rec"].ToString().Trim() + "'");
                            }
                            else
                            {
                                exc = string.Format("EXEC [DeleteVoucher] 'PNA','" + dataTable.Rows[index]["stt_rec"].ToString().Trim() + "'");
                            }
                            StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(exc));
                        }
                    }
                }

                DataRecord dataRecord = StartUp.obrowseBKCT.ActiveRecord as DataRecord;
                DataRow rowFromBrowse = (dataRecord.DataItem as DataRowView).Row;

                string mau_hddt = rowFromBrowse["kh_mau_hd0"].ToString();
                string so_seri_hddt = rowFromBrowse["so_seri0"].ToString();

                string listSo_ct = string.Join(", ", array.Select((DataRowView x) => x["so_ct0"].ToString().Trim()).ToArray());

                FrmTaoHDA frmTaoHDA = new FrmTaoHDA();
                frmTaoHDA.Title = "Tao hoa don mua hang";
                frmTaoHDA.txtso_ct1.Text = listSo_ct;
                frmTaoHDA.txtMa_qs.Filter = "ma_cts like '%PNA%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n AND [user_id] = " + StartUp.m_user_id + ")))";
                try
                {
                    frmTaoHDA.txtMa_qs.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_MA_QS_PNA"));
                    frmTaoHDA.txtMa_qs_pc.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_MA_QS_PC"));
                    frmTaoHDA.txtma_kho_pna.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_MA_KHO_PNA"));
                    frmTaoHDA.txtTk_co.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_TK_CO"));
                    frmTaoHDA.txtTk_no.Text = Convert.ToString(StartupBase.SasObj.GetSysvar("M_HDDVTCT_TK_NO"));
                }
                catch
                { 
                    frmTaoHDA.txtMa_qs.Text = StartUp.m_ma_qs_pna;
                    frmTaoHDA.txtMa_qs_pc.Text = "";
                    frmTaoHDA.txtTk_co.Text = StartUp.m_tk_co;
                    frmTaoHDA.txtTk_no.Text = StartUp.m_tk_no;
                    frmTaoHDA.txtma_kho_pna.Text = StartUp.m_ma_kho_pna;
                }


                frmTaoHDA.Rows = array;
                frmTaoHDA.ShowDialog();
                if (frmTaoHDA.isOk)
                {
                    string ma_qs = frmTaoHDA.txtMa_qs.Text.Trim();
                    string ma_qs_pc = frmTaoHDA.txtMa_qs_pc.Text.Trim();
                    string tk_no = frmTaoHDA.txtTk_no.Text.Trim();
                    string tk_co = frmTaoHDA.txtTk_co.Text.Trim();
                    string ma_kho = frmTaoHDA.txtma_kho_pna.Text.Trim();

                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_MA_QS_PNA", ma_qs);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_MA_QS_PC", ma_qs_pc);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_MA_KHO_PNA", ma_kho);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_TK_CO", tk_co);
                    StartupBase.SasObj.SetSysvar("M_HDDVTCT_TK_NO", tk_no);

                    frmWaiting.Set(100.0);
                    frmWaiting.Show();

                    frmWaiting.Set(200.0);

                    string msg_err = "";
                    int dem_err = 0;
                    string msg_result = "";
                    int dem_result = 0;
                    int demct = array.Length;
                    for (int i = 0; i < demct; i++)
                    {
                        SqlCommand sqlCommand2 = new SqlCommand();
                        string fkeyhd = array[i]["id_hd"].ToString();
                        string fsohd = array[i]["so_ct0"].ToString().Trim();

                        sqlCommand2.CommandText = "Exec [dbo].[BKHDDVTCT_CREATE_PNA] @List, @Ma_dvcs, @user_id, @Ma_qs, @Tk_co, @Tk_no, @Ma_kho";
                        sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartupBase.SasObj.M_ma_dvcs.ToString().Trim();
                        sqlCommand2.Parameters.Add("@List", SqlDbType.VarChar).Value = fkeyhd.ToString().Trim();
                        sqlCommand2.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.m_user_id;
                        sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar).Value = ma_qs.ToString().Trim();
                        sqlCommand2.Parameters.Add("@Tk_co", SqlDbType.VarChar).Value = tk_co.ToString().Trim();
                        sqlCommand2.Parameters.Add("@Tk_no", SqlDbType.VarChar).Value = tk_no.ToString().Trim();
                        sqlCommand2.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = ma_kho.ToString().Trim();

                        DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);
                        DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                        if (dataTable2.Rows[0]["YN"].ToString().Trim() == "1")
                        {
                            msg_result += (string.IsNullOrEmpty(msg_result) ? "" : "; ") + fsohd;
                            dem_result++;

                            string sqlCreatePC1 = string.Format("EXEC [dbo].[BKHDDVTCT_PNA_TAOPC] '{0}','{1}'", fkeyhd.ToString().Trim(), ma_qs_pc);
                            StartupBase.SasObj.ExcuteReader(new SqlCommand(sqlCreatePC1));
                        }
                        else
                        {
                            msg_err += (string.IsNullOrEmpty(msg_err) ? "" : "; ") + fsohd;
                            dem_err++;
                        }
                    }

                    if (!string.IsNullOrEmpty(msg_result))
                    {
                        int num4 = (int)MessageBox.Show("Đã thực hiện thành công (" + dem_result.ToString() + " Số hóa đơn) : " + msg_result, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }

                    if (!string.IsNullOrEmpty(msg_err))
                    {
                        int num5 = (int)MessageBox.Show("Lỗi thực hiện (" + dem_err.ToString() + " số hóa đơn) : " + msg_err, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Error);
                    }
                    StartUp.CallGridReportBKCT(false);
                }
            }
            catch (Exception ex)
            {
                frmWaiting.Hide();
                int i = (int)MessageBox.Show(ex.Message);
            }
            finally
            {
                frmWaiting.Hide();
                frmWaiting.Close();
            }
        }

    }
}
