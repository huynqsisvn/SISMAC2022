using Infragistics.Windows.Controls;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using SasControls;
using SasControls.ControlLib;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Threading;
using SasFormBrowes;

namespace TKTCNKD
{
    public partial class Gltctm15X : Form
    {
        private Gltctm15Mau mau = (Gltctm15Mau)null;
        public bool loadCompeleted = false;
        private DataRecord _dr2 = (DataRecord)null;
        private DataRecord _dr16 = (DataRecord)null;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        public Gltctm15X()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void btnXem_Click(object sender, RoutedEventArgs e)
        {
            this.ViewTamplate();
        }

        private void btnExport_Click(object sender, RoutedEventArgs e)
        {
            this.Load();
            //this.Dispatcher.BeginInvoke((Delegate)new Action(() => Gltctm15In.Export((DataRecord)null, 1, 29)), DispatcherPriority.Background);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => Gltctm15In.Export((DataRecord)null, 1, 3)), DispatcherPriority.Background);
        }

        private void frmGltctm15X_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtMautt.DisplayMemberPath = StartupBase.M_LAN.Equals("V") ? "chi_tieu" : "chi_tieu2";
            this.txtMautt.ItemsSource = (IEnumerable)StartUp.TT40CNKD01.DefaultView;
            this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.frmGltctm15X.FindResource((object)"Voucher_Ma_nt0");
            this.Voucher_Lan0 = (CodeValueBindingObject)this.frmGltctm15X.FindResource((object)"Voucher_Lan0");
            this.Voucher_Lan0.Text = StartupBase.M_LAN;
            this.Voucher_Lan0.Value = StartupBase.M_LAN.Equals("V");
            this.Voucher_Ma_nt0.Text = StartUp.M_ma_nt0;
            this.Voucher_Ma_nt0.Value = true;
            this.LanguageProvider.Language = StartupBase.M_LAN;
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               this.mau = new Gltctm15Mau();
               this.txtMautt.SelectedIndex = 0;
           }), DispatcherPriority.Background);
            StartUp.dgw = new List<XamDataGrid[]>()
      {
        new XamDataGrid[1]{ (XamDataGrid) this.dgvP02_1 },
        new XamDataGrid[1]{ (XamDataGrid) this.dgvP03_1 },
        new XamDataGrid[1]{ (XamDataGrid) this.dgvP04_1 },
      };
        }

        private void Gltctm15X_Closing(object sender, CancelEventArgs e)
        {
            this.OnSave((object)null, (RoutedEventArgs)null);
        }


        private void dgvP02_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            BasicGridView basicGridView = sender as BasicGridView;
            if (basicGridView.ActiveRecord == null)
                return;
            this.txtP02.DataContext = (basicGridView.ActiveRecord as DataRecord).DataItem;
            this.txtP03.DataContext = (basicGridView.ActiveRecord as DataRecord).DataItem;
            this.txtP04.DataContext = (basicGridView.ActiveRecord as DataRecord).DataItem;
            this._dr2 = (sender as BasicGridView).ActiveRecord as DataRecord;
        }

        private void dgvP03_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            BasicGridView basicGridView = sender as BasicGridView;
            if (basicGridView.ActiveRecord == null)
                return;
        }

        private void Gltctm15X_PreviewKeyUp(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers != ModifierKeys.None)
                return;
            switch (e.Key)
            {
                case Key.F2:
                    this.ViewTamplate();
                    break;
                case Key.F7:
                    this.OnPrint((object)null, (RoutedEventArgs)null);
                    break;
            }
        }

        private void ViewTamplate()
        {
            if (this.mau == null || this.txtMautt.SelectedItem == null)
                return;
            string page = (this.txtMautt.SelectedItem as DataRowView)["page"].ToString().Trim();
            BasicGridView basicGridView = (BasicGridView)null;
            foreach (XamDataGrid[] xamDataGridArray in StartUp.dgw)
            {
                GridLayout parentControl2 = ControlFunction.GetParentControl2((FrameworkElement)xamDataGridArray[0], typeof(GridLayout)) as GridLayout;
                if (parentControl2.Name == page)
                {
                    basicGridView = this.GetView2((UIElement)parentControl2);
                    break;
                }
            }
            if (basicGridView == null)
                return;
            Record activeRecord = basicGridView.ActiveRecord;
            if (activeRecord == null || (activeRecord as DataRecord).DataItem == null)
                return;
            this.mau.View((activeRecord as DataRecord).DataItem as DataRowView, page);
        }

        private BasicGridView GetView2(UIElement item)
        {
            if (item is BasicGridView && item.IsKeyboardFocusWithin)
                return item as BasicGridView;
            if (item is Panel)
            {
                foreach (UIElement child in (item as Panel).Children)
                {
                    BasicGridView view2 = this.GetView2(child);
                    if (view2 != null)
                        return view2;
                }
            }
            return item is ContentControl ? this.GetView2((item as ContentControl).Content as UIElement) : (BasicGridView)null;
        }

        public void Load(XamDataGrid[] item)
        {
            try
            {
                string page = item[0].Tag.ToString();
                DataTable table = StartUp.dsGltctm15.Tables[page];
                    for (int index = 0; index < item.Length; ++index)
                        item[index].DataSource = (IEnumerable)table.DefaultView;
            }
            catch (Exception ex)
            {
                Debug.WriteLine(ex.Message);
            }
        }
     
        private void OnSave(object sender, RoutedEventArgs e)
        {
            if (sender == null && ExMessageBox.Show(1122, StartupBase.SasObj, "Có muốn lưu dữ liệu không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) == MessageBoxResult.No)
                return;
            this.Load();
            Gltctm15Luu gltctm15Luu = new Gltctm15Luu();
            if (StartupBase.M_LAN != "V")
                gltctm15Luu.Title = "Saved list";
            gltctm15Luu.DataSource = StartUp.dsGltctm15;
            gltctm15Luu.ShowDialog();
        }

        private void OnView(object sender, RoutedEventArgs e)
        {
            if (!this.loadCompeleted)
                return;
            this.ViewTamplate();
        }

        private void Load()
        {
            foreach (DataRowView dataRowView in this.txtMautt.ItemsSource)
            {
                string name = dataRowView["page"].ToString().Trim();
                if (!StartUp.dsGltctm15.Tables.Contains(name))
                {
                    StartUp._cmdGetData.CommandText = dataRowView["procedure"].ToString();
                    StartUp._cmdGetData.Parameters["@Page"].Value = name;
                    DataTable table = StartupBase.SasObj.ExcuteReader(StartUp._cmdGetData).Tables[0].Copy();
                    table.TableName = name;
                    StartUp.dsGltctm15.Tables.Add(table);
                }
            }
            foreach (XamDataGrid[] xamDataGridArray in StartUp.dgw)
            {
                GridLayout parentControl2 = ControlFunction.GetParentControl2((FrameworkElement)xamDataGridArray[0], typeof(GridLayout)) as GridLayout;
                this.Load(xamDataGridArray);
            }
        }

        private void OnPrint(object sender, RoutedEventArgs e)
        {
            this.Load();
            
            if (!StartUp.dsGltctm15.Tables.Contains("tblInfo"))
                StartUp.dsGltctm15.Tables.Add(StartUp.dtInfo);
            Gltctm15In gltctm15In = new Gltctm15In();
            if (StartupBase.M_LAN != "V")
                gltctm15In.Title = "Report form list";
            DataSet dataSet = new DataSet();
            dataSet.Tables.Add(StartUp.dsGltctm15.Tables["tblInfo"].Copy());
            for (int index1 = 0; index1 < StartUp.dsGltctm15.Tables.Count; ++index1)
            {
                if (StartUp.dsGltctm15.Tables[index1].TableName.Trim() != "tblInfo")
                {
                    string index2 = StartUp.dsGltctm15.Tables[index1].TableName.Trim();
                    StartUp.dsGltctm15.Tables[index2].AcceptChanges();
                    DataTable table11 = StartUp.dsGltctm15.Tables[index2].Clone();
                    DataRow[] dataRowArray = StartUp.dsGltctm15.Tables[index2].Select("in_ck = 1");
                    if (((IEnumerable<DataRow>)dataRowArray).Any<DataRow>())
                        table11 = ((IEnumerable<DataRow>)dataRowArray).CopyToDataTable<DataRow>();
                    table11.TableName = index2;
                    dataSet.Tables.Add(table11);
                }
            }
            gltctm15In.DsPrint = dataSet;
            gltctm15In.ShowDialog();
        }

        private void OnExit(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void DataGrid_Loaded(object sender, RoutedEventArgs e)
        {
            XamDataGrid grid = (XamDataGrid)sender;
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
            foreach (XamDataGrid[] xamDataGridArray in StartUp.dgw)
            {
                if (xamDataGridArray.Length > 1)
                {
                    for (int index = 0; index < xamDataGridArray.Length; ++index)
                    {
                        RecordFilter recordFilter = new RecordFilter();
                        recordFilter.FieldName = "chapter";
                        recordFilter.Conditions.Add((ICondition)new ComparisonCondition(ComparisonOperator.Equals, (object)(index + 1)));
                        xamDataGridArray[index].FieldLayouts[0].RecordFilters.Add(recordFilter);
                    }
                }
            }
            grid.Loaded -= new RoutedEventHandler(this.DataGrid_Loaded);
        }


        private void dgv_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            string index = (sender as BasicGridView).Tag.ToString();
            DataRow[] dataRowArray = StartUp.dsGltctm15.Tables[index].Select("ma_so LIKE '" + (e.Cell.Record.DataItem as DataRowView)["ma_so"].ToString().Trim() + "'");
            if (dataRowArray.Length != 1)
                return;
            dataRowArray[0][e.Cell.Field.Name] = e.Cell.Value;
        }

        private void TS_PreviewMouseWheel(object sender, MouseWheelEventArgs e)
        {
            ScrollViewer scrollViewer = sender as ScrollViewer;
            if (e.Delta > 0)
                scrollViewer.LineUp();
            else
                scrollViewer.LineDown();
            e.Handled = true;
        }

        private void txtP02_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this._dr2 == null)
                   return;
               DataRow[] dataRowArray = StartUp.dsGltctm15.Tables["TT40CNKD01M2"].Select("ma_so LIKE '" + (this._dr2.DataItem as DataRowView)["ma_so"].ToString().Trim() + "'");
               if (dataRowArray.Length != 1)
                   return;
               dataRowArray[0]["noi_dung"] = (object)(sender as TextBox).Text;
               StartUp.dsGltctm15.Tables["TT40CNKD01M2"].AcceptChanges();
           }));
        }

        private void txtP03_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
            {
                if (this._dr2 == null)
                    return;
                DataRow[] dataRowArray = StartUp.dsGltctm15.Tables["TT40CNKD01M3"].Select("ma_so LIKE '" + (this._dr2.DataItem as DataRowView)["ma_so"].ToString().Trim() + "'");
                if (dataRowArray.Length != 1)
                    return;
                dataRowArray[0]["noi_dung"] = (object)(sender as TextBox).Text;
                StartUp.dsGltctm15.Tables["TT40CNKD01M3"].AcceptChanges();
            }));
        }

        private void txtP04_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
            {
                if (this._dr2 == null)
                    return;
                DataRow[] dataRowArray = StartUp.dsGltctm15.Tables["TT40CNKD01M4"].Select("ma_so LIKE '" + (this._dr2.DataItem as DataRowView)["ma_so"].ToString().Trim() + "'");
                if (dataRowArray.Length != 1)
                    return;
                dataRowArray[0]["noi_dung"] = (object)(sender as TextBox).Text;
                StartUp.dsGltctm15.Tables["TT40CNKD01M4"].AcceptChanges();
            }));
        }

        private void btnRefresh_Click(object sender, RoutedEventArgs e)
        {
            if (ExMessageBox.Show(1123, StartupBase.SasObj, "Các dữ liệu nhập tay sẽ khôi phục về trạng thái ban đầu, có tiếp tục làm mới không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            StartUp.Refresh((this.txtMautt.SelectedItem as DataRowView)["page"].ToString().Trim());
        }

        private void txtQUY_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this._dr16 == null)
                   return;
               DataRow[] dataRowArray = StartUp.dsGltctm15.Tables["QUY"].Select("ma_so LIKE '" + (this._dr16.DataItem as DataRowView)["ma_so"].ToString().Trim() + "'");
               if (dataRowArray.Length != 1)
                   return;
               dataRowArray[0]["noi_dung"] = (object)(sender as TextBox).Text;
               StartUp.dsGltctm15.Tables["QUY"].AcceptChanges();
           }));
        }

        public static bool IsKeyADigit(Key key)
        {
            return key >= Key.D0 && key <= Key.D9 || key >= Key.NumPad0 && key <= Key.NumPad9;
        }
        private void dgvP02_1_GotFocus(object sender, RoutedEventArgs e)
        {
            this.dgvP02_RecordActivated(sender, (RecordActivatedEventArgs)null);
        }

        private void dgvP03_1_GotFocus(object sender, RoutedEventArgs e)
        {
            this.dgvP03_RecordActivated(sender, (RecordActivatedEventArgs)null);
        }

        

        private void txtMautt_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            string name = (this.txtMautt.SelectedItem as DataRowView)["page"].ToString().Trim();
            if (!StartUp.dsGltctm15.Tables.Contains(name))
            {
                StartUp._cmdGetData.CommandText = (this.txtMautt.SelectedItem as DataRowView)["procedure"].ToString();
                StartUp._cmdGetData.Parameters["@Page"].Value = (object)(this.txtMautt.SelectedItem as DataRowView)["page"].ToString();
                
                if(name == "TT40CNKD01M2")
                {
                    DataSet ds = StartupBase.SasObj.ExcuteReader(StartUp._cmdGetData);
                    DataTable table = ds.Tables[0].Copy();
                    table.TableName = name;
                    StartUp.dsGltctm15.Tables.Add(table);

                    DataTable table1 = ds.Tables[1].Copy();
                    table1.TableName = name +"2";
                    StartUp.dsGltctm15.Tables.Add(table1);

                }
                else {
                    DataTable table = StartupBase.SasObj.ExcuteReader(StartUp._cmdGetData).Tables[0].Copy();
                    table.TableName = name;
                    StartUp.dsGltctm15.Tables.Add(table);
                }
                


            }
            foreach (XamDataGrid[] xamDataGridArray in StartUp.dgw)
            {
                GridLayout parentControl2 = ControlFunction.GetParentControl2((FrameworkElement)xamDataGridArray[0], typeof(GridLayout)) as GridLayout;
                if (parentControl2.Name == name)
                {
                    if (((IEnumerable<XamDataGrid>)xamDataGridArray).Any<XamDataGrid>((Func<XamDataGrid, bool>)(x => x.DataSource == null)))
                        this.Load(xamDataGridArray);
                    parentControl2.Visibility = Visibility.Visible;
                }
                else
                    parentControl2.Visibility = Visibility.Hidden;
            }
        }

        private void btnExportXml_Click(object sender, RoutedEventArgs e)
        {
            
            this.Load();

            Glthuetk1nAF4 glthuetk1nAf4 = new Glthuetk1nAF4();
            if (StartupBase.M_LAN == "V")
                glthuetk1nAf4.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Bar"].ToString().Trim());
            else
                glthuetk1nAf4.Title = SysFunc.Cat_Dau(StartUp.drCommandInfo["Bar2"].ToString().Trim());
            glthuetk1nAf4.ShowDialog();
        }
    }
}
