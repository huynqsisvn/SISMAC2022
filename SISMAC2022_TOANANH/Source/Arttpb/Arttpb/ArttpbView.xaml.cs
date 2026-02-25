using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Themes;
using SasControls;
using SasErrorLib;
using System;
using System.Linq;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Threading;

namespace Arttpb
{
    public partial class ArttpbView : Form
    {
        public static readonly DependencyProperty M_IP_TIENProperty = DependencyProperty.Register("M_IP_TIEN", typeof(string), typeof(ArttpbView), (PropertyMetadata)new UIPropertyMetadata((object)"#,0"));
        private PhanBo pb = new PhanBo();
        private DataTable ph;
        private DataTable ct;
        private CodeValueBindingObject Voucher_Lan0;
        private Style defaultDataRecordCellAreaStyle;

        public ArttpbView()
        {
            this.InitializeComponent();
            this.Width = 960.0;
            this.Height = 680.0;
            this.SetRowColorByTag("tag", "*", Color.FromRgb((byte)248, (byte)241, (byte)192));
        }

        private void loaiPb_Checked(object sender, RoutedEventArgs e)
        {
            if (this.grdCt == null)
                return;
            RadioButton radioButton = sender as RadioButton;
            this.grdCt.FieldLayouts[0].SortedFields.Clear();
            if (radioButton.Name == "pbHd")
            {
                this.grdCt.FieldLayouts[0].SortedFields.Add(new FieldSortDescription("ngay_ct", ListSortDirection.Ascending, false));
                this.grdCt.FieldLayouts[0].SortedFields.Add(new FieldSortDescription("so_ct", ListSortDirection.Ascending, false));
            }
            else
                this.grdCt.FieldLayouts[0].SortedFields.Add(new FieldSortDescription("ngay_dh", ListSortDirection.Ascending, false));
        }

        public override void EditLanguage()
        {
            base.EditLanguage();
            this.ChangeLanguage(StartupBase.M_LAN);
        }

        public void SetRowColorByTag(string ColumnTag, string ArrValue, Color color)
        {
            this.defaultDataRecordCellAreaStyle = this.grdCt.FieldLayoutSettings.DataRecordCellAreaStyle;
            Style style = new Style(typeof(DataRecordCellArea));
            style.BasedOn = this.defaultDataRecordCellAreaStyle != null ? this.defaultDataRecordCellAreaStyle : DataPresenterResourceSet<DataPresenterOffice2k7Blue.Locator>.DataRecordCellArea;
            Binding binding = new Binding("Record.DataItem." + ColumnTag);
            binding.RelativeSource = new RelativeSource(RelativeSourceMode.Self);
            Setter setter = new Setter(Control.BackgroundProperty, (object)new SolidColorBrush(color));
            string[] strArray = ArrValue.Split(';');
            DataTrigger[] dataTriggerArray = new DataTrigger[strArray.Length];
            for (int index = 0; index < strArray.Length; ++index)
            {
                dataTriggerArray[index] = new DataTrigger();
                dataTriggerArray[index].Binding = (BindingBase)binding;
                dataTriggerArray[index].Value = (object)strArray[index];
                dataTriggerArray[index].Setters.Add((SetterBase)setter);
                style.Triggers.Add((TriggerBase)dataTriggerArray[index]);
            }
            try
            {
                this.grdCt.FieldLayoutSettings.DataRecordCellAreaStyle = style;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void Form_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None)
            {
                switch (e.Key)
                {
                    case Key.Escape:
                        e.Handled = true;
                        this.Close();
                        break;
                    case Key.F5:
                        this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                        this.Refresh();
                        break;
                }
            }
            if (Keyboard.Modifiers != ModifierKeys.Control || e.Key != Key.Tab)
                return;
            if (this.grdPh.IsFocused)
            {
                if (this.grdCt.ActiveRecord == null && this.grdCt.Records.Count > 0)
                    this.grdCt.ActiveRecord = this.grdCt.Records[0];
                this.grdCt.Focus();
            }
            else if (this.grdCt.IsFocused)
                this.Btn_pb.Focus();
        }

