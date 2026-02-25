using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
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
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Reflection;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Threading;

namespace SOCTHDL
{
    /// <summary>
    /// Interaction logic for FrmSOCTHDL.xaml
    /// </summary>
    public partial class FrmSOCTHDL : FormTrans
    {
        public static int iRow = 0;
        private int iRow_old = 0;
        public int so_ct_pt_length = 12;
        private FrmCopy _formcopy = (FrmCopy)null;
        private bool txtDiaChiFocusable = true;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        private CodeValueBindingObject IsInEditMode;
        private CodeValueBindingObject IsCheckedSua_tien;
        private CodeValueBindingObject IsCheckedPx_gia_dd;
        private CodeValueBindingObject Ty_Gia_ValueChange;
        private CodeValueBindingObject IsCheckedCo_km;
        private CodeValueBindingObject M_Ngay_lct;
        public static string hinhthuc_tt;
        public DataSet DsVitual;
        private DataSet dsCheckData;
        public FrmSOCTHDL()
        {
            InitializeComponent();
            this.LanguageProvider.Language = StartUpTrans.M_LAN;
            this.BindingSasObj = StartupBase.SasObj;
            this.C_QS = this.txtMa_qs;
            this.C_NgayHT = this.txtNgay_ct;
            this.C_So_ct = this.txtSo_ct;
            this.C_Ma_nt = this.txtMa_nt;
        }

        private void FrmSOCTHDL_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 1)
                    FrmSOCTHDL.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                this.IsInEditMode = (CodeValueBindingObject)this.FormMain.FindResource("IsInEditMode");
                this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.FormMain.FindResource("Voucher_Ma_nt0");
                this.Voucher_Lan0 = (CodeValueBindingObject)this.FormMain.FindResource("Voucher_Lan0");
                this.IsCheckedSua_tien = (CodeValueBindingObject)this.FormMain.FindResource("IsCheckedSua_tien");
                this.IsCheckedCo_km = (CodeValueBindingObject)this.FormMain.FindResource("IsCheckedCo_km");
                this.IsCheckedPx_gia_dd = (CodeValueBindingObject)this.FormMain.FindResource("IsCheckedPx_gia_dd");
                this.Ty_Gia_ValueChange = (CodeValueBindingObject)this.FormMain.FindResource("Ty_Gia_ValueChange");
                this.M_Ngay_lct = (CodeValueBindingObject)this.FormMain.FindResource("M_Ngay_lct");
                this.M_Ngay_lct.Value = StartUpTrans.M_ngay_lct.Equals("1");

