using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDefine;
using SasFormBrowes;
using System;
using System.Linq;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace TKTCNKD
{
    public class Gltctm15Edit
    {
        public static SasFormBrowes.FormBrowse oBrowse = (SasFormBrowes.FormBrowse)null;
        public DataSet ds = (DataSet)null;
        public string tableName = "";
        public string order = "";
        public string strBrowse = "";
        public string title = "";
        public string F2Pro;
        public string F3Pro;
        public string F4Pro;
        public string F8Pro;

        public void Edit(DataRowView item)
        {
            this.tableName = item["page"].ToString().Trim();
            this.order = item["order"].ToString().Trim();
            this.title = !(StartupBase.M_LAN == "V") ? item["title2"].ToString().Trim() : item["title"].ToString().Trim();
            this.F2Pro = item["f2"].ToString();
            this.F3Pro = item["f3"].ToString();
            this.F4Pro = item["f4"].ToString();
            this.F8Pro = item["f8"].ToString();
            string cmdText = string.Format("SELECT * FROM TT40CNKD01Mau WHERE mau = '{0}' AND page = '{1}' ORDER BY [{2}]", "", this.tableName, this.order);
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
            if (dataSet == null || dataSet.Tables.Count == 0)
                return;
            this.strBrowse = !(StartupBase.M_LAN == "V") ? item["field2"].ToString() : item["field"].ToString();
            Gltctm15Edit.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, dataSet.Tables[0].DefaultView, this.strBrowse);
            Gltctm15Edit.oBrowse.F2 += new SasFormBrowes.FormBrowse.GridKeyUp_F2(this.oBrowse_F2);
            Gltctm15Edit.oBrowse.frmBrw.KeyDown += new KeyEventHandler(this.frmBrw_KeyDown);
            Gltctm15Edit.oBrowse.F3 += new SasFormBrowes.FormBrowse.GridKeyUp_F3(this.oBrowse_F3);
            Gltctm15Edit.oBrowse.F4 += new SasFormBrowes.FormBrowse.GridKeyUp_F4(this.oBrowse_F4);
            Gltctm15Edit.oBrowse.F8 += new SasFormBrowes.FormBrowse.GridKeyUp_F8(this.oBrowse_F8);
            Gltctm15Edit.oBrowse.DataGrid.Loaded += new RoutedEventHandler(this.DataGrid_Loaded);
            object name = Gltctm15Edit.oBrowse.frmBrw.ToolBar.FindName("tbReport");
            if (name != null)
            {
                ToolBar toolBar = name as ToolBar;
                (toolBar.Items[0] as ToolBarButton).Visibility = Visibility.Collapsed;
                (toolBar.Items[2] as ToolBarButton).Visibility = Visibility.Collapsed;
                (toolBar.Items[3] as ToolBarButton).Visibility = Visibility.Collapsed;
                (toolBar.Items[5] as ToolBarButton).Visibility = Visibility.Collapsed;
                ToolBarButton toolBarButton1 = new ToolBarButton();
                toolBarButton1.BorderBrush = (Brush)Brushes.Transparent;
                toolBarButton1.Name = "btnF4";
                toolBarButton1.Text = "Mới";
                toolBarButton1.ToolTip = "F4";
                toolBarButton1.ImagePath = "Images\\AddNew.png";
                toolBarButton1.Click += new RoutedEventHandler(this.f4Button_Click);
                toolBar.Items.Insert(0, toolBarButton1);
                ToolBarButton toolBarButton2 = new ToolBarButton();
                toolBarButton2.BorderBrush = (Brush)Brushes.Transparent;
                toolBarButton2.Name = "btnF2";
                toolBarButton2.Text = "Xem";
                toolBarButton2.ToolTip = "F2";
                toolBarButton2.ImagePath = "Images\\View.png";
                toolBarButton2.Click += new RoutedEventHandler(this.f2Button_Click);
                toolBar.Items.Insert(4, toolBarButton2);
                ToolBarButton toolBarButton3 = new ToolBarButton();
                toolBarButton3.BorderBrush = (Brush)Brushes.Transparent;
                toolBarButton3.Name = "btnctrlF4";
                toolBarButton3.Text = "Sao chép";
                toolBarButton3.ToolTip = "Ctrl + F4";
                toolBarButton3.ImagePath = "Images\\Copy.png";
                toolBarButton3.Click += new RoutedEventHandler(this.ctrf4Button_Click);
                toolBar.Items.Insert(5, toolBarButton3);
                ToolBarButton toolBarButton4 = new ToolBarButton();
                toolBarButton4.BorderBrush = (Brush)Brushes.Transparent;
                toolBarButton4.Name = "btnF8";
                toolBarButton4.Text = "Xoá";
                toolBarButton4.ToolTip = "F8";
                toolBarButton4.ImagePath = "Images\\Delete.png";
                toolBarButton4.Click += new RoutedEventHandler(this.f8Button_Click);
                toolBar.Items.Insert(6, toolBarButton4);
            }
            Gltctm15Edit.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(this.title);
            SysFunc.LoadIcon((Window)Gltctm15Edit.oBrowse.frmBrw);
            Gltctm15Edit.oBrowse.frmBrw.LanguageID = "TKTCNKDEdit";
            Gltctm15Edit.oBrowse.ShowDialog();
        }

        private void DataGrid_Loaded(object sender, RoutedEventArgs e)
        {
            XamDataGrid grid = sender as XamDataGrid;
            grid.Dispatcher.BeginInvoke((Delegate)new Action(() => grid.FieldLayouts[0].SortedFields.Add(new FieldSortDescription(this.order, ListSortDirection.Ascending, false))), DispatcherPriority.Background);
        }

        private void frmBrw_KeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.IsKeyDown(Key.F4) && Keyboard.Modifiers == ModifierKeys.Control)
                this.ctrf4Button_Click((object)null, (RoutedEventArgs)null);
            if (!Keyboard.IsKeyDown(Key.F3) || Keyboard.Modifiers != ModifierKeys.Control)
                return;
            FrmStrBrowse2 frmStrBrowse2 = new FrmStrBrowse2(this.strBrowse, StartupBase.SasObj.M_ConnectString, StartupBase.M_LAN);
            frmStrBrowse2.ShowDialog();
            if (frmStrBrowse2.isOk)
            {
                string cmdText;
                if (StartupBase.M_LAN.Equals("V"))
                    cmdText = "UPDATE TT40CNKD01 SET field = N'" + frmStrBrowse2.txtStrBrowse.Text + "' WHERE page LIKE '" + this.tableName + "'";
                else
                    cmdText = "UPDATE TT40CNKD01 SET field2 = N'" + frmStrBrowse2.txtStrBrowse.Text + "' WHERE page LIKE '" + this.tableName + "'";
                StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(cmdText));
            }
        }

        private void ctrf4Button_Click(object sender, RoutedEventArgs e)
        {
            if (Gltctm15Edit.oBrowse.ActiveRecord == null || Gltctm15Edit.oBrowse.ActiveRecord is FilterRecord)
                return;
            DataRowView dataItem = Gltctm15Edit.oBrowse.ActiveRecord.DataItem as DataRowView;
            DataRowView dataRowView = dataItem.DataView.AddNew();
            dataRowView.Row.ItemArray = dataItem.Row.ItemArray;
            Gltctm15Edit.Call(ActionTask.Copy, dataRowView, this.F4Pro);
        }

        private void f2Button_Click(object sender, RoutedEventArgs e)
        {
            this.oBrowse_F2((object)null, (EventArgs)null);
        }

        private void f4Button_Click(object sender, RoutedEventArgs e)
        {
            this.oBrowse_F4((object)null, (EventArgs)null);
        }

        private void f8Button_Click(object sender, RoutedEventArgs e)
        {
            this.oBrowse_F8((object)null, (EventArgs)null);
        }

        private void oBrowse_F8(object sender, EventArgs e)
        {
            if (Gltctm15Edit.oBrowse.ActiveRecord == null || Gltctm15Edit.oBrowse.ActiveRecord is FilterRecord)
                return;
            Gltctm15Edit.Call(ActionTask.Delete, Gltctm15Edit.oBrowse.ActiveRecord.DataItem as DataRowView, this.F8Pro);
        }

        private void oBrowse_F4(object sender, EventArgs e)
        {
            if (Gltctm15Edit.oBrowse.ActiveRecord == null || Gltctm15Edit.oBrowse.ActiveRecord is FilterRecord)
                return;
            DataRowView dataItem = Gltctm15Edit.oBrowse.ActiveRecord.DataItem as DataRowView;
            DataRowView dataRowView = dataItem.DataView.AddNew();
            dataRowView["mau"] = dataItem["mau"];
            dataRowView["page"] = dataItem["page"];
            Gltctm15Edit.Call(ActionTask.Add, dataRowView, this.F4Pro);
        }

        private void oBrowse_F3(object sender, EventArgs e)
        {
            if (Gltctm15Edit.oBrowse.ActiveRecord == null || Gltctm15Edit.oBrowse.ActiveRecord is FilterRecord)
                return;
            DataRowView dataItem = Gltctm15Edit.oBrowse.ActiveRecord.DataItem as DataRowView;
            object[] itemArray1 = dataItem.Row.ItemArray;
            Gltctm15Edit.Call(ActionTask.Edit, dataItem, this.F3Pro);
            object[] itemArray2 = dataItem.Row.ItemArray;
            for (int index = 0; index < itemArray1.Length; ++index)
            {
                if (itemArray1[index].ToString() != itemArray2[index].ToString())
                {
                    string cmdText = string.Format("UPDATE TT40CNKD01Mau SET host_name = '{4}' WHERE mau='{0}' AND page='{1}' AND ma_so='{2}' AND stt = '{3}'", dataItem["mau"].ToString(), dataItem["page"].ToString(), dataItem["ma_so"].ToString(), dataItem["stt"].ToString(), StartUp.host_name);
                    StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(cmdText));
                    dataItem["host_name"] = StartUp.host_name;
                }
            }
        }

        private void oBrowse_F2(object sender, EventArgs e)
        {
            if (Gltctm15Edit.oBrowse.ActiveRecord == null || Gltctm15Edit.oBrowse.ActiveRecord is FilterRecord)
                return;
            Gltctm15Edit.Call(ActionTask.View, Gltctm15Edit.oBrowse.ActiveRecord.DataItem as DataRowView, this.F2Pro);
        }

        public static void Call(ActionTask mode, DataRowView item, string proItem)
        {
            if (item == null)
                return;
            string[] strArray = proItem.Split(';');
            if (strArray.Length < 3)
                return;
            string sFileName = strArray[0].Trim();
            string name1 = strArray[1].Trim();
            string name2 = strArray[2].Trim();
            string startUpPath = StartupBase.SasObj.M_StartUp_Path;
            StartupBase.SasObj.SynchroFile(".", sFileName);
            try
            {
                if (!File.Exists(startUpPath + sFileName))
                {
                    int num = (int)ExMessageBox.Show(1001, StartupBase.SasObj, string.Format("Không tìm thấy tập tin [{0}].", (startUpPath + sFileName)), "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                    return;
                }
                Assembly.LoadFrom(startUpPath + sFileName).GetType(name1).GetMethod(name2).Invoke((object)null, new object[3]
                {
                  StartupBase.SasObj,
                  mode,
                  item
                });

                if (Gltctm15Edit.oBrowse != null)
                {
                    int index = Gltctm15Edit.oBrowse.ActiveRecord.Index;
                    DataView dataSource = Gltctm15Edit.oBrowse.DataGrid.DataSource as DataView;
                    Gltctm15Edit.oBrowse.DataGrid.DataSource = (IEnumerable)null;
                    Gltctm15Edit.oBrowse.DataGrid.DataSource = (IEnumerable)dataSource;
                    if (index < dataSource.Count)
                        Gltctm15Edit.oBrowse.DataGrid.ActiveRecord = Gltctm15Edit.oBrowse.DataGrid.Records[index];
                }            
            }
            catch (Exception ex)
            {
                return;
            }
            if (Gltctm15Edit.oBrowse == null)
                return;
            Application.Current.MainWindow.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               if (mode == ActionTask.Add && (item != null && item.Row.RowState != DataRowState.Deleted))
               {
                   Record record = Gltctm15Edit.oBrowse.DataGrid.Records.FirstOrDefault<Record>((Func<Record, bool>)(x => (x as DataRecord).DataItem == item));
                   if (record == null)
                       return;
                   Gltctm15Edit.oBrowse.DataGrid.ActiveRecord = record;
                   DataRowView dataItem = (record as DataRecord).DataItem as DataRowView;
                   string cmdText = string.Format("UPDATE TT40CNKD01Mau SET host_name = '{4}' WHERE mau='{0}' AND page='{1}' AND (ma_so='{2}' OR ma_so IS NULL) AND (stt='{3}' OR stt IS NULL)", dataItem["mau"].ToString(), dataItem["page"].ToString(), dataItem["ma_so"].ToString(), dataItem["stt"].ToString(), StartUp.host_name);
                   StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(cmdText));
                   dataItem["host_name"] = StartUp.host_name;
               }
           }), DispatcherPriority.Background);
        }
    }
}
