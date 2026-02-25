using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Microsoft.Win32;
using SasControls;
using SasControls.ControlLib;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Threading;

namespace INCTPKK
{
    public partial class FrmINCTPKK : FormTrans
    {
        public int so_ct_px_length = 12;
        public static int iRow = 0;
        public static int OldiRow = 0;
        public string Old_ma_kho = string.Empty;
        private CodeValueBindingObject Voucher_Lan0;
        public static CodeValueBindingObject IsInEditMode;
        private DataSet dsCheckData;
        private DataSet DsVitual;

        public FrmINCTPKK()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            this.Loaded += new RoutedEventHandler(this.FormTrans_Loaded);
            this.C_QS = this.txtMa_qs;
            this.C_NgayHT = this.txtNgay_ct;
            this.C_So_ct = this.txtSo_ct;
        }

        private void FormTrans_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                this.BindingSasObj = StartupBase.SasObj;
                FormTrans.currActionTask = ActionTask.View;
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 1)
                    FrmINCTPKK.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                FrmINCTPKK.IsInEditMode = (CodeValueBindingObject)this.FormMain.FindResource("IsInEditMode");
                this.Voucher_Lan0 = (CodeValueBindingObject)this.FormMain.FindResource("Voucher_Lan0");
                this.SetBinding(FormTrans.IsEditModeProperty, (BindingBase)new Binding("Value")
                {
                    Source = FrmINCTPKK.IsInEditMode,
                    Mode = BindingMode.OneWay
                });
                this.M_LAN = StartUpTrans.M_LAN;
                this.GrdCt.Lan = StartUpTrans.M_LAN;
                this.LanguageProvider.Language = StartUpTrans.M_LAN;
                FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, (BasicGridView)this.GrdCt, StartUpTrans.Ma_ct, 1);
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    this.LoadData();
                }
                this.Voucher_Lan0.Value = this.M_LAN.Equals("V");
                if (StartUpTrans.DsTrans.Tables[0].DefaultView.Count > 0)
                    this.Old_ma_kho = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString();
                this.SetFocusToolbar();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void LoadData()
        {
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0 ASC";
            this.GrdLayout00.DataContext = StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.GrdLayout10.DataContext = StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.GrdCt.DataSource = (IEnumerable)StartUpTrans.DsTrans.Tables[1].DefaultView;
            this.txtStatus.ItemsSource = (IEnumerable)StartUpTrans.tbStatus.DefaultView;
            if (StartUpTrans.tbStatus.DefaultView.Count != 1)
                return;
            this.txtStatus.IsEnabled = false;
        }

        private void V_Dau()
        {
            FrmINCTPKK.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count < 2 ? 0 : 1;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
        }

        private void V_Truoc()
        {
            if (FrmINCTPKK.iRow <= 1)
                return;
            --FrmINCTPKK.iRow;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
        }

        private void V_Sau()
        {
            if (FrmINCTPKK.iRow >= StartUpTrans.DsTrans.Tables[0].Rows.Count - 1)
                return;
            ++FrmINCTPKK.iRow;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
        }

        private void V_Cuoi()
        {
            FrmINCTPKK.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString() + "'";
        }

        private void V_Moi()
        {
            try
            {
                string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                FormTrans.currActionTask = ActionTask.Add;
                if (string.IsNullOrEmpty(str))
                    return;
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtNgay_ct.Focus()));
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                DataRow row = StartUpTrans.DsTrans.Tables[0].NewRow();
                row["stt_rec"] = str;
                row["ma_ct"] = StartUpTrans.Ma_ct;
                row["ma_gd"] = StartUp.M_ma_gd;
                row["ngay_ct"] = !SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)) ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date;
                row["status"] = StartUpTrans.DmctInfo["ma_post"];
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 1)
                {
                    row["ma_qs"] = this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row["ngay_ct"]), StartUpTrans.M_User_Id);
                }
                else
                {
                    row["ma_qs"] = this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row["ngay_ct"]), StartUpTrans.M_User_Id, StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["ma_qs"].ToString().Trim());
                }
                row["t_so_luong"] = 0;
                StartUpTrans.DsTrans.Tables[0].Rows.Add(row);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                this.NewRowCt();
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                this.txtngay_lct.Text = "";
                FrmINCTPKK.OldiRow = FrmINCTPKK.iRow;
                FrmINCTPKK.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                FrmINCTPKK.IsInEditMode.Value = true;
                this.TabInfo.SelectedIndex = 0;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Copy()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Copy;
            FrmINCTPKKCopy FrmINCTPKKCopy = new FrmINCTPKKCopy();
            FrmINCTPKKCopy.Closed += new EventHandler(this._formcopy_Closed);
            FrmINCTPKKCopy.ShowDialog();
        }

        private void _formcopy_Closed(object sender, EventArgs e)
        {
            if (!FrmINCTPKKCopy.isCopy)
                return;
            string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
            if (!string.IsNullOrEmpty(str))
            {
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtNgay_ct.Focus()));
                DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                row1.ItemArray = StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow].ItemArray;
                row1["stt_rec"] = str;
                row1["ngay_ct"] = FrmINCTPKKCopy.ngay_ct;
                row1["ma_qs"] = this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, row1["ma_qs"].ToString().Trim());
                row1["so_ct"] = !(row1["ma_qs"].ToString().Trim() != "") ? "" : this.GetNewSoct(StartupBase.SasObj, row1["ma_qs"].ToString());
                row1["so_cttmp"] = row1["so_ct"];

                StartUpTrans.DsTrans.Tables[0].Rows.Add(row1);
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                {
                    foreach (DataRow dataRow in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'"))
                    {
                        DataRow row2 = StartUpTrans.DsTrans.Tables[1].NewRow();
                        row2.ItemArray = dataRow.ItemArray;
                        row2["stt_rec"] = str;
                        StartUpTrans.DsTrans.Tables[1].Rows.Add(row2);
                    }
                }
                FrmINCTPKK.OldiRow = FrmINCTPKK.iRow;
                FrmINCTPKK.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                FrmINCTPKK.IsInEditMode.Value = true;
            }
        }

        private void V_Sua()
        {
            if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 0)
            {
                int num1 = (int)ExMessageBox.Show(420, StartupBase.SasObj, "Không có dữ liệu!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else if (!SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)))
            {
                int num2 = (int)ExMessageBox.Show(425, StartupBase.SasObj, "Ngày hạch toán phải sau ngày khóa sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtNgay_ct.Focus()));
                FormTrans.currActionTask = ActionTask.Edit;
                this.DsVitual = new DataSet();
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[0].DefaultView.ToTable());
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[1].DefaultView.ToTable());
                FrmINCTPKK.IsInEditMode.Value = true;
            }
        }

        private void V_Huy()
        {
            FrmINCTPKK.IsInEditMode.Value = false;
            if (this.DsVitual == null || StartUpTrans.DsTrans.Tables[0].Rows.Count <= 0)
                return;
            switch (FormTrans.currActionTask)
            {
                case ActionTask.Add:
                case ActionTask.Copy:
                    this.V_Xoa();
                    if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                    {
                        FrmINCTPKK.iRow = FrmINCTPKK.OldiRow;
                        StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString());
                        break;
                    }
                    break;
                case ActionTask.Edit:
                    FormTrans.currActionTask = ActionTask.View;
                    string str = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                    if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                    {
                        foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + str + "'"))
                            StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                    }
                    StartUpTrans.DsTrans.Tables[0].Rows.RemoveAt(FrmINCTPKK.iRow);
                    DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                    row1.ItemArray = this.DsVitual.Tables[0].Rows[0].ItemArray;
                    StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row1, FrmINCTPKK.iRow);
                    StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                    StartUpTrans.DsTrans.Tables[1].Merge(this.DsVitual.Tables[1]);
                    break;
            }
        }

        private void V_Xoa()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Delete;
            try
            {
                string _stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                StartUp.DeleteVoucher(_stt_rec);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                DataRow[] dataRowArray = StartUpTrans.DsTrans.Tables[0].Select("stt_rec='" + _stt_rec + "'");
                StartUpTrans.DsTrans.Tables[0].Rows.Remove(dataRowArray[0]);
                if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                {
                    foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + _stt_rec + "'"))
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                }
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    FrmINCTPKK.iRow = FrmINCTPKK.iRow > StartUpTrans.DsTrans.Tables[0].Rows.Count - 1 ? FrmINCTPKK.iRow - 1 : FrmINCTPKK.iRow;
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["stt_rec"].ToString());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            FormTrans.currActionTask = ActionTask.None;
        }

        private void V_Tim()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                FrmTim frmTim = new FrmTim(StartupBase.SasObj, StartUpTrans.filterId, StartUp.tableList);
                SysFunc.LoadIcon((Window)frmTim);
                frmTim.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Xem()
        {
            FormTrans.currActionTask = ActionTask.View;
            string strBrowse;
            string strBrowseCt;
            if (StartUpTrans.M_LAN.Equals("V"))
            {
                strBrowse = StartUpTrans.CommandInfo["Vbrowse2"].ToString().Split('|')[0];
                strBrowseCt = StartUpTrans.CommandInfo["Vbrowse2"].ToString().Split('|')[1];
            }
            else
            {
                strBrowse = StartUpTrans.CommandInfo["Ebrowse2"].ToString().Split('|')[0];
                strBrowseCt = StartUpTrans.CommandInfo["Ebrowse2"].ToString().Split('|')[1];
            }
            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
            DataTable dataTable = StartUpTrans.DsTrans.Tables[0].Copy();
            dataTable.Rows.RemoveAt(0);
            FormView formView = new FormView(StartupBase.SasObj, dataTable.DefaultView, StartUpTrans.DsTrans.Tables[1].DefaultView, strBrowse, strBrowseCt, "stt_rec");
            formView.ListFieldSum = "t_so_luong";
            formView.frmBrw.Title = this.M_LAN.Equals("V") ? SysFunc.Cat_Dau(StartUpTrans.CommandInfo["bar"].ToString()) : SysFunc.Cat_Dau(StartUpTrans.CommandInfo["bar2"].ToString());
            FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, formView.frmBrw.oBrowseCt, StartUpTrans.Ma_ct, 1);
            formView.frmBrw.LanguageID = "INCTPKK_5";
            formView.ShowDialog();
            if (formView.DataGrid.ActiveRecord == null)
                return;
            int dataItemIndex = (formView.DataGrid.ActiveRecord as DataRecord).DataItemIndex;
            if (dataItemIndex >= 0)
            {
                string str = (formView.DataGrid.DataSource as DataView)[dataItemIndex]["stt_rec"].ToString();
                FrmINCTPKK.iRow = dataItemIndex + 1;
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
            }
        }

        private void V_In()
        {
            new FrmIn().ShowDialog();
        }

        private void V_Nhan()
        {
            try
            {
                bool flag = false;
                if (!this.IsSequenceSave)
                {
                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                    StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                    if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                    {
                        TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                        if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                            return;
                    }
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString()))
                    {
                        int num = (int)ExMessageBox.Show(430, StartupBase.SasObj, "Chưa vào mã kho!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtMa_kho.IsFocus = true;
                        flag = true;
                    }
                    else if (string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                    {
                        int num = (int)ExMessageBox.Show(435, StartupBase.SasObj, "Chưa vào ngày kiểm kê!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtNgay_ct.Focus();
                        flag = true;
                    }
                    else
                    {
                        int num1;
                        if (StartUp.M_NGAY_BAT_DAU.HasValue)
                        {
                            if (this.txtNgay_ct.IsValueValid)
                            {
                                DateTime dValue1 = this.txtNgay_ct.dValue;
                                DateTime? nullable = StartUp.M_NGAY_BAT_DAU;
                                if ((nullable.HasValue ? (dValue1 < nullable.GetValueOrDefault() ? 1 : 0) : 0) == 0)
                                {
                                    DateTime dValue2 = this.txtNgay_ct.dValue;
                                    nullable = StartUp.M_NGAY_KET_THUC;
                                    num1 = (nullable.HasValue ? (dValue2 > nullable.GetValueOrDefault() ? 1 : 0) : 0) == 0 ? 1 : 0;
                                    goto label_15;
                                }
                            }
                            num1 = 0;
                        }
                        else
                            num1 = 1;
                        label_15:
                        if (num1 == 0)
                        {
                            int num2 = (int)ExMessageBox.Show(1024, StartupBase.SasObj, "Ngày kiểm kê không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtNgay_ct.Focus();
                        }
                        else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()))
                        {
                            int num2 = (int)ExMessageBox.Show(6101, StartupBase.SasObj, "Chưa nhập quyển chứng từ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtMa_qs.IsFocus = true;
                        }
                        else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()))
                        {
                            int num2 = (int)ExMessageBox.Show(440, StartupBase.SasObj, "Chưa vào số chứng từ!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtSo_ct.Focus();
                            this.txtSo_ct.Text = this.txtSo_ct.Text.Trim();
                            flag = true;
                        }
                    }
                }
                if (!flag)
                {
                    if (!this.IsSequenceSave)
                    {
                        this.Sum_ALL();
                        if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                        {
                            for (int i = 0; i < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++i)
                            {
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[i]["ma_vt"].ToString()))
                                {
                                    int num = (int)ExMessageBox.Show(455, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[i] as DataRecord).Cells["ma_vt"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[i]["dvt1"].ToString()))
                                {
                                    int num = (int)ExMessageBox.Show(460, StartupBase.SasObj, "Chưa vào chi tiết đơn vị tính, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[i] as DataRecord).Cells["dvt1"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                            }
                        }
                        else
                        {
                            int num = (int)ExMessageBox.Show(490, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.GrdCt.Focus();
                            flag = true;
                        }
                    }
                    if (!flag)
                    {
                        if (!this.IsSequenceSave)
                        {
                            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                            {
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ngay_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_ct"] = StartUpTrans.Ma_ct;
                            }
                            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                        }
                        DataTable LocalTable1 = StartUpTrans.DsTrans.Tables[0].Clone();
                        LocalTable1.Rows.Add(StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row.ItemArray);
                        if (!this.IsSequenceSave)
                            LocalTable1.Rows[0]["status"] = 1;
                        DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable1, "stt_rec;row_id");
                        DataTable LocalTable2 = StartUpTrans.DsTrans.Tables[1].Clone();
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            if (!this.IsSequenceSave)
                                dataRowView.Row["so_ct"] = this.txtSo_ct.Text;

                            if (dataRowView["dvt1"].ToString().Trim() == dataRowView["dvt"].ToString().Trim())
                            {
                                dataRowView["he_so1"] = 0;
                                dataRowView["so_luong1"] = 0;
                            }
                            if ((decimal)dataRowView["he_so1"] != new decimal(0))
                            {
                                dataRowView["so_luong1"] = (Decimal)(Convert.ToDecimal(dataRowView["so_luong"]) * Convert.ToDecimal(dataRowView["he_so1"]));
                            }

                            LocalTable2.Rows.Add(dataRowView.Row.ItemArray);
                        }
                        if (!DataProvider.UpdateCtTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable2, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
                        {
                            int num1 = (int)ExMessageBox.Show(495, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        }
                        else
                        {
                            if (!this.IsSequenceSave && !flag)
                            {
                                this.dsCheckData = StartUp.CheckData();
                                this.dsCheckData.Tables[0].AcceptChanges();
                                if (this.dsCheckData.Tables.Count > 0)
                                {
                                    foreach (DataRowView dataRowView in this.dsCheckData.Tables[0].DefaultView)
                                    {
                                        if (!flag)
                                        {
                                            switch (dataRowView[0].ToString())
                                            {
                                                case "PH01":
                                                    if (StartUpTrans.M_trung_so.Equals("1"))
                                                    {
                                                        if (ExMessageBox.Show(500, StartupBase.SasObj, "Có chứng từ trùng số. Số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]. Có lưu chứng từ này không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                                                        {
                                                            this.txtSo_ct.SelectAll();
                                                            this.txtSo_ct.Focus();
                                                            flag = true;
                                                            break;
                                                        }
                                                        break;
                                                    }
                                                    if (StartUpTrans.M_trung_so.Equals("2"))
                                                    {
                                                        int num2 = (int)ExMessageBox.Show(505, StartupBase.SasObj, "Số chứng từ đã tồn tại!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                        this.txtSo_ct.SelectAll();
                                                        this.txtSo_ct.Focus();
                                                        flag = true;
                                                        break;
                                                    }
                                                    break;
                                            }
                                            this.dsCheckData.Tables[0].Rows.Remove(dataRowView.Row);
                                        }
                                        else
                                            break;
                                    }
                                }
                            }
                            if (!flag)
                            {
                                string stt_rec1 = StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                                new Thread((ThreadStart)(() =>
                               {
                                   if (this.IsSequenceSave)
                                       return;
                               })).Start();
                                if (!this.IsSequenceSave)
                                {
                                    int pos = this.GetiRow(StartUpTrans.DsTrans.Tables[0], StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString());
                                    if (FrmINCTPKK.iRow != pos)
                                    {
                                        DataRow row1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row;
                                        DataRow row2 = StartUpTrans.DsTrans.Tables[0].NewRow();
                                        row2.ItemArray = row1.ItemArray;
                                        if (FrmINCTPKK.iRow > pos)
                                            StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos);
                                        else
                                            StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos + 1);
                                        StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                        StartUpTrans.DsTrans.Tables[0].Rows.Remove(row1);
                                        StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                        FrmINCTPKK.iRow = pos;
                                    }
                                    FormTrans.currActionTask = ActionTask.View;
                                    FrmINCTPKK.IsInEditMode.Value = false;
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void FormMain_EditModeEnded(object sender, string menuItemName, RoutedEventArgs e)
        {
            if (StartUpTrans.DsTrans.Tables[0].DefaultView.Count <= 0)
                return;
            this.Old_ma_kho = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString();
        }

        private void NewRowCt()
        {
            try
            {
                DataRow dataRow = StartUpTrans.DsTrans.Tables[1].NewRow();
                dataRow["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                int result = 0;
                if (this.GrdCt.Records.Count > 0)
                {
                    string str = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                    if (str != null)
                        int.TryParse(str.ToString(), out result);
                }
                int num = result + 1;
                dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), num);
                dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                dataRow["so_luong"] = 0;
                FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void txtMa_kho_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmINCTPKK.IsInEditMode.Value || this.txtMa_kho.RowResult == null)
                return;
            string str1 = this.txtMa_kho.RowResult["ten_kho"].ToString().Trim();
            string str2 = this.txtMa_kho.RowResult["ten_kho2"].ToString().Trim();
            this.tblTen_kho.Text = StartUpTrans.M_LAN.Equals("V") ? str1 : str2;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["ten_kho"] = str1;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPKK.iRow]["ten_kho2"] = str2;
            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
        }

        private void txtNgay_ct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct.Value == DBNull.Value)
                this.txtNgay_ct.Value = (object)DateTime.Now;
            if (this.txtNgay_ct.IsFocusWithin || FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy)
                return;
            if (!(this.txtNgay_ct.dValue == new DateTime()))
            {

            }    
            if (StartUpTrans.M_ngay_lct.Equals("0") && !string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
        }

        private void txtngay_lct_GotFocus(object sender, RoutedEventArgs e)
        {
            if (StartUpTrans.M_ngay_lct.Equals("0") && !string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
            else if (string.IsNullOrEmpty(this.txtngay_lct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
        }

        private void txtngay_lct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtngay_lct.IsFocusWithin || (FormTrans.currActionTask != ActionTask.Copy && FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit || this.txtNgay_ct.dValue.Date.Equals(this.txtngay_lct.dValue.Date)))
                return;
            int num = (int)ExMessageBox.Show(525, StartupBase.SasObj, "Ngày lập chứng từ khác với ngày kiểm kê!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmINCTPKK.IsInEditMode.Value || string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()))
                return;
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()))
            {
                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim()) || !StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString().Trim().Equals(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"].ToString().Trim()))
                {
                    this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"] = this.txtSo_ct.Text;
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"] = this.txtMa_qs.Text;
                }
                else
                    this.txtSo_ct.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim();
            }
            if (this.CheckValidSoct(StartupBase.SasObj, this.txtMa_qs.Text, this.txtSo_ct.Text, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
            {
                this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"] = this.txtSo_ct.Text;
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"] = this.txtMa_qs.Text;
            }
        }

        private void txtSo_ct_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtSo_ct.MaxLength = ListFunc.GetLengthColumn(ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "v_PH71"), "so_ct");
        }

        public int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        private void GrdCt_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                if (!FrmINCTPKK.IsInEditMode.Value || (this.GrdCt.ActiveCell == null || StartUpTrans.DsTrans.Tables[1].GetChanges(DataRowState.Deleted) != null))
                    return;

                switch (e.Cell.Field.Name)
                {
                    case "ma_vt":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl1.RowResult != null)
                        {
                            e.Cell.Record.Cells["ten_vt"].Value = autoCompleteControl1.RowResult["ten_vt"];
                            e.Cell.Record.Cells["ten_vt2"].Value = autoCompleteControl1.RowResult["ten_vt2"];
                            e.Cell.Record.Cells["dvt"].Value = autoCompleteControl1.RowResult["dvt"];
                           
                            DataRowView dataItem1 = e.Cell.Record.DataItem as DataRowView;
                            CellCollection cells = e.Cell.Record.Cells;
                            if (string.IsNullOrEmpty(cells["dvt1"].Value.ToString()))
                            {
                                cells["dvt1"].Value = cells["dvt"].Value;
                                AutoCompleteTextBox autoCompleteControlmavtdvt1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["dvt1"]).Editor as ControlHostEditor);
                                if (autoCompleteControlmavtdvt1 != null)
                                {
                                    autoCompleteControlmavtdvt1.SearchInit();
                                    if (autoCompleteControlmavtdvt1.RowResult != null && (autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                    {
                                        dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                    }
                                    else
                                    {
                                        dataItem1["he_so1"] = (decimal)0;
                                    }
                                }
                            }
                            else
                            {
                                AutoCompleteTextBox autoCompleteControlmavtdvt1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["dvt1"]).Editor as ControlHostEditor);
                                if (autoCompleteControlmavtdvt1 != null)
                                {
                                    autoCompleteControlmavtdvt1.SearchInit();
                                    if (autoCompleteControlmavtdvt1.RowResult == null)
                                    {
                                        cells["dvt1"].Value = cells["dvt"].Value;
                                        autoCompleteControlmavtdvt1.SearchInit();
                                        if (autoCompleteControlmavtdvt1.RowResult != null && (autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                        {
                                            dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        }
                                        else
                                        {
                                            dataItem1["he_so1"] = (decimal)0;
                                        }
                                    }
                                    else
                                    {
                                        if ((autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                            dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        else
                                            dataItem1["he_so1"] = (decimal)0;
                                    }
                                }
                            }
                            break;
                        }
                        break;
                    case "dvt1":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControlDvt1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        DataRowView dataItemDvt1 = e.Cell.Record.DataItem as DataRowView;
                        if (autoCompleteControlDvt1.IsDataChanged)
                        {
                            if (autoCompleteControlDvt1 != null)
                            {
                                autoCompleteControlDvt1.SearchInit();
                                if (autoCompleteControlDvt1.RowResult != null && (autoCompleteControlDvt1.RowResult["hs_qd"] != DBNull.Value))
                                {
                                    dataItemDvt1["he_so1"] = (decimal)autoCompleteControlDvt1.RowResult["hs_qd"];
                                }
                                else
                                {
                                    dataItemDvt1["he_so1"] = (decimal)0;
                                }
                            }
                            break;
                        }
                        break;
                    case "ma_lo":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControlLo = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControlLo != null)
                        {
                            autoCompleteControlLo.SearchInit();
                            if (autoCompleteControlLo.RowResult != null)
                            {
                                e.Cell.Record.Cells["ngay_sx"].Value = autoCompleteControlLo.RowResult["ngay_sx"] != DBNull.Value ? autoCompleteControlLo.RowResult["ngay_sx"] : DBNull.Value;
                            }
                            else
                            {
                                e.Cell.Record.Cells["ngay_sx"].Value = DBNull.Value;
                            }
                        }
                        break;
                }
                CellCollection cellsLo = e.Cell.Record.Cells;
                AutoCompleteTextBox autoCompleteControlMa_lo = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_lo"]).Editor as ControlHostEditor);
                if (autoCompleteControlMa_lo != null)
                {
                    string str2 = " ma_vt LIKE '" + cellsLo["ma_vt"].Value.ToString().Trim() + "' ";
                    str2 = str2 + " AND ngay_lo <= '" + string.Format("{0:yyyyMMdd}", this.txtNgay_ct.dValue) + "'";
                    autoCompleteControlMa_lo.FilterAdd = str2;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            this.NewRowCt();
            return true;
        }

        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
        }

        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            if (!FrmINCTPKK.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    DataRecord activeRecord1 = this.GrdCt.ActiveRecord as DataRecord;
                    if (activeRecord1.Cells["ma_vt"].Value == null || activeRecord1.Cells["ma_vt"].Value.ToString() == "")
                        break;
                    switch (Keyboard.Modifiers)
                    {
                        case ModifierKeys.None:
                            this.NewRowCt();
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
                            this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"];
                            break;
                        case ModifierKeys.Control:
                            this.InsertRecord((Action)(() => this.NewRowCt()), this.GrdCt, "ma_vt");
                            break;
                    }
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(550, StartupBase.SasObj, "Có xóa dòng ghi hiện thời không?", "SASERP 20 .NET", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No || !(this.GrdCt.ActiveRecord is DataRecord activeRecord2))
                        break;
                    int num14 = 0;
                    Cell activeCell = this.GrdCt.ActiveCell;
                    if (activeRecord2.Index != 0 && activeRecord2.Index == this.GrdCt.Records.Count - 1)
                        num14 = activeRecord2.Index - 1;
                    int num15 = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                    if (num15 >= 0)
                    {
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[activeRecord2.Index].Row);
                        StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                        if (this.GrdCt.Records.Count > 0)
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[num14 > this.GrdCt.Records.Count - 1 ? this.GrdCt.Records.Count - 1 : num14];
                        this.Sum_ALL();
                    }
                    break;
            }
        }

        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmINCTPKK.IsInEditMode.Value || (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl)))
                return;
            this.NewRowCt();
            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
        }

        public Decimal ParseDecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = new Decimal(0);
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        private void Sum_ALL()
        {
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);
        }

        public override string GetLanguageString(string code, string language)
        {
            return StartUp.GetLanguageString(code, language);
        }

        private void FormMain_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.D5 || Keyboard.Modifiers != ModifierKeys.Control)
                return;
            this.txtOng_ba.Focus();
            (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
        }

        private void GrdCt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmINCTPKK.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.Up:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveUp((DataRecord)this.GrdCt.ActiveRecord);
                    break;
                case Key.Down:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveDown((DataRecord)this.GrdCt.ActiveRecord);
                    break;
            }
        }

        private DataRow GetRowTable(string table, string filter, string order)
        {
            SqlCommand sqlcmd = new SqlCommand();
            sqlcmd.CommandText = "Select top 1 * from " + table + " where  " + filter + " Order by " + order;
            DataTable dataTable = new DataTable();
            try
            {
                dataTable = this.BindingSasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable.Rows.Count > 0 ? dataTable.Rows[0] : (DataRow)null;
        }
        private void txtPartNo_KeyUp(object sender, KeyEventArgs e)
        {
            
            if (e.Key != System.Windows.Input.Key.Enter) return;
            string strPartNo = "";
            Decimal intSlvt = new Decimal(1);
            try
            {
                intSlvt = this.txtSlPartNo == null ? 1 : Convert.ToInt32(this.txtSlPartNo.Value);
                strPartNo = this.txtPartNo.Text == null ? "" : this.txtPartNo.Text.ToString().Trim();
                if (!string.IsNullOrEmpty(strPartNo))
                {
                    DataRow row = this.GetRowTable("v_dmlo", string.Format("ltrim(rtrim(part_no)) = '{0}'", strPartNo), "ma_vt");
                    if (row != null)
                    {
                        int ktvt = 0;
                        string ma_vt = row["ma_vt"].ToString().Trim();
                        string ma_lo = row["ma_lo"].ToString().Trim();
                        DataRowView dataRowCt = null;
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            if (string.IsNullOrEmpty(dataRowView["ma_vt"].ToString().Trim()))
                            {
                                ktvt = 1;
                                dataRowCt = dataRowView;
                                break;
                            }
                            if (dataRowView["ma_vt"].ToString().Trim().ToUpper() == ma_vt.ToUpper() && dataRowView["ma_lo"].ToString().Trim().ToUpper() == ma_lo.ToUpper())
                            {
                                ktvt = 2;
                                dataRowCt = dataRowView;
                                break;
                            }
                        }
                        switch (ktvt)
                        {
                            case 0:
                                DataRow dataRow = StartUpTrans.DsTrans.Tables[1].NewRow();
                                dataRow["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                                int result = 1;
                                string str = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                                if (str != null)
                                {
                                    int.TryParse(str.ToString(), out result);
                                    ++result;
                                }
                                dataRow["ma_vt"] = row["ma_vt"].ToString();
                                dataRow["ten_vt"] = row["ten_vt"];
                                dataRow["ten_vt2"] = row["ten_vt2"];
                                dataRow["dvt"] = row["dvt"];
                                dataRow["dvt1"] = row["dvt"];
                                dataRow["he_so1"] = 1;
                                dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)result);
                                dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                                dataRow["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                dataRow["so_luong"] = intSlvt;

                                dataRow["ma_lo"] = row["ma_lo"].ToString();
                                dataRow["ngay_sx"] = row["ngay_sx"];

                                FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                                StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);

                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);
                                break;
                            case 1:
                                dataRowCt["ma_vt"] = row["ma_vt"].ToString();
                                dataRowCt["ten_vt"] = row["ten_vt"];
                                dataRowCt["ten_vt2"] = row["ten_vt2"];
                                dataRowCt["dvt"] = row["dvt"];
                                dataRowCt["dvt1"] = row["dvt"];
                                dataRowCt["he_so1"] = 1;
                                dataRowCt["ma_ct"] = StartUpTrans.Ma_ct;
                                dataRowCt["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                dataRowCt["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                dataRowCt["so_luong"] = intSlvt;

                                dataRowCt["ma_lo"] = row["ma_lo"].ToString();
                                dataRowCt["ngay_sx"] = row["ngay_sx"];

                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);

                                break;
                            case 2:
                                Decimal intSlvtThem = this.ParseDecimal(dataRowCt["so_luong"], new Decimal(0));
                                if (intSlvt == new Decimal(1))
                                {
                                    intSlvt = this.ParseDecimal(intSlvt + intSlvtThem, new Decimal(0));
                                }
                                dataRowCt["so_luong"] = intSlvt;
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);
                                break;
                        }
                        this.txtPartNo.Text = "";
                        this.txtSlPartNo.Value = 1;
                        this.tblmavtkq.Text = (StartUpTrans.M_LAN == "V" ? "Mã vật tư: " : "Item code: ") + row["ma_vt"].ToString().Trim();
                        this.tblmavtkq.Foreground = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Navy);

                    }
                    else
                    {
                        this.tblmavtkq.Text = (StartUpTrans.M_LAN == "V" ? "Không tìm thấy mã vật tư, kiểm tra lại dữ liệu!" : "Item code: ");
                        this.tblmavtkq.Foreground = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Red);

                    }
                }
            }
            catch (Exception ex)
            {
                this.tblmavtkq.Text = (StartUpTrans.M_LAN == "V" ? "Lỗi thực thi số liệu!" : "Item code: ");
                this.tblmavtkq.Foreground = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Red);
            }
        }
        protected override bool IsEnterToPassObject(object sender)
        {
            return (!(sender is TextBox) || !((sender as TextBox).Name == "txtPartNo")) && base.IsEnterToPassObject(sender);
        }

        private void btnChonFile_Click(object sender, RoutedEventArgs e)
        {
            string currentDirectory = Environment.CurrentDirectory;
            var fileContent = string.Empty;
            var filePath = string.Empty;

            OpenFileDialog openFileDialog = new OpenFileDialog();
            openFileDialog.FileName = "";
            //openFileDialog.Filter = "File đính kèm (*.txt)|*.txt|All files (*.*)|*.*";
            openFileDialog.Filter = "File đính kèm (*.txt)|*.txt";
            openFileDialog.FilterIndex = 1;
            bool? nullable = openFileDialog.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) != 0)
            {
                filePath = openFileDialog.FileName;
                if (Path.GetExtension(filePath) == ".txt")
                {
                    var fileStream = openFileDialog.OpenFile();

                    using (StreamReader reader = new StreamReader(fileStream))
                    {
                        fileContent = reader.ReadToEnd();
                    }
                    if (!string.IsNullOrEmpty(fileContent))
                    {
                        string[] words = fileContent.Split('\r');
                        foreach (var word in words)
                        {
                            string str = word.Replace("\n", "").Trim();
                            int vitri = str.IndexOf(",");
                            string strPartNo = str.Substring(0, vitri);
                            Decimal intSlvt = new Decimal(1);
                            //decimal.TryParse(str.Substring(vitri + 1), out intSlvt);

                            if (!string.IsNullOrEmpty(strPartNo))
                            {
                                DataRow row = this.GetRowTable("v_dmlo", string.Format("ltrim(rtrim(part_no)) = '{0}'", strPartNo), "ma_vt");
                                if (row != null)
                                {
                                    int ktvt = 0;
                                    string ma_vt = row["ma_vt"].ToString().Trim();
                                    string ma_lo = row["ma_lo"].ToString().Trim();
                                    DataRowView dataRowCt = null;
                                    foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                                    {
                                        if (string.IsNullOrEmpty(dataRowView["ma_vt"].ToString().Trim()))
                                        {
                                            ktvt = 1;
                                            dataRowCt = dataRowView;
                                            break;
                                        }
                                        if (dataRowView["ma_vt"].ToString().Trim().ToUpper() == ma_vt.ToUpper() && dataRowView["ma_lo"].ToString().Trim().ToUpper() == ma_lo.ToUpper())
                                        {
                                            ktvt = 2;
                                            dataRowCt = dataRowView;
                                            break;
                                        }
                                    }
                                    switch (ktvt)
                                    {
                                        case 0:
                                            DataRow dataRow = StartUpTrans.DsTrans.Tables[1].NewRow();
                                            dataRow["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                                            int result = 1;
                                            string strrec0 = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                                            if (strrec0 != null)
                                            {
                                                int.TryParse(strrec0.ToString(), out result);
                                                ++result;
                                            }
                                            dataRow["ma_vt"] = row["ma_vt"].ToString();
                                            dataRow["ten_vt"] = row["ten_vt"];
                                            dataRow["ten_vt2"] = row["ten_vt2"];
                                            dataRow["dvt"] = row["dvt"];
                                            dataRow["dvt1"] = row["dvt"];
                                            dataRow["he_so1"] = 1;
                                            dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), result);
                                            dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                                            dataRow["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                            dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                            dataRow["so_luong"] = intSlvt;

                                            dataRow["ma_lo"] = row["ma_lo"].ToString();
                                            dataRow["ngay_sx"] = row["ngay_sx"];

                                            FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                                            StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);

                                            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);
                                            break;
                                        case 1:
                                            dataRowCt["ma_vt"] = row["ma_vt"].ToString();
                                            dataRowCt["ten_vt"] = row["ten_vt"];
                                            dataRowCt["ten_vt2"] = row["ten_vt2"];
                                            dataRowCt["dvt"] = row["dvt"];
                                            dataRowCt["dvt1"] = row["dvt"];
                                            dataRowCt["he_so1"] = 1;
                                            dataRowCt["ma_ct"] = StartUpTrans.Ma_ct;
                                            dataRowCt["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                            dataRowCt["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                            dataRowCt["so_luong"] = intSlvt;

                                            dataRowCt["ma_lo"] = row["ma_lo"].ToString();
                                            dataRowCt["ngay_sx"] = row["ngay_sx"];

                                            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);

                                            break;
                                        case 2:
                                            dataRowCt["so_luong"] = intSlvt;
                                            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter);
                                            break;
                                    }
                                }
                            }
                        }
                    }
                }
                else
                {
                    int num2 = (int)ExMessageBox.Show(825, StartupBase.SasObj, "Định dạng file không hợp (File đính kèm (*.txt)|*.txt)!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                }    
                
            }
            Environment.CurrentDirectory = currentDirectory;
        }
    }
}