        private void Refresh()
        {
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.CmdQuery);
            if (dataSet == null || dataSet.Tables.Count < 2)
                return;
            this.SetSource(dataSet.Tables[0], dataSet.Tables[1]);
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.Voucher_Lan0 = (CodeValueBindingObject)this.FindResource((object)"Voucher_Lan0");
            this.Voucher_Lan0.Value = StartupBase.M_LAN.Equals("V");
            Style resource = (Style)this.FindResource((object)"numStyle");
            this.SetSource(this.ph, this.ct);
            this.grdPh.Focus();
            this.ChangeLanguage(StartupBase.M_LAN);
            if (!(StartUp.Ma_nt == StartUp.M_Ma_nt0))
                return;
            this.grdPh.FieldLayouts[0].Fields["t_tien_nt"].Settings.EditorStyle = resource;
            this.grdPh.FieldLayouts[0].Fields["da_pb"].Settings.EditorStyle = resource;
            this.grdPh.FieldLayouts[0].Fields["tien_chua_pb"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["tien_hd"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["t_tien_dt"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["tien_con_pt0"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["tien_dt"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["tien_con_pt"].Settings.EditorStyle = resource;
        }

        private void grdPh_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            BasicGridView basicGridView = sender as BasicGridView;
            if (basicGridView.ActiveRecord == null)
                return;
            DataRecord rec = basicGridView.ActiveRecord as DataRecord;
            if (rec is FilterRecord)
                return;
            string _stt_rec = rec.Cells["stt_rec"].Value.ToString();
            string _ma_dvcs = rec.Cells["ma_dvcs"].Value.ToString();
            string _ma_kh = rec.Cells["ma_kh"].Value.ToString();
            string _tk_i = rec.Cells["tk_i"].Value.ToString();
            string _ma_nt = rec.Cells["ma_nt"].Value.ToString();
            this.ct.DefaultView.RowFilter = this.GetFilter(_ma_dvcs, _ma_kh, _tk_i, _ma_nt, false);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               string str = "SELECT stt_rec_tt, SUM(ISNULL(tien_dt, 0)) tien_dt FROM cttt20  WHERE stt_rec = '" + _stt_rec + "' AND tk = '" + _tk_i + "' GROUP BY stt_rec_tt ";
               Debug.WriteLine(str);
               DataSet dataSet1 = StartupBase.SasObj.ExcuteReader(new SqlCommand(str));
               DataRowCollection dataRowCollection1 = (DataRowCollection)null;
               if (dataSet1 != null && dataSet1.Tables.Count > 0 && dataSet1.Tables[0].Rows.Count > 0)
               {
                   dataSet1.Tables[0].PrimaryKey = new DataColumn[1]
              {
            dataSet1.Tables[0].Columns[0]
               };
                   dataRowCollection1 = dataSet1.Tables[0].Rows;
               }
               string[] array = this.ct.DefaultView.Cast<DataRowView>().Select<DataRowView, string>((Func<DataRowView, string>)(x => x["stt_rec"].ToString())).ToArray<string>();
               string cmdText = "SELECT stt_rec_tt, SUM(ISNULL(tien_dt, 0)) tien_dt FROM cttt20  WHERE stt_rec != '" + _stt_rec + "' AND dbo.InList(stt_rec_tt, '" + string.Join(",", array) + "', ',') = 1 AND tk = '" + _tk_i + "' GROUP BY stt_rec_tt ";
               DataSet dataSet2 = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
               DataRowCollection dataRowCollection2 = (DataRowCollection)null;
               if (dataSet2 != null && dataSet2.Tables.Count > 0 && dataSet2.Tables[0].Rows.Count > 0)
               {
                   dataSet2.Tables[0].PrimaryKey = new DataColumn[1]
              {
            dataSet2.Tables[0].Columns[0]
               };
                   dataRowCollection2 = dataSet2.Tables[0].Rows;
               }
               Decimal num1 = new Decimal(0);
               Decimal num2 = new Decimal(0);
               foreach (DataRow row in this.ct.Rows)
               {
                   DataRow dataRow;
                   if (dataRowCollection2 != null && (dataRow = dataRowCollection2.Find(row["stt_rec"])) != null)
                   {
                       row["t_tien_dt"] = dataRow["tien_dt"];
                   }
                   else
                   {
                       row["tien_con_pt"] = row["tien_hd"];
                       row["t_tien_dt"] = 0;
                   }
                   if (dataRowCollection1 != null && (dataRow = dataRowCollection1.Find(row["stt_rec"])) != null)
                   {
                       row["tien_dt"] = dataRow["tien_dt"];
                   }
                   else
                   {
                       row["tien_dt"] = 0;
                   }
                 
                   row["tien_con_pt0"] = (PhanBo.ToDec(row["tien_hd"]) - PhanBo.ToDec(row["t_tien_dt"]));
                   Decimal dec;
                   row["tien_con_pt"] = (PhanBo.ToDec(row["tien_con_pt0"]) - (dec = PhanBo.ToDec(row["tien_dt"])));
                   num1 += dec;
               }
               rec.Cells["da_pb"].Value = num1;
               rec.Cells["tien_chua_pb"].Value = (PhanBo.ToDec(rec.Cells["t_tien_nt"].Value) - num1);
               this.ct.AcceptChanges();
               this.ct.DefaultView.RowFilter = this.GetFilter(_ma_dvcs, _ma_kh, _tk_i, _ma_nt, true);
           }), DispatcherPriority.Background);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               try
               {
                   string cmdText = "SELECT a.stt_rec_tt, a.date_pb, a.time_pb, a.user_id_pb, b.user_name as user_name_pb FROM cttt20 a LEFT JOIN userinfo b ON a.user_id_pb = b.user_id WHERE a.stt_rec = '" + _stt_rec + "'";
                   DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
                   DataRowCollection dataRowCollection = (DataRowCollection)null;
                   if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                   {
                       dataSet.Tables[0].PrimaryKey = new DataColumn[1]
                  {
              dataSet.Tables[0].Columns[0]
                 };
                       dataRowCollection = dataSet.Tables[0].Rows;
                   }
                   DataRow dataRow = (DataRow)null;
                   foreach (DataRow row in (InternalDataCollectionBase)this.ct.Rows)
                   {
                       if (dataRowCollection != null && (dataRow = dataRowCollection.Find(row["stt_rec"])) != null)
                       {
                           row["tag"] = "*";
                           row["date_pb"] = dataRow["date_pb"];
                           row["time_pb"] = dataRow["time_pb"];
                           row["user_id_pb"] = dataRow["user_id_pb"];
                           row["user_name_pb"] = dataRow["user_name_pb"];
                       }
                       else
                       {
                           row["tag"] = "";
                           row["date_pb"] = DBNull.Value;
                           row["time_pb"] = DBNull.Value;
                           row["user_id_pb"] = DBNull.Value;
                           row["user_name_pb"] = DBNull.Value;
                       }
                   }
                   if (this.grdCt.Records.Count <= 0)
                       return;
                   this.grdCt.ActiveRecord = this.grdCt.Records[0];
               }
               catch (Exception ex)
               {
                   Debug.WriteLine(ex.Message);
               }
           }), DispatcherPriority.Background);
        }

        private string GetFilter(string ma_dvcs, string ma_kh, string tk, string ma_nt, bool tag)
        {
            string str;
            if (StartUp.M_PB_DVCS_CK == "1")
                str = string.Format("ma_dvcs like '{0}' AND ma_kh like '{1}' AND tk like '{2}' AND ma_nt LIKE '{3}'", (object)ma_dvcs, (object)ma_kh, (object)tk, (object)ma_nt);
            else
                str = string.Format("ma_kh like '{0}' AND tk like '{1}' AND ma_nt LIKE '{2}'", (object)ma_kh, (object)tk, (object)ma_nt);
            if (tag)
                str += " AND (tag = '*' OR tien_con_pt0 <> 0 OR tien_dt <> 0 OR tien_con_pt <> 0)";
            return str;
        }

        private void pb_Click(object sender, RoutedEventArgs e)
        {
            if (this.grdPh.Records.Count == 0 || this.grdCt.Records.Count == 0)
            {
                int num1 = (int)ExMessageBox.Show(-2625, StartupBase.SasObj, "Không có chứng từ để phân bổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                if (this.grdPh.ActiveRecord == null || this.grdPh.ActiveRecord is FilterRecord)
                    return;
                this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                PhanBo pb = this.pb;
                DataRecord activeRecord = this.grdPh.ActiveRecord as DataRecord;
                BasicGridView grdCt = this.grdCt;
                bool? isChecked = this.pbHd.IsChecked;
                int num2 = (!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 ? 0 : 1;
                pb.Auto(activeRecord, grdCt, (LoaiPb)num2);
            }
        }

        private void xoa_Click(object sender, RoutedEventArgs e)
        {
            if (this.grdPh.ActiveRecord == null || this.grdPh.ActiveRecord is FilterRecord)
                return;
            this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
            this.pb.Delete(this.grdPh.ActiveRecord as DataRecord, this.grdCt);
        }

        private void pb_f3_Click(object sender, RoutedEventArgs e)
        {
            if (this.grdPh.ActiveRecord == null || this.grdPh.ActiveRecord is FilterRecord)
                return;
            this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
            if (this.grdPh.ActiveRecord == null || this.grdCt.ActiveRecord == null)
                return;
            this.pb.F3(this.grdPh.ActiveRecord as DataRecord, this.grdCt.ActiveRecord as DataRecord);
        }

        private void xoa_f8_Click(object sender, RoutedEventArgs e)
        {
            if (this.grdPh.ActiveRecord == null || this.grdPh.ActiveRecord is FilterRecord)
                return;
            this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
            if (this.grdPh.ActiveRecord == null || this.grdCt.ActiveRecord == null)
                return;
            this.pb.F8(this.grdPh.ActiveRecord as DataRecord, this.grdCt.ActiveRecord as DataRecord);
        }

        private void huy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        public void SetSource(DataTable ph, DataTable ct)
        {
            int indexPh = 0;
            int indexCt = 0;
            if (this.grdPh.ActiveRecord != null)
                indexPh = this.grdPh.ActiveRecord.Index;
            if (this.grdCt.ActiveRecord != null)
                indexCt = this.grdCt.ActiveRecord.Index;
            if (ph != null && ct != null)
            {
                if (ph.Rows.Count > 0)
                {
                    string maNt0 = StartUp.M_Ma_nt0;
                    foreach (DataRow row in (InternalDataCollectionBase)ph.Rows)
                    {
                        if (row["ma_nt"].Equals((object)maNt0))
                        {
                            row["ty_gia"] = (object)DBNull.Value;
                            row["ty_giaf"] = (object)DBNull.Value;
                        }
                    }
                    string ma_dvcs = ph.Rows[0]["ma_dvcs"].ToString().Trim();
                    string ma_kh = ph.Rows[0]["ma_kh"].ToString().Trim();
                    string tk = ph.Rows[0]["tk_i"].ToString().Trim();
                    string ma_nt = ph.Rows[0]["ma_nt"].ToString().Trim();
                    ct.DefaultView.RowFilter = this.GetFilter(ma_dvcs, ma_kh, tk, ma_nt, true);
                }
                else
                    ct.DefaultView.RowFilter = "1=0";
            }
            if (this.ph != ph)
                this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.grdPh.DataSource = (IEnumerable)ph.DefaultView), DispatcherPriority.Background);
            if (this.ct != ct)
                this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.grdCt.DataSource = (IEnumerable)ct.DefaultView), DispatcherPriority.Background);
            this.ph = ph;
            this.ct = ct;
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               try
               {
                   if (indexPh >= this.grdPh.Records.Count)
                       indexPh = this.grdPh.Records.Count - 1;
                   if (indexCt >= this.grdCt.Records.Count)
                       indexCt = this.grdCt.Records.Count - 1;
                   if (this.grdPh.Records.Count > 0 && indexPh >= 0)
                       this.grdPh.ActiveRecord = this.grdPh.Records[indexPh];
                   if (this.grdCt.Records.Count <= 0 || indexCt < 0)
                       return;
                   this.grdCt.ActiveRecord = this.grdCt.Records[indexCt];
               }
               catch (Exception ex)
               {
               }
           }), DispatcherPriority.Background);
        }

        private void grdCt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            e.Handled = true;
            this.Close();
        }

        private void grdCt_FieldLayoutInitialized(object sender, FieldLayoutInitializedEventArgs e)
        {
            bool? isChecked = this.pbHd.IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
                this.loaiPb_Checked((object)this.pbHd, (RoutedEventArgs)null);
            else
                this.loaiPb_Checked((object)this.pbTt, (RoutedEventArgs)null);
        }
    }
}
