using Infragistics.Windows.Controls;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using InvtLib;
using SasControls;
using SasControls.ControlLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Linq;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace INCTPXE
{
    public partial class FrmINCTPXE : FormTrans
    {
        public static int iRow = 0;
        private int iOldRow = 0;
        private string so_ct_loc_pn = string.Empty;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        private CodeValueBindingObject IsInEditMode;
        private CodeValueBindingObject IsCheckedSua_tien;
        private CodeValueBindingObject IsSua_tk_no;
        private CodeValueBindingObject IsCheckedSua_gia;
        private CodeValueBindingObject Ty_Gia_ValueChange;
        private DataSet dsCheckData;
        public DataSet DsVitual;

        public FrmINCTPXE()
        {
            this.InitializeComponent();
            this.Loaded += new RoutedEventHandler(this.FrmINCTPXE_Loaded);
            this.BindingSasObj = StartupBase.SasObj;
            this.C_QS = this.txtMa_qs;
            this.C_NgayHT = this.txtNgay_ct;
            this.C_So_ct = this.txtSo_ct;
            this.C_Ma_nt = this.txtma_nt;
        }

        private void FrmINCTPXE_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 1)
                    FrmINCTPXE.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                this.IsInEditMode = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsInEditMode");
                this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Ma_nt0");
                this.Voucher_Lan0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Lan0");
                this.IsCheckedSua_tien = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedSua_tien");
                this.IsSua_tk_no = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsSua_tk_no");
                this.IsCheckedSua_gia = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedSua_gia");
                this.Ty_Gia_ValueChange = (CodeValueBindingObject)this.FormMain.FindResource((object)"Ty_Gia_ValueChange");
                this.SetBinding(FormTrans.IsEditModeProperty, (BindingBase)new Binding("Value")
                {
                    Source = (object)this.IsInEditMode,
                    Mode = BindingMode.OneWay
                });
                this.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                this.GrdCt.Lan = this.M_LAN;
                FreeCodeFieldLib.InitFreeCodeField(this.BindingSasObj, (BasicGridView)this.GrdCt, StartUpTrans.Ma_ct, 1);
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
                    this.txtStatus.ItemsSource = (IEnumerable)StartUpTrans.tbStatus.DefaultView;
                    this.LoadData();
                    this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                    this.IsCheckedSua_tien.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"].ToString() == "1";
                    this.IsSua_tk_no.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_dl"].ToString().Trim() != "";
                    this.IsCheckedSua_gia.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["px_gia_dd"].ToString() == "1";
                    this.Ty_Gia_ValueChange.Value = true;
                }
                this.Voucher_Lan0.Value = this.M_LAN.Equals("V");
                this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
                this.TabInfo.SelectedIndex = 0;
                this.SetFocusToolbar();

                //Quan ly lo
                if (StartUp.M_QL_LO_CK.ToString().Trim() != "1")
                {
                    if (this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ma_lo")))
                    {
                        this.GrdCt.FieldLayouts[0].Fields["ma_lo"].Visibility = Visibility.Collapsed;
                    }
                    if (this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ngay_hh")))
                    {
                        this.GrdCt.FieldLayouts[0].Fields["ngay_hh"].Visibility = Visibility.Collapsed;
                    }
                }

                if (!(StartupBase.SasObj.GetOption("M_TON_KHO13").ToString() != "1") || !this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ton13")))
                    return;
                this.GrdCt.FieldLayouts[0].Fields["ton13"].Visibility = Visibility.Collapsed;
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        private void DefaultView_ListChanged(object sender, ListChangedEventArgs e)
        {
            Debug.WriteLine("============= DefaultView_ListChanged ============");
            Debug.WriteLine(string.Format("Old: {0}, new: {1}", (object)e.OldIndex, (object)e.NewIndex));
            try
            {
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            }
            catch (Exception ex)
            {
                Debug.Write(string.Format("Error Index: {0}", (object)e.NewIndex));
                Debug.WriteLine(ex.Message + "\n");
            }
        }

        private void LoadData()
        {
            this.GrdLayout00.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.gridlayout40.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.gridlayout50.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.GrdCt.DataSource = (IEnumerable)StartUpTrans.DsTrans.Tables[1].DefaultView;
        }

        private void V_Next()
        {
            if (FrmINCTPXE.iRow < StartUpTrans.DsTrans.Tables[0].Rows.Count - 1)
                ++FrmINCTPXE.iRow;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
        }

        private void V_Previous()
        {
            if (FrmINCTPXE.iRow > 1)
                --FrmINCTPXE.iRow;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
        }

        private void V_Top()
        {
            FrmINCTPXE.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count >= 2 ? 1 : 0;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
        }

        private void V_Bottom()
        {
            FrmINCTPXE.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
        }

        private void V_Moi()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.Add;
                string stt_rec = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                if (string.IsNullOrEmpty(stt_rec))
                    return;
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                this.txtMa_kho_x.IsFocus = true;
                DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                row1["stt_rec"] = (object)stt_rec;
                row1["ma_ct"] = (object)StartUpTrans.Ma_ct;
                row1["ma_gd"] = (object)StartUpTrans.DmctInfo["ma_gd"].ToString();
                if (this.txtNgay_ct.Value == null)
                    row1["ngay_ct"] = (object)DateTime.Now.Date;
                row1["ngay_ct"] = !SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)) ? (object)DateTime.Now.Date : (object)this.txtNgay_ct.dValue.Date;
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 1)
                {
                    row1["ma_nt"] = StartUpTrans.DmctInfo["ma_nt"];
                    row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id);
                }
                else
                {
                    row1["ma_nt"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["ma_nt"];
                    row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["ma_qs"].ToString().Trim());
                }
                DateTime dateTime;
                if (row1["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                {
                    row1["ty_giaf"] = (object)1;
                }
                else
                {
                    DataRow dataRow = row1;
                    string _ma_nt = row1["ma_nt"].ToString().Trim();
                    dataRow["ty_giaf"] = (object)StartUp.GetRates(_ma_nt, Convert.ToDateTime(row1["ngay_ct"]).Date);
                }
                row1["status"] = StartUpTrans.DmctInfo["ma_post"];
                row1["sua_tien"] = (object)0;
                row1["px_gia_dd"] = (object)0;
                row1["t_tien"] = (object)0;
                row1["t_tien_nt"] = (object)0;
                row1["sl_in"] = (object)0;
                DataRow row2 = StartUpTrans.DsTrans.Tables[1].NewRow();
                row2["stt_rec"] = (object)stt_rec;
                row2["stt_rec0"] = (object)string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)1);
                row2["ma_ct"] = (object)StartUpTrans.Ma_ct;
                DataRow dataRow1 = row2;
                DateTime date1;
                if (this.txtNgay_ct.Value != null)
                {
                    dateTime = this.txtNgay_ct.dValue;
                    date1 = dateTime.Date;
                }
                else
                {
                    dateTime = DateTime.Now;
                    date1 = dateTime.Date;
                }
                dataRow1["ngay_ct"] = (object)date1;
                row2["gia_nt"] = (object)0;
                row2["tien_nt"] = (object)0;
                row2["gia"] = (object)0;
                row2["tien"] = (object)0;
                row2["ton13"] = (object)0;
                StartUpTrans.DsTrans.Tables[0].Rows.Add(row1);
                StartUpTrans.DsTrans.Tables[1].Rows.Add(row2);
                this.iOldRow = FrmINCTPXE.iRow;
                FrmINCTPXE.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                StartUp.DataFilter(stt_rec);
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                this.IsInEditMode.Value = true;
                this.TabInfo.SelectedIndex = 0;
                this.txtMa_kho_x.IsFocus = true;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Sua()
        {
            if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 0)
            {
                int num = (int)ExMessageBox.Show(1165, StartupBase.SasObj, "Không có dữ liệu!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                this.txtMa_kho_x.IsFocus = true;
                FormTrans.currActionTask = ActionTask.Edit;
                this.DsVitual = new DataSet();
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[0].DefaultView.ToTable());
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[1].DefaultView.ToTable());
                this.IsVisibilityFieldsXamDataGridBySua_Tien();
                this.TabInfo.SelectedIndex = 0;
                this.IsInEditMode.Value = true;
                this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
                this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            }
        }

        private void V_Copy()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Copy;
            FrmCopy frmCopy = new FrmCopy();
            frmCopy.Closed += new EventHandler(this._formcopy_Closed);
            frmCopy.ShowDialog();
        }

        private void _formcopy_Closed(object sender, EventArgs e)
        {
            if (!(sender as FrmCopy).isCopy)
                return;
            string stt_rec = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
            if (!string.IsNullOrEmpty(stt_rec))
            {
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtMa_kho_x.IsFocus = true));
                DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                row1.ItemArray = StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow].ItemArray;
                row1["stt_rec"] = (object)stt_rec;
                row1["ngay_ct"] = (object)FrmCopy.ngay_ct;
                row1["status"] = StartUpTrans.DmctInfo["ma_post"];
                if (StartUpTrans.M_ngay_lct.Equals("0"))
                    row1["ngay_lct"] = (object)FrmCopy.ngay_ct;
                row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, row1["ma_qs"].ToString().Trim());
                row1["so_ct"] = !(row1["ma_qs"].ToString().Trim() != "") ? (object)"" : (object)this.GetNewSoct(StartupBase.SasObj, row1["ma_qs"].ToString());
                row1["sl_in"] = (object)0;
                row1["so_cttmp"] = row1["so_ct"];
                StartUpTrans.DsTrans.Tables[0].Rows.Add(row1);
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                {
                    foreach (DataRow dataRow in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'"))
                    {
                        DataRow row2 = StartUpTrans.DsTrans.Tables[1].NewRow();
                        row2.ItemArray = dataRow.ItemArray;
                        row2["stt_rec"] = (object)stt_rec;
                        StartUpTrans.DsTrans.Tables[1].Rows.Add(row2);
                    }
                }
                this.iOldRow = FrmINCTPXE.iRow;
                FrmINCTPXE.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                StartUp.DataFilter(stt_rec);
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                this.IsInEditMode.Value = true;
                this.TabInfo.SelectedIndex = 0;
            }
        }

        private void V_In()
        {
            new FrmIn(this.IsNd51).ShowDialog();
        }

        private void V_Nhan()
        {
            try
            {
                if (this.CheckValue())
                {
                    if (!this.IsSequenceSave)
                    {
                        DateTime dateTime = (DateTime)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                        object obj = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["px_gia_dd"];
                        string str1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                        string str2 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString();
                        if (dateTime >= StartUp.ngay_gia_px && obj.ToString() != "1")
                        {
                            SqlCommand sqlcmd = new SqlCommand("Ingia_px");
                            sqlcmd.CommandType = CommandType.StoredProcedure;
                            sqlcmd.Parameters.Add("@Ngay_ct", SqlDbType.SmallDateTime).Value = (object)dateTime;
                            sqlcmd.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = (object)"";
                            sqlcmd.Parameters.Add("@Ma_vt", SqlDbType.VarChar).Value = (object)"";
                            sqlcmd.Parameters.Add("@So_luong", SqlDbType.Decimal).Value = (object)0;
                            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                            {
                                string str3 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_ton"].ToString().Trim();
                                if (str3.Equals("1") || str3.Equals("4"))
                                {
                                    string str4 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString();
                                    Decimal num = (Decimal)StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_luong"];
                                    sqlcmd.Parameters["@Ma_kho"].Value = (object)str2;
                                    sqlcmd.Parameters["@Ma_vt"].Value = (object)str4;
                                    sqlcmd.Parameters["@So_luong"].Value = (object)num;
                                    DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlcmd);
                                    if (dataSet != null && dataSet.Tables.Count != 0 && dataSet.Tables[0].Rows.Count != 0)
                                    {
                                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia"] = dataSet.Tables[0].Rows[0]["gia"];
                                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien"] = dataSet.Tables[0].Rows[0]["tien"];
                                        if (StartUpTrans.M_ma_nt0 == str1)
                                        {
                                            StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_nt"] = dataSet.Tables[0].Rows[0]["gia"];
                                            StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien_nt"] = dataSet.Tables[0].Rows[0]["tien"];
                                        }
                                        else
                                        {
                                            StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_nt"] = dataSet.Tables[0].Rows[0]["gia_nt"];
                                            StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien_nt"] = dataSet.Tables[0].Rows[0]["tien_nt"];
                                        }
                                    }
                                }
                            }
                        }
                        this.UpdateTotal();
                    }
                    DataTable LocalTable1 = StartUpTrans.DsTrans.Tables[1].Clone();
                    foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                    {
                        if (!this.IsSequenceSave)
                        {
                            dataRowView.Row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                            dataRowView.Row["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                            dataRowView.Row["ngay_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                        }

                        if (dataRowView["dvt1"].ToString().Trim() == dataRowView["dvt"].ToString().Trim())
                        {
                            dataRowView["he_so1"] = 0;
                            dataRowView["so_luong1"] = 0;
                        }
                        if ((Decimal)dataRowView["he_so1"] != new Decimal(0))
                        {
                            dataRowView["so_luong1"] = (Decimal)(Convert.ToDecimal(dataRowView["so_luong"]) * Convert.ToDecimal(dataRowView["he_so1"]));
                        }

                        LocalTable1.Rows.Add(dataRowView.Row.ItemArray);
                    }
                    DataTable LocalTable2 = StartUpTrans.DsTrans.Tables[0].Clone();
                    LocalTable2.Rows.Add(StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row.ItemArray);
                    if (!this.IsSequenceSave)
                        LocalTable2.Rows[0]["status"] = (object)0;
                    DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable2, "stt_rec;row_id");
                    if (!DataProvider.UpdateCtTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable1, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
                    {
                        int num1 = (int)ExMessageBox.Show(1170, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                    else
                    {
                        bool flag = false;
                        if (!this.IsSequenceSave)
                        {
                            if (!flag)
                            {
                                this.dsCheckData = StartUp.CheckData(FormTrans.currActionTask == ActionTask.Edit ? 0 : 1);
                                this.dsCheckData.Tables[0].AcceptChanges();
                                if (this.dsCheckData.Tables.Count > 0)
                                {
                                    string str = "";
                                    foreach (DataRowView dataRowView in this.dsCheckData.Tables[0].DefaultView)
                                    {
                                        if (!flag)
                                        {
                                            switch (dataRowView[0].ToString())
                                            {
                                                case "PH01":
                                                    if (StartUpTrans.M_trung_so.Equals("1"))
                                                    {
                                                        if (ExMessageBox.Show(1175, StartupBase.SasObj, "Có chứng từ trùng số. Số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]. Có lưu chứng từ này không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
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
                                                        int num2 = (int)ExMessageBox.Show(1180, StartupBase.SasObj, "Số chứng từ đã tồn tại!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                        this.txtSo_ct.SelectAll();
                                                        this.txtSo_ct.Focus();
                                                        flag = true;
                                                        break;
                                                    }
                                                    break;
                                                case "PH02":
                                                    if (!flag && FormTrans.currActionTask != ActionTask.Edit && this.dsCheckData.Tables.Count > 1)
                                                    {
                                                        int int32 = Convert.ToInt32(this.dsCheckData.Tables[1].Rows[0][0]);
                                                        this.dsCheckData.Tables[2].Rows[0][0].ToString().Trim();
                                                        Convert.ToInt32(this.dsCheckData.Tables[3].Rows[0][0]);
                                                        switch (int32)
                                                        {
                                                            case 1:
                                                                int num2 = (int)ExMessageBox.Show(1185, FormTrans.SasO, "Ngày bắt đầu sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtNgay_ct.Focus();
                                                                flag = true;
                                                                break;
                                                            case 2:
                                                                int num3 = (int)ExMessageBox.Show(1190, FormTrans.SasO, "Quyền sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtMa_qs.IsFocus = true;
                                                                flag = true;
                                                                break;
                                                            case 3:
                                                                string lower = this.dsCheckData.Tables[4].Rows[0]["ten_tthd"].ToString().Trim().ToLower();
                                                                int num4 = (int)ExMessageBox.Show(1195, FormTrans.SasO, "Số hóa đơn của ký hiệu [" + this.txtMa_qs.Text.Trim() + "] đã [" + lower + "]!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                                                                flag = true;
                                                                break;
                                                        }
                                                        break;
                                                    }
                                                    break;
                                                case "PH03":
                                                    int num5 = (int)ExMessageBox.Show(1200, StartupBase.SasObj, "Số hóa đơn không liên tục!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                                                    break;
                                                case "CT01":
                                                    int int16_1 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num6 = (int)ExMessageBox.Show(1205, StartupBase.SasObj, "Tk nợ là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_1] as DataRecord).Cells["tk_vt"];
                                                    this.GrdCt.Focus();
                                                    break;
                                                case "CT02":
                                                    int int16_2 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num7 = (int)ExMessageBox.Show(1210, StartupBase.SasObj, "Tk có là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_2] as DataRecord).Cells["ma_nx_i"];
                                                    this.GrdCt.Focus();
                                                    break;
                                                case "CT03":
                                                    StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ton13"] = InFuncLib.GetTon13(StartupBase.SasObj, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString(), StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString(), StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vv_i"].ToString());
                                                    if (!str.Contains(StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString().Trim()))
                                                    {
                                                        str = str + StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString().Trim() + ", ";
                                                        break;
                                                    }
                                                    break;
                                            }
                                            this.dsCheckData.Tables[0].Rows.Remove(dataRowView.Row);
                                        }
                                        else
                                            break;
                                    }
                                    if (!string.IsNullOrEmpty(str))
                                    {
                                        if (StartUp.M_CHK_TON_VT.Equals("2"))
                                        {
                                            int num2 = (int)ExMessageBox.Show(1215, StartupBase.SasObj, "Có vật tư [" + str + "] xuất âm hoặc tồn kho nhỏ hơn tồn tối thiếu, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                            flag = true;
                                        }
                                        else if (StartUp.M_CHK_TON_VT.Equals("1"))
                                        {
                                            int num8 = (int)ExMessageBox.Show(1220, StartupBase.SasObj, "Có vật tư [" + str + "] xuất âm hoặc tồn kho nhỏ hơn tồn tối thiếu!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                        }
                                    }
                                }
                            }
                            if (!flag && this.IsNd51)
                            {
                                if (this.txtMa_qs.RowResult == null)
                                    this.txtMa_qs.SearchInit();
                                this.UpdateNewSoCt(FormTrans.SasO, this.txtMa_qs.Text);
                                if (FormTrans.currActionTask == ActionTask.Edit && this.txtMa_qs.RowResult != null)
                                    this.UpdateNewNgayCt(FormTrans.SasO, this.txtMa_qs.Text, this.GetCurrentSo_ct(this.txtMa_qs.RowResult["transform"].ToString(), this.txtSo_ct.Text.Trim()));
                            }
                        }
                        if (!flag)
                        {
                            string _stt_rec1 = StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                            new Thread((ThreadStart)(() =>
                           {
                               this.Post();
                               if (this.IsSequenceSave)
                                   return;
                               this.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (Delegate)new Action(() =>
                 {
                     if (!StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString().Equals(_stt_rec1))
                         return;
                     this.UpdateTonKho();
                 }));
                           })).Start();
                            if (!this.IsSequenceSave)
                            {
                                int pos = this.GetiRow(StartUpTrans.DsTrans.Tables[0], StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString());
                                if (FrmINCTPXE.iRow != pos)
                                {
                                    DataRow row1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row;
                                    DataRow row2 = StartUpTrans.DsTrans.Tables[0].NewRow();
                                    row2.ItemArray = row1.ItemArray;
                                    if (FrmINCTPXE.iRow > pos)
                                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos);
                                    else
                                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos + 1);
                                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                    StartUpTrans.DsTrans.Tables[0].Rows.Remove(row1);
                                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                    FrmINCTPXE.iRow = pos;
                                }
                                this.so_ct_loc_pn = string.Empty;
                                this.IsInEditMode.Value = false;
                                FormTrans.currActionTask = ActionTask.View;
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

        private void Post()
        {
            string format = "exec [dbo].{0} @stt_rec";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 2 ? string.Format(format, (object)"[INCTPXE-Post]") : string.Format(format, (object)StartUpTrans.Post_store[2]));
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }

        private bool CheckValue()
        {
            bool flag = true;
            if (!this.IsSequenceSave && this.IsInEditMode.Value)
            {
                this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                {
                    TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                    if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                        return false;
                }
                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString()))
                {
                    int num = (int)ExMessageBox.Show(1225, StartupBase.SasObj, "Chưa có mã kho xuất!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    flag = false;
                    this.txtMa_kho_x.IsFocus = true;
                }
                else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_khon"].ToString()))
                {
                    int num = (int)ExMessageBox.Show(1230, StartupBase.SasObj, "Chưa có mã kho nhập!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    flag = false;
                    this.txtMa_kho_n.IsFocus = true;
                }
                else if (this.txtNgay_ct.dValue == new DateTime())
                {
                    int num = (int)ExMessageBox.Show(1235, StartupBase.SasObj, "Chưa vào ngày hạch toán!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtNgay_ct.Focus();
                    flag = false;
                }
                else
                {
                    int num1;
                    if (flag && StartUp.M_NGAY_BAT_DAU.HasValue)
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
                                goto label_16;
                            }
                        }
                        num1 = 0;
                    }
                    else
                        num1 = 1;
                    label_16:
                    if (num1 == 0)
                    {
                        int num2 = (int)ExMessageBox.Show(1024, StartupBase.SasObj, "Ngày hạch toán không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtNgay_ct.Focus();
                    }
                    else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()))
                    {
                        int num2 = (int)ExMessageBox.Show(12490, StartupBase.SasObj, "Chưa nhập quyển chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtMa_qs.IsFocus = true;
                    }
                    else if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0)
                    {
                        int num2 = (int)ExMessageBox.Show(1245, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.NewRowCt();
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[0] as DataRecord).Cells["ma_vt"];
                        this.GrdCt.Focus();
                    }
                }
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                {
                    int index = 0;
                    foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                    {
                        if (string.IsNullOrEmpty(dataRowView.Row["ma_vt"].ToString().Trim()))
                        {
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_vt"];
                            this.GrdCt.Focus();
                            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.F2);
                            return false;
                        }
                        if (int.Parse(dataRowView["gia_ton"].ToString()) == 3)
                        {
                            if (Decimal.Parse(dataRowView["so_luong"].ToString()) == new Decimal(0))
                            {
                                int num = (int)ExMessageBox.Show(1250, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["so_luong"];
                                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                return false;
                            }
                        }
                        else
                        {
                            if (string.IsNullOrEmpty(dataRowView.Row["tk_vt"].ToString().Trim()))
                            {
                                this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_vt"];
                                this.GrdCt.Focus();
                                SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.F2);
                                return false;
                            }
                            if (string.IsNullOrEmpty(dataRowView.Row["ma_nx_i"].ToString().Trim()))
                            {
                                this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_nx_i"];
                                this.GrdCt.Focus();
                                SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.F2);
                                return false;
                            }
                        }
                        ++index;
                    }
                }
                if (!this.IsNd51)
                {
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()) && flag)
                    {
                        int num = (int)ExMessageBox.Show(1275, StartupBase.SasObj, "Chưa vào số chứng từ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtSo_ct.Text = this.txtSo_ct.Text.Trim();
                        this.txtSo_ct.Focus();
                    }
                }
                else
                {
                    if (flag)
                        this.txtMa_qs.SearchInit();
                    if (flag && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()))
                    {
                        int num = (int)ExMessageBox.Show(1295, StartupBase.SasObj, "Chưa vào số hóa đơn!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                        flag = false;
                    }
                    else if (flag && !this.CheckSo_ct(this.txtMa_qs.RowResult["transform"].ToString(), Convert.ToDecimal(this.txtMa_qs.RowResult["so_ct1"].ToString()), Convert.ToDecimal(this.txtMa_qs.RowResult["so_ct2"].ToString()), this.txtSo_ct.Text.Trim()))
                    {
                        int num = (int)ExMessageBox.Show(1300, StartupBase.SasObj, "Hóa đơn không thuộc ký hiệu hóa đơn hiện hành!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                        flag = false;
                    }
                    if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 10 && flag)
                    {
                        int num = (int)ExMessageBox.Show(1315, StartupBase.SasObj, "Số dòng chi tiết không được nhiều hơn 10 dòng!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                    }
                }
            }
            return flag;
        }

        public static Decimal ParseDecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = defaultvalue;
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        public int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        private void UpdateTonKho()
        {
            string str1 = "";
            string str2 = "";
            string str3 = "";
            string strlo = "";
            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
            {
                if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["vt_ton_kho"], 0) == 1)
                {
                    str1 = str1 + ";" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString().Trim();
                    str2 = str2 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                    str3 = str3 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                    strlo = strlo + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_lo"].ToString().Trim();
                }
                else
                    StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = (object)DBNull.Value;
            }
            if (!string.IsNullOrEmpty(str1) && !string.IsNullOrEmpty(str2))
            {
                string ma_kho = str1.Substring(1);
                string ma_vt = str2.Substring(1);
                string ma_vv = str3.Substring(1);
                string ma_lo = strlo.Substring(1);
                DataTable listTon13 = StartUp.M_QL_LO_CK.ToString() != "1" ? InFuncLib.GetListTon13(StartupBase.SasObj, ma_kho, ma_vt, ma_vv) : InFuncLib.GetListTon13Lo(StartupBase.SasObj, ma_kho, ma_vt, ma_vv, ma_lo);
                if (listTon13 != null && listTon13.Rows.Count > 0)
                {
                    for (int index = 0; index < listTon13.Rows.Count; ++index)
                    {
                        string str4 = listTon13.Rows[index]["ma_kho"].ToString().Trim();
                        listTon13.Rows[index]["ma_kho"] = (object)str4;
                        string str5 = listTon13.Rows[index]["ma_vt"].ToString().Trim();
                        listTon13.Rows[index]["ma_vt"] = (object)str5;
                        string str6 = listTon13.Rows[index]["ma_vv"].ToString().Trim();
                        listTon13.Rows[index]["ma_vv"] = (object)str6;
                        if (StartUp.M_QL_LO_CK.ToString().Trim() == "1")
                        {
                            string str7 = listTon13.Rows[index]["ma_lo"].ToString().Trim();
                            listTon13.Rows[index]["ma_lo"] = (object)str7;
                        }
                    }
                    listTon13.AcceptChanges();
                }
                if (listTon13 != null)
                {
                    for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                    {
                        string str4 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kho"].ToString().Trim();
                        string str5 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                        string str6 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                        string str7 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_lo"].ToString().Trim();
                        SqlCommand sqlcmd = new SqlCommand("exec [CheckTonvv] @Ma_kho");
                        sqlcmd.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = (object)str4;
                        if (this.ParseInt(StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows[0][0], 0) == 0)
                            str6 = "";
                        DataRow[] dataRowArray = StartUp.M_QL_LO_CK.ToString() != "1" ? listTon13.Select("ma_kho LIKE '" + str4 + "' AND ma_vt LIKE '" + str5 + "' AND ma_vv LIKE '" + str6 + "'") : listTon13.Select("ma_kho LIKE '" + str4 + "' AND ma_vt LIKE '" + str5 + "' AND ma_vv LIKE '" + str6 + "' AND ma_lo LIKE '" + str7 + "'");
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = dataRowArray.Length <= 0 ? (object)0 : dataRowArray[0]["ton13"];
                    }
                }
            }
            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
        }

        private void V_Tim()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                FrmTim frmTim = new FrmTim(StartupBase.SasObj, StartUpTrans.filterId, StartUpTrans.filterView);
                SysFunc.LoadIcon((Window)frmTim);
                frmTim.Closed += new EventHandler(this._FrmTim3_Closed);
                frmTim.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void _FrmTim3_Closed(object sender, EventArgs e)
        {
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
        }

        private void V_Xem()
        {
            FormTrans.currActionTask = ActionTask.View;
            string str1;
            if (!StartUpTrans.M_LAN.Equals("V"))
                str1 = StartUpTrans.CommandInfo["Ebrowse2"].ToString().Split('|')[0];
            else
                str1 = StartUpTrans.CommandInfo["Vbrowse2"].ToString().Split('|')[0];
            string strBrowse = str1;
            string str2;
            if (!StartUpTrans.M_LAN.Equals("V"))
                str2 = StartUpTrans.CommandInfo["Ebrowse2"].ToString().Split('|')[1];
            else
                str2 = StartUpTrans.CommandInfo["Vbrowse2"].ToString().Split('|')[1];
            string strBrowseCt = str2;
            DataTable dataTable = StartUpTrans.DsTrans.Tables[0].Copy();
            dataTable.Rows.RemoveAt(0);
            FormView formView = new FormView(StartupBase.SasObj, dataTable.DefaultView, StartUpTrans.DsTrans.Tables[1].DefaultView, strBrowse, strBrowseCt, "stt_rec");
            formView.frmBrw.Title = StartUp.M_Tilte;
            formView.ListFieldSum = "t_tien_nt;t_tien";
            FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, formView.frmBrw.oBrowseCt, StartUpTrans.Ma_ct, 1);
            formView.frmBrw.LanguageID = "INCTPXE_6";
            formView.ShowDialog();
            if (formView.DataGrid.ActiveRecord == null)
                return;
            int index = (formView.DataGrid.ActiveRecord as DataRecord).Index;
            if (index >= 0)
            {
                FrmINCTPXE.iRow = index + 1;
                string str3 = (formView.DataGrid.DataSource as DataView)[index]["stt_rec"].ToString();
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str3 + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str3 + "'";
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            }
        }

        private void V_Huy()
        {
            this.IsInEditMode.Value = false;
            switch (FormTrans.currActionTask)
            {
                case ActionTask.Add:
                case ActionTask.Copy:
                    this.V_Xoa();
                    if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                    {
                        FrmINCTPXE.iRow = this.iOldRow;
                        StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
                        break;
                    }
                    break;
                case ActionTask.Edit:
                    string str = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                    {
                        foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + str + "'"))
                            StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                    }
                    StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow].ItemArray = this.DsVitual.Tables[0].Rows[0].ItemArray;
                    StartUpTrans.DsTrans.Tables[1].Merge(this.DsVitual.Tables[1]);
                    this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                    break;
            }
            this.so_ct_loc_pn = string.Empty;
            FormTrans.currActionTask = ActionTask.None;
        }

        private void V_HuyHD()
        {
            try
            {
                bool flag = false;
                if (this.C_QS != null && this.C_NgayHT != null)
                {
                    switch (StartUpTrans.CheckQS(this.C_QS.Text, this.C_NgayHT.dValue.ToString("yyyyMMdd"), (int)Convert.ToInt16(FormTrans.SasO.UserInfo.Rows[0]["user_id"].ToString())))
                    {
                        case 1:
                            int num1 = (int)ExMessageBox.Show(1320, FormTrans.SasO, "Ngày bắt đầu sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            break;
                        case 2:
                            int num2 = (int)ExMessageBox.Show(1325, FormTrans.SasO, "Quyền sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            break;
                    }
                }
                if (!flag)
                {
                    FrmLogin frmLogin = new FrmLogin();
                    frmLogin.ShowDialog();
                    if (frmLogin.IsLogined)
                    {
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"] = (object)3;
                        DataTable LocalTable1 = StartUpTrans.DsTrans.Tables[0].Clone();
                        LocalTable1.Rows.Add(StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row.ItemArray);
                        DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable1, "stt_rec;row_id");
                        DataTable LocalTable2 = StartUpTrans.DsTrans.Tables[1].Clone();
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            dataRowView["ngay_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                            dataRowView["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                            dataRowView["ma_ct"] = (object)StartUpTrans.Ma_ct;
                            LocalTable2.Rows.Add(dataRowView.Row.ItemArray);
                        }
                        if (!DataProvider.UpdateCtTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable2, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
                        {
                            int num3 = (int)ExMessageBox.Show(1330, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        }
                        else
                            new Thread((ThreadStart)(() => this.Post())).Start();
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Xoa()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            if (FormTrans.currActionTask == ActionTask.None || FormTrans.currActionTask == ActionTask.View)
                FormTrans.currActionTask = ActionTask.Delete;
            try
            {
                string _stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                StartUpTrans.UpdateTkSd13(1, 0);
                StartUp.DeleteVoucher(_stt_rec, this.txtMa_qs.Text, FormTrans.currActionTask, this.IsNd51);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[0].Rows.RemoveAt(FrmINCTPXE.iRow);
                if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                {
                    foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + _stt_rec + "'"))
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                }
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    FrmINCTPXE.iRow = FrmINCTPXE.iRow > StartUpTrans.DsTrans.Tables[0].Rows.Count - 1 ? FrmINCTPXE.iRow - 1 : FrmINCTPXE.iRow;
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["stt_rec"].ToString());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            FormTrans.currActionTask = ActionTask.None;
        }

        private void IsVisibilityFieldsXamDataGrid(string ma_nt)
        {
            if (FormTrans.currActionTask != ActionTask.Add)
                this.UpdateTonKho();
            this.IsVisibilityFieldsXamDataGridByMa_NT(ma_nt);
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
            this.IsVisibilityFieldsXamDataGridBySua_Gia();
        }

        private void IsVisibilityFieldsXamDataGridByMa_NT(string ma_nt)
        {
            this.ChangeLanguage();
        }

        private void IsVisibilityFieldsXamDataGridBySua_Tien()
        {
            this.IsCheckedSua_tien.Value = this.Chksua_tien.IsChecked.Value;
        }

        private void IsVisibilityFieldsXamDataGridBySua_Gia()
        {
            this.IsCheckedSua_gia.Value = this.ChkSuaGia.IsChecked.Value;
        }

        private void txtMa_kho_x_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!this.IsInEditMode.Value || (this.txtMa_kho_x.RowResult == null || string.IsNullOrEmpty(this.txtMa_kho_x.Text.Trim()) || !this.txtMa_kho_x.IsDataChanged))
                return;
            this.txtTen_kho.Text = StartUpTrans.M_LAN.Equals("V") ? this.txtMa_kho_x.RowResult["ten_kho"].ToString().Trim() : this.txtMa_kho_x.RowResult["ten_kho2"].ToString().Trim();
            this.UpdateTonKho();
            for (int index = 0; index < this.GrdCt.Records.Count; ++index)
            {
                DataRecord record = this.GrdCt.Records[index] as DataRecord;
                if ((record.Cells["ma_vt"].Value != DBNull.Value || !string.IsNullOrEmpty(record.Cells["ma_vt"].Value.ToString().Trim())) && (record.Cells["tk_vt"].Value == DBNull.Value || string.IsNullOrEmpty(record.Cells["tk_vt"].Value.ToString().Trim())))
                {
                    AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(record.Cells["ma_vt"]).Editor as ControlHostEditor);
                    if (autoCompleteControl != null)
                    {
                        if (autoCompleteControl.RowResult == null)
                            autoCompleteControl.SearchInit();
                        if (autoCompleteControl.RowResult != null)
                        {
                            int num = this.txtMa_kho_x.RowResult["tk_dl"] == DBNull.Value ? 1 : (string.IsNullOrEmpty(this.txtMa_kho_x.RowResult["tk_dl"].ToString().Trim()) ? 1 : 0);
                            record.Cells["tk_vt"].Value = num != 0 ? autoCompleteControl.RowResult["tk_vt"] : this.txtMa_kho_x.RowResult["tk_dl"];
                        }
                    }
                }
            }
        }

        private void txtMa_kho_n_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            try
            {
                if (this.IsInEditMode.Value && (this.txtMa_kho_n.RowResult != null && !string.IsNullOrEmpty(this.txtMa_kho_n.Text.Trim()) && this.txtMa_kho_n.IsDataChanged))
                {
                    this.txtTen_kho_N.Text = StartUpTrans.M_LAN.Equals("V") ? this.txtMa_kho_n.RowResult["ten_kho"].ToString().Trim() : this.txtMa_kho_n.RowResult["ten_kho2"].ToString().Trim();
                    for (int index = 0; index < this.GrdCt.Records.Count; ++index)
                    {
                        DataRecord record = this.GrdCt.Records[index] as DataRecord;
                        if ((record.Cells["ma_nx_i"].Value != DBNull.Value || !string.IsNullOrEmpty(record.Cells["ma_nx_i"].Value.ToString().Trim())) && (record.Cells["ma_vt"].Value != DBNull.Value && !string.IsNullOrEmpty(record.Cells["ma_vt"].Value.ToString().Trim())))
                        {
                            AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControl != null)
                            {
                                if (autoCompleteControl.RowResult == null)
                                    autoCompleteControl.SearchInit();
                                if (autoCompleteControl.RowResult != null)
                                {
                                    int num = this.txtMa_kho_n.RowResult["tk_dl"] == DBNull.Value ? 1 : (string.IsNullOrEmpty(this.txtMa_kho_n.RowResult["tk_dl"].ToString().Trim()) ? 1 : 0);
                                    record.Cells["ma_nx_i"].Value = num != 0 ? autoCompleteControl.RowResult["tk_vt"] : this.txtMa_kho_n.RowResult["tk_dl"];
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

        private void txtma_nt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.Voucher_Ma_nt0 == null || !this.txtma_nt.IsDataChanged)
                return;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tg"] = this.txtma_nt.RowResult["loai_tg"];
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.IsVisibilityFieldsXamDataGridByMa_NT(this.txtma_nt.Text.Trim());
            if (this.txtma_nt.Text == StartUpTrans.M_ma_nt0.Trim())
                this.txtTy_gia.Value = (object)1;
            else
                this.txtTy_gia.Value = (object)StartUp.GetRates(this.txtma_nt.RowResult["ma_nt"].ToString().Trim(), Convert.ToDateTime(this.txtNgay_ct.Value).Date);
            this.CalculateTyGia();
        }

        private void txtTy_gia_LostFocus(object sender, RoutedEventArgs e)
        {
            if (FormTrans.currActionTask == ActionTask.Delete || FormTrans.currActionTask == ActionTask.View)
                return;
            if (this.txtTy_gia.Value == DBNull.Value)
                this.txtTy_gia.Value = (object)0;
            if (!(this.txtTy_gia.OldValue != this.txtTy_gia.nValue))
                return;
            this.CalculateTyGia();
            this.Ty_Gia_ValueChange.Value = !this.Ty_Gia_ValueChange.Value;
        }

        private void CalculateTyGia()
        {
            Decimal num1 = new Decimal(0);
            Decimal nValue = this.txtTy_gia.nValue;
            if (!(nValue != new Decimal(0)))
                return;
            for (int index = 0; index < this.GrdCt.Records.Count; ++index)
            {
                Decimal result1 = new Decimal(0);
                Decimal num2 = new Decimal(0);
                Decimal result2 = new Decimal(0);
                Decimal.TryParse((this.GrdCt.Records[index] as DataRecord).Cells["so_luong"].Value.ToString(), out result2);
                Decimal.TryParse((this.GrdCt.Records[index] as DataRecord).Cells["gia_nt"].Value.ToString(), out result1);
                if (result2 * result1 > new Decimal(0))
                    (this.GrdCt.Records[index] as DataRecord).Cells["tien_nt"].Value = (object)SysFunc.Round(result2 * result1, StartUpTrans.M_ROUND_NT);
                if (num2 * nValue > new Decimal(0))
                    (this.GrdCt.Records[index] as DataRecord).Cells["tien"].Value = (object)SysFunc.Round(num2 * nValue, StartUpTrans.M_ROUND);
                if (result1 * nValue > new Decimal(0))
                    (this.GrdCt.Records[index] as DataRecord).Cells["gia"].Value = (object)SysFunc.Round(result1 * nValue, StartUpTrans.M_ROUND_GIA);
            }
            this.UpdateTotal();
        }

        private void txtT_thue_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (FormTrans.currActionTask == ActionTask.Delete || FormTrans.currActionTask == ActionTask.View)
                return;
            Decimal result1 = new Decimal(0);
            Decimal result2 = new Decimal(0);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt"].ToString(), out result1);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"].ToString(), out result2);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["t_tt_nt"] = (object)(result1 + result2);
        }

        private void txtT_thue_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (FormTrans.currActionTask == ActionTask.Delete || FormTrans.currActionTask == ActionTask.View)
                return;
            Decimal result1 = new Decimal(0);
            Decimal result2 = new Decimal(0);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien"].ToString(), out result1);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"].ToString(), out result2);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmINCTPXE.iRow]["t_tt"] = (object)(result1 + result2);
        }

        private void txtThue_suat_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (FormTrans.currActionTask == ActionTask.Delete || FormTrans.currActionTask == ActionTask.View)
                return;
            this.UpdateTotal();
        }

        private void Chksua_tien_Click(object sender, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
            bool? isChecked = this.Chksua_tien.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 || !sender.GetType().Name.Equals("CheckBox"))
                return;
            this.CalculateTyGia();
        }

        private void ChkSuaGia_Click(object sender, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGridBySua_Gia();
        }

        public static DataRow GetGiaVonByMaLo(string ma_vt, string maLo)
        {
            string query = "EXEC dbo.GetGiaVonByMaLo @Ma_vt, @MaLo";
            SqlCommand sqlCommand = new SqlCommand(query);
            sqlCommand.Parameters.Add("@Ma_vt", SqlDbType.NVarChar, 50).Value = ma_vt;
            sqlCommand.Parameters.Add("@MaLo", SqlDbType.NVarChar, 50).Value = maLo;

            DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlCommand);
            if (dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
            {
                return dataSet.Tables[0].Rows[0];
            }
            return null;
        }
        private void GrdCt_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                if (!this.IsInEditMode.Value)
                    return;
                Decimal result1 = new Decimal(0);
                int result2 = 0;
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"].ToString(), out result2);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result1);
                if (this.GrdCt.ActiveCell != null && StartUpTrans.DsTrans.Tables[1].GetChanges(DataRowState.Deleted) == null)
                {
                    switch (e.Cell.Field.Name)
                    {
                        case "ma_vt":
                            if (e.Editor.Value == null || !e.Cell.IsDataChanged)
                                break;
                            AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                            if (autoCompleteControl1.RowResult != null)
                            {
                                e.Cell.Record.Cells["vt_ton_kho"].Value = autoCompleteControl1.RowResult["vt_ton_kho"];
                                e.Cell.Record.Cells["gia_ton"].Value = autoCompleteControl1.RowResult["gia_ton"];
                                e.Cell.Record.Cells["ten_vt"].Value = autoCompleteControl1.RowResult["ten_vt"];
                                e.Cell.Record.Cells["ten_vt2"].Value = autoCompleteControl1.RowResult["ten_vt2"];
                                e.Cell.Record.Cells["dvt"].Value = autoCompleteControl1.RowResult["dvt"];
                                e.Cell.Record.Cells["ma_nx_i"].Value = autoCompleteControl1.RowResult["tk_vt"];
                                e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl1.RowResult["tk_vt"];
                                if (this.txtMa_kho_x.RowResult == null && !string.IsNullOrEmpty(this.txtMa_kho_x.Text.Trim()))
                                    this.txtMa_kho_x.SearchInit();
                                if (this.txtMa_kho_x.RowResult != null && (this.txtMa_kho_x.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(this.txtMa_kho_x.RowResult["tk_dl"].ToString().Trim())))
                                    e.Cell.Record.Cells["tk_vt"].Value = this.txtMa_kho_x.RowResult["tk_dl"];
                                if (this.txtMa_kho_n.RowResult == null && !string.IsNullOrEmpty(this.txtMa_kho_n.Text.Trim()))
                                    this.txtMa_kho_n.SearchInit();
                                if (this.txtMa_kho_n.RowResult != null && (this.txtMa_kho_n.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(this.txtMa_kho_n.RowResult["tk_dl"].ToString().Trim())))
                                    e.Cell.Record.Cells["ma_nx_i"].Value = this.txtMa_kho_n.RowResult["tk_dl"];
                                (e.Cell.Record.DataItem as DataRowView)["sua_tk_vt"] = autoCompleteControl1.RowResult["sua_tk_vt"];
                                ControlFunction.RefreshSingleBinding((DependencyObject)CellValuePresenter.FromCell(e.Cell.Record.Cells["tk_vt"]), AutoCompleteTextBox.IsReadOnlyProperty);
                                ControlFunction.RefreshSingleBinding((DependencyObject)CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_nx_i"]), AutoCompleteTextBox.IsReadOnlyProperty);
                            }
                            if (this.ParseInt(autoCompleteControl1.RowResult["vt_ton_kho"], 0) == 1)
                            {
                                if((!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(this.txtMa_kho_x.Text)))
                                {
                                    if (StartUp.M_QL_LO_CK != "1")
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, this.txtMa_kho_x.Text, e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                    }
                                    else
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13Lo(StartupBase.SasObj, this.txtMa_kho_x.Text, e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_lo"].ToString());
                                    }    
                                }
                                else
                                {
                                    e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                                }
                            }   
                            else
                            {
                                e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                            }    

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

                            this.IsSua_tk_no.Value = false;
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
                                    e.Cell.Record.Cells["ngay_hh"].Value = autoCompleteControlLo.RowResult["ngay_hh"] != DBNull.Value ? autoCompleteControlLo.RowResult["ngay_hh"] : (object)DBNull.Value;
                                }
                                else
                                {
                                    e.Cell.Record.Cells["ngay_hh"].Value = (object)DBNull.Value;
                                }
                            }
                            AutoCompleteTextBox autoCompleteControVT = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControVT.RowResult == null)
                                autoCompleteControVT.SearchInit();
                            if (autoCompleteControVT.RowResult != null)
                            {
                                if (this.ParseInt(autoCompleteControVT.RowResult["vt_ton_kho"], 0) == 1)
                                {
                                    if (!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(this.txtMa_kho_x.Text))
                                    {
                                        if (StartUp.M_QL_LO_CK != "1")
                                        {
                                            e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, this.txtMa_kho_x.Text, e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                        }
                                        else
                                        {
                                            e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13Lo(StartupBase.SasObj, this.txtMa_kho_x.Text, e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString(), e.Cell.Record.Cells["ma_lo"].Value.ToString());
                                        }
                                    }
                                    else
                                        e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                                }
                                else
                                    e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                                if (this.txtNgay_ct.dValue != new DateTime())
                                {
                                    DataRow dataRow = FrmINCTPXE.GetGiaVonByMaLo(e.Cell.Record.Cells["ma_vt"].Value.ToString(), e.Editor.Value.ToString());
                                    if (dataRow != null)
                                    {
                                        e.Cell.Record.Cells["gia_nt"].Value = !this.C_Ma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? dataRow["gia_nhap"] : dataRow["gia_nhap"];
                                        e.Cell.Record.Cells["gia"].Value = dataRow["gia_nhap"];
                                    }
                                }
                            }
                            break;
                        case "so_luong":
                            if (e.Editor.Value == null)
                                break;
                            Decimal result3 = new Decimal(0);
                            Decimal result4 = new Decimal(0);
                            Decimal result5 = new Decimal(0);
                            Decimal result6 = new Decimal(0);
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result3);
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2.RowResult != null && autoCompleteControl2.RowResult["gia_ton"] != DBNull.Value && int.Parse(autoCompleteControl2.RowResult["gia_ton"].ToString()) == 3 && result3 == new Decimal(0))
                            {
                                int num = (int)ExMessageBox.Show(1335, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                break;
                            }
                            if (e.Cell.IsDataChanged)
                            {
                                if (result3 == new Decimal(0))
                                {
                                    e.Cell.Record.Cells["gia_nt"].Value = (object)0;
                                    e.Cell.Record.Cells["gia"].Value = (object)0;
                                }
                                Decimal.TryParse(e.Cell.Record.Cells["gia_nt"].Value.ToString(), out result4);
                                if (result3 * result4 != new Decimal(0))
                                {
                                    if (!this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                                        e.Cell.Record.Cells["tien_nt"].Value = (object)SysFunc.Round(result3 * result4, StartUpTrans.M_ROUND_NT);
                                    else
                                        e.Cell.Record.Cells["tien_nt"].Value = (object)SysFunc.Round(result3 * result4, StartUpTrans.M_ROUND);
                                }
                                Decimal.TryParse(e.Cell.Record.Cells["gia"].Value.ToString(), out result5);
                                if (result3 * result5 != new Decimal(0))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result3 * result5, StartUpTrans.M_ROUND);
                                Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result6);
                                if (this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result6, StartUpTrans.M_ROUND);
                                this.UpdateTotal();
                                break;
                            }
                            break;
                        case "gia_nt":
                            if (e.Editor.Value == null || !e.Cell.IsDataChanged)
                                break;
                            Decimal result7 = new Decimal(0);
                            Decimal result8 = new Decimal(0);
                            Decimal result9 = new Decimal(0);
                            Decimal result10 = new Decimal(0);
                            Decimal result11 = new Decimal(0);
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result7);
                            Decimal.TryParse(e.Editor.Value.ToString(), out result8);
                            Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result10);
                            Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result11);
                            if (result7 * result8 != new Decimal(0))
                            {
                                bool? isChecked = this.Chksua_tien.IsChecked;
                                if ((!isChecked.GetValueOrDefault() ? 1 : (!isChecked.HasValue ? 1 : 0)) != 0)
                                {
                                    Decimal num = result7 * result8;
                                    result10 = this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? SysFunc.Round(num, StartUpTrans.M_ROUND) : SysFunc.Round(num, StartUpTrans.M_ROUND_NT);
                                    e.Cell.Record.Cells["tien_nt"].Value = (object)result10;
                                }
                            }
                            if (result1 * result8 != new Decimal(0))
                                e.Cell.Record.Cells["gia"].Value = (object)SysFunc.Round(result1 * result8, StartUpTrans.M_ROUND_GIA);
                            if (this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                                e.Cell.Record.Cells["gia"].Value = (object)SysFunc.Round(result8, StartUpTrans.M_ROUND_GIA);
                            Decimal.TryParse(e.Cell.Record.Cells["gia"].Value.ToString(), out result9);
                            if (result7 * result9 != new Decimal(0))
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result7 * result9, StartUpTrans.M_ROUND);
                            if (this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result10, StartUpTrans.M_ROUND);
                            this.UpdateTotal();
                            break;
                        case "tien_nt":
                            if (e.Cell.IsDataChanged)
                            {
                                Decimal result12 = new Decimal(0);
                                Decimal result13 = new Decimal(0);
                                Decimal result14 = new Decimal(0);
                                Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result13);
                                Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result14);
                                Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result12);
                                if (result13 * result1 != new Decimal(0))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result13 * result1, StartUpTrans.M_ROUND);
                                if (this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result13, StartUpTrans.M_ROUND);
                                Decimal num = FrmINCTPXE.ParseDecimal(e.Cell.Record.Cells["gia_nt"].Value, new Decimal(0));
                                if (num == new Decimal(0))
                                {
                                    if (result12 != new Decimal(0))
                                        num = SysFunc.Round(result13 / result12, StartUpTrans.M_ROUND_GIA);
                                    e.Cell.Record.Cells["gia_nt"].Value = (object)num;
                                }
                                this.UpdateTotal();
                                break;
                            }
                            break;
                        case "gia":
                            if (e.Cell.IsDataChanged)
                            {
                                Decimal result12 = new Decimal(0);
                                Decimal result13 = new Decimal(0);
                                Decimal num1 = new Decimal(0);
                                Decimal num2 = new Decimal(0);
                                Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result12);
                                Decimal.TryParse(e.Editor.Value.ToString(), out result13);
                                if (result13 * result12 != new Decimal(0))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result12 * result13, StartUpTrans.M_ROUND);
                                this.UpdateTotal();
                                break;
                            }
                            break;
                        case "tien":
                            Decimal result15 = new Decimal(0);
                            Decimal result16 = new Decimal(0);
                            Decimal result17 = new Decimal(0);
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result15);
                            Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result16);
                            Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result17);
                            this.UpdateTotal();
                            break;
                        case "ma_vv_i":
                            if (e.Cell.IsDataChanged)
                            {
                                this.UpdateTonKho();
                                break;
                            }
                            break;
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void UpdateTotal()
        {
            try
            {
                if (FormTrans.currActionTask == ActionTask.View)
                    return;
                StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                Decimal result1 = new Decimal(0);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'").ToString(), out result1);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = (object)result1;
                Decimal result2 = new Decimal(0);
                Decimal result3 = new Decimal(0);
                Decimal? nullable1 = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>("tien_nt")));
                if (nullable1.HasValue)
                    Decimal.TryParse(nullable1.ToString(), out result2);
                Decimal num = this.txtma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? SysFunc.Round(result2, StartUpTrans.M_ROUND) : SysFunc.Round(result2, StartUpTrans.M_ROUND_NT);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt"] = (object)num;
                Decimal? nullable2 = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>("tien")));
                if (nullable2.HasValue)
                    Decimal.TryParse(nullable2.ToString(), out result3);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien"] = (object)SysFunc.Round(result3, StartUpTrans.M_ROUND);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            return this.NewRowCt();
        }

        private bool NewRowCt()
        {
            try
            {
                DataRow dataRow = StartUpTrans.DsTrans.Tables[1].NewRow();
                dataRow["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                int result = 1;
                string str = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                if (str != null)
                {
                    int.TryParse(str.ToString(), out result);
                    ++result;
                }
                dataRow["stt_rec0"] = (object)string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)result);
                dataRow["ma_ct"] = (object)StartUpTrans.Ma_ct;
                dataRow["ngay_ct"] = this.txtNgay_ct.Value == null ? (object)DateTime.Now.Date : this.txtNgay_ct.Value;
                dataRow["gia_nt"] = (object)0;
                dataRow["gia"] = (object)0;
                dataRow["tien_nt"] = (object)0;
                dataRow["tien"] = (object)0;
                dataRow["ton13"] = (object)0;
                FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);
                return true;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return false;
            }
        }

        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
        }

        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!this.IsInEditMode.Value || (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl)))
                return;
            this.NewRowCt();
            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
            this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"];
        }

        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            if (!this.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.StartEditMode);
                    if (Keyboard.FocusedElement.GetType().Name.Equals("TextBoxAutoComplete") && !(Keyboard.FocusedElement as TextBoxAutoComplete).ParentControl.CheckLostFocus())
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
                case Key.F5:
                    if (this.GrdCt.ActiveRecord != null && this.GrdCt.ActiveRecord.RecordType == RecordType.DataRecord)
                    {
                        CellValuePresenter cellValuePresenter = CellValuePresenter.FromCell((this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"]);
                        if (cellValuePresenter != null && cellValuePresenter.Editor is ControlHostEditor editor)
                        {
                            AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(editor);
                            if (string.IsNullOrEmpty(autoCompleteControl.Text.Trim()))
                            {
                                int num1 = (int)ExMessageBox.Show(1340, StartupBase.SasObj, "Chưa nhập mã vật tư!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            }
                            else if (autoCompleteControl != null)
                            {
                                if (autoCompleteControl.CheckLostFocus())
                                {
                                    DataTable giaPn = StartUp.GetGiaPN(this.txtNgay_ct.Value == null ? "" : string.Format("{0:yyyyMMdd}", (object)this.txtNgay_ct.dValue), (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"].Value.ToString(), this.txtMa_kho_x.Text);
                                    if (giaPn.Rows.Count > 0)
                                    {
                                        FrmINCTPXE_PN frmInctpxePn = new FrmINCTPXE_PN(giaPn, this.GrdCt.ActiveRecord, this.Voucher_Ma_nt0);
                                        frmInctpxePn.ShowDialog();
                                        if (frmInctpxePn.isOk)
                                        {
                                            if ((this.GrdCt.ActiveRecord as DataRecord).Cells["gia_ton"].Value.ToString().Equals("1") || (this.GrdCt.ActiveRecord as DataRecord).Cells["gia_ton"].Value.ToString().Equals("4"))
                                            {
                                                this.ChkSuaGia.IsChecked = new bool?(true);
                                                this.IsCheckedSua_gia.Value = true;
                                            }
                                            this.UpdateTotal();
                                            this.UpdateTonKho();
                                        }
                                    }
                                    else
                                    {
                                        int num2 = (int)ExMessageBox.Show(1345, StartupBase.SasObj, "Không có phiếu nhập cho vật tư này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    }
                                }
                                else
                                {
                                    int num3 = (int)ExMessageBox.Show(1350, StartupBase.SasObj, "Không có phiếu nhập cho vật tư này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                }
                            }
                        }
                        break;
                    }
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(1355, StartupBase.SasObj, "Có xoá dòng ghi hiện thời không?", "Thông báo", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No || !(this.GrdCt.ActiveRecord is DataRecord activeRecord))
                        break;
                    Cell activeCell = this.GrdCt.ActiveCell;
                    int num4 = activeRecord.Index;
                    if (activeRecord.Index == 0)
                    {
                        if (this.GrdCt.Records.Count == 1)
                            this.GrdCt_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                    }
                    else if (activeRecord.Index == this.GrdCt.Records.Count - 1)
                        num4 = activeRecord.Index - 1;
                    int num5 = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                    if (num5 >= 0)
                    {
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[activeRecord.Index].Row);
                        StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                        if (this.GrdCt.Records.Count > 0)
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[num4 > this.GrdCt.Records.Count - 1 ? this.GrdCt.Records.Count - 1 : num4];
                        this.UpdateTotal();
                    }
                    break;
            }
        }

        public override string GetLanguageString(string code, string language)
        {
            return StartUp.GetLanguageString(code, language);
        }

        private void FormMain_EditModeEnded(object sender, string menuItemName, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
            this.Voucher_Ma_nt0.Value = this.txtma_nt.Text.Trim() == StartUpTrans.M_ma_nt0;
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            if (menuItemName.Equals("btnSave"))
                return;
            this.UpdateTonKho();
        }

        private void txtTy_gia_GotFocus(object sender, RoutedEventArgs e)
        {
            if (!this.Voucher_Ma_nt0.Value)
                return;
            KeyboardNavigation.SetTabNavigation((DependencyObject)this.GrNT, KeyboardNavigationMode.Continue);
            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Return);
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this.IsInEditMode.Value && !e.NewFocus.GetType().Equals(typeof(SasVoucherLib.ToolBarButton)) && !string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()) && (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()) || this.IsNd51 && this.txtMa_qs.IsDataChanged))
               {
                   if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim()) || !StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString().Trim().Equals(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"].ToString().Trim()) || this.IsNd51)
                   {
                       this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                       StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"] = (object)this.txtSo_ct.Text;
                       StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"] = (object)this.txtMa_qs.Text;
                   }
                   else
                       this.txtSo_ct.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim();
               }
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["so_seri"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_seri"] = (object)this.txtMa_qs.RowResult["so_seri"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["so_ct1"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct1"] = (object)this.txtMa_qs.RowResult["so_ct1"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["so_ct2"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct2"] = (object)this.txtMa_qs.RowResult["so_ct2"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["transform"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["transform"] = (object)this.txtMa_qs.RowResult["transform"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["so_lien_hd"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_lien_hd"] = this.txtMa_qs.RowResult["so_lien_hd"];
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien1"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien1"] = (object)this.txtMa_qs.RowResult["ten_lien1"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien2"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien2"] = (object)this.txtMa_qs.RowResult["ten_lien2"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien3"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien3"] = (object)this.txtMa_qs.RowResult["ten_lien3"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien4"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien4"] = (object)this.txtMa_qs.RowResult["ten_lien4"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien5"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien5"] = (object)this.txtMa_qs.RowResult["ten_lien5"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien6"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien6"] = (object)this.txtMa_qs.RowResult["ten_lien6"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien7"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien7"] = (object)this.txtMa_qs.RowResult["ten_lien7"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien8"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien8"] = (object)this.txtMa_qs.RowResult["ten_lien8"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_lien9"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_lien9"] = (object)this.txtMa_qs.RowResult["ten_lien9"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["ten_dn_in"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_dn_in"] = (object)this.txtMa_qs.RowResult["ten_dn_in"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["mst_dn_in"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["mst_dn_in"] = (object)this.txtMa_qs.RowResult["mst_dn_in"].ToString();
               if (!string.IsNullOrEmpty(this.txtMa_qs.RowResult["mau_hd"].ToString()))
                   StartUpTrans.DsTrans.Tables[0].DefaultView[0]["mau_hd"] = (object)this.txtMa_qs.RowResult["mau_hd"].ToString();
               if (string.IsNullOrEmpty(this.txtMa_qs.RowResult["ma_file"].ToString()))
                   return;
               StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_file"] = (object)this.txtMa_qs.RowResult["ma_file"].ToString();
           }));
        }

        private void txtghi_chu_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!this.IsInEditMode.Value)
                return;
            if (Keyboard.IsKeyDown(Key.Return) && (Keyboard.IsKeyDown(Key.LeftAlt) || Keyboard.IsKeyDown(Key.RightAlt)))
            {
                TextBox textBox = sender as TextBox;
                textBox.SelectedText = Environment.NewLine;
                ++textBox.SelectionStart;
                textBox.SelectionLength = 0;
                e.Handled = true;
            }
            else
            {
                if (!Keyboard.IsKeyDown(Key.Return))
                    return;
                (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
                e.Handled = true;
            }
        }

        private void txtHan_tt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!Keyboard.IsKeyDown(Key.Return))
                return;
            (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
            e.Handled = true;
        }

        private void txtNgay_ct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct.Value == DBNull.Value)
                this.txtNgay_ct.Value = (object)DateTime.Now;
            if (this.txtNgay_ct.IsFocusWithin || FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy || (!StartUpTrans.M_ngay_lct.Equals("0") && !(this.txtngay_lct.dValue == new DateTime()) || !(this.txtNgay_ct.dValue != new DateTime())))
                return;
            this.txtngay_lct.Value = (object)this.txtNgay_ct.dValue.Date;
        }

        private void txtngay_lct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtngay_lct.IsFocusWithin || (FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy || this.txtNgay_ct.dValue.Date.Equals(this.txtngay_lct.dValue.Date)))
                return;
            int num = (int)ExMessageBox.Show(1360, StartupBase.SasObj, "Ngày lập chứng từ khác với ngày hạch toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
        }

        private void BtnChonPn_Click(object sender, RoutedEventArgs e)
        {
            if (!this.IsInEditMode.Value || !this.BtnChonPn.IsFocused)
                return;
            string str = this.txtNgay_ct.Value == null ? "" : string.Format("{0:yyyyMMdd}", (object)this.txtNgay_ct.dValue);
            FrmINCTPXE_LocPN frmInctpxeLocPn = new FrmINCTPXE_LocPN();
            frmInctpxeLocPn.so_ct = this.so_ct_loc_pn;
            frmInctpxeLocPn.ShowDialog();
            if (frmInctpxeLocPn.isOk)
            {
                if (!string.IsNullOrEmpty(frmInctpxeLocPn.so_ct))
                    this.so_ct_loc_pn = frmInctpxeLocPn.so_ct;
                if (frmInctpxeLocPn.tbPH != null && frmInctpxeLocPn.tbPH.Rows.Count > 0)
                {
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"] = frmInctpxeLocPn.tbPH.Rows[0]["ma_nt"];
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tg"] = frmInctpxeLocPn.tbPH.Rows[0]["loai_tg"];
                    this.txtma_nt.SearchInit();
                    this.txtma_nt_PreviewLostFocus((object)null, (KeyboardFocusChangedEventArgs)null);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_giaf"] = frmInctpxeLocPn.tbPH.Rows[0]["ty_giaf"];
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"] = frmInctpxeLocPn.tbPH.Rows[0]["ty_gia"];
                }
                if (frmInctpxeLocPn.tbCT != null && frmInctpxeLocPn.tbCT.Rows.Count > 0)
                {
                    int count = StartUpTrans.DsTrans.Tables[1].DefaultView.Count;
                    for (int index = 0; index < count; ++index)
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[0].Row);
                    StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                    for (int index = 0; index < frmInctpxeLocPn.tbCT.Rows.Count; ++index)
                    {
                        DataRow row = StartUpTrans.DsTrans.Tables[1].NewRow();
                        row["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                        row["stt_rec0"] = (object)string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)index);
                        row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                        DataRow dataRow = row;
                        DateTime dateTime;
                        DateTime date;
                        if (this.txtNgay_ct.Value != null)
                        {
                            dateTime = this.txtNgay_ct.dValue;
                            date = dateTime.Date;
                        }
                        else
                        {
                            dateTime = DateTime.Now;
                            date = dateTime.Date;
                        }
                        dataRow["ngay_ct"] = (object)date;
                        row["ma_vt"] = frmInctpxeLocPn.tbCT.Rows[index]["ma_vt"];
                        row["tk_vt"] = frmInctpxeLocPn.tbCT.Rows[index]["tk_vt0"];
                        row["ma_nx_i"] = frmInctpxeLocPn.tbCT.Rows[index]["tk_vt0"];
                        if (this.txtMa_kho_x.RowResult == null && !string.IsNullOrEmpty(this.txtMa_kho_x.Text.Trim()))
                            this.txtMa_kho_x.SearchInit();
                        if (this.txtMa_kho_x.RowResult != null && (this.txtMa_kho_x.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(this.txtMa_kho_x.RowResult["tk_dl"].ToString().Trim())))
                            row["tk_vt"] = this.txtMa_kho_x.RowResult["tk_dl"];
                        if (this.txtMa_kho_n.RowResult == null && !string.IsNullOrEmpty(this.txtMa_kho_n.Text.Trim()))
                            this.txtMa_kho_n.SearchInit();
                        if (this.txtMa_kho_n.RowResult != null && (this.txtMa_kho_n.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(this.txtMa_kho_n.RowResult["tk_dl"].ToString().Trim())))
                            row["ma_nx_i"] = this.txtMa_kho_n.RowResult["tk_dl"];
                        row["ten_vt"] = frmInctpxeLocPn.tbCT.Rows[index]["ten_vt"];
                        row["ten_vt2"] = frmInctpxeLocPn.tbCT.Rows[index]["ten_vt2"];
                        row["dvt"] = frmInctpxeLocPn.tbCT.Rows[index]["dvt"];
                        row["vt_ton_kho"] = frmInctpxeLocPn.tbCT.Rows[index]["vt_ton_kho"];
                        row["gia_ton"] = frmInctpxeLocPn.tbCT.Rows[index]["gia_ton"];
                        row["so_luong"] = frmInctpxeLocPn.tbCT.Rows[index]["so_luong"];
                        row["gia_nt"] = frmInctpxeLocPn.tbCT.Rows[index]["gia_nt"];
                        row["tien_nt"] = frmInctpxeLocPn.tbCT.Rows[index]["tien_nt"];
                        row["gia"] = frmInctpxeLocPn.tbCT.Rows[index]["gia"];
                        row["tien"] = frmInctpxeLocPn.tbCT.Rows[index]["tien"];
                        row["ma_vv_i"] = frmInctpxeLocPn.tbCT.Rows[index]["ma_vv_i"];
                        row["stt_rec_pn"] = frmInctpxeLocPn.tbCT.Rows[index]["stt_rec"];
                        row["stt_rec0pn"] = frmInctpxeLocPn.tbCT.Rows[index]["stt_rec0"];

                        row["dvt1"] = frmInctpxeLocPn.tbCT.Rows[index]["dvt1"];
                        row["he_so1"] = frmInctpxeLocPn.tbCT.Rows[index]["he_so1"];
                        row["so_luong1"] = frmInctpxeLocPn.tbCT.Rows[index]["so_luong1"];

                        StartUpTrans.DsTrans.Tables[1].Rows.Add(row);
                    }
                }
                this.UpdateTotal();
                this.UpdateTonKho();
            }
        }

        private void TabInfo_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (this.TabInfo.SelectedIndex != 1)
                return;
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtso_lenhdd.Focus()));
        }

        private void txtphuong_tien_lenhdd_LostFocus(object sender, RoutedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
        }

        private void GrdCt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!this.IsInEditMode.Value)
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

    }
}
