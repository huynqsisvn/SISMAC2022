using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using SasControls.ControlLib;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace COSXLT.CODMNVL
{
    public partial class FrmCapNhat : Form
    {
        private string sTag = string.Empty;
        private string sMapxOld = string.Empty;
        private string sMaspOld = string.Empty;
        public bool isCloseForm = false;
        private DataSet dsTmp;
        private CodeValueBindingObject Voucher_Lan0;
        private CodeValueBindingObject M_IP_SL;
        internal EditModeBindingObject FormInEditMode;
        public FrmCapNhat()
        {
            this.InitializeComponent();
            this.FormInEditMode = (EditModeBindingObject)this.FindResource((object)"IsInEditMode");
        }

        public FrmCapNhat(string tag, string mapx, string masp)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            this.sTag = tag;
            this.sMapxOld = mapx;
            this.sMaspOld = masp;
            this.FormInEditMode = (EditModeBindingObject)this.FindResource((object)"IsInEditMode");
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.GrdCt.Lan = StartupBase.M_LAN;
            this.LanguageProvider.Language = StartupBase.M_LAN;
            this.dsTmp = StartUp.DataSourceReport.Copy();
            this.dsTmp.Tables[0].DefaultView.RowFilter = string.Format("tag = '{0}'", (object)this.sTag);
            this.dsTmp.Tables[1].DefaultView.RowFilter = string.Format("tag = '{0}'", (object)this.sTag);
            this.gridLayout10.DataContext = (object)this.dsTmp.Tables[0].DefaultView;
            this.gridLayout20.DataContext = (object)this.dsTmp.Tables[1].DefaultView;
            this.GrdCt.DataSource = (IEnumerable)this.dsTmp.Tables[1].DefaultView;
            this.Voucher_Lan0 = (CodeValueBindingObject)this.frmCapNhat.FindResource((object)"Voucher_Lan0");
            this.Voucher_Lan0.Value = StartupBase.M_LAN.Equals("V");
            this.M_IP_SL = (CodeValueBindingObject)this.FindResource((object)"M_IP_SL");
            this.M_IP_SL.Text = this.BindingSasObj.GetOption("M_IP_SL").ToString();
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this.txtMaPx != null)
               {
                   this.txtMaPx.SearchInit();
                   if (this.txtMaPx.RowResult != null)
                       this.lblTenPx.Text = this.txtMaPx.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_px" : "ten_px2"].ToString();
               }
               if (this.txtMaSp != null)
               {
                   this.txtMaSp.SearchInit();
                   if (this.txtMaSp.RowResult != null)
                       this.lblTenSp.Text = this.txtMaSp.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_vt" : "ten_vt2"].ToString();
               }
               if (this.FormInEditMode.IsEditMode)
                   return;
               this.GrdCt.DefaultFieldLayout.FieldSettings.AllowEdit = new bool?(false);
               this.GrdCt.DefaultFieldLayout.Fields["ma_vt"].Settings.AllowEdit = new bool?(false);
               this.GridOkCancel.ButtonType = 1;
           }));
            this.txtMaPx.IsFocus = true;
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void Form_Closed(object sender, EventArgs e)
        {
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.FormInEditMode.IsEditMode)
            {
                this.Close();
            }
            else
            {
                if (!this.checkValid())
                    return;
                if (!StartUp.isNew)
                {
                    SqlCommand sqlcmd1 = new SqlCommand();
                    sqlcmd1.CommandText = "Delete [cosxlt-Dmdmvtct] Where ma_px = @Mapx and ma_sp = @Masp";
                    sqlcmd1.Parameters.Add("@Mapx", SqlDbType.Char, 16).Value = (object)this.sMapxOld;
                    sqlcmd1.Parameters.Add("@Masp", SqlDbType.Char, 16).Value = (object)this.sMaspOld;
                    StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
                    SqlCommand sqlcmd2 = new SqlCommand();
                    sqlcmd2.CommandText = "Delete  [cosxlt-Dmdmvt] Where ma_px = @Mapx and ma_sp = @Masp";
                    sqlcmd2.Parameters.Add("@Mapx", SqlDbType.Char, 16).Value = (object)this.sMapxOld;
                    sqlcmd2.Parameters.Add("@Masp", SqlDbType.Char, 16).Value = (object)this.sMaspOld;
                    StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
                }
                SqlCommand sqlcmd3 = new SqlCommand();
                sqlcmd3.CommandText = "insert into [cosxlt-Dmdmvt](ma_px, ma_sp) values(@Mapx, @Masp)";
                sqlcmd3.Parameters.Add("@Mapx", SqlDbType.Char, 16).Value = (object)this.txtMaPx.Text.Trim().ToString();
                sqlcmd3.Parameters.Add("@Masp", SqlDbType.Char, 16).Value = (object)this.txtMaSp.Text.Trim().ToString();
                StartupBase.SasObj.ExcuteNonQuery(sqlcmd3);
                for (int index = 0; index < this.dsTmp.Tables[1].DefaultView.Count; ++index)
                {
                    this.dsTmp.Tables[1].DefaultView[index]["ngay_hl2"].ToString();
                    SqlCommand sqlcmd1 = new SqlCommand();
                    sqlcmd1.CommandText = "insert into [cosxlt-Dmdmvtct](ma_px, ma_sp,ma_vt,ngay_hl1,ngay_hl2,sl_dm) values (@Mapx, @Masp,@Mavt,@Ngayhl1,{0},@Sldm)";
                    sqlcmd1.Parameters.Add("@Mapx", SqlDbType.Char, 16).Value = (object)this.txtMaPx.Text.Trim().ToString();
                    sqlcmd1.Parameters.Add("@Masp", SqlDbType.Char, 16).Value = (object)this.txtMaSp.Text.Trim().ToString();
                    sqlcmd1.Parameters.Add("@Mavt", SqlDbType.Char, 16).Value = (object)this.dsTmp.Tables[1].DefaultView[index]["ma_vt"].ToString();
                    sqlcmd1.Parameters.Add("@Ngayhl1", SqlDbType.VarChar).Value = string.IsNullOrEmpty(this.dsTmp.Tables[1].DefaultView[index]["ngay_hl1"].ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", this.dsTmp.Tables[1].DefaultView[index]["ngay_hl1"]);
                    string str = string.IsNullOrEmpty(this.dsTmp.Tables[1].DefaultView[index]["ngay_hl2"].ToString()) ? "NULL" : "'" + string.Format("{0:yyyyMMdd}", this.dsTmp.Tables[1].DefaultView[index]["ngay_hl2"]) + "'";
                    sqlcmd1.Parameters.Add("@Sldm", SqlDbType.Decimal).Value = (object)Decimal.Parse(this.dsTmp.Tables[1].DefaultView[index]["sl_dm"].ToString());
                    sqlcmd1.CommandText = string.Format(sqlcmd1.CommandText, (object)str);
                    StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
                }
                StartUp.CallGridVouchers(false, StartUp.sMapx, StartUp.sMasp);
                this.Close();
            }
        }

        public bool checkValid()
        {
            if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
            {
                TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                    return false;
            }
            if (string.IsNullOrEmpty(this.txtMaSp.Text.Trim().ToString()))
            {
                int num = (int)ExMessageBox.Show(2630, StartupBase.SasObj, "Chưa vào mã sản phẩm!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMaSp.IsFocus = true;
                return false;
            }
            if (StartUp.isNew)
            {
                SqlCommand sqlcmd = new SqlCommand();
                sqlcmd.CommandText = "Select ma_px,ma_sp From [cosxlt-Dmdmvt] Where ma_px = @Mapx and ma_sp = @Masp";
                sqlcmd.Parameters.Add("@Mapx", SqlDbType.Char, 16).Value = (object)this.txtMaPx.Text.Trim().ToString();
                sqlcmd.Parameters.Add("@Masp", SqlDbType.Char, 16).Value = (object)this.txtMaSp.Text.Trim().ToString();
                if (StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows.Count > 0)
                {
                    int num = (int)ExMessageBox.Show(2635, StartupBase.SasObj, "Mã phân xưởng và mã sản phẩm đã có!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return false;
                }
            }
            DataTable dataTable = this.dsTmp.Tables[1].Copy();
            dataTable.DefaultView.RowFilter = this.dsTmp.Tables[1].DefaultView.RowFilter;
            dataTable.DefaultView.Sort = "ma_vt,ngay_hl1";
            if (dataTable.DefaultView.Count > 0)
            {
                for (int index = 0; index < dataTable.DefaultView.Count - 1; ++index)
                {
                    string str1 = dataTable.DefaultView[index]["ma_vt"].ToString().Trim();
                    string str2 = dataTable.DefaultView[index + 1]["ma_vt"].ToString().Trim();
                    string str3 = dataTable.DefaultView[index]["ngay_hl1"].ToString().Trim();
                    string str4 = dataTable.DefaultView[index + 1]["ngay_hl1"].ToString().Trim();
                    if (str1.Equals(str2) && str3.Equals(str4))
                    {
                        int num = (int)ExMessageBox.Show(2640, StartupBase.SasObj, "Vào trùng mã vật tư!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        return false;
                    }
                }
                Decimal num1 = new Decimal(0);
                string empty1 = string.Empty;
                string empty2 = string.Empty;
                for (int index = 0; index < dataTable.DefaultView.Count; ++index)
                {
                    string s1 = dataTable.DefaultView[index]["ngay_hl1"].ToString();
                    string s2 = dataTable.DefaultView[index]["ngay_hl2"].ToString();
                    if (s1 == "")
                    {
                        int num2 = (int)ExMessageBox.Show(2645, StartupBase.SasObj, "Chưa nhập ngày bắt đầu!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ngay_hl1"];
                        this.GrdCt.Focus();
                        return false;
                    }
                    if (s1.Substring(0, 2) != "01")
                    {
                        int num2 = (int)ExMessageBox.Show(2650, StartupBase.SasObj, "Ngày bắt đầu không hợp lệ (ngày <> 01)!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ngay_hl1"];
                        this.GrdCt.Focus();
                        return false;
                    }
                    if (s2 != "" && DateTime.Parse(s1) > DateTime.Parse(s2))
                    {
                        int num2 = (int)ExMessageBox.Show(2655, StartupBase.SasObj, "Ngày kết thúc phải lớn hơn hoặc bằng bắt đầu!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ngay_hl2"];
                        this.GrdCt.Focus();
                        return false;
                    }
                    if (Decimal.Parse(dataTable.DefaultView[index]["sl_dm"].ToString()) == new Decimal(0))
                    {
                        int num2 = (int)ExMessageBox.Show(2660, StartupBase.SasObj, "Chưa nhập số lượng định mức kế hoạch!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["sl_dm"];
                        this.GrdCt.Focus();
                        return false;
                    }
                }
                return true;
            }
            int num3 = (int)ExMessageBox.Show(2665, StartupBase.SasObj, "Chưa nhập mã vật tư!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.GrdCt.ExecuteCommand(DataPresenterCommands.CellFirstOverall);
            this.GrdCt.Focus();
            return false;
        }

        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void GrdCt_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            if (this.GrdCt.ActiveCell == null)
                return;
            switch (e.Cell.Field.Name)
            {
                case "ma_vt":
                    if (e.Editor.Value == null)
                        break;
                    AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                    if (autoCompleteControl.RowResult != null)
                    {
                        e.Cell.Record.Cells["ten_vt"].Value = autoCompleteControl.RowResult["ten_vt"];
                        e.Cell.Record.Cells["ten_vt2"].Value = autoCompleteControl.RowResult["ten_vt2"];
                        break;
                    }
                    break;
            }
        }

        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            this.NewRowCt();
            return true;
        }

        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            if (this.isCloseForm)
                this.Close();
            else
                this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.GridOkCancel.pnlButton.btnOk.Focus()), DispatcherPriority.Background);
        }

        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            switch (e.Key)
            {
                case Key.F4:
                    if (!(this.GrdCt.ActiveRecord is DataRecord activeRecord) || activeRecord.Cells["ma_vt"].Value == null || activeRecord.Cells["ma_vt"].Value.ToString() == "")
                        break;
                    this.NewRowCt();
                    this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
                    this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"];
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(2670, StartupBase.SasObj, "Có chắc chắn xóa không?", "SIS MAC", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No || !(this.GrdCt.ActiveRecord is DataRecord activeRecord1))
                        break;
                    int num = 0;
                    Cell activeCell = this.GrdCt.ActiveCell;
                    if (activeRecord1.Index == 0)
                    {
                        if (this.GrdCt.Records.Count == 1)
                            this.GrdCt_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                    }
                    else if (activeRecord1.Index == this.GrdCt.Records.Count - 1)
                        num = activeRecord1.Index - 1;
                    int index = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                    if (index >= 0)
                    {
                        this.dsTmp.Tables[1].Rows.Remove(this.dsTmp.Tables[1].DefaultView[activeRecord1.Index].Row);
                        this.dsTmp.Tables[1].AcceptChanges();
                        if (this.GrdCt.Records.Count > 0)
                        {
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[this.GrdCt.Records.Count - 1] as DataRecord).Cells[index];
                        }
                    }
                    break;
            }
        }

        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl) || (!(this.GrdCt.ActiveRecord is DataRecord activeRecord) || activeRecord.Cells["ma_vt"].Value == null || activeRecord.Cells["ma_vt"].Value.ToString() == ""))
                return;
            this.NewRowCt();
            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
            this.GrdCt.ActiveCell = (this.GrdCt.Records[this.GrdCt.Records.Count - 1] as DataRecord).Cells["ma_vt"];
        }

        private void txtMaPx_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMaPx != null)
            {
                if (this.txtMaPx.RowResult == null)
                    return;
                this.lblTenPx.Text = this.txtMaPx.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_px" : "ten_px2"].ToString();
            }
            else
                this.lblTenPx.Text = "";
        }

        private void txtMaSp_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMaSp != null)
            {
                if (this.txtMaSp.RowResult == null)
                    return;
                this.lblTenSp.Text = this.txtMaSp.RowResult[StartupBase.M_LAN.Equals("V") ? "ten_vt" : "ten_vt2"].ToString();
            }
            else
                this.lblTenSp.Text = "";
        }

        private void NewRowCt()
        {
            try
            {
                DataRow row = this.dsTmp.Tables[1].NewRow();
                row["tag"] = (object)this.sTag;
                row["ngay_hl1"] = (object)DBNull.Value;
                row["ngay_hl2"] = (object)DBNull.Value;
                row["sl_dm"] = (object)0;
                this.dsTmp.Tables[1].Rows.Add(row);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void Form_Closing(object sender, CancelEventArgs e)
        {
            if (this.GrdCt.ActiveCell != null && this.GrdCt.ActiveCell.Record.Cells[0].IsActive && (this.GrdCt.ActiveCell.Record.Cells[0].Value == DBNull.Value || string.IsNullOrEmpty(this.GrdCt.ActiveCell.Record.Cells[0].Value.ToString())))
            {
                this.GridOkCancel.pnlButton.btnCancel.Focus();
                e.Cancel = true;
                this.isCloseForm = true;
            }
            else
                e.Cancel = false;
        }

        private void GridOkCancel_GotFocus(object sender, RoutedEventArgs e)
        {
            this.GridOkCancel.pnlButton.GotFocus += new RoutedEventHandler(this.pnlButton_GotFocus);
        }

        private void pnlButton_GotFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtDenngay_GotFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtDenngay_LostFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtTungay_GotFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtTungay_LostFocus(object sender, RoutedEventArgs e)
        {
        }
    }
}
