using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Themes;
using SasControls;
using SasErrorLib;
using System;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace Arttpbtnkhac
{
    public partial class ArttpbtnkhacView : Form
    {
        public static readonly DependencyProperty M_IP_TIENProperty = DependencyProperty.Register("M_IP_TIEN", typeof(string), typeof(ArttpbtnkhacView), (PropertyMetadata)new UIPropertyMetadata((object)"#,0"));
        private PhanBo pb = new PhanBo();
        private DataTable ph;
        private DataTable ct;
        private CodeValueBindingObject Voucher_Lan0;
        private Style defaultDataRecordCellAreaStyle;

        public ArttpbtnkhacView()
        {
            this.InitializeComponent();
            this.Width = 960.0;
            this.Height = 680.0;
            //this.SetRowColorByTag("tag", "1", Color.FromRgb((byte)248, (byte)241, (byte)192));
        }

        private void loaiPb_Checked(object sender, RoutedEventArgs e)
        {
            if (this.grdCt == null)
                return;
            RadioButton radioButton = sender as RadioButton;
            this.grdCt.FieldLayouts[0].SortedFields.Clear();
            if (radioButton.Name == "pbHd")
            {
                StartUp.pbtien = 1;
            }
            else
                StartUp.pbtien = 0;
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
                    case Key.Space:
                        e.Handled = true;
                        this.SelectEntry();
                        break;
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
            else
            {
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
            this.Voucher_Lan0 = (CodeValueBindingObject)this.FindResource("Voucher_Lan0");
            this.Voucher_Lan0.Value = StartupBase.M_LAN.Equals("V");
            Style resource = (Style)this.FindResource("numStyle");
            this.SetSource(this.ph, this.ct);
            this.grdPh.Focus();
            this.ChangeLanguage(StartupBase.M_LAN);
            if (!(StartUp.Ma_nt == StartUp.M_Ma_nt0))
                return;
            this.grdPh.FieldLayouts[0].Fields["t_tien_nt"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["tien2"].Settings.EditorStyle = resource;
            //this.grdCt.FieldLayouts[0].Fields["tien_tb"].Settings.EditorStyle = resource;
            this.grdCt.FieldLayouts[0].Fields["t_tien_tb"].Settings.EditorStyle = resource;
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
            _ma_kh = "%";
            this.ct.DefaultView.RowFilter =  this.GetFilter(_ma_dvcs, _ma_kh);

            //Thuc hien cap nhat lai tien phan bo
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               try
               {
                   string cmdText = "SELECT a.stt_rec, a.stt_rec0, a.ma_vt, a.ma_lo, a.tien_tb, a.tien_tb_nt FROM ctttpbtnkh a WHERE a.stt_rec_pb = '" + _stt_rec + "'";
                   DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
                   DataRowCollection dataRowCollection = (DataRowCollection)null;
                   if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                   {
                       dataSet.Tables[0].PrimaryKey = new DataColumn[4] {dataSet.Tables[0].Columns["stt_rec"], dataSet.Tables[0].Columns["stt_rec0"] , dataSet.Tables[0].Columns["ma_vt"] , dataSet.Tables[0].Columns["ma_lo"] };
                       dataRowCollection = dataSet.Tables[0].Rows;
                   }
                   DataRow dataRow = (DataRow)null;
                   foreach (DataRow row in this.ct.Rows)
                   {
                       object[] findTheseVals = new object[4];
                       findTheseVals[0] = row["stt_rec"].ToString().Trim();
                       findTheseVals[1] = row["stt_rec0"].ToString().Trim();
                       findTheseVals[2] = row["ma_vt"].ToString().Trim();
                       findTheseVals[3] = row["ma_lo"].ToString().Trim();

                       if (dataRowCollection != null && (dataRow = dataRowCollection.Find(findTheseVals)) != null)
                       {
                           row["tag"] = true;
                           row["tien_tb"] = dataRow["tien_tb"];
                           row["tien_tb_nt"] = dataRow["tien_tb_nt"];
                       }
                       else
                       {
                           row["tag"] = false;
                           row["tien_tb"] = 0;
                           row["tien_tb_nt"] = 0;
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

        private string GetFilter(string ma_dvcs, string ma_kh)
        {
            string str;
            if (StartUp.M_PB_DVCS_CK == "1")
            {
                str = string.Format("ma_dvcs like '{0}' AND ma_kh like '{1}' AND ma_nt LIKE '{2}'", ma_dvcs, ma_kh);
            }    
            else
            {
                str = string.Format("ma_kh like '{0}'", ma_kh);
            }    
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

            this.grdPh.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);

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
                        if (row["ma_nt"].Equals(maNt0))
                        {
                            row["ty_gia"] = DBNull.Value;
                            row["ty_giaf"] = DBNull.Value;
                        }
                    }
                    string ma_dvcs = ph.Rows[0]["ma_dvcs"].ToString().Trim();
                    string ma_kh = ph.Rows[0]["ma_kh"].ToString().Trim();
                    string tk = ph.Rows[0]["tk_i"].ToString().Trim();
                    string ma_nt = ph.Rows[0]["ma_nt"].ToString().Trim();
                    ct.DefaultView.RowFilter = "";// this.GetFilter(ma_dvcs, ma_kh, tk, ma_nt, true);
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
                this.loaiPb_Checked(this.pbHd, (RoutedEventArgs)null);
            else
                this.loaiPb_Checked(this.pbTt, (RoutedEventArgs)null);
        }


        private void SelectEntry()
        {
            DataRecord activeRecord = this.grdCt.ActiveRecord as DataRecord;
            if (activeRecord == null || activeRecord.RecordType != RecordType.DataRecord)
                return;
            if (this.grdCt.ActiveCell != null)
                this.grdCt.ActiveCell = (Cell)null;
            Cell cell = activeRecord.Cells["tag"];
            if (cell.Value == null || cell.Value is DBNull)
                cell.Value = (object)false;
            else
                cell.Value = (object)!(bool)cell.Value;
        }

        private void SelectAll(bool tag)
        {
            if (this.grdCt.ActiveCell != null)
                this.grdCt.ActiveCell = (Cell)null;
            for (int index = 0; index < this.grdCt.Records.Count; ++index)
                (this.grdCt.Records[index] as DataRecord).Cells[nameof(tag)].Value = (object)tag;
        }

        private void Btn_pbtn_Click(object sender, RoutedEventArgs e)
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
                pb.Auto_Tunhap(activeRecord, grdCt, (LoaiPb)num2);
            }
        }
    }
}