                this.SetBinding(FormTrans.IsEditModeProperty, (BindingBase)new Binding("Value")
                {
                    Source = (object)this.IsInEditMode,
                    Mode = BindingMode.TwoWay
                });
                this.GrdCt.Lan = StartUpTrans.M_LAN;
                this.M_LAN = StartUpTrans.M_LAN;
                FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, (BasicGridView)this.GrdCt, StartUpTrans.Ma_ct, 1);
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
                    this.LoadData();
                    this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                    this.IsCheckedSua_tien.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"].ToString() == "1";
                    this.IsCheckedPx_gia_dd.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["px_gia_dd"].ToString() == "1";
                    this.IsCheckedCo_km.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["co_km"].ToString() == "1";
                    this.Ty_Gia_ValueChange.Value = false;
                    this.Voucher_Lan0.Value = this.M_LAN.Trim().Equals("V");
                    this.so_ct_pt_length = StartupBase.SasObj.GetDatabaseFieldLength("so_ct");
                }
                this.SetFocusToolbar();
                SasVoucherLib.ToolBarButton bncopy = this.Toolbar.FindName("btnCopy") as SasVoucherLib.ToolBarButton;
                if(bncopy !=null)
                {
                    bncopy.Visibility = Visibility.Collapsed;
                }
                if (StartupBase.SasObj.GetOption("M_TON_KHO13").ToString() != "1" && this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ton13")))
                    this.GrdCt.FieldLayouts[0].Fields["ton13"].Visibility = Visibility.Collapsed;

                this.PreviewKeyDown += new KeyEventHandler(this.SOCTHDL_PreviewKeyDown);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void IsVisibilityFieldsXamDataGrid(string ma_nt)
        {
            if (FormTrans.currActionTask != ActionTask.Add)
            {
                this.UpdateTonKho();
                this.UpdateKM();
            }
            this.IsVisibilityFieldsXamDataGridByMa_NT(ma_nt);
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
            this.IsVisibilityFieldsXamDataGridByPx_gia_dd();
        }
        private void LoadData()
        {
            this.GrdLayout00.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
            this.GrdCt.DataSource = (IEnumerable)StartUpTrans.DsTrans.Tables[1].DefaultView;
            this.UpdateKM();
        }
        private void V_Moi()
        {
            try
            {
                this.txtPartNo.Text = string.Empty;
                this.tblmavtkq.Text = string.Empty;
                FormTrans.currActionTask = ActionTask.Add;
                string stt_rec = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                if (string.IsNullOrEmpty(stt_rec))
                    return;
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                row1["stt_rec"] = stt_rec;
                row1["ma_ct"] = StartUpTrans.Ma_ct;
                row1["row_id"] = 0;

                DateTime dateTime = DateTime.Now;
                row1["ngay_ct"] = dateTime.Date;
                row1["ngay_lct"] = dateTime.Date;
                row1["ma_qs"] = StartUp.M_MA_QS_BL.ToString().Trim();
                row1["ma_kh"] = StartUp.M_MA_KH_BL.ToString().Trim();
                row1["ma_nx"] = StartUp.M_MA_NX_BL.ToString().Trim();
                row1["ma_bp"] = StartUp.M_MA_BP_BL.ToString().Trim();
                DataRow dataRowBP = this.GetRowTable("dmbp", string.Format("ma_bp = '{0}'", StartUp.M_MA_BP_BL.ToString().Trim()), "ma_bp");
                if(dataRowBP != null)
                {
                    row1["ten_bp"] = dataRowBP["ten_bp"].ToString().Trim();
                    row1["ten_bp2"] = dataRowBP["ten_bp2"].ToString().Trim();
                }
                else
                {
                    row1["ten_bp"] = "";
                    row1["ten_bp2"] = "";
                }
                
                row1["ma_gd"] = "1";
                row1["tk_thue_no"] = StartUp.M_MA_NX_BL;
                row1["loai_tk_co"] = 1;
                row1["ma_nt"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["ma_nt"];
                row1["ma_thue"] = "00";
                row1["ty_giaf"] = !row1["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? StartUp.GetRates(row1["ma_nt"].ToString().Trim(), Convert.ToDateTime(row1["ngay_ct"]).Date) : 1;
                row1["status"] = StartUpTrans.DmctInfo["ma_post"];
                row1["sua_tien"] = 0;
                row1["px_gia_dd"] = 0;
                row1["sua_tkthue"] = 0;
                row1["sua_thue"] = 0;
                row1["tinh_ck"] = 0;
                row1["t_tien"] = 0;
                row1["t_tien_nt"] = 0;
                row1["t_tien2"] = 0;
                row1["t_tien_nt2"] = 0;
                row1["t_tien_sau_ck"] = 0;
                row1["t_tien_sau_ck_nt"] = 0;
                row1["t_thue"] = 0;
                row1["t_thue_nt"] = 0;
                row1["t_ck"] = 0;
                row1["t_ck_nt"] = 0;
                row1["t_tra"] = 0;
                row1["t_tra_nt"] = 0;
                row1["t_thua"] = 0;
                row1["t_thua_nt"] = 0;
                row1["han_tt"] = 0;
                row1["sl_in"] = 0;
                DataRow row2 = StartUpTrans.DsTrans.Tables[1].NewRow();
                row2["stt_rec"] = stt_rec;
                row2["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), 1);
                row2["ma_ct"] = StartUpTrans.Ma_ct;
                row2["ngay_ct"] = row1["ngay_ct"];
                row2["ma_kho_i"] = StartUp.M_MA_KHO_BL;
                row2["so_luong"] = 0;
                row2["gia_nt"] = 0;
                row2["tien_nt"] = 0;
                row2["gia"] = 0;
                row2["tien"] = 0;
                row2["tl_ck"] = 0;
                row2["ck"] = 0;
                row2["ck_nt"] = 0;
                row2["gia_nt2"] = 0;
                row2["tien_nt2"] = 0;
                row2["gia2"] = 0;
                row2["tien2"] = 0;
                row2["km_ck"] = 0;
                StartUpTrans.DsTrans.Tables[0].Rows.Add(row1);
                StartUpTrans.DsTrans.Tables[1].Rows.Add(row2);
                this.iRow_old = FrmSOCTHDL.iRow;
                FrmSOCTHDL.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;

                StartUp.DataFilter(stt_rec);
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["ma_nt"].ToString());
                this.DsVitual = (DataSet)null;
                this.IsInEditMode.Value = true;

                this.txtMa_thue.SearchInit();
                this.txtMa_thueNew();

                this.txtMa_qs.SearchInit();
                this.txtMa_qsNew();

                this.txtMa_kh.SearchInit();
                this.txtMa_khNew();
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
               {
                   this.txtPartNo.Focusable = true;
                   this.txtPartNo.Focus();
               }));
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
                int num = (int)ExMessageBox.Show(445, StartupBase.SasObj, "Không có dữ liệu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 1 || StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim() != "" && ExMessageBox.Show(150, StartupBase.SasObj, "Đã tạo phiếu thu tự động cho hóa đơn. Có sửa không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                    return;
                FormTrans.currActionTask = ActionTask.Edit;
                this.DsVitual = new DataSet();
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[0].DefaultView.ToTable());
                this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[1].DefaultView.ToTable());
                this.IsInEditMode.Value = true;
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
               {
                   this.txtPartNo.Focusable = true;
                   this.txtPartNo.Focus();
                   this.txtThue_suat_ValueChanged((object)null, (RoutedPropertyChangedEventArgs<object>)null);
               }));
                this.txtMa_kh.SearchInit();
                this.txtMa_kh_PreviewLostFocus((object)null, (KeyboardFocusChangedEventArgs)null);
                this.txtPartNo.Text = string.Empty;
                this.tblmavtkq.Text = string.Empty;
                this.tblsothekq.Text = string.Empty;

            }
        }
        private void V_Xoa()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            if (!string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim()) && ExMessageBox.Show(391, StartupBase.SasObj, "Hóa đơn đã được thanh toán, có muốn xóa phiếu thanh toán hay không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
                StartUp.DeletePT(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim(), StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"].ToString().Trim());
            this.Xoa();
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            this.txtPartNo.Text = string.Empty;
            this.tblmavtkq.Text = string.Empty;
            this.tblsothekq.Text = string.Empty;
        }
        private void V_Huy()
        {
            this.IsInEditMode.Value = false;
            if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
            {
                switch (FormTrans.currActionTask)
                {
                    case ActionTask.Add:
                    case ActionTask.Copy:
                        this.Xoa();
                        FrmSOCTHDL.iRow = this.iRow_old;
                        StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
                        break;
                    case ActionTask.Edit:
                        if (this.DsVitual != null)
                        {
                            string stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString());
                            if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                            {
                                foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + stt_rec + "'"))
                                    StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                            }
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow].ItemArray = this.DsVitual.Tables[0].Rows[0].ItemArray;
                            StartUpTrans.DsTrans.Tables[1].Merge(this.DsVitual.Tables[1]);
                            StartUp.DataFilter(stt_rec);
                            break;
                        }
                        break;
                }
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            }
            this.TabInfo.SelectedIndex = 0;
            FormTrans.currActionTask = ActionTask.None;
            this.txtPartNo.Text = string.Empty;
            this.tblmavtkq.Text = string.Empty;
            this.tblsothekq.Text = string.Empty;
        }
        private void Xoa()
        {
            if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 1)
                return;
            if (FormTrans.currActionTask == ActionTask.None || FormTrans.currActionTask == ActionTask.View)
                FormTrans.currActionTask = ActionTask.Delete;
            try
            {
                string _stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                StartUpTrans.UpdateTkSd13(1, 0);
                StartUp.DeleteVoucher(_stt_rec, this.txtMa_qs.Text, FormTrans.currActionTask, this.IsNd51);
                StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString());
                StartUpTrans.DsTrans.Tables[0].Rows.RemoveAt(FrmSOCTHDL.iRow);
                if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                {
                    foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + _stt_rec + "'"))
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                }
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    this.txtNgay_ct.Text = "";
                    FrmSOCTHDL.iRow = FrmSOCTHDL.iRow > StartUpTrans.DsTrans.Tables[0].Rows.Count - 1 ? FrmSOCTHDL.iRow - 1 : FrmSOCTHDL.iRow;
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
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
                            int num1 = (int)ExMessageBox.Show(460, FormTrans.SasO, "Ngày bắt đầu sử dụng quyển sổ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            break;
                        case 2:
                            int num2 = (int)ExMessageBox.Show(465, FormTrans.SasO, "Quyền sử dụng quyển sổ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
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
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"] = 3;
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
                            int num3 = (int)ExMessageBox.Show(470, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            return;
                        }
                        new Thread((ThreadStart)(() => this.Post(0))).Start();
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private void V_Nhan()
        {
            try
            {
                if (!this.IsSequenceSave)
                {
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                    if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                    {
                        TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                        if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                            return;
                    }
                }
                this.Sum_all();
                this.UpdateKM();
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_gd"] = (object)"1";
                if (this.CheckValid())
                {
                    if (!this.IsSequenceSave)
                    {
                        if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_dvcs"].ToString()))
                            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_dvcs"] = StartupBase.SasObj.GetOption("M_MA_DVCS").ToString();
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_act"] = StartUpTrans.tbStatus.Select("ma_post =" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"].ToString().Trim())[0]["ten_act"];
                    }
                    DateTime dateTime = (DateTime)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                    object obj = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["px_gia_dd"];
                    string str1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                    string strPHOngba = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ong_ba"].ToString();
                    if (dateTime >= StartUp.ngay_gia_px && obj.ToString() != "1")
                    {
                        SqlCommand sqlcmd = new SqlCommand("Ingia_px");
                        sqlcmd.CommandType = CommandType.StoredProcedure;
                        sqlcmd.Parameters.Add("@Ngay_ct", SqlDbType.SmallDateTime).Value = dateTime;
                        sqlcmd.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = "";
                        sqlcmd.Parameters.Add("@Ma_vt", SqlDbType.VarChar).Value = "";
                        sqlcmd.Parameters.Add("@So_luong", SqlDbType.Decimal).Value = 0;
                        for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                        {
                            string str2 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_ton"].ToString().Trim();
                            if (str2.Equals("1") || str2.Equals("4"))
                            {
                                string str3 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString();
                                string str4 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString();
                                Decimal num = (Decimal)StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_luong"];
                                sqlcmd.Parameters["@Ma_kho"].Value = (object)str3;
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
                    if (StartupBase.M_MA_NT0 == str1)
                    {
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            dataRowView["gia"] = dataRowView["gia_nt"];
                            dataRowView["tien"] = dataRowView["tien_nt"];
                            dataRowView["gia2"] = dataRowView["gia_nt2"];
                            dataRowView["tien2"] = dataRowView["tien_nt2"];
                            dataRowView["ck"] = dataRowView["ck_nt"];
                        }
                        DataRowView dataRowView1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
                        dataRowView1["t_tien2"] = dataRowView1["t_tien_nt2"];
                        dataRowView1["t_ck"] = dataRowView1["t_ck_nt"];
                        dataRowView1["t_tien_sau_ck"] = dataRowView1["t_tien_sau_ck_nt"];
                        dataRowView1["t_thue"] = dataRowView1["t_thue_nt"];
                        dataRowView1["t_tt"] = dataRowView1["t_tt_nt"];
                    }
                    DataTable LocalTable1 = StartUpTrans.DsTrans.Tables[1].Clone();
                    if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                    {
                        if (!this.IsSequenceSave)
                            this.PhanBoThueInCT_CBTien();
                        LocalTable1 = StartUpTrans.DsTrans.Tables[1].DefaultView.ToTable().Copy();
                    }
                    DataTable LocalTable2 = StartUpTrans.DsTrans.Tables[0].Clone();
                    LocalTable2.Rows.Add(StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row.ItemArray);
                    if (!this.IsSequenceSave)
                        LocalTable2.Rows[0]["status"] = (object)0;
                    if (LocalTable2.Rows[0]["ten_kh_thue"].ToString().Trim() != "")
                        LocalTable2.Rows[0]["ten_kh"] = LocalTable2.Rows[0]["ten_kh_thue"];
                    DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable2, "stt_rec;row_id");
                    for (int index = 0; index < LocalTable1.Rows.Count; ++index)
                    {
                        if (LocalTable1.Rows[index]["dvt1"].ToString().Trim() == LocalTable1.Rows[index]["dvt"].ToString().Trim())
                        {
                            LocalTable1.Rows[index]["he_so1"] = 0;
                            LocalTable1.Rows[index]["so_luong1"] = 0;
                        }
                        if ((Decimal)LocalTable1.Rows[index]["he_so1"] != new Decimal(0))
                        {
                            LocalTable1.Rows[index]["so_luong1"] = (Decimal)(Convert.ToDecimal(LocalTable1.Rows[index]["so_luong"]) * Convert.ToDecimal(LocalTable1.Rows[index]["he_so1"]));
                        }
                    }    
                        
                    if (!DataProvider.UpdateCtTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable1, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
                    {
                        int num1 = (int)ExMessageBox.Show(475, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                    else
                    {
                        bool flag1 = false;
                        if (!this.IsSequenceSave)
                        {
                            if (!flag1)
                            {
                                this.dsCheckData = StartUp.CheckData(FormTrans.currActionTask == ActionTask.Edit ? 0 : 1);
                                this.dsCheckData.Tables[0].AcceptChanges();
                                if (this.dsCheckData.Tables.Count > 0)
                                {
                                    string str2 = "";
                                    foreach (DataRowView dataRowView in this.dsCheckData.Tables[0].DefaultView)
                                    {
                                        if (!flag1)
                                        {
                                            switch (dataRowView[0].ToString())
                                            {
                                                case "PH01":
                                                    if (StartUpTrans.M_trung_so.Equals("1"))
                                                    {
                                                        if (ExMessageBox.Show(480, StartupBase.SasObj, "Có chứng từ trùng số. Số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]. Có lưu chứng từ này không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                                                        {
                                                            this.txtSo_ct.SelectAll();
                                                            this.txtSo_ct.Focus();
                                                            flag1 = true;
                                                            break;
                                                        }
                                                        break;
                                                    }
                                                    if (StartUpTrans.M_trung_so.Equals("2"))
                                                    {
                                                        int num21 = (int)ExMessageBox.Show(485, StartupBase.SasObj, "Số chứng từ đã tồn tại!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                        this.txtSo_ct.SelectAll();
                                                        this.txtSo_ct.Focus();
                                                        flag1 = true;
                                                        break;
                                                    }
                                                    break;
                                                case "PH02":
                                                    if (FormTrans.currActionTask != ActionTask.Edit && this.dsCheckData.Tables.Count > 1)
                                                    {
                                                        int int32 = Convert.ToInt32(this.dsCheckData.Tables[1].Rows[0][0]);
                                                        this.dsCheckData.Tables[2].Rows[0][0].ToString().Trim();
                                                        Convert.ToInt32(this.dsCheckData.Tables[3].Rows[0][0]);
                                                        switch (int32)
                                                        {
                                                            case 1:
                                                                int num22 = (int)ExMessageBox.Show(490, FormTrans.SasO, "Ngày bắt đầu sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtNgay_ct.Focus();
                                                                flag1 = true;
                                                                break;
                                                            case 2:
                                                                int num3 = (int)ExMessageBox.Show(495, FormTrans.SasO, "Quyền sử dụng ký hiệu hóa đơn không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtMa_qs.IsFocus = true;
                                                                flag1 = true;
                                                                break;
                                                            case 3:
                                                                string lower = this.dsCheckData.Tables[4].Rows[0]["ten_tthd"].ToString().Trim().ToLower();
                                                                int num4 = (int)ExMessageBox.Show(500, FormTrans.SasO, "Số hóa đơn của ký hiệu [" + this.txtMa_qs.Text.Trim() + "] đã [" + lower + "]!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                                this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                                                                flag1 = true;
                                                                break;
                                                        }
                                                        break;
                                                    }
                                                    break;
                                                case "PH03":
                                                    int num5 = (int)ExMessageBox.Show(505, StartupBase.SasObj, "Số hóa đơn không liên tục!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                                                    break;
                                                case "PH04":
                                                    int num6 = (int)ExMessageBox.Show(510, StartupBase.SasObj, "Mã nx là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.txtTk_thue_no.IsFocus = true;
                                                    break;
                                                case "PH05":
                                                    int num7 = (int)ExMessageBox.Show(621, StartupBase.SasObj, "Tài khoản thuế đối ứng là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.txtTk_thue_co.IsFocus = true;
                                                    break;
                                                case "PH06":
                                                    int num8 = (int)ExMessageBox.Show(622, StartupBase.SasObj, "Tài khoản thuế là tk tổng hợp!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    break;
                                                case "CT01":
                                                    int int16_1 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num9 = (int)ExMessageBox.Show(515, StartupBase.SasObj, "Tk dt là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_1] as DataRecord).Cells["tk_dt"];
                                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                                    break;
                                                case "CT02":
                                                    int int16_2 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num10 = (int)ExMessageBox.Show(520, StartupBase.SasObj, "Tk kho là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_2] as DataRecord).Cells["tk_vt"];
                                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                                    return;
                                                case "CT03":
                                                    StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ton13"] = InFuncLib.GetTon13(StartupBase.SasObj, StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_kho_i"].ToString(), StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString(), StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vv_i"].ToString());
                                                    if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["vt_ton_kho"], 0) == 1 && !str2.Contains(StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString().Trim()))
                                                    {
                                                        str2 = str2 + StartUpTrans.DsTrans.Tables[1].DefaultView[(int)Convert.ToInt16(dataRowView[1])]["ma_vt"].ToString().Trim() + ", ";
                                                        break;
                                                    }
                                                    break;
                                                case "CT04":
                                                    int int16_3 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num11 = (int)ExMessageBox.Show(535, StartupBase.SasObj, "Tk gv là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_3] as DataRecord).Cells["tk_gv"];
                                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                                    break;
                                                case "CT05":
                                                    //if (StartUp.M_AR_CK == 1)
                                                    //{
                                                    int int16_4 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num2 = (int)ExMessageBox.Show(540, StartupBase.SasObj, "Tk c.khấu là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_4] as DataRecord).Cells["tk_ck"];
                                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                                    break;
                                                //}
                                                //break;
                                                case "CT06":
                                                    int int16_5 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num12 = (int)ExMessageBox.Show(545, StartupBase.SasObj, "Tk cp km là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag1 = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_5] as DataRecord).Cells["tk_km_i"];
                                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                                    break;
                                            }
                                            this.dsCheckData.Tables[0].Rows.Remove(dataRowView.Row);
                                        }
                                        else
                                            break;
                                    }
                                    if (!string.IsNullOrEmpty(str2))
                                    {
                                        if (StartUp.M_CHK_TON_VT.Equals("2"))
                                        {
                                            int num2 = (int)ExMessageBox.Show(525, StartupBase.SasObj, "Có vật tư [" + str2.Substring(0, str2.Length - 2) + "] xuất âm hoặc tồn kho nhỏ hơn tồn tối thiếu, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                            flag1 = true;
                                        }
                                        else if (StartUp.M_CHK_TON_VT.Equals("1"))
                                        {
                                            int num13 = (int)ExMessageBox.Show(530, StartupBase.SasObj, "Có vật tư [" + str2.Substring(0, str2.Length - 2) + "] xuất âm hoặc tồn kho nhỏ hơn tồn tối thiếu!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                        }
                                    }
                                }
                            }
                            if (!flag1 && this.IsNd51)
                            {
                                if (this.txtMa_qs.RowResult == null)
                                    this.txtMa_qs.SearchInit();
                                this.UpdateNewSoCt(FormTrans.SasO, this.txtMa_qs.Text);
                                if (FormTrans.currActionTask == ActionTask.Edit && this.txtMa_qs.RowResult != null)
                                    this.UpdateNewNgayCt(FormTrans.SasO, this.txtMa_qs.Text, this.GetCurrentSo_ct(this.txtMa_qs.RowResult["transform"].ToString(), this.txtSo_ct.Text.Trim()));
                            }
                        }
                        if (!flag1)
                        {
                            string format = "EXEC  {0} '" + this.txtMa_qs.Text.Trim() + "', '" + this.txtSo_ct.Text.Trim() + "'";
                            this.BindingSasObj.ExcuteNonQuery(new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 2 ? string.Format(format, "SetSoct") : string.Format(format, StartUpTrans.Process_Store[2])));
                            bool _createPT1 = false;
                            string newstt_recPt1 = "";
                            DataTable dt = new DataTable();
                            dt.Columns.Add("ma_ct", typeof(string));
                            dt.Columns.Add("stt_rec", typeof(string));
                            dt.Columns.Add("stt_recPT", typeof(string));
                            dt.Columns.Add("ma_qs", typeof(string));
                            dt.Columns.Add("so_ct", typeof(string));
                            dt.Columns.Add("ma_nt", typeof(string));
                            dt.Columns.Add("ty_gia", typeof(Decimal));
                            dt.Columns.Add("ty_giaf", typeof(Decimal));
                            dt.Columns.Add("nguoinop", typeof(string));
                            dt.Columns.Add("lydonop", typeof(string));
                            dt.Columns.Add("ma_gd", typeof(string));
                            if (SysFunc.CheckPermission(this.BindingSasObj, ActionTask.Add, this.BindingSasObj.ExcuteScalar(new SqlCommand("Select top 1 menu_id From command Where ma_ct like 'PT1'")).ToString().Trim()) && StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"].ToString().Equals("2"))
                            {
                                bool flag2 = false;
                                string str2 = this.BindingSasObj.GetOption("M_TK_TK_VT").ToString();
                                char[] chArray = new char[1] { ',' };
                                foreach (string str3 in str2.Split(chArray))
                                {
                                    if (!string.IsNullOrEmpty(str3.ToString().Trim()) && StartUp.M_MA_NX_BL.Trim().StartsWith(str3.ToString().Trim()))
                                        flag2 = true;
                                }
                                if (flag2 && StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim() == "")
                                {
                                    switch (this.BindingSasObj.GetOption("M_TAO_PT_TM").ToString())
                                    {
                                        case "1":
                                            if (ExMessageBox.Show(696, StartupBase.SasObj, "Có tạo phiếu thu tiền ngay cho hóa đơn bán lẻ?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) == MessageBoxResult.Yes)
                                            {
                                                _createPT1 = true;
                                                break;
                                            }
                                            break;
                                        case "2":
                                            _createPT1 = true;
                                            break;
                                    }
                                    if (_createPT1)
                                    {
                                        DataTable dataTable = (DataTable)null;
                                        if (!string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString()))
                                        {
                                            SqlCommand sqlcmd = new SqlCommand();
                                            sqlcmd.CommandText = string.Format("SELECT stt_rec,ma_ct,ma_gd,ma_qs,so_ct,ma_nt,ong_ba,dien_giai FROM {0} WHERE stt_rec LIKE '{1}'", StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"].ToString().Equals("PT1") ? "ph41" : "ph51", StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString());
                                            dataTable = this.BindingSasObj.ExcuteReader(sqlcmd).Tables[0];
                                        }
                                        int num2;
                                        if (this.txtT_tt.nValue > Convert.ToDecimal(this.BindingSasObj.GetSysvar("M_MUC_TIEN_PT1")))
                                        {
                                            num2 = 1;
                                        }
                                        else
                                        {
                                            SqlCommand sqlcmd = new SqlCommand();
                                            sqlcmd.CommandText = "SELECT COUNT(1) FROM dmtknh WHERE tk LIKE @tk";
                                            sqlcmd.Parameters.Add(new SqlParameter("@tk", SqlDbType.VarChar)).Value = StartUp.M_MA_NX_BL.Trim();
                                            num2 = (int)this.BindingSasObj.ExcuteScalar(sqlcmd);
                                        }
                                        DataRow row = dt.NewRow();
                                        dt.Rows.Add(row);
                                        if (StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim() == "")
                                        {
                                            FrmTaoPT frmTaoPt = new FrmTaoPT();
                                            frmTaoPt.tbInfoPT = dataTable;
                                            frmTaoPt.DataContext = (object)dt.DefaultView;
                                            //frmTaoPt.txtMa_qs_pt.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs_pt"].ToString();
                                            frmTaoPt.txtMa_qs_pt.Text = StartUp.M_MA_QS2_BL.ToString().Trim();
                                            string soctpt = this.GetNewSoctPT(StartUp.M_MA_QS2_BL.ToString().Trim());
                                            frmTaoPt.txtso_ct_pt.Text = soctpt.ToString().Trim().PadLeft(frmTaoPt.txtso_ct_pt.MaxLength);
                                            //frmTaoPt.txtnguoi_nop.Text = strPHOngba;
                                            frmTaoPt.txtnguoi_nop.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_bp"].ToString().Trim();
                                            //frmTaoPt.kind = num2 > 0 ? 2 : 1;
                                            frmTaoPt.kind = 1;
                                            frmTaoPt.Ma_nt_ht = this.txtMa_nt.Text;
                                            frmTaoPt.so_hd = this.txtSo_ct.Text.Trim();
                                            frmTaoPt.ngay_hd = this.txtNgay_ct.dValue.ToShortDateString();
                                            frmTaoPt.filterma_qs = this.txtMa_qs.Filter;
                                            frmTaoPt.ShowDialog();
                                            if (!frmTaoPt.isOk)
                                            {
                                                _createPT1 = false;
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs_pt"] = "";
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct_pt"] = "";
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"] = "";
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"] = "";
                                            }
                                            else
                                            {
                                                dt = dt.Copy();
                                                newstt_recPt1 = !frmTaoPt.txtKind.Text.Equals("1") ? DataProvider.NewTrans(StartupBase.SasObj, "BC1", StartUpTrans.Ws_Id) : DataProvider.NewTrans(StartupBase.SasObj, "PT1", StartUpTrans.Ws_Id);
                                                dt.Rows[0]["ma_ct"] = frmTaoPt.txtKind.Text.Equals("1") ? "PT1" : "BC1";
                                                dt.Rows[0]["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                                                dt.Rows[0]["stt_recPT"] = newstt_recPt1;
                                                dt.Rows[0]["ma_qs"] = frmTaoPt.txtMa_qs_pt.Text;
                                                dt.Rows[0]["so_ct"] = frmTaoPt.txtso_ct_pt.Text.PadLeft(frmTaoPt.txtso_ct_pt.MaxLength, ' ');
                                                dt.Rows[0]["ma_nt"] = frmTaoPt.txtMa_nt.Text;
                                                dt.Rows[0]["ty_gia"] = frmTaoPt.txtMa_nt.Text.Equals(StartupBase.M_MA_NT0) ? 1 : this.txtTy_gia.Rate;
                                                dt.Rows[0]["ty_giaf"] = frmTaoPt.txtMa_nt.Text.Equals(StartupBase.M_MA_NT0) ? 1 : this.txtTy_gia.RateF;
                                                dt.Rows[0]["nguoinop"] = frmTaoPt.txtnguoi_nop.Text;
                                                dt.Rows[0]["lydonop"] = frmTaoPt.txtlydo_nop.Text;
                                                dt.Rows[0]["ma_gd"] = frmTaoPt.txtMa_gd.Text;
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs_pt"] = frmTaoPt.txtMa_qs_pt.Text;
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct_pt"] = frmTaoPt.txtso_ct_pt.Text.Trim().PadLeft(frmTaoPt.txtso_ct_pt.MaxLength);
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"] = frmTaoPt.txtKind.Text.Equals("1") ? "PT1" : "BC1";
                                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"] = newstt_recPt1;
                                            }
                                        }
                                    }
                                }
                            }
                            string _stt_rec1 = StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                            new Thread((ThreadStart)(() =>
                            {
                                this.Post(_createPT1 ? 1 : 0);
                                if (_createPT1)
                                    this.CreatePT1(dt);
                                if (this.IsSequenceSave)
                                    return;
                                this.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (Delegate)new Action(() =>
                               {
                                   if (StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString().Equals(_stt_rec1))
                                   {
                                       this.UpdateTonKho();
                                   }
                                   if (!_createPT1 || string.IsNullOrEmpty(newstt_recPt1))
                                       return;
                                   DataRow[] dataRowArray = StartUpTrans.DsTrans.Tables[0].Select("stt_rec = '" + _stt_rec1 + "'");
                                   if (dataRowArray.Length == 1)
                                   {
                                       dataRowArray[0]["stt_rec_pt"] = newstt_recPt1;
                                       dataRowArray[0]["so_ct_pt"] = dt.Rows[0]["so_ct"].ToString().Trim().PadLeft(this.so_ct_pt_length);
                                       dataRowArray[0]["ma_ct_pt"] = dt.Rows[0]["ma_ct"];
                                   }
                               }));
                            })).Start();
                            if (!this.IsSequenceSave)
                            {
                                int pos = this.GetiRow(StartUpTrans.DsTrans.Tables[0], StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString());
                                if (FrmSOCTHDL.iRow != pos)
                                {
                                    DataRow row1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row;
                                    DataRow row2 = StartUpTrans.DsTrans.Tables[0].NewRow();
                                    row2.ItemArray = row1.ItemArray;
                                    if (FrmSOCTHDL.iRow > pos)
                                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos);
                                    else
                                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos + 1);
                                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                    StartUpTrans.DsTrans.Tables[0].Rows.Remove(row1);
                                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                    FrmSOCTHDL.iRow = pos;
                                }
                                FormTrans.currActionTask = ActionTask.None;
                                this.IsInEditMode.Value = false;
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
        private bool CheckValid()
        {
            bool flag = true;
            if (!this.IsSequenceSave)
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim();
                this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
                int result = 0;
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"].ToString(), out result);
                if (this.IsInEditMode.Value)
                {
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"].ToString()) && flag)
                    {
                        int num = (int)ExMessageBox.Show(555, StartupBase.SasObj, "Chưa vào mã khách hàng!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtMa_kh.IsFocus = true;
                    }
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nx"].ToString()) && flag)
                    {
                        int num = (int)ExMessageBox.Show(560, StartupBase.SasObj, "Chưa vào mã nx!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                    }
                    if ((this.txtNgay_ct.Value == null || this.txtNgay_ct.Value.ToString() == "") && flag)
                    {
                        int num = (int)ExMessageBox.Show(570, StartupBase.SasObj, "Chưa vào ngày hạch toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtNgay_ct.Focus();
                    }
                    if (this.txtNgay_ct.Value.ToString() != "" && flag)
                    {
                        if (!this.txtNgay_ct.IsValueValid && flag)
                        {
                            int num = (int)ExMessageBox.Show(575, StartupBase.SasObj, "Ngày hạch toán không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtNgay_ct.Focus();
                        }
                        if (!SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(Convert.ToDateTime(this.txtNgay_ct.dValue))) && flag)
                        {
                            int num = (int)ExMessageBox.Show(580, StartupBase.SasObj, "Ngày hạch toán phải sau ngày khóa sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtNgay_ct.Focus();
                        }
                        if (flag && Convert.ToDateTime(this.txtNgay_ct.dValue) < NgayTC.GetStartDate(StartUp.M_ngay_ct0))
                        {
                            int num = (int)ExMessageBox.Show(585, StartupBase.SasObj, "Ngày hạch toán phải sau ngày mở sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtNgay_ct.Focus();
                        }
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
                                    goto label_25;
                                }
                            }
                            num1 = 0;
                        }
                        else
                            num1 = 1;
                        label_25:
                        if (num1 == 0)
                        {
                            int num2 = (int)ExMessageBox.Show(1024, StartupBase.SasObj, "Ngày hạch toán không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtNgay_ct.Focus();
                        }
                    }
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()) && flag)
                    {
                        int num = (int)ExMessageBox.Show(1223, StartupBase.SasObj, "Chưa vào quyển c.từ", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtMa_qs.IsFocus = true;
                    }
                    if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0 && flag)
                    {
                        int num = (int)ExMessageBox.Show(620, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.Alt, Key.D1);
                        this.GrdCt_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                        this.GrdCt.ActiveCell = (this.GrdCt.Records[0] as DataRecord).Cells["ma_vt"];
                        this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                    }
                    for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count && flag; ++index)
                    {
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_ct"] = (object)StartUpTrans.Ma_ct;
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ngay_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                        if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim()))
                        {
                            int num = (int)ExMessageBox.Show(625, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_vt"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                        if (flag && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString().Trim()))
                        {
                            int num = (int)ExMessageBox.Show(630, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_kho_i"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                        if (flag && StartUpTrans.DsTrans.Tables[1].DefaultView[index]["km_ck"].ToString().Trim() != "1" && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_dt"].ToString().Trim()))
                        {
                            int num = (int)ExMessageBox.Show(645, StartupBase.SasObj, "Chưa vào tk doanh thu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_dt"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                        if (flag && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_gv"].ToString().Trim()))
                        {
                            int num = (int)ExMessageBox.Show(665, StartupBase.SasObj, "Chưa vào tk giá vốn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_gv"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                        if (flag && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_km_i"].ToString().Trim()) && (StartUpTrans.DsTrans.Tables[1].DefaultView[index]["km_ck"].ToString().Trim() == "1"))
                        {
                            int num = (int)ExMessageBox.Show(685, StartupBase.SasObj, "Chưa vào tk cp km!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_km_i"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                        if (flag && int.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_ton"].ToString()) == 3 && Decimal.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_luong"].ToString()) == new Decimal(0))
                        {
                            int num = (int)ExMessageBox.Show(695, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["so_luong"];
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                        }
                    }
                    this.txtMa_kh.SearchInit();
                    //if (flag)
                    //{
                    //    if (this.txtMa_kh.RowResult == null)
                    //        this.txtMa_kh.SearchInit();
                    //    if (this.txtMa_kh.RowResult != null && (string.IsNullOrEmpty(this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim()) || string.IsNullOrEmpty(this.txtMa_kh.RowResult["dia_chi"].ToString().Trim()) || string.IsNullOrEmpty(this.txtMa_kh.RowResult["ten_kh"].ToString().Trim())) && flag)
                    //    {
                    //        FrmKHInfo frmKhInfo = new FrmKHInfo();
                    //        frmKhInfo.ShowDialog();
                    //        string mst = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"].ToString().Trim();
                    //        if (frmKhInfo.isError && mst != "" && !SysFunc.CheckSumMaSoThue(mst))
                    //        {
                    //            if (StartUpTrans.M_MST_CHECK.Equals("1"))
                    //            {
                    //                int num1 = (int)ExMessageBox.Show(705, StartupBase.SasObj, "Mã số thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    //            }
                    //            else
                    //            {
                    //                int num2 = (int)ExMessageBox.Show(710, StartupBase.SasObj, "Mã số thuế không hợp lệ, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    //                flag = false;
                    //            }
                    //        }
                    //        if (StartUpTrans.DsTrans.Tables[0].DefaultView[0][StartUpTrans.M_LAN.Equals("V") ? "ten_kh" : "ten_kh2"].ToString().Trim() == "")
                    //        {
                    //            this.txtMa_kh.SearchInit();
                    //            this.txtMa_kh_PreviewLostFocus((object)this.txtMa_kh, (KeyboardFocusChangedEventArgs)null);
                    //        }
                    //    }
                    //}
                    if (flag && this.txtTk_thue_no.Text == "")
                    {
                        int num = (int)ExMessageBox.Show(725, StartupBase.SasObj, "Chưa vào tk thuế!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtTk_thue_no.IsFocus = true;
                    }
                    if (flag && !this.txtTk_thue_no.CheckLostFocus())
                    {
                        int num = (int)ExMessageBox.Show(730, StartupBase.SasObj, "Tk thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtTk_thue_no.IsFocus = true;
                    }
                    if (flag && this.txtTk_thue_co.Text == "")
                    {
                        int num = (int)ExMessageBox.Show(735, StartupBase.SasObj, "Chưa vào tk thuế!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtMa_thue.IsFocus = true;
                    }
                    if (flag && !this.txtTk_thue_co.CheckLostFocus())
                    {
                        int num = (int)ExMessageBox.Show(740, StartupBase.SasObj, "Tk thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        flag = false;
                        this.txtTk_thue_co.IsFocus = true;
                    }
                    if (!this.IsNd51)
                    {
                        if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()) && flag)
                        {
                            int num = (int)ExMessageBox.Show(745, StartupBase.SasObj, "Chưa vào số chứng từ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtSo_ct.Text = this.txtSo_ct.Text.Trim();
                            this.txtSo_ct.Focus();
                        }
                    }
                    else
                    {
                        if (flag)
                            this.txtMa_qs.SearchInit();
                        if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString()) && flag)
                        {
                            int num = (int)ExMessageBox.Show(770, StartupBase.SasObj, "Chưa vào số hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = false;
                            this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                        }
                        if (flag && !this.CheckSo_ct(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["transform"].ToString(), this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["so_ct1"], new Decimal(0)), this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["so_ct2"], new Decimal(0)), this.txtSo_ct.Text.Trim()))
                        {
                            int num = (int)ExMessageBox.Show(775, StartupBase.SasObj, "Số hóa đơn không thuộc ký hiệu hiện hành!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                            flag = false;
                        }
                    }
                }
            }
            return flag;
        }

        private void V_Xem()
        {
            FormTrans.currActionTask = ActionTask.View;
            DataTable dataTable = StartUpTrans.DsTrans.Tables[0].Copy();
            dataTable.Rows.RemoveAt(0);
            FormView formView = new FormView(StartupBase.SasObj, dataTable.DefaultView, StartUpTrans.DsTrans.Tables[1].DefaultView, StartUp.stringBrowse1, StartUp.stringBrowse2, "stt_rec");
            formView.ListFieldSum = "t_tt_nt;t_tt";
            formView.TongCongLabel = "Tổng thanh toán";
            formView.frmBrw.Title = StartUp.M_Tilte;
            FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, formView.frmBrw.oBrowseCt, StartUpTrans.Ma_ct, 1);
            formView.frmBrw.LanguageID = "SOCTHDL_9";
            formView.ShowDialog();
            if (formView.DataGrid.ActiveRecord == null)
                return;
            int index = (formView.DataGrid.ActiveRecord as DataRecord).Index;
            if (index >= 0)
            {
                string stt_rec = (formView.DataGrid.DataSource as DataView)[index]["stt_rec"].ToString();
                FrmSOCTHDL.iRow = index + 1;
                StartUp.DataFilter(stt_rec);
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            }
        }
         private void V_Tim()
            {
                try
                {
                    FormTrans.currActionTask = ActionTask.View;
                    FrmSearchSocthda frmSearchSocthda = new FrmSearchSocthda(StartupBase.SasObj, StartUpTrans.filterId, StartUpTrans.filterView);
                    frmSearchSocthda.txtMa_qs.Filter = "ma_cts like '%HDL%' and status =1 AND (" + this.StrFilterQS + ")";
                    SysFunc.LoadIcon((Window)frmSearchSocthda);
                    frmSearchSocthda.Closed += new EventHandler(this._FrmTim_Closed);
                    frmSearchSocthda.ShowDialog();
                    GC.Collect();
                    GC.WaitForPendingFinalizers();
                    GC.Collect();
                }
                catch (Exception ex)
                {
                    ErrorLog.CatchMessage(ex);
                }
            }

            private void _FrmTim_Closed(object sender, EventArgs e)
            {
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            }
        private void V_In()
        {
            try
            {
                FrmPrint frmPrint = new FrmPrint(this.IsNd51)
                {
                    DsPrint = StartUpTrans.DsTrans.Copy()
                };
                frmPrint.DsPrint.Tables[0].TableName = "TablePH";
                frmPrint.DsPrint.Tables[1].TableName = "TableCT";
                foreach (DataRow dataRow in frmPrint.DsPrint.Tables[1].AsEnumerable())
                {
                    dataRow["dvt_qd"] = dataRow["dvt_qd"];
                    dataRow["sl_qd"] = dataRow["so_luong"];
                    dataRow["gia_qd_nt"] = dataRow["gia_nt"];
                    dataRow["gia_qd"] = dataRow["gia"];
                    dataRow["gia_qd_nt2"] = dataRow["gia_nt2"];
                    dataRow["gia_qd2"] = dataRow["gia2"];
                }
                string str = frmPrint.DsPrint.Tables["TablePH"].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString();
                SqlCommand sqlcmd = new SqlCommand(string.Format("EXEC dbo.[SOCTHDL-Getslqd] '{0}'", str));
                DataSet dataSet = FormTrans.SasO.ExcuteReader(sqlcmd);
                if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                {
                    Decimal num1 = new Decimal(0);
                    Decimal num2 = new Decimal(0);
                    IEnumerator enumerator = dataSet.Tables[0].Rows.GetEnumerator();
                    try
                    {
                        while (enumerator.MoveNext())
                        {
                            DataRow r = (DataRow)enumerator.Current;
                            foreach (DataRow dataRow in frmPrint.DsPrint.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(c => c.Field<string>("stt_rec0") == r["stt_rec0"].ToString())))
                            {
                                dataRow["dvt_qd"] = r["dvt_qd"];
                                dataRow["sl_qd"] = (object)(num1 = (Decimal)r["sl_qd"]);
                                dataRow["gia_qd_nt"] = r["gia_qd_nt"];
                                dataRow["gia_qd"] = r["gia_qd"];
                                dataRow["gia_qd_nt2"] = r["gia_qd_nt2"];
                                dataRow["gia_qd2"] = r["gia_qd2"];
                            }
                        }
                    }
                    finally
                    {
                        if (enumerator is IDisposable disposable)
                            disposable.Dispose();
                    }
                }
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_qd"] = this.SumFunction(frmPrint.DsPrint.Tables[1], "sl_qd", 0);
                frmPrint.DsPrint.Tables["TablePH"].Columns.Add(new DataColumn("so_lien", typeof(int))
                {
                    DefaultValue = 1
                });
                frmPrint.DsPrint.Tables["TablePH"].Columns.Add(new DataColumn("so_ct_goc", typeof(int))
                {
                    DefaultValue = 0
                });
                frmPrint.DsPrint.Tables["TablePH"].Columns.Add(new DataColumn("ban_sao", typeof(string))
                {
                    DefaultValue = ""
                });
                frmPrint.DsPrint.Tables["TableCT"].Columns.Add(new DataColumn("tag", typeof(int))
                {
                    DefaultValue = 0
                });
                frmPrint.DsPrint.Tables["TableCT"].Columns.Add(new DataColumn("stt", typeof(string))
                {
                    DefaultValue = ""
                });
                frmPrint.DsPrint.Tables["TablePH"].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                frmPrint.DsPrint.Tables["TableCT"].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                frmPrint.DsPrint.Tables["TableCT"].DefaultView.Sort = "stt_rec0";
                frmPrint.DsPrint.Tables.Add(StartUp.GetDmnt().Copy());
                frmPrint.DsPrint.Tables.Add(this.CreateTableInfo().Copy());
                frmPrint.DsPrint.Tables.Add(FrmSOCTHDL.CreateTableMST(StartUp.M_MA_THUE, "TableMST_NB").Copy());
                frmPrint.DsPrint.Tables.Add(FrmSOCTHDL.CreateTableMST(frmPrint.DsPrint.Tables["TablePH"].Rows[FrmSOCTHDL.iRow]["ma_so_thue"].ToString().TrimEnd(), "TableMST_NM").Copy());
                frmPrint.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            this.UpdateTonKho();
        }
        private void V_Sau()
        {
            if (FrmSOCTHDL.iRow < StartUpTrans.DsTrans.Tables[0].Rows.Count - 1)
                ++FrmSOCTHDL.iRow;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
        }

        private void V_Truoc()
        {
            if (FrmSOCTHDL.iRow > 1)
                --FrmSOCTHDL.iRow;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
        }

        private void V_Dau()
        {
            FrmSOCTHDL.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count > 1 ? 1 : 0;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
        }

        private void V_Cuoi()
        {
            FrmSOCTHDL.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["stt_rec"].ToString());
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
        }
        public static DataTable CreateTableMST(string ma_so_thue, string tablename)
        {
            DataTable dataTable = new DataTable();
            dataTable.TableName = tablename;
            int length = ma_so_thue.Length;
            int startIndex;
            int num;
            for (startIndex = 0; startIndex < length; ++startIndex)
            {
                num = startIndex + 1;
                dataTable.Columns.Add(new DataColumn("m" + num.ToString(), typeof(string))
                {
                    DefaultValue = (object)ma_so_thue.Substring(startIndex, 1)
                });
            }
            for (; startIndex < 14; ++startIndex)
            {
                num = startIndex + 1;
                dataTable.Columns.Add(new DataColumn("m" + num.ToString(), typeof(string))
                {
                    DefaultValue = (object)""
                });
            }
            DataRow row = dataTable.NewRow();
            dataTable.Rows.Add(row);
            return dataTable;
        }
        private DataTable CreateTableInfo()
        {
            DataTable dataTable = new DataTable();
            dataTable.TableName = "TableInfo";
            dataTable.Columns.Add(new DataColumn("M_PHONE", typeof(string))
            {
                DefaultValue = (object)StartUp.M_PHONE
            });
            dataTable.Columns.Add(new DataColumn("M_MST", typeof(string))
            {
                DefaultValue = (object)StartUp.M_MA_THUE
            });
            dataTable.Columns.Add(new DataColumn("M_Ten_CTY", typeof(string))
            {
                DefaultValue = (object)StartupBase.SasObj.GetSysvar("M_Ten_CTY").ToString().ToUpper()
            });
            dataTable.Columns.Add(new DataColumn("M_DIA_CHI", typeof(string))
            {
                DefaultValue = (object)StartupBase.SasObj.GetSysvar("M_DIA_CHI").ToString()
            });
            dataTable.Columns.Add(new DataColumn("M_TK_NH", typeof(string))
            {
                DefaultValue = (object)StartupBase.SasObj.GetOption("M_TK_NH").ToString()
            });
            dataTable.Columns.Add(new DataColumn("M_CUC_THUE", typeof(string))
            {
                DefaultValue = (object)StartupBase.SasObj.GetOption("M_CUC_THUE").ToString().ToUpper()
            });
            DataRow row = dataTable.NewRow();
            dataTable.Rows.Add(row);
            return dataTable;
        }
        private void Post(int ispostck)
        {
            string format = "exec [dbo].{0} @stt_rec,0,@IsHasPT1";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 2 ? string.Format(format, "[SOCTHDL-Post]") : string.Format(format, StartUpTrans.Post_store[2]));
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar, 50).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            sqlcmd.Parameters.Add("@IsHasPT1", SqlDbType.Int).Value = ispostck;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            DataRowView ph = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            DataRow qs = this.txtMa_qs.RowResult;
            if (!this.IsInEditMode.Value)
                return;
            if (!string.IsNullOrEmpty(qs["so_seri"].ToString()))
                ph["so_seri"] = qs["so_seri"].ToString().Trim();
            if (!string.IsNullOrEmpty(qs["so_ct1"].ToString()))
                ph["so_ct1"] = qs["so_ct1"].ToString();
            if (!string.IsNullOrEmpty(qs["so_ct2"].ToString()))
                ph["so_ct2"] = qs["so_ct2"].ToString();
            if (!string.IsNullOrEmpty(qs["transform"].ToString()))
                ph["transform"] = qs["transform"].ToString();
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (!this.IsInEditMode.Value || e.NewFocus.GetType().Equals(typeof(SasVoucherLib.ToolBarButton)) || string.IsNullOrEmpty(ph["ma_qs"].ToString()))
                   return;
               if (string.IsNullOrEmpty(ph["so_ct"].ToString().Trim()) || this.IsNd51 && this.txtMa_qs.IsDataChanged)
               {
                   if (string.IsNullOrEmpty(ph["so_cttmp"].ToString().Trim()) || !ph["ma_qs"].ToString().Trim().Equals(ph["ma_qstmp"].ToString().Trim()) || this.IsNd51)
                   {
                       this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                       ph["so_cttmp"] = this.txtSo_ct.Text;
                       ph["ma_qstmp"] = this.txtMa_qs.Text;
                   }
                   else
                       this.txtSo_ct.Text = ph["so_cttmp"].ToString().Trim();
               }
               if (this.CheckValidSoct(StartupBase.SasObj, this.txtMa_qs.Text, this.txtSo_ct.Text, ph["stt_rec"].ToString()))
               {
                   this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                   ph["so_cttmp"] = this.txtSo_ct.Text;
                   ph["ma_qstmp"] = this.txtMa_qs.Text;
               }
               if (!string.IsNullOrEmpty(qs["so_lien_hd"].ToString()))
                   ph["so_lien_hd"] = qs["so_lien_hd"];
               if (!string.IsNullOrEmpty(qs["ten_lien1"].ToString()))
                   ph["ten_lien1"] = qs["ten_lien1"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien2"].ToString()))
                   ph["ten_lien2"] = qs["ten_lien2"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien3"].ToString()))
                   ph["ten_lien3"] = qs["ten_lien3"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien4"].ToString()))
                   ph["ten_lien4"] = qs["ten_lien4"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien5"].ToString()))
                   ph["ten_lien5"] = qs["ten_lien5"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien6"].ToString()))
                   ph["ten_lien6"] = qs["ten_lien6"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien7"].ToString()))
                   ph["ten_lien7"] = qs["ten_lien7"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien8"].ToString()))
                   ph["ten_lien8"] = qs["ten_lien8"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_lien9"].ToString()))
                   ph["ten_lien9"] = qs["ten_lien9"].ToString();
               if (!string.IsNullOrEmpty(qs["ten_dn_in"].ToString()))
                   ph["ten_dn_in"] = qs["ten_dn_in"].ToString();
               if (!string.IsNullOrEmpty(qs["mst_dn_in"].ToString()))
                   ph["mst_dn_in"] = qs["mst_dn_in"].ToString();
               if (!string.IsNullOrEmpty(qs["mau_hd"].ToString()))
                   ph["mau_hd"] = qs["mau_hd"].ToString();
               if (!string.IsNullOrEmpty(qs["ma_file"].ToString()))
                   ph["ma_file"] = qs["ma_file"].ToString();
           }));
        }
        private void txtMa_kh_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!this.IsInEditMode.Value)
                return;
            DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            DataRow rowResult = this.txtMa_kh.RowResult;
            if (rowResult == null || string.IsNullOrEmpty(this.txtMa_kh.Text.Trim()))
                return;
            if (this.txtMa_kh.IsDataChanged)
            {
                dataRowView["ten_kh_thue"] = rowResult["ten_kh"].ToString().Trim();
                dataRowView["ten_kh"] = rowResult["ten_kh"].ToString().Trim();
                dataRowView["ten_kh2"] = rowResult["ten_kh2"].ToString().Trim();
                dataRowView["so_the"] = rowResult["so_the"].ToString().Trim();
                if (e != null)
                {
                    dataRowView["ma_so_thue_dmkh"] = rowResult["ma_so_thue"].ToString().Trim();
                    dataRowView["ma_so_thue"] = rowResult["ma_so_thue"].ToString().Trim();
                }
                if (string.IsNullOrEmpty(dataRowView["ong_ba"].ToString().Trim()))
                    dataRowView["ong_ba"] = rowResult["doi_tac"].ToString().Trim();

                if (string.IsNullOrEmpty(dataRowView["ma_thck"].ToString().Trim()))
                    dataRowView["ma_thck"] = rowResult["ma_thck"];
                if (this.ParseInt(dataRowView["han_tt"].ToString(), 0) == 0)
                    dataRowView["han_tt"] = this.ParseInt(rowResult["han_tt"], 0);
            }
            if (string.IsNullOrEmpty(rowResult["dia_chi"].ToString().Trim()))
            {
                this.txtDiaChiFocusable = true;
            }
            else
            {
                dataRowView["dia_chi"] = rowResult["dia_chi"].ToString().Trim();
                this.txtDiaChiFocusable = false;
            }
            if (!string.IsNullOrEmpty(this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim()))
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"] = this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim();

            dataRowView["tk_nh"] = rowResult["tk_nh"].ToString();
            dataRowView["nh_kh3"] = rowResult["nh_kh3"].ToString();
        }
        private void txtTy_gia_GotFocus(object sender, RoutedEventArgs e)
        {
            if (!this.Voucher_Ma_nt0.Value)
                return;
            KeyboardNavigation.SetTabNavigation((DependencyObject)this.GrNT, KeyboardNavigationMode.Continue);
            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
        }
        private void txtTy_gia_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtTy_gia.Value == DBNull.Value)
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_giaf"] = 0;
            if (this.txtTy_gia.OldValue == Convert.ToDecimal(this.txtTy_gia.Value))
                return;
            this.Ty_gia_ValueChanged(false);
        }
        private void txtMa_nt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.Voucher_Ma_nt0 == null || !this.txtMa_nt.IsDataChanged)
                return;
            this.IsVisibilityFieldsXamDataGridByMa_NT(this.txtMa_nt.Text.Trim());
            if (this.txtMa_nt.RowResult != null)
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tg"] = this.txtMa_nt.RowResult["loai_tg"];
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_giaf"] = !this.txtMa_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? (object)StartUp.GetRates(this.txtMa_nt.Text.Trim(), Convert.ToDateTime(this.txtNgay_ct.Value).Date) : 1;
            }
            this.Ty_gia_ValueChanged(true);
        }
        private void Ty_gia_ValueChanged(bool IsMa_ntChanged)
        {
            if (FormTrans.currActionTask == ActionTask.Delete || FormTrans.currActionTask == ActionTask.View)
                return;
            this.Ty_Gia_ValueChange.Value = this.txtTy_gia.OldValue != Convert.ToDecimal(this.txtTy_gia.Value);
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
            int num2 = this.ParseInt(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"], 0);
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            if (!(num1 != new Decimal(0)) || num2 != 0 && !IsMa_ntChanged)
                return;
            this.UpdateTotal("ck", "ck_nt", false);
            this.UpdateTotal("gia2", "gia_nt2", true);
            this.UpdateTotal("tien2", "tien_nt2", false);
            this.UpdateTotal("gia", "gia_nt", true);
            this.UpdateTotal("tien", "tien_nt", false);
            Decimal num4 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 1);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km"] = num4;
            if (StartUp.M_THUE_KM_CK == 1)
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km"] = SysFunc.Round(num4 * num3 / new Decimal(100), StartUpTrans.M_ROUND);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);

            Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra_nt"], new Decimal(0));
            Decimal num10 = SysFunc.Round(num9 * num1, StartUpTrans.M_ROUND);
            if (num10 != new Decimal(0))
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra"] = num10;

            Decimal num11 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thua_nt"], new Decimal(0));
            Decimal num12 = SysFunc.Round(num11 * num1, StartUpTrans.M_ROUND);
            if (num12 != new Decimal(0))
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thua"] = num12;

        }

        private void IsVisibilityFieldsXamDataGridByMa_NT(string ma_nt)
        {
            if (ma_nt == StartUpTrans.M_ma_nt0)
            {
                //this.GrdCt.FieldLayouts[0].Fields["gia"].Visibility = Visibility.Hidden;
                //this.GrdCt.FieldLayouts[0].Fields["tien"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Visibility = Visibility.Hidden;
                //this.GrdCt.FieldLayouts[0].Fields["gia"].Settings.CellMaxWidth = 0.0;
                //this.GrdCt.FieldLayouts[0].Fields["tien"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_ck"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_sau_ck"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_sau_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Settings.CellMaxWidth = 0.0;
            }
            else
            {
                //this.GrdCt.FieldLayouts[0].Fields["gia"].Visibility = Visibility.Visible;
                //this.GrdCt.FieldLayouts[0].Fields["tien"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Visibility = Visibility.Visible;
                FieldSettings settings0 = this.GrdCt.FieldLayouts[0].Fields["ck"].Settings;
                FieldLength? width = this.GrdCt.FieldLayouts[0].Fields["ck"].Width;
                double num0 = width.Value.Value;
                settings0.CellMaxWidth = num0;

                //FieldSettings settings1 = this.GrdCt.FieldLayouts[0].Fields["gia"].Settings;
                //FieldLength? width = this.GrdCt.FieldLayouts[0].Fields["gia"].Width;
                //double num1 = width.Value.Value;
                //settings1.CellMaxWidth = num1;
                //FieldSettings settings2 = this.GrdCt.FieldLayouts[0].Fields["tien"].Settings;
                //width = this.GrdCt.FieldLayouts[0].Fields["tien"].Width;
                //double num2 = width.Value.Value;
                //settings2.CellMaxWidth = num2;
                FieldSettings settings3 = this.GrdCt.FieldLayouts[0].Fields["gia2"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["gia2"].Width;
                double num3 = width.Value.Value;
                settings3.CellMaxWidth = num3;
                FieldSettings settings4 = this.GrdCt.FieldLayouts[0].Fields["tien2"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tien2"].Width;
                double num4 = width.Value.Value;
                settings4.CellMaxWidth = num4;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Visibility = Visibility.Visible;
                FieldSettings settings5 = this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Width;
                double num5 = width.Value.Value;
                settings5.CellMaxWidth = num5;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Visibility = Visibility.Visible;
                FieldSettings settings6 = this.GrdTT.FieldLayouts[0].Fields["t_thue"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_thue"].Width;
                double num6 = width.Value.Value;
                settings6.CellMaxWidth = num6;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Visibility = Visibility.Visible;
                FieldSettings settings7 = this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Width;
                double num7 = width.Value.Value;
                settings7.CellMaxWidth = num7;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Visibility = Visibility.Visible;
                FieldSettings settings8 = this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Width;
                double num8 = width.Value.Value;
                settings8.CellMaxWidth = num8;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Visibility = Visibility.Visible;
                FieldSettings settings9 = this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Width;
                FieldLength fieldLength = width.Value;
                double num9 = fieldLength.Value;
                settings9.CellMaxWidth = num9;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Visibility = Visibility.Visible;
                FieldSettings settings10 = this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Width;
                fieldLength = width.Value;
                double num10 = fieldLength.Value;
                settings10.CellMaxWidth = num10;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Visibility = Visibility.Visible;
                FieldSettings settings11 = this.GrdTT.FieldLayouts[0].Fields["t_tt"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tt"].Width;
                fieldLength = width.Value;
                double num11 = fieldLength.Value;
                settings11.CellMaxWidth = num11;

            }
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0][nameof(ma_nt)].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0][nameof(ma_nt)].ToString().Equals(StartUpTrans.M_ma_nt0);
            this.ChangeLanguage();
        }
        private Decimal SumFunction(DataTable datatable, string columnname, int km)
        {
            Decimal num = new Decimal(0);
            Decimal? nullable = datatable.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(r => r.RowState != DataRowState.Deleted)).Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() && b.Field<string>("km_ck") == km.ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>(columnname)));
            if (nullable.HasValue)
                num = this.ParseDecimal((object)nullable, new Decimal(0));
            return num;
        }

        public Decimal ParseDecimal(object obj, Decimal defaultvalue)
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
        private void UpdateTotal(string columnname, string columnname_nt, bool isPrice)
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
            {
                Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index][columnname_nt], new Decimal(0));
                if (StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                {
                    StartUpTrans.DsTrans.Tables[1].DefaultView[index][columnname] = num2;
                }
                else
                {
                    Decimal num3 = SysFunc.Round(num2 * num1, !isPrice ? StartUpTrans.M_ROUND : StartUpTrans.M_ROUND_GIA);
                    if (num3 != new Decimal(0))
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index][columnname] = num3;
                }
            }
        }

        private void UpdateTongThue()
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            int num2 = this.ParseInt(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tinh_ck"], 0);
            int num3 = this.ParseInt(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_thue"], 0);
            Decimal num4 = new Decimal(0);
            Decimal num5 = new Decimal(0);
            Decimal num6;
            Decimal num7;
            if (num2 == 1)
            {
                Decimal num8 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"], new Decimal(0));
                Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"], new Decimal(0));
                num6 = SysFunc.Round(num8 * num1 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                num7 = SysFunc.Round(num9 * num1 / new Decimal(100), StartUpTrans.M_ROUND);
            }
            else
            {
                Decimal num8 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck_nt"], new Decimal(0));
                Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck"], new Decimal(0));
                num6 = SysFunc.Round(num8 * num1 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                num7 = SysFunc.Round(num9 * num1 / new Decimal(100), StartUpTrans.M_ROUND);
            }
            if (num3 != 0)
                return;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_nt"] = (object)num6;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"] = (object)num7;
        }
        private void UpdateTonKho()
        {
            string str1 = "";
            string str2 = "";
            string str3 = "";
            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
            {
                if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["vt_ton_kho"], 0) == 1)
                {
                    str1 = str1 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString().Trim();
                    str2 = str2 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                    str3 = str3 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                }
                else
                    StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = (object)DBNull.Value;
            }
            if (!string.IsNullOrEmpty(str1) && !string.IsNullOrEmpty(str2))
            {
                string ma_kho = str1.Substring(1);
                string ma_vt = str2.Substring(1);
                string ma_vv = str3.Substring(1);
                DataTable listTon13 = InFuncLib.GetListTon13(StartupBase.SasObj, ma_kho, ma_vt, ma_vv);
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
                    }
                    listTon13.AcceptChanges();
                }
                if (listTon13 != null)
                {
                    for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                    {
                        string str4 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString().Trim();
                        string str5 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                        string str6 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                        SqlCommand sqlcmd = new SqlCommand("exec [CheckTonvv] @Ma_kho");
                        sqlcmd.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = (object)str4;
                        if (this.ParseInt(StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows[0][0], 0) == 0)
                            str6 = "";
                        DataRow[] dataRowArray = listTon13.Select("ma_kho LIKE '" + str4 + "' AND ma_vt LIKE '" + str5 + "' AND ma_vv LIKE '" + str6 + "'");
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = dataRowArray.Length <= 0 ? (object)0 : dataRowArray[0]["ton13"];
                    }
                }
            }
            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
        }
        private void UpdateTotalChkSua_tien()
        {
            int count = StartUpTrans.DsTrans.Tables[1].DefaultView.Count;
            if (count <= 0)
                return;
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
            for (int index = 0; index < count; ++index)
            {
                Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_luong"], new Decimal(0));
                Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_nt2"], new Decimal(0));
                Decimal num4 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_nt"], new Decimal(0));
                if (num2 != new Decimal(0))
                {
                    if (num3 != new Decimal(0))
                    {
                        Decimal num5 = SysFunc.Round(num2 * num3, StartUpTrans.M_ROUND_NT);
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien_nt2"] = (object)num5;
                        Decimal num6 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tl_ck"], new Decimal(0));
                        if (num6 != new Decimal(0))
                        {
                            Decimal num7 = SysFunc.Round(num5 * num6 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                            StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ck_nt"] = (object)num7;
                            Decimal num8 = SysFunc.Round(num7 * num1, StartUpTrans.M_ROUND);
                            if (num8 != new Decimal(0))
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ck"] = (object)num8;
                        }
                    }
                    if (num4 != new Decimal(0))
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien_nt"] = (object)SysFunc.Round(num2 * num4, StartUpTrans.M_ROUND_NT);
                }
            }
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = (object)this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = (object)this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = (object)this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = (object)this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
            this.UpdateKM();
        }
        private void txtThue_suat_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (this.IsInEditMode == null || !this.IsInEditMode.Value)
                return;
            this.UpdateTongThue();
            this.UpdateThueKM();
        }
        private void IsVisibilityFieldsXamDataGridBySua_Tien()
        {
            this.IsCheckedSua_tien.Value = this.ChkSua_tien.IsChecked.Value;
        }

        private void IsVisibilityFieldsXamDataGridByPx_gia_dd()
        {
            this.IsCheckedPx_gia_dd.Value = this.ChkPx_gia_dd.IsChecked.Value;
        }


        private void ChkPx_gia_dd_Click(object sender, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGridByPx_gia_dd();
        }

        private void ChkSua_tkthue_Click(object sender, RoutedEventArgs e)
        {
            bool? isChecked = this.ChkSua_tkthue.IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0)
                return;
            this.txtTk_thue_no.IsFocus = true;
        }

        private void ChkSua_thue_Click(object sender, RoutedEventArgs e)
        {
            bool? isChecked = this.ChkSua_thue.IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
                this.txtT_thue_nt.Focus();
            this.UpdateTongThue();
        }

        private void ChkTinh_ck_Click(object sender, RoutedEventArgs e)
        {
            this.UpdateTongThue();
        }
        private void ChkSua_tien_Click(object sender, RoutedEventArgs e)
        {
            bool? isChecked = this.ChkSua_tien.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 && sender.GetType().Name.Equals("CheckBox"))
            {
                this.UpdateTotalChkSua_tien();
                this.Ty_gia_ValueChanged(false);
            }
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
        }
        private void btnViewPT1_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString().Trim()))
                return;
            if (StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"].ToString().Trim().Equals("PT1"))
            {
                SqlCommand sqlcmd1 = new SqlCommand();
                sqlcmd1.CommandText = "Select count(1) from ph41 WHERE stt_Rec = @stt_rec_pt";
                sqlcmd1.Parameters.Add(new SqlParameter("@stt_rec_pt", SqlDbType.VarChar)).Value = (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString();
                if ((int)this.BindingSasObj.ExcuteScalar(sqlcmd1) == 0)
                {
                    if (ExMessageBox.Show(693, StartupBase.SasObj, "Phiếu thu không tồn tại, có xóa thông tin phiếu thu trên hóa đơn không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) != MessageBoxResult.Yes)
                        return;
                    SqlCommand sqlcmd2 = new SqlCommand();
                    sqlcmd2.CommandText = "UPDATE ph83 Set stt_rec_pt = '', so_ct_pt = '', ma_ct_pt = '' WHERE stt_rec = @stt_rec_pt; ";
                    sqlcmd2.CommandText += "UPDATE cttt20 Set tat_toan = 0, stt_rec_tt = '' WHERE stt_rec = @stt_rec";
                    sqlcmd2.Parameters.Add(new SqlParameter("@stt_rec_pt", SqlDbType.VarChar)).Value = (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    sqlcmd2.Parameters.Add(new SqlParameter("@stt_rec", SqlDbType.VarChar)).Value = (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    this.BindingSasObj.ExcuteNonQuery(sqlcmd2);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"] = (object)"";
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct_pt"] = (object)"";
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"] = (object)"";
                }
                else
                    SysFunc.EditVoucherFromBrowse(this.BindingSasObj, "PT1", StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString(), Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location), this.BindingSasObj.M_ProcessName);
            }
            else
            {
                SqlCommand sqlcmd1 = new SqlCommand();
                sqlcmd1.CommandText = "Select count(1) from ph51 WHERE stt_Rec = @stt_rec_pt";
                sqlcmd1.Parameters.Add(new SqlParameter("@stt_rec_pt", SqlDbType.VarChar)).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString();
                if ((int)this.BindingSasObj.ExcuteScalar(sqlcmd1) == 0)
                {
                    if (ExMessageBox.Show(693, StartupBase.SasObj, "Phiếu thu không tồn tại, có xóa thông tin phiếu thu trên hóa đơn không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) == MessageBoxResult.Yes)
                    {
                        SqlCommand sqlcmd2 = new SqlCommand();
                        sqlcmd2.CommandText = "UPDATE ph83 Set stt_rec_pt = '', so_ct_pt = '', ma_ct_pt = '' WHERE stt_rec = @stt_rec_pt; ";
                        sqlcmd2.CommandText += "UPDATE cttt20 Set tat_toan = 0, stt_rec_tt = '' WHERE stt_rec = @stt_rec";
                        sqlcmd2.Parameters.Add(new SqlParameter("@stt_rec_pt", SqlDbType.VarChar)).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                        sqlcmd2.Parameters.Add(new SqlParameter("@stt_rec", SqlDbType.VarChar)).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                        this.BindingSasObj.ExcuteNonQuery(sqlcmd2);
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"] = "";
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct_pt"] = "";
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct_pt"] = "";
                    }
                }
                else
                    SysFunc.EditVoucherFromBrowse(this.BindingSasObj, "BC1", StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec_pt"].ToString(), Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location), this.BindingSasObj.M_ProcessName);
            }
        }
        private void FormMain_PreviewKeyDown(object sender, KeyEventArgs e)
        {
        }
        private void TabInfo_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
        }
        private void FormMain_EditModeEnded(object sender, string menuItemName, RoutedEventArgs e)
        {
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void txtNgay_ct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct.Value == DBNull.Value)
                this.txtNgay_ct.Value = DateTime.Now;
        }

        private void txtTk_thue_co_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.IsInEditMode.Value && (this.txtTk_thue_co.RowResult != null && !string.IsNullOrEmpty(this.txtTk_thue_co.Text.Trim())))
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_co_cn"] = this.txtTk_thue_co.RowResult["tk_cn"];
                this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtTk_thue_co.Text = this.txtTk_thue_co.Text.Trim()), DispatcherPriority.Background);
            }
        }
        private void txtTk_thue_co_PreviewGotFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!this.IsEditMode)
                return;
            if (this.txtTk_thue_co.IsReadOnly)
                SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtTk_thue_co.Text = this.txtTk_thue_co.Text.Trim()), DispatcherPriority.Background);
        }
        private void GrdCt_PreviewEditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                if (!this.IsInEditMode.Value || (this.GrdCt.ActiveCell == null || StartUpTrans.DsTrans.Tables[1].GetChanges(DataRowState.Deleted) != null))
                    return;
                Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
                this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
                this.ParseInt(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"], 0);
                this.ParseInt(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tinh_ck"], 0);
                string nh_kh3 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["nh_kh3"].ToString();
                switch (e.Cell.Field.Name)
                {
                    case "ma_vt":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        DataRowView dataItem1 = e.Cell.Record.DataItem as DataRowView;
                        CellCollection cells = e.Cell.Record.Cells;
                        DataRow rowResult = autoCompleteControl1.RowResult;
                        if (e.Cell.IsDataChanged && rowResult != null)
                        {
                            cells["ten_vt"].Value = rowResult["ten_vt"];
                            cells["ten_vt2"].Value = rowResult["ten_vt2"];
                            cells["dvt"].Value = rowResult["dvt"];
                            cells["tk_dt_dmvt"].Value = rowResult["tk_dt"].ToString();
                            cells["tk_ck_dmvt"].Value = rowResult["tk_ck"].ToString();
                            cells["tk_gv_dmvt"].Value = rowResult["tk_gv"].ToString();
                            cells["tk_km_dmvt"].Value = rowResult["tk_km"].ToString();
                            (e.Cell.Record.DataItem as DataRowView)["vt_ton_kho"] = autoCompleteControl1.RowResult["vt_ton_kho"];
                            if (rowResult["tk_dt"].ToString().Trim() != "")
                                cells["tk_dt"].Value = rowResult["tk_dt"].ToString();
                            if (rowResult["tk_ck"].ToString().Trim() != "")
                                cells["tk_ck"].Value = rowResult["tk_ck"].ToString();
                            if (rowResult["tk_km"].ToString().Trim() != "")
                                cells["tk_km_i"].Value = rowResult["tk_km"];
                            if (cells["km_ck"].Value.ToString() == "0")
                                cells["tk_km_i"].Value = "";
                            if (rowResult["tk_gv"].ToString().Trim() != "")
                            {
                                e.Cell.Record.Cells["tk_gv"].Value = autoCompleteControl1.RowResult["tk_gv"].ToString();
                                if (cells["tk_gv_dmvt"].Value.ToString().Trim() == "")
                                    cells["tk_gv"].Value = cells["tk_km_i"].Value;
                            }
                            cells["gia_ton"].Value = rowResult["gia_ton"];
                            cells["vt_ton_kho"].Value = rowResult["vt_ton_kho"];
                            if (this.ParseInt(rowResult["vt_ton_kho"], 0) == 0)
                            {
                                cells["so_luong"].Value = 0;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                                cells["gia_nt2"].Value = 0;
                                cells["gia2"].Value = 0;
                                cells["gia_nt"].Value = 0;
                                cells["gia"].Value = 0;
                                cells["tien"].Value = 0;
                                cells["tien_nt"].Value = 0;
                            }
                            dataItem1["sua_tk_vt"] = rowResult["sua_tk_vt"];
                            dataItem1["sl_min"] = rowResult["sl_min"];
                            dataItem1["tk_vt_dmvt"] = rowResult["tk_vt"].ToString();
                            if (rowResult["tk_vt"].ToString() != "")
                                cells["tk_vt"].Value = rowResult["tk_vt"].ToString();
                            if (this.txtNgay_ct.dValue != new DateTime())
                            {
                                DataRow dataRow = StartUpTrans.Getdmgia2(e.Editor.Value.ToString(), string.Format("{0:yyyyMMdd}", this.txtNgay_ct.dValue), nh_kh3);
                                if (dataRow != null)
                                {
                                    cells["gia_nt2"].Value = !this.txtMa_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? dataRow["gia_nt2"] : dataRow["gia2"];
                                    cells["gia2"].Value = dataRow["gia2"];
                                }
                            }
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(cells["ma_kho_i"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2 != null)
                            {
                                autoCompleteControl2.SearchInit();
                                if (autoCompleteControl2.RowResult != null && (autoCompleteControl2.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl2.RowResult["tk_dl"].ToString().Trim())))
                                {
                                    cells["tk_vt"].Value = autoCompleteControl2.RowResult["tk_dl"].ToString();
                                    dataItem1["tk_vt_dmvt"] = autoCompleteControl2.RowResult["tk_dl"].ToString();
                                }
                            }
                            ControlFunction.RefreshSingleBinding((DependencyObject)CellValuePresenter.FromCell(cells["tk_vt"]), AutoCompleteTextBox.IsReadOnlyProperty);
                            if (this.ParseInt(rowResult["vt_ton_kho"], 0) == 1)
                            {
                                if (!string.IsNullOrEmpty(cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(cells["ma_kho_i"].Value.ToString()))
                                    cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, cells["ma_kho_i"].Value.ToString(), cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                            }
                            else
                                cells["ton13"].Value = DBNull.Value;

                            DataRowView dataItemdvt = e.Cell.Record.DataItem as DataRowView;
                            CellCollection cellsdvt = e.Cell.Record.Cells;
                            if (string.IsNullOrEmpty(cellsdvt["dvt1"].Value.ToString()))
                            {
                                cellsdvt["dvt1"].Value = cellsdvt["dvt"].Value;
                                AutoCompleteTextBox autoCompleteControlmavtdvt1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["dvt1"]).Editor as ControlHostEditor);
                                if (autoCompleteControlmavtdvt1 != null)
                                {
                                    autoCompleteControlmavtdvt1.SearchInit();
                                    if (autoCompleteControlmavtdvt1.RowResult != null && (autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                    {
                                        dataItemdvt["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                    }
                                    else
                                    {
                                        dataItemdvt["he_so1"] = (decimal)0;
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
                                            dataItemdvt["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        }
                                        else
                                        {
                                            dataItemdvt["he_so1"] = (decimal)0;
                                        }
                                    }
                                    else
                                    {
                                        if ((autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                            dataItemdvt["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        else
                                            dataItemdvt["he_so1"] = (decimal)0;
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
                    case "km_ck":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["km_ck"].Value = 0;
                            if (e.Cell.Record.Cells["km_ck"].Value.ToString() == "1")
                            {
                                e.Cell.Record.Cells["tk_km_i"].Value = e.Cell.Record.Cells["tk_km_dmvt"].Value;
                                e.Cell.Record.Cells["tk_dt"].Value = "";
                                if (e.Cell.Record.Cells["tk_gv"].Value.ToString().Trim() == "")
                                    e.Cell.Record.Cells["tk_gv"].Value = e.Cell.Record.Cells["tk_km_i"].Value;
                            }
                            else
                            {
                                e.Cell.Record.Cells["tk_dt"].Value = e.Cell.Record.Cells["tk_dt_dmvt"].Value;
                                e.Cell.Record.Cells["tk_km_i"].Value = "";
                            }
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            this.UpdateKM();
                        }
                        object count = this.GrdCt.Records.Count;
                        break;
                    case "tk_km_i":
                        if (e.Cell.IsDataChanged && e.Cell.Record.Cells["tk_gv"].Value.ToString().Trim() == "")
                        {
                            e.Cell.Record.Cells["tk_gv"].Value = e.Cell.Record.Cells["tk_km_i"].Value;
                            break;
                        }
                        break;
                    case "ma_kho_i":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControl3 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl3.IsDataChanged)
                        {
                            DataRowView dataItem2 = e.Cell.Record.DataItem as DataRowView;
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2.RowResult == null)
                                autoCompleteControl2.SearchInit();
                            if (autoCompleteControl2.RowResult != null && (autoCompleteControl2.RowResult["sua_tk_vt"] != DBNull.Value && Convert.ToDecimal(autoCompleteControl2.RowResult["sua_tk_vt"]) == new Decimal(0)))
                            {
                                e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl2.RowResult["tk_vt"].ToString();
                                dataItem2["tk_vt_dmvt"] = autoCompleteControl2.RowResult["tk_vt"].ToString();
                            }
                            if (autoCompleteControl3 != null)
                            {
                                autoCompleteControl3.SearchInit();
                                if (autoCompleteControl3.RowResult != null && (autoCompleteControl3.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl3.RowResult["tk_dl"].ToString().Trim())))
                                {
                                    if (autoCompleteControl3.RowResult["tk_dl"].ToString() != "")
                                        e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl3.RowResult["tk_dl"].ToString();
                                    dataItem2["tk_vt_dmvt"] = autoCompleteControl3.RowResult["tk_dl"].ToString();
                                }
                            }
                            if (autoCompleteControl2.RowResult != null)
                            {
                                if (this.ParseInt(autoCompleteControl2.RowResult["vt_ton_kho"], 0) == 1)
                                {
                                    if (!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(e.Cell.Record.Cells["ma_kho_i"].Value.ToString()))
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                }
                                else
                                    e.Cell.Record.Cells["ton13"].Value = DBNull.Value;
                            }
                            break;
                        }
                        break;
                    case "so_luong":
                        if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                            e.Cell.Record.Cells["so_luong"].Value = 0;
                        Decimal num2 = this.ParseDecimal(e.Cell.Record.Cells["so_luong"].Value, new Decimal(0));
                        int result = 0;
                        if (e.Cell.Record.Cells["gia_ton"].Value != null)
                            int.TryParse(e.Cell.Record.Cells["gia_ton"].Value.ToString(), out result);
                        if (result == 3 && num2 == new Decimal(0))
                        {
                            int num3 = (int)ExMessageBox.Show(800, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.ActiveCell = e.Cell.Record.Cells["so_luong"]));
                            break;
                        }
                        if (e.Cell.IsDataChanged)
                        {
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_km"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 1);
                            if (num2 == new Decimal(0))
                            {
                                e.Cell.Record.Cells["gia_nt"].Value = 0;
                                e.Cell.Record.Cells["gia"].Value = 0;
                                e.Cell.Record.Cells["gia_nt2"].Value = 0;
                                e.Cell.Record.Cells["gia2"].Value = 0;
                            }
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt2"].Value, new Decimal(0));
                            Decimal num4 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt"].Value, new Decimal(0));
                            Decimal num5 = SysFunc.Round(num3 * num1, StartUpTrans.M_ROUND_GIA);
                            Decimal num6 = SysFunc.Round(num4 * num1, StartUpTrans.M_ROUND_GIA);
                            if (num2 != new Decimal(0))
                            {
                                if (num5 != new Decimal(0))
                                    e.Cell.Record.Cells["gia2"].Value = num5;
                                if (num6 != new Decimal(0))
                                    e.Cell.Record.Cells["gia"].Value = num6;
                            }
                            Decimal num7 = SysFunc.Round(num2 * num3, StartUpTrans.M_ROUND_NT);
                            Decimal num8 = SysFunc.Round(num2 * num4, StartUpTrans.M_ROUND_NT);
                            if (num7 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien_nt2"].Value = num7;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                            }
                            if (num8 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien_nt"].Value = num8;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                            }
                            Decimal num9 = SysFunc.Round(num7 * num1, StartUpTrans.M_ROUND);
                            Decimal num10 = SysFunc.Round(num8 * num1, StartUpTrans.M_ROUND);
                            if (num9 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien2"].Value = num9;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            }
                            if (num10 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien"].Value = (object)num10;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            }
                            Decimal num11 = this.ParseDecimal(e.Cell.Record.Cells["tl_ck"].Value, new Decimal(0));
                            if (num11 != new Decimal(0))
                            {
                                Decimal num12 = SysFunc.Round(num7 * num11 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                e.Cell.Record.Cells["ck_nt"].Value = num12;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                Decimal num13 = SysFunc.Round(num12 * num1, StartUpTrans.M_ROUND);
                                if (num13 != new Decimal(0))
                                {
                                    e.Cell.Record.Cells["ck"].Value = num13;
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                }
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["gia"].Value = e.Cell.Record.Cells["gia_nt"].Value;
                                e.Cell.Record.Cells["gia2"].Value = e.Cell.Record.Cells["gia_nt2"].Value;
                                e.Cell.Record.Cells["tien"].Value = e.Cell.Record.Cells["tien_nt"].Value;
                                e.Cell.Record.Cells["tien2"].Value = e.Cell.Record.Cells["tien_nt2"].Value;
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                            }
                            if (this.ParseInt(e.Cell.Record.Cells["km_ck"].Value, 0) == 1)
                                this.UpdateKM();
                            break;
                        }
                        break;
                    case "gia_nt2":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["gia_nt2"].Value = (object)0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["so_luong"].Value, new Decimal(0));
                            Decimal num4 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt2"].Value, new Decimal(0));
                            Decimal num5 = SysFunc.Round(num4 * num1, StartUpTrans.M_ROUND_GIA);
                            if (num3 != new Decimal(0) && num5 != new Decimal(0))
                                e.Cell.Record.Cells["gia2"].Value = num5;
                            Decimal num6 = new Decimal(0);
                            Decimal num7 = this.ParseDecimal(e.Cell.Record.Cells["tien_nt2"].Value, new Decimal(0));
                            bool? isChecked = this.ChkSua_tien.IsChecked;
                            if ((!isChecked.GetValueOrDefault() ? 1 : (!isChecked.HasValue ? 1 : 0)) != 0)
                            {
                                num7 = SysFunc.Round(num3 * num4, StartUpTrans.M_ROUND_NT);
                                if (num7 != new Decimal(0))
                                {
                                    e.Cell.Record.Cells["tien_nt2"].Value = num7;
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                                }
                            }
                            Decimal num8 = SysFunc.Round(num7 * num1, StartUpTrans.M_ROUND);
                            if (num8 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien2"].Value = num8;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["gia2"].Value = e.Cell.Record.Cells["gia_nt2"].Value;
                                e.Cell.Record.Cells["tien2"].Value = e.Cell.Record.Cells["tien_nt2"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                            }
                            if (this.ParseInt(e.Cell.Record.Cells["km_ck"].Value, 0) == 1)
                                this.UpdateKM();
                            break;
                        }
                        break;
                    case "tien_nt2":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["tien_nt2"].Value = (object)0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["tien_nt2"].Value, new Decimal(0));
                            Decimal num4 = this.ParseDecimal(e.Cell.Record.Cells["so_luong"].Value, new Decimal(0));
                            Decimal num5 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt2"].Value, new Decimal(0));
                            if (num5 == new Decimal(0))
                            {
                                if (num4 != new Decimal(0))
                                    num5 = SysFunc.Round(num3 / num4, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["gia_nt2"].Value = num5;
                            }
                            Decimal num6 = this.ParseDecimal(e.Cell.Record.Cells["tl_ck"].Value, new Decimal(0));
                            if (num6 != new Decimal(0))
                            {
                                Decimal num7 = SysFunc.Round(num3 * num6 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                e.Cell.Record.Cells["ck_nt"].Value = num7;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                Decimal num8 = SysFunc.Round(num7 * num1, StartUpTrans.M_ROUND);
                                if (num8 != new Decimal(0))
                                {
                                    e.Cell.Record.Cells["ck"].Value = num8;
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                }
                            }
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                            Decimal num9 = SysFunc.Round(num3 * num1, StartUpTrans.M_ROUND);
                            if (num9 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien2"].Value = num9;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["tien2"].Value = e.Cell.Record.Cells["tien_nt2"].Value;
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                            }
                            if (this.ParseInt(e.Cell.Record.Cells["km_ck"].Value, 0) == 1)
                                this.UpdateKM();
                            break;
                        }
                        break;
                    case "gia_nt":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["gia_nt"].Value = 0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["so_luong"].Value, new Decimal(0));
                            Decimal num4 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt"].Value, new Decimal(0));
                            Decimal num5 = SysFunc.Round(num4 * num1, StartUpTrans.M_ROUND_GIA);
                            if (num3 != new Decimal(0) && num5 != new Decimal(0))
                                e.Cell.Record.Cells["gia"].Value = num5;
                            Decimal num6 = SysFunc.Round(num3 * num4, StartUpTrans.M_ROUND_NT);
                            if (num6 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien_nt"].Value = num6;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                            }
                            Decimal num7 = SysFunc.Round(num6 * num1, StartUpTrans.M_ROUND);
                            if (num7 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien"].Value = num7;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["gia"].Value = e.Cell.Record.Cells["gia_nt"].Value;
                                e.Cell.Record.Cells["tien"].Value = e.Cell.Record.Cells["tien_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                            }
                            break;
                        }
                        break;
                    case "tien_nt":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["tien_nt"].Value = (object)0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["tien_nt"].Value, new Decimal(0));
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                            Decimal num4 = SysFunc.Round(num3 * num1, StartUpTrans.M_ROUND);
                            if (num4 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["tien"].Value = num4;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["tien"].Value = e.Cell.Record.Cells["tien_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                            }
                            break;
                        }
                        break;
                    case "tl_ck":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["tl_ck"].Value = 0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["tl_ck"].Value, new Decimal(0));
                            if (num3 != new Decimal(0))
                            {
                                Decimal num4 = SysFunc.Round(this.ParseDecimal(e.Cell.Record.Cells["tien_nt2"].Value, new Decimal(0)) * num3 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                e.Cell.Record.Cells["ck_nt"].Value = num4;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                Decimal num5 = SysFunc.Round(num4 * num1, StartUpTrans.M_ROUND);
                                if (num5 != new Decimal(0))
                                {
                                    e.Cell.Record.Cells["ck"].Value = num5;
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                }
                            }
                            else
                            {
                                e.Cell.Record.Cells["ck_nt"].Value = 0;
                                e.Cell.Record.Cells["ck"].Value = 0;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = 0;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = 0;
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                            }
                            break;
                        }
                        break;
                    case "tien2":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["tien2"].Value = 0;
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            if (this.ParseInt(e.Cell.Record.Cells["km_ck"].Value, 0) == 1)
                                this.UpdateKM();
                            break;
                        }
                        break;
                    case "tien":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["tien"].Value = 0;
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            break;
                        }
                        break;
                    case "ck_nt":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["ck_nt"].Value = (object)0;
                            Decimal num3 = this.ParseDecimal(e.Cell.Record.Cells["ck_nt"].Value, new Decimal(0));
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                            Decimal num4 = SysFunc.Round(num3 * num1, StartUpTrans.M_ROUND);
                            if (num4 != new Decimal(0))
                            {
                                e.Cell.Record.Cells["ck"].Value = num4;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                            }
                            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                            }
                            break;
                        }
                        break;
                    case "ck":
                        if (e.Cell.IsDataChanged)
                        {
                            if (e.Editor.Value == null || e.Editor.Value != null && e.Editor.Value.ToString().Trim() == "")
                                e.Cell.Record.Cells["ck"].Value = 0;
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                            break;
                        }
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
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            return this.NewRowCt();
        }
        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.txtMa_thue.SelectAllOnFocus = true;
            this.txtMa_thue.IsFocus = true;
        }
        private void GrdCt_CellDeactivating(object sender, CellDeactivatingEventArgs e)
        {
            try
            {
                if (!this.IsInEditMode.Value || e.Cell.Field.Name != "ma_vt")
                    return;
                CellValuePresenter cellValuePresenter = CellValuePresenter.FromCell(e.Cell);
                if (cellValuePresenter == null || cellValuePresenter.Editor == null)
                    return;
                AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(cellValuePresenter.Editor as ControlHostEditor);
                if (autoCompleteControl1 == null)
                    return;
                DataRowView dataItem = e.Cell.Record.DataItem as DataRowView;
                autoCompleteControl1.SearchInit();
                if (autoCompleteControl1.RowResult != null)
                {
                    dataItem["sua_tk_vt"] = autoCompleteControl1.RowResult["sua_tk_vt"];
                    if (dataItem["sua_tk_vt"].ToString() != "1" && autoCompleteControl1.RowResult["tk_vt"].ToString() != "")
                        e.Cell.Record.Cells["tk_vt"].Value = (object)autoCompleteControl1.RowResult["tk_vt"].ToString();
                }
                AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_kho_i"]).Editor as ControlHostEditor);
                if (autoCompleteControl2 != null)
                {
                    autoCompleteControl2.SearchInit();
                    if (autoCompleteControl2.RowResult != null && (autoCompleteControl2.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl2.RowResult["tk_dl"].ToString().Trim())))
                    {
                        e.Cell.Record.Cells["tk_vt"].Value = (object)autoCompleteControl2.RowResult["tk_dl"].ToString();
                        dataItem["tk_vt_dmvt"] = (object)autoCompleteControl2.RowResult["tk_dl"].ToString();
                    }
                }
            }
            catch (Exception ex)
            {
            }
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
        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            StartUpTrans.CheckPhanBo(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString());
            if (!this.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    if (!(this.GrdCt.ActiveRecord is DataRecord activeRecord) || activeRecord.Cells["ma_vt"].Value == null || activeRecord.Cells["ma_vt"].Value.ToString() == "")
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
                    if (ExMessageBox.Show(820, StartupBase.SasObj, "Có xoá dòng ghi hiện thời?", "Xoá dòng", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                        break;
                    DataRow row = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow];
                    if (this.GrdCt.ActiveRecord is DataRecord activeRecord1)
                    {
                        int num = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                        int index = activeRecord1.Index;
                        this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                        if (num >= 0)
                        {
                            StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[index].Row);
                            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                            row["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                            row["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                            row["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                            row["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                            row["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                            this.UpdateKM();
                            if (index == 0 && this.GrdCt.Records.Count == 0)
                                this.GrdCt_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                            if (this.GrdCt.Records.Count > 0)
                                this.GrdCt.ActiveRecord = this.GrdCt.Records[index > this.GrdCt.Records.Count - 1 ? this.GrdCt.Records.Count - 1 : index];
                        }
                        break;
                    }
                    break;
            }
        }
        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!this.IsInEditMode.Value)
                return;
            if (Keyboard.IsKeyDown(Key.N) && Keyboard.Modifiers == ModifierKeys.Control)
            {
                this.NewRowCt();
                this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
            }
            if (!Keyboard.IsKeyDown(Key.Tab) || Keyboard.Modifiers != ModifierKeys.Control)
                return;
            this.txtMa_thue.IsFocus = true;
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
                dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), result);
                dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                dataRow["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                dataRow["so_luong"] = 0;
                dataRow["gia_nt"] = 0;
                dataRow["tien_nt"] = 0;
                dataRow["gia"] = 0;
                dataRow["tien"] = 0;
                dataRow["tl_ck"] = 0;
                dataRow["ck"] = 0;
                dataRow["ck_nt"] = 0;
                dataRow["gia_nt2"] = 0;
                dataRow["tien_nt2"] = 0;
                dataRow["gia2"] = 0;
                dataRow["tien2"] = 0;
                dataRow["ton13"] = DBNull.Value;
                dataRow["km_ck"] = 0;
                dataRow["ma_kho_i"] = StartUp.M_MA_KHO_BL;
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

        private void FormMain_Closed(object sender, EventArgs e)
        {
            if (FormTrans.currActionTask == ActionTask.None || this.IsInEditMode == null || !this.IsInEditMode.Value)
                return;
            this.V_Huy();
        }
        private void txtMa_thue_PreviewLostKeyboardFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtMa_thue.Text = this.txtMa_thue.Text.Trim()), DispatcherPriority.Background);
        }
        private void txtMa_thue_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMa_thue.RowResult != null && this.txtMa_thue.IsDataChanged)
            {
                this.txtThue_suat.Value = (object)this.ParseDecimal(this.txtMa_thue.RowResult["thue_suat"], new Decimal(0));
                this.txtTk_thue_co.Text = this.txtMa_thue.RowResult["tk_thue_co"].ToString().Trim();
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_co_dmthue"] = (object)this.txtMa_thue.RowResult["tk_thue_co"].ToString().Trim();
                this.txtTk_thue_co.SearchInit();
                if (this.txtTk_thue_co.RowResult == null || string.IsNullOrEmpty(this.txtTk_thue_co.Text.Trim()))
                    return;
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_co_cn"] = this.txtTk_thue_co.RowResult["tk_cn"];
            }
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtMa_thue.Text = this.txtMa_thue.Text.Trim()), DispatcherPriority.Background);
        }

        private void txtT_tt_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"], new Decimal(0));
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km_nt"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc_nt"] = (object)(num1 + num2);
        }

        private void txtT_tt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"], new Decimal(0));
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc"] = (object)(num1 + num2);
        }
        private void txtT_thue_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateTongTT_NT();
        }

        private void txtT_thue_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateTongTT();
        }
        private void UpdateTongTT_NT()
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"] = (num1 + num2);

            Decimal num4 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua_nt"] = num4 - (num1 + num2);

            bool? isChecked = this.ChkSua_thue.IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0)
                return;
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["ty_gia"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"] = (object)SysFunc.Round(num1 * num3, StartUpTrans.M_ROUND);
        }
        private void UpdateTongTT()
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"] = (num1 + num2);

            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua"] = num3 - (num1 + num2);
        }
        private void UpdateMoney_NT()
        {
            DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            Decimal num1 = this.ParseDecimal(dataRowView["ty_gia"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(dataRowView["thue_suat"], new Decimal(0));
            this.ParseInt(dataRowView["sua_tien"], 0);
            int num3 = this.ParseInt(dataRowView["tinh_ck"], 0);
            int num4 = this.ParseInt(dataRowView["sua_thue"], 0);
            Decimal num5 = this.ParseDecimal(dataRowView["t_tien_nt2"], new Decimal(0));
            Decimal num6 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = num6;
            Decimal num7 = num5 - num6;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_sau_ck_nt"] = num7;
            Decimal num8 = this.ParseDecimal(dataRowView["t_thue_nt"], new Decimal(0));
            if (num4 == 0)
            {
                num8 = num3 != 1 ? SysFunc.Round(num7 * num2 / new Decimal(100), StartUpTrans.M_ROUND_NT) : SysFunc.Round(num5 * num2 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_nt"] = num8;
                if (dataRowView["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"] = num8;
            }
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"] = (num8 + num7);

            Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua_nt"] = num9-(num8 + num7); 
            SysFunc.Round(num5 * num1, StartUpTrans.M_ROUND);
        }

        private void UpdateMoney()
        {
            DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            Decimal num1 = this.ParseDecimal(dataRowView["thue_suat"], new Decimal(0));
            this.ParseInt(dataRowView["sua_tien"], 0);
            int num2 = this.ParseInt(dataRowView["tinh_ck"], 0);
            int num3 = this.ParseInt(dataRowView["sua_thue"], 0);
            Decimal num4 = this.ParseDecimal(dataRowView["t_tien2"], new Decimal(0));
            Decimal num5 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = (object)num5;
            Decimal num6 = num4 - num5;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_sau_ck"] = (object)num6;
            Decimal num7 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"], new Decimal(0));
            if (num3 == 0)
            {
                num7 = num2 != 1 ? SysFunc.Round(num6 * num1 / new Decimal(100), StartUpTrans.M_ROUND) : SysFunc.Round(num4 * num1 / new Decimal(100), StartUpTrans.M_ROUND);
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"] = num7;
            }
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"] = (num7 + num6);

            Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra"], new Decimal(0));

            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua"] = num9 - (num7 + num6);
        }

        private void UpdateTienKM_NT()
        {
            Decimal num1 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 1);
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km_nt"] = (object)num1;
            Decimal num3 = new Decimal(0);
            if (StartUp.M_THUE_KM_CK == 1)
                num3 = SysFunc.Round(num1 * num2 / new Decimal(100), StartUpTrans.M_ROUND_NT);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km_nt"] = (object)num3;
            Decimal num4 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc_nt"] = (object)(num1 + num3);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_km_nt"] = (object)(num4 + num1 + num3);
        }

        private void UpdateTienKM()
        {
            Decimal num1 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 1);
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km"] = (object)num1;
            Decimal num3 = new Decimal(0);
            if (StartUp.M_THUE_KM_CK == 1)
                num3 = SysFunc.Round(num1 * num2 / new Decimal(100), StartUpTrans.M_ROUND);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km"] = (object)num3;
            Decimal num4 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc"] = (object)(num1 + num3);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_km"] = (object)(num4 + num1 + num3);
        }

        private void UpdateThueKM()
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km_nt"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km"], new Decimal(0));
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            Decimal num4 = new Decimal(0);
            Decimal num5 = new Decimal(0);
            Decimal num6 = SysFunc.Round(num1 * num3 / new Decimal(100), StartUpTrans.M_ROUND_NT);
            Decimal num7 = SysFunc.Round(num2 * num3 / new Decimal(100), StartUpTrans.M_ROUND);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km_nt"] = num6;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km"] = num7;
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"], new Decimal(0));
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc_nt"] = (num1 + num6);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc"] = (num2 + num7);
        }

        private void UpdateKM()
        {
            Decimal num1 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 1);
            Decimal num2 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 1);
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            Decimal num4 = SysFunc.Round(num1 * num3 / new Decimal(100), StartUpTrans.M_ROUND);
            Decimal num5 = SysFunc.Round(num2 * num3 / new Decimal(100), StartUpTrans.M_ROUND);
            Decimal num6 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_nt"], new Decimal(0));
            Decimal num7 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_km"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 1);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km_nt"] = num1;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km"] = num2;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km_nt"] = num4;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_km"] = num5;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc_nt"] = (num1 + num4);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["tien_tc"] = (num2 + num5);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_km_nt"] = (num6 + num1 + num4);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tt_km"] = (num7 + num2 + num5);
        }

        private void Sum_all()
        {
            Decimal num1 = new Decimal(0);
            Decimal num2 = new Decimal(0);
            Decimal num3 = new Decimal(0);
            string str = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
            foreach (DataRow row in (InternalDataCollectionBase)StartUpTrans.DsTrans.Tables[1].Rows)
            {
                if (!(row["stt_rec"].ToString() != str) && !(row["km_ck"].ToString() == "1"))
                {
                    num3 += this.ParseDecimal(row["so_luong"], new Decimal(0));
                    num2 += this.ParseDecimal(row["tien_nt2"], new Decimal(0));
                    num1 += this.ParseDecimal(row["tien2"], new Decimal(0));
                }
            }
            if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                num1 = num2;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = num3;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"] = num2;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"] = num1;
            this.UpdateTongThue();
            this.UpdateTienKM();
            this.UpdateTienKM_NT();
            this.UpdateThueKM();
        }
        private void txtt_ck_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateMoney_NT();
        }

        private void txtt_ck_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateMoney();
        }
        private void txtt_tien_nt2_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateMoney_NT();
        }
        private void txtt_tien2_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (!this.IsInEditMode.Value)
                return;
            this.UpdateMoney();
        }
        private void txtT_thue_nt_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtT_thue_nt.IsFocusWithin || !this.IsInEditMode.Value)
                return;
            if (this.txtT_thue_nt.Value == null || this.txtT_thue_nt.Value.ToString() == "")
                this.txtT_thue_nt.Value = 0;
            if (StartUpTrans.M_ma_nt0 == this.txtMa_nt.Text.Trim())
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thue_nt"];
        }
        private void txtT_thue_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtT_thue.IsFocusWithin || !this.IsInEditMode.Value || this.txtT_thue.Value != null && !(this.txtT_thue.Value.ToString() == ""))
                return;
            this.txtT_thue.Value = 0;
        }

        private void PhanBoThueInCT_CBTien()
        {
            try
            {
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0)
                    return;
                Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
                StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"], new Decimal(0));
                Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"], new Decimal(0));
                Decimal num4 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"], new Decimal(0));
                Decimal num5 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"], new Decimal(0));
                Decimal num6 = num5;
                Decimal num7 = num4;
                bool? isChecked = this.ChkTinh_ck.IsChecked;
                if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
                {
                    num6 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck"], new Decimal(0));
                    num7 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_sau_ck_nt"], new Decimal(0));
                }
                Decimal num8 = new Decimal(0);
                Decimal num9 = new Decimal(0);
                Decimal num10 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km_nt"], new Decimal(0));
                Decimal num11 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km"], new Decimal(0));
                Decimal num12 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_km_nt"], new Decimal(0));
                Decimal num13 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_km"], new Decimal(0));
                Decimal num14 = SysFunc.Round(num4 * num1, StartUpTrans.M_ROUND);
                Decimal num15 = SysFunc.Round(num10 * num1, StartUpTrans.M_ROUND);
                Decimal num16 = new Decimal(0);
                Decimal num17 = new Decimal(0);
                Decimal num18 = new Decimal(0);
                Decimal num19 = new Decimal(0);
                bool flag1 = false;
                bool flag2 = false;
                int num20;
                if (!(num1 == new Decimal(0)))
                {
                    isChecked = this.ChkSua_tien.IsChecked;
                    num20 = (!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
                }
                else
                    num20 = 0;
                if (num20 == 0)
                {
                    flag1 = true;
                    flag2 = true;
                }
                int index1 = -1;
                int index2 = -1;
                Decimal num21 = new Decimal(0);
                Decimal num22 = new Decimal(0);
                Decimal num23 = new Decimal(0);
                Decimal num24 = new Decimal(0);
                for (int index3 = 0; index3 < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index3)
                {
                    Decimal num25 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["tien_nt2"], new Decimal(0));
                    Decimal num26 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["tien2"], new Decimal(0));
                    if (num25 != new Decimal(0) && num26 != new Decimal(0))
                    {
                        if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["km_ck"], 0) == 0 && !flag1)
                        {
                            num26 += num14 - num5;
                            num5 = num14;
                            StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["tien2"] = num26;
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = num5;
                            flag1 = true;
                        }
                        else if (!flag2)
                        {
                            num26 += num15 - num11;
                            num11 = num15;
                            StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["tien2"] = num26;
                            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_km"] = num11;
                            flag2 = true;
                        }
                    }
                    if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["km_ck"], 0) == 0)
                    {
                        Decimal num27 = new Decimal(0);
                        Decimal num28 = new Decimal(0);
                        isChecked = this.ChkTinh_ck.IsChecked;
                        Decimal num29;
                        Decimal num30;
                        if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
                        {
                            num29 = num26;
                            num30 = num25;
                        }
                        else
                        {
                            num29 = num26 - this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["ck"], new Decimal(0));
                            num30 = num25 - this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["ck_nt"], new Decimal(0));
                        }
                        Decimal num31;
                        Decimal num32;
                        if (this.txtMa_nt.Text != StartUpTrans.M_ma_nt0)
                        {
                            num31 = !(num30 == new Decimal(0)) ? (num7 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num30 / num7 * num2, StartUpTrans.M_ROUND_NT)) : new Decimal(0);
                            num32 = !(num29 == new Decimal(0)) ? (num6 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num29 / num6 * num3, StartUpTrans.M_ROUND)) : new Decimal(0);
                        }
                        else
                        {
                            num31 = num7 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num30 / num7 * num2, StartUpTrans.M_ROUND_NT);
                            num32 = num6 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num29 / num6 * num3, StartUpTrans.M_ROUND);
                        }
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["thue_nt"] = num31;
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["thue"] = num32;
                        num21 += num32;
                        num22 += num31;
                        if (index1 == -1)
                            index1 = index3;
                    }
                    else
                    {
                        Decimal num27;
                        Decimal num28;
                        if (this.txtMa_nt.Text != StartUpTrans.M_ma_nt0)
                        {
                            num27 = !(num25 == new Decimal(0)) ? (num10 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num25 / num10 * num12, StartUpTrans.M_ROUND_NT)) : new Decimal(0);
                            num28 = !(num26 == new Decimal(0)) ? (num11 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num26 / num11 * num13, StartUpTrans.M_ROUND)) : new Decimal(0);
                        }
                        else
                        {
                            num27 = num10 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num25 / num10 * num12, StartUpTrans.M_ROUND_NT);
                            num28 = num11 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(num26 / num11 * num13, StartUpTrans.M_ROUND);
                        }
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["thue_nt"] = num27;
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index3]["thue"] = num28;
                        num23 += num28;
                        num24 += num27;
                        if (index2 == -1)
                            index2 = index3;
                    }
                }
                if (index1 != -1)
                {
                    if (num3 != num21)
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue"] = (this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue"], new Decimal(0)) + (num3 - num21));
                    if (num2 != num22)
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue_nt"] = (this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue_nt"], new Decimal(0)) + (num2 - num22));
                }
                if (index2 != -1)
                {
                    if (num13 != num23)
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue"] = (this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue"], new Decimal(0)) + (num13 - num23));
                    if (num12 != num24)
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue_nt"] = (this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue_nt"], new Decimal(0)) + (num12 - num24));
                }
                StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                StartUpTrans.DsTrans.Tables[1].AcceptChanges();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private void CreatePT1(DataTable dt)
        {
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec [dbo].[SOCTHDL-CREATEPT1] @Stt_rec, @Stt_recPT, @ma_qs, @so_ct, @ma_nt, @ty_gia, @ty_giaf, @nguoinop, @lydonop, @ma_gd, @ma_ct");
                sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = dt.Rows[0]["stt_rec"];
                sqlcmd.Parameters.Add("@Stt_recPT", SqlDbType.VarChar).Value = dt.Rows[0]["stt_recPT"];
                sqlcmd.Parameters.Add("@ma_qs", SqlDbType.VarChar).Value = dt.Rows[0]["ma_qs"];
                sqlcmd.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = dt.Rows[0]["so_ct"];
                sqlcmd.Parameters.Add("@ma_nt", SqlDbType.VarChar).Value = dt.Rows[0]["ma_nt"];
                sqlcmd.Parameters.Add("@ty_gia", SqlDbType.Decimal).Value = dt.Rows[0]["ty_gia"];
                sqlcmd.Parameters.Add("@ty_giaf", SqlDbType.Decimal).Value = dt.Rows[0]["ty_giaf"];
                sqlcmd.Parameters.Add("@nguoinop", SqlDbType.NVarChar).Value = dt.Rows[0]["nguoinop"];
                sqlcmd.Parameters.Add("@lydonop", SqlDbType.NVarChar).Value = dt.Rows[0]["lydonop"];
                sqlcmd.Parameters.Add("@ma_gd", SqlDbType.VarChar).Value = dt.Rows[0]["ma_gd"];
                sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char, 3).Value = dt.Rows[0]["ma_ct"];
                StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private void txtMa_qsNew()
        {
            DataRowView ph = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            DataRow qs = this.txtMa_qs.RowResult;
            if (qs == null)
                return;
            if (!string.IsNullOrEmpty(qs["so_seri"].ToString()))
                ph["so_seri"] = (object)qs["so_seri"].ToString().Trim();
            if (!string.IsNullOrEmpty(qs["so_ct1"].ToString()))
                ph["so_ct1"] = (object)qs["so_ct1"].ToString();
            if (!string.IsNullOrEmpty(qs["so_ct2"].ToString()))
                ph["so_ct2"] = (object)qs["so_ct2"].ToString();
            if (!string.IsNullOrEmpty(qs["transform"].ToString()))
                ph["transform"] = (object)qs["transform"].ToString();
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
            {
                if (string.IsNullOrEmpty(ph["so_ct"].ToString().Trim()) || this.IsNd51 && this.txtMa_qs.IsDataChanged)
                {
                    if (string.IsNullOrEmpty(ph["so_cttmp"].ToString().Trim()) || !ph["ma_qs"].ToString().Trim().Equals(ph["ma_qstmp"].ToString().Trim()) || this.IsNd51)
                    {
                        this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                        ph["so_cttmp"] = (object)this.txtSo_ct.Text;
                        ph["ma_qstmp"] = (object)this.txtMa_qs.Text;
                    }
                    else
                        this.txtSo_ct.Text = ph["so_cttmp"].ToString().Trim();
                }
                if (this.CheckValidSoct(StartupBase.SasObj, this.txtMa_qs.Text, this.txtSo_ct.Text, ph["stt_rec"].ToString()))
                {
                    this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                    ph["so_cttmp"] = (object)this.txtSo_ct.Text;
                    ph["ma_qstmp"] = (object)this.txtMa_qs.Text;
                }
                if (!string.IsNullOrEmpty(qs["so_lien_hd"].ToString()))
                    ph["so_lien_hd"] = qs["so_lien_hd"];
                if (!string.IsNullOrEmpty(qs["ten_lien1"].ToString()))
                    ph["ten_lien1"] = (object)qs["ten_lien1"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien2"].ToString()))
                    ph["ten_lien2"] = (object)qs["ten_lien2"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien3"].ToString()))
                    ph["ten_lien3"] = (object)qs["ten_lien3"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien4"].ToString()))
                    ph["ten_lien4"] = (object)qs["ten_lien4"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien5"].ToString()))
                    ph["ten_lien5"] = (object)qs["ten_lien5"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien6"].ToString()))
                    ph["ten_lien6"] = (object)qs["ten_lien6"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien7"].ToString()))
                    ph["ten_lien7"] = (object)qs["ten_lien7"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien8"].ToString()))
                    ph["ten_lien8"] = (object)qs["ten_lien8"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_lien9"].ToString()))
                    ph["ten_lien9"] = (object)qs["ten_lien9"].ToString();
                if (!string.IsNullOrEmpty(qs["ten_dn_in"].ToString()))
                    ph["ten_dn_in"] = (object)qs["ten_dn_in"].ToString();
                if (!string.IsNullOrEmpty(qs["mst_dn_in"].ToString()))
                    ph["mst_dn_in"] = (object)qs["mst_dn_in"].ToString();
                if (!string.IsNullOrEmpty(qs["mau_hd"].ToString()))
                    ph["mau_hd"] = (object)qs["mau_hd"].ToString();
                if (!string.IsNullOrEmpty(qs["ma_file"].ToString()))
                    ph["ma_file"] = (object)qs["ma_file"].ToString();
            }));
        }

        private void txtMa_thueNew()
        {
            if (this.txtMa_thue.RowResult != null)
            {
                this.txtThue_suat.Value = (object)this.ParseDecimal(this.txtMa_thue.RowResult["thue_suat"], new Decimal(0));
                this.txtTk_thue_co.Text = this.txtMa_thue.RowResult["tk_thue_co"].ToString().Trim();
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_co_dmthue"] = (object)this.txtMa_thue.RowResult["tk_thue_co"].ToString().Trim();
                this.txtTk_thue_co.SearchInit();
                if (this.txtTk_thue_co.RowResult == null || string.IsNullOrEmpty(this.txtTk_thue_co.Text.Trim()))
                    return;
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_co_cn"] = this.txtTk_thue_co.RowResult["tk_cn"];
            }
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtMa_thue.Text = this.txtMa_thue.Text.Trim()), DispatcherPriority.Background);
        }

        private void txtMa_khNew()
        {
            DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            DataRow rowResult = this.txtMa_kh.RowResult;
            if (rowResult == null || string.IsNullOrEmpty(this.txtMa_kh.Text.Trim()))
                return;

            dataRowView["ten_kh_thue"] = rowResult["ten_kh"].ToString().Trim();
            dataRowView["ten_kh"] = rowResult["ten_kh"].ToString().Trim();
            dataRowView["ten_kh2"] = rowResult["ten_kh2"].ToString().Trim();
            dataRowView["so_the"] = rowResult["so_the"].ToString().Trim();
            dataRowView["ma_so_thue_dmkh"] = rowResult["ma_so_thue"].ToString().Trim();
            dataRowView["ma_so_thue"] = rowResult["ma_so_thue"].ToString().Trim();

            if (string.IsNullOrEmpty(dataRowView["ong_ba"].ToString().Trim()))
                dataRowView["ong_ba"] = rowResult["doi_tac"].ToString().Trim();

            if (string.IsNullOrEmpty(dataRowView["ma_thck"].ToString().Trim()))
                dataRowView["ma_thck"] = rowResult["ma_thck"];
            if (this.ParseInt(dataRowView["han_tt"].ToString(), 0) == 0)
                dataRowView["han_tt"] = this.ParseInt(rowResult["han_tt"], 0);

            if (string.IsNullOrEmpty(rowResult["dia_chi"].ToString().Trim()))
            {
                dataRowView["dia_chi"] = "";
            }
            else
            {
                dataRowView["dia_chi"] = (object)rowResult["dia_chi"].ToString().Trim();
            }
            if (!string.IsNullOrEmpty(this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim()))
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"] = this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim();

            dataRowView["tk_nh"] = (object)rowResult["tk_nh"].ToString();
            dataRowView["nh_kh3"] = (object)rowResult["nh_kh3"].ToString();
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return (!(sender is TextBox) || !((sender as TextBox).Name == "txtPartNo" || (sender as TextBox).Name == "txtso_the")) && base.IsEnterToPassObject(sender);
        }


        private void txtT_tra_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra_nt"], new Decimal(0));
            this.UpdateT_THUA_NT();
        }

        private void txtT_tra_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra"], new Decimal(0));
        }
        private void txtT_thua_nt_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua_nt"], new Decimal(0));
        }

        private void txtT_thua_ValueChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua"], new Decimal(0));
        }

        private void txtT_tra_nt_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtT_tra_nt.IsFocusWithin || !this.IsInEditMode.Value)
                return;
            if (this.txtT_tra_nt.Value == null || this.txtT_tra_nt.Value.ToString() == "")
                this.txtT_tra_nt.Value = 0;
            if (StartUpTrans.M_ma_nt0 == this.txtMa_nt.Text.Trim())
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra_nt"];
        }
        private void txtT_tra_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtT_tra.IsFocusWithin || !this.IsInEditMode.Value || this.txtT_tra.Value != null && !(this.txtT_tra.Value.ToString() == ""))
                return;
            this.txtT_tra.Value = 0;
        }

        private void UpdateT_THUA_NT()
        {
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["ty_gia"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra_nt"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra"] = SysFunc.Round(num2 * num3, StartUpTrans.M_ROUND);
            
            Decimal num8 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt_nt"], new Decimal(0));
            Decimal num9 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt"], new Decimal(0));
            Decimal num7 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tra"], new Decimal(0));
            
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua_nt"] = (num2 - num8);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua"] = (SysFunc.Round(num2 * num3, StartUpTrans.M_ROUND) - num9);

            if (StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
            {
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tra_nt"];
                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_thua_nt"];
            }
        }

        private string GetNewSoctPT(string ma_qs)
        {
            string str1;
            DataTable table = this.BindingSasObj.ExcuteReader(new SqlCommand(Convert.ToInt16(this.BindingSasObj.GetOption("M_AUTO_SOCT").ToString()) == 1 ? "SELECT transform, so_ct + 1 as so_ct FROM dmqs WHERE ma_qs = '" + ma_qs.Trim() + "'" : (str1 = "EXEC  [GetNewSoct] '" + ma_qs.Trim() + "'"))).Tables[0];
            if (table.Rows.Count > 0)
            {
                DataRow row = table.Rows[0];
                if (row[1] != null && row[1] != DBNull.Value)
                {
                    string str2 = row[1].ToString();
                    return string.Format(row[0].ToString(), Convert.ToDouble(str2));
                }
            }
            return "";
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
                    DataRow row = this.GetRowTable("dmvt", string.Format("ltrim(rtrim(part_no)) = '{0}' or ltrim(rtrim(ma_vt)) = '{0}'", strPartNo), "ma_vt");
                    if (row != null)
                    {
                        int ktvt = 0;
                        decimal tmpgia_nt2 = 0;
                        decimal tmpgia2 = 0;
                        string ma_vt = row["ma_vt"].ToString().Trim();
                        Decimal numty_gia = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
                        DataRowView dataRowPh = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
                        DataRow RowPH = StartUpTrans.Getdmgia2(ma_vt, string.Format("{0:yyyyMMdd}", this.txtNgay_ct.dValue), dataRowPh["nh_kh3"].ToString().Trim());
                        if (RowPH != null)
                        {
                            tmpgia_nt2 = !this.txtMa_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? this.ParseDecimal(RowPH["gia_nt2"], new Decimal(0)) : this.ParseDecimal(RowPH["gia2"], new Decimal(0));
                            tmpgia2 = (decimal)RowPH["gia2"];
                        }
                        DataRowView dataRowCt = null;
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            if (string.IsNullOrEmpty(dataRowView["ma_vt"].ToString().Trim()))
                            {
                                ktvt = 1;
                                dataRowCt = dataRowView;
                                break;
                            }
                            if (dataRowView["ma_vt"].ToString().Trim().ToUpper() == ma_vt.ToUpper())
                            {
                                ktvt = 2;
                                dataRowCt = dataRowView;
                                break;
                            }
                        }
                        Decimal num_gia_nt2 = new Decimal(0);
                        Decimal num_gia_nt = new Decimal(0);
                        Decimal num_tien_nt2 = new Decimal(0);
                        Decimal num_tien_nt = new Decimal(0);
                        Decimal numtl_ck = new Decimal(0); ;
                        Decimal numck_nt = new Decimal(0); ;
                        Decimal numck = new Decimal(0); ;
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
                                dataRow["tk_dt_dmvt"] = row["tk_dt"].ToString();
                                dataRow["tk_ck_dmvt"] = row["tk_ck"].ToString();
                                dataRow["tk_gv_dmvt"] = row["tk_gv"].ToString();
                                dataRow["tk_km_dmvt"] = row["tk_km"].ToString();
                                dataRow["tk_dt"] = row["tk_dt"].ToString();
                                dataRow["tk_ck"] = row["tk_ck"].ToString();
                                dataRow["tk_km_i"] = row["tk_km"];
                                dataRow["tk_km_i"] = "";
                                dataRow["tk_gv"] = row["tk_gv"];
                                dataRow["gia_ton"] = row["gia_ton"];
                                dataRow["vt_ton_kho"] = row["vt_ton_kho"];
                                dataRow["sua_tk_vt"] = row["sua_tk_vt"];
                                dataRow["sl_min"] = row["sl_min"];
                                dataRow["tk_vt_dmvt"] = row["tk_vt"].ToString();
                                dataRow["tk_vt"] = row["tk_vt"].ToString();
                                dataRow["ma_kho_i"] = StartUp.M_MA_KHO_BL;
                                dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)result);
                                dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                                dataRow["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                dataRow["so_luong"] = intSlvt;
                                dataRow["gia_nt"] = 0;
                                dataRow["tien_nt"] = 0;
                                dataRow["gia"] = 0;
                                dataRow["tien"] = 0;
                                dataRow["tl_ck"] = 0;
                                dataRow["ck"] = 0;
                                dataRow["ck_nt"] = 0;
                                dataRow["gia_nt2"] = tmpgia_nt2;
                                dataRow["tien_nt2"] = 0;
                                dataRow["gia2"] = tmpgia2;
                                dataRow["tien2"] = 0;
                                dataRow["ton13"] = DBNull.Value;
                                dataRow["km_ck"] = 0;

                                num_gia_nt2 = this.ParseDecimal(dataRow["gia_nt2"], new Decimal(0));
                                num_gia_nt = this.ParseDecimal(dataRow["gia_nt"], new Decimal(0));
                                num_tien_nt2 = SysFunc.Round(intSlvt * num_gia_nt2, StartUpTrans.M_ROUND_NT);
                                num_tien_nt = SysFunc.Round(intSlvt * num_gia_nt, StartUpTrans.M_ROUND_NT);
                                if (num_tien_nt2 != new Decimal(0))
                                {
                                    dataRow["tien_nt2"] = num_tien_nt2;
                                }
                                if (num_tien_nt != new Decimal(0))
                                {
                                    dataRow["tien_nt"] = num_tien_nt;
                                }

                                numtl_ck = this.ParseDecimal(dataRow["tl_ck"], new Decimal(0));
                                if (numtl_ck != new Decimal(0))
                                {
                                    numck_nt = SysFunc.Round(num_tien_nt2 * numtl_ck / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                    dataRow["ck_nt"] = numck_nt;
                                    numck = SysFunc.Round(numck_nt * numty_gia, StartUpTrans.M_ROUND);
                                    if (numck != new Decimal(0))
                                    {
                                        dataRow["ck"] = numck;
                                    }
                                }
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    dataRow["tien2"] = dataRow["tien_nt2"];
                                    dataRow["tien"] = dataRow["tien_nt"];
                                    dataRow["ck"] = dataRow["ck_nt"];
                                }
                                FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                                StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);

                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_km"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 1);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                                }
                                break;
                            case 1:
                                dataRowCt["ma_kho_i"] = StartUp.M_MA_KHO_BL;
                                dataRowCt["ma_vt"] = row["ma_vt"].ToString();
                                dataRowCt["ten_vt"] = row["ten_vt"];
                                dataRowCt["ten_vt2"] = row["ten_vt2"];
                                dataRowCt["dvt"] = row["dvt"];
                                dataRowCt["dvt1"] = row["dvt"];
                                dataRowCt["he_so1"] = 1;
                                dataRowCt["tk_dt_dmvt"] = row["tk_dt"].ToString();
                                dataRowCt["tk_ck_dmvt"] = row["tk_ck"].ToString();
                                dataRowCt["tk_gv_dmvt"] = row["tk_gv"].ToString();
                                dataRowCt["tk_km_dmvt"] = row["tk_km"].ToString();
                                dataRowCt["tk_dt"] = row["tk_dt"].ToString();
                                dataRowCt["tk_ck"] = row["tk_ck"].ToString();
                                dataRowCt["tk_km_i"] = row["tk_km"];
                                dataRowCt["tk_km_i"] = "";
                                dataRowCt["tk_gv"] = row["tk_gv"];
                                dataRowCt["gia_ton"] = row["gia_ton"];
                                dataRowCt["vt_ton_kho"] = row["vt_ton_kho"];
                                dataRowCt["sua_tk_vt"] = row["sua_tk_vt"];
                                dataRowCt["sl_min"] = row["sl_min"];
                                dataRowCt["tk_vt_dmvt"] = row["tk_vt"].ToString();
                                dataRowCt["tk_vt"] = row["tk_vt"].ToString();

                                dataRowCt["ma_ct"] = StartUpTrans.Ma_ct;
                                dataRowCt["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                dataRowCt["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                                dataRowCt["so_luong"] = intSlvt;
                                dataRowCt["gia_nt"] = 0;
                                dataRowCt["tien_nt"] = 0;
                                dataRowCt["gia"] = 0;
                                dataRowCt["tien"] = 0;
                                dataRowCt["tl_ck"] = 0;
                                dataRowCt["ck"] = 0;
                                dataRowCt["ck_nt"] = 0;
                                dataRowCt["gia_nt2"] = tmpgia_nt2;
                                dataRowCt["tien_nt2"] = 0;
                                dataRowCt["gia2"] = tmpgia2;
                                dataRowCt["tien2"] = 0;
                                dataRowCt["ton13"] = DBNull.Value;
                                dataRowCt["km_ck"] = 0;

                                num_gia_nt2 = this.ParseDecimal(dataRowCt["gia_nt2"], new Decimal(0));
                                num_gia_nt = this.ParseDecimal(dataRowCt["gia_nt"], new Decimal(0));
                                num_tien_nt2 = SysFunc.Round(intSlvt * num_gia_nt2, StartUpTrans.M_ROUND_NT);
                                num_tien_nt = SysFunc.Round(intSlvt * num_gia_nt, StartUpTrans.M_ROUND_NT);
                                if (num_tien_nt2 != new Decimal(0))
                                {
                                    dataRowCt["tien_nt2"] = num_tien_nt2;
                                }
                                if (num_tien_nt != new Decimal(0))
                                {
                                    dataRowCt["tien_nt"] = num_tien_nt;
                                }
                                numtl_ck = this.ParseDecimal(dataRowCt["tl_ck"], new Decimal(0));
                                if (numtl_ck != new Decimal(0))
                                {
                                    numck_nt = SysFunc.Round(num_tien_nt2 * numtl_ck / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                    dataRowCt["ck_nt"] = numck_nt;
                                    numck = SysFunc.Round(numck_nt * numty_gia, StartUpTrans.M_ROUND);
                                    if (numck != new Decimal(0))
                                    {
                                        dataRowCt["ck"] = numck;
                                    }
                                }
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    dataRowCt["tien2"] = dataRowCt["tien_nt2"];
                                    dataRowCt["tien"] = dataRowCt["tien_nt"];
                                    dataRowCt["ck"] = dataRowCt["ck_nt"];
                                }

                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_km"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 1);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                                }
                                break;
                            case 2:
                                dataRowCt["ma_kho_i"] = StartUp.M_MA_KHO_BL;
                                Decimal intSlvtThem = this.ParseDecimal(dataRowCt["so_luong"], new Decimal(0));
                                if (intSlvt == new Decimal(1))
                                {
                                    intSlvt = this.ParseDecimal(intSlvt + intSlvtThem, new Decimal(0));
                                }
                                dataRowCt["so_luong"] = intSlvt;
                                num_gia_nt2 = this.ParseDecimal(dataRowCt["gia_nt2"], new Decimal(0));
                                num_gia_nt = this.ParseDecimal(dataRowCt["gia_nt"], new Decimal(0));
                                num_tien_nt2 = SysFunc.Round(intSlvt * num_gia_nt2, StartUpTrans.M_ROUND_NT);
                                num_tien_nt = SysFunc.Round(intSlvt * num_gia_nt, StartUpTrans.M_ROUND_NT);
                                if (num_tien_nt2 != new Decimal(0))
                                {
                                    dataRowCt["tien_nt2"] = num_tien_nt2;
                                }
                                if (num_tien_nt != new Decimal(0))
                                {
                                    dataRowCt["tien_nt"] = num_tien_nt;
                                }
                                numtl_ck = this.ParseDecimal(dataRowCt["tl_ck"], new Decimal(0));
                                if (numtl_ck != new Decimal(0))
                                {
                                    numck_nt = SysFunc.Round(num_tien_nt2 * numtl_ck / new Decimal(100), StartUpTrans.M_ROUND_NT);
                                    dataRowCt["ck_nt"] = numck_nt;
                                    numck = SysFunc.Round(numck_nt * numty_gia, StartUpTrans.M_ROUND);
                                    if (numck != new Decimal(0))
                                    {
                                        dataRowCt["ck"] = numck;
                                    }
                                }
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    dataRowCt["tien2"] = dataRowCt["tien_nt2"];
                                    dataRowCt["tien"] = dataRowCt["tien_nt"];
                                    dataRowCt["ck"] = dataRowCt["ck_nt"];
                                }

                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_so_luong"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_sl_km"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "so_luong", 1);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck_nt", 0);
                                StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "ck", 0);
                                if (this.txtMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien2"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt2"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_tien_nt"];
                                    StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTHDL.iRow]["t_ck_nt"];
                                }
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
        private void txtso_the_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.Key != System.Windows.Input.Key.Enter) return;
            string strSothe = "";
            try
            {
                strSothe = this.txtso_the.Text == null ? "" : this.txtso_the.Text.ToString().Trim();
                if (!string.IsNullOrEmpty(strSothe))
                {
                    DataRow row = this.GetRowTable("dmkh", string.Format("ltrim(rtrim(so_the)) = '{0}' or ltrim(rtrim(ma_kh)) = '{0}'", strSothe), "ma_kh");
                    if (row != null)
                    {
                        DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
                        dataRowView["ma_kh"] = row["ma_kh"].ToString().Trim();
                        this.txtMa_kh.SearchInit();
                        this.txtMa_khNew();
                        this.tblsothekq.Text = "";
                    }
                    else
                    {
                        this.txtso_the.Text = "";
                        this.tblsothekq.Text = "Không tìm thấy mã khác hàng, kiểm tra lại dữ liệu";
                    }
                }
            }
            catch (Exception ex)
            {
                this.tblsothekq.Text = "Lỗi kết nối máy chủ, kiểm tra lại máy chủ";
            }
        }
        private void SOCTHDL_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            try
            {
                if (Keyboard.IsKeyDown(Key.RightAlt) || Keyboard.IsKeyDown(Key.LeftAlt))
                    return;
                if (this.IsEditMode)
                {
                    if (Keyboard.IsKeyDown(Key.F5))
                    {
                        this.txtPartNo.Focus();
                    }
                    else if (Keyboard.IsKeyDown(Key.F6))
                    {
                        this.txtT_tra_nt.Focus();
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
    }
}
